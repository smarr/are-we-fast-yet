/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * Richards.
 *
 * It is modified based on the SOM version and to use Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'rb_object.dart';

const int dataSize = 4;

final class Packet extends RBObject {
  Packet(this.link, this.identity, this.kind);

  Packet? link;
  int identity;
  final int kind;
  int datum = 0;
  final List<int> data = List<int>.filled(dataSize, 0);

  @override
  String toString() {
    return 'Packet id: $identity kind: $kind';
  }
}
