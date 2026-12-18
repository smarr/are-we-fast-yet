/*
 * This benchmark is derived from Mario Wolczko's Java and Smalltalk version of
 * Richards.
 *
 * It is modified based on the SOM version and to use Java 8 features.
 * License details:
 *   http://web.archive.org/web/20050825101121/http://www.sunlabs.com/people/mario/java_benchmarking/index.html
 */

import 'dart:io';

import 'device_task_data_record.dart';
import 'handler_task_data_record.dart';
import 'idle_task_data_record.dart';
import 'packet.dart';
import 'rb_object.dart';
import 'task_control_block.dart';
import 'task_state.dart';
import 'worker_task_data_record.dart';

final class Scheduler extends RBObject {
  TaskControlBlock? _taskList;
  TaskControlBlock? _currentTask;
  int _currentTaskIdentity = 0;
  final List<TaskControlBlock?> _taskTable = List<TaskControlBlock?>.filled(
    numTypes,
    null,
  );

  int _queuePacketCount = 0;
  int _holdCount = 0;

  int _layout = 0;

  static const bool _tracing = false;

  void _createDevice(
    int identity,
    int priority,
    Packet? workPacket,
    TaskState state,
  ) {
    final data = DeviceTaskDataRecord();

    _createTask(identity, priority, workPacket, state, (workArg, wordArg) {
      final dataRecord = wordArg as DeviceTaskDataRecord;
      var functionWork = workArg;
      if (functionWork == null) {
        functionWork = dataRecord.pending;
        if (functionWork == null) {
          return _markWaiting();
        } else {
          dataRecord.pending = null;
          return _queuePacket(functionWork);
        }
      } else {
        dataRecord.pending = functionWork;
        if (_tracing) {
          _trace(functionWork.datum);
        }
        return _holdSelf();
      }
    }, data);
  }

  void _createHandler(
    int identity,
    int priority,
    Packet? workPaket,
    TaskState state,
  ) {
    final data = HandlerTaskDataRecord();
    _createTask(identity, priority, workPaket, state, (work, word) {
      final dataRecord = word as HandlerTaskDataRecord;
      if (work != null) {
        if (workPacketKind == work.kind) {
          dataRecord.workInAdd(work);
        } else {
          dataRecord.deviceInAdd(work);
        }
      }

      final workPacket = dataRecord.workIn;
      if (workPacket == null) {
        return _markWaiting();
      } else {
        final count = workPacket.datum;
        if (count >= dataSize) {
          dataRecord.workIn = workPacket.link;
          return _queuePacket(workPacket);
        } else {
          final devicePacket = dataRecord.deviceIn;
          if (devicePacket == null) {
            return _markWaiting();
          } else {
            dataRecord.deviceIn = devicePacket.link;
            devicePacket.datum = workPacket.data[count];
            workPacket.datum = count + 1;
            return _queuePacket(devicePacket);
          }
        }
      }
    }, data);
  }

  void _createIdler(int identity, int priority, Packet? work, TaskState state) {
    final data = IdleTaskDataRecord();
    _createTask(identity, priority, work, state, (workArg, wordArg) {
      final dataRecord = wordArg as IdleTaskDataRecord;
      dataRecord.count = dataRecord.count - 1;
      if (0 == dataRecord.count) {
        return _holdSelf();
      } else {
        if (0 == (dataRecord.control & 1)) {
          dataRecord.control = dataRecord.control ~/ 2;
          return _release(deviceA);
        } else {
          dataRecord.control = (dataRecord.control ~/ 2) ^ 53256;
          return _release(deviceB);
        }
      }
    }, data);
  }

  Packet _createPacket(Packet? link, int identity, int kind) {
    return Packet(link, identity, kind);
  }

