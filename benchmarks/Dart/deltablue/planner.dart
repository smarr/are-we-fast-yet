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
import 'edit_constraint.dart';
import 'equality_constraint.dart';
import 'plan.dart';
import 'scale_constraint.dart';
import 'stay_constraint.dart';
import 'strength.dart';
import 'variable.dart';

final class Planner {
  int _currentMark = 1;

  // Attempt to satisfy the given constraint and, if successful,
  // incrementally update the dataflow graph. Details: If satifying
  // the constraint is successful, it may override a weaker constraint
  // on its output. The algorithm attempts to resatisfy that
  // constraint using some other method. This process is repeated
  // until either a) it reaches a variable that was not previously
  // determined by any constraint or b) it reaches a constraint that
  // is too weak to be satisfied using any of its methods. The
  // variables of constraints that have been processed are marked with
  // a unique mark value so that we know where we've been. This allows
  // the algorithm to avoid getting into an infinite loop even if the
  // constraint graph has an inadvertent cycle.
  //
  void incrementalAdd(AbstractConstraint c) {
    final mark = _newMark();
    var overridden = c.satisfy(mark, this);

    while (overridden != null) {
      overridden = overridden.satisfy(mark, this);
    }
  }

  // Entry point for retracting a constraint. Remove the given
  // constraint and incrementally update the dataflow graph.
  // Details: Retracting the given constraint may allow some currently
  // unsatisfiable downstream constraint to be satisfied. We therefore collect
  // a list of unsatisfied downstream constraints and attempt to
  // satisfy each one in turn. This list is traversed by constraint
  // strength, strongest first, as a heuristic for avoiding
  // unnecessarily adding and then overriding weak constraints.
  // Assume: c is satisfied.
  //
  void incrementalRemove(AbstractConstraint c) {
    final out = c.getOutput();
    c.markUnsatisfied();
    c.removeFromGraph();

    final unsatisfied = _removePropagateFrom(out);
    unsatisfied.forEach((u) => incrementalAdd(u));
  }

  // Extract a plan for resatisfaction starting from the outputs of
  // the given constraints, usually a set of input constraints.
  //
  Plan _extractPlanFromConstraints(Vector<AbstractConstraint> constraints) {
    final sources = Vector<AbstractConstraint>();

    constraints.forEach((c) {
      if (c.isInput() && c.isSatisfied()) {
        sources.append(c);
      }
    });

    return _makePlan(sources);
  }

  // Extract a plan for resatisfaction starting from the given source
  // constraints, usually a set of input constraints. This method
  // assumes that stay optimization is desired; the plan will contain
  // only constraints whose output variables are not stay. Constraints
  // that do no computation, such as stay and edit constraints, are
  // not included in the plan.
  // Details: The outputs of a constraint are marked when it is added
  // to the plan under construction. A constraint may be appended to
  // the plan when all its input variables are known. A variable is
  // known if either a) the variable is marked (indicating that has
  // been computed by a constraint appearing earlier in the plan), b)
  // the variable is 'stay' (i.e. it is a constant at plan execution
  // time), or c) the variable is not determined by any
  // constraint. The last provision is for past states of history
  // variables, which are not stay but which are also not computed by
  // any constraint.
  // Assume: sources are all satisfied.
  //
  Plan _makePlan(Vector<AbstractConstraint> sources) {
    final mark = _newMark();
    final plan = Plan();
    final todo = sources;

    while (!todo.isEmpty()) {
      final c = todo.removeFirst()!;

      if (c.getOutput().mark != mark && c.inputsKnown(mark)) {
        // not in plan already and eligible for inclusion
        plan.append(c);
        c.getOutput().mark = mark;
        _addConstraintsConsumingTo(c.getOutput(), todo);
      }
    }
    return plan;
  }

  // The given variable has changed. Propagate new values downstream.
  void propagateFrom(Variable v) {
    final todo = Vector<AbstractConstraint>();
    _addConstraintsConsumingTo(v, todo);

    while (!todo.isEmpty()) {
      final c = todo.removeFirst()!;
      c.execute();
      _addConstraintsConsumingTo(c.getOutput(), todo);
    }
  }

  void _addConstraintsConsumingTo(Variable v, Vector<AbstractConstraint> coll) {
    final determiningC = v.determinedBy;

    v.constraints.forEach((c) {
      if (c != determiningC && c.isSatisfied()) {
        coll.append(c);
      }
    });
  }

  // Recompute the walkabout strengths and stay flags of all variables
  // downstream of the given constraint and recompute the actual
  // values of all variables whose stay flag is true. If a cycle is
  // detected, remove the given constraint and answer
  // false. Otherwise, answer true.
  // Details: Cycles are detected when a marked variable is
  // encountered downstream of the given constraint. The sender is
  // assumed to have marked the inputs of the given constraint with
  // the given mark. Thus, encountering a marked node downstream of
  // the output constraint means that there is a path from the
  // constraint's output to one of its inputs.
  //
  bool addPropagate(AbstractConstraint c, int mark) {
    final todo = Vector<AbstractConstraint>.withElement(c);

    while (!todo.isEmpty()) {
      final d = todo.removeFirst()!;

      if (d.getOutput().mark == mark) {
        incrementalRemove(c);
        return false;
      }
      d.recalculate();
      _addConstraintsConsumingTo(d.getOutput(), todo);
    }
    return true;
  }

