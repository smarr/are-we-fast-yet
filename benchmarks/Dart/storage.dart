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

final class Storage extends Benchmark {
  int _count = 0;

  @override
  Object benchmark() {
    final random = Random();
    _count = 0;
    _buildTreeDepth(7, random);
    return _count;
  }

  Object _buildTreeDepth(int depth, Random random) {
    _count++;
    if (depth == 1) {
      return List<Object?>.filled(random.next() % 10 + 1, null);
    } else {
      return List<Object?>.generate(
        4,
        (_) => _buildTreeDepth(depth - 1, random),
        growable: false,
      );
    }
  }

  @override
  bool verifyResult(Object result) {
    return 5461 == result as int;
  }
}
