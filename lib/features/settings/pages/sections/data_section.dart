import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import '../widgets/settings_card.dart';
import '../widgets/settings_row.dart';

class DataSection extends StatelessWidget {
  const DataSection({
    super.key,
    required this.isBusy,
    required this.onImportData,
    required this.onExportData,
  });

  final bool isBusy;
  final VoidCallback onImportData;
  final VoidCallback onExportData;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SettingsCard(
      child: Column(
        children: [
          SettingsRow(
            icon: Icons.upload_file_outlined,
            title: 'Import CSV',
            value: 'Restore entries from backup',
            enabled: !isBusy,
            onTap: onImportData,
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: scheme.hairline),
          SettingsRow(
            icon: Icons.download_outlined,
            title: 'Export CSV',
            value: isBusy ? 'Exporting...' : 'Save backup to Downloads',
            enabled: !isBusy,
            onTap: onExportData,
          ),
        ],
      ),
    );
  }
}
