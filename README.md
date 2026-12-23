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
- Parts that take longer than a minute in Ruby are left out.

The days were created with `rusby convert`, which keeps the solution code and only rewrites the RSpec blocks.

## How it is measured

```bash
./bench.sh      # rusby, up to 10 seconds per part, about 4 minutes
./bench.sh 60   # rusby, up to a minute per part
```

It prints the table for the README of rusby and lists the parts in which Ruby is still faster.

- Every part runs on its own in a new process. Part 2 cannot use what part 1 has cached.
- A part runs up to ten times, as long as all its runs fit into the given time. Long parts run less often, a run that takes
  more than a minute is stopped.
- The best run counts. Everything else on the machine can only make a run slower, never faster. The script also shows how much
  the runs differ, more than 10 % means that something else was running.
- Only a quarter of the processors is used at the same time, otherwise the parts slow each other down.
- Only the solution is timed, not the start of the program. This is why it does not use a tool like `hyperfine`: Ruby needs
  about 0.2 seconds to load its gems and rusby 0.003 seconds, that would decide all the short parts.
- The times of Ruby are saved in `ruby-4.0.10.csv` and do not have to be measured again. For a new version of Ruby or another
  computer: `./bench.sh ruby 60`, it takes about 20 minutes and needs
  [advent-of-code](https://github.com/rolfschmidt/advent-of-code) next to this folder.

Tools for the work on rusby:

| Script | Purpose |
| --- | --- |
| `tools/profile.sh` | Shows in which functions the time is spent, over all days or some |
| `tools/compare.sh OLD NEW` | Compares two versions of rusby directly |
| `tools/micro.sh` | Basic operations in nanoseconds, against Ruby with and without its JIT |

## Run

```bash
export AOC_SESSION="your browser session token"
rusby 2026/day01   # one day
rusby 2026         # all days of a year
```


Every day checks its results and prints the time per part. The expected results belong to my puzzle input, with your
own input the time is still shown.

The puzzle input is downloaded once and stored next to the solution. It is not part of the repository.

## Contributing

This repository only exists to measure rusby, so it is unlikely that I accept contributions. Faster solutions would
defeat the purpose.

## License

[MIT](LICENSE)
