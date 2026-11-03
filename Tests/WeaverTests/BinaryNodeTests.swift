import Foundation
import Testing
@testable import Weaver

@Suite("BinaryNode Tests")
struct BinaryNodeTests {
    
    @Test func initDefaults() {
        let node = BinaryNode(value: 42)
        #expect(node.value == 42)
        #expect(node.left == nil)
        #expect(node.right == nil)
        #expect(node.isLeaf)
        #expect(node.count == 1)
        #expect(node.depth == 1)
    }
    
    @Test func initManualTree() {
        let leftChild = BinaryNode(value: 2)
        let rightChild = BinaryNode(value: 6)
        let root = BinaryNode(value: 4, left: leftChild, right: rightChild)
        
        #expect(root.value == 4)
        #expect(root.left?.value == 2)
        #expect(root.right?.value == 6)
        #expect(!root.isLeaf)
        #expect(root.count == 3)
        #expect(root.depth == 2)
    }
    
    @Test func treeDepth() {
        let root = BinaryNode(value: 1)
        #expect(root.depth == 1)
        
        // Linear left-skewed tree
        let n2 = BinaryNode(value: 2)
        let n3 = BinaryNode(value: 3)
        root.left = n2
        n2.left = n3
        #expect(root.depth == 3)
        #expect(root.count == 3)
        
        // Right branch with depth 2
        root.right = BinaryNode(value: 4, right: BinaryNode(value: 5))
        #expect(root.depth == 3)
        #expect(root.count == 5)
    }
    
    @Test func traversals() {
        // Construct balanced BST:
        //        4
        //      /   \
        //     2     6
        //    / \   / \
        //   1   3 5   7
        let root = BinaryNode(
            value: 4,
            left: BinaryNode(value: 2, left: BinaryNode(value: 1), right: BinaryNode(value: 3)),
            right: BinaryNode(value: 6, left: BinaryNode(value: 5), right: BinaryNode(value: 7))
        )
        
        #expect(root.inOrder() == [1, 2, 3, 4, 5, 6, 7])
        #expect(root.preOrder() == [4, 2, 1, 3, 6, 5, 7])
        #expect(root.postOrder() == [1, 3, 2, 5, 7, 6, 4])
        
        // Test visitor methods
        var inOrderVisited: [Int] = []
        root.traverseInOrder { inOrderVisited.append($0) }
        #expect(inOrderVisited == [1, 2, 3, 4, 5, 6, 7])
        
        var preOrderVisited: [Int] = []
        root.traversePreOrder { preOrderVisited.append($0) }
        #expect(preOrderVisited == [4, 2, 1, 3, 6, 5, 7])
        
        var postOrderVisited: [Int] = []
        root.traversePostOrder { postOrderVisited.append($0) }
        #expect(postOrderVisited == [1, 3, 2, 5, 7, 6, 4])
    }
    
    @Test func nodeInsertion() {
        let root = BinaryNode(value: 10)
        
        root.insert(5)
        root.insert(15)
        root.insert(3)
        root.insert(7)
        root.insert(12)
        root.insert(18)
        
        #expect(root.count == 7)
        #expect(root.depth == 3)
        #expect(root.inOrder() == [3, 5, 7, 10, 12, 15, 18])
        #expect(root.left?.value == 5)
        #expect(root.right?.value == 15)
        #expect(root.left?.left?.value == 3)
        #expect(root.left?.right?.value == 7)
        #expect(root.right?.left?.value == 12)
        #expect(root.right?.right?.value == 18)
    }
    
    @Test func balancingAndRotations() {
        // Balanced tree
        let balanced = BinaryNode(
            value: 2,
            left: BinaryNode(value: 1),
            right: BinaryNode(value: 3)
        )
        #expect(balanced.balanceFactor == 0)
        #expect(balanced.isBalanced)
        
        // Left-skewed tree: 10 -> left 5 -> left 2
        let leftSkewed = BinaryNode(
            value: 10,
            left: BinaryNode(value: 5, left: BinaryNode(value: 2))
        )
        #expect(leftSkewed.balanceFactor == 2)
        #expect(!leftSkewed.isBalanced)
        
        // Right rotation should rebalance: new root 5 with left 2, right 10
        let rotatedRootAfterRight = leftSkewed.rotatedRight()
        #expect(rotatedRootAfterRight.value == 5)
        #expect(rotatedRootAfterRight.left?.value == 2)
        #expect(rotatedRootAfterRight.right?.value == 10)
        #expect(rotatedRootAfterRight.isBalanced)
        #expect(rotatedRootAfterRight.inOrder() == [2, 5, 10])
        
        // Right-skewed tree: 2 -> right 5 -> right 10
        let rightSkewed = BinaryNode(
            value: 2,
            right: BinaryNode(value: 5, right: BinaryNode(value: 10))
        )
        #expect(rightSkewed.balanceFactor == -2)
        #expect(!rightSkewed.isBalanced)
        
        // Left rotation should rebalance: new root 5 with left 2, right 10
        let rotatedRootAfterLeft = rightSkewed.rotatedLeft()
        #expect(rotatedRootAfterLeft.value == 5)
        #expect(rotatedRootAfterLeft.left?.value == 2)
        #expect(rotatedRootAfterLeft.right?.value == 10)
        #expect(rotatedRootAfterLeft.isBalanced)
        #expect(rotatedRootAfterLeft.inOrder() == [2, 5, 10])
    }
    
    @Test func referenceSemantics() {
        let child = BinaryNode(value: "Initial")
        let parent = BinaryNode(value: "Root", left: child)
        
        #expect(parent.left?.value == "Initial")
        
        // Mutating through child reference reflects in parent
        child.value = "Updated"
        #expect(parent.left?.value == "Updated")
        
        // Re-parenting or modifying left pointer
        let newChild = BinaryNode(value: "Replacement")
        parent.left = newChild
        #expect(parent.left?.value == "Replacement")
        #expect(child.value == "Updated")
    }
}
