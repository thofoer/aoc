Room = Struct.new(:recursive, :distances)

def parse_rooms(path)
  blocks = File.read(path).split(/\r?\n(?:[ \t]*\r?\n)+/).reject(&:empty?)
  raise "Unexpected room data format" unless (blocks.length % 3).zero?

  rooms = {}
  blocks.each_slice(3) do |header, recursive_block, floor_block|
    match = /\ARoom "(.+)":\z/.match(header)
    raise "Invalid room header: #{header}" unless match

    name = match[1]
    recursive = recursive_block.lines.map(&:chomp)
    floor = floor_block.lines.map(&:chomp)
    validate_grid!(recursive, "recursive map for #{name}")
    validate_grid!(floor, "floor map for #{name}")
    raise "Room maps must have equal dimensions" unless recursive.length == floor.length

    rooms[name] = Room.new(recursive, room_distances(floor, name))
  end

  rooms
end

def validate_grid!(grid, description)
  raise "Empty #{description}" if grid.empty?
  width = grid.first.length
  raise "Invalid #{description}" unless grid.all? { |row| row.length == width }
  raise "Non-square #{description}" unless grid.length == width
end

def room_distances(floor, name)
  size = floor.length
  raise "Invalid floor map for #{name}" unless floor.all? { |row| row.match?(/\A[.#]+\z/) }
  sides = [
    (0...size).map { |col| [0, col] },
    (0...size).map { |row| [row, size - 1] },
    (0...size).map { |col| [size - 1, col] },
    (0...size).map { |row| [row, 0] }
  ]
  ports = sides.map do |cells|
    openings = cells.select { |row, col| floor[row][col] == "." }
    raise "Room #{name} must have one doorway on each side" unless openings.length == 1

    openings.first
  end

  ports.map do |start|
    distances = Array.new(size) { Array.new(size) }
    queue = [start]
    distances[start[0]][start[1]] = 0
    head = 0
    while head < queue.length
      row, col = queue[head]
      head += 1
      next_distance = distances[row][col] + 1
      [[row - 1, col], [row + 1, col], [row, col - 1], [row, col + 1]].each do |next_row, next_col|
        next unless next_row.between?(0, size - 1) && next_col.between?(0, size - 1)
        next unless floor[next_row][next_col] == "." && distances[next_row][next_col].nil?

        distances[next_row][next_col] = next_distance
        queue << [next_row, next_col]
      end
    end
    ports.map { |row, col| distances[row][col] }
  end
end

def heap_push(heap, item)
  index = heap.length
  heap << item
  while index.positive?
    parent = (index - 1) / 2
    break if heap[parent][0] <= item[0]

    heap[index] = heap[parent]
    index = parent
  end
  heap[index] = item
end

def heap_pop(heap)
  first = heap[0]
  last = heap.pop
  unless heap.empty?
    index = 0
    while (child = index * 2 + 1) < heap.length
      child += 1 if child + 1 < heap.length && heap[child + 1][0] < heap[child][0]
      break if heap[child][0] >= last[0]

      heap[index] = heap[child]
      index = child
    end
    heap[index] = last
  end
  first
end

def distances_from(grid, tables, start_port, target_ports)
  height = grid.length
  width = grid.first.length
  state_count = height * width * 4
  distances = Array.new(state_count)
  heap = []
  start_row, start_col, start_side = start_port
  start_state = (start_row * width + start_col) * 4 + start_side
  target_sides = target_ports.each_with_index.to_h do |(row, col, side), direction|
    [(row * width + col) * 4 + side, direction]
  end
  results = Array.new(4)
  distances[start_state] = 0
  heap_push(heap, [0, start_state])

  until heap.empty?
    distance, state = heap_pop(heap)
    next unless distances[state] == distance

    if target_sides.key?(state)
      direction = target_sides[state]
      results[direction] = distance
      break if results.none?(&:nil?)
    end

    room_index, side = state.divmod(4)
    row, col = room_index.divmod(width)

    inner_distances = tables.fetch(grid[row][col]) do
      raise "Missing distance table for room #{grid[row][col]}"
    end
    4.times do |next_side|
      cost = inner_distances[side][next_side]
      next if next_side == side || cost.nil?

      next_state = room_index * 4 + next_side
      candidate = distance + cost
      if distances[next_state].nil? || candidate < distances[next_state]
        distances[next_state] = candidate
        heap_push(heap, [candidate, next_state])
      end
    end

    next_row, next_col, opposite =
      case side
      when 0 then [row - 1, col, 2]
      when 1 then [row, col + 1, 3]
      when 2 then [row + 1, col, 0]
      else [row, col - 1, 1]
      end
    next unless next_row.between?(0, height - 1) && next_col.between?(0, width - 1)

    next_state = (next_row * width + next_col) * 4 + opposite
    candidate = distance + 1
    if distances[next_state].nil? || candidate < distances[next_state]
      distances[next_state] = candidate
      heap_push(heap, [candidate, next_state])
    end
  end

  results
end

def composed_distances(grid, tables)
  size = grid.length
  center = size / 2
  ports = [
    [0, center, 0],
    [center, size - 1, 1],
    [size - 1, center, 2],
    [center, 0, 3]
  ]

  ports.map do |start_port|
    distances_from(grid, tables, start_port, ports)
  end
end

input_path = ARGV[0] || File.join(__dir__, "input.txt")
expansions = Integer(ENV.fetch("EXPANSIONS", "8"))
raise "EXPANSIONS must be non-negative" if expansions.negative?

rooms = parse_rooms(input_path)
rooms.each do |name, room|
  room.recursive.each do |row|
    row.each_char do |child|
      raise "Unknown room type #{child} in room #{name}" unless rooms.key?(child)
    end
  end
end

tables = rooms.transform_values(&:distances)
expansions.times do
  tables = rooms.to_h do |name, room|
    [name, composed_distances(room.recursive, tables)]
  end
end

root = rooms.fetch("T") { raise 'Missing recursive room "T"' }
answer = composed_distances(root.recursive, tables)[3][1]
puts "Part 1: #{answer}"