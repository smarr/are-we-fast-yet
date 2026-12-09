/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * DeltaBlue.
 *
 * It is modified to use the SOM class library and Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'direction.dart';
import 'planner.dart';
import 'strength.dart';
import 'variable.dart';

// ------------------------ constraints ------------------------------------

// I am an abstract class representing a system-maintainable
// relationship (or "constraint") between a set of variables. I supply
// a strength instance variable; concrete subclasses provide a means
// of storing the constrained variables and other information required
// to represent a constraint.
abstract class AbstractConstraint {
  final Strength strength; // the strength of this constraint

  AbstractConstraint(Sym strength) : strength = Strength.of(strength);

  // Normal constraints are not input constraints. An input constraint
  // is one that depends on external state, such as the mouse, the
  // keyboard, a clock, or some arbitrary piece of imperative code.
  bool isInput() {
    return false;
  }

  // Answer true if this constraint is satisfied in the current solution.
  bool isSatisfied();

  // Activate this constraint and attempt to satisfy it.
  void addConstraint(Planner planner) {
    addToGraph();
    planner.incrementalAdd(this);
  }

  // Add myself to the constraint graph.
  void addToGraph();

  // Deactivate this constraint, remove it from the constraint graph,
  // possibly causing other constraints to be satisfied, and destroy
  // it.
  void destroyConstraint(Planner planner) {
    if (isSatisfied()) {
      planner.incrementalRemove(this);
    }
    removeFromGraph();
  }

  // Remove myself from the constraint graph.
  void removeFromGraph();

  // Decide if I can be satisfied and record that decision. The output
  // of the chosen method must not have the given mark and must have
  // a walkabout strength less than that of this constraint.
  Direction? chooseMethod(int mark);

  // Enforce this constraint. Assume that it is satisfied.
  void execute();

  void inputsDo(void Function(Variable) fn);
  bool inputsHasOne(bool Function(Variable) fn);

  // Assume that I am satisfied. Answer true if all my current inputs
  // are known. A variable is known if either a) it is 'stay' (i.e. it
  // is a constant at plan execution time), b) it has the given mark
  // (indicating that it has been computed by a constraint appearing
  // earlier in the plan), or c) it is not determined by any
  // constraint.
  bool inputsKnown(int mark) {
    return !inputsHasOne((v) {
      return !(v.mark == mark || v.stay || v.determinedBy == null);
    });
  }

  // Record the fact that I am unsatisfied.
  void markUnsatisfied();

  // Answer my current output variable. Raise an error if I am not
  // currently satisfied.
  Variable getOutput();

  // Calculate the walkabout strength, the stay flag, and, if it is
  // 'stay', the value for the current output of this
  // constraint. Assume this constraint is satisfied.
  void recalculate();

  // Attempt to find a way to enforce this constraint. If successful,
  // record the solution, perhaps modifying the current dataflow
  // graph. Answer the constraint that this constraint overrides, if
  // there is one, or nil, if there isn't.
  // Assume: I am not already satisfied.
  //
  AbstractConstraint? satisfy(int mark, Planner planner) {
    AbstractConstraint? overridden;

    chooseMethod(mark);

    if (isSatisfied()) {
      // constraint can be satisfied
      // mark inputs to allow cycle detection in addPropagate
      inputsDo((input) => input.mark = mark);

      final out = getOutput();
      overridden = out.determinedBy;
      if (overridden != null) {
        overridden.markUnsatisfied();
      }
      out.determinedBy = this;
      if (!planner.addPropagate(this, mark)) {
        throw Exception('Cycle encountered');
      }
      out.mark = mark;
    } else {
      overridden = null;
      if (strength.sameAs(Strength.required)) {
        throw Exception('Could not satisfy a required constraint');
      }
    }
    return overridden;
  }
}
