# Parse benchmarks for the object name cache, focused on arrays of objects with few names.
# Usage: ruby bench.rb TREE OUT.json — loads the json build in TREE/lib and writes benchmark-ips results to OUT.json.
tree, out = ARGV
$LOAD_PATH.unshift File.join(tree, "lib")
require "json"
require "benchmark/ips"

data = File.expand_path("../../benchmark/data", __dir__)
files = %w[activitypub twitter citm_catalog].to_h { |name| [name, File.read("#{data}/#{name}.json")] }
records = ->(names) { JSON.generate(Array.new(100) { |i| names.to_h { |name| [name, i] } }) }
three = records[%w[result_type notifications coordinates]]
five = records[%w[id name email created_at updated_at]]
ten = records[%w[id name email created_at updated_at status type url title description]]
cycle = JSON.generate(Array.new(20) { (0...400).to_h { |j| ["field_#{j}", j] } })

Benchmark.ips(quiet: true) do |x|
  x.config(warmup: 1, time: 3)
  files.each { |name, json| x.report("#{name}.json") { JSON.parse(json) } }
  x.report("twitter.json, symbolize_names") { JSON.parse(files["twitter"], symbolize_names: true) }
  x.report("3 names x 100 objects") { JSON.parse(three) }
  x.report("5 names x 100 objects") { JSON.parse(five) }
  x.report("10 names x 100 objects") { JSON.parse(ten) }
  x.report("3 names x 100 objects, symbolize_names") { JSON.parse(three, symbolize_names: true) }
  x.report("5 names x 100 objects, symbolize_names") { JSON.parse(five, symbolize_names: true) }
  x.report("10 names x 100 objects, symbolize_names") { JSON.parse(ten, symbolize_names: true) }
  x.report("20 objects cycling through 400 names") { JSON.parse(cycle) }
  x.json! out
end
