import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'core/theme/app_theme.dart';
import 'database/database_service.dart';
import 'routes/app_router.dart';
import 'config/state_notifiers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize background audio playback controls
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ryanheise.bg_audio.channel.audio',
    androidNotificationChannelName: 'Audio playback',
    androidNotificationOngoing: true,
    androidNotificationIcon: 'mipmap/ic_launcher',
  );

  // Initialize database
  await DatabaseService.initialize();

  runApp(const ProviderScope(child: EchoBeatApp()));
}

class EchoBeatApp extends ConsumerWidget {
  const EchoBeatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeNotifierProvider);

    // Map string to ThemeMode
    ThemeMode mapThemeMode(String mode) {
      switch (mode) {
        case 'light':
          return ThemeMode.light;
        case 'dark':
          return ThemeMode.dark;
        default:
          return ThemeMode.system;
      }
    }

    return MaterialApp.router(
      title: 'EchoBeat',
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: mapThemeMode(themeMode),
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
