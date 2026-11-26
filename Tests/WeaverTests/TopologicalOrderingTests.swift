import Testing
@testable import Weaver

@Suite("TopologicalOrdering")
struct TopologicalOrderingTests {
    private func ordering(_ graph: [String: [String]]) -> TopologicalOrdering<String> {
        TopologicalOrdering(graph.keys, parents: { graph[$0] ?? [] }, by: <)
    }

    @Test("Each node comes after its parents, ties broken smallest first")
    func diamond() {
        let result = ordering(["a": [], "c": ["a"], "b": ["a"], "d": ["b", "c"]])
        #expect(result.order == ["a", "b", "c", "d"])
        #expect(result.unsortable.isEmpty)
    }

    @Test("The order doesn't depend on the order nodes are supplied in")
    func inputOrderIndependent() {
        let graph = ["r": [], "x": ["r"], "y": ["r"], "z": ["r"], "w": ["x", "z"]]
        let expected = ["r", "x", "y", "z", "w"]
        for keys in [["w", "z", "y", "x", "r"], ["r", "x", "y", "z", "w"], ["y", "w", "r", "z", "x"]] {
            #expect(TopologicalOrdering(keys, parents: { graph[$0] ?? [] }, by: <).order == expected)
        }
    }

    @Test("Parents outside the node set are ignored")
    func subgraph() {
        let result = TopologicalOrdering(["b", "c"], parents: { $0 == "c" ? ["b", "missing"] : ["a"] }, by: <)
        #expect(result.order == ["b", "c"])
    }

    @Test("Duplicate nodes and duplicate parent links count once")
    func duplicates() {
        let result = TopologicalOrdering(["a", "b", "a"], parents: { $0 == "b" ? ["a", "a"] : [] }, by: <)
        #expect(result.order == ["a", "b"])
    }

    @Test("A cycle and everything downstream of it is reported, not looped on")
    func cycle() {
        let graph = ["a": [], "b": ["a", "c"], "c": ["b"], "d": ["c"]]
        let result = ordering(graph)
        #expect(result.order == ["a"])
        #expect(result.unsortable == ["b", "c", "d"])
        #expect(Set(result.order).union(result.unsortable) == Set(graph.keys))
    }

    @Test("A self-loop is unsortable")
    func selfLoop() {
        let result = ordering(["a": ["a"]])
        #expect(result.order.isEmpty)
        #expect(result.unsortable == ["a"])
    }

    @Test("An empty graph orders to nothing")
    func empty() {
        #expect(ordering([:]).order.isEmpty)
    }

    @Test("The caller's ordering decides ties: reversing it reverses the order of ready nodes")
    func customTieBreak() {
        let graph = ["a": [], "c": ["a"], "b": ["a"], "d": ["b", "c"]]
        #expect(TopologicalOrdering(graph.keys, parents: { graph[$0] ?? [] }, by: >).order == ["a", "c", "b", "d"])
    }

    @Test("Comparable nodes default to smallest first")
    func comparableDefault() {
        let graph = [3: [1], 2: [1], 1: []]
        #expect(TopologicalOrdering(graph.keys, parents: { graph[$0] ?? [] }) == TopologicalOrdering(graph.keys, parents: { graph[$0] ?? [] }, by: <))
        #expect(TopologicalOrdering(graph.keys, parents: { graph[$0] ?? [] }).order == [1, 2, 3])
    }
}
