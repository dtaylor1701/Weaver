/// A deterministic topological order of a directed graph given as nodes and their parents (Kahn's algorithm).
///
/// Whenever several nodes are ready at once, the smallest by the caller's ordering comes first, so the same graph
/// always yields the same order whatever order its nodes were supplied in.
public struct TopologicalOrdering<Node: Hashable> {
    /// Every node not on or downstream of a cycle, each after all of its parents.
    public let order: [Node]
    /// Nodes that couldn't be ordered: those on a cycle and everything downstream of one. Empty for a DAG.
    public let unsortable: Set<Node>

    /// Orders `nodes` so each comes after its `parents`.
    ///
    /// - Parameters:
    ///   - nodes: The graph's nodes. Duplicates are ignored.
    ///   - parents: A node's parents. Parents that aren't in `nodes` are ignored, so a sub-graph can be ordered on its own.
    ///   - areInIncreasingOrder: Breaks ties between nodes that are ready at the same time. It must be a strict
    ///     **total** order: if two distinct nodes compare equal, their relative order is unspecified and can differ
    ///     between processes (`Set` iteration order is seeded per process).
    /// - Complexity: O((n + e) log n) for n nodes and e parent links.
    public init(_ nodes: some Sequence<Node>, parents: (Node) -> [Node], by areInIncreasingOrder: (Node, Node) -> Bool) {
        // Rank every node once by the tie-break, so the ready queue is a min-heap of integers.
        let ranked = Array(Set(nodes)).sorted(by: areInIncreasingOrder)
        let rankOf = Dictionary(uniqueKeysWithValues: ranked.enumerated().map { ($1, $0) })

        var waitingOn = [Int](repeating: 0, count: ranked.count)
        var children = [[Int]](repeating: [], count: ranked.count)
        for (rank, node) in ranked.enumerated() {
            for parent in Set(parents(node)) {
                guard let parentRank = rankOf[parent] else { continue }
                waitingOn[rank] += 1
                children[parentRank].append(rank)
            }
        }

        var ready = Heap(waitingOn.indices.filter { waitingOn[$0] == 0 }, orientation: .min)
        var order: [Node] = []
        order.reserveCapacity(ranked.count)
        while let rank = ready.pop() {
            order.append(ranked[rank])
            for child in children[rank] {
                waitingOn[child] -= 1
                if waitingOn[child] == 0 { ready.insert(child) }
            }
        }

        self.order = order
        unsortable = Set(ranked).subtracting(order)
    }
}

extension TopologicalOrdering: Sendable where Node: Sendable {}

extension TopologicalOrdering: Equatable {}

extension TopologicalOrdering where Node: Comparable {
    /// Orders `nodes` so each comes after its `parents`, smallest ready node first.
    public init(_ nodes: some Sequence<Node>, parents: (Node) -> [Node]) {
        self.init(nodes, parents: parents, by: <)
    }
}
