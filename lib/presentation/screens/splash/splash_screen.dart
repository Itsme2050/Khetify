import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/presentation/providers/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _sunController;
  late AnimationController _seedController;
  late AnimationController _logoController;
  late Animation<double> _sunAnimation;
  late Animation<double> _seedGrowthAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;

  @override
  void initState() {
    super.initState();

    // Sun rise animation
    _sunController = AnimationController(
      vsync: this,
      duration: 2.s,
    );
    _sunAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _sunController,
        curve: const Curve(_SunriseCurve()),
      ),
    );

    // Seed growth animation
    _seedController = AnimationController(
      vsync: this,
      duration: 2.5.s,
    );
    _seedGrowthAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _seedController,
        curve: Curves.easeInOutCubic,
      ),
    );

    // Logo animation
    _logoController = AnimationController(
      vsync: this,
      duration: 1.5.s,
    );
    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: Curves.elasticOut,
      ),
    );
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: Curves.easeInOutCubic,
      ),
    );

    _startAnimations();
  }

  void _startAnimations() {
    _sunController.forward();
    Future.delayed(400.ms, () => _seedController.forward());
    Future.delayed(1.2.s, () => _logoController.forward());
    Future.delayed(3.5.s, _navigateToNext);
  }

  void _navigateToNext() {
    final onboardingComplete = ref.read(onboardingProvider);
    if (!onboardingComplete) {
      context.go('/onboarding');
    } else {
      context.go('/home');
    }
  }

  @override
  void dispose() {
    _sunController.dispose();
    _seedController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF87CEEB),
              Color(0xFFE8F5E9),
              Color(0xFF2E7D32),
            ],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Animated Sun
            AnimatedBuilder(
              animation: _sunAnimation,
              builder: (context, child) {
                return Positioned(
                  top: MediaQuery.of(context).size.height * (0.05 + _sunAnimation.value * 0.3),
                  left: 0,
                  right: 0,
                  child: Transform.scale(
                    scale: _sunAnimation.value * 0.5 + 0.5,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.amber.withOpacity(0.9),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.4),
                            blurRadius: 60,
                            spreadRadius: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            // Floating leaves (decorative)
            ...List.generate(8, (index) => _FloatingLeaf(
              delay: index * 300,
              startX: Random().nextDouble() * 400,
              startY: Random().nextDouble() * 800,
            )),

            // Center content
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Seed growing animation
                  SizedBox(
                    width: 100,
                    height: 120,
                    child: AnimatedBuilder(
                      animation: _seedGrowthAnimation,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: _SeedGrowthPainter(
                            progress: _seedGrowthAnimation.value,
                          ),
                          size: const Size(100, 120),
                        );
                      },
                    ),
                  ),

                  AppSpacing.vGapLg,

                  // Logo & App Name
                  Opacity(
                    opacity: _logoFadeAnimation.value,
                    child: Transform.scale(
                      scale: _logoScaleAnimation.value,
                      child: Column(
                        children: [
                          // Leaf icon
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.eco_rounded,
                              size: 36,
                              color: Colors.white,
                            ),
                          ),

                          AppSpacing.vGapMd,

                          // App Name
                          Text(
                            AppConstants.appName,
                            style: AppTypography.displayLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 42,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),

                          AppSpacing.vGapSm,

                          // Tagline
                          Text(
                            AppConstants.appTagline,
                            style: AppTypography.titleMedium.copyWith(
                              color: Colors.white.withOpacity(0.9),
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  AppSpacing.vGapXxl,

                  // Loading indicator
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ).animate().fadeIn(delay: 3.s).scale(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SunriseCurve extends Curve {
  const _SunriseCurve();
  @override
  double transformInternal(double t) {
    return t < 0.5
        ? 2 * t * t
        : -1 + (4 - 2 * t) * t;
  }
}

class _FloatingLeaf extends StatelessWidget {
  final int delay;
  final double startX;
  final double startY;

  const _FloatingLeaf({
    required this.delay,
    required this.startX,
    required this.startY,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: startX,
      top: startY,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
      ).animate(
        delay: delay.ms,
      ).moveY(
        begin: 0,
        end: -100,
        duration: 4.s,
        curve: Curves.easeInOutSine,
      ).moveX(
        begin: 0,
        end: 50 * (Random().nextBool() ? 1 : -1),
        duration: 4.s,
        curve: Curves.easeInOutSine,
      ).fadeOut(
        duration: 1.s,
        delay: 3.s,
      ),
    );
  }
}

class _SeedGrowthPainter extends CustomPainter {
  final double progress;

  _SeedGrowthPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    // Draw soil
    if (progress > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width / 2 - 20,
            size.height * 0.8,
            40,
            20,
          ),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF5D4037),
      );
    }

    // Draw stem
    if (progress > 0.2) {
      final stemProgress = (progress - 0.2) / 0.6;
      final stemHeight = stemProgress * size.height * 0.5;
      paint.color = const Color(0xFF4CAF50);
      paint.strokeWidth = 3;
      paint.style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(size.width / 2, size.height * 0.78),
        Offset(size.width / 2, size.height * 0.78 - stemHeight),
        paint,
      );
      paint.style = PaintingStyle.fill;
    }

    // Draw leaves
    if (progress > 0.5) {
      final leafProgress = (progress - 0.5) / 0.5;
      final stemHeight = 0.5 * size.height * 0.5;

      paint.color = const Color(0xFF66BB6A);
      // Left leaf
      canvas.save();
      canvas.translate(size.width / 2, size.height * 0.78 - stemHeight + 10);
      canvas.rotate(-0.5 * leafProgress);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-15 * leafProgress, 0),
          width: 25 * leafProgress,
          height: 10 * leafProgress,
        ),
        paint,
      );
      canvas.restore();

      // Right leaf
      canvas.save();
      canvas.translate(size.width / 2, size.height * 0.78 - stemHeight + 5);
      canvas.rotate(0.5 * leafProgress);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(15 * leafProgress, 0),
          width: 25 * leafProgress,
          height: 10 * leafProgress,
        ),
        paint,
      );
      canvas.restore();
    }

    // Draw small flower bud at top
    if (progress > 0.8) {
      final budProgress = (progress - 0.8) / 0.2;
      final stemHeight = 0.5 * size.height * 0.5;
      paint.color = const Color(0xFFFFF176);
      canvas.drawCircle(
        Offset(size.width / 2, size.height * 0.78 - stemHeight - 5),
        4 * budProgress,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SeedGrowthPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
