input = File.readlines("input.txt", chomp: true)
seed = input[0][6..]
start = input[1][16..].to_i + 100_000_000_000_000
length = input[2][17..].to_i

char_at = lambda do |index|
    while index >= seed.length
        q = index - seed.length
        z = (Integer.sqrt(8 * q + 1) - 1) / 2 + 1
        previous_length = seed.length + (z - 1) * z / 2
        index = 2 * z - 2 - (index - previous_length)
    end

    seed[index]
end

password = (0...length).map { |i| char_at.call(start - 1 + i) }.join
puts password
