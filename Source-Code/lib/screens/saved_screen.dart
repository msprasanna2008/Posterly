import 'package:material_ui/material_ui.dart';

import '../state/app_scope.dart';
import '../themes/app_spacing.dart';
import '../widgets/empty_state.dart';
import '../widgets/topic_card.dart';
import 'topic_detail_screen.dart';

/// Lists the topics the user has bookmarked.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key, required this.onBrowseLibrary});

  final VoidCallback onBrowseLibrary;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final saved = controller.bookmarkedTopics;

    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: saved.isEmpty
          ? EmptyState(
              key: const Key('saved-empty-state'),
              icon: Icons.bookmark_border_rounded,
              title: 'No saved topics yet',
              message:
                  'Tap the bookmark icon on any topic to keep it here for '
                  'quick offline access.',
              actionLabel: 'Browse library',
              actionIcon: Icons.menu_book_rounded,
              onAction: onBrowseLibrary,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              itemCount: saved.length + 1,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Semantics(
                    liveRegion: true,
                    child: Text(
                      '${saved.length} saved topic${saved.length == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                final topic = saved[index - 1];
                return TopicCard(
                  topic: topic,
                  isBookmarked: true,
                  isViewed: controller.isViewed(topic.id),
                  onToggleBookmark: () => controller.toggleBookmark(topic.id),
                  onTap: () => openTopicDetail(context, topic),
                );
              },
            ),
    );
  }
}
