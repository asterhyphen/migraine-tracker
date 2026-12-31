import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';
import '../models/prediction_result.dart';

/// Interpretable log-odds migraine risk forecaster combining:
/// 1. Robust EWMA + MAD-trimmed inter-episode cycle hazard
/// 2. Empirical survival CDF (fraction of historical gaps <= current stretch)
/// 3. Next-day outcome persistence carry-over
/// 4. Laplace-smoothed weekday probability (using pain-free logs when available)
/// 5. Short-term attack clustering & decayed intensity load
/// 6. Unique-day medication overuse (MOH) rebound risk
/// 7. Continuous user-feedback calibration bias
class MigrainePredictionService {
  const MigrainePredictionService();

  PredictionResult predictRisk({
    required List<MigraineEntry> entries,
    DateTime? targetDate,
    double calibrationBias = 0.0,
    double? accuracyRate,
    int totalFeedbackCount = 0,
    double? brierScore,
  }) {
    final rawTarget = targetDate ?? DateTime.now();
    final target = DateTime(rawTarget.year, rawTarget.month, rawTarget.day);

    // Deduplicate by calendar day (prefer migraine entries if multiple exist).
    final dayMap = <DateTime, MigraineEntry>{};
    for (final entry in entries) {
      final day = DateTime(entry.date.year, entry.date.month, entry.date.day);
      final existing = dayMap[day];
      if (existing == null ||
          (entry.hadMigraine && !existing.hadMigraine) ||
          (entry.hadMigraine == existing.hadMigraine &&
              entry.intensity > existing.intensity)) {
        dayMap[day] = entry;
      }
    }

    final migraineEntries = dayMap.entries
        .where((e) => e.value.hadMigraine && !e.key.isAfter(target))
        .map((e) => e.value)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final painFreeDays = dayMap.entries
        .where((e) => !e.value.hadMigraine && !e.key.isAfter(target))
        .map((e) => e.key)
        .toList();

    if (migraineEntries.length < 2) {
      final daysSince = migraineEntries.isEmpty
          ? 0
          : target
              .difference(_dateOnly(migraineEntries.first.date))
              .inDays
              .clamp(0, 999);
      return PredictionResult(
        riskLevel: PredictionRisk.low,
        probability: 0.15,
        factors: const [
          RiskFactor(
            title: 'Needs more history',
            description:
                'Log at least 2 migraine days to estimate your personal cycle and risk drivers.',
            impactWeight: 0.0,
            icon: Icons.hourglass_empty_rounded,
          ),
        ],
        recommendations: const [
          'Keep logging episodes along with probable triggers.',
          'Record pain-free check-ins so weekday accuracy improves.',
        ],
        hasSufficientData: false,
        meanIntervalDays: null,
        daysSinceLast: daysSince,
        accuracyRate: accuracyRate,
        totalFeedbackCount: totalFeedbackCount,
        confidence: PredictionConfidence.learning,
        episodesAnalyzed: migraineEntries.length,
        painFreeDaysLogged: painFreeDays.length,
        brierScore: brierScore,
      );
    }

    final latestDay = _dateOnly(migraineEntries.first.date);
    final daysSinceLast = target.difference(latestDay).inDays.clamp(0, 999);

    // 1. Inter-migraine intervals (most recent first, distinct days only).
    final rawIntervals = <int>[];
    for (int i = 0; i < migraineEntries.length - 1; i++) {
      final dNew = _dateOnly(migraineEntries[i].date);
      final dOld = _dateOnly(migraineEntries[i + 1].date);
      final diff = dNew.difference(dOld).inDays;
      if (diff > 0) rawIntervals.add(diff);
    }

    final cycleStats = _robustCycleStats(rawIntervals);
    final robustCycle = cycleStats.cycleDays;
    final spread = cycleStats.spreadDays;
    final sampleConfidence = (rawIntervals.length / 6.0).clamp(0.35, 1.0);

    // Prior daily migraine rate (shrunk gently toward 0.18 with pseudo-days).
    final firstDay = _dateOnly(migraineEntries.last.date);
    final observedSpanDays = math.max(
      7,
      target.difference(firstDay).inDays + 1,
    );
    final baseDailyRate = (migraineEntries.length + 1.8) /
        (observedSpanDays + 10.0);
    double logOdds = _logit(baseDailyRate.clamp(0.06, 0.55));
    // Slight baseline centering so typical cycle peaks cross moderate/high clearly.
    logOdds = math.max(logOdds, _logit(0.28));

    final factors = <RiskFactor>[];

    // 2. Cycle hazard + persistence carry-over.
    final double cycleDelta;
    if (daysSinceLast == 0) {
      cycleDelta = 0.65;
      factors.add(
        const RiskFactor(
          title: 'Active episode today',
          description:
              'A migraine is already logged today; residual symptoms may continue.',
          impactWeight: 0.14,
          icon: Icons.radio_button_checked_rounded,
        ),
      );
    } else if (daysSinceLast == 1) {
      final outcome = migraineEntries.first.outcome;
      if (outcome == MigraineOutcome.persisted) {
        cycleDelta = 1.05;
        factors.add(
          const RiskFactor(
            title: 'Persisted yesterday',
            description:
                'Yesterday\'s attack lasted through the end of the day, raising continuation risk.',
            impactWeight: 0.22,
            icon: Icons.timelapse_rounded,
          ),
        );
      } else if (outcome == MigraineOutcome.resolved) {
        cycleDelta = -0.60;
        factors.add(
          const RiskFactor(
            title: 'Resolved yesterday',
            description:
                'Yesterday\'s attack resolved before day end; early recovery lowers immediate risk.',
            impactWeight: -0.12,
            icon: Icons.check_circle_outline_rounded,
          ),
        );
      } else {
        cycleDelta = -0.30;
        factors.add(
          const RiskFactor(
            title: 'Post-episode recovery',
            description:
                '1 day since last episode. Risk is usually lower unless the attack persisted.',
            impactWeight: -0.06,
            icon: Icons.spa_outlined,
          ),
        );
      }
    } else {
      final gaussian = math.exp(
        -0.5 * math.pow((daysSinceLast - robustCycle) / (spread * 1.15), 2),
      );
      final empiricalCdf = rawIntervals.isEmpty
          ? 0.5
          : rawIntervals.where((g) => g <= daysSinceLast).length /
                rawIntervals.length;

      final isNearWindow =
          daysSinceLast >= (robustCycle - spread).clamp(1.0, robustCycle) &&
          daysSinceLast <= robustCycle + (spread * 1.2);
      final isOverdue = daysSinceLast > robustCycle + (spread * 1.2);

      if (isNearWindow) {
        cycleDelta = (0.85 + (0.90 * gaussian) + (0.35 * empiricalCdf)) *
            sampleConfidence;
        factors.add(
          RiskFactor(
            title: 'Typical Cycle Window Reached',
            description:
                'Day $daysSinceLast falls near your ${robustCycle.toStringAsFixed(1)}-day median cycle.',
            impactWeight: _approxProbDelta(cycleDelta),
            icon: Icons.schedule_rounded,
          ),
        );
      } else if (isOverdue) {
        // Gentle elevated hazard based on empirical CDF, capped to avoid alarmism.
        cycleDelta = (0.65 + (0.55 * empiricalCdf)) * sampleConfidence;
        factors.add(
          RiskFactor(
            title: 'Past typical cycle',
            description:
                '$daysSinceLast days pain-free vs ${robustCycle.toStringAsFixed(1)}-day typical gap.',
            impactWeight: _approxProbDelta(cycleDelta),
            icon: Icons.timer_outlined,
          ),
        );
      } else {
        final earlyFraction = (daysSinceLast / math.max(1.0, robustCycle))
            .clamp(0.0, 1.0);
        cycleDelta = (-0.95 + (0.60 * earlyFraction)) * sampleConfidence;
        factors.add(
          RiskFactor(
            title: 'Early in cycle',
            description:
                'Day $daysSinceLast is well before your ${robustCycle.toStringAsFixed(1)}-day typical interval.',
            impactWeight: _approxProbDelta(cycleDelta),
            icon: Icons.shield_outlined,
          ),
        );
      }
    }
    logOdds += cycleDelta;

    // 3. Laplace-smoothed weekday probability (uses pain-free logs as negatives).
    final targetWeekday = target.weekday;
    final weekdayMigraines = migraineEntries
        .where((e) => e.date.weekday == targetWeekday)
        .length;
    final weekdayNegatives = painFreeDays
        .where((d) => d.weekday == targetWeekday)
        .length;
    double weekdayDelta = 0.0;

    if (painFreeDays.length >= 7 &&
        (weekdayMigraines + weekdayNegatives) >= 2) {
      final overallLoggedRate =
          (migraineEntries.length + 1.0) /
          (migraineEntries.length + painFreeDays.length + 2.0);
      final dayRate = (weekdayMigraines + 1.0) /
          (weekdayMigraines + weekdayNegatives + 2.0);
      final ratio = dayRate / math.max(0.05, overallLoggedRate);
      weekdayDelta = (math.log(ratio) * 0.55).clamp(-0.65, 0.70);
    } else if (migraineEntries.length >= 4) {
      final smoothedShare =
          (weekdayMigraines + 1.0) / (migraineEntries.length + 7.0);
      final uniformShare = 1.0 / 7.0;
      weekdayDelta =
          (math.log(smoothedShare / uniformShare) * 0.75).clamp(-0.55, 0.65);
    }

    if (weekdayDelta >= 0.22 && weekdayMigraines >= 2) {
      factors.add(
        RiskFactor(
          title: 'Higher ${_weekdayName(targetWeekday)} pattern',
          description:
              '$weekdayMigraines logged episodes fell on a ${_weekdayName(targetWeekday)}.',
          impactWeight: _approxProbDelta(weekdayDelta),
          icon: Icons.calendar_today_outlined,
        ),
      );
    } else if (weekdayDelta <= -0.22) {
      factors.add(
        RiskFactor(
          title: 'Lower ${_weekdayName(targetWeekday)} pattern',
          description:
              'Historically fewer episodes occur on ${_weekdayName(targetWeekday)}s.',
          impactWeight: _approxProbDelta(weekdayDelta),
          icon: Icons.event_available_outlined,
        ),
      );
    }
    logOdds += weekdayDelta;

    // 4. Short-term clustering & decayed intensity load.
    final last7Count = migraineEntries
        .where((e) => target.difference(_dateOnly(e.date)).inDays <= 7)
        .length;
    final last14Count = migraineEntries
        .where((e) => target.difference(_dateOnly(e.date)).inDays <= 14)
        .length;
    final prev28Count = migraineEntries.where((e) {
      final diff = target.difference(_dateOnly(e.date)).inDays;
      return diff > 14 && diff <= 42;
    }).length;

    double momentumDelta = 0.0;
    if (last7Count >= 2 && observedSpanDays >= 10) {
      momentumDelta += 0.35;
      factors.add(
        RiskFactor(
          title: 'Active cluster phase',
          description: '$last7Count episodes logged in the past 7 days.',
          impactWeight: _approxProbDelta(0.35),
          icon: Icons.layers_outlined,
        ),
      );
    } else if (observedSpanDays >= 28 && last14Count > prev28Count * 0.75 && last14Count >= 2) {
      momentumDelta += 0.20;
    }

    final recentSample = migraineEntries.take(3).toList();
    double weightedIntensity = 0.0;
    double weightSum = 0.0;
    for (int i = 0; i < recentSample.length; i++) {
      final w = math.exp(-0.35 * i);
      weightedIntensity += recentSample[i].intensity * w;
      weightSum += w;
    }
    final avgRecentIntensity = weightSum > 0 ? weightedIntensity / weightSum : 0.0;
    if (avgRecentIntensity >= 7.0) {
      momentumDelta += 0.28;
      factors.add(
        RiskFactor(
          title: 'High recent intensity',
          description:
              'Recent weighted pain severity is ${avgRecentIntensity.toStringAsFixed(1)}/10.',
          impactWeight: _approxProbDelta(0.28),
          icon: Icons.bolt_outlined,
        ),
      );
    } else if (avgRecentIntensity > 0 && avgRecentIntensity <= 3.5 && last7Count <= 1) {
      momentumDelta -= 0.16;
    }
    logOdds += momentumDelta;

    // 5. Unique-day medication overuse / rebound risk.
    final medDays7 = dayMap.entries
        .where((e) {
          final diff = target.difference(e.key).inDays;
          return diff >= 0 && diff <= 7 && e.value.painkillers;
        })
        .length;
    final medDays14 = dayMap.entries
        .where((e) {
          final diff = target.difference(e.key).inDays;
          return diff >= 0 && diff <= 14 && e.value.painkillers;
        })
        .length;

    double medDelta = 0.0;
    if (medDays7 >= 3 || medDays14 >= 5) {
      medDelta = ((medDays7 * 0.16) + (medDays14 * 0.05)).clamp(0.25, 0.72);
      factors.add(
        RiskFactor(
          title: 'Medication rebound risk',
          description:
              'Painkillers used on $medDays7 days in the past week ($medDays14 in 14 days).',
          impactWeight: _approxProbDelta(medDelta),
          icon: Icons.medication_outlined,
        ),
      );
    }
    logOdds += medDelta;

    // 6. Continuous feedback calibration in log-odds space.
    final biasLogOdds = (calibrationBias * 2.4).clamp(-1.1, 1.1);
    if (calibrationBias.abs() >= 0.03) {
      final biasPercent = (calibrationBias * 100).round();
      factors.add(
        RiskFactor(
          title: 'Feedback calibration',
          description: biasPercent > 0
              ? 'Shifted +$biasPercent% based on your recent confirmation ratings.'
              : 'Shifted $biasPercent% based on your recent confirmation ratings.',
          impactWeight: calibrationBias,
          icon: Icons.tune_rounded,
        ),
      );
    }
    logOdds += biasLogOdds;

    final probability = _sigmoid(logOdds).clamp(0.04, 0.94);

    // Sort secondary factors by absolute impact while preserving primary cycle driver first.
    if (factors.length > 2) {
      final first = factors.first;
      final rest = factors.sublist(1)
        ..sort((a, b) => b.impactWeight.abs().compareTo(a.impactWeight.abs()));
      factors
        ..clear()
        ..add(first)
        ..addAll(rest);
    }

    final PredictionRisk riskLevel;
    if (probability >= 0.60) {
      riskLevel = PredictionRisk.high;
    } else if (probability >= 0.35) {
      riskLevel = PredictionRisk.moderate;
    } else {
      riskLevel = PredictionRisk.low;
    }

    final PredictionConfidence confidence;
    if (migraineEntries.length >= 12 ||
        (migraineEntries.length >= 8 && totalFeedbackCount >= 8)) {
      confidence = PredictionConfidence.high;
    } else if (migraineEntries.length >= 5 || painFreeDays.length >= 10) {
      confidence = PredictionConfidence.moderate;
    } else {
      confidence = PredictionConfidence.learning;
    }

    final recommendations = <String>[];
    if (riskLevel == PredictionRisk.high) {
      recommendations.add('Keep rescue medication accessible and limit glare.');
      recommendations.add('Prioritize regular sleep, meals, and hydration today.');
      if (medDays7 >= 3) {
        recommendations.add(
          'Frequent analgesic use raises rebound risk; track non-drug relief too.',
        );
      }
    } else if (riskLevel == PredictionRisk.moderate) {
      recommendations.add('Keep meal and hydration intervals steady.');
      recommendations.add('Take brief screen breaks and watch known triggers.');
    } else {
      recommendations.add('Expected risk is low today. Maintain your routine.');
      recommendations.add('Log a pain-free check-in to keep future forecasts sharp.');
    }

    return PredictionResult(
      riskLevel: riskLevel,
      probability: probability,
      factors: factors,
      recommendations: recommendations,
      hasSufficientData: true,
      meanIntervalDays: robustCycle,
      daysSinceLast: daysSinceLast,
      accuracyRate: accuracyRate,
      totalFeedbackCount: totalFeedbackCount,
      calibrationBias: calibrationBias,
      confidence: confidence,
      episodesAnalyzed: migraineEntries.length,
      painFreeDaysLogged: painFreeDays.length,
      brierScore: brierScore,
    );
  }

