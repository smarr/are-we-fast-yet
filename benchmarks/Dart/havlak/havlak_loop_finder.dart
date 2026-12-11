// Copyright 2011 Google Inc.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import '../som/identity_dictionary.dart';
import '../som/set.dart';
import '../som/vector.dart';
import 'basic_block.dart';
import 'control_flow_graph.dart';
import 'loop_structure_graph.dart';
import 'simple_loop.dart';
import 'union_find_node.dart';

/// enum BasicBlockClass
///
/// Basic Blocks and Loops are being classified as regular, irreducible,
/// and so on. This enum contains a symbolic name for all these classifications
enum _BasicBlockClass {
  bbTop, // uninitialized
  bbNonHeader, // a regular BB
  bbReducible, // reducible loop
  bbSelf, // single BB loop
  bbIrreducible, // irreducible loop
  bbDead, // a dead BB
}

/// The Havlak loop finding algorithm.
///
/// This class encapsulates the complete finder algorithm
///
/// @author rhundt
final class HavlakLoopFinder {
  final ControlFlowGraph _cfg; // Control Flow Graph
  final LoopStructureGraph _lsg; // Loop Structure Graph

  // Marker for uninitialized nodes.
  static const int _unvisited = 0x7FFFFFFF; // Java's Integer.MAX_VALUE

  // Safeguard against pathological algorithm behavior.
  static const int _maxNonBackPreds = 32 * 1024;

  final Vector<Set<int>> _nonBackPreds = Vector<Set<int>>();
  final Vector<Vector<int>> _backPreds = Vector<Vector<int>>();
  final IdentityDictionary<BasicBlock, int> _number =
      IdentityDictionary<BasicBlock, int>();
  // Shared empty placeholders, replaced on the first findLoops call. They are
  // `List.empty()` rather than `const []` to keep the fields monomorphic.
  static final List<int> _emptyIntList = List<int>.empty();
  static final List<_BasicBlockClass> _emptyTypeList =
      List<_BasicBlockClass>.empty();
  static final List<UnionFindNode> _emptyNodeList = List<UnionFindNode>.empty();

  int _maxSize = 0;
  List<int> _header = _emptyIntList;
  List<_BasicBlockClass> _type = _emptyTypeList;
  List<int> _last = _emptyIntList;
  List<UnionFindNode> _nodes = _emptyNodeList;

  HavlakLoopFinder(this._cfg, this._lsg);

  //
  // IsAncestor
  //
  // As described in the paper, determine whether a node 'w' is a
  // "true" ancestor for node 'v'.
  //
  // Dominance can be tested quickly using a pre-order trick
  // for depth-first spanning trees. This is why DFS is the first
  // thing we run below.
  //
  bool _isAncestor(int w, int v) {
    return w <= v && v <= _last[w];
  }

  //
  // DFS - Depth-First-Search
  //
  // DESCRIPTION:
  // Simple depth first traversal along out edges with node numbering.
  //
  int _doDFS(BasicBlock currentNode, int current) {
    _nodes[current].initNode(currentNode, current);
    _number.atPut(currentNode, current);

    var lastId = current;
    final outerBlocks = currentNode.outEdges;

    for (var i = 0; i < outerBlocks.size(); i++) {
      final target = outerBlocks.at(i)!;
      if (_number.at(target) == _unvisited) {
        lastId = _doDFS(target, lastId + 1);
      }
    }

    _last[current] = lastId;
    return lastId;
  }

  void _initAllNodes() {
    // Step a:
    //   - initialize all nodes as unvisited.
    //   - depth-first traversal and numbering.
    //   - unreached BB's are marked as dead.
    //
    _cfg.basicBlocks.forEach((bb) => _number.atPut(bb, _unvisited));

    _doDFS(_cfg.startNode!, 0);
  }

  void _identifyEdges(int size) {
    // Step b:
    //   - iterate over all nodes.
    //
    //   A backedge comes from a descendant in the DFS tree, and non-backedges
    //   from non-descendants (following Tarjan).
    //
    //   - check incoming edges 'v' and add them to either
    //     - the list of backedges (backPreds) or
    //     - the list of non-backedges (nonBackPreds)
    //
    for (var w = 0; w < size; w++) {
      _header[w] = 0;
      _type[w] = _BasicBlockClass.bbNonHeader;

      final nodeW = _nodes[w].bb;
      if (nodeW == null) {
        _type[w] = _BasicBlockClass.bbDead;
      } else {
        _processEdges(nodeW, w);
      }
    }
  }

  void _processEdges(BasicBlock nodeW, int w) {
    if (nodeW.getNumPred() > 0) {
      nodeW.inEdges.forEach((nodeV) {
        final v = _number.at(nodeV)!;
        if (v != _unvisited) {
          if (_isAncestor(w, v)) {
            _backPreds.at(w)!.append(v);
          } else {
            _nonBackPreds.at(w)!.add(v);
          }
        }
      });
    }
  }

