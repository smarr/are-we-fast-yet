// This benchmark has been modified based on the SOM benchmark.
//
// Copyright (C) 2004-2013 Brent Fulgham
//
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
//
//   * Redistributions of source code must retain the above copyright notice,
//     this list of conditions and the following disclaimer.
//
//   * Redistributions in binary form must reproduce the above copyright notice,
//     this list of conditions and the following disclaimer in the documentation
//     and/or other materials provided with the distribution.
//
//   * Neither the name of "The Computer Language Benchmarks Game" nor the name
//     of "The Computer Language Shootout Benchmarks" nor the names of its
//     contributors may be used to endorse or promote products derived from this
//     software without specific prior written permission.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
// DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE
// FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
// DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
// SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
// CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
// OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
// OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

// The Computer Language Benchmarks Game
// http://benchmarksgame.alioth.debian.org
//
//  contributed by Karl von Laudermann
//  modified by Jeremy Echols
//  modified by Detlef Reichl
//  modified by Joseph LaFata
//  modified by Peter Zotov

// http://benchmarksgame.alioth.debian.org/u64q/program.php?test=mandelbrot&lang=yarv&id=3

import 'benchmark.dart';

final class Mandelbrot extends Benchmark {
  @override
  bool innerBenchmarkLoop(int innerIterations) {
    return _verifyResult(_mandelbrot(innerIterations), innerIterations);
  }

  @override
  Object benchmark() {
    throw Exception('Should never be reached');
  }

  @override
  bool verifyResult(Object result) {
    throw Exception('Should never be reached');
  }

  bool _verifyResult(int result, int innerIterations) {
    if (innerIterations == 1) {
      return result == 128;
    }
    if (innerIterations == 30) {
      return result == 13243;
    }
    if (innerIterations == 50) {
      return result == 37233;
    }
    if (innerIterations == 80) {
      return result == 84972;
    }
    if (innerIterations == 130) {
      return result == 232154;
    }
    if (innerIterations == 220) {
      return result == 639352;
    }
    if (innerIterations == 370) {
      return result == 1785368;
    }
    if (innerIterations == 500) {
      return result == 3233055;
    }
    if (innerIterations == 600) {
      return result == 4605659;
    }
    if (innerIterations == 750) {
      return result == 7201862;
    }
    if (innerIterations == 1000) {
      return result == 12761391;
    }
    if (innerIterations == 1700) {
      return result == 36933170;
    }
    if (innerIterations == 2800) {
      return result == 99817673;
    }
    print('No verification result for $innerIterations found');
    print('Result is: $result');
    return false;
  }

  int _mandelbrot(int size) {
    var sum = 0;
    var byteAcc = 0;
    var bitNum = 0;

    var y = 0;

    while (y < size) {
      final ci = (2.0 * y / size) - 1.0;
      var x = 0;

      while (x < size) {
        var zrzr = 0.0;
        var zi = 0.0;
        var zizi = 0.0;
        final cr = (2.0 * x / size) - 1.5;

        var z = 0;
        var notDone = true;
        var escape = 0;
        while (notDone && z < 50) {
          final zr = zrzr - zizi + cr;
          zi = 2.0 * zr * zi + ci;

          // preserve recalculation
          zrzr = zr * zr;
          zizi = zi * zi;

          if (zrzr + zizi > 4.0) {
            notDone = false;
            escape = 1;
          }
          z += 1;
        }

        byteAcc = (byteAcc << 1) + escape;
        bitNum += 1;

        // Code is very similar for these cases, but using separate blocks
        // ensures we skip the shifting when it's unnecessary, which is most
        // cases.
        if (bitNum == 8) {
          sum += byteAcc;
          byteAcc = 0;
          bitNum = 0;
        } else if (x == size - 1) {
          byteAcc <<= 8 - bitNum;
          sum += byteAcc;
          byteAcc = 0;
          bitNum = 0;
        }
        x += 1;
      }
      y += 1;
    }
    return sum;
  }
}
