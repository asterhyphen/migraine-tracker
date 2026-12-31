import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/widgets/app_snackbar.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';

Future<void> _launchDevUrl(BuildContext context) async {
  final url = Uri.parse('https://asterhyphen.xyz');
  if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
    if (!context.mounted) return;
    AppSnackBar.showError(
      context,
      title: 'Link unavailable',
      message: 'Could not open asterhyphen.xyz in a browser.',
    );
  }
}

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sections = const [
      (
        '1. Introduction',
        'Migraine Tracker respects your privacy. This policy explains how information is handled inside the app.',
      ),
      (
        '2. Local storage',
        'Entries, causes, settings, and feedback remain on your device. We only receive details you choose to email directly for support.',
      ),
      (
        '3. How data is used',
        'Logged records power on-device statistics and forecasts. Your health data is never transmitted to external servers.',
      ),
      (
        '4. Data sharing',
        'We do not share personal data with third parties. Data only leaves your device if you manually export a CSV backup.',
      ),
      (
        '5. Security',
        'App data uses standard platform sandboxing on your device. Keep device locks and backups secured according to your needs.',
      ),
      (
        '6. Contact',
        'Questions about this policy can be sent to ahmed@asterhyphen.xyz.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy policy')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppSurfaceCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < sections.length; i++) ...[
                  Text(
                    sections[i].$1,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    sections[i].$2,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: scheme.secondaryText,
                    ),
                  ),
                  if (i < sections.length - 1) const SizedBox(height: 16),
                ],
                const SizedBox(height: 20),
                Divider(height: 1, color: scheme.hairline),
                const SizedBox(height: 16),
                Text(
                  'Developer',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () => _launchDevUrl(context),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Ahmed Siddiqua · asterhyphen.xyz',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
