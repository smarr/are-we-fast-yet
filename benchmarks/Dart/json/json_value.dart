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

import 'json_array.dart';
import 'json_object.dart';

/// Represents a JSON value. This can be a JSON **object**, an **array**,
/// a **number**, a **string**, or one of the literals
/// **true**, **false**, and **null**.
///
/// The literals **true**, **false**, and **null** are
/// represented by the constants `JsonLiteral.trueLiteral`,
/// `JsonLiteral.falseLiteral`, and `JsonLiteral.nullLiteral`.
///
/// JSON **objects** and **arrays** are represented by the subtypes
/// [JsonObject] and [JsonArray]. Instances of these types can be created using
/// the public constructors of these classes.
///
/// In order to find out whether an instance of this class is of a certain
/// type, the methods [isObject], [isArray], [isString], [isNumber] etc. can be
/// used.
///
/// If the type of a JSON value is known, the methods [asObject] and [asArray]
/// can be used to get this value directly in the appropriate target type.
///
/// This class is **not supposed to be extended** by clients.
abstract class JsonValue {
  const JsonValue();

  /// Detects whether this value represents a JSON object. If this is the
  /// case, this value is an instance of [JsonObject].
  ///
  /// Returns `true` if this value is an instance of JsonObject
  bool isObject() {
    return false;
  }

  /// Detects whether this value represents a JSON array. If this is the case,
  /// this value is an instance of [JsonArray].
  ///
  /// Returns `true` if this value is an instance of JsonArray
  bool isArray() {
    return false;
  }

  /// Detects whether this value represents a JSON number.
  ///
  /// Returns `true` if this value represents a JSON number
  bool isNumber() {
    return false;
  }

  /// Detects whether this value represents a JSON string.
  ///
  /// Returns `true` if this value represents a JSON string
  bool isString() {
    return false;
  }

  /// Detects whether this value represents a boolean value.
  ///
  /// Returns `true` if this value represents either the JSON literal `true`
  /// or `false`
  bool isBoolean() {
    return false;
  }

  /// Detects whether this value represents the JSON literal `true`.
  ///
  /// Returns `true` if this value represents the JSON literal `true`
  bool isTrue() {
    return false;
  }

  /// Detects whether this value represents the JSON literal `false`.
  ///
  /// Returns `true` if this value represents the JSON literal `false`
  bool isFalse() {
    return false;
  }

  /// Detects whether this value represents the JSON literal `null`.
  ///
  /// Returns `true` if this value represents the JSON literal `null`
  bool isNull() {
    return false;
  }

  /// Returns this JSON value as [JsonObject], assuming that this value
  /// represents a JSON object. If this is not the case, an exception is
  /// thrown.
  JsonObject asObject() {
    throw UnsupportedError('Not an object: $this');
  }

  /// Returns this JSON value as [JsonArray], assuming that this value
  /// represents a JSON array. If this is not the case, an exception is thrown.
  JsonArray asArray() {
    throw UnsupportedError('Not an array: $this');
  }
}
