import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/native_bridge.dart';
import '../../../core/services/settings_provider.dart';
import '../../../core/theme/salah_colors.dart';

/// Full-Screen Animated Islamic Splash Screen:
/// Edge-to-edge emerald radial gradient, slowly rotating 8-point star geometry,
/// golden halo reveal, and stacked "SALAH PLUS" / "By Haji Nadeem Taslim" branding.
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

    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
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
      backgroundColor: SalahColors.midnightGreen,
      body: SizedBox.expand(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.1),
              radius: 1.15,
              colors: [
                Color(0xFF0A6650),
                SalahColors.deepEmerald,
                SalahColors.midnightGreen,
              ],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
              // Subtle full-screen rotating Islamic 8-point geometric star halo
              AnimatedBuilder(
                animation: Listenable.merge([_spinCtrl, _introCtrl]),
                builder: (_, __) => CustomPaint(
                  size: Size.infinite,
                  painter: _IslamicStarHaloPainter(
                    rotation: _spinCtrl.value * math.pi * 2,
                    reveal: _logoFade.value,
                  ),
                ),
              ),

              // Centered emblem + clean stacked branding
              Center(
                child: AnimatedBuilder(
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
                              child: Image.asset('assets/images/app_icon.png', width: 112, height: 112),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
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
                                  fontSize: 21,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'SALAH PLUS',
                                style: TextStyle(
                                  color: SalahColors.champagneGold,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 3.8,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'By Haji Nadeem Taslim',
                                style: TextStyle(
                                  color: SalahColors.ivoryWhite,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.9,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: 72,
                                height: 1.5,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      SalahColors.champagneGold,
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'One App for Every Muslim',
                                style: TextStyle(
                                  color: SalahColors.softGold,
                                  fontSize: 14,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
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
    final center = Offset(size.width / 2, size.height / 2 - 20);
    final minDim = math.min(size.width, size.height);
    final baseR = (minDim * 0.36) * (0.78 + 0.22 * reveal);

    // Subtle concentric rings spanning full background
    final ringPaint = Paint()
      ..color = SalahColors.champagneGold.withValues(alpha: 0.13 * reveal)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, baseR * 1.48, ringPaint);
    canvas.drawCircle(center, baseR * 1.18, ringPaint);
    canvas.drawCircle(center, baseR * 0.92, ringPaint);

    // Slowly rotating Rub el Hizb (overlapping squares)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final starPaint = Paint()
      ..color = SalahColors.champagneGold.withValues(alpha: 0.18 * reveal)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final side = baseR * 1.55;
    canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: side, height: side), starPaint);
    canvas.rotate(math.pi / 4);
    canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: side, height: side), starPaint);

    // 8 golden starlight dots
    final dotPaint = Paint()..color = SalahColors.softGold.withValues(alpha: 0.55 * reveal);
    for (int i = 0; i < 8; i++) {
      final a = i * (math.pi / 4);
      final r = baseR * 1.18;
      canvas.drawCircle(Offset(math.cos(a) * r, math.sin(a) * r), 3.0, dotPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IslamicStarHaloPainter old) =>
      old.rotation != rotation || old.reveal != reveal;
}
