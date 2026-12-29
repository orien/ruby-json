# Parse benchmarks for the per-parse object name cache.
# Usage: ruby bench.rb TREE OUT.json — loads the json build in TREE/lib and writes benchmark-ips results to OUT.json.
tree, out = ARGV
$LOAD_PATH.unshift File.join(tree, "lib")
require "json"
require "benchmark/ips"

data = File.expand_path("../../benchmark/data", __dir__)
small = '{"username":"jhawthorn","id":123,"event":"wrote json serializer"}'
files = %w[activitypub ohai twitter citm_catalog].to_h { |name| [name, File.read("#{data}/#{name}.json")] }
tweet = JSON.generate(JSON.parse(files["twitter"])["statuses"].first)
flat = JSON.generate((0...20_000).to_h { |i| ["key#{i}", i] })
same_ends = JSON.generate(Array.new(50) { (0...40).to_h { |j| ["attribute_%03d_value_text" % j, j] } })
trio = JSON.generate(Array.new(100) { |i| { "result_type" => i, "notifications" => i, "coordinates" => i } })
# 64 documents of 2,000 names each, parsed in turn.
new_names = Array.new(64) { |doc| JSON.generate((0...2_000).to_h { |i| ["id_#{doc}_#{i}", i] }) }
cycle = JSON.generate(Array.new(20) { (0...400).to_h { |j| ["field_#{j}", j] } })
mixed = JSON.generate(Array.new(2_000) { |i| { "id" => i, "name" => "x", "kind" => "y", "uid_#{i}" => i } })
flood = JSON.generate(Array.new(2_000) { |i| { "uid_#{i}" => i } })
next_new_names = 0

Benchmark.ips(quiet: true) do |x|
  x.config(warmup: 1, time: 3)
  x.report("small hash") { JSON.parse(small) }
  x.report("small hash, symbolize_names") { JSON.parse(small, symbolize_names: true) }
  files.each { |name, json| x.report("#{name}.json") { JSON.parse(json) } }
  x.report("twitter.json, symbolize_names") { JSON.parse(files["twitter"], symbolize_names: true) }
  x.report("the four documents in turn") { files.each_value { |json| JSON.parse(json) } }
  x.report("names sharing first and last 8 bytes") { JSON.parse(same_ends) }
  x.report("3 names x 100 objects") { JSON.parse(trio) }
  x.report("one tweet") { JSON.parse(tweet) }
  x.report("20 objects cycling through 400 names") { JSON.parse(cycle) }
  x.report("2,000 objects: 3 shared names, 1 unique") { JSON.parse(mixed) }
  x.report("2,000 objects of 1 unique name") { JSON.parse(flood) }
  x.report("99 tweets, then 2,000 new names") do
    99.times { JSON.parse(tweet) }
    JSON.parse(new_names[next_new_names = (next_new_names + 1) % 64])
  end
  x.report("9 tweets, then 2,000 new names") do
    9.times { JSON.parse(tweet) }
    JSON.parse(new_names[next_new_names = (next_new_names + 1) % 64])
  end
  x.report("20,000 new names") { JSON.parse(flat) }
  x.json! out
end
