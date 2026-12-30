import 'package:material_ui/material_ui.dart';

import '../state/app_scope.dart';
import '../themes/app_colors.dart';
import '../themes/app_spacing.dart';
import '../themes/topic_visuals.dart';
import '../widgets/section_header.dart';
import '../widgets/topic_card.dart';
import 'topic_detail_screen.dart';

/// A welcoming dashboard with reading progress, shortcuts and featured topics.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenLibrary,
    required this.onOpenQuiz,
    required this.onOpenReference,
    required this.onOpenSettings,
    required this.onOpenAbout,
  });

  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenQuiz;
  final VoidCallback onOpenReference;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenAbout;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final featured = controller.featuredTopics;
    final actions = <_QuickAction>[
      _QuickAction(
        key: const Key('home-library-shortcut'),
        icon: Icons.menu_book_rounded,
        color: AppColors.general,
        title: 'Browse library',
        caption: 'All safety topics',
        semanticLabel: 'Browse library. Explore all safety topics.',
        onTap: onOpenLibrary,
      ),
      _QuickAction(
        key: const Key('home-quiz-shortcut'),
        icon: Icons.quiz_rounded,
        color: AppColors.accent,
        title: 'Take a quiz',
        caption: 'Test your knowledge',
        semanticLabel: 'Take a quiz. Test your safety knowledge.',
        onTap: onOpenQuiz,
      ),
      _QuickAction(
        key: const Key('home-reference-shortcut'),
        icon: Icons.bolt_rounded,
        color: AppColors.contacts,
        title: 'Quick reference',
        caption: 'Fast offline guidance',
        semanticLabel: 'Quick reference. Fast offline safety guidance.',
        onTap: onOpenReference,
      ),
      _QuickAction(
        key: const Key('home-about-shortcut'),
        icon: Icons.info_outline_rounded,
        color: AppColors.weather,
        title: 'About',
        caption: 'Know the app',
        semanticLabel: 'About Posterly and its content.',
        onTap: onOpenAbout,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Posterly'),
        actions: [
          IconButton(
            key: const Key('home-settings-button'),
            tooltip: 'Settings',
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          const _WelcomeCard(),
          const SizedBox(height: AppSpacing.xl),
          _ReadingProgressCard(
            viewed: controller.viewedCount,
            total: controller.topics.length,
            progress: controller.readingProgress,
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'Quick actions'),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = AppSpacing.md;
              final columns = constraints.maxWidth >= 560 ? 4 : 2;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final action in actions)
                    SizedBox(
                      width: itemWidth,
                      child: _QuickActionCard(action: action),
                    ),
                ],
              );
            },
          ),
          if (featured.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(
              title: 'Featured safety topics',
              actionLabel: 'See all',
              actionKey: const Key('home-see-all-button'),
              onAction: onOpenLibrary,
            ),
            const SizedBox(height: AppSpacing.md),
            for (final topic in featured)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: TopicCard(
                  topic: topic,
                  isBookmarked: controller.isBookmarked(topic.id),
                  isViewed: controller.isViewed(topic.id),
                  onToggleBookmark: () => controller.toggleBookmark(topic.id),
                  onTap: () => openTopicDetail(context, topic),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.secondaryContainer],
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: ExcludeSemantics(
              child: Icon(
                Icons.health_and_safety_rounded,
                color: scheme.onPrimary,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(
              'Welcome to Posterly',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Learn safety posters offline, at your own pace.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.offline_pin_rounded,
                  size: 18,
                  color: scheme.onSurface,
                ),
                const SizedBox(width: AppSpacing.xs + 2),
                Flexible(
                  child: Text(
                    'Works without internet',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurface,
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

class _ReadingProgressCard extends StatelessWidget {
  const _ReadingProgressCard({
    required this.viewed,
    required this.total,
    required this.progress,
  });

  final int viewed;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final String message;
    if (total == 0) {
      message = 'No topics available yet.';
    } else if (viewed == 0) {
      message = 'Open a topic to start tracking your progress.';
    } else if (viewed >= total) {
      message = 'Great work! You have viewed every topic.';
    } else {
      final remaining = total - viewed;
      message = '$remaining topic${remaining == 1 ? '' : 's'} left to explore.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Reading progress',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    '$viewed of $total viewed',
                    key: const Key('reading-progress-label'),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                semanticsLabel: 'Reading progress',
              ),
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Text(
              message,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction {
  const _QuickAction({
    required this.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.caption,
    required this.semanticLabel,
    required this.onTap,
  });

  final Key key;
  final IconData icon;
  final Color color;
  final String title;
  final String caption;
  final String semanticLabel;
  final VoidCallback onTap;
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.action});

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: action.semanticLabel,
      child: Card(
        child: InkWell(
          key: action.key,
          onTap: action.onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: TopicVisuals.containerFor(
                        action.color,
                        alpha: isDark ? 0.28 : 0.14,
                      ),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      action.icon,
                      size: 22,
                      color: TopicVisuals.foregroundFor(context, action.color),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    action.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    action.caption,
                    style: theme.textTheme.bodySmall,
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
