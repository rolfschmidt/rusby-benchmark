#!/usr/bin/env bash
# Basic operations in nanoseconds: rusby, Ruby and Ruby with its JIT.
# usage: tools/micro.sh [NAME...]
rusby=${RUSBY:-rusby}; ruby=${RUBY:-$(ls -d ~/.rubies/ruby-*/bin/ruby 2> /dev/null | sort -V | tail -1)}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
before='class P; attr_accessor :x; def initialize(x); @x = x; end; def one; 1; end; def two(a, b); a; end; def work(a); b = a + 1; c = b * 2; return c if c > 5; b; end; end
def fib(n); n < 2 ? n : fib(n - 1) + fib(n - 2); end; def yields; yield 1; end; def keys(x:, y:); x; end
o = P.new(3); l = (1..10).to_a; m = Array.new(10) { Array.new(10) { "#" } }; v = Vector.new(1, 2); h = { 1 => 2 }'
vector='class Vector; attr_accessor :x, :y; def initialize(x, y); @x = x; @y = y; end; def +(o); Vector.new(@x + o.x, @y + o.y); end; end; load ARGV[0]'
best() { for i in 1 2 3; do local TIMEFORMAT=%U; { time env -u GEM_HOME -u GEM_PATH "$@" > /dev/null 2>&1; } 2>&1; done | sort -g | head -1; }
start=$(best "$ruby" -e 1)
echo "name           rusby    Ruby    YJIT"
# every test does about three million steps
while IFS='|' read -r name code; do
  [ $# -gt 0 ] && [[ " $* " != *" $name "* ]] && continue
  printf '%s\n%s\n' "$before" "$code" > "$tmp/t.rb"
  echo "$name $(best "$rusby" "$tmp/t.rb") $(best "$ruby" -e "$vector" "$tmp/t.rb") $(best "$ruby" --yjit -e "$vector" "$tmp/t.rb") $start" |
    awk '{ n = 1000 / 3; printf "%-12s %7.1f %7.1f %7.1f\n", $1, $2 * n, ($3 - $5) * n, ($4 - $5) * n }'
done <<'TESTS'
empty|3_000_000.times { |i| i }
each|300_000.times { |i| l.each { |x| x } }
index|300_000.times { |i| l.each_with_index { |x, j| x } }
map|300_000.times { |i| l.map { |x| x + i } }
any|300_000.times { |i| l.any? { |x| x > 100 } }
grid|30_000.times { |i| m.each_with_index { |r, y| r.each_with_index { |c, x| next if c != "O" } } }
call|3_000_000.times { |i| o.one }
arguments|3_000_000.times { |i| o.two(i, 5) }
work|3_000_000.times { |i| o.work(i) }
keywords|3_000_000.times { |i| keys(x: i, y: 1) }
block|3_000_000.times { |i| yields { |x| x } }
fib|fib(30)
while|i = 0; s = []; while i < 3_000_000; s[0] = i; i += 1; end
attribute|class P; def add(n); i = 0; while i < n; @x += 1; i += 1; end; end; end; o.add(3_000_000)
list|3_000_000.times { |i| [i, 1] }
hash|3_000_000.times { |i| h[1] }
text|3_000_000.times { |i| "a#{i}" }
vector|3_000_000.times { |i| Vector.new(i, 1) }
vectors|3_000_000.times { |i| v + v }
TESTS
