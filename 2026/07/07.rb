rules = File.readlines("input.txt", chomp: true)

MAP   = {}
RULES = {}

def get(node)
    MAP.fetch(node) { MAP[node] = RULES[node]&.call }
end

rules.each do |line|
    case line
        when /(.+) is at (\d+),(\d+)/ 
            MAP[$1] = Complex($2.to_i, $3.to_i)
        when /(.+) is (.+),(.+) from (.+)/            
            delta, z, a = Complex($2.to_i, $3.to_i), $4, $1            
            RULES[$1] = ->() {
                v = get(z)
                v.nil? ? nil : get(z)+delta                
            }
        when /(.+) is between (.+) and (.+)/
            a, b = $2, $3            
            RULES[$1] = ->() {
                v = get(a)
                w = get(b)
                v.nil? || w.nil? ? nil : (get(a) + get(b)) / 2
            }
    end
end
shovel = get("SHOVEL")
puts "Part 1: #{shovel.real},#{shovel.imag}"

xrule1  = rules.find{ it =~ /.+ is between X and .+/ }
xregex = Regexp.new(xrule1.gsub("X", ".+"))

xrule2 = rules.find{ it =~ xregex }
xnode = xrule2[/.+ is between (.+) and .+/, 1]

n = Set.new(MAP.keys + RULES.keys)
p get("QNRC")
p xnode 
#n.each do |x|
 #   puts "#{x}: #{get(x)}"
#end
