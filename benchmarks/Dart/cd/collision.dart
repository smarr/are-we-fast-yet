import 'call_sign.dart';
import 'vector3d.dart';

final class Collision {
  final CallSign aircraftA;
  final CallSign aircraftB;
  final Vector3D position;

  Collision(this.aircraftA, this.aircraftB, this.position);
}
