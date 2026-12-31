import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:migraine_tracker/core/theme/app_motion.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/widgets/app_snackbar.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import 'package:migraine_tracker/features/settings/providers/settings_provider.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';
import 'package:migraine_tracker/features/tracker/providers/entries_provider.dart';
import '_utils/home_utils.dart' as home_utils;
import '_widgets/home_widgets.dart';
import '_widgets/prediction_card.dart';
import 'history_page.dart';
import 'log_page.dart';
import 'view_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, required this.dob, this.name});

  final DateTime dob;
  final String? name;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _birthdayDialogShown = false;
  int? _confirmingFollowUpEntryId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeShowBirthdayDialog();
    });
  }

  Future<void> _openLogMigraine() async {
    final entries = ref.read(migraineEntriesProvider).value ?? const [];
    final todayEntry = home_utils.entryForDate(entries, DateTime.now());
    await Navigator.of(context).push(
      AppMotion.route(LogMigrainePage(entry: todayEntry)),
    );
    await _loadStats();
  }

  Future<void> _openHistory() async {
    await Navigator.of(context).push(AppMotion.route(const HistoryPage()));
  }

  Future<void> _loadStats() async {
    await ref.read(migraineEntriesProvider.notifier).reload();
    _maybeShowBirthdayDialog();
  }

  bool _isBirthdayToday() => home_utils.isBirthdayToday(widget.dob);

  Future<void> _maybeShowBirthdayDialog() async {
    if (_birthdayDialogShown || !_isBirthdayToday() || !mounted) return;
    final settingsRepository = ref.read(appSettingsRepositoryProvider);
    final nowYear = DateTime.now().year;
    final announcedYear = await settingsRepository.loadBirthdayAnnouncedYear();
    if (announcedYear == nowYear) return;

    _birthdayDialogShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          final scheme = Theme.of(context).colorScheme;
          return AlertDialog(
            title: Text(
              widget.name == null || widget.name!.isEmpty
                  ? 'Happy birthday'
                  : 'Happy birthday, ${widget.name}',
            ),
            content: Row(
              children: [
                Icon(Icons.celebration_outlined, color: scheme.secondary),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Wishing you a calm and pain-free year ahead.'),
                ),
              ],
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Thanks'),
              ),
            ],
          );
        },
      );
      await settingsRepository.saveBirthdayAnnouncedYear(nowYear);
    });
  }

  String _monthName(DateTime date) {
    const names = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${names[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final entriesState = ref.watch(migraineEntriesProvider);
    final entries = entriesState.value ?? const <MigraineEntry>[];

    if (entriesState.isLoading && entriesState.value == null) {
      return const HomeLoadingView();
    }

    final now = DateTime.now();
    final monthCount = entries
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .length;
    final yearCount = entries.where((e) => e.date.year == now.year).length;
    final lastEntry = entries.isEmpty ? null : entries.first;
    final todayEntry = home_utils.entryForDate(entries, now);
    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayEntry = home_utils.entryForDate(entries, yesterday);
    final needsYesterdayFollowUp = yesterdayEntry != null &&
        yesterdayEntry.hadMigraine &&
        yesterdayEntry.outcome == MigraineOutcome.unknown;

    final showFollowUp = needsYesterdayFollowUp ||
        (_confirmingFollowUpEntryId != null &&
            yesterdayEntry?.id == _confirmingFollowUpEntryId);
    final lastDays = home_utils.daysSince(lastEntry?.date);
    final lastText = lastEntry == null
        ? '—'
        : (lastDays == 0
              ? 'Today'
              : lastDays == 1
              ? '1d ago'
              : '${lastDays}d ago');
    final lastDetails = lastEntry == null
        ? 'Log your first migraine to track trends.'
        : 'Intensity ${lastEntry.intensity}/10 · ${home_utils.formatDate(lastEntry.date)}';
    final isBirthday = _isBirthdayToday();
    final displayName = widget.name?.trim();
    final age = home_utils.calculateAge(widget.dob);

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                HeroCard(
                  contextLabel: isBirthday ? 'Birthday' : _monthName(now),
                  title: isBirthday
                      ? (displayName == null || displayName.isEmpty
                            ? 'Happy birthday'
                            : 'Happy birthday, $displayName')
                      : (displayName == null || displayName.isEmpty
                            ? 'Migraine log'
                            : displayName),
                  subtitle: isBirthday
                      ? 'Take it easy today and keep your log handy.'
                      : 'Age $age · Local, private symptom log',
                  onTap: _openLogMigraine,
                  primaryLabel: todayEntry == null ? 'Log today' : 'Edit today',
                  primaryAction: _openLogMigraine,
                  secondaryLabel: 'History',
                  secondaryAction: _openHistory,
                  isBirthday: isBirthday,
                ),
                if (isBirthday) ...[
                  const SizedBox(height: 12),
                  const BirthdayBanner(),
                ],
                const SizedBox(height: 16),
                const PredictionCard(),
                if (showFollowUp && yesterdayEntry != null)
                  FollowUpCard(
                    key: ValueKey('follow-up-${yesterdayEntry.id}'),
                    onSelectOutcome: (outcome) async {
                      final id = yesterdayEntry.id;
                      if (id == null) return;
                      setState(() => _confirmingFollowUpEntryId = id);
                      await ref
                          .read(migraineEntriesProvider.notifier)
                          .updateOutcome(id, outcome);
                      if (!context.mounted) return;
                      AppSnackBar.showSuccess(
                        context,
                        title: 'Outcome recorded',
                        message: outcome == MigraineOutcome.resolved
                            ? 'Marked yesterday as got better.'
                            : 'Marked yesterday as persisted.',
                      );
                    },
                    onDismissComplete: () {
                      if (!mounted) return;
                      setState(() => _confirmingFollowUpEntryId = null);
                    },
                  ),
                const SizedBox(height: 24),
                const AppSectionTitle(
                  title: 'At a glance',
                  subtitle: 'Current frequency and recency',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Last episode',
                        value: lastText,
                        suffix: lastEntry == null ? 'no logs' : 'logged',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'This month',
                        value: '$monthCount',
                        suffix: monthCount == 1 ? 'episode' : 'episodes',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'This year',
                        value: '$yearCount',
                        suffix: yearCount == 1 ? 'episode' : 'episodes',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const AppSectionTitle(
                  title: 'Latest entry',
                  subtitle: 'Most recent recorded migraine',
                ),
                const SizedBox(height: 12),
                lastEntry == null
                    ? EmptyStateCard(
                        icon: Icons.note_add_outlined,
                        title: 'No entries yet',
                        subtitle: 'Log your first episode to view insights.',
                        actionLabel: 'Log entry',
                        onAction: _openLogMigraine,
                      )
                    : DetailCard(
                        title: lastEntry.causes.isEmpty
                            ? 'No triggers tagged'
                            : lastEntry.causes.take(3).join(' · '),
                        subtitle: lastDetails,
                        onTap: () => Navigator.of(context).push(
                          viewMigraineRoute(entry: lastEntry),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppStatusDot(
                              color: Theme.of(context)
                                  .colorScheme
                                  .severityColor(lastEntry.intensity),
                              size: 7,
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Theme.of(context).colorScheme.mutedText,
                            ),
                          ],
                        ),
                      ),
              ],
          ),
        ),
      ),
    );
  }
}
