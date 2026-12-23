# Advent of Prompt

[Advent of Code](https://adventofcode.com) solved with [rusby](https://github.com/rolfschmidt/rusby).

| Year | Days | Language |
|:----:|:--:|:--------:|
| [2026](2026) | 12/12 | rusby |
| [2025](2025) | 12/12 | rusby |
| [2024](2024) | 25/25 | rusby |
| [2023](2023) | 25/25 | rusby |
| [2022](2022) | 25/25 | rusby |
| [2019](2019) | 16/25 | rusby |
| [2018](2018) | 14/25 | rusby |
| [2017](2017) | 25/25 | rusby |
| [2015](2015) | 25/25 | rusby |

## Purpose

The years compare rusby with Ruby. The solutions are ports of
[advent-of-code](https://github.com/rolfschmidt/advent-of-code).

To keep the comparison fair, a port uses the same algorithm and nearly the same syntax as the Ruby version. No
optimizing inside the solutions. If rusby is too slow, rusby gets faster, not the solution.

The days were created with `rusby convert`, which keeps the solution code and only rewrites the RSpec blocks.

## Run

```bash
export AOC_SESSION="your browser session token"
rusby 2026/day01   # one day
rusby 2026             # all days
```

The puzzle input is downloaded once and stored next to the solution. It is not part of the repository.

## Structure

| Path | Content |
| --- | --- |
| `2026/day00.rsb` | Template for a new day |
| `2026/day01.rsb` | Solution and tests of a day |
| `helper.rsb` | Own extensions for all years |

## Bash alias

Run these inside a year folder. `aop 01` runs a day again on every change, `aop-new 01` creates it.

```bash
npm install -g nodemon

alias aop='f() { nodemon -q -e rsb -x "rusby day${1}.rsb"; }; f'
alias aop-new='f() { [ -e "day${1}.rsb" ] || sed "s/Day00/Day${1}/g" day00.rsb > "day${1}.rsb"; }; f'
```
