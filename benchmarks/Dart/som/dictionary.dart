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

abstract interface class CustomHash {
  int customHash();
}

class Dictionary<K extends CustomHash, V extends Object> {
  static const int initialCapacity = 16;

  List<Entry<K, V>?> _buckets;
  int _size = 0;

  Dictionary([int size = initialCapacity])
    : _buckets = List<Entry<K, V>?>.filled(size, null);

  static int _hash(CustomHash key) {
    final hash = key.customHash();
    // Java's `hash >>> 16` on a 32-bit int: keep only bits 16..31 so that
    // Dart's 64-bit `>>>` gives the same result for negative hashes.
    return hash ^ ((hash >>> 16) & 0xFFFF);
  }

  int size() {
    return _size;
  }

  bool isEmpty() {
    return _size == 0;
  }

  int _getBucketIdx(int hash) {
    return (_buckets.length - 1) & hash;
  }

  Entry<K, V>? _getBucket(int hash) {
    return _buckets[_getBucketIdx(hash)];
  }

  V? at(K key) {
    final hash = _hash(key);
    var e = _getBucket(hash);

    while (e != null) {
      if (e.match(hash, key)) {
        return e.value;
      }
      e = e.next;
    }
    return null;
  }

  bool containsKey(K key) {
    final hash = _hash(key);
    var e = _getBucket(hash);

    while (e != null) {
      if (e.match(hash, key)) {
        return true;
      }
      e = e.next;
    }
    return false;
  }

  void atPut(K key, V value) {
    final hash = _hash(key);
    final i = _getBucketIdx(hash);

    final current = _buckets[i];

    if (current == null) {
      _buckets[i] = newEntry(key, value, hash);
      _size += 1;
    } else {
      _insertBucketEntry(key, value, hash, current);
    }

    if (_size > _buckets.length) {
      _resize();
    }
  }

  Entry<K, V> newEntry(K key, V value, int hash) {
    return Entry<K, V>(hash, key, value, null);
  }

  void _insertBucketEntry(K key, V value, int hash, Entry<K, V> head) {
    var current = head;

    while (true) {
      if (current.match(hash, key)) {
        current.value = value;
        return;
      }
      final next = current.next;
      if (next == null) {
        _size += 1;
        current.next = newEntry(key, value, hash);
        return;
      }
      current = next;
    }
  }

  void _resize() {
    final oldStorage = _buckets;

    final newStorage = List<Entry<K, V>?>.filled(oldStorage.length * 2, null);
    _buckets = newStorage;
    _transferEntries(oldStorage);
  }

  void _transferEntries(List<Entry<K, V>?> oldStorage) {
    for (var i = 0; i < oldStorage.length; ++i) {
      final current = oldStorage[i];
      if (current != null) {
        oldStorage[i] = null;

        if (current.next == null) {
          _buckets[current.hash & (_buckets.length - 1)] = current;
        } else {
          _splitBucket(oldStorage, i, current);
        }
      }
    }
  }

  void _splitBucket(List<Entry<K, V>?> oldStorage, int i, Entry<K, V> head) {
    Entry<K, V>? loHead;
    Entry<K, V>? loTail;
    Entry<K, V>? hiHead;
    Entry<K, V>? hiTail;
    Entry<K, V>? current = head;

    while (current != null) {
      if ((current.hash & oldStorage.length) == 0) {
        if (loTail == null) {
          loHead = current;
        } else {
          loTail.next = current;
        }
        loTail = current;
      } else {
        if (hiTail == null) {
          hiHead = current;
        } else {
          hiTail.next = current;
        }
        hiTail = current;
      }
      current = current.next;
    }

    if (loTail != null) {
      loTail.next = null;
      _buckets[i] = loHead;
    }
    if (hiTail != null) {
      hiTail.next = null;
      _buckets[i + oldStorage.length] = hiHead;
    }
  }

  void removeAll() {
    _buckets = List<Entry<K, V>?>.filled(_buckets.length, null);
    _size = 0;
  }

  Vector<K> getKeys() {
    final keys = Vector<K>(_size);
    for (var i = 0; i < _buckets.length; ++i) {
      var current = _buckets[i];
      while (current != null) {
        keys.append(current.key);
        current = current.next;
      }
    }
    return keys;
  }

  Vector<V> getValues() {
    final values = Vector<V>(_size);
    for (var i = 0; i < _buckets.length; ++i) {
      var current = _buckets[i];
      while (current != null) {
        values.append(current.value);
        current = current.next;
      }
    }
    return values;
  }
}

class Entry<K, V> {
  final int hash;
  final K key;
  V value;
  Entry<K, V>? next;

  Entry(this.hash, this.key, this.value, this.next);

  bool match(int hash, Object key) {
    return this.hash == hash && key == this.key;
  }
}
