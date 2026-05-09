import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'router.dart';
import 'theme/app_theme.dart';

import 'package:just_audio_background/just_audio_background.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local metadata persistence (cache/downloads)
  await Hive.initFlutter();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.shaurya.musicapp.channel.audio',
    androidNotificationChannelName: 'Audio playback',
    androidNotificationOngoing: true,
  );

  runApp(
    const ProviderScope(
      child: ShauryaMusicApp(),
    ),
  );
}

class ShauryaMusicApp extends StatelessWidget {
  const ShauryaMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Shaurya Music',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: goRouter,
    );
  }
}
