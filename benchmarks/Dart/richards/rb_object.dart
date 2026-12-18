/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * Richards.
 *
 * It is modified based on the SOM version and to use Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'packet.dart';

abstract class RBObject {
  Packet append(Packet packet, Packet? queueHead) {
    packet.link = null;
    if (queueHead == null) {
      return packet;
    }

    var mouse = queueHead;
    var link = mouse.link;
    while (link != null) {
      mouse = link;
      link = mouse.link;
    }
    mouse.link = packet;
    return queueHead;
  }
}

const int idler = 0;
const int worker = 1;
const int handlerA = 2;
const int handlerB = 3;
const int deviceA = 4;
const int deviceB = 5;
const int numTypes = 6;

const int devicePacketKind = 0;
const int workPacketKind = 1;
