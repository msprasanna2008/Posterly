import 'package:material_ui/material_ui.dart';

import '../themes/topic_visuals.dart';

export '../themes/topic_visuals.dart';

/// A decorative, colour-coded badge holding the topic's category icon.
class TopicIconBadge extends StatelessWidget {
  const TopicIconBadge({
    super.key,
    required this.iconKey,
    required this.category,
    this.size = 44,
  });

  final String iconKey;
  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = TopicVisuals.colorForCategory(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: TopicVisuals.containerFor(color, alpha: isDark ? 0.28 : 0.14),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: ExcludeSemantics(
        child: Icon(
          TopicVisuals.iconFor(iconKey),
          size: size * 0.52,
          color: TopicVisuals.foregroundFor(context, color),
        ),
      ),
    );
  }
}
