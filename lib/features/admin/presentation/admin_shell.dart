import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../attendance/presentation/attendance_screen.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../reports/presentation/report_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../workers/presentation/workers_screen.dart';
import 'admin_providers.dart';

/// Last time anyone touched the screen (updated app-wide in app.dart).
class ActivityTracker {
  DateTime lastTouch = DateTime.now();

  void touch() => lastTouch = DateTime.now();
}

final activityTrackerProvider = Provider((ref) => ActivityTracker());

/// Admin area: dashboard, attendance, workers, settings. Locks itself
/// (back to the clock screen) after [idleTimeout] without any touch.
class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({super.key});

  static const idleTimeout = Duration(minutes: 2);

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const AdminShell());

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  int _index = 0;
  late final Timer _idleCheck;

  @override
  void initState() {
    super.initState();
    ref.read(activityTrackerProvider).touch();
    _idleCheck = Timer.periodic(const Duration(seconds: 5), (_) {
      final idle = DateTime.now().difference(
        ref.read(activityTrackerProvider).lastTouch,
      );
      if (idle >= AdminShell.idleTimeout) _lock();
    });
  }

  @override
  void dispose() {
    _idleCheck.cancel();
    super.dispose();
  }

  /// Closes the admin area and every screen opened from it.
  void _lock() {
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  void _openTab(int index) => setState(() => _index = index);

  /// Month shown when the attendance tab is opened from a report.
  DateTime? _attendanceMonth;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final attention = ref.watch(dashboardProvider).value?.attentionCount ?? 0;

    final pages = [
      const DashboardScreen(),
      AttendanceScreen(
        key: ValueKey(_attendanceMonth),
        initialMonth: _attendanceMonth,
      ),
      ReportScreen(
        onGoFix: (month) => setState(() {
          _attendanceMonth = month;
          _index = 1;
        }),
      ),
      const WorkersScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _openTab,
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l.adminTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: IconButton.filledTonal(
                      key: const Key('lockAdmin'),
                      tooltip: l.adminBackToClock,
                      iconSize: 32,
                      icon: const Icon(Icons.lock),
                      onPressed: _lock,
                    ),
                  ),
                ),
              ),
              destinations: [
                NavigationRailDestination(
                  icon: Badge(
                    isLabelVisible: attention > 0,
                    label: Text('$attention'),
                    child: const Icon(Icons.dashboard_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: attention > 0,
                    label: Text('$attention'),
                    child: const Icon(Icons.dashboard),
                  ),
                  label: Text(l.navDashboard),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.event_note_outlined),
                  selectedIcon: const Icon(Icons.event_note),
                  label: Text(l.navAttendance),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.summarize_outlined),
                  selectedIcon: const Icon(Icons.summarize),
                  label: Text(l.navReports),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.people_outline),
                  selectedIcon: const Icon(Icons.people),
                  label: Text(l.navWorkers),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: Text(l.navSettings),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: pages[_index]),
          ],
        ),
      ),
    );
  }
}
