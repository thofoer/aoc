TREE = File.readlines("input.txt").map{ it.scan(/(...): (.*)/)}
           .flatten(1)
           .map{|node, neighbours| [node, neighbours.split]}
           .to_h

def solve(node, target)
    return 1 if node == target
    TREE[node].map{solve(it, target)}.sum
end

puts solve("you", "out")
