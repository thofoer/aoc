board = File.readlines(ARGV.fetch(0, "input.txt"), chomp: true)
raise "Board is empty" if board.empty?

width = board.first.length
raise "Board rows have different widths" if board.any? { |row| row.length != width }

SHAPES = {
  "|" => [:up, :down],
  "-" => [:left, :right],
  "F" => [:down, :right],
  "7" => [:down, :left],
  "L" => [:up, :right],
  "J" => [:up, :left]
}

PRINT_TIMES = {
  "|" => 2,
  "-" => 3,
  "F" => 5,
  "7" => 7,
  "L" => 11,
  "J" => 13
}

DIRECTIONS = [
  [-1, 0, :up, :down],
  [1, 0, :down, :up],
  [0, -1, :left, :right],
  [0, 1, :right, :left]
]

domains = board.map do |row|
  row.chars.map do |tile|
    if tile == "#"
      nil
    elsif tile == "."
      SHAPES.keys
    elsif SHAPES.key?(tile)
      [tile]
    else
      raise "Unknown tile: #{tile}"
    end
  end
end

height = board.length
cell_count = height * width
trace_count = domains.sum { |row| row.count { |domain| !domain.nil? } }

def propagate(domains, height, width, start_cells)
  queue = []
  queued = Array.new(height) { Array.new(width, false) }
  trail = []

  enqueue = lambda do |row, col|
    unless queued[row][col]
      queue << [row, col]
      queued[row][col] = true
    end
  end

  start_cells.each { |row, col| enqueue.call(row, col) }
  head = 0

  while head < queue.length
    row, col = queue[head]
    head += 1
    queued[row][col] = false

    domain = domains[row][col]
    next if domain.nil?

    possible_shapes = domain.select do |shape|
      connectors = SHAPES.fetch(shape)

      DIRECTIONS.all? do |row_delta, col_delta, direction, opposite|
        neighbor_row = row + row_delta
        neighbor_col = col + col_delta
        connects = connectors.include?(direction)

        if neighbor_row.negative? || neighbor_row >= height ||
           neighbor_col.negative? || neighbor_col >= width
          !connects
        else
          neighbor_domain = domains[neighbor_row][neighbor_col]
          if neighbor_domain.nil?
            !connects
          else
            neighbor_domain.any? do |neighbor_shape|
              SHAPES.fetch(neighbor_shape).include?(opposite) == connects
            end
          end
        end
      end
    end

    return [false, trail] if possible_shapes.empty?
    next if possible_shapes.length == domain.length

    trail << [row, col, domain]
    domains[row][col] = possible_shapes

    DIRECTIONS.each do |row_delta, col_delta, _, _|
      neighbor_row = row + row_delta
      neighbor_col = col + col_delta
      next if neighbor_row.negative? || neighbor_row >= height
      next if neighbor_col.negative? || neighbor_col >= width

      enqueue.call(neighbor_row, neighbor_col)
    end
  end

  [true, trail]
end

