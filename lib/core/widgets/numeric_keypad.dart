import 'package:flutter/material.dart';

/// Large 3x4 keypad with an OK button underneath. Fills the space it gets.
class NumericKeypad extends StatelessWidget {
  const NumericKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    required this.onSubmit,
    required this.submitLabel,
    required this.clearLabel,
    required this.backspaceLabel,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onSubmit;
  final String submitLabel;
  final String clearLabel;
  final String backspaceLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget key(String digit) =>
        _Key(onTap: enabled ? () => onDigit(digit) : null, child: Text(digit));

    final rows = [
      [key('1'), key('2'), key('3')],
      [key('4'), key('5'), key('6')],
      [key('7'), key('8'), key('9')],
      [
        _Key(
          onTap: enabled ? onClear : null,
          tonal: true,
          semanticLabel: clearLabel,
          child: const Icon(Icons.clear, size: 36),
        ),
        key('0'),
        _Key(
          onTap: enabled ? onBackspace : null,
          tonal: true,
          semanticLabel: backspaceLabel,
          child: const Icon(Icons.backspace_outlined, size: 36),
        ),
      ],
    ];

    return Column(
      children: [
        for (final row in rows)
          Expanded(
            child: Row(children: [for (final k in row) Expanded(child: k)]),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: SizedBox.expand(
              child: FilledButton(
                onPressed: enabled ? onSubmit : null,
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.primary,
                  textStyle: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                child: Text(submitLabel),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.onTap,
    required this.child,
    this.tonal = false,
    this.semanticLabel,
  });

  final VoidCallback? onTap;
  final Widget child;
  final bool tonal;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Semantics(
        label: semanticLabel,
        button: true,
        child: Material(
          color: tonal
              ? scheme.secondaryContainer
              : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Center(
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w600,
                  color: onTap == null
                      ? scheme.onSurface.withValues(alpha: 0.3)
                      : scheme.onSurface,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: scheme.onSecondaryContainer),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows how many digits were typed, without showing the digits.
/// One circle per digit. Codes are 4 to 6 digits, so it starts with 4 empty
/// circles and adds one for each digit beyond that.
class CodeDots extends StatelessWidget {
  const CodeDots({super.key, required this.length, this.minLength = 4});

  final int length;
  final int minLength;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = length < minLength ? minLength : length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < length ? scheme.primary : Colors.transparent,
              border: Border.all(color: scheme.outline, width: 2),
            ),
          ),
      ],
    );
  }
}
