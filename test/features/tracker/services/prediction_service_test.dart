import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';
import 'package:migraine_tracker/features/tracker/models/prediction_result.dart';
import 'package:migraine_tracker/features/tracker/services/migraine_prediction_service.dart';

void main() {
  const service = MigrainePredictionService();

  test('returns baseline low risk when entries count is less than 2', () {
    final result = service.predictRisk(
      entries: [
        MigraineEntry(
          date: DateTime(2026, 9, 20),
          hadMigraine: true,
          intensity: 5,
          painkillers: false,
          notes: '',
          causes: const [],
        ),
      ],
      targetDate: DateTime(2026, 9, 27),
    );

    expect(result.hasSufficientData, isFalse);
    expect(result.riskLevel, PredictionRisk.low);
    expect(result.probability, 0.15);
    expect(result.confidence, PredictionConfidence.learning);
  });

  test('calculates higher risk when within typical cycle window', () {
    final entries = [
      MigraineEntry(
        date: DateTime(2026, 9, 22),
        hadMigraine: true,
        intensity: 7,
        painkillers: false,
        notes: '',
        causes: const ['Stress'],
      ),
      MigraineEntry(
        date: DateTime(2026, 9, 17),
        hadMigraine: true,
        intensity: 8,
        painkillers: true,
        notes: '',
        causes: const [],
      ),
      MigraineEntry(
        date: DateTime(2026, 9, 12),
        hadMigraine: true,
        intensity: 6,
        painkillers: false,
        notes: '',
        causes: const [],
      ),
    ];

    final result = service.predictRisk(
      entries: entries,
      targetDate: DateTime(2026, 9, 27), // 5 days after Sep 22
    );

    expect(result.hasSufficientData, isTrue);
    expect(result.daysSinceLast, 5);
    expect(result.meanIntervalDays, closeTo(5.0, 0.2));
    expect(result.probability, greaterThan(0.50));
    expect(
      result.factors.any((f) => f.title.contains('Cycle Window Reached')),
      isTrue,
    );
  });

  test('applies calibration bias correctly from feedback', () {
    final entries = [
      MigraineEntry(
        date: DateTime(2026, 9, 22),
        hadMigraine: true,
        intensity: 4,
        painkillers: false,
        notes: '',
        causes: const [],
      ),
      MigraineEntry(
        date: DateTime(2026, 9, 17),
        hadMigraine: true,
        intensity: 4,
        painkillers: false,
        notes: '',
        causes: const [],
      ),
    ];

    final raw = service.predictRisk(
      entries: entries,
      targetDate: DateTime(2026, 9, 27),
      calibrationBias: 0.0,
    );

    final biased = service.predictRisk(
      entries: entries,
      targetDate: DateTime(2026, 9, 27),
      calibrationBias: -0.15,
    );

    expect(biased.probability, lessThan(raw.probability));
  });

  test('raises next-day risk when yesterday migraine persisted', () {
    final base = [
      MigraineEntry(
        date: DateTime(2026, 9, 20),
        hadMigraine: true,
        intensity: 6,
        painkillers: false,
        notes: '',
      ),
      MigraineEntry(
        date: DateTime(2026, 9, 10),
        hadMigraine: true,
        intensity: 6,
        painkillers: false,
        notes: '',
      ),
    ];

    final resolved = service.predictRisk(
      entries: [
        base[0].copyWith(outcome: MigraineOutcome.resolved),
        base[1],
      ],
      targetDate: DateTime(2026, 9, 21),
    );
    final persisted = service.predictRisk(
      entries: [
        base[0].copyWith(outcome: MigraineOutcome.persisted),
        base[1],
      ],
      targetDate: DateTime(2026, 9, 21),
    );

    expect(persisted.probability, greaterThan(resolved.probability));
    expect(
      persisted.factors.any((f) => f.title.contains('Persisted')),
      isTrue,
    );
  });

  test('resists single extreme outlier gap in robust cycle estimate', () {
    final entries = [
      MigraineEntry(
        date: DateTime(2026, 9, 25),
        hadMigraine: true,
        intensity: 6,
        painkillers: false,
        notes: '',
      ),
      MigraineEntry(
        date: DateTime(2026, 9, 20), // 5d
        hadMigraine: true,
        intensity: 6,
        painkillers: false,
        notes: '',
      ),
      MigraineEntry(
        date: DateTime(2026, 9, 15), // 5d
        hadMigraine: true,
        intensity: 6,
        painkillers: false,
        notes: '',
      ),
      MigraineEntry(
        date: DateTime(2026, 7, 15), // 62d outlier gap
        hadMigraine: true,
        intensity: 6,
        painkillers: false,
        notes: '',
      ),
      MigraineEntry(
        date: DateTime(2026, 7, 10), // 5d
        hadMigraine: true,
        intensity: 6,
        painkillers: false,
        notes: '',
      ),
    ];

    final result = service.predictRisk(
      entries: entries,
      targetDate: DateTime(2026, 9, 30),
    );

    // Naive mean would be (5+5+62+5)/4 = 19.25d; robust cycle stays far closer to 5–8d.
    expect(result.meanIntervalDays, isNotNull);
    expect(result.meanIntervalDays!, lessThan(10.0));
  });

  test('tracks unique painkiller days and flags MOH rebound risk', () {
    final entries = [
      MigraineEntry(
        date: DateTime(2026, 9, 24),
        hadMigraine: true,
        intensity: 7,
        painkillers: true,
        notes: '',
      ),
      MigraineEntry(
        date: DateTime(2026, 9, 22),
        hadMigraine: true,
        intensity: 7,
        painkillers: true,
        notes: '',
      ),
      MigraineEntry(
        date: DateTime(2026, 9, 20),
        hadMigraine: true,
        intensity: 7,
        painkillers: true,
        notes: '',
      ),
    ];

    final result = service.predictRisk(
      entries: entries,
      targetDate: DateTime(2026, 9, 25),
    );

    expect(
      result.factors.any((f) => f.title.contains('rebound')),
      isTrue,
    );
  });

  test('counts pain-free check-in days toward calibration metadata', () {
    final entries = [
      MigraineEntry(
        date: DateTime(2026, 9, 22),
        hadMigraine: true,
        intensity: 5,
        painkillers: false,
        notes: '',
      ),
      MigraineEntry(
        date: DateTime(2026, 9, 15),
        hadMigraine: true,
        intensity: 5,
        painkillers: false,
        notes: '',
      ),
      for (var d = 16; d <= 21; d++)
        MigraineEntry(
          date: DateTime(2026, 9, d),
          hadMigraine: false,
          intensity: 0,
          painkillers: false,
          notes: 'Pain-free',
        ),
    ];

    final result = service.predictRisk(
      entries: entries,
      targetDate: DateTime(2026, 9, 23),
    );

    expect(result.episodesAnalyzed, 2);
    expect(result.painFreeDaysLogged, 6);
    expect(result.probability, inInclusiveRange(0.04, 0.94));
  });
}
