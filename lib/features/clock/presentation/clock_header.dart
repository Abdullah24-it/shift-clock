import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/time_format.dart';
import '../../../core/providers.dart';

/// Restaurant name, live clock and today's date (device time, Amsterdam).
class ClockHeader extends ConsumerStatefulWidget {
  const ClockHeader({super.key, required this.trailing});

  final Widget trailing;

  @override
  ConsumerState<ClockHeader> createState() => _ClockHeaderState();
}

class _ClockHeaderState extends ConsumerState<ClockHeader> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = ref.read(clockProvider).nowUtc();
    final name = ref.watch(settingsProvider).value?.restaurantName ?? '';
    final locale = Localizations.localeOf(context).languageCode;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  formatLongDate(now, locale),
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
          ),
          Text(
            formatTimeWithSeconds(now),
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 12),
          widget.trailing,
        ],
      ),
    );
  }
}
