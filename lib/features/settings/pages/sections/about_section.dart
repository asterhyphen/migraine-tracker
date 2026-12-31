import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import '../widgets/settings_card.dart';
import '../widgets/settings_row.dart';

class LegalSection extends StatelessWidget {
  const LegalSection({
    super.key,
    required this.onPrivacyPolicyTap,
    required this.onTermsConditionsTap,
  });

  final VoidCallback onPrivacyPolicyTap;
  final VoidCallback onTermsConditionsTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SettingsCard(
      child: Column(
        children: [
          SettingsRow(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy policy',
            value: 'All logs remain on your device',
            onTap: onPrivacyPolicyTap,
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: scheme.hairline),
          SettingsRow(
            icon: Icons.description_outlined,
            title: 'Terms and conditions',
            value: 'Usage terms and medical disclaimer',
            onTap: onTermsConditionsTap,
          ),
        ],
      ),
    );
  }
}
