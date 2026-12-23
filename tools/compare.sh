#!/usr/bin/env bash
# Compares two versions of rusby directly. Both run alternately, the best of three counts.
# usage: tools/compare.sh OLD NEW [DAY...]
old=$(realpath "$(command -v "$1")") new=$(realpath "$(command -v "$2")")
[ -x "$old" ] && [ -x "$new" ] || { echo 'usage: tools/compare.sh OLD NEW [DAY...]'; exit 1; }
shift 2; cd "$(dirname "$(realpath "$0")")/.." || exit 1
[ $# = 0 ] && set -- 2022/day19 2017/day15 2015/day06 2017/day21 2018/day14 2017/day24 2022/day16 2019/day13 2023/day14 2024/day22 2015/day11 2024/day06
seconds() { local TIMEFORMAT=%U; { time "$1" "$2" > /dev/null 2>&1; } 2>&1; }
compare() {
  a=999 b=999
  for i in 1 2 3; do
    a=$(printf '%s\n' "$a" "$(seconds "$old" "$1")" | sort -g | head -1)
    b=$(printf '%s\n' "$b" "$(seconds "$new" "$1")" | sort -g | head -1)
  done
  echo "$1 $a $b" | awk '{ printf "%s  %.2f s  %.2f s  %.2fx\n", $1, $2, $3, $2 / $3 }'
}
for day in "$@"; do
  while [ "$(jobs -r | wc -l)" -ge $(( $(nproc) / 4 )) ]; do wait -n; done
  compare "$day" &
done
wait
