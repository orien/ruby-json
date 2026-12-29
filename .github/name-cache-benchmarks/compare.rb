# Prints a Markdown table comparing benchmark-ips results of two builds over several rounds.
# Usage: ruby compare.rb DIR BASE HEAD — reads DIR/BASE-N.json and DIR/HEAD-N.json for every round N.
require "json"

dir, base, head = ARGV
load = ->(build) do
  Dir["#{dir}/#{build}-*.json"].sort.map { |path| JSON.parse(File.read(path)).to_h { |r| [r["name"], r["central_tendency"]] } }
end
base_rounds, head_rounds = load[base], load[head]
median = ->(values) { values.sort[values.size / 2] }

puts "| Benchmark | #{base} i/s (median) | #{head} i/s (median) | Change | Ranges |"
puts "|---|---:|---:|---:|---|"
base_rounds.first.each_key do |name|
  b = base_rounds.map { |r| r[name] }
  h = head_rounds.map { |r| r[name] }
  change = (median[h] / median[b] - 1) * 100
  overlap = b.max >= h.min && h.max >= b.min ? "overlap" : "apart"
  puts format("| %s | %.0f | %.0f | %+.1f%% | %s |", name, median[b], median[h], change, overlap)
end
puts
puts "#{base_rounds.size} rounds of each build, alternating which runs first."
