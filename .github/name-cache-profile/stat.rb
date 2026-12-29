# Prints a Markdown table of perf stat counters per parse, for each case and build.
# Usage: ruby stat.rb DIR ITERATIONS, reading DIR/CASE.BUILD.stat files written by perf stat -x,
dir, iterations = ARGV
rows = Dir["#{dir}/*.stat"].sort.map do |path|
  kase, build = File.basename(path, ".stat").split(".")
  counters = File.readlines(path).filter_map do |line|
    value, _unit, event = line.split(",")
    [event, value.to_f * 1000 / Integer(iterations)] if value =~ /\A[\d.]+\z/
  end.to_h
  [kase, build, counters]
end
events = rows.first[2].keys
puts "| case | build | #{events.join(" | ")} |"
puts "|---|---|#{"---:|" * events.size}"
rows.each do |kase, build, c|
  puts "| #{kase} | #{build} | #{events.map { |e| format("%.3f", c[e]) }.join(" | ")} |"
end
puts
puts "task-clock is in microseconds per parse of 100 objects."
