import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Maps content keys to icons and category colours so the JSON stays
/// presentation-agnostic.
class TopicVisuals {
  const TopicVisuals._();

  static IconData iconFor(String key) {
    switch (key) {
      case 'fire':
        return Icons.local_fire_department_rounded;
      case 'storm':
        return Icons.thunderstorm_rounded;
      case 'first_aid':
        return Icons.medical_services_rounded;
      case 'contact_phone':
        return Icons.contact_phone_rounded;
      case 'shield':
        return Icons.health_and_safety_rounded;
      default:
        return Icons.health_and_safety_rounded;
    }
  }

  static Color colorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'fire safety':
        return AppColors.fire;
      case 'severe weather':
        return AppColors.weather;
      case 'first aid':
        return AppColors.firstAid;
      case 'emergency contacts':
        return AppColors.contacts;
      default:
        return AppColors.general;
    }
  }

  /// Returns a foreground colour that keeps contrast in both brightnesses.
  static Color foregroundFor(BuildContext context, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Color.lerp(color, Colors.white, 0.45)! : color;
  }

  static Color containerFor(Color color, {double alpha = 0.14}) =>
      color.withValues(alpha: alpha);
}
