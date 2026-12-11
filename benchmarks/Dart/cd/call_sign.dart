final class CallSign implements Comparable<CallSign> {
  final int _value;

  CallSign(this._value);

  @override
  int compareTo(CallSign other) {
    return (_value == other._value) ? 0 : ((_value < other._value) ? -1 : 1);
  }
}
