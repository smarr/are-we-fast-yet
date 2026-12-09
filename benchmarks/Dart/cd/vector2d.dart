final class Vector2D implements Comparable<Vector2D> {
  final double x;
  final double y;

  const Vector2D(this.x, this.y);

  Vector2D plus(Vector2D other) {
    return Vector2D(x + other.x, y + other.y);
  }

  Vector2D minus(Vector2D other) {
    return Vector2D(x - other.x, y - other.y);
  }

  @override
  int compareTo(Vector2D other) {
    final result = _compareNumbers(x, other.x);
    if (result != 0) {
      return result;
    }
    return _compareNumbers(y, other.y);
  }

  static int _compareNumbers(double a, double b) {
    if (a == b) {
      return 0;
    }
    if (a < b) {
      return -1;
    }
    if (a > b) {
      return 1;
    }

    // We say that NaN is smaller than non-NaN.
    if (a == a) {
      return 1;
    }
    return -1;
  }
}
