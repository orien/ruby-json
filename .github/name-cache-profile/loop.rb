# Parses one benchmark document a fixed number of times, for perf to profile.
# Usage: ruby loop.rb TREE CASE ITERATIONS
tree, name, iterations = ARGV
$LOAD_PATH.unshift File.join(tree, "lib")
require "json"
loaded = $LOADED_FEATURES.grep(%r{/json/ext/parser\.(so|bundle)\z})
abort "loaded the wrong json: #{loaded.inspect}" unless loaded.size == 1 && File.realpath(loaded.first).start_with?(File.realpath(tree) + "/")

names = {
  "3names" => %w[result_type notifications coordinates],
  "5names" => %w[id name email created_at updated_at],
  "5new" => %w[q_id q_name q_email q_created q_updated],
}
key, symbolize = name.split("-")
json = JSON.generate(Array.new(100) { |i| names.fetch(key).to_h { |n| [n, i] } })
opts = { symbolize_names: symbolize == "sym" }
Integer(iterations).times { JSON.parse(json, **opts) }
