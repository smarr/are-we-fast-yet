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

import '../som/vector.dart';
import 'basic_block.dart';
import 'basic_block_edge.dart';

/// A simple class simulating the concept of
/// a control flow graph.
///
/// CFG maintains a list of nodes, plus a start node.
/// That's it.
///
/// @author rhundt
final class ControlFlowGraph {
  final Vector<BasicBlock> basicBlocks = Vector<BasicBlock>();
  BasicBlock? startNode;
  final Vector<BasicBlockEdge> _edgeList = Vector<BasicBlockEdge>();

  BasicBlock createNode(int name) {
    BasicBlock node;
    if (basicBlocks.at(name) != null) {
      node = basicBlocks.at(name)!;
    } else {
      node = BasicBlock(name);
      basicBlocks.atPut(name, node);
    }

    if (getNumNodes() == 1) {
      startNode = node;
    }
    return node;
  }

  void addEdge(BasicBlockEdge edge) {
    _edgeList.append(edge);
  }

  int getNumNodes() {
    return basicBlocks.size();
  }
}
