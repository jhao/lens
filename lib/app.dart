import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/screens/chat_screen.dart';
import 'presentation/screens/growth_detail_screen.dart';
import 'presentation/screens/growth_gallery_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/lens_cards_screen.dart';
import 'presentation/screens/micro_actions_screen.dart';
import 'presentation/screens/onboarding_screen.dart';
import 'presentation/screens/reports_screen.dart';
import 'presentation/screens/result_screen.dart';
import 'presentation/screens/scenario_screen.dart';
import 'presentation/screens/settings_screen.dart';

class LensApp extends ConsumerWidget {
  const LensApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp(
      title: 'LENS',
      theme: LensTheme.light(),
      routes: {
        '/': (_) => settings.onboarded ? const HomeScreen() : const OnboardingScreen(),
        '/home': (_) => const HomeScreen(),
        '/chat': (_) => const ChatScreen(),
        '/lens': (_) => const LensCardsScreen(),
        '/micro': (_) => const MicroActionsScreen(),
        '/result': (_) => const ResultScreen(),
        '/gallery': (_) => const GrowthGalleryScreen(),
        '/detail': (_) => const GrowthDetailScreen(),
        '/reports': (_) => const ReportsScreen(),
        '/settings': (_) => const SettingsScreen(),
        '/scenarios': (_) => const ScenarioScreen(),
      },
    );
  }
}
