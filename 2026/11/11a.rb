filename = ARGV.fetch(0, File.join(__dir__, "input.txt"))
acc = 2026

File.readlines(filename, chomp: true).each do |line|
  match = line.match(/\Aacc = (?:acc \+ (-?\d+)|(-?\d+) - acc)(?: if acc ([<>]) (-?\d+))?\z/)
  raise "Invalid instruction: #{line}" unless match

  add_value, subtract_from, comparison, threshold = match.captures
  condition_met = case comparison
                  when "<" then acc < threshold.to_i
                  when ">" then acc > threshold.to_i
                  else true
                  end
  next unless condition_met

  acc = if add_value
          acc + add_value.to_i
        else
          subtract_from.to_i - acc
        end
end

puts acc

# Copilot Fusion (gpt-6-luna) • 0.5 credits • 29s