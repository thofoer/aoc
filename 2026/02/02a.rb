i = File.read("input.txt").chars
a = "roygbv".chars.cycle
s = 0
l = ?r

i.each do |c|
    if l == c
        s += 6
        next
    end    
    
    while a.peek != c
        a.next
        s += 1
    end
    l = c
end

p s