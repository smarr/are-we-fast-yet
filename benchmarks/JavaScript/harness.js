// @ts-check
// This code is derived from the SOM benchmarks, see AUTHORS.md file.
//
// Copyright (c) 2015-2016 Stefan Marr <git@stefan-marr.de>
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the 'Software'), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED 'AS IS', WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.

const Bounce = require('./bounce');
const CD = require('./cd');
const DeltaBlue = require('./deltablue');
const Havlak = require('./havlak');
const Json = require('./json');
const List = require('./list');
const Mandelbrot = require('./mandelbrot');
const NBody = require('./nbody');
const Permute = require('./permute');
const Queens = require('./queens');
const Richards = require('./richards');
const Sieve = require('./sieve');
const Storage = require('./storage');
const Towers = require('./towers');

function _getSuiteFromName(name) {
  switch (name) {
    case 'Bounce':
      return Bounce;
    case 'CD':
      return CD;
    case 'DeltaBlue':
      return DeltaBlue;
    case 'Havlak':
      return Havlak;
    case 'Json':
      return Json;
    case 'List':
      return List;
    case 'Mandelbrot':
      return Mandelbrot;
    case 'NBody':
      return NBody;
    case 'Permute':
      return Permute;
    case 'Queens':
      return Queens;
    case 'Richards':
      return Richards;
    case 'Sieve':
      return Sieve;
    case 'Storage':
      return Storage;
    case 'Towers':
      return Towers;
  }
  throw new Error('No benchmark found with name: ' + name);
}

class Run {
  constructor(name) {
    this.name = name;
    this.benchmarkSuite = _getSuiteFromName(this.name);
    this.numIterations = 1;
    this.innerIterations = 1;
    this.total = 0;
  }

  reportBenchmark() {
    process.stdout.write(
      `${this.name}: iterations=${this.numIterations} average: ${Math.round(this.total / this.numIterations)}us total: ${Math.round(this.total)}us\n\n`
    );
  }

  printResult(runTime) {
    process.stdout.write(
      `${this.name}: iterations=1 runtime: ${Math.round(runTime)}us\n`
    );
  }

  measure(bench) {
    const startTime = process.hrtime();
    if (!bench.innerBenchmarkLoop(this.innerIterations)) {
      throw Error('Benchmark failed with incorrect result');
    }
    const diff = process.hrtime(startTime);
    const runTime = ((diff[0] * 1e9 + diff[1]) / 1000) | 0; // truncate to integer

    this.printResult(runTime);
    this.total += runTime;
  }

  doRuns(bench) {
    for (let i = 0; i < this.numIterations; i += 1) {
      this.measure(bench);
    }
  }

  printTotal() {
    process.stdout.write(`Total Runtime: ${this.total}us\n`);
  }

  runBenchmark() {
    process.stdout.write(`Starting ${this.name} benchmark ...\n`);

    this.doRuns(this.benchmarkSuite.newInstance());

    this.reportBenchmark();
    process.stdout.write('\n');
  }
}

function processArguments(args) {
  const run = new Run(args[2]);

  if (args.length > 3) {
    run.numIterations = parseInt(args[3], 10);
    if (args.length > 4) {
      run.innerIterations = parseInt(args[4], 10);
    }
  }
  return run;
}

function printUsage() {
  process.stdout.write(
    'harness.js [benchmark] [num-iterations [inner-iter]]\n'
  );
  process.stdout.write('\n');
  process.stdout.write('  benchmark      - benchmark class name\n');
  process.stdout.write(
    '  num-iterations - number of times to execute benchmark, default: 1\n'
  );
  process.stdout.write(
    '  inner-iter     - number of times the benchmark is executed in an inner loop,\n'
  );
  process.stdout.write(
    '                   which is measured in total, default: 1\n'
  );
}

if (require.main === module) {
  if (process.argv.length < 3) {
    printUsage();
    process.exit(1);
  }

  const run = processArguments(process.argv);
  run.runBenchmark();
  run.printTotal();
}
