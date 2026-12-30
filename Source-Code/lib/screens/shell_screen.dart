import 'package:material_ui/material_ui.dart';

import '../state/app_scope.dart';
import '../widgets/storage_error_banner.dart';
import 'about_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'quiz_screen.dart';
import 'quick_reference_screen.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';

/// Hosts the four primary tabs and the bottom navigation bar.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (_selectedIndex == index) {
      return;
    }
    setState(() => _selectedIndex = index);
  }

  void _openQuickReference() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const QuickReferenceScreen(),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  void _openAbout() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AboutScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final tabs = <Widget>[
      HomeScreen(
        onOpenLibrary: () => _selectTab(1),
        onOpenQuiz: () => _selectTab(2),
        onOpenReference: _openQuickReference,
        onOpenSettings: _openSettings,
        onOpenAbout: _openAbout,
      ),
      const LibraryScreen(),
      const QuizScreen(),
      SavedScreen(onBrowseLibrary: () => _selectTab(1)),
    ];

    final error = controller.storageError;
    return Scaffold(
      body: Column(
        children: [
          if (error != null)
            StorageErrorBanner(
              message: error,
              onRetry: controller.retryStorage,
              onDismiss: controller.clearStorageError,
            ),
          Expanded(
            child: IndexedStack(index: _selectedIndex, children: tabs),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
            tooltip: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Library',
            tooltip: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz_rounded),
            label: 'Quiz',
            tooltip: 'Quiz',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks_rounded),
            label: 'Saved',
            tooltip: 'Saved',
          ),
        ],
      ),
    );
  }
}
