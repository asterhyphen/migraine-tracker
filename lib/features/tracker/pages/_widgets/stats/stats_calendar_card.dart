import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';
import '../../_utils/stats_utils.dart';

/// Clean interactive monthly calendar where migraine days carry flat
/// intensity-coded semantic dots (mild / moderate / severe) with zero glow.
class AppleCalendarCard extends StatelessWidget {
  const AppleCalendarCard({
    super.key,
    required this.month,
    required this.entries,
    this.onDayTap,
  });

  final DateTime month;
  final List<MigraineEntry> entries;
  final void Function(DateTime date, MigraineEntry? entry)? onDayTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final calendarDays = buildCalendarMonthDays(
      month: month,
      entries: entries,
    );

    final migraineDaysCount = calendarDays
        .where((d) => d.isCurrentMonth && d.hasMigraine)
        .length;
    final totalDaysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final painFreeDaysCount = totalDaysInMonth - migraineDaysCount;

    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  monthLabelFull(month),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              _LegendDot(color: scheme.positive, label: 'Mild'),
              const SizedBox(width: 10),
              _LegendDot(color: scheme.caution, label: 'Mod'),
              const SizedBox(width: 10),
              _LegendDot(color: scheme.severe, label: 'Severe'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                .map(
                  (day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: scheme.mutedText,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: scheme.hairline),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: calendarDays.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.0,
            ),
            itemBuilder: (context, index) {
              final dayInfo = calendarDays[index];
              final isCurrent = dayInfo.isCurrentMonth;
              final isToday = dayInfo.isToday;
              final hasMigraine = dayInfo.hasMigraine && isCurrent;
              final entry = dayInfo.entry;
              final dotColor = hasMigraine
                  ? scheme.severityColor(entry!.intensity)
                  : Colors.transparent;

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onDayTap?.call(dayInfo.date, entry),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: hasMigraine
                          ? dotColor.withValues(alpha: 0.12)
                          : isToday
                          ? scheme.raisedSurface
                          : Colors.transparent,
                      border: isToday
                          ? Border.all(
                              color: scheme.primary.withValues(alpha: 0.65),
                              width: 1.2,
                            )
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${dayInfo.date.day}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isToday || hasMigraine
                                ? FontWeight.w600
                                : FontWeight.w400,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isCurrent
                                ? scheme.onSurface
                                : scheme.onSurface.withValues(alpha: 0.22),
                          ),
                        ),
                        const SizedBox(height: 3),
                        if (hasMigraine)
                          AppStatusDot(color: dotColor, size: 5)
                        else
                          const SizedBox(height: 5),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: scheme.hairline),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$migraineDaysCount ${migraineDaysCount == 1 ? 'migraine day' : 'migraine days'}',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.secondaryText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                '$painFreeDaysCount pain-free',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.mutedText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppStatusDot(color: color, size: 6),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: scheme.mutedText)),
      ],
    );
  }
}
