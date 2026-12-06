require "set"

graph = Hash.new { |hash, node| hash[node] = Set.new }
File.readlines("sample.txt", chomp: true).each do |line|
  node, adj = line.split("-", 2)
  node = node.to_i
  adj.split(",").each do |neighbor|
    neighbor = neighbor.to_i
    graph[node] << neighbor
    graph[neighbor] << node
  end
end

nodes = graph.keys.to_set
p graph
p nodes
until nodes.size == 1
#loop do
  #if nodes.size == 1
  #  puts nodes.first
  #  break
  #end

  boundary = nodes.select do |node|
    graph[node].count { |neighbor| nodes.include?(neighbor) } < 4
  end
  remaining = nodes - boundary

  if remaining.size == 1
    puts remaining.first
    break
  end

  raise "Could not identify a unique center" if boundary.empty? || remaining.empty?

  nodes = remaining
end
p nodes

## Teil 1: gpt-6 luna, 118 sec, 313k input tokens, 9k output tokens, 1.0 credits