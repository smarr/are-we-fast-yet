/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * DeltaBlue.
 *
 * It is modified to use the SOM class library and Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'benchmark.dart';
import 'deltablue/planner.dart';

final class DeltaBlue extends Benchmark {
  @override
  bool innerBenchmarkLoop(int innerIterations) {
    Planner.chainTest(innerIterations);
    Planner.projectionTest(innerIterations);
    return true;
  }

  @override
  Object benchmark() {
    throw UnsupportedError('should never be reached');
  }

  @override
  bool verifyResult(Object result) {
    throw UnsupportedError('should never be reached');
  }
}
