import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/utils/date_utils.dart';
import 'package:migraine_tracker/core/utils/string_utils.dart';
import 'package:migraine_tracker/core/widgets/app_snackbar.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import 'package:migraine_tracker/features/tracker/models/cause_option.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';
import 'package:migraine_tracker/features/tracker/providers/causes_provider.dart';
import 'package:migraine_tracker/features/tracker/providers/entries_provider.dart';
import '_utils/log_utils.dart' as log_utils;

class LogMigrainePage extends ConsumerStatefulWidget {
  const LogMigrainePage({super.key, this.entry, this.initialDate});

  final MigraineEntry? entry;
  final DateTime? initialDate;

  @override
  ConsumerState<LogMigrainePage> createState() => _LogMigrainePageState();
}

class _LogMigrainePageState extends ConsumerState<LogMigrainePage> {
  static const _otherCauseLabel = log_utils.otherCauseLabel;

  bool hadMigraine = true;
  double intensity = log_utils.defaultIntensity;
  int _lastHapticIntensity = log_utils.defaultIntensity.toInt();
  bool tookPainkillers = false;
  MigraineOutcome outcome = MigraineOutcome.unknown;
  final TextEditingController notesController = TextEditingController();
  final TextEditingController _otherCauseController = TextEditingController();
  DateTime? _entryDate;
  bool _skipBackConfirm = false;
  late bool _initialHadMigraine;
  late double _initialIntensity;
  late bool _initialTookPainkillers;
  late String _initialNotes;
  late Set<String> _initialSavedCauses;
  late DateTime _initialEntryDate;
  late MigraineOutcome _initialOutcome;

  List<String> _causes = List<String>.from(defaultCauseOptions);

  final Set<String> selectedCauses = {};
  bool _saveOtherAsCauseOption = true;

  @override
  void initState() {
    super.initState();
    _loadCauseOptions();
    final entry = widget.entry;
    _entryDate = widget.initialDate ?? DateTime.now();
    if (entry != null) {
      hadMigraine = entry.hadMigraine;
      intensity = entry.intensity.toDouble();
      tookPainkillers = entry.painkillers;
      outcome = entry.outcome;
      notesController.text = entry.notes;
      for (final cause in entry.causes) {
        if (log_utils.isSavedOtherCause(cause)) {
          selectedCauses.add(_otherCauseLabel);
          final detail = log_utils.extractOtherCauseDetail(cause);
          if (detail.isNotEmpty) {
            _otherCauseController.text = detail;
          }
          continue;
        }
        selectedCauses.add(cause);
      }
      _entryDate = entry.date;
    }
    _lastHapticIntensity = intensity.toInt();
    _initialHadMigraine = hadMigraine;
    _initialIntensity = intensity;
    _initialTookPainkillers = tookPainkillers;
    _initialNotes = notesController.text;
    _initialSavedCauses = _buildCausesForSave().toSet();
    _initialOutcome = outcome;
    _initialEntryDate = DateTime(
      (_entryDate ?? DateTime.now()).year,
      (_entryDate ?? DateTime.now()).month,
      (_entryDate ?? DateTime.now()).day,
    );
  }

  Future<void> _loadCauseOptions() async {
    final loaded =
        ref.read(causeOptionsProvider).value ??
        await ref.read(causeOptionsProvider.notifier).reload();
    if (!mounted) return;
    setState(() => _causes = loaded);
  }

