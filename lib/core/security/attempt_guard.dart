import '../time/clock.dart';

/// Slows down guessing: after [maxAttempts] wrong codes in a row, input is
/// locked for [lockDuration]. Used for worker codes and the owner PIN.
class AttemptGuard {
  AttemptGuard({
    this.maxAttempts = 5,
    this.lockDuration = const Duration(seconds: 30),
    this._clock = const Clock(),
  });

  final int maxAttempts;
  final Duration lockDuration;
  final Clock _clock;

  int _failures = 0;
  DateTime? _lockedUntil;

  /// Time left on the lock, or null when input is allowed.
  Duration? remainingLock() {
    final until = _lockedUntil;
    if (until == null) return null;
    final left = until.difference(_clock.nowUtc());
    if (left <= Duration.zero) {
      _lockedUntil = null;
      return null;
    }
    return left;
  }

  bool get isLocked => remainingLock() != null;

  void recordFailure() {
    _failures++;
    if (_failures >= maxAttempts) {
      _failures = 0;
      _lockedUntil = _clock.nowUtc().add(lockDuration);
    }
  }

  void recordSuccess() => _failures = 0;
}
