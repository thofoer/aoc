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
changed = true

while changed
  changed = false

  height.times do |row|
    width.times do |col|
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

      raise "No valid shape at row #{row}, column #{col}" if possible_shapes.empty?

      if possible_shapes.length != domain.length
        domains[row][col] = possible_shapes
        changed = true
      end
    end
  end
end

total_time = 0

domains.each_with_index do |row, row_index|
  row.each_with_index do |domain, col_index|
    next if domain.nil? || domain.length != 1

    shape = domain.first
    position_factor = 1 + row_index + 1000 * col_index
    total_time += PRINT_TIMES.fetch(shape) * position_factor
  end
end

puts total_time