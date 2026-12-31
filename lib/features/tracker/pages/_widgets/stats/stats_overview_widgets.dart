import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import '../../_utils/stats_utils.dart';

class StatsLoadingView extends StatelessWidget {
  const StatsLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget bar({double? width, double height = 16, double radius = 8}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: scheme.raisedSurface,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          bar(height: 68, radius: 14),
          const SizedBox(height: 16),
          bar(height: 112, radius: 16),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: bar(height: 84, radius: 14)),
              const SizedBox(width: 12),
              Expanded(child: bar(height: 84, radius: 14)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: bar(height: 84, radius: 14)),
              const SizedBox(width: 12),
              Expanded(child: bar(height: 84, radius: 14)),
            ],
          ),
          const SizedBox(height: 24),
          bar(height: 260, radius: 16),
        ],
      ),
    );
  }
}

class StatsEmptyState extends StatelessWidget {
  const StatsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(Icons.insights_outlined, size: 28, color: scheme.mutedText),
          const SizedBox(height: 12),
          Text(
            'No data yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Log your first migraine entry to view monthly patterns, triggers, and intensity history.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: scheme.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class SelectedMonthEmptyState extends StatelessWidget {
  const SelectedMonthEmptyState({super.key, required this.monthLabel});

  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 12,
      color: scheme.raisedSurface,
      child: Row(
        children: [
          Icon(Icons.event_available_outlined, size: 18, color: scheme.positive),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'No migraines logged in $monthLabel',
              style: TextStyle(fontSize: 13, color: scheme.secondaryText),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact side-by-side Month and Compare selectors in a single quiet bar.
class StatsFilterBar extends StatelessWidget {
  const StatsFilterBar({
    super.key,
    required this.selectedMonth,
    required this.compareMonth,
    required this.options,
    required this.onSelectedChanged,
    required this.onCompareChanged,
  });

  final DateTime selectedMonth;
  final DateTime? compareMonth;
  final List<DateTime> options;
  final ValueChanged<DateTime> onSelectedChanged;
  final ValueChanged<DateTime?> onCompareChanged;

  @override
  Widget build(BuildContext context) {
    final compareOptions = options
        .where((m) => !isSameMonth(m, selectedMonth))
        .toList();

    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<DateTime>(
            initialValue: selectedMonth,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Month',
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: options
                .map(
                  (m) => DropdownMenuItem<DateTime>(
                    value: m,
                    child: Text(
                      monthLabelFull(m),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) onSelectedChanged(value);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<DateTime?>(
            initialValue: compareMonth,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Compare',
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: [
              const DropdownMenuItem<DateTime?>(
                value: null,
                child: Text(
                  'None',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              ...compareOptions.map(
                (m) => DropdownMenuItem<DateTime?>(
                  value: m,
                  child: Text(
                    monthLabelFull(m),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
            onChanged: onCompareChanged,
          ),
        ),
      ],
    );
  }
}

/// Editorial month header merging total count, peak marker, and progress delta.
class StatsHeroCard extends StatelessWidget {
  const StatsHeroCard({
    super.key,
    required this.totalEntries,
    required this.monthLabel,
    required this.comparison,
    this.compareLabel,
    this.isHighestMonth = false,
  });

  final int totalEntries;
  final String monthLabel;
  final MonthlyProgressComparison comparison;
  final String? compareLabel;
  final bool isHighestMonth;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final trendColor = switch (comparison.status) {
      MonthlyProgressStatus.better => scheme.positive,
      MonthlyProgressStatus.worse => scheme.severe,
      MonthlyProgressStatus.steady => scheme.caution,
      MonthlyProgressStatus.mixed => scheme.tertiary,
      MonthlyProgressStatus.insufficient => scheme.mutedText,
    };
    final trendIcon = switch (comparison.status) {
      MonthlyProgressStatus.better => Icons.trending_down_rounded,
      MonthlyProgressStatus.worse => Icons.trending_up_rounded,
      MonthlyProgressStatus.steady => Icons.trending_flat_rounded,
      MonthlyProgressStatus.mixed => Icons.swap_horiz_rounded,
      MonthlyProgressStatus.insufficient => Icons.schedule_rounded,
    };

    return AppSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  monthLabel,
                  style: textTheme.displayMedium?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (isHighestMonth)
                AppBadge(
                  label: 'Peak month',
                  color: scheme.severe,
                  dotColor: scheme.severe,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$totalEntries',
                style: textTheme.displayLarge?.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  compareLabel == null
                      ? '${totalEntries == 1 ? 'episode' : 'episodes'} logged'
                      : '${totalEntries == 1 ? 'episode' : 'episodes'} · vs $compareLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: scheme.mutedText),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: scheme.hairline),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(trendIcon, size: 16, color: trendColor),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            comparison.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            comparison.periodLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.mutedText,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      comparison.message,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.mutedText,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Responsive 2-column grid of quiet number-first summary tiles.
class StatsSummaryGrid extends StatelessWidget {
  const StatsSummaryGrid({super.key, required this.items});

  final List<SummaryItem> items;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (int i = 0; i < items.length; i += 2) {
      final left = items[i];
      final right = i + 1 < items.length ? items[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _SummaryStatTile(item: left)),
              const SizedBox(width: 12),
              Expanded(
                child: right != null
                    ? _SummaryStatTile(item: right)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < items.length) rows.add(const SizedBox(height: 12));
    }
    return Column(children: rows);
  }
}

class _SummaryStatTile extends StatelessWidget {
  const _SummaryStatTile({required this.item});

  final SummaryItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasTap = item.onTap != null;

    return AppSurfaceCard(
      padding: const EdgeInsets.all(14),
      radius: 14,
      onTap: item.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: scheme.mutedText),
                ),
              ),
              if (hasTap)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: scheme.mutedText,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: scheme.mutedText),
          ),
        ],
      ),
    );
  }
}

/// Balanced month-over-month comparison cards with medically accurate delta
/// colors (lower migraine frequency/intensity is positive).
class StatsComparisonGrid extends StatelessWidget {
  const StatsComparisonGrid({super.key, required this.items});

  final List<ComparisonItem> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          Builder(
            builder: (context) {
              final item = items[i];
              final isNeutral = item.deltaLabel == 'No change';
              final isHigher = item.deltaLabel.startsWith('+');
              // For migraine metrics, a decrease is positive; an increase is severe.
              final deltaColor = isNeutral
                  ? scheme.mutedText
                  : isHigher
                  ? scheme.severe
                  : scheme.positive;

              return AppSurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                radius: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${item.selectedValue} vs ${item.compareValue}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.deltaLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: deltaColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          if (i < items.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}
