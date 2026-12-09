/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * Richards.
 *
 * It is modified based on the SOM version and to use Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'packet.dart';
import 'rb_object.dart';

final class HandlerTaskDataRecord extends RBObject {
  Packet? workIn;
  Packet? deviceIn;

  void deviceInAdd(Packet packet) {
    deviceIn = append(packet, deviceIn);
  }

  void workInAdd(Packet packet) {
    workIn = append(packet, workIn);
  }
}
