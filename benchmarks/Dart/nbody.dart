/* The Computer Language Benchmarks Game
 * http://shootout.alioth.debian.org/
 *
 * Based on nbody.java and adapted based on the SOM version.
 */

import 'dart:math' show sqrt;
import 'benchmark.dart';

const double _pi = 3.141592653589793;
const double _solarMass = 4 * _pi * _pi;
const double _daysPerYer = 365.24;

final class Body {
  double x;
  double y;
  double z;
  double vx;
  double vy;
  double vz;
  final double mass;

  void offsetMomentum(double px, double py, double pz) {
    vx = 0.0 - (px / _solarMass);
    vy = 0.0 - (py / _solarMass);
    vz = 0.0 - (pz / _solarMass);
  }

  Body(this.x, this.y, this.z, double vx, double vy, double vz, double mass)
    : vx = vx * _daysPerYer,
      vy = vy * _daysPerYer,
      vz = vz * _daysPerYer,
      mass = mass * _solarMass;

  factory Body.jupiter() {
    return Body(
      4.84143144246472090e+00,
      -1.16032004402742839e+00,
      -1.03622044471123109e-01,
      1.66007664274403694e-03,
      7.69901118419740425e-03,
      -6.90460016972063023e-05,
      9.54791938424326609e-04,
    );
  }

  factory Body.saturn() {
    return Body(
      8.34336671824457987e+00,
      4.12479856412430479e+00,
      -4.03523417114321381e-01,
      -2.76742510726862411e-03,
      4.99852801234917238e-03,
      2.30417297573763929e-05,
      2.85885980666130812e-04,
    );
  }

  factory Body.uranus() {
    return Body(
      1.28943695621391310e+01,
      -1.51111514016986312e+01,
      -2.23307578892655734e-01,
      2.96460137564761618e-03,
      2.37847173959480950e-03,
      -2.96589568540237556e-05,
      4.36624404335156298e-05,
    );
  }

  factory Body.neptune() {
    return Body(
      1.53796971148509165e+01,
      -2.59193146099879641e+01,
      1.79258772950371181e-01,
      2.68067772490389322e-03,
      1.62824170038242295e-03,
      -9.51592254519715870e-05,
      5.15138902046611451e-05,
    );
  }

  factory Body.sun() {
    return Body(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0);
  }
}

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

final class NBody extends Benchmark {
  @override
  bool innerBenchmarkLoop(int innerIterations) {
    final system = NBodySystem();
    for (var i = 0; i < innerIterations; i++) {
      system.advance(0.01);
    }

    return _verifyResult(system.energy(), innerIterations);
  }

  bool _verifyResult(double result, int innerIterations) {
    if (innerIterations == 250000) {
      return result == -0.1690859889909308;
    }
    if (innerIterations == 1) {
      return result == -0.16907495402506745;
    }
    print('No verification result for $innerIterations found');
    print('Result is: $result');
    return false;
  }

  @override
  Object benchmark() {
    throw Exception('Should never be reached');
  }

  @override
  bool verifyResult(Object result) {
    throw Exception('Should never be reached');
  }
}
