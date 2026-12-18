import 'dart:math' show cos, sin;

import '../som/vector.dart';
import 'aircraft.dart';
import 'call_sign.dart';
import 'vector3d.dart';

final class Simulator {
  final Vector<CallSign> _aircraft;

  Simulator(int numAircraft) : _aircraft = Vector<CallSign>() {
    for (var i = 0; i < numAircraft; i++) {
      _aircraft.append(CallSign(i));
    }
  }

  Vector<Aircraft> simulate(double time) {
    final frame = Vector<Aircraft>();
    for (var i = 0; i < _aircraft.size(); i += 2) {
      frame.append(
        Aircraft(_aircraft.at(i)!, Vector3D(time, cos(time) * 2 + i * 3, 10)),
      );
      frame.append(
        Aircraft(
          _aircraft.at(i + 1)!,
          Vector3D(time, sin(time) * 2 + i * 3, 10),
        ),
      );
    }
    return frame;
  }
}
