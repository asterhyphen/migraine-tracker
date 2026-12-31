import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import '../../_utils/stats_utils.dart';

/// Primary chart on Stats: smooth 0-10 clinical intensity series with muted
/// horizontal gridlines, average reference line, and single accent fill.
class IntensityTrendChartCard extends StatelessWidget {
  const IntensityTrendChartCard({
    super.key,
    required this.values,
    required this.selectedAvg,
    required this.overallAvg,
    required this.monthLabel,
  });

  final List<int> values;
  final double selectedAvg;
  final double overallAvg;
  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AppSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  'Intensity trend',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                values.isEmpty
                    ? '-'
                    : '${selectedAvg.toStringAsFixed(1)} avg · ${overallAvg.toStringAsFixed(1)} overall',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.mutedText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 184,
            child: values.isEmpty
                ? Center(
                    child: Text(
                      'No entries logged in $monthLabel',
                      style: TextStyle(fontSize: 13, color: scheme.mutedText),
                    ),
                  )
                : CustomPaint(
                    painter: _ClinicalLinePainter(
                      values: values,
                      accentColor: scheme.primary,
                      gridColor: scheme.chartAxis,
                      labelColor: scheme.mutedText,
                      referenceAvg: selectedAvg,
                      surfaceColor: scheme.surface,
                    ),
                    child: const SizedBox.expand(),
                  ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Earlier',
                style: TextStyle(fontSize: 11, color: scheme.mutedText),
              ),
              Text(
                '0–10 pain scale · last ${values.length} ${values.length == 1 ? 'log' : 'logs'}',
                style: TextStyle(
                  fontSize: 11,
                  color: scheme.mutedText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                'Latest',
                style: TextStyle(fontSize: 11, color: scheme.mutedText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClinicalLinePainter extends CustomPainter {
  const _ClinicalLinePainter({
    required this.values,
    required this.accentColor,
    required this.gridColor,
    required this.labelColor,
    required this.referenceAvg,
    required this.surfaceColor,
  });

  final List<int> values;
  final Color accentColor;
  final Color gridColor;
  final Color labelColor;
  final double referenceAvg;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 24.0;
    const topPad = 8.0;
    const bottomPad = 8.0;
    final chartWidth = size.width - leftPad;
    final chartHeight = size.height - topPad - bottomPad;

    // 1. Muted horizontal gridlines at 0, 5, and 10 (fixed clinical scale).
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final tick in [0, 5, 10]) {
      final y = topPad + chartHeight * (1.0 - (tick / 10.0));
      canvas.drawLine(Offset(leftPad, y), Offset(size.width, y), gridPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: '$tick',
          style: TextStyle(
            fontSize: 10,
            color: labelColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    // 2. Dashed selected-month average reference line.
    if (referenceAvg > 0) {
      final avgY = topPad + chartHeight * (1.0 - (referenceAvg.clamp(0, 10) / 10.0));
      final dashPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.35)
        ..strokeWidth = 1;
      for (double x = leftPad; x < size.width; x += 8) {
        canvas.drawLine(
          Offset(x, avgY),
          Offset(math.min(x + 4, size.width), avgY),
          dashPaint,
        );
      }
    }

    if (values.isEmpty) return;

    final points = <Offset>[];
    if (values.length == 1) {
      final y = topPad + chartHeight * (1.0 - (values.first.clamp(0, 10) / 10.0));
      points.add(Offset(leftPad + chartWidth / 2, y));
    } else {
      final step = chartWidth / (values.length - 1);
      for (int i = 0; i < values.length; i++) {
        final x = leftPad + (step * i);
        final y = topPad + chartHeight * (1.0 - (values[i].clamp(0, 10) / 10.0));
        points.add(Offset(x, y));
      }
    }

    if (points.length >= 2) {
      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final cx = (p0.dx + p1.dx) / 2;
        linePath.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
      }

      // Single-hue subtle vertical fade underneath the line.
      final fillPath = Path.from(linePath)
        ..lineTo(points.last.dx, topPad + chartHeight)
        ..lineTo(points.first.dx, topPad + chartHeight)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accentColor.withValues(alpha: 0.16),
            accentColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));
      canvas.drawPath(fillPath, fillPaint);

      final linePaint = Paint()
        ..color = accentColor
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(linePath, linePaint);
    }

    // Crisp data points with a subtle emphasis on the latest log.
    for (int i = 0; i < points.length; i++) {
      final isLatest = i == points.length - 1;
      if (isLatest) {
        canvas.drawCircle(points[i], 5.5, Paint()..color = surfaceColor);
        canvas.drawCircle(points[i], 3.8, Paint()..color = accentColor);
      } else {
        canvas.drawCircle(points[i], 2.5, Paint()..color = accentColor);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ClinicalLinePainter old) {
    return old.values != values ||
        old.accentColor != accentColor ||
        old.referenceAvg != referenceAvg ||
        old.gridColor != gridColor;
  }
}

/// Quiet single-series bar chart where only the peak bucket carries the accent.
class WeeklyBarChartCard extends StatelessWidget {
  const WeeklyBarChartCard({
    super.key,
    required this.title,
    required this.data,
    this.decimals = 0,
    this.maxOverride,
  });

  final String title;
  final List<BarDatum> data;
  final int decimals;
  final double? maxOverride;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dataMax = data.isEmpty
        ? 0.0
        : data.map((e) => e.value).reduce(math.max);
    final scaleMax = math.max(maxOverride ?? dataMax, 1.0);

    return AppSurfaceCard(
      padding: const EdgeInsets.all(14),
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.map((datum) {
                final isPeak = dataMax > 0 && datum.value == dataMax;
                final barHeight = datum.value <= 0
                    ? 2.0
                    : (datum.value / scaleMax * 72).clamp(4.0, 72.0);
                final valueLabel = decimals == 0
                    ? datum.value.round().toString()
                    : datum.value.toStringAsFixed(decimals);

                return Expanded(
                  child: Tooltip(
                    message: '${datum.label}: $valueLabel',
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          datum.value <= 0 ? '' : valueLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isPeak ? FontWeight.w600 : FontWeight.w400,
                            color: isPeak ? scheme.primary : scheme.mutedText,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 20,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: datum.value <= 0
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
                          datum.label,
                          style: TextStyle(
                            fontSize: 11,
                            color: isPeak
                                ? scheme.onSurface
                                : scheme.mutedText,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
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

/// Clean horizontal meter for monthly painkiller usage rate.
class PainkillerGaugeCard extends StatelessWidget {
  const PainkillerGaugeCard({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final clamped = value.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();
    final meterColor = percent >= 70
        ? scheme.severe
        : percent >= 40
        ? scheme.caution
        : scheme.positive;

    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  'Painkiller usage',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: clamped,
              minHeight: 6,
              backgroundColor: scheme.faintTrack,
              valueColor: AlwaysStoppedAnimation(meterColor),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Share of logged migraines this month where painkillers were taken',
            style: TextStyle(fontSize: 12, color: scheme.mutedText),
          ),
        ],
      ),
    );
  }
}
