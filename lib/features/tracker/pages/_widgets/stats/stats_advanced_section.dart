import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';
import '../../_utils/stats_utils.dart';

/// Detailed analytics suite (toggleable) built strictly on the theme's muted
/// ramp and toned semantic tokens — zero hardcoded Material primaries.
class AdvancedStatsSection extends StatelessWidget {
  const AdvancedStatsSection({
    super.key,
    required this.entries,
    required this.allEntries,
    required this.selectedMonth,
  });

  final List<MigraineEntry> entries;
  final List<MigraineEntry> allEntries;
  final DateTime selectedMonth;

  @override
  Widget build(BuildContext context) {
    final correlations = calculateTriggerCorrelations(entries);
    final riskMultipliers = calculateTriggerRiskMultipliers(entries);
    final intervals = calculateCycleIntervalMetrics(allEntries);
    final weekdayDist = calculateWeekdayDistribution(entries);
    final severityDist = calculateSeverityDistribution(entries);
    final medRisk = calculateMedicationRisk(allEntries, selectedMonth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const AppSectionTitle(
          title: 'Detailed analytics',
          subtitle: 'Cycle periodicity, correlations, and medication safety',
        ),
        const SizedBox(height: 16),
        _PeriodicityCard(metrics: intervals),
        const SizedBox(height: 12),
        _WeekdayProfileCard(distribution: weekdayDist),
        const SizedBox(height: 12),
        _TriggerImpactCard(
          correlations: correlations,
          riskMultipliers: riskMultipliers,
        ),
        const SizedBox(height: 12),
        _SeverityVolatilityCard(distribution: severityDist),
        const SizedBox(height: 12),
        _MedicationOveruseCard(metrics: medRisk),
      ],
    );
  }
}

class _PeriodicityCard extends StatelessWidget {
  const _PeriodicityCard({required this.metrics});

  final CycleIntervalMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (metrics.intervalCount == 0) {
      return AppSurfaceCard(
        child: Text(
          'Log at least 2 migraine days to calculate cycle intervals and regularity.',
          style: TextStyle(fontSize: 13, color: scheme.mutedText),
        ),
      );
    }

