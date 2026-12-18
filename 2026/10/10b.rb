require 'set'
require 'pairing_heap'

PrioQueue = PairingHeap::MinPriorityQueue

filename = ARGV[0] || '2026/10/input.txt'

mazes = File.read(filename).strip.split(/\r?\n\r?\n/)

DIRECTIONS = [[-1, 0], [1, 0], [0, -1], [0, 1]]

def minimum_broadcast_instructions(maze)
  open_cells = {}
  shelters = Set.new
  starts = []

  maze.lines.each_with_index do |line, y|
    line.chomp.chars.each_with_index do |cell, x|
      next if cell == '#'

      open_cells[[x, y]] = true
      shelters << [x, y] if cell == 'S'
      starts << [x, y] if cell == '@'
    end
  end

  positions = lambda do |position, direction|
    dx, dy = direction
    candidate = [position[0] + dx, position[1] + dy]
    open_cells.key?(candidate) ? candidate : position
  end

  state_key = lambda { |robots| robots.map { |x, y| "#{x},#{y}" }.join(';') }
  start_state = starts.sort_by { |p| [p[1], p[0]] }
  start_key = state_key.call(start_state)

  goal = lambda do |robots|
    robots.length == starts.length &&
      robots.uniq.length == starts.length &&
      robots.all? { |position| shelters.include?(position) }
  end
  shelters = shelters.to_a

  shelter_distances = shelters.map do |start|
    distances = { start => 0 }
    queue = [start]
    read_index = 0

    until read_index >= queue.length
      position = queue[read_index]
      read_index += 1
      DIRECTIONS.each do |dx, dy|
        next_position = [position[0] + dx, position[1] + dy]
        next if distances.key?(next_position) || !open_cells.key?(next_position)

        distances[next_position] = distances[position] + 1
        queue << next_position
      end
    end

    distances
  end

  hungarian = lambda do |cost|
    size = cost.length
    u = Array.new(size + 1, 0)
    v = Array.new(size + 1, 0)
    p = Array.new(size + 1, 0)
    way = Array.new(size + 1, 0)

    (1..size).each do |i|
      p[0] = i
      column = 0
      minv = Array.new(size + 1, Float::INFINITY)
      used = Array.new(size + 1, false)

      until false
        used[column] = true
        row = p[column]
        delta = Float::INFINITY
        next_column = 0

        (1..size).each do |j|
          next if used[j]
          current = cost[row - 1][j - 1] - u[row] - v[j]
          minv[j] = current if current < minv[j]
          if minv[j] < delta
            delta = minv[j]
            next_column = j
          end
        end

        (0..size).each do |j|
          if used[j]
            u[p[j]] += delta
            v[j] -= delta
          else
            minv[j] -= delta
          end
        end

        column = next_column
        break if p[column].zero?
      end

      until false
        previous_column = way[column]
        p[column] = p[previous_column]
        column = previous_column
        break if column.zero?
      end
    end

    -v[0]
  end

  heuristic = lambda do |robots|
    cost = robots.map do |robot|
      shelters.each_index.map do |index|
        shelter_distances[index][robot] || Float::INFINITY
      end
    end
    sum_lower_bound = (hungarian.call(cost).to_f / robots.length).ceil
    max_lower_bound = robots.map do |robot|
      shelters.each_index.map do |index|
        shelter_distances[index][robot] || Float::INFINITY
      end.min
    end.max
    [sum_lower_bound, max_lower_bound].max
  end

  queue = PrioQueue.new
  queue.push [start_state, 0], heuristic.call(start_state)
  seen = { start_key => 0 }

  until queue.empty?
    state, = queue.pop_with_priority
    robots, instructions = state
    DIRECTIONS.each do |direction|
      next_robots = robots.map { |position| positions.call(position, direction) }
                        .sort_by { |p| [p[1], p[0]] }
      next_key = state_key.call(next_robots)
      next_instructions = instructions + 1
      next if seen.key?(next_key) && seen[next_key] <= next_instructions

      seen[next_key] = next_instructions
      return next_instructions if goal.call(next_robots)

      priority = next_instructions + heuristic.call(next_robots)
      queue.push [next_robots, next_instructions], priority
    end
  end

  nil
end

results = mazes.map { |maze| minimum_broadcast_instructions(maze) }

puts results.join(' ')
puts results.compact.inject(1, :*)

# Copilot Fusion (mai-code-2-flash), input token 637k, output topken 7k, 2 credits - 16m 27s