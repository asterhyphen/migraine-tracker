import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import '../widgets/settings_card.dart';

class AppearanceSection extends StatelessWidget {
  const AppearanceSection({
    super.key,
    required this.isDarkTheme,
    required this.onThemeChanged,
  });

  final bool isDarkTheme;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SettingsCard(
      child: SwitchListTile(
        value: isDarkTheme,
        onChanged: onThemeChanged,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        title: const Text(
          'Dark theme',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          isDarkTheme ? 'Low-glare obsidian palette' : 'Daylight porcelain palette',
          style: TextStyle(fontSize: 12, color: scheme.mutedText),
        ),
        secondary: Icon(
          isDarkTheme ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
          size: 18,
          color: scheme.mutedText,
        ),
      ),
    );
  }
}
