import 'package:flutter/material.dart';

import 'glass_card.dart';
import '../localization/app_localizations.dart';

class ThemePreview extends StatelessWidget {
  const ThemePreview({super.key, required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.t('theme_preview_title'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(l10n.t('theme_preview_subtitle'), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              return Row(
                children: [
                  Expanded(
                    child: _PreviewCard(
                      label: l10n.t('theme_preview_primary'),
                      background: scheme.primary,
                      foreground: scheme.onPrimary,
                      accent: scheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _PreviewCard(
                      label: l10n.t('theme_preview_surface'),
                      background: scheme.surface,
                      foreground: scheme.onSurface,
                      accent: scheme.primary,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Text(l10n.t('theme_preview_contrast_hint'), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.label,
    required this.background,
    required this.foreground,
    required this.accent,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [background, background.withOpacity(0.65)],
        ),
        border: Border.all(color: foreground.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall?.copyWith(color: foreground.withOpacity(0.8))),
          const Spacer(),
          Text(
            'Aa',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: foreground, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Container(
            height: 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(colors: [foreground.withOpacity(0.3), accent]),
            ),
          ),
        ],
      ),
    );
  }
}
