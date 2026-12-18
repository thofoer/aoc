filename = ARGV.fetch(0, File.join(__dir__, "input.txt"))
instructions = File.readlines(filename, chomp: true).map do |line|
  match = line.match(/\Aacc = (?:acc \+ (-?\d+)|(-?\d+) - acc)(?: if acc ([<>]) (-?\d+))?\z/)
  raise "Invalid instruction: #{line}" unless match

  add_value, subtract_from, comparison, threshold = match.captures
  [
    add_value&.to_i,
    subtract_from&.to_i,
    comparison,
    threshold&.to_i
  ]
end

def reverse_interval(interval, add_value, subtract_from)
  low, high = interval
  if add_value
    [low - add_value, high - add_value]
  else
    [subtract_from - high, subtract_from - low]
  end
end

def restrict_interval(interval, comparison, threshold, condition_met)
  low, high = interval
  case [comparison, condition_met]
  when ["<", true] then high = [high, threshold - 1].min
  when ["<", false] then low = [low, threshold].max
  when [">", true] then low = [low, threshold + 1].max
  when [">", false] then high = [high, threshold].min
  end

  low <= high ? [low, high] : nil
end

def merge_intervals(intervals)
  intervals.sort_by(&:first).each_with_object([]) do |(low, high), merged|
    if !merged.empty? && low <= merged[-1][1] + 1
      merged[-1][1] = [merged[-1][1], high].max
    else
      merged << [low, high]
    end
  end
end

possible_locations = [[2026, 2026]]

instructions.reverse_each do |add_value, subtract_from, comparison, threshold|
  possible_locations = possible_locations.flat_map do |interval|
    if comparison
      changed = reverse_interval(interval, add_value, subtract_from)
      [
        restrict_interval(changed, comparison, threshold, true),
        restrict_interval(interval, comparison, threshold, false)
      ].compact
    else
      [reverse_interval(interval, add_value, subtract_from)]
    end
  end
  possible_locations = merge_intervals(possible_locations)
end

puts possible_locations.sum { |low, high| high - low + 1 }
