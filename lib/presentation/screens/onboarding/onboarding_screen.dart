import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/core/widgets/app_button.dart';
import 'package:khetify/presentation/providers/settings_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < 2) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: 400.ms,
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _completeOnboarding() {
    ref.read(onboardingProvider.notifier).completeOnboarding();
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // PageView
          PageView(
            controller: _pageController,
            onPageChanged: (page) {
              setState(() => _currentPage = page);
              HapticFeedback.lightImpact();
            },
            children: [
              _OnboardingPage(
                icon: Icons.qr_code_scanner_rounded,
                title: 'Scan Your Plants',
                subtitle: 'Point your camera at any plant to instantly detect diseases and get treatment recommendations.',
                gradientColors: const [Color(0xFF2E7D32), Color(0xFF60AD5E)],
                animationData: _ScanAnimation(),
              ),
              _OnboardingPage(
                icon: Icons.psychology_rounded,
                title: 'Learn & Improve',
                subtitle: 'Get personalized AI-powered advice on crops, fertilizers, pest control, and farming techniques.',
                gradientColors: const [Color(0xFF2868A0), Color(0xFF5E97D1)],
                animationData: _LearnAnimation(),
              ),
              _OnboardingPage(
                icon: Icons.eco_rounded,
                title: 'Grow Better',
                subtitle: 'Track your farm activities, get weather alerts, and maximize your yield with smart recommendations.',
                gradientColors: const [Color(0xFFFF8F00), Color(0xFFFFC046)],
                animationData: _GrowAnimation(),
              ),
            ],
          ),

          // Skip Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            right: 16,
            child: TextButton(
              onPressed: _completeOnboarding,
              child: Text(
                _currentPage < 2 ? 'Skip' : '',
                style: AppTypography.labelLarge.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ).animate().fadeIn(duration: 500.ms),
          ),

          // Bottom section
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 24,
            left: 24,
            right: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Page Indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    return AnimatedContainer(
                      duration: 300.ms,
                      curve: Curves.easeInOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == index ? 32 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? Colors.white
                            : Colors.white.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),

                AppSpacing.vGapLg,

                // Next/Get Started Button
                AppButton(
                  label: _currentPage < 2 ? 'Next' : 'Get Started',
                  onPressed: _onNext,
                  icon: _currentPage < 2 ? Icons.arrow_forward_rounded : null,
                  variant: AppButtonVariant.primary,
                ).animate().fadeIn(delay: 300.ms).slideY(
                      begin: 0.2,
                      curve: Curves.easeOutCubic,
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final Widget animationData;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.animationData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            ...gradientColors,
            gradientColors.last.withOpacity(0.8),
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            // Animated illustration area
            SizedBox(
              height: 250,
              child: animationData,
            ),
            const Spacer(),
            // Text content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  Text(
                    title,
                    style: AppTypography.displaySmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.vGapMd,
                  Text(
                    subtitle,
                    style: AppTypography.bodyLarge.copyWith(
                      color: Colors.white.withOpacity(0.9),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}

// Scan animation - camera scanner
class _ScanAnimation extends StatefulWidget {
  @override
  State<_ScanAnimation> createState() => _ScanAnimationState();
}

class _ScanAnimationState extends State<_ScanAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: 2.s,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Phone frame
        Container(
          width: 140,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                // Scanning line
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Positioned(
                      top: 10 + _controller.value * 160,
                      left: 10,
                      right: 10,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          color: Colors.greenAccent,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.greenAccent.withOpacity(0.5),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                // Corner brackets
                Positioned(
                  top: 8,
                  left: 8,
                  child: _CornerBracket(),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Transform.rotate(
                    angle: 1.57,
                    child: _CornerBracket(),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Transform.rotate(
                    angle: -1.57,
                    child: _CornerBracket(),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Transform.rotate(
                    angle: 3.14,
                    child: _CornerBracket(),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Leaf icon above
        Positioned(
          top: -10,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.greenAccent.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco_rounded, color: Colors.white, size: 24),
          ).animate().flip(duration: 2.s).then().shake(),
        ),
      ],
    ).animate().scale(duration: 1.s, curve: Curves.elasticOut);
  }
}

class _CornerBracket extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CustomPaint(
        painter: _CornerBracketPainter(),
      ),
    );
  }
}

