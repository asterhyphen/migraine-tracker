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

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sections = const [
      (
        '1. Acceptance',
        'By downloading and using Migraine Tracker, you agree to these terms.',
      ),
      (
        '2. License',
        'Permission is granted for personal, non-commercial use on your devices.',
      ),
      (
        '3. Medical disclaimer',
        'This app is provided as-is without warranties. It is a personal tracking tool and not a substitute for professional medical advice, diagnosis, or treatment.',
      ),
      (
        '4. Liability',
        'The developer is not liable for damages arising from the use or inability to use this app.',
      ),
      (
        '5. Updates',
        'These terms may be revised in future releases. Continued use indicates acceptance of updated terms.',
      ),
      (
        '6. Contact',
        'Questions about these terms can be sent to ahmed@asterhyphen.xyz.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Terms and conditions')),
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
