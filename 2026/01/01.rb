a = File.readlines("input.txt").map(&:to_i).tally.sort_by(&:last).map(&:first)

p a[-3..].inject(&:*)
p a[0..2].inject(&:*)
