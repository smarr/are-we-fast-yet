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

import 'dart:math' show max;

import '../som/vector.dart';
import 'basic_block.dart';
import 'simple_loop.dart';

/// LoopStructureGraph
///
/// Maintain loop structure for a given CFG.
///
/// Two values are maintained for this loop graph, depth, and nesting level.
/// For example:
///
/// loop        nesting level    depth
///----------------------------------------
/// loop-0      2                0
///   loop-1    1                1
///   loop-3    1                1
///     loop-2  0                2
///
/// @author rhundt
final class LoopStructureGraph {
  final SimpleLoop _root;
  final Vector<SimpleLoop> _loops;
  int _loopCounter;

  LoopStructureGraph()
    : _loopCounter = 0,
      _loops = Vector<SimpleLoop>(),
      _root = SimpleLoop(null, true) {
    _root.setNestingLevel(0);
    _root.counter = _loopCounter;
    _loopCounter += 1;
    _loops.append(_root);
  }

  SimpleLoop createNewLoop(BasicBlock bb, bool isReducible) {
    final loop = SimpleLoop(bb, isReducible);
    loop.counter = _loopCounter;
    _loopCounter += 1;
    _loops.append(loop);
    return loop;
  }

  void calculateNestingLevel() {
    // link up all 1st level loops to artificial root node.
    _loops.forEach((liter) {
      if (!liter.isRoot) {
        if (liter.parent == null) {
          liter.setParent(_root);
        }
      }
    });

    // recursively traverse the tree and assign levels.
    _calculateNestingLevelRec(_root, 0);
  }

  void _calculateNestingLevelRec(SimpleLoop loop, int depth) {
    loop.depthLevel = depth;
    loop.children.forEach((liter) {
      _calculateNestingLevelRec(liter, depth + 1);

      loop.setNestingLevel(max(loop.nestingLevel, 1 + liter.nestingLevel));
    });
  }

  int getNumLoops() {
    return _loops.size();
  }
}
