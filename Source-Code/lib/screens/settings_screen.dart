import 'package:material_ui/material_ui.dart';

import '../state/app_scope.dart';
import '../themes/app_spacing.dart';
import '../widgets/section_header.dart';
import 'about_screen.dart';
import 'quick_reference_screen.dart';

/// Theme preferences and links to reference, about and offline details.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = AppScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          const SectionHeader(
            title: 'Appearance',
            icon: Icons.palette_outlined,
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: [
                _ThemeOptionTile(
                  optionKey: const Key('theme-option-system'),
                  mode: ThemeMode.system,
                  title: 'System',
                  description: 'Match your device appearance',
                  icon: Icons.brightness_auto_rounded,
                  selected: controller.themeMode == ThemeMode.system,
                  onTap: () => controller.setThemeMode(ThemeMode.system),
                ),
                const Divider(height: 1),
                _ThemeOptionTile(
                  optionKey: const Key('theme-option-light'),
                  mode: ThemeMode.light,
                  title: 'Light',
                  description: 'Always use the light theme',
                  icon: Icons.light_mode_rounded,
                  selected: controller.themeMode == ThemeMode.light,
                  onTap: () => controller.setThemeMode(ThemeMode.light),
                ),
                const Divider(height: 1),
                _ThemeOptionTile(
                  optionKey: const Key('theme-option-dark'),
                  mode: ThemeMode.dark,
                  title: 'Dark',
                  description: 'Always use the dark theme',
                  icon: Icons.dark_mode_rounded,
                  selected: controller.themeMode == ThemeMode.dark,
                  onTap: () => controller.setThemeMode(ThemeMode.dark),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              'System follows your device setting. Your choice is saved on '
              'this device.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'More', icon: Icons.more_horiz_rounded),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const Key('settings-reference-tile'),
                  leading: const Icon(Icons.bolt_rounded),
                  title: const Text('Quick reference'),
                  subtitle: const Text('Concise guidance grouped by topic'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const QuickReferenceScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  key: const Key('settings-about-tile'),
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About Posterly'),
                  subtitle: const Text('Version, audience and disclaimer'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.offline_pin_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Offline by design',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Safety content is bundled with the app. Bookmarks, '
                          'reading progress and theme choices stay on this '
                          'device.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.optionKey,
    required this.mode,
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final Key optionKey;
  final ThemeMode mode;
  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$title theme. $description.${selected ? ' Selected.' : ''}',
      child: InkWell(
        key: optionKey,
        onTap: onTap,
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget + 8,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Icon(icon, color: scheme.onSurfaceVariant, size: 22),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(description, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
