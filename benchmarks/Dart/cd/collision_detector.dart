import '../som/vector.dart';
import 'aircraft.dart';
import 'call_sign.dart';
import 'collision.dart';
import 'constants.dart';
import 'motion.dart';
import 'red_black_tree.dart';
import 'vector2d.dart';
import 'vector3d.dart';

final class CollisionDetector {
  final RedBlackTree<CallSign, Vector3D> _state =
      RedBlackTree<CallSign, Vector3D>();

  Vector<Collision> handleNewFrame(Vector<Aircraft> frame) {
    final motions = Vector<Motion>();
    final seen = RedBlackTree<CallSign, bool>();

    frame.forEach((aircraft) {
      var oldPosition = _state.put(aircraft.callsign, aircraft.position);
      final newPosition = aircraft.position;
      seen.put(aircraft.callsign, true);

      // Treat newly introduced aircraft as if they were stationary.
      oldPosition ??= newPosition;

      motions.append(Motion(aircraft.callsign, oldPosition, newPosition));
    });

    // Remove aircraft that are no longer present.
    final toRemove = Vector<CallSign>();
    _state.forEach((e) {
      if (seen.get(e.key) != true) {
        toRemove.append(e.key);
      }
    });

    toRemove.forEach((e) => _state.remove(e));

    final allReduced = _reduceCollisionSet(motions);
    final collisions = Vector<Collision>();
    allReduced.forEach((reduced) {
      for (var i = 0; i < reduced.size(); ++i) {
        final motion1 = reduced.at(i)!;
        for (var j = i + 1; j < reduced.size(); ++j) {
          final motion2 = reduced.at(j)!;
          final collision = motion1.findIntersection(motion2);
          if (collision != null) {
            collisions.append(
              Collision(motion1.callsign, motion2.callsign, collision),
            );
          }
        }
      }
    });

    return collisions;
  }

  static bool _isInVoxel(Vector2D voxel, Motion motion) {
    if (voxel.x > maxX || voxel.x < minX || voxel.y > maxY || voxel.y < minY) {
      return false;
    }

    final init = motion.posOne;
    final fin = motion.posTwo;

    const vS = goodVoxelSize;
    const r = proximityRadius / 2.0;

    final vX = voxel.x;
    final x0 = init.x;
    final xv = fin.x - init.x;

    final vY = voxel.y;
    final y0 = init.y;
    final yv = fin.y - init.y;

    var lowX = (vX - r - x0) / xv;
    var highX = (vX + vS + r - x0) / xv;

    if (xv < 0.0) {
      final tmp = lowX;
      lowX = highX;
      highX = tmp;
    }

    var lowY = (vY - r - y0) / yv;
    var highY = (vY + vS + r - y0) / yv;

    if (yv < 0.0) {
      final tmp = lowY;
      lowY = highY;
      highY = tmp;
    }

    return ((xv == 0.0 &&
                vX <= x0 + r &&
                x0 - r <= vX + vS) /* no motion in x */ ||
            (lowX <= 1.0 && 1.0 <= highX) ||
            (lowX <= 0.0 && 0.0 <= highX) ||
            (0.0 <= lowX && highX <= 1.0)) &&
        ((yv == 0.0 &&
                vY <= y0 + r &&
                y0 - r <= vY + vS) /* no motion in y */ ||
            ((lowY <= 1.0 && 1.0 <= highY) ||
                (lowY <= 0.0 && 0.0 <= highY) ||
                (0.0 <= lowY && highY <= 1.0))) &&
        (xv == 0.0 ||
            yv == 0.0 || /* no motion in x or y or both */
            (lowY <= highX && highX <= highY) ||
            (lowY <= lowX && lowX <= highY) ||
            (lowX <= lowY && highY <= highX));
  }

  static const Vector2D _horizontal = Vector2D(goodVoxelSize, 0.0);
  static const Vector2D _vertical = Vector2D(0.0, goodVoxelSize);

  static void _putIntoMap(
    RedBlackTree<Vector2D, Vector<Motion>> voxelMap,
    Vector2D voxel,
    Motion motion,
  ) {
    var array = voxelMap.get(voxel);
    if (array == null) {
      array = Vector<Motion>();
      voxelMap.put(voxel, array);
    }
    array.append(motion);
  }

  static void _recurse(
    RedBlackTree<Vector2D, Vector<Motion>> voxelMap,
    RedBlackTree<Vector2D, bool> seen,
    Vector2D nextVoxel,
    Motion motion,
  ) {
    if (!_isInVoxel(nextVoxel, motion)) {
      return;
    }

    if (seen.put(nextVoxel, true) == true) {
      return;
    }

    _putIntoMap(voxelMap, nextVoxel, motion);

    _recurse(voxelMap, seen, nextVoxel.minus(_horizontal), motion);
    _recurse(voxelMap, seen, nextVoxel.plus(_horizontal), motion);
    _recurse(voxelMap, seen, nextVoxel.minus(_vertical), motion);
    _recurse(voxelMap, seen, nextVoxel.plus(_vertical), motion);
    _recurse(
      voxelMap,
      seen,
      nextVoxel.minus(_horizontal).minus(_vertical),
      motion,
    );
    _recurse(
      voxelMap,
      seen,
      nextVoxel.minus(_horizontal).plus(_vertical),
      motion,
    );
    _recurse(
      voxelMap,
      seen,
      nextVoxel.plus(_horizontal).minus(_vertical),
      motion,
    );
    _recurse(
      voxelMap,
      seen,
      nextVoxel.plus(_horizontal).plus(_vertical),
      motion,
    );
  }

  static Vector<Vector<Motion>> _reduceCollisionSet(Vector<Motion> motions) {
    final voxelMap = RedBlackTree<Vector2D, Vector<Motion>>();
    motions.forEach((motion) => _drawMotionOnVoxelMap(voxelMap, motion));

    final result = Vector<Vector<Motion>>();
    voxelMap.forEach((e) {
      if (e.value.size() > 1) {
        result.append(e.value);
      }
    });
    return result;
  }

  static Vector2D _voxelHash(Vector3D position) {
    final xDiv = (position.x / goodVoxelSize).toInt();
    final yDiv = (position.y / goodVoxelSize).toInt();

    var x = goodVoxelSize * xDiv;
    var y = goodVoxelSize * yDiv;

    if (position.x < 0) {
      x -= goodVoxelSize;
    }
    if (position.y < 0) {
      y -= goodVoxelSize;
    }

    return Vector2D(x, y);
  }

  static void _drawMotionOnVoxelMap(
    RedBlackTree<Vector2D, Vector<Motion>> voxelMap,
    Motion motion,
  ) {
    final seen = RedBlackTree<Vector2D, bool>();
    _recurse(voxelMap, seen, _voxelHash(motion.posOne), motion);
  }
}
