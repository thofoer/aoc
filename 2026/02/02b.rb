counts = File.read("input.txt").chars.tally
colors = "roygbv".chars
position = colors.index("r")
total = 0

until counts.values.all?(&:zero?)
  available = colors.select { |color| counts.fetch(color, 0).positive? }

  next_color = available.max_by do |color|
    steps = (colors.index(color) - position) % colors.length
    steps.zero? ? colors.length : steps
  end

  steps = (colors.index(next_color) - position) % colors.length
  steps = colors.length if steps.zero?

  total += steps
  counts[next_color] -= 1
  position = colors.index(next_color)
end

p total

## gpt-6 luna, 18 sec, 32k input tokens, 2k output tokens, 0.2 credits