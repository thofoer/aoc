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

reachable = { 0 => true }
queue = [0]
head = 0

while head < queue.length
  value = queue[head]
  head += 1

  ops.each do |op|
    next_value = op.call(value)

    # Ein ungültiger Druck lässt die Anzeige unverändert.
    next_value = value if next_value > 9999

    next if reachable.key?(next_value)

    reachable[next_value] = true
    queue << next_value
  end
end

p reachable.keys.sum

## Teil 2: gpt-6 luna, 18 sec, 24k input tokens, 2k output tokens, 0.2 credits