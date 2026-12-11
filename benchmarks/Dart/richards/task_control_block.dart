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
import 'task_state.dart';

final class TaskControlBlock extends TaskState {
  final TaskControlBlock? link;
  final int identity;
  final int priority;
  Packet? _input;
  final TaskControlBlock? Function(Packet?, RBObject) _function;
  final RBObject _handle;

  TaskControlBlock(
    this.link,
    this.identity,
    this.priority,
    this._input,
    TaskState anInitialState,
    this._function,
    this._handle,
  ) {
    packetPending = anInitialState.packetPending;
    taskWaiting = anInitialState.taskWaiting;
    taskHolding = anInitialState.taskHolding;
  }

  TaskControlBlock addInputAndCheckPriority(
    Packet packet,
    TaskControlBlock oldTask,
  ) {
    final input = _input;
    if (input == null) {
      _input = packet;
      packetPending = true;
      if (priority > oldTask.priority) {
        return this;
      }
    } else {
      _input = append(packet, input);
    }
    return oldTask;
  }

  TaskControlBlock? runTask() {
    Packet? message;
    if (isWaitingWithPacket()) {
      message = _input!;
      _input = message.link;
      if (_input == null) {
        running();
      } else {
        markPacketPending();
      }
    } else {
      message = null;
    }
    return _function(message, _handle);
  }
}
