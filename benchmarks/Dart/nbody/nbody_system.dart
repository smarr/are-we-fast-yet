/* The Computer Language Benchmarks Game
 * http://shootout.alioth.debian.org/
 *
 * Based on nbody.java and adapted based on the SOM version.
 */

import 'dart:math' show sqrt;

import 'body.dart';

final class NBodySystem {
  final List<Body> _bodies;

  NBodySystem() : _bodies = createBodies();

  static List<Body> createBodies() {
    final bodies = List<Body>.filled(5, Body.sun());
    bodies[1] = Body.jupiter();
    bodies[2] = Body.saturn();
    bodies[3] = Body.uranus();
    bodies[4] = Body.neptune();

    var px = 0.0;
    var py = 0.0;
    var pz = 0.0;

    for (final b in bodies) {
      px += b.vx * b.mass;
      py += b.vy * b.mass;
      pz += b.vz * b.mass;
    }

    bodies[0].offsetMomentum(px, py, pz);

    return bodies;
  }

  void advance(double dt) {
    for (var i = 0; i < _bodies.length; ++i) {
      final iBody = _bodies[i];

      for (var j = i + 1; j < _bodies.length; ++j) {
        final jBody = _bodies[j];
        final dx = iBody.x - jBody.x;
        final dy = iBody.y - jBody.y;
        final dz = iBody.z - jBody.z;

        final dSquared = dx * dx + dy * dy + dz * dz;
        final distance = sqrt(dSquared);
        final mag = dt / (dSquared * distance);

        iBody.vx = iBody.vx - (dx * jBody.mass * mag);
        iBody.vy = iBody.vy - (dy * jBody.mass * mag);
        iBody.vz = iBody.vz - (dz * jBody.mass * mag);

        jBody.vx = jBody.vx + (dx * iBody.mass * mag);
        jBody.vy = jBody.vy + (dy * iBody.mass * mag);
        jBody.vz = jBody.vz + (dz * iBody.mass * mag);
      }
    }

    for (final body in _bodies) {
      body.x = body.x + dt * body.vx;
      body.y = body.y + dt * body.vy;
      body.z = body.z + dt * body.vz;
    }
  }

  double energy() {
    var e = 0.0;

    for (var i = 0; i < _bodies.length; ++i) {
      final iBody = _bodies[i];
      e +=
          0.5 *
          iBody.mass *
          (iBody.vx * iBody.vx + iBody.vy * iBody.vy + iBody.vz * iBody.vz);

      for (var j = i + 1; j < _bodies.length; ++j) {
        final jBody = _bodies[j];
        final dx = iBody.x - jBody.x;
        final dy = iBody.y - jBody.y;
        final dz = iBody.z - jBody.z;

        final distance = sqrt(dx * dx + dy * dy + dz * dz);
        e -= (iBody.mass * jBody.mass) / distance;
      }
    }
    return e;
  }
}
