# GC cost of parsing documents with a few names not seen before, as a server parsing request bodies would.
# Usage: ruby gc.rb TREE OUT.json — loads the json build in TREE/lib and writes GC.stat deltas and wall time per
# workload to OUT.json.
tree, out = ARGV
$LOAD_PATH.unshift File.join(tree, "lib")
require "json"

PARSES = 60_000
clock = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }

# Two heap shapes: long-lived objects that a major GC has to mark, and the garbage made while handling one request.
# With 300,000 long-lived objects the heap is nearly full, so both builds also run major GCs for lack of free slots.
heaps = {
  "50,000 long-lived objects" => { retained: 50_000, garbage: 2_000 },
  "300,000 long-lived objects" => { retained: 300_000, garbage: 500 },
}
workloads = {
  "no new names" => 0,
  "1 new name per parse" => 1,
  "10 new names per parse" => 10,
}

results = []
heaps.each do |heap_label, heap|
  retained = Array.new(heap[:retained]) { |i| "retained #{i}" }
  workloads.each do |label, fresh|
    # Every document has the same 5 names, plus `fresh` names used by no other document.
    parse = lambda do |i|
      extra = Array.new(fresh) { |j| %(,"id_#{i}_#{j}":#{j}) }.join
      JSON.parse(%({"user":"jhawthorn","id":#{i},"event":"login","tags":["a","b"],"ok":true#{extra}}))
      Array.new(heap[:garbage]) { +"" }
    end
    # A warm-up pass with other names, so that the heap has grown to its working size before measuring.
    PARSES.times { |i| parse.call(-i - 1) }
    GC.start
    before = GC.stat
    started = clock.call
    PARSES.times { |i| parse.call(i) }
    elapsed = clock.call - started
    after = GC.stat
    results << {
      "name" => "#{heap_label}, #{label}",
      "minor_gc" => after[:minor_gc_count] - before[:minor_gc_count],
      "major_gc" => after[:major_gc_count] - before[:major_gc_count],
      "gc_ms" => after[:time] - before[:time],
      "old_objects" => after[:old_objects],
      "seconds" => elapsed,
    }
  end
  retained.clear
  GC.start
end

File.write(out, JSON.pretty_generate(results))
