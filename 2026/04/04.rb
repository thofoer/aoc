file = File.exist?("input.txt") ? "input.txt" : "sample.txt"
barcodes = File.readlines(file, chomp: true)

def shortest_instructions(barcode)
  (1..barcode.length).find do |period|
    (0...period).all? do |offset|
      known = barcode.chars.each_index
        .select { |index| index % period == offset }
        .filter_map { |index| barcode[index] unless barcode[index] == "?" }
        .uniq

      known.length <= 1
    end
  end
end

puts "Teil 1: #{barcodes.sum { |barcode| shortest_instructions(barcode) }}"
puts "Teil 2: #{shortest_instructions(barcodes.join)}"

## Teil 1: mai-code-2 flash, 32 sec, 67k input tokens, 1k output tokens, 0.3 credits
