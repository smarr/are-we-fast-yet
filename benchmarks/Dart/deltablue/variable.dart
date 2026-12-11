/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * DeltaBlue.
 *
 * It is modified to use the SOM class library and Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import '../som/vector.dart';
import 'abstract_constraint.dart';
import 'strength.dart';

// ------------------------------ variables ------------------------------

// I represent a constrained variable. In addition to my value, I
// maintain the structure of the constraint graph, the current
// dataflow graph, and various parameters of interest to the DeltaBlue
// incremental constraint solver.
final class Variable {
  int value = 0; // my value; changed by constraints
  // normal constraints that reference me
  final Vector<AbstractConstraint> constraints = Vector<AbstractConstraint>(2);
  // the constraint that currently determines my value (or null if there
  // isn't one)
  AbstractConstraint? determinedBy;
  int mark = 0; // used by the planner to mark constraints
  Strength walkStrength = Strength.absoluteWeakest; // my walkabout strength
  bool stay = true; // true if I am a planning-time constant

  Variable();
  Variable.value(this.value);

  // Add the given constraint to the set of all constraints that refer to me.
  void addConstraint(AbstractConstraint c) {
    constraints.append(c);
  }

  // Remove all traces of c from this variable.
  void removeConstraint(AbstractConstraint c) {
    constraints.remove(c);
    if (determinedBy == c) {
      determinedBy = null;
    }
  }
}
