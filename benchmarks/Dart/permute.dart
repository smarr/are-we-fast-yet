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

final class Permute extends Benchmark {
  int _count = 0;
  List<int> _v = List<int>.empty();

  @override
  Object benchmark() {
    _count = 0;
    _v = List<int>.filled(6, 0);
    _permute(6);
    return _count;
  }

  void _permute(int n) {
    _count++;
    if (n != 0) {
      final n1 = n - 1;
      _permute(n1);
      for (var i = n1; i >= 0; i--) {
        _swap(n1, i);
        _permute(n1);
        _swap(n1, i);
      }
    }
  }

  void _swap(int i, int j) {
    final tmp = _v[i];
    _v[i] = _v[j];
    _v[j] = tmp;
  }

  @override
  bool verifyResult(Object result) {
    return result as int == 8660;
  }
}
