import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:migraine_tracker/core/theme/app_motion.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/utils/date_utils.dart';
import 'package:migraine_tracker/core/widgets/app_animated.dart';
import 'package:migraine_tracker/core/widgets/app_snackbar.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';
import 'package:migraine_tracker/features/tracker/providers/entries_provider.dart';
import '_utils/view_utils.dart' as view_utils;
import '_widgets/view_widgets.dart';
import 'log_page.dart';

Route<void> viewMigraineRoute({required MigraineEntry entry}) {
  return AppMotion.route<void>(ViewMigrainePage(entry: entry));
}

class ViewMigrainePage extends ConsumerStatefulWidget {
  const ViewMigrainePage({super.key, required this.entry});

  final MigraineEntry entry;

  @override
  ConsumerState<ViewMigrainePage> createState() => _ViewMigrainePageState();
}

class _ViewMigrainePageState extends ConsumerState<ViewMigrainePage> {
  MigraineOutcome? _recentlyUpdatedOutcome;
  bool _savingOutcome = false;
  Timer? _bannerTimer;

  @override
  void dispose() {
    _bannerTimer?.cancel();
    super.dispose();
  }

  Future<void> _deleteEntry(MigraineEntry current) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete entry?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || current.id == null) return;
    await ref.read(migraineEntriesProvider.notifier).deleteEntry(current.id!);
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    AppSnackBar.showSuccess(
      context,
      title: 'Entry deleted',
      message: 'The migraine log was removed.',
    );
    Navigator.of(context).pop();
  }

  Future<void> _setOutcome(
    MigraineEntry current,
    MigraineOutcome outcome,
  ) async {
    if (_savingOutcome || current.id == null || current.outcome == outcome) {
      return;
    }
    setState(() {
      _savingOutcome = true;
      _recentlyUpdatedOutcome = outcome;
    });
    HapticFeedback.lightImpact();
    await ref
        .read(migraineEntriesProvider.notifier)
        .updateOutcome(current.id!, outcome);
    if (!mounted) return;
    setState(() => _savingOutcome = false);
    AppSnackBar.showSuccess(
      context,
      title: 'Outcome updated',
      message: 'Marked as ${outcome.label.toLowerCase()}.',
    );
    _bannerTimer?.cancel();
    _bannerTimer = Timer(AppMotion.confirmHold, () {
      if (!mounted) return;
      setState(() => _recentlyUpdatedOutcome = null);
    });
  }

  Color _outcomeColor(ColorScheme scheme, MigraineOutcome outcome) {
    return switch (outcome) {
      MigraineOutcome.resolved => scheme.positive,
      MigraineOutcome.persisted => scheme.severe,
      MigraineOutcome.unknown => scheme.mutedText,
    };
  }

  IconData _outcomeIcon(MigraineOutcome outcome) {
    return switch (outcome) {
      MigraineOutcome.resolved => Icons.check_circle_rounded,
      MigraineOutcome.persisted => Icons.timelapse_rounded,
      MigraineOutcome.unknown => Icons.help_outline_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entriesState = ref.watch(migraineEntriesProvider);

    // Stay reactive in-place so updating outcome never forces a jarring pop.
    final liveEntries = entriesState.value ?? const <MigraineEntry>[];
    final current = widget.entry.id == null
        ? widget.entry
        : liveEntries.firstWhere(
            (e) => e.id == widget.entry.id,
            orElse: () => widget.entry,
          );

    final comparisonStats = entriesState.maybeWhen(
      data: (allEntries) => view_utils.buildComparisonStats(current, allEntries),
      orElse: () => null,
    );
    final severityColor = scheme.severityColor(current.intensity);
    final outcomeColor = _outcomeColor(scheme, current.outcome);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Entry details'),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.of(context).push<bool>(
                AppMotion.route(LogMigrainePage(entry: current)),
              );
              if (!mounted) return;
              if (result == true) {
                await ref.read(migraineEntriesProvider.notifier).reload();
              }
            },
            icon: const Icon(Icons.edit_outlined, size: 20),
            tooltip: 'Edit',
          ),
          IconButton(
            onPressed: () => _deleteEntry(current),
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            tooltip: 'Delete',
          ),
        ],
      ),
      body: AppEntrance(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Date & severity summary card
              AppSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatDay(current.date),
                      style: TextStyle(fontSize: 12, color: scheme.mutedText),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatDdMmYyyy(current.date),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Divider(height: 1, color: scheme.hairline),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${current.intensity}',
                          style: Theme.of(context).textTheme.displayLarge
                              ?.copyWith(
                                fontSize: 32,
                                fontWeight: FontWeight.w600,
                                color: severityColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '/ 10',
                          style: TextStyle(
                            fontSize: 14,
                            color: scheme.mutedText,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const Spacer(),
                        AppBadge(
                          label: current.painkillers
                              ? 'Painkillers taken'
                              : 'No painkillers',
                          color: current.painkillers ? scheme.caution : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (current.intensity / 10).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: scheme.faintTrack,
                        valueColor: AlwaysStoppedAnimation(severityColor),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Next-day outcome selector with smooth in-place global animation
              if (current.hadMigraine) ...[
                AppSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Next-day outcome',
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.mutedText,
                              ),
                            ),
                          ),
                          AppStateSwitcher(
                            duration: AppMotion.normal,
                            child: AppBadge(
                              key: ValueKey('view-badge-${current.outcome.value}'),
                              label: current.outcome.label,
                              color: outcomeColor,
                              dotColor: outcomeColor,
                              radius: 6,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<MigraineOutcome>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: MigraineOutcome.unknown,
                              label: Text(
                                'Unknown',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            ButtonSegment(
                              value: MigraineOutcome.resolved,
                              label: Text(
                                'Got better',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            ButtonSegment(
                              value: MigraineOutcome.persisted,
                              label: Text(
                                'Persisted',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                          selected: {current.outcome},
                          onSelectionChanged: current.id == null
                              ? null
                              : (selection) =>
                                  _setOutcome(current, selection.first),
                        ),
                      ),
                      AppCollapsible(
                        visible: _recentlyUpdatedOutcome != null,
                        duration: AppMotion.normal,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: _recentlyUpdatedOutcome == null
                              ? const SizedBox.shrink()
                              : AppConfirmationBanner(
                                  label:
                                      'Saved as ${_recentlyUpdatedOutcome!.label.toLowerCase()}',
                                  color: _outcomeColor(
                                    scheme,
                                    _recentlyUpdatedOutcome!,
                                  ),
                                  icon: _outcomeIcon(_recentlyUpdatedOutcome!),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              if (comparisonStats != null) ...[
                ComparisonStatsCard(stats: comparisonStats),
                const SizedBox(height: 12),
              ],

              if (current.causes.isNotEmpty) ...[
                AppSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Probable causes',
                        style: TextStyle(fontSize: 12, color: scheme.mutedText),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: current.causes
                            .map((cause) => AppBadge(label: cause, radius: 8))
                            .toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              if (current.notes.isNotEmpty) ...[
                AppSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notes',
                        style: TextStyle(fontSize: 12, color: scheme.mutedText),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        current.notes,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              FilledButton.icon(
                onPressed: () async {
                  final result = await Navigator.of(context).push<bool>(
                    AppMotion.route(LogMigrainePage(entry: current)),
                  );
                  if (!mounted) return;
                  if (result == true) {
                    await ref.read(migraineEntriesProvider.notifier).reload();
                  }
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit entry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
