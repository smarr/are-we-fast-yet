/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * DeltaBlue.
 *
 * It is modified to use the SOM class library and Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'abstract_constraint.dart';
import 'direction.dart';
import 'planner.dart';
import 'variable.dart';

// I am an abstract superclass for constraints having a single
// possible output variable.
abstract class UnaryConstraint extends AbstractConstraint {
  final Variable output; // possible output variable
  bool satisfied = false; // true if I am currently satisfied

  UnaryConstraint(this.output, super.strength, Planner planner) {
    addConstraint(planner);
  }

  // Answer true if this constraint is satisfied in the current solution.
  @override
  bool isSatisfied() {
    return satisfied;
  }

  // Add myself to the constraint graph.
  @override
  void addToGraph() {
    output.addConstraint(this);
    satisfied = false;
  }

  // Remove myself from the constraint graph.
  @override
  void removeFromGraph() {
    output.removeConstraint(this);
    satisfied = false;
  }

  // Decide if I can be satisfied and record that decision.
  @override
  Direction? chooseMethod(int mark) {
    satisfied = output.mark != mark && strength.stronger(output.walkStrength);
    return null;
  }

  @override
  void inputsDo(void Function(Variable) fn) {
    // I have no input variables
  }

  @override
  bool inputsHasOne(bool Function(Variable) fn) {
    return false;
  }

  // Record the fact that I am unsatisfied.
  @override
  void markUnsatisfied() {
    satisfied = false;
  }

  // Answer my current output variable.
  @override
  Variable getOutput() {
    return output;
  }

  // Calculate the walkabout strength, the stay flag, and, if it is
  // 'stay', the value for the current output of this
  // constraint. Assume this constraint is satisfied."
  @override
  void recalculate() {
    output.walkStrength = strength;
    output.stay = !isInput();
    if (output.stay) {
      execute(); // stay optimization
    }
  }
}
