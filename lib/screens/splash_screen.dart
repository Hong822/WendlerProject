import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  bool _navigated = false;

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_navigated) return;
    _navigated = true;
    // 스플래시는 스택에서 제거 (뒤로가기로 돌아오지 않도록)
    Navigator.pushReplacement(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => AppSettings.isSetupDone
            ? const HomeScreen()
            : const OnboardingScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final setupDone = AppSettings.isSetupDone;
    final fade = CurvedAnimation(parent: _intro, curve: Curves.easeOut);
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          children: [
            Expanded(
              child: FadeTransition(
                opacity: fade,
                child: SlideTransition(
                  position:
                      Tween(begin: const Offset(0, 0.08), end: Offset.zero)
                          .animate(fade),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '5/3/1',
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: cs.primary,
                            letterSpacing: -2,
                            fontSize: 88,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Wendler 트레이닝 로그',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _goNext,
                child: Text(setupDone ? '오늘도 화이팅!' : '초기 설정 시작'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
