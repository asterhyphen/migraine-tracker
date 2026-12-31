import 'package:flutter/material.dart';
import '../widgets/settings_card.dart';
import '../widgets/settings_row.dart';

class NfcSection extends StatelessWidget {
  const NfcSection({super.key, required this.onProgramNfc});

  final VoidCallback onProgramNfc;

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      child: SettingsRow(
        icon: Icons.nfc_rounded,
        title: 'Program NFC tag',
        value: 'Tap a tag anytime to open quick logging',
        onTap: onProgramNfc,
      ),
    );
  }
}
