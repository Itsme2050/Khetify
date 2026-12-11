// -----------------------------------------------------------------------------
// Khetify — web entry point
//
// Uses the same UI code as the native app but overrides providers that depend
// on platform-specific packages (Hive → Storage, geolocator → default coords).
// -----------------------------------------------------------------------------
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/theme/app_theme.dart';
import 'package:khetify/routes/app_router.dart';
import 'package:khetify/presentation/providers/settings_provider.dart';
import 'package:khetify/presentation/providers/connectivity_provider.dart';
import 'package:khetify/presentation/providers/weather_provider.dart';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/core/services/storage.dart';
import 'package:khetify/web/weather_provider_web.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Animate.restartOnHotReload = true;

  // Initialize in-memory storage (no Hive on web)
  await Storage.init(boxNames: [
    AppConstants.settingsBox,
    AppConstants.calendarBox,
    AppConstants.chatBox,
    AppConstants.scansBox,
    AppConstants.cropsBox,
  ]);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    ProviderScope(
      // Override the weather provider to skip geolocator on web.
      overrides: [
        weatherProvider.overrideWithProvider(weatherProviderWeb),
      ],
      child: const _AppWithLifecycle(),
    ),
  );
}

/// Lifecycle-aware wrapper for the app (identical to lib/main.dart but
/// without the Hive import).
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