  //
  // findLoops
  //
  // Find loops and build loop forest using Havlak's algorithm, which
  // is derived from Tarjan. Variable names and step numbering has
  // been chosen to be identical to the nomenclature in Havlak's
  // paper (which, in turn, is similar to the one used by Tarjan).
  //
  void findLoops() {
    if (_cfg.startNode == null) {
      return;
    }

    final size = _cfg.getNumNodes();

    _nonBackPreds.removeAll();
    _backPreds.removeAll();
    _number.removeAll();
    if (size > _maxSize) {
      _header = List<int>.filled(size, 0);
      _type = List<_BasicBlockClass>.filled(size, _BasicBlockClass.bbTop);
      _last = List<int>.filled(size, 0);
      _nodes = List<UnionFindNode>.generate(
        size,
        (_) => UnionFindNode(),
        growable: false,
      );
      _maxSize = size;
    } else {
      for (var i = 0; i < size; ++i) {
        _nodes[i] = UnionFindNode();
      }
    }

    for (var i = 0; i < size; ++i) {
      _nonBackPreds.append(Set<int>());
      _backPreds.append(Vector<int>());
    }

    _initAllNodes();
    _identifyEdges(size);

    // Start node is root of all other loops.
    _header[0] = 0;

    // Step c:
    //
    // The outer loop, unchanged from Tarjan. It does nothing except
    // for those nodes which are the destinations of backedges.
    // For a header node w, we chase backward from the sources of the
    // backedges adding nodes to the set P, representing the body of
    // the loop headed by w.
    //
    // By running through the nodes in reverse of the DFST preorder,
    // we ensure that inner loop headers will be processed before the
    // headers for surrounding loops.
    //
    for (var w = size - 1; w >= 0; w--) {
      // this is 'P' in Havlak's paper
      final nodePool = Vector<UnionFindNode>();

      final nodeW = _nodes[w].bb;
      if (nodeW != null) {
        _stepD(w, nodePool);

        // Copy nodePool to workList.
        //
        final workList = Vector<UnionFindNode>();
        nodePool.forEach((niter) => workList.append(niter));

        if (nodePool.size() != 0) {
          _type[w] = _BasicBlockClass.bbReducible;
        }

        // work the list...
        //
        while (!workList.isEmpty()) {
          final x = workList.removeFirst()!;

          // Step e:
          //
          // Step e represents the main difference from Tarjan's method.
          // Chasing upwards from the sources of a node w's backedges. If
          // there is a node y' that is not a descendant of w, w is marked
          // the header of an irreducible loop, there is another entry
          // into this loop that avoids w.
          //

          // The algorithm has degenerated. Break and
          // return in this case.
          //
          final nonBackSize = _nonBackPreds.at(x.dfsNumber)!.size();
          if (nonBackSize > _maxNonBackPreds) {
            return;
          }
          _stepEProcessNonBackPreds(w, nodePool, workList, x);
        }

        // Collapse/Unionize nodes in a SCC to a single node
        // For every SCC found, create a loop descriptor and link it in.
        //
        if ((nodePool.size() > 0) || (_type[w] == _BasicBlockClass.bbSelf)) {
          final loop = _lsg.createNewLoop(
            nodeW,
            _type[w] != _BasicBlockClass.bbIrreducible,
          );
          _setLoopAttributes(w, nodePool, loop);
        }
      }
    } // Step c
  } // findLoops

  void _stepEProcessNonBackPreds(
    int w,
    Vector<UnionFindNode> nodePool,
    Vector<UnionFindNode> workList,
    UnionFindNode x,
  ) {
    _nonBackPreds.at(x.dfsNumber)!.forEach((iter) {
      final y = _nodes[iter];
      final ydash = y.findSet();

      if (!_isAncestor(w, ydash.dfsNumber)) {
        _type[w] = _BasicBlockClass.bbIrreducible;
        _nonBackPreds.at(w)!.add(ydash.dfsNumber);
      } else {
        if (ydash.dfsNumber != w) {
          if (!nodePool.hasSome((e) => e == ydash)) {
            workList.append(ydash);
            nodePool.append(ydash);
          }
        }
      }
    });
  }

  void _setLoopAttributes(
    int w,
    Vector<UnionFindNode> nodePool,
    SimpleLoop loop,
  ) {
    // At this point, one can set attributes to the loop, such as:
    //
    // the bottom node:
    //    iter  = backPreds[w].begin();
    //    loop bottom is: nodes[iter].node);
    //
    // the number of backedges:
    //    backPreds[w].size()
    //
    // whether this loop is reducible:
    //    type[w] != BasicBlockClass.BB_IRREDUCIBLE
    //
    _nodes[w].loop = loop;

    nodePool.forEach((node) {
      // Add nodes to loop descriptor.
      _header[node.dfsNumber] = w;
      node.union(_nodes[w]);

      // Nested loops are not added, but linked together.
      final nodeLoop = node.loop;
      if (nodeLoop != null) {
        nodeLoop.setParent(loop);
      } else {
        loop.addNode(node.bb!);
      }
    });
  }

  void _stepD(int w, Vector<UnionFindNode> nodePool) {
    _backPreds.at(w)!.forEach((v) {
      if (v != w) {
        nodePool.append(_nodes[v].findSet());
      } else {
        _type[w] = _BasicBlockClass.bbSelf;
      }
    });
  }
}
