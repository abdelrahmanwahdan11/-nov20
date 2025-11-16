import 'package:flutter/material.dart';

import '../../core/controllers/app_state.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/theme_preview.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ThemePreview(l10n: l10n),
            const SizedBox(height: 24),
            Text(l10n.t('language'), style: Theme.of(context).textTheme.titleLarge),
            RadioListTile<Locale>(
              value: const Locale('en'),
              groupValue: AppState.locale.locale,
              title: const Text('English'),
              onChanged: (locale) => AppState.locale.updateLocale(locale!),
            ),
            RadioListTile<Locale>(
              value: const Locale('ar'),
              groupValue: AppState.locale.locale,
              title: const Text('العربية'),
              onChanged: (locale) => AppState.locale.updateLocale(locale!),
            ),
            const SizedBox(height: 24),
            Text(l10n.t('theme_mode'), style: Theme.of(context).textTheme.titleLarge),
            for (final mode in ThemeMode.values)
              RadioListTile<ThemeMode>(
                value: mode,
                groupValue: AppState.theme.themeMode,
                title: Text(mode.name),
                onChanged: (value) => AppState.theme.updateThemeMode(value!),
              ),
            const SizedBox(height: 24),
            Text(l10n.t('primary_color'), style: Theme.of(context).textTheme.titleLarge),
            Wrap(
              spacing: 16,
              children: [
                for (final color in [
                  const Color(0xFF4F7CFF),
                  const Color(0xFF24C7D9),
                  const Color(0xFFFF4B55),
                  const Color(0xFFF9D23B),
                  const Color(0xFF29CC6A),
                ])
                  GestureDetector(
                    onTap: () => AppState.theme.updatePrimaryColor(color),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        border: Border.all(
                          color: AppState.theme.primaryColor == color ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: [
                          if (AppState.theme.primaryColor == color)
                            const BoxShadow(color: Color(0xAA2CD9FF), blurRadius: 16),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            SwitchListTile(
              title: Text(l10n.t('compact_mode')),
              subtitle: Text(l10n.t('compact_mode_subtitle')),
              value: AppState.theme.compactMode,
              onChanged: (value) => AppState.theme.updateCompactMode(value),
            ),
            SwitchListTile(
              title: Text(l10n.t('reduce_motion')),
              value: AppState.theme.reduceAnimations,
              onChanged: (value) => AppState.theme.updateReduceAnimations(value),
            ),
            const SizedBox(height: 12),
            Text(l10n.t('color_balance'), style: Theme.of(context).textTheme.titleMedium),
            Text(
              l10n.t('color_balance_desc'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            ListTile(
              title: Text(l10n.t('about')),
              subtitle: Text('${l10n.t('app_name')} — ${l10n.t('version')} 1.0.0'),
            ),
          ],
        ),
      ),
    );
  }
}
