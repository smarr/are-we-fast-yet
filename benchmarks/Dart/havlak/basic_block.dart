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

import '../som/dictionary.dart';
import '../som/vector.dart';

/// A simple class simulating the concept of Basic Blocks
///
/// BasicBlock only maintains a vector of in-edges and
/// a vector of out-edges.
///
/// @author rhundt
final class BasicBlock implements CustomHash {
  final Vector<BasicBlock> inEdges;
  final Vector<BasicBlock> outEdges;
  final int _name;

  BasicBlock(this._name)
    : inEdges = Vector<BasicBlock>(2),
      outEdges = Vector<BasicBlock>(2);

  int getNumPred() {
    return inEdges.size();
  }

  void addOutEdge(BasicBlock to) {
    outEdges.append(to);
  }

  void addInEdge(BasicBlock from) {
    inEdges.append(from);
  }

  @override
  int customHash() {
    return _name;
  }
}
