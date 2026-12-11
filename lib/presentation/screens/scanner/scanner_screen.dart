import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/core/widgets/app_card.dart';
import 'package:khetify/core/widgets/app_button.dart';
import 'package:khetify/presentation/providers/scan_provider.dart';
import 'package:khetify/core/widgets/connectivity_indicator.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with TickerProviderStateMixin {
  late AnimationController _scanLineController;
  late AnimationController _pulseController;
  late AnimationController _processingController;
  late Animation<double> _pulseAnimation;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _scanLineController = AnimationController(
      vsync: this,
      duration: 2.s,
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: 2.s,
    );
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );
    _processingController = AnimationController(
      vsync: this,
      duration: 3.s,
    );
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _pulseController.dispose();
    _processingController.dispose();
    super.dispose();
  }

  void _startScanning() async {
    setState(() => _isScanning = true);
    _scanLineController.repeat(reverse: true);
    _pulseController.repeat(reverse: true);
    ref.read(scanProvider.notifier).startScanning();

    // Simulate scanning delay
    await Future.delayed(3.s);

    _scanLineController.stop();
    _pulseController.stop();
    _processingController.repeat(reverse: true);

    // Simulate processing delay
    await Future.delayed(2.s);

    _processingController.stop();
    setState(() => _isScanning = false);

    if (mounted) {
      context.push('/scan/result');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scanState = ref.watch(scanProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF1B1C18),
                    Color(0xFF2E7D32),
                    Color(0xFF1B5E20),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),

            // Dark overlay with animated pattern
            ...List.generate(30, (index) {
              if (!_isScanning) return const SizedBox.shrink();
              return Positioned(
                left: Random().nextDouble() * 400,
                top: Random().nextDouble() * 800,
                child: Container(
                  width: 2,
                  height: 2,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                ).animate().moveY(
                      begin: 0,
                      end: -200,
                      duration: 2.s,
                      curve: Curves.easeOutSine,
                    ).fadeOut(duration: 500.ms),
              );
            }),

            // Content
            Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        onPressed: () => context.pop(),
                        splashRadius: 20,
                      ),
                      const Spacer(),
                      Text(
                        'Plant Scanner',
                        style: AppTypography.titleLarge.copyWith(color: Colors.white),
                      ),
                      const ConnectivityIndicator(),
                      AppSpacing.hGapSm,
                      IconButton(
                        icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
                        onPressed: () {},
                        splashRadius: 20,
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Scanner viewfinder
                Center(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_pulseAnimation, _scanLineController]),
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseAnimation.value,
                        child: Container(
                          width: 280,
                          height: 280,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: _isScanning
                                  ? AppColors.primaryLight.withOpacity(0.6)
                                  : Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Scanning line
                              if (_isScanning)
                                Positioned(
                                  top: _scanLineController.value * 260,
                                  left: 10,
                                  right: 10,
                                  child: Container(
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryLight,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryLight.withOpacity(0.5),
                                          blurRadius: 12,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                              // Corner brackets
                              Positioned(
                                top: -2,
                                left: -2,
                                child: _buildCornerBracket(),
                              ),
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Transform.rotate(
                                  angle: 1.57,
                                  child: _buildCornerBracket(),
                                ),
                              ),
                              Positioned(
                                bottom: -2,
                                left: -2,
                                child: Transform.rotate(
                                  angle: -1.57,
                                  child: _buildCornerBracket(),
                                ),
                              ),
                              Positioned(
                                bottom: -2,
                                right: -2,
                                child: Transform.rotate(
                                  angle: 3.14,
                                  child: _buildCornerBracket(),
                                ),
                              ),

                              // Center leaf icon
                              Center(
                                child: AnimatedSwitcher(
                                  duration: 300.ms,
                                  child: _isScanning
                                      ? Container(
                                          key: const ValueKey('scanning'),
                                          width: 60,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryLight.withOpacity(0.15),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.radar_rounded,
                                            color: AppColors.primaryLight,
                                            size: 32,
                                          ).animate().rotate(
                                                duration: 2.s,
                                                curve: Curves.linear,
                                              ),
                                        )
                                      : Container(
                                          key: const ValueKey('idle'),
                                          width: 60,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.15),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.eco_rounded,
                                            color: Colors.white,
                                            size: 32,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                AppSpacing.vGapLg,

                // Instructions
                Text(
                  _isScanning ? 'Analyzing your plant...' : 'Point camera at a plant leaf',
                  style: AppTypography.titleMedium.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ).animate().shake(duration: 2.s),

                AppSpacing.vGapSm,

                Text(
                  'Hold steady for best results\nEnsure good lighting',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.center,
                ),

                const Spacer(),

                // Scan button
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: GestureDetector(
                    onTap: _isScanning ? null : _startScanning,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isScanning
                            ? Colors.grey
                            : Colors.white,
                        boxShadow: _isScanning
                            ? []
                            : [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                      ),
                      child: Icon(
                        _isScanning ? Icons.stop_rounded : Icons.camera_alt_rounded,
                        color: _isScanning ? Colors.white : AppColors.primary,
                        size: 32,
                      ),
                    ).animate().scale(
                          duration: 200.ms,
                          curve: Curves.elasticOut,
                        ),
                  ),
                ),

                // Gallery button
                TextButton.icon(
                  onPressed: _isScanning ? null : () {},
                  icon: const Icon(Icons.photo_library_outlined, color: Colors.white),
                  label: Text(
                    'Choose from Gallery',
                    style: AppTypography.labelLarge.copyWith(color: Colors.white),
                  ),
                ),

                AppSpacing.vGapLg,
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCornerBracket() {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        border: Border(
          top: const BorderSide(color: AppColors.primaryLight, width: 3),
          left: const BorderSide(color: AppColors.primaryLight, width: 3),
        ),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
