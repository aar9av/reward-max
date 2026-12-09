import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/layout/responsive_layout.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import '../widgets/credit_card_visual.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  bool _isSigningIn = false;

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isSigningIn = true);
    try {
      final credential = await ref.read(authServiceProvider).signInWithGoogle();
      if (credential?.user != null) {
        try {
          await ref.read(apiServiceProvider).syncUserProfile(
                profilePictureUrl: credential!.user!.photoURL,
              );
        } catch (_) {
          // Allow entering the app even if backend is temporarily unreachable;
          // Dashboard will display a clean connection-status card.
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  void _enterDemoMode() {
    ref.read(demoModeProvider.notifier).state = true;
  }

  @override
  Widget build(BuildContext context) {
    final screen = ResponsiveBreakpoints.of(context);
    final firebaseReady = ref.watch(firebaseInitializedProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: screen == ScreenSize.desktop ? 1020 : 480,
              ),
              child: screen == ScreenSize.desktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(child: _HeroShowcasePane()),
                        const SizedBox(width: 48),
                        Expanded(
                          child: _SignInCard(
                            firebaseReady: firebaseReady,
                            isSigningIn: _isSigningIn,
                            onGoogleSignIn: _handleGoogleSignIn,
                            onDemoMode: _enterDemoMode,
                          ),
                        ),
                      ],
                    )
                  : _SignInCard(
                      firebaseReady: firebaseReady,
                      isSigningIn: _isSigningIn,
                      onGoogleSignIn: _handleGoogleSignIn,
                      onDemoMode: _enterDemoMode,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroShowcasePane extends StatelessWidget {
  const _HeroShowcasePane();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.accentEmerald.withOpacity(0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'AI-POWERED REWARD ENGINE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppTheme.accentEmerald,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Always swipe the right card.',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              height: 1.2,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Combine your personal card wallet, preferred platforms, and TTL-cached Gemini AI intelligence.',
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          const Row(
            children: [
              Expanded(
                child: CreditCardVisual(
                  bankName: 'HDFC Bank',
                  cardName: 'Infinia Metal',
                  themeHex: '#1A1F36',
                  creditLimit: 800000,
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: CreditCardVisual(
                  bankName: 'ICICI Bank',
                  cardName: 'Amazon Pay',
                  themeHex: '#1D6F72',
                  creditLimit: 350000,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.bolt_rounded, color: AppTheme.accentEmerald, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '5%–16.5% reward matches served from DB TTL cache with 0 extra LLM calls.',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignInCard extends StatelessWidget {
  final bool firebaseReady;
  final bool isSigningIn;
  final VoidCallback onGoogleSignIn;
  final VoidCallback onDemoMode;

  const _SignInCard({
    required this.firebaseReady,
    required this.isSigningIn,
    required this.onGoogleSignIn,
    required this.onDemoMode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.accentEmerald.withOpacity(0.14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.accentEmerald.withOpacity(0.35),
              ),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppTheme.accentEmerald,
              size: 26,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Reward Max',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Sign in to sync your wallet, preferred platforms, and personalized Gemini AI card offers.',
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: isSigningIn ? null : onGoogleSignIn,
              icon: isSigningIn
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.login_rounded, size: 19),
              label: Text(
                isSigningIn ? 'Signing in...' : 'Continue with Google',
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: onDemoMode,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text('Explore Interactive Preview'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            firebaseReady
                ? 'Firebase Auth ready • Bearer JWT attached to every API request.'
                : 'Preview mode works immediately without Firebase config; run flutterfire configure for Google Auth.',
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
