# Runs one part of the Ruby solutions and prints its time, used by bench.sh
year, day, part = ARGV
$stdout.sync = true
%w[logger bigdecimal active_support active_support/all benchmark parallel dijkstra_trace range_operators rb_heap rainbow z3 set].each { |name| require name }
Dir.chdir("#{ENV['DIR']}/#{year}")
load "#{ENV['SOURCE']}/helper.rb"
load 'spec/machine.rb' if File.exist?('spec/machine.rb')
eval(File.read("spec/day#{day}_spec.rb")[/\A.*?(?=^RSpec)/m], TOPLEVEL_BINDING)
klass = Object.const_get("Day#{day}")
klass.part1 if [year, day, part] == %w[2015 11 part2] # needs what the first part found
start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
klass.public_send(part)
puts "\nTIME #{(Process.clock_gettime(Process::CLOCK_MONOTONIC) - start).round(6)}"
