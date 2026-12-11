import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/theme/app_theme.dart';
import 'package:khetify/routes/app_router.dart';
import 'package:khetify/presentation/providers/settings_provider.dart';
import 'package:khetify/presentation/providers/connectivity_provider.dart';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/core/services/storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Animate.restartOnHotReload = true;

  // Initialize platform storage (Hive on native, in-memory on web)
  await Storage.init(boxNames: [
    AppConstants.settingsBox,
    AppConstants.calendarBox,
    AppConstants.chatBox,
    AppConstants.scansBox,
    AppConstants.cropsBox,
  ]);

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    const ProviderScope(
      child: _AppWithLifecycle(),
    ),
  );
}

/// Wraps the app in a lifecycle-aware widget that starts the connectivity
/// service and replays any pending sync operations from a previous session.
class _AppWithLifecycle extends ConsumerStatefulWidget {
  const _AppWithLifecycle();

  @override
  ConsumerState<_AppWithLifecycle> createState() => _AppWithLifecycleState();
}

class _AppWithLifecycleState extends ConsumerState<_AppWithLifecycle>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initServices();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _initServices() async {
    final connectivityService = ref.read(connectivityServiceProvider);
    await connectivityService.start();

    // Replay queued operations from a previous offline session
    ref.read(syncManagerProvider).processPendingOnStart();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final service = ref.read(connectivityServiceProvider);
    if (state == AppLifecycleState.resumed) {
      service.start();
    } else if (state == AppLifecycleState.paused) {
      service.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    return const KhetifyApp();
  }
}

class KhetifyApp extends ConsumerWidget {
  const KhetifyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Khetify',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
      localizationsDelegates: AppTheme.localizationsDelegates,
      supportedLocales: AppTheme.supportedLocales,
    );
  }
}
