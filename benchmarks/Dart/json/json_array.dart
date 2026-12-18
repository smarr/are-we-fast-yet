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

/// Represents a JSON array, an ordered collection of JSON values.
///
/// Elements can be added using the `add(...)` method.
///
/// Note that this class is **not thread-safe**.
///
/// This class is **not supposed to be extended** by clients.
final class JsonArray extends JsonValue {
  final Vector<JsonValue> _values = Vector<JsonValue>();

  /// Appends the specified JSON value to the end of this array.
  ///
  /// [value] is the JsonValue to add to the array. Returns the array itself,
  /// to enable method chaining.
  JsonArray add(JsonValue value) {
    _values.append(value);
    return this;
  }

  /// Returns the number of elements in this array.
  int size() {
    return _values.size();
  }

  /// Returns the value of the element at the specified position in this
  /// array.
  JsonValue? get(int index) {
    return _values.at(index);
  }

  @override
  bool isArray() {
    return true;
  }

  @override
  JsonArray asArray() {
    return this;
  }
}
