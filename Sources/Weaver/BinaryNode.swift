import Foundation

/// A reference-type binary tree node for manual tree construction and traversal.
public final class BinaryNode<T> {
    public var value: T
    public var left: BinaryNode<T>?
    public var right: BinaryNode<T>?
    
    /// Initializes a binary node with a value and optional left and right child nodes.
    public init(value: T, left: BinaryNode<T>? = nil, right: BinaryNode<T>? = nil) {
        self.value = value
        self.left = left
        self.right = right
    }
    
    /// Returns `true` if this node has no left or right children.
    public var isLeaf: Bool {
        left == nil && right == nil
    }
    
    /// Total number of nodes in the subtree rooted at this node.
    public var count: Int {
        1 + (left?.count ?? 0) + (right?.count ?? 0)
    }
    
    /// Maximum depth (height) of the subtree rooted at this node. A leaf node has depth 1.
    public var depth: Int {
        1 + max(left?.depth ?? 0, right?.depth ?? 0)
    }
    
    /// Balance factor of this node, defined as `leftDepth - rightDepth`.
    public var balanceFactor: Int {
        (left?.depth ?? 0) - (right?.depth ?? 0)
    }
    
    /// Checks whether the subtree rooted at this node is balanced (balance factor between -1 and 1 recursively).
    public var isBalanced: Bool {
        abs(balanceFactor) <= 1 && (left?.isBalanced ?? true) && (right?.isBalanced ?? true)
    }
    
    // MARK: - Traversals
    
    /// Performs an in-order traversal (left, current, right) invoking the given closure for each value.
    public func traverseInOrder(_ visit: (T) -> Void) {
        left?.traverseInOrder(visit)
        visit(value)
        right?.traverseInOrder(visit)
    }
    
    /// Returns the values of the subtree in in-order sequence.
    public func inOrder() -> [T] {
        var result: [T] = []
        traverseInOrder { result.append($0) }
        return result
    }
    
    /// Performs a pre-order traversal (current, left, right) invoking the given closure for each value.
    public func traversePreOrder(_ visit: (T) -> Void) {
        visit(value)
        left?.traversePreOrder(visit)
        right?.traversePreOrder(visit)
    }
    
    /// Returns the values of the subtree in pre-order sequence.
    public func preOrder() -> [T] {
        var result: [T] = []
        traversePreOrder { result.append($0) }
        return result
    }
    
    /// Performs a post-order traversal (left, right, current) invoking the given closure for each value.
    public func traversePostOrder(_ visit: (T) -> Void) {
        left?.traversePostOrder(visit)
        right?.traversePostOrder(visit)
        visit(value)
    }
    
    /// Returns the values of the subtree in post-order sequence.
    public func postOrder() -> [T] {
        var result: [T] = []
        traversePostOrder { result.append($0) }
        return result
    }
    
    // MARK: - Rotations
    
    /// Performs a right rotation on this node and returns the new subtree root.
    @discardableResult
    public func rotatedRight() -> BinaryNode<T> {
        guard let newRoot = self.left else { return self }
        self.left = newRoot.right
        newRoot.right = self
        return newRoot
    }
    
    /// Performs a left rotation on this node and returns the new subtree root.
    @discardableResult
    public func rotatedLeft() -> BinaryNode<T> {
        guard let newRoot = self.right else { return self }
        self.right = newRoot.left
        newRoot.left = self
        return newRoot
    }
}

// MARK: - BST Insertion

extension BinaryNode where T: Comparable {
    /// Inserts a new value into the binary search tree rooted at this node.
    public func insert(_ newValue: T) {
        if newValue < value {
            if let left = left {
                left.insert(newValue)
            } else {
                left = BinaryNode(value: newValue)
            }
        } else {
            if let right = right {
                right.insert(newValue)
            } else {
                right = BinaryNode(value: newValue)
            }
        }
    }
}
