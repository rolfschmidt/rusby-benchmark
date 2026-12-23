#!/usr/bin/env bash
# Times every part with rusby and compares it with the saved times of Ruby (ruby-*.csv).
# usage: ./bench.sh [RUNS]   the best of RUNS counts, default 2
cd "$(dirname "$(realpath "$0")")" || exit 1
runs=${1:-2}; limit=60; jobs=$(( ($(nproc) + 1) / 2 )); [ "$jobs" -gt 12 ] && jobs=12
rusby=${RUSBY:-rusby}; tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
ruby=$(ls ruby-*.csv | sort -V | tail -1)
while IFS=, read -r year day part _; do
  [ "$year" = year ] && continue
  # every part runs alone, in a folder with a copy of the input and the helpers
  dir=$tmp/$year/$part; mkdir -p "$dir"; cp -n helper.rsb "$tmp/$year/"; cp -n "$year"/helper.rsb "$year"/*.rb "$dir/" 2> /dev/null
  cp "$year/day$day.txt" "$dir/"
  sed '/^test /,$d' "$year/day$day.rsb" > "$dir/day$day.rsb"
  # this part needs what the first one found
  [ "$year$day$part" = 201511part2 ] && echo 'Day11.part1' >> "$dir/day$day.rsb"
  printf 't = Process.clock_gettime(1)\nDay%s.%s\nputs "\\nTIME #{(Process.clock_gettime(1) - t).round(4)}"\n' "$day" "$part" >> "$dir/day$day.rsb"
done < "$ruby"
for run in $(seq "$runs"); do
  while IFS=, read -r year day part _; do
    [ "$year" = year ] && continue
    while [ "$(jobs -r | wc -l)" -ge "$jobs" ]; do wait -n; done
    { t=$(timeout $limit "$rusby" "$tmp/$year/$part/day$day.rsb" 2> /dev/null | awk '/^TIME /{print $2}' | tail -1); echo "$year,$day,$part,$t" > "$tmp/$run.$year.$day.$part"; } &
  done < "$ruby"
  wait
done
cat "$tmp"/[0-9]*.*.*.part* | awk -F, -v file="$ruby" '
  $4 != "" { k = $1 FS $2 FS $3; if (!(k in best) || $4 < best[k]) best[k] = $4 }
  END {
    while ((getline line < file) > 0) {
      split(line, f, ","); if (f[1] == "year") continue
      k = f[1] FS f[2] FS f[3]; name = f[1] "/" f[2] " " f[3]
      if (!(k in best)) { printf "over a minute  %s\n", name; continue }
      if (f[4] == "") { printf "only rusby     %s  %.2f s\n", name, best[k]; continue }
      n[f[1]]++; r[f[1]] += f[4]; q[f[1]] += best[k]; N++; R += f[4]; Q += best[k]
      if (best[k] > f[4]) { printf "Ruby is faster %s  ruby %.4f s  rusby %.4f s\n", name, f[4], best[k]; slow++ }
    }
    print "\n| Year | Parts | Ruby | rusby | Factor |\n|:----:|------:|-----:|------:|-------:|"
    for (y = 2100; y > 2000; y--) if (y in n) printf "| %d | %d | %.1f s | %.1f s | %.1fx |\n", y, n[y], r[y], q[y], r[y] / q[y]
    printf "| **All** | **%d** | **%.1f s** | **%.1f s** | **%.1fx** |\n\nRuby is faster in %d parts\n", N, R, Q, R / Q, slow
  }'
