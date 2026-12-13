import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/time_format.dart';
import '../../../core/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../attendance/domain/attention_rules.dart';
import '../../backup/presentation/backup_actions.dart';
import '../../demo/demo_seed.dart';
import '../data/settings_repository.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    if (settings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final repo = ref.read(settingsRepositoryProvider);
    final limits = settings.limits;

    Widget section(String title, List<Widget> children) => Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.navSettings)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          section(l.settingsGeneral, [
            _RestaurantNameField(initial: settings.restaurantName),
            const SizedBox(height: 16),
            Text(l.adminLanguage),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'nl', label: Text('Nederlands')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {settings.localeCode},
              onSelectionChanged: (s) => repo.setLocale(s.first),
            ),
          ]),
          section(l.settingsRounding, [
            Text(l.settingsRoundingHelp),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: [
                for (final m in allowedRoundingMinutes)
                  ButtonSegment(
                    value: m,
                    label: Text(m == 0 ? l.settingsRoundingNone : '$m min'),
                  ),
              ],
              selected: {settings.roundingMinutes},
              onSelectionChanged: (s) => repo.setRoundingMinutes(s.first),
            ),
          ]),
          section(l.settingsLimits, [
            _HoursStepper(
              label: l.settingsMaxOpenShift,
              value: limits.maxOpenShift,
              min: 6,
              max: 24,
              step: 1,
              onChanged: (d) => repo.setLimits(
                AttentionLimits(
                  maxOpenShift: d,
                  maxBreak: limits.maxBreak,
                  noBreakWarn: limits.noBreakWarn,
                ),
              ),
            ),
            _HoursStepper(
              label: l.settingsMaxBreak,
              value: limits.maxBreak,
              min: 0.5,
              max: 6,
              step: 0.5,
              onChanged: (d) => repo.setLimits(
                AttentionLimits(
                  maxOpenShift: limits.maxOpenShift,
                  maxBreak: d,
                  noBreakWarn: limits.noBreakWarn,
                ),
              ),
            ),
            _HoursStepper(
              label: l.settingsNoBreakWarn,
              value: limits.noBreakWarn,
              min: 3,
              max: 12,
              step: 0.5,
              onChanged: (d) => repo.setLimits(
                AttentionLimits(
                  maxOpenShift: limits.maxOpenShift,
                  maxBreak: limits.maxBreak,
                  noBreakWarn: d,
                ),
              ),
            ),
          ]),
          section(l.settingsSecurity, [
            OutlinedButton.icon(
              icon: const Icon(Icons.pin_outlined),
              label: Text(l.settingsChangePin),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const _ChangePinDialog(),
              ),
            ),
          ]),
          section(l.backupTitle, [
            Text(l.backupHelp),
            const SizedBox(height: 4),
            Text(
              settings.lastBackupAt == null
                  ? l.backupNever
                  : l.backupLast(
                      formatDateTime(
                        settings.lastBackupAt!,
                        Localizations.localeOf(context).languageCode,
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.backup_outlined),
                  label: Text(l.backupMake),
                  onPressed: () => makeBackup(context, ref),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.settings_backup_restore),
                  label: Text(l.restoreButton),
                  onPressed: () => restoreBackup(context, ref),
                ),
              ],
            ),
          ]),
          section(l.settingsDemo, [
            Text(
              l.adminDemoCodes(
                demoWorkers.map((w) => '${w.$1} ${w.$2}').join(', '),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.dataset_outlined),
              label: Text(l.adminLoadDemo),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final result = await DemoSeed(
                  ref.read(databaseProvider),
                  nowUtc: ref.read(clockProvider).nowUtc(),
                ).run();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      l.adminDemoLoaded(result.workers, result.shifts),
                    ),
                  ),
                );
              },
            ),
          ]),
        ],
      ),
    );
  }
}

class _RestaurantNameField extends ConsumerStatefulWidget {
  const _RestaurantNameField({required this.initial});

  final String initial;

  @override
  ConsumerState<_RestaurantNameField> createState() =>
      _RestaurantNameFieldState();
}

class _RestaurantNameFieldState extends ConsumerState<_RestaurantNameField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_controller.text.trim().isEmpty) return;
    await ref
        .read(settingsRepositoryProvider)
        .setRestaurantName(_controller.text);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).editorSaved)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(labelText: l.settingsRestaurantName),
            onSubmitted: (_) => _save(),
          ),
        ),
        const SizedBox(width: 12),
        FilledButton(onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}

class _HoursStepper extends StatelessWidget {
  const _HoursStepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
  });

  final String label;
  final Duration value;
  final double min;
  final double max;
  final double step;
  final ValueChanged<Duration> onChanged;

  @override
  Widget build(BuildContext context) {
    final hours = value.inMinutes / 60;
    void set(double h) =>
        onChanged(Duration(minutes: (h.clamp(min, max) * 60).round()));
    final text = hours == hours.roundToDouble()
        ? hours.toStringAsFixed(0)
        : hours.toStringAsFixed(1);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          IconButton.outlined(
            icon: const Icon(Icons.remove),
            onPressed: hours <= min ? null : () => set(hours - step),
          ),
          SizedBox(
            width: 72,
            child: Text(
              '$text h',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton.outlined(
            icon: const Icon(Icons.add),
            onPressed: hours >= max ? null : () => set(hours + step),
          ),
        ],
      ),
    );
  }
}

class _ChangePinDialog extends ConsumerStatefulWidget {
  const _ChangePinDialog();

  @override
  ConsumerState<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends ConsumerState<_ChangePinDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(settingsRepositoryProvider);
    if (!await repo.verifyPin(_current.text)) {
      setState(() => _error = l.pinWrong);
      return;
    }
    if (!RegExp(r'^\d{4,6}$').hasMatch(_next.text)) {
      setState(() => _error = l.pinSetupHint);
      return;
    }
    if (_next.text != _repeat.text) {
      setState(() => _error = l.pinMismatch);
      return;
    }
    await repo.setPin(_next.text);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.settingsPinChanged)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget field(TextEditingController c, String label) => TextField(
      controller: c,
      obscureText: true,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      decoration: InputDecoration(labelText: label),
    );
    return AlertDialog(
      title: Text(l.settingsChangePin),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            field(_current, l.settingsCurrentPin),
            field(_next, l.settingsNewPin),
            field(_repeat, l.pinRepeatTitle),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}
