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

// This library declares the benchmark class List, which would otherwise
// shadow dart:core's List. Hide the latter to make the intent explicit.
import 'dart:core' hide List;

import 'benchmark.dart';

final class _Element {
  final int val;
  final _Element? next;

  const _Element(this.val, this.next);

  int sum() {
    final next = this.next;
    if (next == null) {
      return val;
    } else {
      return val + next.sum();
    }
  }

  int length() {
    final next = this.next;
    if (next == null) {
      return 1;
    } else {
      return 1 + next.length();
    }
  }
}

final class List extends Benchmark {
  // This is a list-based version of tak
  // https://en.wikipedia.org/wiki/Tak_(function)
  int _takCount = 0;

  @override
  Object benchmark() {
    _takCount = 0;
    final result = _tak(_makeList(15), _makeList(10), _makeList(6));
    return result!.length() + result.sum();
  }

  _Element? _makeList(int length) {
    if (length == 0) {
      return null;
    } else {
      return _Element(length, _makeList(length - 1));
    }
  }

  bool _isShorterThan(_Element? x, _Element? y) {
    var xTail = x;
    var yTail = y;

    while (yTail != null) {
      if (xTail == null) {
        return true;
      }
      xTail = xTail.next;
      yTail = yTail.next;
    }
    return false;
  }

  _Element? _tak(_Element? x, _Element? y, _Element? z) {
    _takCount += 1;
    if (_isShorterThan(y, x)) {
      return _tak(
        _tak(x!.next, y, z),
        _tak(y!.next, z, x),
        _tak(z!.next, x, y),
      );
    } else {
      return z;
    }
  }

  @override
  bool verifyResult(Object result) {
    return 65 == result as int && 2809 == _takCount;
  }
}
