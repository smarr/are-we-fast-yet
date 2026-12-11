import '../som/vector.dart';
import 'basic_block.dart';
import 'simple_loop.dart';

/// class UnionFindNode
///
/// The algorithm uses the Union/Find algorithm to collapse
/// complete loops into a single node. These nodes and the
/// corresponding functionality are implemented with this class
final class UnionFindNode {
  UnionFindNode? _parent;
  BasicBlock? bb;
  SimpleLoop? loop;
  int dfsNumber = 0;

  // Initialize this node.
  //
  void initNode(BasicBlock bb, int dfsNumber) {
    _parent = this;
    this.bb = bb;
    this.dfsNumber = dfsNumber;
    loop = null;
  }

  // Union/Find Algorithm - The find routine.
  //
  // Implemented with Path Compression (inner loops are only
  // visited and collapsed once, however, deep nests would still
  // result in significant traversals).
  //
  UnionFindNode findSet() {
    final nodeList = Vector<UnionFindNode>();

    var node = this;
    while (node != node._parent) {
      if (node._parent != node._parent!._parent) {
        nodeList.append(node);
      }
      node = node._parent!;
    }

    // Path Compression, all nodes' parents point to the 1st level parent.
    nodeList.forEach((iter) => iter.union(_parent!));
    return node;
  }

  // Union/Find Algorithm - The union routine.
  //
  // Trivial. Assigning parent pointer is enough,
  // we rely on path compression.
  //
  void union(UnionFindNode basicBlock) {
    _parent = basicBlock;
  }
}