  void _createTask(
    int identity,
    int priority,
    Packet? work,
    TaskState state,
    TaskControlBlock? Function(Packet?, RBObject) aBlock,
    RBObject data,
  ) {
    final t = TaskControlBlock(
      _taskList,
      identity,
      priority,
      work,
      state,
      aBlock,
      data,
    );
    _taskList = t;
    _taskTable[identity] = t;
  }

  void _createWorker(
    int identity,
    int priority,
    Packet? workPaket,
    TaskState state,
  ) {
    final dataRecord = WorkerTaskDataRecord();
    _createTask(identity, priority, workPaket, state, (work, word) {
      final data = word as WorkerTaskDataRecord;
      if (work == null) {
        return _markWaiting();
      } else {
        data.destination = (handlerA == data.destination) ? handlerB : handlerA;
        work.identity = data.destination;
        work.datum = 0;
        for (var i = 0; i < dataSize; i++) {
          data.count = data.count + 1;
          if (data.count > 26) {
            data.count = 1;
          }
          work.data[i] = 65 + data.count - 1;
        }
        return _queuePacket(work);
      }
    }, dataRecord);
  }

  bool start() {
    Packet workQ;

    _createIdler(idler, 0, null, TaskState.createRunning());
    workQ = _createPacket(null, worker, workPacketKind);
    workQ = _createPacket(workQ, worker, workPacketKind);

    _createWorker(worker, 1000, workQ, TaskState.createWaitingWithPacket());
    workQ = _createPacket(null, deviceA, devicePacketKind);
    workQ = _createPacket(workQ, deviceA, devicePacketKind);
    workQ = _createPacket(workQ, deviceA, devicePacketKind);

    _createHandler(handlerA, 2000, workQ, TaskState.createWaitingWithPacket());
    workQ = _createPacket(null, deviceB, devicePacketKind);
    workQ = _createPacket(workQ, deviceB, devicePacketKind);
    workQ = _createPacket(workQ, deviceB, devicePacketKind);

    _createHandler(handlerB, 3000, workQ, TaskState.createWaitingWithPacket());
    _createDevice(deviceA, 4000, null, TaskState.createWaiting());
    _createDevice(deviceB, 5000, null, TaskState.createWaiting());

    _schedule();

    return _queuePacketCount == 23246 && _holdCount == 9297;
  }

  TaskControlBlock _findTask(int identity) {
    final t = _taskTable[identity];
    if (t == null) {
      throw Exception('findTask failed');
    }
    return t;
  }

  TaskControlBlock? _holdSelf() {
    _holdCount = _holdCount + 1;
    final currentTask = _currentTask!;
    currentTask.taskHolding = true;
    return currentTask.link;
  }

  TaskControlBlock _queuePacket(Packet packet) {
    final t = _findTask(packet.identity);

    _queuePacketCount = _queuePacketCount + 1;

    packet.link = null;
    packet.identity = _currentTaskIdentity;
    return t.addInputAndCheckPriority(packet, _currentTask!);
  }

  TaskControlBlock _release(int identity) {
    final t = _findTask(identity);
    t.taskHolding = false;
    final currentTask = _currentTask!;
    if (t.priority > currentTask.priority) {
      return t;
    } else {
      return currentTask;
    }
  }

  void _trace(int id) {
    _layout = _layout - 1;
    if (0 >= _layout) {
      stdout.writeln();
      _layout = 50;
    }
    stdout.write(id);
  }

  TaskControlBlock _markWaiting() {
    final currentTask = _currentTask!;
    currentTask.taskWaiting = true;
    return currentTask;
  }

  void _schedule() {
    var currentTask = _taskList;
    _currentTask = currentTask;
    while (currentTask != null) {
      if (currentTask.isTaskHoldingOrWaiting()) {
        _currentTask = currentTask.link;
      } else {
        _currentTaskIdentity = currentTask.identity;
        if (_tracing) {
          _trace(_currentTaskIdentity);
        }
        _currentTask = currentTask.runTask();
      }
      currentTask = _currentTask;
    }
  }
}