class _CornerBracketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    canvas.drawPath(
      Path()
        ..moveTo(0, size.height)
        ..lineTo(0, 0)
        ..lineTo(size.width, 0),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Learn animation - brain/thinking
class _LearnAnimation extends StatefulWidget {
  @override
  State<_LearnAnimation> createState() => _LearnAnimationState();
}

class _LearnAnimationState extends State<_LearnAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: 3.s,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Pulsing rings
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _RipplePainter(progress: _controller.value),
              size: const Size(200, 200),
            );
          },
        ),
        // Brain icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.psychology_rounded,
            color: Colors.white,
            size: 44,
          ),
        ).animate().shake(duration: 3.s),
      ],
    ).animate().scale(duration: 1.s, curve: Curves.elasticOut);
  }
}

class _RipplePainter extends CustomPainter {
  final double progress;

  _RipplePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.15 * (1 - progress))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = 30 + progress * 70;
    canvas.drawCircle(center, radius, paint);

    final paint2 = Paint()
      ..color = Colors.white.withOpacity(0.1 * (1 - progress))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final radius2 = 40 + progress * 60;
    canvas.drawCircle(center, radius2, paint2);
  }

  @override
  bool shouldRepaint(covariant _RipplePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// Grow animation
class _GrowAnimation extends StatefulWidget {
  @override
  State<_GrowAnimation> createState() => _GrowAnimationState();
}

class _GrowAnimationState extends State<_GrowAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: 3.s,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _GrowingPlantPainter(progress: _controller.value),
          size: const Size(150, 250),
        );
      },
    ).animate().scale(duration: 1.s, curve: Curves.elasticOut);
  }
}

class _GrowingPlantPainter extends CustomPainter {
  final double progress;

  _GrowingPlantPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final bottomY = size.height;

    // Pot
    final potPaint = Paint()..color = const Color(0xFF8D6E63);
    final potPath = Path()
      ..moveTo(centerX - 40, bottomY)
      ..lineTo(centerX + 40, bottomY)
      ..lineTo(centerX + 30, bottomY - 30)
      ..lineTo(centerX - 30, bottomY - 30)
      ..close();
    canvas.drawPath(potPath, potPaint);

    // Soil
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, bottomY - 25),
          width: 55,
          height: 12,
        ),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF5D4037),
    );

    // Stem
    final stemPaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final stemHeight = progress * size.height * 0.55;
    final path = Path();
    path.moveTo(centerX, bottomY - 30);
    path.cubicTo(
      centerX - 5 * progress,
      bottomY - 30 - stemHeight * 0.5,
      centerX + 5 * progress,
      bottomY - 30 - stemHeight * 0.7,
      centerX,
      bottomY - 30 - stemHeight,
    );
    canvas.drawPath(path, stemPaint);

    // Leaves
    if (progress > 0.3) {
      final leafProgress = (progress - 0.3) / 0.7;
      final leafPaint = Paint()..color = Colors.green;
      final midY = bottomY - 30 - stemHeight * 0.4;

      // Left leaf
      canvas.save();
      canvas.translate(centerX - 3, midY);
      canvas.rotate(-0.8 * leafProgress);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-15 * leafProgress, 0),
          width: 30 * leafProgress,
          height: 12 * leafProgress,
        ),
        leafPaint,
      );
      canvas.restore();

      // Right leaf
      canvas.save();
      canvas.translate(centerX + 3, midY - 10);
      canvas.rotate(0.8 * leafProgress);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(15 * leafProgress, 0),
          width: 30 * leafProgress,
          height: 12 * leafProgress,
        ),
        leafPaint,
      );
      canvas.restore();

      // Top leaves
      if (progress > 0.6) {
        final topProgress = (progress - 0.6) / 0.4;
        canvas.save();
        canvas.translate(centerX, bottomY - 30 - stemHeight);
        canvas.rotate(-0.4 * topProgress);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(-12 * topProgress, -5 * topProgress),
            width: 25 * topProgress,
            height: 10 * topProgress,
          ),
          leafPaint..color = const Color(0xFF66BB6A),
        );
        canvas.restore();

        canvas.save();
        canvas.translate(centerX, bottomY - 30 - stemHeight);
        canvas.rotate(0.4 * topProgress);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(12 * topProgress, -5 * topProgress),
            width: 25 * topProgress,
            height: 10 * topProgress,
          ),
          leafPaint..color = const Color(0xFF81C784),
        );
        canvas.restore();
      }
    }

    // Sun
    canvas.drawCircle(
      Offset(size.width - 30, 20),
      15,
      Paint()..color = const Color(0xFFFFF176),
    );
  }

  @override
  bool shouldRepaint(covariant _GrowingPlantPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
