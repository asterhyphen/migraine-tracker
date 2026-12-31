import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:migraine_tracker/core/theme/app_motion.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/widgets/app_animated.dart';
import 'package:migraine_tracker/core/widgets/app_snackbar.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import 'package:migraine_tracker/features/tracker/models/prediction_result.dart';
import 'package:migraine_tracker/features/tracker/providers/prediction_provider.dart';

/// Compact animated pill displaying current risk level and percentage.
class RiskStatusPill extends StatelessWidget {
  const RiskStatusPill({
    super.key,
    required this.prediction,
    this.showPercent = false,
  });

  final PredictionResult prediction;
  final bool showPercent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = prediction.riskColorFor(scheme);
    final label = showPercent
        ? '${prediction.riskLabel} · ${prediction.scorePercent}%'
        : prediction.riskLabel;

    return AnimatedContainer(
      duration: AppMotion.normal,
      curve: AppMotion.curve,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppStatusDot(color: color, size: 6),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PredictionCard extends ConsumerStatefulWidget {
  const PredictionCard({super.key});

  @override
  ConsumerState<PredictionCard> createState() => _PredictionCardState();
}

class _PredictionCardState extends ConsumerState<PredictionCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final predictionAsync = ref.watch(migrainePredictionProvider);
    final todayFeedbackAsync = ref.watch(predictionFeedbackForTodayProvider);

    return predictionAsync.when(
      loading: () => AppSurfaceCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 120,
              height: 14,
              decoration: BoxDecoration(
                color: scheme.raisedSurface,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: 72,
              height: 28,
              decoration: BoxDecoration(
                color: scheme.raisedSurface,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: scheme.raisedSurface,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (prediction) {
        final feedback = todayFeedbackAsync.value;
        final riskColor = prediction.riskColorFor(scheme);
        final primaryDriver =
            prediction.factors.isNotEmpty ? prediction.factors.first : null;
        final cycleLabel = prediction.hasSufficientData
            ? 'Day ${prediction.daysSinceLast} of ~${prediction.meanIntervalDays?.toStringAsFixed(1) ?? '?'}d cycle'
            : 'Baseline estimate';

        return AppSurfaceCard(
          padding: const EdgeInsets.all(20),
          radius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header row with title + sleek risk pill
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Risk forecast',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${prediction.confidenceLabel} · ${prediction.episodesAnalyzed} ${prediction.episodesAnalyzed == 1 ? 'episode' : 'episodes'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.mutedText,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(child: RiskStatusPill(prediction: prediction)),
                ],
              ),
              const SizedBox(height: 16),

              // Focal figure + animated meter bar
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: MediaQuery.disableAnimationsOf(context)
                          ? prediction.scorePercent.toDouble()
                          : 0,
                      end: prediction.scorePercent.toDouble(),
                    ),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : AppMotion.medium,
                    curve: AppMotion.curve,
                    builder: (context, value, _) {
                      return Text(
                        '${value.round()}%',
                        style: textTheme.displayLarge?.copyWith(
                          fontSize: 30,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                          height: 1.0,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      cycleLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.secondaryText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Probability spectrum meter with threshold notches (35% / 60%)
              _RiskSpectrumBar(
                probability: prediction.probability,
                color: riskColor,
              ),

              if (primaryDriver != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.raisedSurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        primaryDriver.icon,
                        size: 16,
                        color: scheme.secondaryText,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    primaryDriver.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                if (primaryDriver.impactWeight.abs() >= 0.01) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    primaryDriver.formattedImpact,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: riskColor,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              primaryDriver.description,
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
                ),
              ],

              // Expandable breakdown
              AppCollapsible(
                visible: _expanded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 14),
                    Divider(height: 1, color: scheme.hairline),
                    if (prediction.factors.length > 1) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Additional factors',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: scheme.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...prediction.factors.skip(1).map((f) {
                        final positiveImpact = f.impactWeight > 0;
                        final tint = f.impactWeight.abs() < 0.01
                            ? scheme.mutedText
                            : positiveImpact
                            ? scheme.caution
                            : scheme.positive;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(f.icon, size: 15, color: scheme.mutedText),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${f.title} — ${f.description}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: scheme.secondaryText,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                f.formattedImpact,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: tint,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                    if (prediction.recommendations.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Practical steps',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: scheme.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...prediction.recommendations.map(
                        (rec) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: AppStatusDot(
                                  color: scheme.mutedText,
                                  size: 4,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  rec,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: scheme.mutedText,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 12),
              Divider(height: 1, color: scheme.hairline),
              const SizedBox(height: 10),

              // Feedback bar with calm state transition
              AppStateSwitcher(
                duration: AppMotion.normal,
                child: feedback == null
                    ? Row(
                        key: const ValueKey('feedback-prompt'),
                        children: [
                          Expanded(
                            child: Text(
                              'Accurate today?',
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.secondaryText,
                              ),
                            ),
                          ),
                          _FeedbackChip(
                            label: 'Yes',
                            icon: Icons.thumb_up_outlined,
                            color: scheme.positive,
                            onTap: () => _submitFeedback(
                              wasAccurate: true,
                              hadActualMigraine:
                                  prediction.riskLevel != PredictionRisk.low,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _FeedbackChip(
                            label: 'No',
                            icon: Icons.thumb_down_outlined,
                            color: scheme.severe,
                            onTap: () => _submitFeedback(
                              wasAccurate: false,
                              hadActualMigraine:
                                  prediction.riskLevel == PredictionRisk.low,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        key: const ValueKey('feedback-saved'),
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 16,
                            color: scheme.positive,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              prediction.accuracyRate != null
                                  ? 'Feedback saved · ${(prediction.accuracyRate! * 100).round()}% accuracy (${prediction.totalFeedbackCount} ratings)'
                                  : 'Feedback saved · Recalibrating',
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.secondaryText,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),

              const SizedBox(height: 8),
              Center(
                child: InkWell(
                  onTap: () => setState(() => _expanded = !_expanded),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _expanded ? 'Hide details' : 'View drivers & tips',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: scheme.secondaryText,
                          ),
                        ),
                        const SizedBox(width: 2),
                        AnimatedRotation(
                          turns: _expanded ? 0.5 : 0.0,
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : AppMotion.normal,
                          curve: AppMotion.curve,
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16,
                            color: scheme.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitFeedback({
    required bool wasAccurate,
    required bool hadActualMigraine,
  }) async {
    HapticFeedback.lightImpact();
    await ref.read(migrainePredictionProvider.notifier).submitFeedback(
          wasAccurate: wasAccurate,
          hadActualMigraine: hadActualMigraine,
        );
    if (!mounted) return;
    AppSnackBar.showSuccess(
      context,
      title: 'Feedback saved',
      message: 'Your response helps calibrate future forecasts.',
    );
  }
}

class _RiskSpectrumBar extends StatelessWidget {
  const _RiskSpectrumBar({
    required this.probability,
    required this.color,
  });

  final double probability;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final clamped = probability.clamp(0.0, 1.0);

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 6,
                    color: scheme.faintTrack,
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: reduced ? clamped : 0.0, end: clamped),
                    duration: reduced ? Duration.zero : AppMotion.medium,
                    curve: AppMotion.curve,
                    builder: (context, value, child) {
                      return Transform.scale(
                        alignment: Alignment.centerLeft,
                        scaleX: value.clamp(0.02, 1.0),
                        scaleY: 1.0,
                        child: child,
                      );
                    },
                    child: Container(
                      height: 6,
                      width: width,
                      color: color,
                    ),
                  ),
                  // Quiet threshold markers at 35% and 60%
                  Positioned(
                    left: width * 0.35,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 1.5, color: scheme.surface),
                  ),
                  Positioned(
                    left: width * 0.60,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 1.5, color: scheme.surface),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Low',
              style: TextStyle(fontSize: 11, color: scheme.mutedText),
            ),
            Text(
              'Moderate',
              style: TextStyle(fontSize: 11, color: scheme.mutedText),
            ),
            Text(
              'High',
              style: TextStyle(fontSize: 11, color: scheme.mutedText),
            ),
          ],
        ),
      ],
    );
  }
}

class _FeedbackChip extends StatelessWidget {
  const _FeedbackChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.raisedSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: scheme.hairline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
