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

p (1..3).flat_map{|c| ops.repeated_permutation(c)
                         .map{|t| t.inject(0){|a,e| e.(a) }}}
                         .uniq
                         .sum
