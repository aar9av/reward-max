import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'pages/adaptive_shell.dart';
import 'pages/login_page.dart';
import 'providers/app_providers.dart';

class RewardMaxApp extends ConsumerWidget {
  const RewardMaxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDemo = ref.watch(demoModeProvider);
    final firebaseReady = ref.watch(firebaseInitializedProvider);

    Widget home;
    if (isDemo) {
      home = const AdaptiveShell();
    } else if (!firebaseReady) {
      home = const LoginPage();
    } else {
      final authState = ref.watch(authStateProvider);
      home = authState.when(
        data: (user) =>
            user != null ? const AdaptiveShell() : const LoginPage(),
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (_, __) => const LoginPage(),
      );
    }

    return MaterialApp(
      title: 'Reward Max',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: AppTheme.darkTheme,
      builder: (context, child) => AppAmbientBackground(
        child: child ?? const SizedBox.shrink(),
      ),
      home: home,
    );
  }
}
