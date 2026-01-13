GRAPH = File.readlines("input.txt").map{ it.scan(/(...): (.*)/)}
           .flatten(1)
           .map{|node, neighbours| [node, neighbours.split]}
           .to_h
GRAPH.default_proc = lambda{|h,k| h[k]=[]}

def parents(n) = GRAPH.select{|k,v| v.include?(n)}.map(&:first)

def children(node)
    queue = [node]
    visited = Set.new

    until queue.empty?
        n = queue.pop
        next if visited.include?(n)
        visited << n        
        queue.concat(GRAPH[n])       
    end
    visited
end

def solve(start, target)
    children = children(start)

    pathcount = Hash.new{|h,k| h[k] = 0 unless children.include?(k)}
    pathcount[start] = 1
    visited = Set.new
    queue = GRAPH[start].dup

    until queue.empty?
        n = queue.shift
        next if visited.include?(n)
        
        counts = parents(n).map{pathcount[it]}
        next if counts.any?(nil)          
            
        pathcount[n] = counts.sum
        visited << n
        queue.concat(GRAPH[n])
    end
    pathcount[target]
end

paths = [["svr", "fft", "dac", "out"], ["svr", "dac", "fft", "out"]]

puts paths.map{it.each_cons(2).map{solve(*it)}}.sum{it.reduce(&:*)}
