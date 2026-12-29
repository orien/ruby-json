# Prints a Markdown table of perf stat counters per parse, for each case and build.
# Usage: ruby stat.rb DIR ITERATIONS, reading DIR/CASE.BUILD.stat files written by perf stat -x,
dir, iterations = ARGV
rows = Dir["#{dir}/*.stat"].sort.map do |path|
  kase, build = File.basename(path, ".stat").split(".")
  counters = File.readlines(path).filter_map do |line|
    value, _unit, event = line.split(",")
    [event.sub(/:u\z/, ""), value.to_f / Integer(iterations)] if value =~ /\A[\d.]+\z/
  end.to_h
  [kase, build, counters]
end
events = rows.first[2].keys
puts "| case | build | #{events.join(" | ")} | IPC |"
puts "|---|---|#{"---:|" * (events.size + 1)}"
rows.each do |kase, build, c|
  puts "| #{kase} | #{build} | #{events.map { |e| format("%.0f", c[e]) }.join(" | ")} | #{format("%.2f", c["instructions"] / c["cycles"])} |"
end
puts
puts "Counters are per parse of 100 objects, user space only."
