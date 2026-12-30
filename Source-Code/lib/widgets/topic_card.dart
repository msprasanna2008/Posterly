import 'package:material_ui/material_ui.dart';

import '../models/safety_topic.dart';
import '../themes/app_spacing.dart';
import 'topic_icon_badge.dart';

/// An accessible card summarising a safety topic with a bookmark toggle.
class TopicCard extends StatelessWidget {
  const TopicCard({
    super.key,
    required this.topic,
    required this.onTap,
    required this.isBookmarked,
    required this.onToggleBookmark,
    this.isViewed = false,
  });

  final SafetyTopic topic;
  final VoidCallback onTap;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final bool isViewed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semanticLabel = [
      topic.title,
      topic.category,
      topic.summary,
      if (isViewed) 'Viewed',
      if (isBookmarked) 'Bookmarked',
    ].join('. ');

    return Card(
      key: Key('topic-card-${topic.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TopicIconBadge(
              iconKey: topic.icon,
              category: topic.category,
              size: 44,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Semantics(
                button: true,
                label: semanticLabel,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                  child: ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.xxs,
                        bottom: AppSpacing.sm,
                        right: AppSpacing.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                topic.category.toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              if (isViewed)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 14,
                                      color: scheme.tertiary,
                                    ),
                                    const SizedBox(width: AppSpacing.xxs),
                                    Text(
                                      'Viewed',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(color: scheme.tertiary),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            topic.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            topic.summary,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              key: Key('bookmark-${topic.id}'),
              tooltip: isBookmarked
                  ? 'Remove bookmark for ${topic.title}'
                  : 'Save ${topic.title}',
              onPressed: onToggleBookmark,
              isSelected: isBookmarked,
              icon: const Icon(Icons.bookmark_border_rounded),
              selectedIcon: const Icon(Icons.bookmark_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
