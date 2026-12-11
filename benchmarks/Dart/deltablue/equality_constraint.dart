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

// I constrain two variables to have the same value: "v1 = v2".
final class EqualityConstraint extends BinaryConstraint {
  // Install a constraint with the given strength equating the given
  // variables.
  EqualityConstraint(super.v1, super.v2, super.strength, Planner planner) {
    addConstraint(planner);
  }

  // Enforce this constraint. Assume that it is satisfied.
  @override
  void execute() {
    if (direction == Direction.forward) {
      v2.value = v1.value;
    } else {
      v1.value = v2.value;
    }
  }
}
