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

import 'dart:math' show max;

const int initialSize = 10;

// Porting notes:
//  - does not use an explicit array bounds check, because Dart already does
//    that. Don't see a point in doing it twice.
//  - elements are non-nullable, so `!` is a checked null assertion standing
//    in for Java's `(E) storage[i]` cast.
class Vector<E extends Object> {
  List<E?>? _storage;
  int _firstIdx = 0;
  int _lastIdx = 0;

  factory Vector.withElement(E elem) {
    final v = Vector<E>(1);
    v.append(elem);
    return v;
  }

  Vector([int size = 0])
    : _storage = size == 0 ? null : List<E?>.filled(size, null);

  E? at(int idx) {
    final storage = _storage;
    if (storage == null || idx >= storage.length) {
      return null;
    }
    return storage[idx];
  }

  // Like Vector.java, atPut does not track holes: callers must fill indices
  // densely, since forEach, hasSome, getOne, and sort assert non-null with `!`.
  void atPut(int idx, E val) {
    var storage = _storage;
    if (storage == null) {
      storage = List<E?>.filled(max(idx + 1, initialSize), null);
      _storage = storage;
    } else if (idx >= storage.length) {
      var newLength = storage.length;
      while (newLength <= idx) {
        newLength *= 2;
      }
      storage = _copyOf(storage, newLength);
      _storage = storage;
    }
    storage[idx] = val;
    if (_lastIdx < idx + 1) {
      _lastIdx = idx + 1;
    }
  }

  void append(E elem) {
    var storage = _storage;
    if (storage == null) {
      storage = List<E?>.filled(initialSize, null);
      _storage = storage;
    } else if (_lastIdx >= storage.length) {
      // Need to expand capacity first
      storage = _copyOf(storage, 2 * storage.length);
      _storage = storage;
    }

    storage[_lastIdx] = elem;
    _lastIdx++;
  }

  bool isEmpty() {
    return _lastIdx == _firstIdx;
  }

  void forEach(void Function(E) fn) {
    for (var i = _firstIdx; i < _lastIdx; i++) {
      fn(_storage![i]!);
    }
  }

  bool hasSome(bool Function(E) fn) {
    for (var i = _firstIdx; i < _lastIdx; i++) {
      if (fn(_storage![i]!)) {
        return true;
      }
    }
    return false;
  }

  E? getOne(bool Function(E) fn) {
    for (var i = _firstIdx; i < _lastIdx; i++) {
      final e = _storage![i]!;
      if (fn(e)) {
        return e;
      }
    }
    return null;
  }

  E? first() {
    if (isEmpty()) {
      return null;
    }
    return _storage![_firstIdx];
  }

  E? removeFirst() {
    if (isEmpty()) {
      return null;
    }
    _firstIdx++;
    return _storage![_firstIdx - 1];
  }

  bool remove(E obj) {
    if (_storage == null || isEmpty()) {
      return false;
    }

    final newArray = List<E?>.filled(capacity(), null);
    var newLast = 0;
    var found = false;

    forEach((it) {
      if (identical(it, obj)) {
        found = true;
      } else {
        newArray[newLast] = it;
        newLast++;
      }
    });

    _storage = newArray;
    _lastIdx = newLast;
    _firstIdx = 0;
    return found;
  }

  void removeAll() {
    _firstIdx = 0;
    _lastIdx = 0;
    final storage = _storage;
    if (storage != null) {
      _storage = List<E?>.filled(storage.length, null);
    }
  }

  int size() {
    return _lastIdx - _firstIdx;
  }

  int capacity() {
    return _storage?.length ?? 0;
  }

  void sort(int Function(E, E) c) {
    if (size() > 0) {
      _sort(_firstIdx, _lastIdx - 1, c);
    }
  }

  void _sort(int i, int j, int Function(E, E) c) {
    final storage = _storage!;

    final n = j + 1 - i;
    if (n <= 1) {
      return;
    }

    var di = storage[i]!;
    var dj = storage[j]!;

    if (c(di, dj) > 0) {
      _swap(storage, i, j);
      final tt = di;
      di = dj;
      dj = tt;
    }

    if (n > 2) {
      final ij = (i + j) ~/ 2;
      var dij = storage[ij]!;

      if (c(di, dij) <= 0) {
        if (c(dij, dj) > 0) {
          _swap(storage, j, ij);
          dij = dj;
        }
      } else {
        _swap(storage, i, ij);
        dij = di;
      }

      if (n > 3) {
        var k = i;
        var l = j - 1;

        while (true) {
          while (k <= l && c(dij, storage[l]!) <= 0) {
            l -= 1;
          }

          k += 1;
          while (k <= l && c(storage[k]!, dij) <= 0) {
            k += 1;
          }

          if (k > l) {
            break;
          }
          _swap(storage, k, l);
        }

        _sort(i, l, c);
        _sort(k, j, c);
      }
    }
  }

  static void _swap(List<Object?> storage2, int i, int j) {
    throw UnimplementedError();
  }

  List<E?> _copyOf(List<E?> original, int newLength) {
    final copy = List<E?>.filled(newLength, null);
    copy.setRange(0, original.length, original);
    return copy;
  }
}