  void _change(Variable v, int newValue) {
    final editC = EditConstraint(v, Sym.preferred, this);

    final editV = Vector<AbstractConstraint>.withElement(editC);
    final plan = _extractPlanFromConstraints(editV);
    for (var i = 0; i < 10; i++) {
      v.value = newValue;
      plan.execute();
    }
    editC.destroyConstraint(this);
  }

  void _constraintsConsuming(Variable v, void Function(AbstractConstraint) fn) {
    final determiningC = v.determinedBy;
    v.constraints.forEach((c) {
      if (c != determiningC && c.isSatisfied()) {
        fn(c);
      }
    });
  }

  // Select a previously unused mark value.
  int _newMark() {
    _currentMark++;
    return _currentMark;
  }

  // Update the walkabout strengths and stay flags of all variables
  // downstream of the given constraint. Answer a collection of
  // unsatisfied constraints sorted in order of decreasing strength.
  Vector<AbstractConstraint> _removePropagateFrom(Variable out) {
    final unsatisfied = Vector<AbstractConstraint>();

    out.determinedBy = null;
    out.walkStrength = Strength.absoluteWeakest;
    out.stay = true;

    final todo = Vector<Variable>.withElement(out);

    while (!todo.isEmpty()) {
      final v = todo.removeFirst()!;

      v.constraints.forEach((c) {
        if (!c.isSatisfied()) {
          unsatisfied.append(c);
        }
      });

      _constraintsConsuming(v, (c) {
        c.recalculate();
        todo.append(c.getOutput());
      });
    }

    unsatisfied.sort((c1, c2) => c1.strength.stronger(c2.strength) ? -1 : 1);
    return unsatisfied;
  }

  // This is the standard DeltaBlue benchmark. A long chain of
  // equality constraints is constructed with a stay constraint on
  // one end. An edit constraint is then added to the opposite end
  // and the time is measured for adding and removing this
  // constraint, and extracting and executing a constraint
  // satisfaction plan. There are two cases. In case 1, the added
  // constraint is stronger than the stay constraint and values must
  // propagate down the entire length of the chain. In case 2, the
  // added constraint is weaker than the stay constraint so it cannot
  // be accomodated. The cost in this case is, of course, very
  // low. Typical situations lie somewhere between these two
  // extremes.
  //
  static void chainTest(int n) {
    final planner = Planner();
    final vars = List<Variable>.generate(
      n + 1,
      (i) => Variable(),
      growable: false,
    );

    // Build chain of n equality constraints
    for (var i = 0; i < n; i++) {
      final v1 = vars[i];
      final v2 = vars[i + 1];
      EqualityConstraint(v1, v2, Sym.required, planner);
    }

    StayConstraint(vars[n], Sym.strongDefault, planner);
    final editC = EditConstraint(vars[0], Sym.preferred, planner);

    final editV = Vector<AbstractConstraint>.withElement(editC);
    final plan = planner._extractPlanFromConstraints(editV);
    for (var i = 0; i < 100; i++) {
      vars[0].value = i;
      plan.execute();
      if (vars[n].value != i) {
        throw Exception('Chain test failed!');
      }
    }
    editC.destroyConstraint(planner);
  }

  // This test constructs a two sets of variables related to each
  // other by a simple linear transformation (scale and offset). The
  // time is measured to change a variable on either side of the
  // mapping and to change the scale and offset factors.
  //
  static void projectionTest(int n) {
    final planner = Planner();

    final dests = Vector<Variable>();

    final scale = Variable.value(10);
    final offset = Variable.value(1000);

    Variable? src;
    Variable? dst;
    for (var i = 1; i <= n; i++) {
      src = Variable.value(i);
      dst = Variable.value(i);
      dests.append(dst);
      StayConstraint(src, Sym.normal, planner);
      ScaleConstraint(src, scale, offset, dst, Sym.required, planner);
    }

    planner._change(src!, 17);
    if (dst!.value != 1170) {
      throw Exception('Projection test 1 failed!');
    }

    planner._change(dst, 1050);
    if (src.value != 5) {
      throw Exception('Projection test 2 failed!');
    }

    planner._change(scale, 5);
    for (var i = 0; i < n - 1; ++i) {
      if (dests.at(i)!.value != (i + 1) * 5 + 1000) {
        throw Exception('Projection test 3 failed!');
      }
    }

    planner._change(offset, 2000);
    for (var i = 0; i < n - 1; ++i) {
      if (dests.at(i)!.value != (i + 1) * 5 + 2000) {
        throw Exception('Projection test 4 failed!');
      }
    }
  }
}
