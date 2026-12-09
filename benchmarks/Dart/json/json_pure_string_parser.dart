/* ******************************************************************************
 * Copyright (c) 2015 Stefan Marr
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
import 'json_literal.dart';
import 'json_number.dart';
import 'json_object.dart';
import 'json_string.dart';
import 'json_value.dart';
import 'parse_exception.dart';

final class JsonPureStringParser {
  final String _input;
  int _index = -1;
  int _line = 1;
  int _column = 0;
  String? _current;
  String _captureBuffer = '';
  int _captureStart = -1;

  JsonPureStringParser(this._input);

  JsonValue parse() {
    _read();
    _skipWhiteSpace();
    final result = _readValue();
    _skipWhiteSpace();
    if (!_isEndOfText()) {
      throw _error('Unexpected character');
    }
    return result;
  }

  JsonValue _readValue() {
    switch (_current) {
      case 'n':
        return _readNull();
      case 't':
        return _readTrue();
      case 'f':
        return _readFalse();
      case '"':
        return _readString();
      case '[':
        return _readArray();
      case '{':
        return _readObject();
      case '-':
      case '0':
      case '1':
      case '2':
      case '3':
      case '4':
      case '5':
      case '6':
      case '7':
      case '8':
      case '9':
        return _readNumber();
      default:
        throw _expected('value');
    }
  }

  JsonArray _readArray() {
    _read();
    final array = JsonArray();
    _skipWhiteSpace();
    if (_readChar(']')) {
      return array;
    }
    do {
      _skipWhiteSpace();
      array.add(_readValue());
      _skipWhiteSpace();
    } while (_readChar(','));
    if (!_readChar(']')) {
      throw _expected("',' or ']'");
    }
    return array;
  }

  JsonObject _readObject() {
    _read();
    final object = JsonObject();
    _skipWhiteSpace();
    if (_readChar('}')) {
      return object;
    }
    do {
      _skipWhiteSpace();
      final name = _readName();
      _skipWhiteSpace();
      if (!_readChar(':')) {
        throw _expected("':'");
      }
      _skipWhiteSpace();
      object.add(name, _readValue());
      _skipWhiteSpace();
    } while (_readChar(','));

    if (!_readChar('}')) {
      throw _expected("',' or '}'");
    }
    return object;
  }

  String _readName() {
    if ('"' != _current) {
      throw _expected('name');
    }
    return _readStringInternal();
  }

  JsonValue _readNull() {
    _read();
    _readRequiredChar('u');
    _readRequiredChar('l');
    _readRequiredChar('l');
    return JsonLiteral.nullLiteral;
  }

  JsonValue _readTrue() {
    _read();
    _readRequiredChar('r');
    _readRequiredChar('u');
    _readRequiredChar('e');
    return JsonLiteral.trueLiteral;
  }

  JsonValue _readFalse() {
    _read();
    _readRequiredChar('a');
    _readRequiredChar('l');
    _readRequiredChar('s');
    _readRequiredChar('e');
    return JsonLiteral.falseLiteral;
  }

  void _readRequiredChar(String ch) {
    if (!_readChar(ch)) {
      throw _expected("'$ch'");
    }
  }

  JsonValue _readString() {
    return JsonString(_readStringInternal());
  }

  String _readStringInternal() {
    _read();
    _startCapture();
    while ('"' != _current) {
      if ('\\' == _current) {
        _pauseCapture();
        _readEscape();
        _startCapture();
      } else if (_current == null) {
        throw _expected("'\"'");
      } else {
        _read();
      }
    }
    final string = _endCapture();
    _read();
    return string;
  }

  void _readEscape() {
    _read();
    switch (_current) {
      case '"':
      case '/':
      case '\\':
        _captureBuffer += _current!;
      case 'b':
        _captureBuffer += '\b';
      case 'f':
        _captureBuffer += '\f';
      case 'n':
        _captureBuffer += '\n';
      case 'r':
        _captureBuffer += '\r';
      case 't':
        _captureBuffer += '\t';
      default:
        throw _expected('valid escape sequence');
    }
    _read();
  }

  JsonValue _readNumber() {
    _startCapture();
    _readChar('-');
    final firstDigit = _current;
    if (!_readDigit()) {
      throw _expected('digit');
    }
    if ('0' != firstDigit) {
      while (_readDigit()) {}
    }
    _readFraction();
    _readExponent();
    return JsonNumber(_endCapture());
  }

  bool _readFraction() {
    if (!_readChar('.')) {
      return false;
    }
    if (!_readDigit()) {
      throw _expected('digit');
    }
    while (_readDigit()) {}
    return true;
  }

  bool _readExponent() {
    if (!_readChar('e') && !_readChar('E')) {
      return false;
    }
    if (!_readChar('+')) {
      _readChar('-');
    }
    if (!_readDigit()) {
      throw _expected('digit');
    }
    while (_readDigit()) {}
    return true;
  }

  bool _readChar(String ch) {
    if (ch != _current) {
      return false;
    }
    _read();
    return true;
  }

  bool _readDigit() {
    if (!_isDigit()) {
      return false;
    }
    _read();
    return true;
  }

  void _skipWhiteSpace() {
    while (_isWhiteSpace()) {
      _read();
    }
  }

  void _read() {
    if ('\n' == _current) {
      _line++;
      _column = 0;
    }
    _index++;
    if (_index < _input.length) {
      _current = _input.substring(_index, _index + 1);
    } else {
      _current = null;
    }
  }

  void _startCapture() {
    _captureStart = _index;
  }

  void _pauseCapture() {
    final end = _current == null ? _index : _index - 1;
    _captureBuffer += _input.substring(_captureStart, end + 1);
    _captureStart = -1;
  }

  String _endCapture() {
    final end = _current == null ? _index : _index - 1;
    String captured;
    if ('' == _captureBuffer) {
      captured = _input.substring(_captureStart, end + 1);
    } else {
      _captureBuffer += _input.substring(_captureStart, end + 1);
      captured = _captureBuffer;
      _captureBuffer = '';
    }
    _captureStart = -1;
    return captured;
  }

  ParseException _expected(String expected) {
    if (_isEndOfText()) {
      return _error('Unexpected end of input');
    }
    return _error('Expected $expected');
  }

  ParseException _error(String message) {
    return ParseException(message, _index, _line, _column - 1);
  }

  bool _isWhiteSpace() {
    return ' ' == _current ||
        '\t' == _current ||
        '\n' == _current ||
        '\r' == _current;
  }

  bool _isDigit() {
    return '0' == _current ||
        '1' == _current ||
        '2' == _current ||
        '3' == _current ||
        '4' == _current ||
        '5' == _current ||
        '6' == _current ||
        '7' == _current ||
        '8' == _current ||
        '9' == _current;
  }

  bool _isEndOfText() {
    return _current == null;
  }
}
