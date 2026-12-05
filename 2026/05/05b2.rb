ops = File.read("input.txt").split.map do |op|
    num = op[/\d+/].to_i
    case op
        when /\[\d\]/     then ->(z) { z*10 + num }
        when /\[\*\d\]/   then ->(z) { z * num }
        when /\[\/\d\]/   then ->(z) { z / num }
        when /\[\d->\d\]/ then ->(z) { z.to_s.gsub(op[1], op[4]).to_i }
        when "[oct]"      then ->(z) { z.to_s(8).to_i }
        when "[bksp]"     then ->(z) { z / 10 }
    end     
end

visited = Set[0]
queue = [0]

until queue.empty?
  value = queue.pop

  ops.each do |op|
    nextval = [op.call(value), 9999].min        
    next if visited.include?(nextval)

    visited << nextval
    queue << nextval
  end
end

p visited.sum
