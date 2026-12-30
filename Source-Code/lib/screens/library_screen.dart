import 'package:material_ui/material_ui.dart';

import '../state/app_scope.dart';
import '../themes/app_spacing.dart';
import '../widgets/empty_state.dart';
import '../widgets/topic_card.dart';
import 'topic_detail_screen.dart';

/// Searchable, filterable list of every safety topic.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _query.trim().isNotEmpty || _selectedCategory != null;

  void _clearQuery() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = null;
    });
  }

  void _toggleCategory(String category) {
    setState(() {
      _selectedCategory = _selectedCategory == category ? null : category;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = AppScope.of(context);
    final content = controller.content;
    final categories = controller.categories;
    final filtered =
        content?.search(query: _query, category: _selectedCategory) ??
        const [];

    final String resultSummary;
    if (filtered.isEmpty) {
      resultSummary = 'No topics found';
    } else if (filtered.length == 1) {
      resultSummary = 'Showing 1 topic';
    } else {
      resultSummary = 'Showing ${filtered.length} topics';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: TextField(
              key: const Key('library-search-field'),
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                labelText: 'Search topics',
                hintText: 'Try "fire", "burn" or "flood"',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        key: const Key('clear-search-button'),
                        tooltip: 'Clear search',
                        onPressed: _clearQuery,
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                ChoiceChip(
                  key: const Key('category-all'),
                  label: const Text('All'),
                  selected: _selectedCategory == null,
                  onSelected: (_) {
                    setState(() => _selectedCategory = null);
                  },
                ),
                for (final category in categories) ...[
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    key: Key('category-$category'),
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (_) => _toggleCategory(category),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(resultSummary, style: theme.textTheme.bodySmall),
                  ),
                ),
                if (_hasFilters)
                  TextButton.icon(
                    key: const Key('clear-search-text-button'),
                    onPressed: _clearFilters,
                    icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                    label: const Text('Clear search'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    key: const Key('library-empty-state'),
                    icon: Icons.search_off_rounded,
                    title: 'No topics found',
                    message:
                        'No safety topics match your search or category filter. '
                        'Try a different keyword or clear the search.',
                    actionLabel: 'Clear search',
                    actionIcon: Icons.refresh_rounded,
                    onAction: _clearFilters,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      AppSpacing.xxl,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final topic = filtered[index];
                      return TopicCard(
                        topic: topic,
                        isBookmarked: controller.isBookmarked(topic.id),
                        isViewed: controller.isViewed(topic.id),
                        onToggleBookmark: () =>
                            controller.toggleBookmark(topic.id),
                        onTap: () => openTopicDetail(context, topic),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
