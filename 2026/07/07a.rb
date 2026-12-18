rules = File.readlines(ARGV.fetch(0, "input.txt"), chomp: true)

NODES = {}
EQUATIONS = []
LOCATIONS = {}
SOLVER_STATE = { solved: false }

def add_coefficient(coefficients, node, value)
    coefficients[node] = coefficients.fetch(node, 0) + value
    coefficients.delete(node) if coefficients[node].zero?
end

def solve_locations
    return if SOLVER_STATE[:solved]

    degree = Hash.new(0)
    EQUATIONS.each do |coefficients, _|
        coefficients.each_key { |node| degree[node] += 1 }
    end

    nodes = NODES.keys.sort_by { |node| [node == "X" ? 1 : 0, degree[node], node] }
    column_for = nodes.each_with_index.to_h
    rows = EQUATIONS.map do |coefficients, right_hand_side|
        row = {}
        coefficients.each do |node, value|
            row[column_for.fetch(node)] = Rational(value)
        end
        [row, Rational(right_hand_side[0]), Rational(right_hand_side[1])]
    end

    pivot_rows = {}
    pivot_row = 0

    nodes.each do |node|
        column = column_for.fetch(node)
        candidates = (pivot_row...rows.length).select do |row_index|
            rows[row_index][0].key?(column)
        end
        next if candidates.empty?

        selected_row = candidates.min_by { |row_index| rows[row_index][0].length }
        rows[pivot_row], rows[selected_row] = rows[selected_row], rows[pivot_row]

        coefficients, x_value, y_value = rows[pivot_row]
        pivot = coefficients.fetch(column)
        pivot_coefficients = coefficients.transform_values { |value| value / pivot }
        pivot_x = x_value / pivot
        pivot_y = y_value / pivot
        rows[pivot_row] = [pivot_coefficients, pivot_x, pivot_y]

        rows.each_with_index do |row, row_index|
            next if row_index == pivot_row

            other_coefficients, other_x, other_y = row
            factor = other_coefficients.delete(column)
            next if factor.nil? || factor.zero?

            pivot_coefficients.each do |other_column, value|
                next if other_column == column

                reduced = other_coefficients.fetch(other_column, 0) - factor * value
                if reduced.zero?
                    other_coefficients.delete(other_column)
                else
                    other_coefficients[other_column] = reduced
                end
            end

            rows[row_index] = [
                other_coefficients,
                other_x - factor * pivot_x,
                other_y - factor * pivot_y
            ]
        end

        pivot_rows[column] = pivot_row
        pivot_row += 1
        break if pivot_row == rows.length
    end

    inconsistent = rows.any? do |coefficients, x_value, y_value|
        coefficients.empty? && (!x_value.zero? || !y_value.zero?)
    end
    raise "Location instructions are inconsistent" if inconsistent

    nodes.each do |node|
        column = column_for.fetch(node)
        next unless pivot_rows.key?(column)

        coefficients, x_value, y_value = rows[pivot_rows.fetch(column)]
        next unless coefficients.keys.all? { |other_column| pivot_rows.key?(other_column) }

        LOCATIONS[node] = Complex(x_value, y_value)
    end

    SOLVER_STATE[:solved] = true
end

def get(node)
    raise KeyError, "Unknown location: #{node}" unless NODES.key?(node)

    solve_locations
    LOCATIONS[node]
end

rules.each do |line|
    if match = line.match(/\A(.+) is at ([+-]?\d+),([+-]?\d+)\z/)
        name, x, y = match.captures
        NODES[name] = true
        EQUATIONS << [{ name => 1 }, [x.to_i, y.to_i]]
    elsif match = line.match(/\A(.+) is ([+-]?\d+),([+-]?\d+) from (.+)\z/)
        name, dx, dy, reference = match.captures
        NODES[name] = NODES[reference] = true
        coefficients = {}
        add_coefficient(coefficients, name, 1)
        add_coefficient(coefficients, reference, -1)
        EQUATIONS << [coefficients, [dx.to_i, dy.to_i]]
    elsif match = line.match(/\A(.+) is between (.+) and (.+)\z/)
        name, first, second = match.captures
        NODES[name] = NODES[first] = NODES[second] = true
        coefficients = {}
        add_coefficient(coefficients, name, 2)
        add_coefficient(coefficients, first, -1)
        add_coefficient(coefficients, second, -1)
        EQUATIONS << [coefficients, [0, 0]]
    else
        raise "Unrecognized location instruction: #{line}"
    end
end

def format_location(location)
    number = ->(value) { value.denominator == 1 ? value.numerator : value }
    "#{number.call(location.real)},#{number.call(location.imag)}"
end

shovel = get("SHOVEL")
raise "The coordinates of SHOVEL are not uniquely determined" unless shovel

x = get("X")
raise "The coordinates of X are not uniquely determined" unless x

puts "Part 1: #{format_location(shovel)}"
puts "Part 2: #{format_location(x)}"

NODES.keys.sort.each do |node|
    location = get(node)
    puts "#{node}: #{location ? format_location(location) : "undetermined"}"
end
