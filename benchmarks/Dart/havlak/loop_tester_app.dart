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

import 'basic_block_edge.dart';
import 'control_flow_graph.dart';
import 'havlak_loop_finder.dart';
import 'loop_structure_graph.dart';

final class LoopTesterApp {
  final ControlFlowGraph _cfg;
  final LoopStructureGraph _lsg;

  LoopTesterApp() : _cfg = ControlFlowGraph(), _lsg = LoopStructureGraph() {
    _cfg.createNode(0);
  }

  // Create 4 basic blocks, corresponding to and if/then/else clause
  // with a CFG that looks like a diamond
  int _buildDiamond(int start) {
    final bb0 = start;
    BasicBlockEdge(_cfg, bb0, bb0 + 1);
    BasicBlockEdge(_cfg, bb0, bb0 + 2);
    BasicBlockEdge(_cfg, bb0 + 1, bb0 + 3);
    BasicBlockEdge(_cfg, bb0 + 2, bb0 + 3);

    return bb0 + 3;
  }

  // Connect two existing nodes
  void _buildConnect(int start, int end) {
    BasicBlockEdge(_cfg, start, end);
  }

  // Form a straight connected sequence of n basic blocks
  int _buildStraight(int start, int n) {
    for (var i = 0; i < n; i++) {
      _buildConnect(start + i, start + i + 1);
    }
    return start + n;
  }

  // Construct a simple loop with two diamonds in it
  int _buildBaseLoop(int from) {
    final header = _buildStraight(from, 1);
    final diamond1 = _buildDiamond(header);
    final d11 = _buildStraight(diamond1, 1);
    final diamond2 = _buildDiamond(d11);
    var footer = _buildStraight(diamond2, 1);
    _buildConnect(diamond2, d11);
    _buildConnect(diamond1, header);

    _buildConnect(footer, from);
    footer = _buildStraight(footer, 1);
    return footer;
  }

  List<int> main(
    int numDummyLoops,
    int findLoopIterations,
    int parLoops,
    int pparLoops,
    int ppparLoops,
  ) {
    _constructSimpleCFG();
    _addDummyLoops(numDummyLoops);
    _constructCFG(parLoops, pparLoops, ppparLoops);

    // Performing Loop Recognition, 1 Iteration, then findLoopIteration
    _findLoops(_lsg);
    for (var i = 0; i < findLoopIterations; i++) {
      _findLoops(LoopStructureGraph());
    }

    _lsg.calculateNestingLevel();
    final result = List<int>.filled(2, 0);
    result[0] = _lsg.getNumLoops();
    result[1] = _cfg.getNumNodes();
    return result;
  }

  void _constructCFG(int parLoops, int pparLoops, int ppparLoops) {
    var n = 2;

    for (var parlooptrees = 0; parlooptrees < parLoops; parlooptrees++) {
      _cfg.createNode(n + 1);
      _buildConnect(2, n + 1);
      n += 1;

      for (var i = 0; i < pparLoops; i++) {
        final top = n;
        n = _buildStraight(n, 1);
        for (var j = 0; j < ppparLoops; j++) {
          n = _buildBaseLoop(n);
        }
        final bottom = _buildStraight(n, 1);
        _buildConnect(n, top);
        n = bottom;
      }
      _buildConnect(n, 1);
    }
  }

  void _addDummyLoops(int numDummyLoops) {
    for (var dummyloop = 0; dummyloop < numDummyLoops; dummyloop++) {
      _findLoops(_lsg);
    }
  }

  void _findLoops(LoopStructureGraph loopStructure) {
    final finder = HavlakLoopFinder(_cfg, loopStructure);
    finder.findLoops();
  }

  void _constructSimpleCFG() {
    _cfg.createNode(0);
    _buildBaseLoop(0);
    _cfg.createNode(1);
    BasicBlockEdge(_cfg, 0, 2);
  }
}
