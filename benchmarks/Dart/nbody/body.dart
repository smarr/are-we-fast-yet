/* The Computer Language Benchmarks Game
 * http://shootout.alioth.debian.org/
 *
 * Based on nbody.java and adapted based on the SOM version.
 */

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
