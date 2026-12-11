/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * DeltaBlue.
 *
 * It is modified to use the SOM class library and Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'binary_constraint.dart';
import 'direction.dart';
import 'planner.dart';
import 'variable.dart';

// I relate two variables by the linear scaling relationship: "v2 =
// (v1 * scale) + offset". Either v1 or v2 may be changed to maintain
// this relationship but the scale factor and offset are considered
// read-only.
final class ScaleConstraint extends BinaryConstraint {
  final Variable _scale; // scale factor input variable
  final Variable _offset; // offset input variable

  ScaleConstraint(
    super.v1,
    this._scale,
    this._offset,
    super.v2,
    super.strength,
    Planner planner,
  ) {
    addConstraint(planner);
  }

  // Add myself to the constraint graph.
  @override
  void addToGraph() {
    v1.addConstraint(this);
    v2.addConstraint(this);
    _scale.addConstraint(this);
    _offset.addConstraint(this);
    direction = null;
  }

  // Remove myself from the constraint graph.
  @override
  void removeFromGraph() {
    v1.removeConstraint(this);
    v2.removeConstraint(this);
    _scale.removeConstraint(this);
    _offset.removeConstraint(this);
    direction = null;
  }

  // Enforce this constraint. Assume that it is satisfied.
  @override
  void execute() {
    if (direction == Direction.forward) {
      v2.value = v1.value * _scale.value + _offset.value;
    } else {
      v1.value = (v2.value - _offset.value) ~/ _scale.value;
    }
  }

  @override
  void inputsDo(void Function(Variable) fn) {
    if (direction == Direction.forward) {
      fn(v1);
      fn(_scale);
      fn(_offset);
    } else {
      fn(v2);
      fn(_scale);
      fn(_offset);
    }
  }

  // Calculate the walkabout strength, the stay flag, and, if it is
  // 'stay', the value for the current output of this
  // constraint. Assume this constraint is satisfied.
  @override
  void recalculate() {
    Variable input;
    Variable out;

    if (direction == Direction.forward) {
      input = v1;
      out = v2;
    } else {
      out = v1;
      input = v2;
    }

    out.walkStrength = strength.weakest(input.walkStrength);
    out.stay = input.stay && _scale.stay && _offset.stay;
    if (out.stay) {
      execute(); // stay optimization
    }
  }
}
