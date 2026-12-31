import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import '../../_utils/stats_utils.dart';

/// Ranked horizontal trigger bar list using one calm neutral ramp with the top
/// trigger highlighted in the primary accent.
class CausesGraphCard extends StatelessWidget {
  const CausesGraphCard({
    super.key,
    required this.data,
    required this.totalEntries,
  });

  final List<CauseDatum> data;
  final int totalEntries;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalOccurrences = data.fold<int>(0, (sum, item) => sum + item.count);

    if (data.isEmpty) {
      return AppSurfaceCard(
        padding: const EdgeInsets.all(20),
        child: Text(
          'No causes tagged this month. Tag triggers when logging to see distribution.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: scheme.mutedText, height: 1.4),
        ),
      );
    }

    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Logged triggers',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '${data.length} ${data.length == 1 ? 'trigger' : 'triggers'} · $totalOccurrences total',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.mutedText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(data.length, (index) {
            final item = data[index];
            final isTop = index == 0;
            final percentInt = (item.percent * 100).round();
            final barColor = isTop
                ? scheme.primary
                : scheme.onSurface.withValues(
                    alpha: (0.34 - (index * 0.04)).clamp(0.14, 0.34),
                  );

            return Padding(
              padding: EdgeInsets.only(bottom: index < data.length - 1 ? 10 : 0),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _showDetailDialog(context, item, percentInt),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight:
                                    isTop ? FontWeight.w600 : FontWeight.w400,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${item.count} · $percentInt%',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isTop
                                  ? scheme.primary
                                  : scheme.secondaryText,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: Stack(
                          children: [
                            Container(height: 5, color: scheme.faintTrack),
                            FractionallySizedBox(
                              widthFactor: item.percent.clamp(0.02, 1.0),
                              child: Container(height: 5, color: barColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showDetailDialog(
    BuildContext context,
    CauseDatum item,
    int percentInt,
  ) {
    final scheme = Theme.of(context).colorScheme;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.label),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Logged in ${item.count} ${item.count == 1 ? 'migraine' : 'migraines'} this month.',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              'Represents $percentInt% of all tagged triggers.',
              style: TextStyle(fontSize: 13, color: scheme.secondaryText),
            ),
            if (item.avgIntensity > 0) ...[
              const SizedBox(height: 6),
              Text(
                'Average intensity with this trigger: ${item.avgIntensity.toStringAsFixed(1)}/10.',
                style: TextStyle(
                  fontSize: 13,
                  color: scheme.secondaryText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

/// Clean proportional distribution card for next-day migraine outcomes.
class OutcomePersistenceGraphCard extends StatelessWidget {
  const OutcomePersistenceGraphCard({
    super.key,
    required this.metrics,
  });

  final OutcomeMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (metrics.totalMigraines == 0) {
      return AppSurfaceCard(
        padding: const EdgeInsets.all(20),
        child: Text(
          'No migraine outcomes recorded this month.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: scheme.mutedText),
        ),
      );
    }

    final total = metrics.totalMigraines;
    final resolvedColor = scheme.positive;
    final persistedColor = scheme.severe;
    final unknownColor = scheme.onSurface.withValues(alpha: 0.20);

    final insight = metrics.unknownCount == total
        ? 'All outcomes are still unknown. Answer next-day follow-ups to fill this in.'
        : metrics.resolvedCount >= metrics.persistedCount
        ? '${metrics.resolvedPercent}% resolved before the end of the day.'
        : '${metrics.persistedPercent}% persisted through the end of the day.';

    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Outcome breakdown',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '$total ${total == 1 ? 'episode' : 'episodes'}',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.mutedText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  if (metrics.resolvedCount > 0)
                    Expanded(
                      flex: metrics.resolvedCount,
                      child: Container(color: resolvedColor),
                    ),
                  if (metrics.resolvedCount > 0 &&
                      (metrics.persistedCount > 0 || metrics.unknownCount > 0))
                    const SizedBox(width: 2),
                  if (metrics.persistedCount > 0)
                    Expanded(
                      flex: metrics.persistedCount,
                      child: Container(color: persistedColor),
                    ),
                  if (metrics.persistedCount > 0 && metrics.unknownCount > 0)
                    const SizedBox(width: 2),
                  if (metrics.unknownCount > 0)
                    Expanded(
                      flex: metrics.unknownCount,
                      child: Container(color: unknownColor),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _OutcomeColumn(
                  label: 'Got better',
                  count: metrics.resolvedCount,
                  percent: metrics.resolvedPercent,
                  dotColor: resolvedColor,
                ),
              ),
              Expanded(
                child: _OutcomeColumn(
                  label: 'Persisted',
                  count: metrics.persistedCount,
                  percent: metrics.persistedPercent,
                  dotColor: persistedColor,
                ),
              ),
              Expanded(
                child: _OutcomeColumn(
                  label: 'Unknown',
                  count: metrics.unknownCount,
                  percent: metrics.unknownPercent,
                  dotColor: unknownColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: scheme.hairline),
          const SizedBox(height: 10),
          Text(
            insight,
            style: TextStyle(fontSize: 12, color: scheme.mutedText),
          ),
        ],
      ),
    );
  }
}

class _OutcomeColumn extends StatelessWidget {
  const _OutcomeColumn({
    required this.label,
    required this.count,
    required this.percent,
    required this.dotColor,
  });

  final String label;
  final int count;
  final int percent;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppStatusDot(color: dotColor, size: 6),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: scheme.mutedText),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$count ($percent%)',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
