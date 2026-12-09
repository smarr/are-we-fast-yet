/* ******************************************************************************
 * Copyright (c) 2013, 2015 EclipseSource.
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 ******************************************************************************/

import '../som/vector.dart';
import 'json_value.dart';

/// Represents a JSON object, a set of name/value pairs, where the names are
/// strings and the values are JSON values.
///
/// Members can be added using the `add(String, ...)` method. The `add` method
/// does not prevent adding multiple members with the same name. Duplicate
/// names are discouraged but not prohibited by JSON.
///
/// Members can be accessed by their name using [get].
///
/// This class is **not supposed to be extended** by clients.
final class JsonObject extends JsonValue {
  final Vector<String> _names = Vector<String>();
  final Vector<JsonValue> _values = Vector<JsonValue>();
  final _HashIndexTable _table = _HashIndexTable();

  /// Appends a new member to the end of this object, with the specified name
  /// and the specified JSON value.
  ///
  /// This method **does not prevent duplicate names**. Calling this method
  /// with a name that already exists in the object will append another member
  /// with the same name.
  ///
  /// Returns the object itself, to enable method chaining.
  JsonObject add(String name, JsonValue value) {
    _table.add(name, _names.size());
    _names.append(name);
    _values.append(value);
    return this;
  }

  /// Returns the value of the member with the specified name in this object.
  /// If this object contains multiple members with the given name, this
  /// method will return the last one.
  ///
  /// Returns `null` if this object does not contain a member with that name.
  JsonValue? get(String name) {
    final index = _indexOf(name);
    return index == -1 ? null : _values.at(index);
  }

  /// Returns the number of members (name/value pairs) in this object.
  int size() {
    return _names.size();
  }

  /// Returns `true` if this object contains no members.
  bool isEmpty() {
    return _names.isEmpty();
  }

  @override
  bool isObject() {
    return true;
  }

  @override
  JsonObject asObject() {
    return this;
  }

  int _indexOf(String name) {
    final index = _table.get(name);
    if (index != -1 && name == _names.at(index)) {
      return index;
    }
    throw UnimplementedError(); // Not needed for benchmark
  }
}

final class _HashIndexTable {
  final List<int> _hashTable = List<int>.filled(32, 0); // power of two

  void add(String name, int index) {
    final slot = _hashSlotFor(name);
    if (index < 0xff) {
      // increment by 1, 0 stands for empty
      _hashTable[slot] = (index + 1) & 0xff;
    } else {
      _hashTable[slot] = 0;
    }
  }

  int get(String name) {
    final slot = _hashSlotFor(name);
    // subtract 1, 0 stands for empty
    return (_hashTable[slot] & 0xff) - 1;
  }

  int _stringHash(String s) {
    // this is not a proper hash, but sufficient for the benchmark,
    // and very portable!
    return s.length * 1402589;
  }

  int _hashSlotFor(String element) {
    return _stringHash(element) & (_hashTable.length - 1);
  }
}
