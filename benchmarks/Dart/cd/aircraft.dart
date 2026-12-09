import 'call_sign.dart';
import 'vector3d.dart';

final class Aircraft {
  final CallSign callsign;
  final Vector3D position;

  Aircraft(this.callsign, this.position);
}
