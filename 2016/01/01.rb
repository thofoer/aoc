DIRS = [ 0-1i, 1+0i, 0+1i, -1+0i]
TURN = {?R => 1, ?L => -1}
i = 0
pos = 0+0i
visited = Set.new
visited << pos
found = false
File.read("input.txt").split(?,).each do |a|
    d, l = a.scan(/([RL])(\d+)/).flatten
    i += TURN[d]    
    l.to_i.times do 
        pos += DIRS[i%4]          
        if !found && visited.include?(pos)
                puts "Teil 2: #{pos.imag.abs + pos.real.abs}"              
                found = true
        end
        visited << pos
    end
end
puts "Teil 1: #{pos.imag.abs + pos.real.abs}"