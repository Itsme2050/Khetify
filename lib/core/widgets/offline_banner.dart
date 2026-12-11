import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/core/services/connectivity_service.dart';
import 'package:khetify/presentation/providers/connectivity_provider.dart';

/// An animated banner displayed at the top of the screen when the device is
/// offline.  It slides in from above with a "You're offline" message and a
/// retry button.
///
/// Place this widget **above** your main content (e.g. as the first child in a
/// `Column` or inside a `Stack`).
class OfflineBanner extends ConsumerStatefulWidget {
  /// Optional height for the banner.  Defaults to 48 logical pixels.
  final double height;

  const OfflineBanner({super.key, this.height = 52});

  @override
  ConsumerState<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends ConsumerState<OfflineBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  bool _wasOffline = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: 350.ms,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _onConnectivityChange(ConnectionStatus status) {
    if (status == ConnectionStatus.offline && !_wasOffline) {
      _slideController.forward();
      _wasOffline = true;
      HapticFeedback.heavyImpact();
    } else if (status == ConnectionStatus.online && _wasOffline) {
      _slideController.reverse();
      _wasOffline = false;
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ConnectionStatus>(connectivityProvider, (_, next) {
      _onConnectivityChange(next);
    });

    final isOffline = ref.watch(isOfflineProvider);

    // Initial state — if we're offline on first build, show the banner
    // immediately via the listen callback which fires synchronously.
    if (!isOffline && !_wasOffline) {
      _slideController.value = 0;
    }

    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: _slideAnimation.value == Offset.zero ? 1.0 : null,
            child: Transform.translate(
              offset: Offset(
                0,
                _slideAnimation.value.dy * widget.height,
              ),
              child: _buildBanner(context, isOffline),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBanner(BuildContext context, bool offline) {
    return Container(
      width: double.infinity,
      height: widget.height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: offline
              ? [const Color(0xFFE65100), const Color(0xFFFF8F00)]
              : [const Color(0xFF2E7D32), const Color(0xFF43A047)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Icon(
            offline ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
            color: Colors.white,
            size: 20,
          ),
          AppSpacing.hGapSm,

          // Message
          Expanded(
            child: Text(
              offline
                  ? 'You\'re offline — using saved data'
                  : 'Back online',
              style: AppTypography.labelMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Action
          if (offline)
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                ref.read(syncManagerProvider).syncNow();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Retry',
                  style: AppTypography.labelSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
        ],
      ),
    );
  }
}
