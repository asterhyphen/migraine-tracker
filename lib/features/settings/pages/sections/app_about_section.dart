import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import '../widgets/settings_card.dart';

class AppAboutSection extends StatelessWidget {
  const AppAboutSection({
    super.key,
    required this.appVersion,
    required this.onDevWebsiteTap,
    required this.onGithubTap,
  });

  final String appVersion;
  final VoidCallback onDevWebsiteTap;
  final VoidCallback onGithubTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SettingsCard(
      child: Column(
        children: [
          ListTile(
            minLeadingWidth: 24,
            leading: Icon(Icons.info_outline_rounded, size: 18, color: scheme.mutedText),
            title: const Text(
              'Version',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            trailing: Text(
              appVersion,
              style: TextStyle(
                fontSize: 13,
                color: scheme.secondaryText,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: scheme.hairline),
          ListTile(
            minLeadingWidth: 24,
            leading: Icon(Icons.public_rounded, size: 18, color: scheme.mutedText),
            title: const Text(
              'Developer website',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              'asterhyphen.xyz',
              style: TextStyle(fontSize: 12, color: scheme.mutedText),
            ),
            trailing: Icon(Icons.open_in_new_rounded, size: 16, color: scheme.mutedText),
            onTap: onDevWebsiteTap,
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: scheme.hairline),
          ListTile(
            minLeadingWidth: 24,
            leading: Icon(Icons.code_rounded, size: 18, color: scheme.mutedText),
            title: const Text(
              'Source code',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              'github.com/asterhyphen/migraine-tracker',
              style: TextStyle(fontSize: 12, color: scheme.mutedText),
            ),
            trailing: Icon(Icons.open_in_new_rounded, size: 16, color: scheme.mutedText),
            onTap: onGithubTap,
          ),
        ],
      ),
    );
  }
}
