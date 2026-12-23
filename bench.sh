#!/usr/bin/env bash
# Times every part on its own and compares rusby with the saved times of Ruby (ruby-*.csv).
#
#   ./bench.sh          rusby, up to 10 seconds per part
#   ./bench.sh 60       rusby, up to a minute per part
#   ./bench.sh ruby 60  Ruby, writes ruby-VERSION.csv. Only needed for a new version of Ruby
#
# ONLY=2019 or ONLY="2022 15" limits it to some parts, the Ruby times are only shown then.
#
# A part runs up to 10 times as long as all its runs fit into the time, long ones run less often. The best run counts,
# because everything else on the machine can only make a run slower. Only the solution is timed, not the start of the
# program: Ruby needs 0.2 seconds to load its gems, that would hide the short parts.
cd "$(dirname "$(realpath "$0")")" || exit 1
lang=rusby; [ "$1" = ruby ] && { lang=ruby; shift; }
budget=${1:-10}; limit=60; most=10; jobs=${JOBS:-$(( $(nproc) / 4 ))}; [ "$jobs" -lt 1 ] && jobs=1
rusby=${RUSBY:-rusby}; ruby=${RUBY:-$(ls -d ~/.rubies/ruby-*/bin/ruby 2> /dev/null | sort -V | tail -1)}
source=${SOURCE:-$(realpath ../advent-of-code)}   # the Ruby solutions
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
saved=$(ls ruby-*.csv 2> /dev/null | sort -V | tail -1)

prepare_rusby() { # YEAR DAY PART
  dir=$tmp/$1/$3; mkdir -p "$dir"; cp -n helper.rsb "$tmp/$1/"; cp -n "$1"/helper.rsb "$1"/*.rb "$dir/" 2> /dev/null; cp "$1/day$2.txt" "$dir/"
  { sed '/^test /,$d' "$1/day$2.rsb"
    [ "$1$2$3" = 201511part2 ] && echo 'Day11.part1' # needs what the first part found
    printf 't = Process.clock_gettime(1)\nDay%s.%s\nputs "\\nTIME #{(Process.clock_gettime(1) - t).round(6)}"\n' "$2" "$3"; } > "$dir/day$2.rsb"
}
prepare_ruby() {
  [ -d "$tmp/$1" ] || { mkdir -p "$tmp/lib"; echo 'class CGI; end' > "$tmp/lib/cgi.rb"; cp 2017/day10.rb "$tmp/lib/"; cp -r "$source/$1" "$tmp/$1"; cp -n "$1"/*.txt "$tmp/$1/spec/"; }
}
run_rusby() { timeout $limit "$rusby" "$tmp/$1/$3/day$2.rsb"; }
run_ruby() { SOURCE=$source DIR=$tmp env -u GEM_HOME -u GEM_PATH timeout $limit "$ruby" -I"$tmp/lib" bench.rb "$1" "$2" "$3"; }
measure() { # all runs of a part, writes YEAR,DAY,PART,BEST,MEDIAN,RUNS
  local start=$SECONDS times=() t n=0 before
  while [ $n -lt $most ]; do
    before=$SECONDS; t=$("run_$lang" "$1" "$2" "$3" 2> /dev/null < /dev/null | awk '/^TIME /{t = $2} END{print t}')
    [ -z "$t" ] && break; times+=("$t"); n=$((n + 1))
    [ $((SECONDS - start + SECONDS - before)) -ge "$budget" ] && break
  done
  printf '%s\n' "${times[@]}" | sort -g | awk -v k="$1,$2,$3" -v n=$n '{a[NR] = $1} END{if (n) printf "%s,%.6f,%.6f,%d\n", k, a[1], a[int((n + 1) / 2)], n; else print k ",,,0"}' > "$tmp/$1.$2.$3.result"
}

for file in 20*/day??.rsb; do
  year=${file%/*}; day=${file#*/day}; day=${day%.rsb}; [ "$day" = 00 ] && continue
  for part in part1 part2; do cat "$file" "${file%.rsb}.rb" 2> /dev/null | grep -q "def self.$part\b" && echo "$year $day $part"; done
done | grep -E "^${ONLY:-}" > "$tmp/list"
while read -r year day part; do "prepare_$lang" "$year" "$day" "$part"; done < "$tmp/list"
while read -r year day part; do
  while [ "$(jobs -r | wc -l)" -ge "$jobs" ]; do wait -n; done
  measure "$year" "$day" "$part" &
done < "$tmp/list"
wait

if [ $lang = ruby ] && [ -n "$ONLY" ]; then cat "$tmp"/*.result; exit; fi
if [ $lang = ruby ]; then
  out=ruby-$("$ruby" -e 'print RUBY_VERSION').csv
  { echo 'year,day,part,best,median,runs'; cat "$tmp"/*.result; } > "$out"; echo "wrote $out"; exit
fi
cat "$tmp"/*.result | awk -F, -v file="$saved" '
  { k = $1 "/" $2 " " $3; best[k] = $4; order[++count] = k; year[k] = $1; if ($6 > 1) { spread += ($5 - $4) / $4; several++ } runs += $6 }
  BEGIN { while ((getline line < file) > 0) { split(line, f, ","); if (f[1] != "year") ruby[f[1] "/" f[2] " " f[3]] = f[4] } }
  END {
    for (i = 1; i <= count; i++) {
      k = order[i]; y = year[k]
      if (best[k] == "") { print "over a minute  " k; continue }
      if (ruby[k] == "") { printf "only rusby     %s  %.2f s\n", k, best[k]; continue }
      n[y]++; r[y] += ruby[k]; q[y] += best[k]; N++; R += ruby[k]; Q += best[k]
      if (best[k] > ruby[k]) { printf "Ruby is faster %s  ruby %.4f s  rusby %.4f s\n", k, ruby[k], best[k]; slow++ }
    }
    print "\n| Year | Parts | Ruby | rusby | Factor |\n|:----:|------:|-----:|------:|-------:|"
    for (y = 2100; y > 2000; y--) if (y in n) printf "| %d | %d | %.1f s | %.1f s | %.1fx |\n", y, n[y], r[y], q[y], r[y] / q[y]
    printf "| **All** | **%d** | **%.1f s** | **%.1f s** | **%.1fx** |\n\nRuby is faster in %d of %d parts\n", N, R, Q, R / Q, slow, N
    printf "%d runs, a typical run took %.1f %% longer than the best one\n", runs, 100 * spread / several
  }'
