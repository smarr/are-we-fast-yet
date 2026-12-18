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

//======================================================
// Scaffold Code
//======================================================

/*
 * The Havlak loop finding algorithm.
 *
 * @author rhundt
 */

import '../som/identity_set.dart';
import 'basic_block.dart';

/// class SimpleLoop
///
/// Basic representation of loops, a loop has an entry point,
/// one or more exit edges, a set of basic blocks, and potentially
/// an outer loop - a "parent" loop.
///
/// Furthermore, it can have any set of properties, e.g.,
/// it can be an irreducible loop, have control flow, be
/// a candidate for transformations, and what not.
final class SimpleLoop {
  final IdentitySet<BasicBlock> _basicBlocks = IdentitySet<BasicBlock>();
  final IdentitySet<SimpleLoop> children = IdentitySet<SimpleLoop>();
  SimpleLoop? parent;

  final BasicBlock? header;
  final bool isReducible;

  bool isRoot = false;
  int nestingLevel = 0;

  int counter = 0;
  int depthLevel = 0;

  SimpleLoop(BasicBlock? bb, this.isReducible) : header = bb {
    if (bb != null) {
      _basicBlocks.add(bb);
    }
  }

  void addNode(BasicBlock bb) {
    _basicBlocks.add(bb);
  }

  void _addChildLoop(SimpleLoop loop) {
    children.add(loop);
  }

  void setParent(SimpleLoop parent) {
    this.parent = parent;
    parent._addChildLoop(this);
  }

  void setNestingLevel(int level) {
    nestingLevel = level;
    if (level == 0) {
      isRoot = true;
    }
  }
}
