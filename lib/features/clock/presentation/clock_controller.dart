import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/security/attempt_guard.dart';
import '../data/clock_service.dart';

enum ClockMessage {
  invalidCode,
  codeTooShort,
  locked,
  duplicate,
  notAllowed,
  error,
}

sealed class ClockUiState {
  const ClockUiState();
}

/// Keypad visible. The code itself is only kept here, never logged.
class CodeEntry extends ClockUiState {
  const CodeEntry(this.code, {this.message, this.lockSeconds});

  final String code;
  final ClockMessage? message;

  /// Set while input is locked after too many wrong codes.
  final int? lockSeconds;

  bool get isLocked => lockSeconds != null;
}

/// Valid code entered: show the buttons for the worker's current state.
class WorkerActions extends ClockUiState {
  const WorkerActions(this.worker, this.status, {this.busy = false});

  final Worker worker;
  final WorkerClockState status;
  final bool busy;
}

/// Confirmation of a recorded action (shown for a few seconds).
class ClockDone extends ClockUiState {
  const ClockDone(this.workerName, this.action, this.atUtc);

  final String workerName;
  final ClockAction action;
  final DateTime atUtc;
}

/// Nothing recorded (duplicate tap, stale state, error).
class ClockInfo extends ClockUiState {
  const ClockInfo(this.workerName, this.message);

  final String workerName;
  final ClockMessage message;
}

final clockControllerProvider = NotifierProvider<ClockController, ClockUiState>(
  ClockController.new,
);

class ClockController extends Notifier<ClockUiState> {
  static const maxCodeLength = 6;
  static const minCodeLength = 4;
  static const confirmationDuration = Duration(seconds: 3);

  /// A worker who walks away from the button screen is logged out.
  static const actionTimeout = Duration(seconds: 20);

  late final _guard = AttemptGuard(clock: ref.read(clockProvider));
  Timer? _timer;
  bool _working = false;

  @override
  ClockUiState build() {
    ref.onDispose(() => _timer?.cancel());
    return const CodeEntry('');
  }

  void addDigit(String digit) {
    final s = state;
    if (s is! CodeEntry || s.isLocked || s.code.length >= maxCodeLength) {
      return;
    }
    state = CodeEntry(s.code + digit);
  }

  void backspace() {
    final s = state;
    if (s is! CodeEntry || s.isLocked || s.code.isEmpty) return;
    state = CodeEntry(s.code.substring(0, s.code.length - 1));
  }

  void clear() {
    final s = state;
    if (s is CodeEntry && !s.isLocked) state = const CodeEntry('');
  }

  Future<void> submit() async {
    final s = state;
    if (s is! CodeEntry || s.isLocked || _working) return;
    if (s.code.length < minCodeLength) {
      state = const CodeEntry('', message: ClockMessage.codeTooShort);
      return;
    }
    _working = true;
    try {
      final worker = await ref
          .read(workerRepositoryProvider)
          .findActiveByCode(s.code);
      if (!ref.mounted) return;
      if (worker == null) {
        _onWrongCode();
        return;
      }
      _guard.recordSuccess();
      final status = await ref.read(clockServiceProvider).stateOf(worker.id);
      if (!ref.mounted) return;
      state = WorkerActions(worker, status);
      _resetAfter(actionTimeout);
    } catch (_) {
      if (ref.mounted) state = const CodeEntry('', message: ClockMessage.error);
    } finally {
      _working = false;
    }
  }

  Future<void> perform(ClockAction action) async {
    final s = state;
    if (s is! WorkerActions || s.busy) return;
    _timer?.cancel();
    state = WorkerActions(s.worker, s.status, busy: true);
    final name = s.worker.name;

    ClockUiState next;
    try {
      final result = await ref
          .read(clockServiceProvider)
          .perform(s.worker.id, action);
      next = switch (result) {
        ClockRecorded(:final atUtc) => ClockDone(name, action, atUtc),
        ClockIgnoredDuplicate() => ClockInfo(name, ClockMessage.duplicate),
        ClockNotAllowed() => ClockInfo(name, ClockMessage.notAllowed),
      };
    } catch (_) {
      next = ClockInfo(name, ClockMessage.error);
    }
    if (!ref.mounted) return;
    state = next;
    _resetAfter(confirmationDuration);
  }

  /// Back to an empty keypad.
  void reset() {
    _timer?.cancel();
    final lock = _guard.remainingLock();
    state = lock == null
        ? const CodeEntry('')
        : CodeEntry(
            '',
            message: ClockMessage.locked,
            lockSeconds: _seconds(lock),
          );
  }

  void _onWrongCode() {
    _guard.recordFailure();
    final lock = _guard.remainingLock();
    if (lock == null) {
      state = const CodeEntry('', message: ClockMessage.invalidCode);
      return;
    }
    state = CodeEntry(
      '',
      message: ClockMessage.locked,
      lockSeconds: _seconds(lock),
    );
    _resetAfter(lock);
  }

  void _resetAfter(Duration d) {
    _timer?.cancel();
    _timer = Timer(d, reset);
  }

  static int _seconds(Duration d) => (d.inMilliseconds / 1000).ceil();
}