def globally_possible?(domains, height, width, trace_count)
  cell_count = height * width
  possible_edges = Array.new(cell_count) { [] }
  forced_edges = Array.new(cell_count) { [] }
  trace_ids = []

  height.times do |row|
    width.times do |col|
      domain = domains[row][col]
      next if domain.nil?

      id = row * width + col
      trace_ids << id

      [[1, 0, :down, :up], [0, 1, :right, :left]].each do |row_delta, col_delta, direction, opposite|
        neighbor_row = row + row_delta
        neighbor_col = col + col_delta
        next if neighbor_row >= height || neighbor_col >= width

        neighbor_domain = domains[neighbor_row][neighbor_col]
        next if neighbor_domain.nil?

        has_edge = domain.any? { |shape| SHAPES.fetch(shape).include?(direction) } &&
                   neighbor_domain.any? { |shape| SHAPES.fetch(shape).include?(opposite) }
        next unless has_edge

        neighbor_id = neighbor_row * width + neighbor_col
        possible_edges[id] << neighbor_id
        possible_edges[neighbor_id] << id

        forced_edge = domain.all? { |shape| SHAPES.fetch(shape).include?(direction) } &&
                      neighbor_domain.all? { |shape| SHAPES.fetch(shape).include?(opposite) }
        if forced_edge
          forced_edges[id] << neighbor_id
          forced_edges[neighbor_id] << id
        end
      end
    end
  end

  return false if trace_ids.empty?

  visited = Array.new(cell_count, false)
  queue = [trace_ids.first]
  visited[trace_ids.first] = true
  reached = 0

  until queue.empty?
    id = queue.pop
    reached += 1

    possible_edges[id].each do |neighbor_id|
      next if visited[neighbor_id]

      visited[neighbor_id] = true
      queue << neighbor_id
    end
  end

  return false unless reached == trace_count

  visited = Array.new(cell_count, false)
  trace_ids.each do |start_id|
    next if visited[start_id]

    component = [start_id]
    visited[start_id] = true
    head = 0

    while head < component.length
      id = component[head]
      head += 1

      forced_edges[id].each do |neighbor_id|
        next if visited[neighbor_id]

        visited[neighbor_id] = true
        component << neighbor_id
      end
    end

    closed_cycle = component.all? { |id| forced_edges[id].length == 2 }
    return false if closed_cycle && component.length < trace_count
  end

  true
end

def choose_cell(domains, height, width)
  choice = nil
  best_size = Float::INFINITY
  best_forced_neighbors = -1

  height.times do |row|
    width.times do |col|
      domain = domains[row][col]
      next if domain.nil? || domain.length == 1
      next if domain.length > best_size

      forced_neighbors = DIRECTIONS.count do |row_delta, col_delta, _, opposite|
        neighbor_row = row + row_delta
        neighbor_col = col + col_delta
        next false if neighbor_row.negative? || neighbor_row >= height
        next false if neighbor_col.negative? || neighbor_col >= width

        neighbor_domain = domains[neighbor_row][neighbor_col]
        !neighbor_domain.nil? &&
          neighbor_domain.all? { |shape| SHAPES.fetch(shape).include?(opposite) }
      end

      if domain.length < best_size || forced_neighbors > best_forced_neighbors
        choice = [row, col]
        best_size = domain.length
        best_forced_neighbors = forced_neighbors
      end
    end
  end

  choice
end

def solve(domains, height, width, trace_count)
  return false unless globally_possible?(domains, height, width, trace_count)

  choice = choose_cell(domains, height, width)
  return domains if choice.nil?

  row, col = choice
  original_domain = domains[row][col]

  original_domain.each do |shape|
    domains[row][col] = [shape]
    start_cells = [[row, col]]

    DIRECTIONS.each do |row_delta, col_delta, _, _|
      neighbor_row = row + row_delta
      neighbor_col = col + col_delta
      next if neighbor_row.negative? || neighbor_row >= height
      next if neighbor_col.negative? || neighbor_col >= width

      start_cells << [neighbor_row, neighbor_col]
    end

    consistent, trail = propagate(domains, height, width, start_cells)
    if consistent
      solution = solve(domains, height, width, trace_count)
      return solution if solution
    end

    trail.reverse_each do |changed_row, changed_col, previous_domain|
      domains[changed_row][changed_col] = previous_domain
    end
    domains[row][col] = original_domain
  end

  false
end

all_cells = []
height.times do |row|
  width.times { |col| all_cells << [row, col] }
end

consistent, = propagate(domains, height, width, all_cells)
raise "No valid single-circuit repair" unless consistent

solution = solve(domains, height, width, trace_count)
raise "No valid single-circuit repair" unless solution

total_time = 0

solution.each_with_index do |row, row_index|
  row.each_with_index do |domain, col_index|
    next if domain.nil?

    shape = domain.first
    position_factor = 1 + row_index + 1000 * col_index
    total_time += PRINT_TIMES.fetch(shape) * position_factor
  end
end

puts total_time
