import 'dart:math' show sqrt;

final class Vector3D {
  final double x;
  final double y;
  final double z;

  Vector3D(this.x, this.y, this.z);

  Vector3D plus(Vector3D other) {
    return Vector3D(x + other.x, y + other.y, z + other.z);
  }

  Vector3D minus(Vector3D other) {
    return Vector3D(x - other.x, y - other.y, z - other.z);
  }

  double dot(Vector3D other) {
    return x * other.x + y * other.y + z * other.z;
  }

  double squaredMagnitude() {
    return dot(this);
  }

  double magnitude() {
    return sqrt(squaredMagnitude());
  }

  Vector3D times(double amount) {
    return Vector3D(x * amount, y * amount, z * amount);
  }
}
