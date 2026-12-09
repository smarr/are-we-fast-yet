/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * DeltaBlue.
 *
 * It is modified to use the SOM class library and Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import '../som/dictionary.dart';
import '../som/identity_dictionary.dart';

final class Sym implements CustomHash {
  final int _hash;

  const Sym._(this._hash);

  @override
  int customHash() {
    return _hash;
  }

  static const Sym absoluteStrongest = Sym._(0);
  static const Sym required = Sym._(1);
  static const Sym strongPreferred = Sym._(2);
  static const Sym preferred = Sym._(3);
  static const Sym strongDefault = Sym._(4);
  static const Sym normal = Sym._(5);
  static const Sym weakDefault = Sym._(6);
  static const Sym absoluteWeakest = Sym._(7);
}

// Strengths are used to measure the relative importance of constraints. New
// strengths may be inserted in the strength hierarchy without disrupting
// current constraints. Strengths cannot be created outside this class, so
// pointer comparison can be used for value comparison.
final class Strength {
  final int arithmeticValue;
  final Sym symbolicValue;

  Strength._(this.symbolicValue)
    : arithmeticValue = _strengthTable.at(symbolicValue)!;

  bool sameAs(Strength s) {
    return arithmeticValue == s.arithmeticValue;
  }

  bool stronger(Strength s) {
    return arithmeticValue < s.arithmeticValue;
  }

  bool weaker(Strength s) {
    return arithmeticValue > s.arithmeticValue;
  }

  Strength strongest(Strength s) {
    return s.stronger(this) ? s : this;
  }

  Strength weakest(Strength s) {
    return s.weaker(this) ? s : this;
  }

  static Strength of(Sym strength) {
    return _strengthConstant.at(strength)!;
  }

  static IdentityDictionary<Sym, int> _createStrengthTable() {
    final strengthTable = IdentityDictionary<Sym, int>();
    strengthTable.atPut(Sym.absoluteStrongest, -10000);
    strengthTable.atPut(Sym.required, -800);
    strengthTable.atPut(Sym.strongPreferred, -600);
    strengthTable.atPut(Sym.preferred, -400);
    strengthTable.atPut(Sym.strongDefault, -200);
    strengthTable.atPut(Sym.normal, 0);
    strengthTable.atPut(Sym.weakDefault, 500);
    strengthTable.atPut(Sym.absoluteWeakest, 10000);
    return strengthTable;
  }

  static IdentityDictionary<Sym, Strength> _createStrengthConstants() {
    final strengthConstant = IdentityDictionary<Sym, Strength>();
    _strengthTable.getKeys().forEach(
      (key) => strengthConstant.atPut(key, Strength._(key)),
    );
    return strengthConstant;
  }

  static final IdentityDictionary<Sym, int> _strengthTable =
      _createStrengthTable();
  static final IdentityDictionary<Sym, Strength> _strengthConstant =
      _createStrengthConstants();

  static final Strength absoluteWeakest = of(Sym.absoluteWeakest);
  static final Strength required = of(Sym.required);
}
