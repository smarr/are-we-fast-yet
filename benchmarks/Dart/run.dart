/* This code is based on the SOM class library.
 *
 * Copyright (c) 2001-2016 see AUTHORS.md file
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
import 'bounce.dart';
import 'cd.dart';
import 'deltablue.dart';
import 'havlak.dart';
import 'json.dart';
// The benchmark class List would shadow dart:core's List, so use a prefix.
import 'list.dart' as list;
import 'mandelbrot.dart';
import 'nbody.dart';
import 'permute.dart';
import 'queens.dart';
import 'richards.dart';
import 'sieve.dart';
import 'storage.dart';
import 'towers.dart';

final class Run {
  final String _name;
  final Benchmark Function() _benchmarkSuite;
  int numIterations = 1;
  int innerIterations = 1;
  int _total = 0;
  final Stopwatch _stopwatch = Stopwatch();

  Run(this._name) : _benchmarkSuite = _getSuiteFromName(_name);

  static Benchmark Function() _getSuiteFromName(String name) => switch (name) {
    'Bounce' => Bounce.new,
    'CD' => CD.new,
    'DeltaBlue' => DeltaBlue.new,
    'Havlak' => Havlak.new,
    'Json' => Json.new,
    'List' => list.List.new,
    'Mandelbrot' => Mandelbrot.new,
    'NBody' => NBody.new,
    'Permute' => Permute.new,
    'Queens' => Queens.new,
    'Richards' => Richards.new,
    'Sieve' => Sieve.new,
    'Storage' => Storage.new,
    'Towers' => Towers.new,
    _ => throw Exception('No benchmark found with the name: $name'),
  };

  void runBenchmark() {
    print('Starting $_name benchmark ...');

    _doRuns(_benchmarkSuite());
    _reportBenchmark();

    print('');
  }

  void _measure(Benchmark bench) {
    _stopwatch
      ..reset()
      ..start();
    if (!bench.innerBenchmarkLoop(innerIterations)) {
      throw Exception('Benchmark failed with incorrect result');
    }
    _stopwatch.stop();
    final runTime = _stopwatch.elapsedMicroseconds;

    _printResult(runTime);

    _total += runTime;
  }

  void _doRuns(Benchmark bench) {
    for (var i = 0; i < numIterations; i++) {
      _measure(bench);
    }
  }

  void _reportBenchmark() {
    print(
      '$_name: iterations=$numIterations'
      ' average: ${_total ~/ numIterations}us total: ${_total}us\n',
    );
  }

  void _printResult(int runTime) {
    print('$_name: iterations=1 runtime: ${runTime}us');
  }

  void printTotal() {
    print('Total Runtime: ${_total}us');
  }
}
