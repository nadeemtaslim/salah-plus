import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';

/// Quick, luxury animated Islamic Splash Screen:
/// Rotating 8-point star geometry, expanding golden halo, shimmering crescent/logo reveal,
/// and stacked "SALAH PLUS" / "By Haji Nadeem Taslim" branding.
/// Also handles direct lock-screen Adhan alarm launch routing!
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introCtrl;
  late final AnimationController _spinCtrl;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textSlide;
  late final Animation<double> _textFade;

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    _spinCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();

    _logoScale = Tween<double>(begin: 0.62, end: 1.0).animate(
      CurvedAnimation(parent: _introCtrl, curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack)),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _introCtrl, curve: const Interval(0.0, 0.42, curve: Curves.easeOut)),
    );
    _textSlide = Tween<double>(begin: 22.0, end: 0.0).animate(
      CurvedAnimation(parent: _introCtrl, curve: const Interval(0.32, 0.85, curve: Curves.easeOutCubic)),
    );
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _introCtrl, curve: const Interval(0.32, 0.82, curve: Curves.easeOut)),
    );

    _introCtrl.forward();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    // Check immediately if opened by a lock-screen Adhan alarm!
    final launch = await NativeBridge.consumeLaunchRoute();
    if (!mounted) return;
    if (launch != null && launch.route == '/adhan-player') {
      final q = '?id=${Uri.encodeComponent(launch.adhanId)}&title=${Uri.encodeComponent(launch.title)}';
      context.go('/adhan-player$q');
      return;
    }
    await Future.delayed(const Duration(milliseconds: 1850));
    if (!mounted) return;
    final done = ref.read(settingsProvider).onboardingDone;
    context.go(done ? '/home' : '/onboarding');
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    _spinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.15),
            radius: 1.05,
            colors: [
              Color(0xFF0A6650),
              SalahColors.deepEmerald,
              SalahColors.midnightGreen,
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Subtle slowly rotating Islamic 8-point geometric star halo
            AnimatedBuilder(
              animation: Listenable.merge([_spinCtrl, _introCtrl]),
              builder: (_, __) => CustomPaint(
                size: const Size(340, 340),
                painter: _IslamicStarHaloPainter(
                  rotation: _spinCtrl.value * math.pi * 2,
                  reveal: _logoFade.value,
                ),
              ),
            ),

            // Core emblem + stacked branding
            AnimatedBuilder(
              animation: _introCtrl,
              builder: (_, __) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    opacity: _logoFade.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: SalahColors.champagneGold.withValues(alpha: 0.72),
                            width: 1.6,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: SalahColors.champagneGold.withValues(alpha: 0.25 * _logoFade.value),
                              blurRadius: 34,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: Image.asset('assets/images/app_icon.png', width: 110, height: 110),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Opacity(
                    opacity: _textFade.value,
                    child: Transform.translate(
                      offset: Offset(0, _textSlide.value),
                      child: Column(
                        children: [
                          const Text(
                            'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              color: SalahColors.softGold,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'SALAH PLUS',
                            style: TextStyle(
                              color: SalahColors.champagneGold,
                              fontSize: 31,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.8,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'By Haji Nadeem Taslim',
                            style: TextStyle(
                              color: SalahColors.ivoryWhite,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 64,
                            height: 1.5,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  SalahColors.champagneGold,
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'One App for Every Muslim',
                            style: TextStyle(
                              color: SalahColors.softGold,
                              fontSize: 13.5,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: SalahColors.champagneGold.withValues(alpha: 0.38),
                              ),
                            ),
                            child: const Text(
                              '100% Free Forever  •  Zero Ads',
                              style: TextStyle(
                                color: SalahColors.ivoryWhite,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IslamicStarHaloPainter extends CustomPainter {
  final double rotation;
  final double reveal;

  _IslamicStarHaloPainter({required this.rotation, required this.reveal});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 22);
    final baseR = (size.width * 0.42) * (0.7 + 0.3 * reveal);

    // Outer dashed ring
    final ringPaint = Paint()
      ..color = SalahColors.champagneGold.withValues(alpha: 0.14 * reveal)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, baseR * 1.12, ringPaint);
    canvas.drawCircle(center, baseR * 0.88, ringPaint);

    // Slowly rotating Rub el Hizb (two overlapping squares)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final starPaint = Paint()
      ..color = SalahColors.champagneGold.withValues(alpha: 0.18 * reveal)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final side = baseR * 1.32;
    canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: side, height: side), starPaint);
    canvas.rotate(math.pi / 4);
    canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: side, height: side), starPaint);

    // 8 golden starlight dots on vertices
    final dotPaint = Paint()..color = SalahColors.softGold.withValues(alpha: 0.55 * reveal);
    for (int i = 0; i < 8; i++) {
      final a = i * (math.pi / 4);
      final r = baseR * 1.12;
      canvas.drawCircle(Offset(math.cos(a) * r, math.sin(a) * r), 2.5, dotPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IslamicStarHaloPainter old) =>
      old.rotation != rotation || old.reveal != reveal;
}
