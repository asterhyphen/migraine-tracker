import 'dart:io';
import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import '../widgets/settings_card.dart';
import '../widgets/settings_row.dart';

class ProfileSection extends StatelessWidget {
  const ProfileSection({
    super.key,
    required this.name,
    required this.dob,
    required this.profileImagePath,
    required this.formatDate,
    required this.onNameEdit,
    required this.onDobPick,
    required this.onImagePick,
  });

  final String name;
  final DateTime dob;
  final String? profileImagePath;
  final String Function(DateTime) formatDate;
  final VoidCallback onNameEdit;
  final VoidCallback onDobPick;
  final VoidCallback onImagePick;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasImage =
        profileImagePath != null && profileImagePath!.isNotEmpty;

    return SettingsCard(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(32),
                  onTap: onImagePick,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: scheme.raisedSurface,
                        backgroundImage:
                            hasImage ? FileImage(File(profileImagePath!)) : null,
                        child: hasImage
                            ? null
                            : Text(
                                name.isEmpty ? '?' : name[0].toUpperCase(),
                                style: TextStyle(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 20,
                                ),
                              ),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: scheme.surface, width: 2),
                          ),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 11,
                            color: scheme.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'Your profile' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Born ${formatDate(dob)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.mutedText,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: scheme.hairline),
          SettingsRow(
            icon: Icons.person_outline_rounded,
            title: 'Name',
            value: name.isEmpty ? 'Not set' : name,
            onTap: onNameEdit,
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: scheme.hairline),
          SettingsRow(
            icon: Icons.cake_outlined,
            title: 'Date of birth',
            value: formatDate(dob),
            onTap: onDobPick,
          ),
        ],
      ),
    );
  }
}
