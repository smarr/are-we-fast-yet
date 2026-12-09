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

import 'basic_block.dart';
import 'control_flow_graph.dart';

/// A simple class simulating the concept of Edges
/// between Basic Blocks.
///
/// @author rhundt
final class BasicBlockEdge {
  final BasicBlock _from;
  final BasicBlock _to;

  BasicBlockEdge(ControlFlowGraph cfg, int fromName, int toName)
    : _from = cfg.createNode(fromName),
      _to = cfg.createNode(toName) {
    _from.addOutEdge(_to);
    _to.addInEdge(_from);

    cfg.addEdge(this);
  }
}
