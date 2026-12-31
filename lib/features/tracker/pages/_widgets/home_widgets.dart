import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:migraine_tracker/core/theme/app_motion.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/widgets/app_animated.dart';
import 'package:migraine_tracker/core/widgets/app_surface.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';

class HomeLoadingView extends StatelessWidget {
  const HomeLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget bar({double? width, double height = 16, double radius = 14}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: scheme.raisedSurface,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            bar(height: 156, radius: 16),
            const SizedBox(height: 16),
            bar(height: 172, radius: 16),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: bar(height: 92)),
                const SizedBox(width: 12),
                Expanded(child: bar(height: 92)),
                const SizedBox(width: 12),
                Expanded(child: bar(height: 92)),
              ],
            ),
            const SizedBox(height: 24),
            bar(height: 84),
          ],
        ),
      ),
    );
  }
}

class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.contextLabel,
    required this.onTap,
    required this.primaryLabel,
    required this.primaryAction,
    required this.secondaryLabel,
    required this.secondaryAction,
    required this.isBirthday,
  });

  final String title;
  final String subtitle;
  final String contextLabel;
  final VoidCallback onTap;
  final String primaryLabel;
  final VoidCallback primaryAction;
  final String secondaryLabel;
  final VoidCallback secondaryAction;
  final bool isBirthday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppSurfaceCard(
      padding: const EdgeInsets.all(20),
      radius: 16,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppBadge(
                label: contextLabel,
                dotColor: isBirthday ? scheme.secondary : scheme.primary,
                color: isBirthday ? scheme.secondary : null,
              ),
              if (isBirthday) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.celebration_outlined,
                  size: 16,
                  color: scheme.secondary,
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: textTheme.displayMedium?.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 13, color: scheme.mutedText),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: primaryAction,
                  child: Text(
                    primaryLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: secondaryAction,
                  child: Text(
                    secondaryLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BirthdayBanner extends StatelessWidget {
  const BirthdayBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 12,
      borderColor: scheme.secondary.withValues(alpha: 0.30),
      color: scheme.secondary.withValues(alpha: 0.08),
      child: Row(
        children: [
          Icon(Icons.celebration_outlined, size: 18, color: scheme.secondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Happy birthday. Take it easy today and stay hydrated.',
              style: TextStyle(
                fontSize: 13,
                color: scheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Quiet number-first metric card with tabular numerals and zero decorative icons.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    this.suffix,
  });

  final String title;
  final String value;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(14),
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: scheme.mutedText),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (suffix != null) ...[
            const SizedBox(height: 2),
            Text(
              suffix!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: scheme.mutedText),
            ),
          ],
        ],
      ),
    );
  }
}

class DetailCard extends StatelessWidget {
  const DetailCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      radius: 14,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.secondaryText,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            Flexible(child: trailing!),
          ],
        ],
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: scheme.mutedText),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(fontSize: 13, color: scheme.mutedText),
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

/// Interactive next-day follow-up card that persists immediately on tap, then
/// plays an inline confirmation banner and smoothly collapses.
class FollowUpCard extends StatefulWidget {
  const FollowUpCard({
    super.key,
    required this.onSelectOutcome,
    this.onDismissComplete,
  });

  final Future<void> Function(MigraineOutcome outcome) onSelectOutcome;
  final VoidCallback? onDismissComplete;

  @override
  State<FollowUpCard> createState() => _FollowUpCardState();
}

class _FollowUpCardState extends State<FollowUpCard> {
  MigraineOutcome? _selected;
  bool _submitting = false;
  bool _visible = true;
  Timer? _holdTimer;
  Timer? _collapseTimer;

  @override
  void dispose() {
    _holdTimer?.cancel();
    _collapseTimer?.cancel();
    super.dispose();
  }

  Future<void> _handleTap(MigraineOutcome outcome) async {
    if (_submitting) return;
    HapticFeedback.lightImpact();
    setState(() {
      _submitting = true;
      _selected = outcome;
    });
    // Persist immediately so navigating away mid-animation never drops the save.
    await widget.onSelectOutcome(outcome);
    if (!mounted) return;
    _holdTimer = Timer(AppMotion.confirmHold, () {
      if (!mounted) return;
      setState(() => _visible = false);
      _collapseTimer = Timer(AppMotion.exit, () {
        if (!mounted) return;
        widget.onDismissComplete?.call();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AppCollapsible(
      visible: _visible,
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: AppSurfaceCard(
          padding: const EdgeInsets.all(16),
          radius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.history_outlined, size: 18, color: scheme.mutedText),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      "Yesterday's follow-up",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Did yesterday\'s migraine resolve or persist until the end of the day?',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.mutedText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              AppStateSwitcher(
                duration: AppMotion.medium,
                child: _selected != null
                    ? AppConfirmationBanner(
                        key: ValueKey('confirmed-${_selected!.value}'),
                        label: _selected == MigraineOutcome.resolved
                            ? 'Marked as got better'
                            : 'Marked as persisted',
                        subtitle: 'Outcome saved to your log',
                        color: _selected == MigraineOutcome.resolved
                            ? scheme.positive
                            : scheme.severe,
                        icon: _selected == MigraineOutcome.resolved
                            ? Icons.check_circle_rounded
                            : Icons.timelapse_rounded,
                      )
                    : Row(
                        key: const ValueKey('outcome-actions'),
                        children: [
                          Expanded(
                            child: FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    scheme.positive.withValues(alpha: 0.14),
                                foregroundColor: scheme.positive,
                                minimumSize: const Size(0, 42),
                              ),
                              onPressed: () =>
                                  _handleTap(MigraineOutcome.resolved),
                              icon: const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 16,
                              ),
                              label: const Text('Got better'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: scheme.severe,
                                side: BorderSide(
                                  color: scheme.severe.withValues(alpha: 0.35),
                                ),
                                minimumSize: const Size(0, 42),
                              ),
                              onPressed: () =>
                                  _handleTap(MigraineOutcome.persisted),
                              icon: const Icon(
                                Icons.timelapse_rounded,
                                size: 16,
                              ),
                              label: const Text('Persisted'),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
