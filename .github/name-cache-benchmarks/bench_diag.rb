# The few-names case and controls, measured for longer, for the diagnostic builds.
# Usage: ruby bench_diag.rb TREE OUT.json — loads the json build in TREE/lib and writes benchmark-ips results to OUT.json.
tree, out = ARGV
$LOAD_PATH.unshift File.join(tree, "lib")
require "json"
require "benchmark/ips"

data = File.expand_path("../../benchmark/data", __dir__)
small = '{"username":"jhawthorn","id":123,"event":"wrote json serializer"}'
twitter = File.read("#{data}/twitter.json")
trio = JSON.generate(Array.new(100) { |i| { "result_type" => i, "notifications" => i, "coordinates" => i } })

Benchmark.ips(quiet: true) do |x|
  x.config(warmup: 1, time: 5)
  x.report("small hash") { JSON.parse(small) }
  x.report("3 names x 100 objects") { JSON.parse(trio) }
  x.report("twitter.json") { JSON.parse(twitter) }
  x.report("twitter.json, symbolize_names") { JSON.parse(twitter, symbolize_names: true) }
  x.json! out
end
