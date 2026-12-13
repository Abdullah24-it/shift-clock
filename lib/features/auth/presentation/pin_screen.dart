import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/security/attempt_guard.dart';
import '../../../core/widgets/numeric_keypad.dart';
import '../../../l10n/app_localizations.dart';
import '../../admin/presentation/admin_shell.dart';

/// Shared across visits so closing the screen does not reset the lock.
final pinGuardProvider = Provider(
  (ref) => AttemptGuard(clock: ref.read(clockProvider)),
);

enum _Step { loading, setup, repeat, verify }

/// First launch: choose + repeat the owner PIN. Afterwards: enter it.
class PinScreen extends ConsumerStatefulWidget {
  const PinScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const PinScreen());

  @override
  ConsumerState<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends ConsumerState<PinScreen> {
  _Step _step = _Step.loading;
  String _pin = '';
  String _firstPin = '';
  String? _error;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    ref.read(settingsRepositoryProvider).load().then((s) {
      if (!mounted) return;
      setState(() => _step = s.hasPin ? _Step.verify : _Step.setup);
    });
  }

  AttemptGuard get _guard => ref.read(pinGuardProvider);

  void _digit(String d) {
    if (_pin.length < 6) setState(() => _pin += d);
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (_checking || _pin.length < 4) {
      setState(() => _error = l.pinSetupHint);
      return;
    }
    final lock = _guard.remainingLock();
    if (lock != null) {
      setState(() => _error = l.clockLocked(lock.inSeconds + 1));
      return;
    }
    final settings = ref.read(settingsRepositoryProvider);
    switch (_step) {
      case _Step.setup:
        setState(() {
          _firstPin = _pin;
          _pin = '';
          _error = null;
          _step = _Step.repeat;
        });
      case _Step.repeat:
        if (_pin != _firstPin) {
          setState(() {
            _pin = '';
            _firstPin = '';
            _error = l.pinMismatch;
            _step = _Step.setup;
          });
          return;
        }
        await settings.setPin(_pin);
        _openAdmin();
      case _Step.verify:
        setState(() => _checking = true);
        final ok = await settings.verifyPin(_pin);
        if (!mounted) return;
        if (ok) {
          _guard.recordSuccess();
          _openAdmin();
          return;
        }
        _guard.recordFailure();
        final locked = _guard.remainingLock();
        setState(() {
          _checking = false;
          _pin = '';
          _error = locked == null
              ? l.pinWrong
              : l.clockLocked(locked.inSeconds + 1);
        });
      case _Step.loading:
        break;
    }
  }

  void _openAdmin() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(AdminShell.route());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = switch (_step) {
      _Step.setup => l.pinSetupTitle,
      _Step.repeat => l.pinRepeatTitle,
      _ => l.pinEnterTitle,
    };

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: _step == _Step.loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  if (_step == _Step.setup)
                    Text(l.pinSetupHint, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 16),
                  CodeDots(length: _pin.length),
                  SizedBox(
                    height: 48,
                    child: Center(
                      child: Text(
                        _error ?? '',
                        key: const Key('pinError'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 420,
                          maxHeight: 560,
                        ),
                        child: NumericKeypad(
                          enabled: !_checking,
                          onDigit: _digit,
                          onBackspace: () => setState(() {
                            if (_pin.isNotEmpty) {
                              _pin = _pin.substring(0, _pin.length - 1);
                            }
                          }),
                          onClear: () => setState(() => _pin = ''),
                          onSubmit: _submit,
                          submitLabel: l.clockOk,
                          clearLabel: l.clockClear,
                          backspaceLabel: l.clockBackspace,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
