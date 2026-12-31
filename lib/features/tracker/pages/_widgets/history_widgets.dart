import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/utils/date_utils.dart';
import 'package:migraine_tracker/core/widgets/app_animated.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';

class HistorySearchField extends StatelessWidget {
  const HistorySearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.search_rounded, size: 18, color: scheme.mutedText),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: onClear,
                icon: Icon(Icons.close_rounded, size: 18, color: scheme.mutedText),
                tooltip: 'Clear search',
              ),
        hintText: 'Search',
      ),
    );
  }
}

class HistoryNoResultsState extends StatelessWidget {
  const HistoryNoResultsState({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.search_off_rounded, size: 18, color: scheme.mutedText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'No entries found for "$query"',
              style: TextStyle(fontSize: 13, color: scheme.secondaryText),
            ),
          ),
        ],
      ),
    );
  }
}

class HistoryEmptyState extends StatelessWidget {
  const HistoryEmptyState({super.key, required this.onLogMissedDay});

  final VoidCallback onLogMissedDay;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_outlined, size: 18, color: scheme.mutedText),
              const SizedBox(width: 8),
              const Text(
                'No history yet',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Logged episodes will appear here for review and editing.',
            style: TextStyle(fontSize: 13, color: scheme.mutedText),
          ),
          const SizedBox(height: 14),
          FilledButton.tonal(
            onPressed: onLogMissedDay,
            child: const Text('Log missed day'),
          ),
        ],
      ),
    );
  }
}

class HistorySummaryCard extends StatelessWidget {
  const HistorySummaryCard({super.key, required this.entries});

  final List<MigraineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final latest = entries.first;
    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      radius: 14,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${entries.length} ${entries.length == 1 ? 'entry' : 'entries'}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Latest · ${formatDayAndDate(latest.date)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.mutedText,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.history_rounded, size: 18, color: scheme.mutedText),
        ],
      ),
    );
  }
}

class HistoryEntryCard extends StatelessWidget {
  const HistoryEntryCard({
    super.key,
    required this.entry,
    required this.formatDay,
    required this.formatDate,
    required this.onTap,
    required this.onDelete,
  });

  final MigraineEntry entry;
  final String Function(DateTime) formatDay;
  final String Function(DateTime) formatDate;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final severityColor = scheme.severityColor(entry.intensity);
    final causes = entry.causes.isEmpty
        ? 'No triggers tagged'
        : entry.causes.take(3).join(' · ');

    final outcomeColor = switch (entry.outcome) {
      MigraineOutcome.resolved => scheme.positive,
      MigraineOutcome.persisted => scheme.severe,
      MigraineOutcome.unknown => null,
    };

    return AppPressScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AppSurfaceCard(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        radius: 14,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: severityColor.withValues(alpha: 0.14),
                border: Border.all(
                  color: severityColor.withValues(alpha: 0.24),
                ),
              ),
              child: Center(
                child: Text(
                  '${entry.intensity}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: severityColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          formatDay(entry.date),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatDate(entry.date),
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.mutedText,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    causes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.secondaryText,
                    ),
                  ),
                  if (outcomeColor != null) ...[
                    const SizedBox(height: 6),
                    AppStateSwitcher(
                      child: AppBadge(
                        key: ValueKey('hist-outcome-${entry.id}-${entry.outcome.value}'),
                        label: entry.outcome.label,
                        color: outcomeColor,
                        dotColor: outcomeColor,
                        radius: 6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: scheme.mutedText,
              ),
              tooltip: 'Delete entry',
            ),
          ],
        ),
      ),
    );
  }
}

class MonthHeader extends StatelessWidget {
  const MonthHeader({
    super.key,
    required this.title,
    this.count,
  });

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ),
        if (count != null)
          Text(
            count == 1 ? '1 entry' : '$count entries',
            style: TextStyle(
              fontSize: 12,
              color: scheme.mutedText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }
}
