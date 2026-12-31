import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';

enum PredictionRisk { low, moderate, high }

enum PredictionConfidence { learning, moderate, high }

class RiskFactor {
  const RiskFactor({
    required this.title,
    required this.description,
    required this.impactWeight,
    required this.icon,
  });

  final String title;
  final String description;
  final double impactWeight; // Signed contribution on approximate probability scale
  final IconData icon;

  String get formattedImpact {
    final pct = (impactWeight * 100).round();
    if (pct == 0) return 'Baseline';
    return pct > 0 ? '+$pct%' : '$pct%';
  }
}

class PredictionResult {
  const PredictionResult({
    required this.riskLevel,
    required this.probability,
    required this.factors,
    required this.recommendations,
    required this.hasSufficientData,
    required this.meanIntervalDays,
    required this.daysSinceLast,
    required this.accuracyRate,
    required this.totalFeedbackCount,
    this.calibrationBias = 0.0,
    this.confidence = PredictionConfidence.learning,
    this.episodesAnalyzed = 0,
    this.painFreeDaysLogged = 0,
    this.brierScore,
  });

  final PredictionRisk riskLevel;
  final double probability; // 0.0 to 1.0
  final List<RiskFactor> factors;
  final List<String> recommendations;
  final bool hasSufficientData;
  final double? meanIntervalDays;
  final int daysSinceLast;
  final double? accuracyRate; // e.g. 0.85
  final int totalFeedbackCount;
  final double calibrationBias;
  final PredictionConfidence confidence;
  final int episodesAnalyzed;
  final int painFreeDaysLogged;
  final double? brierScore; // Lower is better (0.0 perfect, 0.25 coin flip)

  int get scorePercent => (probability * 100).round().clamp(0, 100);

  String get riskLabel {
    switch (riskLevel) {
      case PredictionRisk.low:
        return 'Low risk';
      case PredictionRisk.moderate:
        return 'Moderate';
      case PredictionRisk.high:
        return 'High risk';
    }
  }

  String get confidenceLabel {
    switch (confidence) {
      case PredictionConfidence.learning:
        return 'Learning';
      case PredictionConfidence.moderate:
        return 'Moderate confidence';
      case PredictionConfidence.high:
        return 'High confidence';
    }
  }

  /// Theme-aware toned semantic color for risk badges and meters.
  Color riskColorFor(ColorScheme scheme) {
    switch (riskLevel) {
      case PredictionRisk.low:
        return scheme.positive;
      case PredictionRisk.moderate:
        return scheme.caution;
      case PredictionRisk.high:
        return scheme.severe;
    }
  }

  /// Fallback palette color when no [ColorScheme] is available.
  Color get riskColor {
    switch (riskLevel) {
      case PredictionRisk.low:
        return const Color(0xFF4CC38A);
      case PredictionRisk.moderate:
        return const Color(0xFFE5A94C);
      case PredictionRisk.high:
        return const Color(0xFFE56A75);
    }
  }
}

class PredictionFeedback {
  const PredictionFeedback({
    required this.dateKey,
    required this.predictedRisk,
    required this.predictedScore,
    required this.wasAccurate,
    required this.hadActualMigraine,
    required this.timestamp,
  });

  final String dateKey; // yyyy-MM-dd
  final String predictedRisk;
  final int predictedScore;
  final bool wasAccurate;
  final bool hadActualMigraine;
  final DateTime timestamp;

  Map<String, Object?> toJson() {
    return {
      'dateKey': dateKey,
      'predictedRisk': predictedRisk,
      'predictedScore': predictedScore,
      'wasAccurate': wasAccurate,
      'hadActualMigraine': hadActualMigraine,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PredictionFeedback.fromJson(Map<String, Object?> json) {
    return PredictionFeedback(
      dateKey: json['dateKey'] as String? ?? '',
      predictedRisk: json['predictedRisk'] as String? ?? 'low',
      predictedScore: (json['predictedScore'] as num?)?.toInt() ?? 0,
      wasAccurate: json['wasAccurate'] as bool? ?? true,
      hadActualMigraine: json['hadActualMigraine'] as bool? ?? false,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
