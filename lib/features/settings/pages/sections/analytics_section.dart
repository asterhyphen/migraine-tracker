import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import '../widgets/settings_card.dart';

class AnalyticsSection extends StatelessWidget {
  const AnalyticsSection({
    super.key,
    required this.advancedStatsEnabled,
    required this.onAdvancedStatsChanged,
  });

  final bool advancedStatsEnabled;
  final ValueChanged<bool> onAdvancedStatsChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SettingsCard(
      child: SwitchListTile(
        value: advancedStatsEnabled,
        onChanged: onAdvancedStatsChanged,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        title: const Text(
          'Detailed analytics',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          advancedStatsEnabled
              ? 'Includes periodicity, weekday patterns, correlations, and MOH tracking'
              : 'Shows summary metrics, calendar, causes, and core charts',
          style: TextStyle(fontSize: 12, color: scheme.mutedText),
        ),
        secondary: Icon(
          Icons.insights_outlined,
          size: 18,
          color: advancedStatsEnabled ? scheme.primary : scheme.mutedText,
        ),
      ),
    );
  }
}
