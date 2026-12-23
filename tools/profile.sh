#!/usr/bin/env bash
# Where does the time go? Profiles days with perf and adds them up.
# usage: tools/profile.sh [DAY...]   for example 2022/day19, default are all days. The binary needs symbols:
#   CARGO_PROFILE_RELEASE_DEBUG=1 RUSTFLAGS="-C target-cpu=native" cargo build --release --target-dir /tmp/rusby-profile
#   RUSBY=/tmp/rusby-profile/release/rusby tools/profile.sh
cd "$(dirname "$(realpath "$0")")/.." || exit 1
rusby=${RUSBY:-rusby}; tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
[ $# = 0 ] && set -- $(ls 20*/day??.rsb | grep -v day00 | sed 's/.rsb$//')
for day in "$@"; do
  while [ "$(jobs -r | wc -l)" -ge $(( $(nproc) / 2 )) ]; do wait -n; done
  (timeout 60 perf record -e cpu-clock:u -F 199 -o "$tmp/${day/\//_}" "$rusby" "$day" > /dev/null 2>&1
   perf report -i "$tmp/${day/\//_}" --no-children --stdio -g none --percent-limit 0 -F sample,dso,symbol 2> /dev/null | grep -vE '^#|^$' |
     sed -E 's/\[[.k]\] //; s/0x[0-9a-f]{8,}//; s/::h[0-9a-f]{16}//' > "$tmp/${day/\//_}.txt") &
done
wait
cat "$tmp"/*.txt | awk '{
    n = $1; dso = $2; $1 = ""; $2 = ""
    if (dso ~ /^libc/) $0 = " libc"; else if (dso !~ /^rusby/) $0 = " machine code of the JIT"
    sum[$0] += n; total += n
  } END { for (k in sum) printf "%6.2f %% %s\n", 100 * sum[k] / total, k }' | sort -rn | head -50 | cut -c1-120
