require "set"

graph = Hash.new { |hash, node| hash[node] = Set.new }
File.readlines("input.txt", chomp: true).each do |line|
     line.scan(/(\d+)-(.*)/) do |node, adj|
        n = node.to_i
        adj.split(?,)
            .map(&:to_i)   
            .each{ graph[n] << it; graph[it] << n}
     end
end

nodes = graph.keys.to_set

until nodes.size == 1
   nodes -= nodes.select { graph[it].count { |adj| nodes.include?(adj) } < 4 }   
end
puts nodes.first

