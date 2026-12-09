/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * Richards.
 *
 * It is modified based on the SOM version and to use Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'benchmark.dart';
import 'richards/scheduler.dart';

// This version is a port of the SOM Richards benchmark to Dart.
// It is kept as close to the SOM version as possible, for cross-language
// benchmarking.

final class Richards extends Benchmark {
  @override
  Object benchmark() {
    return Scheduler().start();
  }

  @override
  bool verifyResult(Object result) {
    return result as bool;
  }
}
