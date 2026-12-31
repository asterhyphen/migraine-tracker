import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:migraine_tracker/core/services/reminder_service.dart';
import 'package:migraine_tracker/core/utils/date_utils.dart';
import 'package:migraine_tracker/core/utils/version_utils.dart';
import 'package:migraine_tracker/core/widgets/app_snackbar.dart';
import 'package:migraine_tracker/features/settings/models/app_settings.dart';
import 'package:migraine_tracker/features/settings/services/backup_service.dart';
import 'package:migraine_tracker/features/tracker/models/cause_option.dart';
import 'package:migraine_tracker/features/tracker/providers/causes_provider.dart';
import 'package:migraine_tracker/features/tracker/providers/entries_provider.dart';
import 'dialogs/cause_manager_sheet.dart';
import 'dialogs/medication_reminder_dialog.dart';
import 'dialogs/nfc_action_dialog.dart';
import 'privacy_page.dart';
import 'sections/about_section.dart';
import 'sections/analytics_section.dart';
import 'sections/app_about_section.dart';
import 'sections/appearance_section.dart';
import 'sections/causes_section.dart';
import 'sections/data_section.dart';
import 'sections/nfc_section.dart';
import 'sections/profile_section.dart';
import 'sections/reminders_section.dart';
import 'terms_page.dart';
import 'widgets/section_header.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({
    super.key,
    required this.initialName,
    required this.initialDob,
    required this.initialProfileImagePath,
    required this.onSave,
    required this.onProfileImageChanged,
    required this.isDarkTheme,
    required this.onThemeChanged,
    required this.dailyReminderEnabled,
    required this.staleReminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    required this.staleReminderDays,
    required this.forceDailyReminder,
    required this.dailyReminderMessage,
    required this.staleReminderMessage,
    required this.medicationReminders,
    required this.onReminderSettingsChanged,
    required this.dailySurveyEnabled,
    required this.dailySurveyHour,
    required this.dailySurveyMinute,
    required this.advancedStatsEnabled,
    required this.onAdvancedStatsChanged,
  });

  final String initialName;
  final DateTime initialDob;
  final String? initialProfileImagePath;
  final Future<void> Function(String name, DateTime dob) onSave;
  final Future<void> Function(String? imagePath) onProfileImageChanged;
  final bool isDarkTheme;
  final Future<void> Function(bool isDark) onThemeChanged;
  final bool dailyReminderEnabled;
  final bool staleReminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final int staleReminderDays;
  final bool forceDailyReminder;
  final String dailyReminderMessage;
  final String staleReminderMessage;
  final List<MedicationReminder> medicationReminders;
  final bool dailySurveyEnabled;
  final int dailySurveyHour;
  final int dailySurveyMinute;
  final bool advancedStatsEnabled;
  final ValueChanged<bool> onAdvancedStatsChanged;
  final Future<void> Function({
    required bool dailyEnabled,
    required bool staleEnabled,
    required int hour,
    required int minute,
    required int staleDays,
    required bool forceDailyReminder,
    required String dailyMessage,
    required String staleMessage,
    required List<MedicationReminder> medicationReminders,
    required bool dailySurveyEnabled,
    required int dailySurveyHour,
    required int dailySurveyMinute,
  })
  onReminderSettingsChanged;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  static const _backupService = BackupService();

  late final TextEditingController _nameController;
  late DateTime _dob;
  late bool _isDarkTheme;
  late bool _dailyReminderEnabled;
  late bool _staleReminderEnabled;
  late int _reminderHour;
  late int _reminderMinute;
  late int _staleReminderDays;
  late bool _forceDailyReminder;
  late String _dailyReminderMessage;
  late String _staleReminderMessage;
  late List<MedicationReminder> _medicationReminders;
  late bool _dailySurveyEnabled;
  late int _dailySurveyHour;
  late int _dailySurveyMinute;
  late bool _advancedStatsEnabled;
  String? _profileImagePath;
  String _appVersion = '-';
  bool _busy = false;
  List<String> _causeOptions = List<String>.from(defaultCauseOptions);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _dob = widget.initialDob;
    _isDarkTheme = widget.isDarkTheme;
    _dailyReminderEnabled = widget.dailyReminderEnabled;
    _staleReminderEnabled = widget.staleReminderEnabled;
    _reminderHour = widget.reminderHour;
    _reminderMinute = widget.reminderMinute;
    _staleReminderDays = widget.staleReminderDays;
    _forceDailyReminder = widget.forceDailyReminder;
    _dailyReminderMessage = widget.dailyReminderMessage;
    _staleReminderMessage = widget.staleReminderMessage;
    _medicationReminders = List<MedicationReminder>.from(
      widget.medicationReminders,
    );
    _dailySurveyEnabled = widget.dailySurveyEnabled;
    _dailySurveyHour = widget.dailySurveyHour;
    _dailySurveyMinute = widget.dailySurveyMinute;
    _advancedStatsEnabled = widget.advancedStatsEnabled;
    _profileImagePath = widget.initialProfileImagePath;
    _loadAppVersion();
    _loadCauseOptions();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadCauseOptions() async {
    final loaded =
        ref.read(causeOptionsProvider).value ??
        await ref.read(causeOptionsProvider.notifier).reload();
    if (!mounted) return;
    setState(() => _causeOptions = loaded);
  }

  Future<void> _saveCauseOptions() async {
    await ref.read(causeOptionsProvider.notifier).save(_causeOptions);
  }

  Future<void> _openCauseManager() async {
    final updated = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CauseManagerSheet(
        initialCauses: _causeOptions,
        onChanged: (causes) {
          setState(() => _causeOptions = causes);
          _saveCauseOptions();
        },
      ),
    );
    if (updated != null) {
      setState(() => _causeOptions = updated);
      await _saveCauseOptions();
    }
    if (!mounted) return;
    AppSnackBar.showSuccess(
      context,
      title: 'Causes updated',
      message: 'Changes are ready for future entries.',
    );
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _appVersion = VersionUtils.formatDisplayVersion(info.version);
    });
  }

  String _formatDate(DateTime date) => formatDdMmYyyy(date);

  String _formatReminderTime(BuildContext context) {
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
    );
  }

  String _formatSurveyTime(BuildContext context) {
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: _dailySurveyHour, minute: _dailySurveyMinute),
    );
  }

  String _formatMedicationReminderTime(
    BuildContext context,
    MedicationReminder reminder,
  ) {
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: reminder.hour, minute: reminder.minute),
    );
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() => _dob = picked);
    await _saveProfileInline();
  }

  Future<void> _editName() async {
    final controller = TextEditingController(text: _nameController.text);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    setState(() => _nameController.text = result);
    await _saveProfileInline();
  }

  Future<void> _saveProfileInline() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      if (!mounted) return;
      AppSnackBar.showInfo(
        context,
        title: 'Name required',
        message: 'Add a name before saving your profile.',
      );
      return;
    }
    await widget.onSave(name, _dob);
    if (!mounted) return;
    AppSnackBar.showSuccess(
      context,
      title: 'Profile updated',
      message: 'Your details were saved.',
    );
  }

  Future<void> _toggleTheme(bool value) async {
    setState(() => _isDarkTheme = value);
    await widget.onThemeChanged(value);
  }

  Future<void> _saveReminderSettings() async {
    await widget.onReminderSettingsChanged(
      dailyEnabled: _dailyReminderEnabled,
      staleEnabled: _staleReminderEnabled,
      hour: _reminderHour,
      minute: _reminderMinute,
      staleDays: _staleReminderDays,
      forceDailyReminder: false,
      dailyMessage: _dailyReminderMessage,
      staleMessage: _staleReminderMessage,
      medicationReminders: _medicationReminders,
      dailySurveyEnabled: _dailySurveyEnabled,
      dailySurveyHour: _dailySurveyHour,
      dailySurveyMinute: _dailySurveyMinute,
    );
  }

  Future<bool> _ensureNotificationPermission() async {
    final granted = await ReminderService.instance.requestPermission();
    if (granted) return true;
    if (!mounted) return false;
    AppSnackBar.showInfo(
      context,
      title: 'Notifications disabled',
      message: 'Allow notifications in system settings to enable reminders.',
    );
    return false;
  }

  Future<void> _toggleDailyReminder(bool value) async {
    if (value && !await _ensureNotificationPermission()) return;
    setState(() => _dailyReminderEnabled = value);
    await _saveReminderSettings();
  }

  Future<void> _toggleDailySurvey(bool value) async {
    if (value && !await _ensureNotificationPermission()) return;
    setState(() => _dailySurveyEnabled = value);
    await _saveReminderSettings();
  }

  Future<void> _toggleStaleReminder(bool value) async {
    if (value && !await _ensureNotificationPermission()) return;
    setState(() => _staleReminderEnabled = value);
    await _saveReminderSettings();
  }

  Future<void> _pickSurveyTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _dailySurveyHour,
        minute: _dailySurveyMinute,
      ),
    );
    if (picked == null) return;
    setState(() {
      _dailySurveyHour = picked.hour;
      _dailySurveyMinute = picked.minute;
    });
    await _saveReminderSettings();
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
    );
    if (picked == null) return;
    setState(() {
      _reminderHour = picked.hour;
      _reminderMinute = picked.minute;
    });
    await _saveReminderSettings();
  }

  Future<void> _pickStaleReminderDays() async {
    var selected = _staleReminderDays;
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gentle check-in delay',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 2, label: Text('2d')),
                    ButtonSegment(value: 3, label: Text('3d')),
                    ButtonSegment(value: 5, label: Text('5d')),
                    ButtonSegment(value: 7, label: Text('7d')),
                  ],
                  selected: {selected},
                  onSelectionChanged: (values) {
                    setSheetState(() => selected = values.first);
                  },
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(selected),
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null) return;
    setState(() => _staleReminderDays = picked);
    await _saveReminderSettings();
  }

  Future<void> _editReminderMessage({
    required String title,
    required String currentMessage,
    required ValueChanged<String> onSaved,
  }) async {
    final controller = TextEditingController(text: currentMessage);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Notification text',
            hintText: 'Write a short reminder message',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == null || result.isEmpty) return;
    onSaved(result);
    await _saveReminderSettings();
  }

  Future<void> _addMedicationReminder() async {
    if (!await _ensureNotificationPermission()) return;
    if (!mounted) return;
    final reminder = await showDialog<MedicationReminder>(
      context: context,
      builder: (_) => const MedicationReminderDialog(),
    );
    if (reminder == null) return;
    setState(() => _medicationReminders = [..._medicationReminders, reminder]);
    await _saveReminderSettings();
  }

  Future<void> _editMedicationReminder(MedicationReminder reminder) async {
    final updated = await showDialog<MedicationReminder>(
      context: context,
      builder: (_) => MedicationReminderDialog(reminder: reminder),
    );
    if (updated == null) return;
    setState(() {
      _medicationReminders = _medicationReminders
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
    });
    await _saveReminderSettings();
  }

  Future<void> _toggleMedicationReminder(
    MedicationReminder reminder,
    bool enabled,
  ) async {
    if (enabled && !await _ensureNotificationPermission()) return;
    setState(() {
      _medicationReminders = _medicationReminders
          .map(
            (item) =>
                item.id == reminder.id ? item.copyWith(enabled: enabled) : item,
          )
          .toList();
    });
    await _saveReminderSettings();
  }

  Future<void> _deleteMedicationReminder(MedicationReminder reminder) async {
    setState(() {
      _medicationReminders = _medicationReminders
          .where((item) => item.id != reminder.id)
          .toList();
    });
    await _saveReminderSettings();
  }

  Future<void> _pickProfileImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result == null || result.files.single.path == null) return;
    final selectedPath = result.files.single.path!;
    setState(() => _profileImagePath = selectedPath);
    await widget.onProfileImageChanged(selectedPath);
    if (!mounted) return;
    AppSnackBar.showSuccess(
      context,
      title: 'Photo updated',
      message: 'Your profile photo has been updated.',
    );
  }

  Future<void> _launchUrl(String urlString) async {
    final url = Uri.parse(urlString);
    if (!await canLaunchUrl(url)) {
      if (mounted) {
        AppSnackBar.showError(
          context,
          title: 'Link unavailable',
          message: 'No browser found to open $urlString',
        );
      }
      return;
    }
    final success = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!success && mounted) {
      AppSnackBar.showError(
        context,
        title: 'Link unavailable',
        message: 'Could not open $urlString',
      );
    }
  }

  Future<void> _openNfcDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const NfcActionDialog(),
    );
  }

  Future<void> _importData() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await _backupService.pickAndParseCsv();
      if (result.cancelled || result.entries.isEmpty) return;
      await ref
          .read(migraineEntriesProvider.notifier)
          .insertEntries(result.entries);
      if (!mounted) return;
      AppSnackBar.showSuccess(
        context,
        title: 'Import complete',
        message: 'Imported ${result.entries.length} entries.',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(
        context,
        title: 'Import failed',
        message: e.toString(),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportData() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final entries = await ref
          .read(migraineEntriesProvider.notifier)
          .getAllEntries();
      final result = await _backupService.exportToCsv(entries);
      if (result.path == null) {
        if (!mounted) return;
        AppSnackBar.showInfo(
          context,
          title: 'Folder unavailable',
          message: 'The Downloads folder could not be resolved on this device.',
        );
        return;
      }
      if (!mounted) return;
      AppSnackBar.showSuccess(
        context,
        title: 'Export complete',
        message: 'Saved backup to ${result.path}',
        duration: const Duration(seconds: 5),
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(
        context,
        title: 'Export failed',
        message: e.toString(),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const SectionHeader(title: 'Profile'),
          const SizedBox(height: 8),
          ProfileSection(
            name: _nameController.text,
            dob: _dob,
            profileImagePath: _profileImagePath,
            formatDate: _formatDate,
            onNameEdit: _editName,
            onDobPick: _pickDob,
            onImagePick: _pickProfileImage,
          ),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Preferences'),
          const SizedBox(height: 8),
          AppearanceSection(
            isDarkTheme: _isDarkTheme,
            onThemeChanged: _toggleTheme,
          ),
          const SizedBox(height: 12),
          AnalyticsSection(
            advancedStatsEnabled: _advancedStatsEnabled,
            onAdvancedStatsChanged: (value) {
              setState(() => _advancedStatsEnabled = value);
              widget.onAdvancedStatsChanged(value);
            },
          ),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Triggers'),
          const SizedBox(height: 8),
          CausesSection(
            causeCount: _causeOptions.length,
            topCauses: _causeOptions.take(3).toList(),
            onManageCauses: _openCauseManager,
          ),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Notifications'),
          const SizedBox(height: 8),
          RemindersSection(
            dailyReminderEnabled: _dailyReminderEnabled,
            staleReminderEnabled: _staleReminderEnabled,
            reminderHour: _reminderHour,
            reminderMinute: _reminderMinute,
            staleReminderDays: _staleReminderDays,
            forceDailyReminder: _forceDailyReminder,
            dailyReminderMessage: _dailyReminderMessage,
            staleReminderMessage: _staleReminderMessage,
            medicationReminders: _medicationReminders,
            formatReminderTime: _formatReminderTime,
            onToggleDailyReminder: _toggleDailyReminder,
            onToggleStaleReminder: _toggleStaleReminder,
            onEditDailyMessage: () => _editReminderMessage(
              title: 'Edit daily reminder text',
              currentMessage: _dailyReminderMessage,
              onSaved: (text) => setState(() => _dailyReminderMessage = text),
            ),
            onEditStaleMessage: () => _editReminderMessage(
              title: 'Edit check-in reminder text',
              currentMessage: _staleReminderMessage,
              onSaved: (text) => setState(() => _staleReminderMessage = text),
            ),
            onToggleForceDailyReminder: (value) {
              setState(() => _forceDailyReminder = false);
              _saveReminderSettings();
            },
            onPickReminderTime: _pickReminderTime,
            onPickStaleReminderDays: _pickStaleReminderDays,
            onAddMedicationReminder: _addMedicationReminder,
            onEditMedicationReminder: _editMedicationReminder,
            onToggleMedicationReminder: _toggleMedicationReminder,
            onDeleteMedicationReminder: _deleteMedicationReminder,
            formatMedicationReminderTime: _formatMedicationReminderTime,
            dailySurveyEnabled: _dailySurveyEnabled,
            dailySurveyHour: _dailySurveyHour,
            dailySurveyMinute: _dailySurveyMinute,
            formatSurveyTime: _formatSurveyTime,
            onToggleDailySurvey: _toggleDailySurvey,
            onPickSurveyTime: _pickSurveyTime,
          ),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Shortcuts and data'),
          const SizedBox(height: 8),
          NfcSection(onProgramNfc: _openNfcDialog),
          const SizedBox(height: 12),
          DataSection(
            isBusy: _busy,
            onImportData: _importData,
            onExportData: _exportData,
          ),
          const SizedBox(height: 24),

          const SectionHeader(title: 'About'),
          const SizedBox(height: 8),
          AppAboutSection(
            appVersion: _appVersion,
            onDevWebsiteTap: () => _launchUrl('https://asterhyphen.xyz'),
            onGithubTap: () =>
                _launchUrl('https://github.com/asterhyphen/migraine-tracker'),
          ),
          const SizedBox(height: 12),
          LegalSection(
            onPrivacyPolicyTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
            ),
            onTermsConditionsTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TermsConditionsPage()),
            ),
          ),
        ],
      ),
    );
  }
}
