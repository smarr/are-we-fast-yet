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

import 'vector.dart';

class Set<E extends Object> {
  final Vector<E> _items;

  Set([int size = initialSize]) : _items = Vector<E>(size);

  int size() {
    return _items.size();
  }

  void forEach(void Function(E) fn) {
    _items.forEach(fn);
  }

  bool hasSome(bool Function(E) fn) {
    return _items.hasSome(fn);
  }

  E? getOne(bool Function(E) fn) {
    return _items.getOne(fn);
  }

  void add(E obj) {
    if (!contains(obj)) {
      _items.append(obj);
    }
  }

  Vector<T> collect<T extends Object>(T Function(E) fn) {
    final coll = Vector<T>();

    forEach((e) {
      coll.append(fn(e));
    });
    return coll;
  }

  bool contains(E obj) {
    return hasSome((e) {
      return e == obj;
    });
  }

  void removeAll() {
    _items.removeAll();
  }
}
