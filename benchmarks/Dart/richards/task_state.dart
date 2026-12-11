/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * Richards.
 *
 * It is modified based on the SOM version and to use Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'rb_object.dart';

class TaskState extends RBObject {
  bool packetPending = false;
  bool taskWaiting = false;
  bool taskHolding = false;

  void markPacketPending() {
    packetPending = true;
    taskWaiting = false;
    taskHolding = false;
  }

  void running() {
    packetPending = taskWaiting = taskHolding = false;
  }

  void waiting() {
    packetPending = taskHolding = false;
    taskWaiting = true;
  }

  void waitingWithPacket() {
    taskHolding = false;
    taskWaiting = packetPending = true;
  }

  bool isTaskHoldingOrWaiting() {
    return taskHolding || (!packetPending && taskWaiting);
  }

  bool isWaitingWithPacket() {
    return packetPending && taskWaiting && !taskHolding;
  }

  static TaskState createRunning() {
    final t = TaskState();
    t.running();
    return t;
  }

  static TaskState createWaiting() {
    final t = TaskState();
    t.waiting();
    return t;
  }

  static TaskState createWaitingWithPacket() {
    final t = TaskState();
    t.waitingWithPacket();
    return t;
  }
}
