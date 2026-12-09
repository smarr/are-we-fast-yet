/*
 * Copyright (c) 2001-2016 Stefan Marr
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the 'Software'), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED 'AS IS', WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 * THE SOFTWARE.
 */

import 'benchmark.dart';
import 'cd/collision_detector.dart';
import 'cd/simulator.dart';

final class CD extends Benchmark {
  int _benchmark(int numAircrafts) {
    const numFrames = 200;

    final simulator = Simulator(numAircrafts);
    final detector = CollisionDetector();

    var actualCollisions = 0;

    for (var i = 0; i < numFrames; i++) {
      final time = i / 10.0;
      final collisions = detector.handleNewFrame(simulator.simulate(time));
      actualCollisions += collisions.size();
    }

    return actualCollisions;
  }

  @override
  bool innerBenchmarkLoop(int innerIterations) {
    return _verifyResult(_benchmark(innerIterations), innerIterations);
  }

  bool _verifyResult(int actualCollisions, int numAircrafts) {
    if (numAircrafts == 1000) {
      return actualCollisions == 14484;
    }
    if (numAircrafts == 500) {
      return actualCollisions == 14484;
    }
    if (numAircrafts == 250) {
      return actualCollisions == 10830;
    }
    if (numAircrafts == 200) {
      return actualCollisions == 8655;
    }
    if (numAircrafts == 100) {
      return actualCollisions == 4305;
    }
    if (numAircrafts == 10) {
      return actualCollisions == 390;
    }
    if (numAircrafts == 2) {
      return actualCollisions == 42;
    }
    print('No verification result for $numAircrafts found');
    print('Result is: $actualCollisions');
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
