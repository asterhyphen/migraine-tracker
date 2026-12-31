import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:migraine_tracker/core/utils/date_utils.dart';
import 'package:migraine_tracker/core/widgets/app_animated.dart';
import 'package:migraine_tracker/core/widgets/app_snackbar.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import 'package:migraine_tracker/features/settings/providers/settings_provider.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';
import 'package:migraine_tracker/features/tracker/pages/_utils/stats_utils.dart'
    as stats_utils;
import 'package:migraine_tracker/features/tracker/pages/_widgets/stats_widgets.dart'
    as stats_widgets;
import 'package:migraine_tracker/features/tracker/pages/view_page.dart';
import 'package:migraine_tracker/features/tracker/providers/entries_provider.dart';

class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _compareMonth;

  Future<void> _loadStats() async {
    await ref.read(migraineEntriesProvider.notifier).reload();
  }

  @override
  Widget build(BuildContext context) {
    final entriesState = ref.watch(migraineEntriesProvider);
    final entries = entriesState.value ?? const <MigraineEntry>[];

    if (entriesState.isLoading && entriesState.value == null) {
      return const stats_widgets.StatsLoadingView();
    }

    final monthOptions = stats_utils.buildMonthOptions(entries);
    final selectedMonth = monthOptions.any(
      (month) => stats_utils.isSameMonth(month, _selectedMonth),
    )
        ? _selectedMonth
        : monthOptions.first;
    final compareMonth = stats_utils.validatedCompareMonth(
      options: monthOptions,
      selectedMonth: selectedMonth,
      currentCompare: _compareMonth,
    );

    final filtered = entries.where((e) {
      return e.date.year == selectedMonth.year &&
          e.date.month == selectedMonth.month;
    }).toList();
    final compared = compareMonth == null
        ? <MigraineEntry>[]
        : entries.where((e) {
            return e.date.year == compareMonth.year &&
                e.date.month == compareMonth.month;
          }).toList();

    final monthStats = stats_utils.buildWeeklyFrequency(filtered, selectedMonth);
    final avgStats = stats_utils.buildWeeklyAverages(filtered, selectedMonth);
    final causes = stats_utils.buildCauseStats(filtered);
    final outcomeMetrics = stats_utils.calculateOutcomeMetrics(filtered);
    final painkillerPercent = stats_utils.painkillerUsage(filtered);
    final intensitySeries = filtered.reversed
        .map((e) => e.intensity)
        .toList()
        .take(14)
        .toList();

    final highestMonthInfo = stats_utils.findHighestMigraineMonth(entries);
    final isSelectedHighestMonth = highestMonthInfo != null &&
        highestMonthInfo.migraineCount > 0 &&
        stats_utils.isSameMonth(highestMonthInfo.month, selectedMonth);

    final summary = stats_utils.buildSummary(
      filtered,
      allEntries: entries,
      onHighestPainDayTap: () {
        if (filtered.isEmpty) return;
        final highestPainEntry = filtered.reduce((a, b) {
          if (a.intensity == b.intensity) {
            return a.date.isAfter(b.date) ? a : b;
          }
          return a.intensity > b.intensity ? a : b;
        });
        Navigator.of(context).push(viewMigraineRoute(entry: highestPainEntry));
      },
      onHighestMonthTap: (month) {
        setState(() {
          _selectedMonth = month;
          _compareMonth = stats_utils.validatedCompareMonth(
            options: monthOptions,
            selectedMonth: month,
            currentCompare: _compareMonth,
          );
        });
      },
    );

    final overallAvg = entries.isEmpty
        ? 0.0
        : entries.map((e) => e.intensity).reduce((a, b) => a + b) /
            entries.length;
    final selectedAvg = filtered.isEmpty
        ? 0.0
        : filtered.map((e) => e.intensity).reduce((a, b) => a + b) /
            filtered.length;
    final comparison = compareMonth == null
        ? <stats_utils.ComparisonItem>[]
        : stats_utils.buildComparisonItems(
            selectedSource: filtered,
            compareSource: compared,
            selectedMonth: selectedMonth,
            compareMonth: compareMonth,
          );
    final progressComparison = stats_utils.buildMonthlyProgressComparison(
      allEntries: entries,
      selectedMonth: selectedMonth,
    );

    final isAdvancedStats =
        ref.watch(appSettingsProvider).value?.advancedStatsEnabled ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: const Text('Detailed'),
              selected: isAdvancedStats,
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              onSelected: (val) {
                ref
                    .read(appSettingsProvider.notifier)
                    .setAdvancedStatsEnabled(val);
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: entries.isEmpty
              ? const stats_widgets.StatsEmptyState()
              : AppEntrance(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      stats_widgets.StatsFilterBar(
                        selectedMonth: selectedMonth,
                        compareMonth: compareMonth,
                        options: monthOptions,
                        onSelectedChanged: (month) {
                          setState(() {
                            _selectedMonth = month;
                            _compareMonth = stats_utils.validatedCompareMonth(
                              options: monthOptions,
                              selectedMonth: month,
                              currentCompare: _compareMonth,
                            );
                          });
                        },
                        onCompareChanged: (month) {
                          setState(() => _compareMonth = month);
                        },
                      ),
                      const SizedBox(height: 16),
                      stats_widgets.StatsHeroCard(
                        totalEntries: filtered.length,
                        monthLabel: stats_utils.monthLabelFull(selectedMonth),
                        compareLabel: compareMonth == null
                            ? null
                            : stats_utils.monthLabelFull(compareMonth),
                        isHighestMonth: isSelectedHighestMonth,
                        comparison: progressComparison,
                      ),
                      if (filtered.isEmpty) ...[
                        const SizedBox(height: 12),
                        stats_widgets.SelectedMonthEmptyState(
                          monthLabel: stats_utils.monthLabelFull(selectedMonth),
                        ),
                      ],
                      const SizedBox(height: 24),
                      const AppSectionTitle(
                        title: 'Summary',
                        subtitle: 'Key figures for the selected month',
                      ),
                      const SizedBox(height: 12),
                      stats_widgets.StatsSummaryGrid(items: summary),
                      if (compareMonth != null) ...[
                        const SizedBox(height: 24),
                        AppSectionTitle(
                          title: 'Comparison',
                          subtitle:
                              '${stats_utils.monthLabelFull(selectedMonth)} vs ${stats_utils.monthLabelFull(compareMonth)}',
                        ),
                        const SizedBox(height: 12),
                        stats_widgets.StatsComparisonGrid(items: comparison),
                      ],
                      const SizedBox(height: 28),
                      AppSectionTitle(
                        title: 'Calendar',
                        subtitle:
                            'Tap any marked day to inspect the entry',
                      ),
                      const SizedBox(height: 12),
                      stats_widgets.AppleCalendarCard(
                        month: selectedMonth,
                        entries: filtered,
                        onDayTap: (date, entry) {
                          if (entry != null) {
                            Navigator.of(context).push(
                              viewMigraineRoute(entry: entry),
                            );
                          } else {
                            AppSnackBar.showInfo(
                              context,
                              title: formatDdMmYyyy(date),
                              message: 'No migraine logged on this day.',
                              duration: const Duration(seconds: 2),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 28),
                      const AppSectionTitle(
                        title: 'Trends',
                        subtitle: 'Intensity over time and weekly breakdown',
                      ),
                      const SizedBox(height: 12),
                      stats_widgets.IntensityTrendChartCard(
                        values: intensitySeries,
                        selectedAvg: selectedAvg,
                        overallAvg: overallAvg,
                        monthLabel: stats_utils.monthLabelFull(selectedMonth),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: stats_widgets.WeeklyBarChartCard(
                              title: 'Weekly count',
                              data: monthStats,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: stats_widgets.WeeklyBarChartCard(
                              title: 'Weekly intensity',
                              data: avgStats,
                              decimals: 1,
                              maxOverride: 10.0,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      stats_widgets.PainkillerGaugeCard(
                        value: painkillerPercent,
                      ),
                      const SizedBox(height: 28),
                      const AppSectionTitle(
                        title: 'Triggers',
                        subtitle: 'Frequency of logged causes this month',
                      ),
                      const SizedBox(height: 12),
                      stats_widgets.CausesGraphCard(
                        data: causes,
                        totalEntries: filtered.length,
                      ),
                      const SizedBox(height: 28),
                      const AppSectionTitle(
                        title: 'Persistence',
                        subtitle: 'Whether attacks resolved or persisted',
                      ),
                      const SizedBox(height: 12),
                      stats_widgets.OutcomePersistenceGraphCard(
                        metrics: outcomeMetrics,
                      ),
                      AppCollapsible(
                        visible: isAdvancedStats,
                        child: stats_widgets.AdvancedStatsSection(
                          entries: filtered,
                          allEntries: entries,
                          selectedMonth: selectedMonth,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
