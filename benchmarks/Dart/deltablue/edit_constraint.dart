/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * DeltaBlue.
 *
 * It is modified to use the SOM class library and Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'unary_constraint.dart';

// I am a unary input constraint used to mark a variable that the
// client wishes to change.
final class EditConstraint extends UnaryConstraint {
  EditConstraint(super.v, super.strength, super.planner);

  // I indicate that a variable is to be changed by imperative code.
  @override
  bool isInput() {
    return true;
  }

  @override
  void execute() {} // Edit constraints do nothing.
}
