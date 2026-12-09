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
import 'variable.dart';

// I am an abstract superclass for constraints having two possible
// output variables.
abstract class BinaryConstraint extends AbstractConstraint {
  final Variable v1;
  final Variable v2; // possible output variables
  Direction? direction; // one of the following...

  BinaryConstraint(this.v1, this.v2, super.strength);

  // Answer true if this constraint is satisfied in the current solution.
  @override
  bool isSatisfied() {
    return direction != null;
  }

  // Add myself to the constraint graph.
  @override
  void addToGraph() {
    v1.addConstraint(this);
    v2.addConstraint(this);
    direction = null;
  }

  // Remove myself from the constraint graph.
  @override
  void removeFromGraph() {
    v1.removeConstraint(this);
    v2.removeConstraint(this);
    direction = null;
  }

  // Decide if I can be satisfied and which way I should flow based on
  // the relative strength of the variables I relate, and record that
  // decision.
  //
  @override
  Direction? chooseMethod(int mark) {
    if (v1.mark == mark) {
      if (v2.mark != mark && strength.stronger(v2.walkStrength)) {
        direction = Direction.forward;
        return direction;
      } else {
        direction = null;
        return direction;
      }
    }

    if (v2.mark == mark) {
      if (v1.mark != mark && strength.stronger(v1.walkStrength)) {
        direction = Direction.backward;
        return direction;
      } else {
        direction = null;
        return direction;
      }
    }

    // If we get here, neither variable is marked, so we have a choice.
    if (v1.walkStrength.weaker(v2.walkStrength)) {
      if (strength.stronger(v1.walkStrength)) {
        direction = Direction.backward;
        return direction;
      } else {
        direction = null;
        return direction;
      }
    } else {
      if (strength.stronger(v2.walkStrength)) {
        direction = Direction.forward;
        return direction;
      } else {
        direction = null;
        return direction;
      }
    }
  }

  @override
  void inputsDo(void Function(Variable) fn) {
    if (direction == Direction.forward) {
      fn(v1);
    } else {
      fn(v2);
    }
  }

  @override
  bool inputsHasOne(bool Function(Variable) fn) {
    if (direction == Direction.forward) {
      return fn(v1);
    } else {
      return fn(v2);
    }
  }

  // Record the fact that I am unsatisfied.
  @override
  void markUnsatisfied() {
    direction = null;
  }

  // Answer my current output variable.
  @override
  Variable getOutput() {
    return direction == Direction.forward ? v2 : v1;
  }

  // Calculate the walkabout strength, the stay flag, and, if it is
  // 'stay', the value for the current output of this
  // constraint. Assume this constraint is satisfied.
  //
  @override
  void recalculate() {
    Variable input;
    Variable out;

    if (direction == Direction.forward) {
      input = v1;
      out = v2;
    } else {
      input = v2;
      out = v1;
    }

    out.walkStrength = strength.weakest(input.walkStrength);
    out.stay = input.stay;
    if (out.stay) {
      execute();
    }
  }
}
