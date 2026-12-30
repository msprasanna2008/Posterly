import 'package:material_ui/material_ui.dart';

import 'screens/shell_screen.dart';
import 'state/app_controller.dart';
import 'state/app_scope.dart';
import 'themes/app_theme.dart';
import 'widgets/error_view.dart';

/// Root widget for Posterly.
class PosterlyApp extends StatefulWidget {
  const PosterlyApp({super.key, this.controller});

  /// Optional controller injection used by tests.
  final AppController? controller;

  @override
  State<PosterlyApp> createState() => _PosterlyAppState();
}

class _PosterlyAppState extends State<PosterlyApp> {
  late final AppController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AppController();
    _controller.initialize();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: Builder(
        builder: (context) {
          final controller = AppScope.of(context);
          return MaterialApp(
            title: 'Posterly',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: controller.themeMode,
            home: const _RootGate(),
          );
        },
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    switch (controller.status) {
      case ContentStatus.loading:
        return Scaffold(
          body: Center(
            child: Semantics(
              label: 'Loading safety guides',
              liveRegion: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ExcludeSemantics(
                    child: CircularProgressIndicator(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Loading safety guides…',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        );
      case ContentStatus.error:
        return Scaffold(
          body: ErrorView(
            title: 'Could not load safety content',
            message:
                controller.contentError ??
                'The bundled safety content could not be loaded.',
            retryLabel: 'Retry',
            onRetry: controller.retryLoadContent,
          ),
        );
      case ContentStatus.ready:
        return const ShellScreen();
    }
  }
}
