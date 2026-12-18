input = File.readlines("input.txt", chomp: true)
password = input[0][6..]
start = input[1][16..].to_i
length = input[2][17..].to_i

z = 1

while password.length < start+length
    password += password[(z-1)...(z+z-1)].reverse
    z+=1    
end

puts password[(start-1)...(start-1+length)]
