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

def distances_from(graph, source)    
    distances = { source => 0 }
    queue = [source]
    head = 0

    while head < queue.length
        node = queue[head]
        head += 1

        graph.fetch(node, []).each do |neighbor|
            next if distances.key?(neighbor)

            distances[neighbor] = distances[node] + 1
            queue << neighbor
        end
    end

    distances
end

def distance(graph, a, b)
    distances_from(graph, a).fetch(b, nil)
end

grid_size = Integer.sqrt(graph.size)
raise "Graph is not a square grid" unless grid_size * grid_size == graph.size

corners = graph.select { |_, adjacent| adjacent.size == 2 }.keys
raise "Expected four grid corners, found #{corners.size}" unless corners.size == 4

corner_distances = {}
corners.each do |corner|
    corner_distances[corner] = distances_from(graph, corner)
end

anchors = {
    1 => [47, 30],
    2 => [29, 59],
    3 => [56, 35]
}

transforms = [
    ->(x, y) { [x, y] },
    ->(x, y) { [grid_size - 1 - x, y] },
    ->(x, y) { [x, grid_size - 1 - y] },
    ->(x, y) { [grid_size - 1 - x, grid_size - 1 - y] },
    ->(x, y) { [y, x] },
    ->(x, y) { [grid_size - 1 - y, x] },
    ->(x, y) { [y, grid_size - 1 - x] },
    ->(x, y) { [grid_size - 1 - y, grid_size - 1 - x] }
]

solutions = Set.new
corners.permutation(3) do |origin, x_corner, y_corner|
    next unless corner_distances[origin][x_corner] == grid_size - 1
    next unless corner_distances[origin][y_corner] == grid_size - 1
    next unless corner_distances[x_corner][y_corner] == 2 * (grid_size - 1)

    local_coordinates = {}
    graph.each_key do |node|
        from_origin = corner_distances[origin][node]
        from_x_corner = corner_distances[x_corner][node]
        from_y_corner = corner_distances[y_corner][node]
        x = (from_origin - from_x_corner + grid_size - 1) / 2
        y = (from_origin - from_y_corner + grid_size - 1) / 2
        local_coordinates[node] = [x, y]
    end

    transforms.each do |transform|
        anchor_x, anchor_y = transform.call(*local_coordinates.fetch(1))
        offset_x = anchors[1][0] - anchor_x
        offset_y = anchors[1][1] - anchor_y

        matches_anchors = anchors.all? do |id, (expected_x, expected_y)|
            x, y = transform.call(*local_coordinates.fetch(id))
            [x + offset_x, y + offset_y] == [expected_x, expected_y]
        end
        next unless matches_anchors

        target_x, target_y = transform.call(*local_coordinates.fetch(2026))
        solutions << [target_x + offset_x, target_y + offset_y]
    end
end

raise "Could not uniquely align the grid" unless solutions.size == 1

puts "2026: #{solutions.first.join(',')}"
