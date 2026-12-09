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

import 'json_value.dart';

final class JsonLiteral extends JsonValue {
  static const JsonValue nullLiteral = JsonLiteral._('null');
  static const JsonValue trueLiteral = JsonLiteral._('true');
  static const JsonValue falseLiteral = JsonLiteral._('false');

  final String _value;
  final bool _isNull;
  final bool _isTrue;
  final bool _isFalse;

  const JsonLiteral._(this._value)
    : _isNull = 'null' == _value,
      _isTrue = 'true' == _value,
      _isFalse = 'false' == _value;

  @override
  String toString() {
    return _value;
  }

  @override
  bool isNull() {
    return _isNull;
  }

  @override
  bool isTrue() {
    return _isTrue;
  }

  @override
  bool isFalse() {
    return _isFalse;
  }

  @override
  bool isBoolean() {
    return _isTrue || _isFalse;
  }
}
