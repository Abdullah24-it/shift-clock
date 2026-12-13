import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/time_format.dart';
import '../../../core/widgets/numeric_keypad.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/pin_screen.dart';
import '../data/clock_service.dart';
import 'clock_controller.dart';
import 'clock_header.dart';

/// Worker-facing home screen. Shows no hours or other workers' data.
class ClockScreen extends ConsumerWidget {
  const ClockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(clockControllerProvider);
    final l = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ClockHeader(
              trailing: Opacity(
                opacity: 0.5,
                child: TextButton.icon(
                  key: const Key('adminButton'),
                  onPressed: () {
                    ref.read(clockControllerProvider.notifier).reset();
                    Navigator.of(context).push(PinScreen.route());
                  },
                  icon: const Icon(Icons.lock_outline),
                  label: Text(l.adminButton),
                ),
              ),
            ),
            const Divider(height: 24),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: switch (state) {
                  CodeEntry() => _CodeEntryView(state: state),
                  WorkerActions() => _ActionsView(state: state),
                  ClockDone() => _DoneView(state: state),
                  ClockInfo() => _InfoView(state: state),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String clockMessageText(AppLocalizations l, ClockMessage m, {int? seconds}) =>
    switch (m) {
      ClockMessage.invalidCode => l.clockInvalidCode,
      ClockMessage.codeTooShort => l.clockCodeTooShort,
      ClockMessage.locked => l.clockLocked(seconds ?? 0),
      ClockMessage.duplicate => l.clockDuplicate,
      ClockMessage.notAllowed => l.clockNotAllowed,
      ClockMessage.error => l.clockError,
    };

class _CodeEntryView extends ConsumerWidget {
  const _CodeEntryView({required this.state});

  final CodeEntry state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(clockControllerProvider.notifier);
    final message = state.message;

    final prompt = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l.clockEnterCode,
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        CodeDots(length: state.code.length),
        const SizedBox(height: 24),
        SizedBox(
          height: 72,
          child: message == null
              ? null
              : Text(
                  clockMessageText(l, message, seconds: state.lockSeconds),
                  key: const Key('clockMessage'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
        ),
      ],
    );

    final keypad = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460, maxHeight: 620),
      child: NumericKeypad(
        enabled: !state.isLocked,
        onDigit: controller.addDigit,
        onBackspace: controller.backspace,
        onClear: controller.clear,
        onSubmit: controller.submit,
        submitLabel: l.clockOk,
        clearLabel: l.clockClear,
        backspaceLabel: l.clockBackspace,
      ),
    );

    return LayoutBuilder(
      builder: (context, c) {
        final landscape = c.maxWidth > c.maxHeight;
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: landscape
              ? Row(
                  children: [
                    Expanded(child: prompt),
                    const SizedBox(width: 24),
                    Expanded(child: Center(child: keypad)),
                  ],
                )
              : Column(
                  children: [
                    prompt,
                    Expanded(child: Center(child: keypad)),
                  ],
                ),
        );
      },
    );
  }
}

class _ActionsView extends ConsumerWidget {
  const _ActionsView({required this.state});

  final WorkerActions state;

  static const _colors = {
    ClockAction.clockIn: Color(0xFF2E7D32),
    ClockAction.startBreak: Color(0xFFEF8F00),
    ClockAction.endBreak: Color(0xFF1565C0),
    ClockAction.clockOut: Color(0xFFC62828),
  };

  static const _icons = {
    ClockAction.clockIn: Icons.login,
    ClockAction.startBreak: Icons.free_breakfast_outlined,
    ClockAction.endBreak: Icons.play_arrow,
    ClockAction.clockOut: Icons.logout,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(clockControllerProvider.notifier);
    final actions = state.status.allowedActions;
    final onBreak = state.status == WorkerClockState.onBreak;

    String label(ClockAction a) => switch (a) {
      ClockAction.clockIn => l.clockActionClockIn,
      ClockAction.startBreak => l.clockActionStartBreak,
      ClockAction.endBreak => l.clockActionEndBreak,
      ClockAction.clockOut => l.clockActionClockOut,
    };

    Widget big(ClockAction a) => SizedBox(
      width: 340,
      height: 140,
      child: FilledButton.icon(
        key: Key('action_${a.name}'),
        onPressed: state.busy ? null : () => controller.perform(a),
        style: FilledButton.styleFrom(
          backgroundColor: _colors[a],
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        icon: Icon(_icons[a], size: 40),
        label: Text(label(a), textAlign: TextAlign.center),
      ),
    );

    // On break, End Break is the main action; Clock Out (which also ends
    // the break) is offered smaller.
    final main = onBreak ? [ClockAction.endBreak] : actions;
    final secondary = onBreak ? [ClockAction.clockOut] : const <ClockAction>[];

    final status = switch (state.status) {
      WorkerClockState.notClockedIn => l.clockStatusNotClockedIn,
      WorkerClockState.working => l.clockStatusWorking,
      WorkerClockState.onBreak => l.clockStatusOnBreak,
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            Text(
              l.clockHello(state.worker.name),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(status, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 32),
            Wrap(
              spacing: 24,
              runSpacing: 24,
              alignment: WrapAlignment.center,
              children: [for (final a in main) big(a)],
            ),
            for (final a in secondary) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                key: Key('action_${a.name}'),
                onPressed: state.busy ? null : () => controller.perform(a),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _colors[a],
                  side: BorderSide(color: _colors[a]!, width: 2),
                  minimumSize: const Size(280, 72),
                ),
                icon: Icon(_icons[a]),
                label: Text(label(a)),
              ),
            ],
            const SizedBox(height: 32),
            TextButton(
              onPressed: controller.reset,
              style: TextButton.styleFrom(
                minimumSize: const Size(200, 64),
                textStyle: const TextStyle(fontSize: 22),
              ),
              child: Text(l.cancel),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoneView extends StatelessWidget {
  const _DoneView({required this.state});

  final ClockDone state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final done = switch (state.action) {
      ClockAction.clockIn => l.clockDoneClockIn,
      ClockAction.startBreak => l.clockDoneStartBreak,
      ClockAction.endBreak => l.clockDoneEndBreak,
      ClockAction.clockOut => l.clockDoneClockOut,
    };
    return _Centered(
      icon: Icons.check_circle,
      iconColor: const Color(0xFF2E7D32),
      lines: [
        Text(
          state.workerName,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(done, style: theme.textTheme.displayMedium),
        Text(
          l.clockAtTime(formatTime(state.atUtc)),
          style: theme.textTheme.headlineMedium,
        ),
      ],
    );
  }
}

class _InfoView extends StatelessWidget {
  const _InfoView({required this.state});

  final ClockInfo state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _Centered(
      icon: Icons.info_outline,
      iconColor: theme.colorScheme.primary,
      lines: [
        Text(
          state.workerName,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          clockMessageText(l, state.message),
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({
    required this.icon,
    required this.iconColor,
    required this.lines,
  });

  final IconData icon;
  final Color iconColor;
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, size: 120, color: iconColor),
          const SizedBox(height: 16),
          for (final line in lines) ...[line, const SizedBox(height: 8)],
        ],
      ),
    ),
  );
}
