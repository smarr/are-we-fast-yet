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
import 'som/random.dart';

final class _Ball {
  int _x;
  int _y;
  int _xVel;
  int _yVel;

  _Ball(Random random)
    : _x = random.next() % 500,
      _y = random.next() % 500,
      _xVel = (random.next() % 300) - 150,
      _yVel = (random.next() % 300) - 150;

  bool _bounce() {
    const xLimit = 500;
    const yLimit = 500;
    var bounced = false;

    _x += _xVel;
    _y += _yVel;
    if (_x > xLimit) {
      _x = xLimit;
      _xVel = -_xVel.abs();
      bounced = true;
    }
    if (_x < 0) {
      _x = 0;
      _xVel = _xVel.abs();
      bounced = true;
    }
    if (_y > yLimit) {
      _y = yLimit;
      _yVel = -_yVel.abs();
      bounced = true;
    }
    if (_y < 0) {
      _y = 0;
      _yVel = _yVel.abs();
      bounced = true;
    }
    return bounced;
  }
}

final class Bounce extends Benchmark {
  @override
  Object benchmark() {
    final random = Random();

    const ballCount = 100;
    var bounces = 0;
    final balls = List<_Ball>.generate(
      ballCount,
      (_) => _Ball(random),
      growable: false,
    );

    for (var i = 0; i < 50; i++) {
      for (final ball in balls) {
        if (ball._bounce()) {
          bounces += 1;
        }
      }
    }
    return bounces;
  }

  @override
  bool verifyResult(Object result) {
    return 1331 == result as int;
  }
}
