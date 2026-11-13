/// A node in a scene graph, with an ordered list of children and an optional parent.
@MainActor
public protocol Node: AnyObject {
    /// The type of this node's parent and children, e.g. `Node2D`.
    associatedtype Base: Node where Base.Base == Base

    /// The node this node is a child of, or `nil` if it's the top of a tree.
    var parent: Base? { get }

    /// The node's children, in draw order.
    var children: [Base] { get }

    /// Inserts `child` at `index` in this node's children, first removing it from its current parent.
    ///
    /// If `child` is already a child of this node, `index` refers to the children after it's removed.
    func insertChild(_ child: Base, at index: Int)

    /// Removes this node from its parent's children. Does nothing if the node has no parent.
    func removeFromParent()
}

extension Node {
    /// Appends `child` to this node's children, first removing it from its current parent.
    public func addChild(_ child: Base) {
        insertChild(child, at: child.parent === self ? children.count - 1 : children.count)
    }

    /// Removes all of this node's children.
    public func removeAllChildren() {
        for child in children {
            child.removeFromParent()
        }
    }

    /// Whether `node` is this node's parent, or one of its parent's ancestors.
    public func isDescendant(of node: Base) -> Bool {
        var ancestor = parent
        while let current = ancestor {
            if current === node {
                return true
            }
            ancestor = current.parent
        }
        return false
    }

    /// This node's descendants, depth-first, with each node before its children.
    ///
    /// Each node's children are read when the sequence reaches that node.
    public var descendants: some Sequence<Base> {
        sequence(state: Array(children.reversed())) { stack in
            guard let node = stack.popLast() else {
                return nil
            }
            stack.append(contentsOf: node.children.reversed())
            return node
        }
    }
}