    final total = metrics.intervalCount;
    final pUnder4 = metrics.intervalsUnder4Days;
    final p4to7 = metrics.intervals4to7Days;
    final p8to14 = metrics.intervals8to14Days;
    final p15plus = metrics.intervals15PlusDays;

    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Cycle periodicity',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricColumn(
                  label: 'Mean',
                  value: '${metrics.meanIntervalDays.toStringAsFixed(1)}d',
                ),
              ),
              Expanded(
                child: _MetricColumn(
                  label: 'Median',
                  value: '${metrics.medianIntervalDays.toStringAsFixed(1)}d',
                ),
              ),
              Expanded(
                child: _MetricColumn(
                  label: 'Regularity',
                  value: '${metrics.regularityScore.round()}%',
                  valueColor: metrics.regularityScore >= 70
                      ? scheme.positive
                      : metrics.regularityScore >= 40
                      ? scheme.caution
                      : scheme.severe,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  if (pUnder4 > 0)
                    Expanded(
                      flex: pUnder4,
                      child: Container(color: scheme.severe),
                    ),
                  if (p4to7 > 0)
                    Expanded(
                      flex: p4to7,
                      child: Container(color: scheme.caution),
                    ),
                  if (p8to14 > 0)
                    Expanded(
                      flex: p8to14,
                      child: Container(
                        color: scheme.positive.withValues(alpha: 0.65),
                      ),
                    ),
                  if (p15plus > 0)
                    Expanded(
                      flex: p15plus,
                      child: Container(color: scheme.positive),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _LegendItem(color: scheme.severe, text: '<4d · $pUnder4'),
              _LegendItem(color: scheme.caution, text: '4–7d · $p4to7'),
              _LegendItem(
                color: scheme.positive.withValues(alpha: 0.65),
                text: '8–14d · $p8to14',
              ),
              _LegendItem(color: scheme.positive, text: '15+d · $p15plus'),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Range ${metrics.minIntervalDays}–${metrics.maxIntervalDays}d across $total intervals',
            style: TextStyle(
              fontSize: 12,
              color: scheme.mutedText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekdayProfileCard extends StatelessWidget {
  const _WeekdayProfileCard({required this.distribution});

  final WeekdayDistribution distribution;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = distribution.days.fold<int>(0, (sum, d) => sum + d.count);

    if (total == 0) {
      return AppSurfaceCard(
        child: Text(
          'No migraine logs in this month to build a weekday profile.',
          style: TextStyle(fontSize: 13, color: scheme.mutedText),
        ),
      );
    }

    final maxCount = distribution.days.map((d) => d.count).reduce(math.max);

    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Weekday profile',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              AppBadge(
                label: 'Peak: ${distribution.peakDayName}',
                color: distribution.isWeekendPeak
                    ? scheme.caution
                    : scheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 98,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: distribution.days.map((day) {
                final isPeak = day.count == maxCount && day.count > 0;
                final height = maxCount == 0 || day.count == 0
                    ? 2.0
                    : (day.count / maxCount * 62).clamp(4.0, 62.0);
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        day.count == 0 ? '' : '${day.count}',
                        style: TextStyle(
                          fontSize: 10,
                          color: isPeak ? scheme.primary : scheme.mutedText,
                          fontWeight:
                              isPeak ? FontWeight.w600 : FontWeight.w400,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 18,
                        height: height,
                        decoration: BoxDecoration(
                          color: day.count == 0
                              ? scheme.faintTrack
                              : isPeak
                              ? scheme.primary
                              : scheme.onSurface.withValues(alpha: 0.22),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        day.shortName,
                        style: TextStyle(
                          fontSize: 11,
                          color: isPeak ? scheme.onSurface : scheme.mutedText,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TriggerImpactCard extends StatelessWidget {
  const _TriggerImpactCard({
    required this.correlations,
    required this.riskMultipliers,
  });

  final List<TriggerCorrelation> correlations;
  final List<TriggerRiskMultiplier> riskMultipliers;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (correlations.isEmpty && riskMultipliers.isEmpty) {
      return AppSurfaceCard(
        child: Text(
          'Tag multiple triggers on entries to surface impact deltas and co-occurrences.',
          style: TextStyle(fontSize: 13, color: scheme.mutedText),
        ),
      );
    }

    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Trigger impact & pairs',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          if (riskMultipliers.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...riskMultipliers.take(4).map((item) {
              final isHigher = item.intensityDelta >= 0;
              final sign = isHigher ? '+' : '';
              final tint = isHigher ? scheme.severe : scheme.positive;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.cause,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    Text(
                      '${item.avgIntensityWith.toStringAsFixed(1)}/10',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.mutedText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '$sign${item.intensityDelta.toStringAsFixed(1)}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: tint,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (correlations.isNotEmpty) ...[
            if (riskMultipliers.isNotEmpty) ...[
              const SizedBox(height: 4),
              Divider(height: 1, color: scheme.hairline),
              const SizedBox(height: 12),
            ],
            Text(
              'Common pairs',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: scheme.mutedText,
              ),
            ),
            const SizedBox(height: 8),
            ...correlations.take(3).map(
              (corr) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${corr.causeA} + ${corr.causeB}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${corr.coOccurrences}x · ${corr.correlationPercent.round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.secondaryText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SeverityVolatilityCard extends StatelessWidget {
  const _SeverityVolatilityCard({required this.distribution});

  final SeverityDistribution distribution;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (distribution.totalCount == 0) {
      return AppSurfaceCard(
        child: Text(
          'No migraine logs in this month to measure severity brackets.',
          style: TextStyle(fontSize: 13, color: scheme.mutedText),
        ),
      );
    }

    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Severity & volatility',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              AppBadge(
                label: 'σ ${distribution.standardDeviation.toStringAsFixed(2)}',
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  if (distribution.mildCount > 0)
                    Expanded(
                      flex: distribution.mildCount,
                      child: Container(color: scheme.positive),
                    ),
                  if (distribution.moderateCount > 0)
                    Expanded(
                      flex: distribution.moderateCount,
                      child: Container(color: scheme.caution),
                    ),
                  if (distribution.severeCount > 0)
                    Expanded(
                      flex: distribution.severeCount,
                      child: Container(color: scheme.severe),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricColumn(
                  label: 'Mild (1–3)',
                  value:
                      '${distribution.mildCount} (${distribution.mildPercent.round()}%)',
                  dotColor: scheme.positive,
                ),
              ),
              Expanded(
                child: _MetricColumn(
                  label: 'Mod (4–6)',
                  value:
                      '${distribution.moderateCount} (${distribution.moderatePercent.round()}%)',
                  dotColor: scheme.caution,
                ),
              ),
              Expanded(
                child: _MetricColumn(
                  label: 'Severe (7–10)',
                  value:
                      '${distribution.severeCount} (${distribution.severePercent.round()}%)',
                  dotColor: scheme.severe,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MedicationOveruseCard extends StatelessWidget {
  const _MedicationOveruseCard({required this.metrics});

  final MedicationRiskMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (badgeColor, badgeLabel) = switch (metrics.riskLevel) {
      MedicationOveruseLevel.high => (scheme.severe, 'High risk'),
      MedicationOveruseLevel.caution => (scheme.caution, 'Caution'),
      MedicationOveruseLevel.low => (scheme.positive, 'Safe'),
    };
    final ratio = (metrics.medicationDaysThisMonth / 12.0).clamp(0.0, 1.0);

    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Medication overuse guard',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              AppBadge(
                label: badgeLabel,
                color: badgeColor,
                dotColor: badgeColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: scheme.faintTrack,
              valueColor: AlwaysStoppedAnimation(badgeColor),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            metrics.riskMessage,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: scheme.secondaryText,
            ),
          ),
          if (metrics.consecutiveDaysMax > 1) ...[
            const SizedBox(height: 6),
            Text(
              'Longest consecutive streak: ${metrics.consecutiveDaysMax} days',
              style: TextStyle(
                fontSize: 12,
                color: scheme.mutedText,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.value,
    this.valueColor,
    this.dotColor,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (dotColor != null) ...[
              AppStatusDot(color: dotColor!, size: 6),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: scheme.mutedText),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: valueColor ?? scheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppStatusDot(color: color, size: 6),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            fontSize: 11,
            color: scheme.mutedText,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
