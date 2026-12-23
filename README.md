# rusby-benchmark

The benchmark for [rusby](https://github.com/rolfschmidt/rusby), a Ruby-like scripting language for
[Advent of Code](https://adventofcode.com). It runs real puzzle solutions and compares them with Ruby.

The results per year are in the [README of rusby](https://github.com/rolfschmidt/rusby#benchmark).

## Content

The solutions are ports of the Ruby solutions in [advent-of-code](https://github.com/rolfschmidt/advent-of-code).

| Year | Days |
|:----:|:----:|
| [2026](2026) | 12/12 |
| [2025](2025) | 12/12 |
| [2024](2024) | 25/25 |
| [2023](2023) | 25/25 |
| [2022](2022) | 25/25 |
| [2019](2019) | 16/25 |
| [2018](2018) | 14/25 |
| [2017](2017) | 25/25 |
| [2015](2015) | 25/25 |

## Rules

- A port uses the same algorithm and nearly the same syntax as the Ruby version.
- Solutions are not optimized. If rusby is too slow, rusby gets faster, not the solution.
- Compared is the latest stable Ruby.
- Every part runs on its own, parts that take longer than a minute are left out.

The days were created with `rusby convert`, which keeps the solution code and only rewrites the RSpec blocks.

## Run

```bash
export AOC_SESSION="your browser session token"
rusby 2026/day01   # one day
rusby 2026         # all days of a year
```

Time every part and compare it with Ruby, takes about a minute per run:

```bash
./bench.sh      # best of two runs
./bench.sh 1    # one run
```

Only rusby runs. The times of Ruby are saved in `ruby-4.0.10.csv`, they only have to be measured again for a new Ruby
version. The script also lists the parts in which Ruby is still faster.

Every day checks its results and prints the time per part. The expected results belong to my puzzle input, with your
own input the time is still shown.

The puzzle input is downloaded once and stored next to the solution. It is not part of the repository.

## Contributing

This repository only exists to measure rusby, so it is unlikely that I accept contributions. Faster solutions would
defeat the purpose.

## License

[MIT](LICENSE)
