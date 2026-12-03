grid = File.readlines("input.txt", chomp: true)

W, H  = grid.size, grid[0].size
TREES = Set.new

W.times do |y|
  H.times do |x|    
    TREES << Complex(x,y) if grid[y][x] == ?#
  end
end

def squares(pos)
    c = 0
    max = [W-pos.real, H-pos.imag].min
    (1..max).each do |d|        
        if TREES.include?(pos+Complex(d, d)) && 
           TREES.include?(pos+Complex(0, d)) && 
           TREES.include?(pos+Complex(d, 0)) 
            c += 1             
        end    
    end
    c
end

def squares2(pos)
    c = 0
    (-(H-1)..(H-1)).each do |dx|
        (-(W-1)..(W-1)).each do |dy|
            next if dx == 0 && dy == 0

            side = Complex(dx, dy)
            perpendicular = Complex(-dy, dx)
            adjacent1 = pos + side
            adjacent2 = pos + perpendicular
            opposite = pos + side + perpendicular

            if TREES.include?(adjacent1) &&
               TREES.include?(adjacent2) &&
               TREES.include?(opposite)
                corners = [pos, adjacent1, adjacent2, opposite]
                c += 1 if pos == corners.min_by { |corner| [corner.imag, corner.real] }
            end
        end
    end
    c
end

puts "Teil 1: #{TREES.map {|pos| squares(pos) }.sum}"
puts "Teil 2: #{TREES.map {|pos| squares2(pos) }.sum}"

## Teil 2: gpt-6 luna, 69 sec, 134k input tokens, 6k output tokens, 0.7 credits