  Future<void> _pickEntryDate() async {
    if (widget.entry != null) return;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _entryDate ?? now,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() => _entryDate = picked);
  }

  bool _hasUnsavedChanges() {
    return log_utils.hasUnsavedChanges(
      initialHadMigraine: _initialHadMigraine,
      currentHadMigraine: hadMigraine,
      initialIntensity: _initialIntensity.toInt(),
      currentIntensity: intensity.toInt(),
      initialTookPainkillers: _initialTookPainkillers,
      currentTookPainkillers: tookPainkillers,
      initialNotes: _initialNotes,
      currentNotes: notesController.text,
      initialCauses: _initialSavedCauses,
      currentCauses: _buildCausesForSave().toSet(),
      initialEntryDate: _initialEntryDate,
      currentEntryDate: _entryDate ?? DateTime.now(),
      isEditingExistingEntry: widget.entry != null,
      initialOutcome: _initialOutcome,
      currentOutcome: outcome,
    );
  }

  Future<bool> _confirmDiscardChanges() async {
    if (_skipBackConfirm || !_hasUnsavedChanges()) return true;
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('Your edits have not been saved.'),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Stay'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                      side: BorderSide(
                        color: scheme.error.withValues(alpha: 0.55),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Leave'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
    return shouldLeave ?? false;
  }

  @override
  void dispose() {
    notesController.dispose();
    _otherCauseController.dispose();
    super.dispose();
  }

  void _toggleCause(String cause) {
    setState(() {
      if (selectedCauses.contains(cause)) {
        selectedCauses.remove(cause);
      } else {
        selectedCauses.add(cause);
      }
    });
  }

  Future<void> _showAddCauseDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Add cause'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Trigger name',
            hintText: 'Caffeine, perfume, bright light',
          ),
          onSubmitted: (val) => Navigator.of(dialogCtx).pop(val.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result == null || result.trim().isEmpty) return;
    final formatted = StringUtils.toTitleCase(result);
    final success =
        await ref.read(causeOptionsProvider.notifier).addCause(formatted);
    if (!mounted) return;
    setState(() {
      selectedCauses.add(formatted);
      if (!_causes.contains(formatted)) {
        final otherIdx = _causes.indexWhere((c) => c.toLowerCase() == 'other');
        if (otherIdx != -1) {
          _causes.insert(otherIdx, formatted);
        } else {
          _causes.add(formatted);
        }
      }
    });
    if (success) {
      AppSnackBar.showSuccess(
        context,
        title: 'Cause added',
        message: '"$formatted" added and selected.',
      );
    } else {
      AppSnackBar.showInfo(
        context,
        title: 'Already exists',
        message: '"$formatted" was selected for this entry.',
      );
    }
  }

  Future<void> _saveEntry() async {
    if (!hadMigraine) {
      AppSnackBar.showInfo(
        context,
        title: 'Nothing to save',
        message: 'Toggle Migraine today on before saving.',
      );
      return;
    }

    final targetDate = _entryDate ?? DateTime.now();
    final existingForDate = widget.entry == null
        ? await ref
              .read(migraineEntriesProvider.notifier)
              .anyEntryForDate(targetDate)
        : null;
    final entry = MigraineEntry(
      id: widget.entry?.id ?? existingForDate?.id,
      date: targetDate,
      hadMigraine: true,
      intensity: intensity.toInt(),
      painkillers: tookPainkillers,
      notes: notesController.text.trim(),
      causes: _buildCausesForSave(),
      outcome: outcome,
    );

    try {
      await ref.read(migraineEntriesProvider.notifier).saveEntry(entry);
      final otherDetail = _otherCauseController.text.trim();
      if (_isOtherSelected && _saveOtherAsCauseOption && otherDetail.isNotEmpty) {
        await ref.read(causeOptionsProvider.notifier).addCause(otherDetail);
      }
      if (!mounted) return;
      HapticFeedback.lightImpact();
      AppSnackBar.showSuccess(
        context,
        title: (widget.entry != null || existingForDate != null)
            ? 'Entry updated'
            : 'Entry saved',
        message: 'Reminders have been adjusted automatically.',
      );
      _skipBackConfirm = true;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(
        context,
        title: 'Save failed',
        message: e.toString(),
      );
    }
  }

  Future<void> _deleteEntry() async {
    final entry = widget.entry;
    if (entry?.id == null) return;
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
    if (confirmed != true) return;
    await ref.read(migraineEntriesProvider.notifier).deleteEntry(entry!.id!);
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    AppSnackBar.showSuccess(
      context,
      title: 'Entry deleted',
      message: 'The migraine log was removed.',
    );
    _skipBackConfirm = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeCauses = ref.watch(causeOptionsProvider).value ?? _causes;
    final severityColor = scheme.severityColor(intensity.toInt());

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldLeave = await _confirmDiscardChanges();
        if (!context.mounted || !shouldLeave) return;
        _skipBackConfirm = true;
        Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry == null ? 'Log migraine' : 'Edit migraine'),
          actions: [
            if (widget.entry != null)
              IconButton(
                onPressed: _deleteEntry,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                tooltip: 'Delete',
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Date & toggle card
              AppSurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: scheme.mutedText,
                      ),
                      title: const Text(
                        'Entry date',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      subtitle: Text(
                        formatDdMmYyyy(_entryDate ?? DateTime.now()),
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.mutedText,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      trailing: widget.entry == null
                          ? TextButton(
                              onPressed: _pickEntryDate,
                              child: const Text('Change'),
                            )
                          : null,
                    ),
                    Divider(height: 1, indent: 16, endIndent: 16, color: scheme.hairline),
                    SwitchListTile(
                      value: hadMigraine,
                      onChanged: (val) => setState(() => hadMigraine = val),
                      title: const Text(
                        'Migraine recorded',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Intensity & painkillers card
              AppSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Intensity',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${intensity.toInt()} / 10',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: severityColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: severityColor,
                        thumbColor: severityColor,
                      ),
                      child: Slider(
                        min: 1,
                        max: 10,
                        divisions: 9,
                        label: intensity.toInt().toString(),
                        value: intensity,
                        onChanged: (val) {
                          final rounded = val.toInt();
                          if (rounded != _lastHapticIntensity) {
                            HapticFeedback.selectionClick();
                            _lastHapticIntensity = rounded;
                          }
                          setState(() => intensity = val);
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Divider(height: 1, color: scheme.hairline),
                    const SizedBox(height: 14),
                    const Text(
                      'Painkillers taken',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: true, label: Text('Yes')),
                          ButtonSegment(value: false, label: Text('No')),
                        ],
                        selected: {tookPainkillers},
                        onSelectionChanged: (value) =>
                            setState(() => tookPainkillers = value.first),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Outcome',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Did this migraine resolve or persist until the end of the day?',
                      style: TextStyle(fontSize: 12, color: scheme.mutedText),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<MigraineOutcome>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: MigraineOutcome.unknown,
                            label: Text('Unknown', style: TextStyle(fontSize: 12)),
                          ),
                          ButtonSegment(
                            value: MigraineOutcome.resolved,
                            label: Text('Got better', style: TextStyle(fontSize: 12)),
                          ),
                          ButtonSegment(
                            value: MigraineOutcome.persisted,
                            label: Text('Persisted', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                        selected: {outcome},
                        onSelectionChanged: (value) =>
                            setState(() => outcome = value.first),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Probable cause card
              AppSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Probable cause',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _showAddCauseDialog,
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ..._displayCauses(activeCauses).map((cause) {
                          final selected = selectedCauses.contains(cause);
                          return ChoiceChip(
                            label: Text(cause),
                            selected: selected,
                            onSelected: (_) => _toggleCause(cause),
                            checkmarkColor: scheme.onPrimary,
                            selectedColor: scheme.primary,
                            side: BorderSide(
                              color: selected ? scheme.primary : scheme.hairline,
                              width: 1.0,
                            ),
                            labelStyle: TextStyle(
                              fontSize: 13,
                              color: selected
                                  ? scheme.onPrimary
                                  : scheme.onSurface,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          );
                        }),
                        ActionChip(
                          avatar: const Icon(Icons.add, size: 16),
                          label: const Text('Add cause'),
                          onPressed: _showAddCauseDialog,
                        ),
                      ],
                    ),
                    if (_isOtherSelected) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _otherCauseController,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Other cause (optional)',
                          hintText: 'Strong perfume, bright glare',
                        ),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        value: _saveOtherAsCauseOption,
                        title: const Text(
                          'Save as reusable cause option',
                          style: TextStyle(fontSize: 13),
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (val) =>
                            setState(() => _saveOtherAsCauseOption = val ?? true),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Notes card
              AppSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notes',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Symptoms, aura, relief tried',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              FilledButton(
                onPressed: _saveEntry,
                child: Text(widget.entry == null ? 'Save entry' : 'Update entry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _displayCauses(List<String> causesList) =>
      log_utils.displayCauses(causesList, selectedCauses);

  bool get _isOtherSelected => selectedCauses.contains(_otherCauseLabel);

  List<String> _buildCausesForSave() =>
      log_utils.buildCausesForSave(selectedCauses, _otherCauseController.text);
}
