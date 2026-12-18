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

final class Queens extends Benchmark {
  List<bool> _freeMaxs = List<bool>.empty();
  List<bool> _freeRows = List<bool>.empty();
  List<bool> _freeMins = List<bool>.empty();
  List<int> _queenRows = List<int>.empty();

  @override
  Object benchmark() {
    var result = true;
    for (var i = 0; i < 10; i++) {
      result = result && _queens();
    }
    return result;
  }

  bool _queens() {
    _freeRows = List<bool>.filled(8, true);
    _freeMaxs = List<bool>.filled(16, true);
    _freeMins = List<bool>.filled(16, true);
    _queenRows = List<int>.filled(8, -1);

    return _placeQueen(0);
  }

  bool _placeQueen(int c) {
    for (var r = 0; r < 8; r++) {
      if (_getRowColumn(r, c)) {
        _queenRows[r] = c;
        _setRowColumn(r, c, false);

        if (c == 7) {
          return true;
        }

        if (_placeQueen(c + 1)) {
          return true;
        }
        _setRowColumn(r, c, true);
      }
    }
    return false;
  }

  bool _getRowColumn(int r, int c) {
    return _freeRows[r] && _freeMaxs[c + r] && _freeMins[c - r + 7];
  }

  void _setRowColumn(int r, int c, bool v) {
    _freeRows[r] = v;
    _freeMaxs[c + r] = v;
    _freeMins[c - r + 7] = v;
  }

  @override
  bool verifyResult(Object result) {
    return result as bool;
  }
}
