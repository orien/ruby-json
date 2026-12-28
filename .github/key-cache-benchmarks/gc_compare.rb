# Prints a Markdown table comparing gc.rb results of two builds over several rounds: the median of each measure.
# Usage: ruby gc_compare.rb DIR BASE HEAD — reads DIR/gc-BASE-N.json and DIR/gc-HEAD-N.json for every round N.
require "json"

dir, base, head = ARGV
load = ->(build) { Dir["#{dir}/gc-#{build}-*.json"].sort.map { |path| JSON.parse(File.read(path)) } }
base_rounds, head_rounds = load[base], load[head]
median = ->(values) { values.sort[values.size / 2] }
measures = { "minor_gc" => "minor GCs", "major_gc" => "major GCs", "gc_ms" => "GC ms", "old_objects" => "old objects at end", "seconds" => "seconds" }

puts "| Workload | Measure | #{base} (median) | #{head} (median) | Change | #{base} range | #{head} range |"
puts "|---|---|---:|---:|---:|---|---|"
base_rounds.first.map { |row| row["name"] }.each do |name|
  measures.each do |key, label|
    b = base_rounds.map { |round| round.find { |row| row["name"] == name }[key] }
    h = head_rounds.map { |round| round.find { |row| row["name"] == name }[key] }
    change = median[b].zero? ? "n/a" : format("%+.1f%%", 100.0 * (median[h] - median[b]) / median[b])
    fmt = ->(v) { v.is_a?(Float) ? format("%.3f", v) : v.to_s }
    puts "| #{name} | #{label} | #{fmt[median[b]]} | #{fmt[median[h]]} | #{change} | #{fmt[b.min]}–#{fmt[b.max]} | #{fmt[h.min]}–#{fmt[h.max]} |"
  end
end
puts
puts "#{base_rounds.size} rounds of each build, alternating which runs first."