  _CycleStats _robustCycleStats(List<int> intervalsDesc) {
    if (intervalsDesc.isEmpty) {
      return const _CycleStats(cycleDays: 7.0, spreadDays: 2.0);
    }
    if (intervalsDesc.length == 1) {
      final single = intervalsDesc.first.toDouble().clamp(1.0, 60.0);
      return _CycleStats(
        cycleDays: single,
        spreadDays: math.max(1.5, single * 0.28),
      );
    }

    final sorted = List<int>.from(intervalsDesc)..sort();
    final median = _median(sorted.map((e) => e.toDouble()).toList());

    // MAD (median absolute deviation) to resist single outlier pain-free gaps.
    final absDevs = sorted.map((e) => (e - median).abs()).toList()..sort();
    final mad = _median(absDevs);
    final upperCap = math.max(median * 2.5, median + 14.0);

    // Recency-weighted trimmed mean blended with median for stability.
    double weightedSum = 0.0;
    double weightSum = 0.0;
    for (int i = 0; i < intervalsDesc.length; i++) {
      final capped = math.min(intervalsDesc[i].toDouble(), upperCap);
      final w = math.exp(-0.18 * i);
      weightedSum += capped * w;
      weightSum += w;
    }
    final ewma = weightSum > 0 ? weightedSum / weightSum : median;
    final cycle = ((median * 0.45) + (ewma * 0.55)).clamp(1.0, 60.0);

    final trimmed = intervalsDesc
        .map((e) => math.min(e.toDouble(), upperCap))
        .toList();
    final variance = trimmed.fold<double>(
          0.0,
          (acc, v) => acc + math.pow(v - cycle, 2),
        ) /
        trimmed.length;
    final trimmedStd = math.sqrt(variance);
    final madStd = mad * 1.4826;
    final spread = math.max(1.2, mad > 0 ? (madStd * 0.6 + trimmedStd * 0.4) : trimmedStd);

    return _CycleStats(cycleDays: cycle, spreadDays: spread.clamp(1.2, 14.0));
  }

  double _median(List<double> sorted) {
    final n = sorted.length;
    if (n == 0) return 0.0;
    if (n.isOdd) return sorted[n ~/ 2];
    return (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2.0;
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  double _sigmoid(double x) => 1.0 / (1.0 + math.exp(-x));

  double _logit(double p) {
    final clamped = p.clamp(0.01, 0.99);
    return math.log(clamped / (1.0 - clamped));
  }

  // Approximate marginal probability contribution around p=0.45 for readable chips.
  double _approxProbDelta(double logOddsDelta) {
    return (_sigmoid(logOddsDelta) - 0.5).clamp(-0.35, 0.35);
  }

  static String _weekdayName(int weekday) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    if (weekday >= 1 && weekday <= 7) return names[weekday - 1];
    return 'Day';
  }
}

class _CycleStats {
  const _CycleStats({required this.cycleDays, required this.spreadDays});

  final double cycleDays;
  final double spreadDays;
}
