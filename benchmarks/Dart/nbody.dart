/* The Computer Language Benchmarks Game
 * http://shootout.alioth.debian.org/
 *
 * Based on nbody.java and adapted based on the SOM version.
 */

import 'benchmark.dart';
import 'nbody/nbody_system.dart';

final class NBody extends Benchmark {
  @override
  bool innerBenchmarkLoop(int innerIterations) {
    final system = NBodySystem();
    for (var i = 0; i < innerIterations; i++) {
      system.advance(0.01);
    }

    return _verifyResult(system.energy(), innerIterations);
  }

  bool _verifyResult(double result, int innerIterations) {
    if (innerIterations == 250000) {
      return result == -0.1690859889909308;
    }
    if (innerIterations == 1) {
      return result == -0.16907495402506745;
    }
    print('No verification result for $innerIterations found');
    print('Result is: $result');
    return false;
  }

  @override
  Object benchmark() {
    throw Exception('Should never be reached');
  }

  @override
  bool verifyResult(Object result) {
    throw Exception('Should never be reached');
  }
}
