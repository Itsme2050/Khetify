import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/data/models/pending_operation.dart';
import 'package:khetify/data/models/sync_history_entry.dart';
import 'package:khetify/presentation/providers/connectivity_provider.dart';

/// A compact dropdown anchored below the [ConnectivityIndicator] that shows
/// the last 5 sync operations (type, relative timestamp, success/fail icon).
///
/// Call [show] to open it and [dismiss] to close programmatically (or tap
/// outside to auto-dismiss).
class SyncHistoryDropdown extends StatefulWidget {
  final Widget anchor;

  /// The current sync history entries to display in the dropdown.
  /// Read fresh from SyncManager on each open for always-correct data.
  final List<SyncHistoryEntry> history;

  const SyncHistoryDropdown({
    super.key,
    required this.anchor,
    required this.history,
  });

  @override
  State<SyncHistoryDropdown> createState() => _SyncHistoryDropdownState();
}

class _SyncHistoryDropdownState extends State<SyncHistoryDropdown>
    with SingleTickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: 280.ms,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.02),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _slideController,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _slideController.dispose();
    _dismiss();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  void toggle() {
    if (_isOpen) {
      _dismiss();
    } else {
      _show();
    }
  }

  void dismiss() => _dismiss();

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  void _show() {
    if (_isOpen) return;
    _isOpen = true;

    // Find the anchor's global position for correct overlay placement.
    final renderBox = context.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            // Tap barrier — dismiss on outside tap.
            Positioned.fill(
              child: GestureDetector(
                onTap: _dismiss,
                behavior: HitTestBehavior.translucent,
                child: Container(color: Colors.transparent),
              ),
            ),

            // Dropdown card anchored directly below the indicator.
            Positioned(
              left: offset.dx - 110 + size.width / 2,
              top: offset.dy + size.height + 4,
              child: Material(
                color: Colors.transparent,
                child: _DropdownPanel(
                  slideAnimation: _slideAnimation,
                  fadeAnimation: _fadeAnimation,
                  history: widget.history,
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
    _slideController.forward();
  }

  void _dismiss() {
    if (!_isOpen) return;
    _isOpen = false;
    _slideController.reverse().then((_) {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.anchor;
  }
}

// ---------------------------------------------------------------------------
// Dropdown panel (list of history entries)
// ---------------------------------------------------------------------------

class _DropdownPanel extends ConsumerWidget {
  final Animation<Offset> slideAnimation;
  final Animation<double> fadeAnimation;
  final List<SyncHistoryEntry> history;

  const _DropdownPanel({
    required this.slideAnimation,
    required this.fadeAnimation,
    required this.history,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return FadeTransition(
      opacity: fadeAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: _buildPanel(theme),
      ),
    );
  }

  Widget _buildPanel(ThemeData theme) {
    return Container(
      width: 220,
      constraints: const BoxConstraints(maxHeight: 280),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Row(
              children: [
                Icon(Icons.history_rounded,
                    size: 15, color: theme.colorScheme.primary),
                AppSpacing.hGapXs,
                Text(
                  'Sync History',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'Last 5',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant
                        .withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Entries
          if (history.isEmpty)
            _buildEmptyState(theme)
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: history.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  indent: 14,
                  endIndent: 14,
                ),
                itemBuilder: (context, index) {
                  return _buildEntry(theme, history[index], ref);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
      child: Column(
        children: [
          Icon(
            Icons.cloud_sync_outlined,
            size: 28,
            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.3),
          ),
          AppSpacing.vGapSm,
          Text(
            'No sync history yet',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
            ),
          ),
          Text(
            'Operations will appear here\nafter syncing',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.35),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntry(ThemeData theme, SyncHistoryEntry entry, WidgetRef ref) {
    final diff = DateTime.now().difference(entry.timestamp);
    String relative;
    if (diff.inSeconds < 60) {
      relative = '${diff.inSeconds}s ago';
    } else if (diff.inMinutes < 60) {
      relative = '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      relative = '${diff.inHours}h ago';
    } else {
      relative = '${diff.inDays}d ago';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _onTapEntry(context, entry, ref),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                // Type icon
                _typeIcon(entry.type, entry.success, theme),
                AppSpacing.hGapSm,

                // Type label + relative time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _typeLabel(entry.type),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        relative,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant
                              .withOpacity(0.6),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),

                // Success / fail icon
                Icon(
                  entry.success
                      ? Icons.check_circle_rounded
                      : Icons.error_rounded,
                  size: 16,
                  color: entry.success
                      ? AppColors.healthyGreen
                      : AppColors.dangerRed,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tap handler
  // ---------------------------------------------------------------------------

  void _onTapEntry(BuildContext context, SyncHistoryEntry entry, WidgetRef ref) {
    if (entry.success) {
      HapticFeedback.lightImpact();
      _showSyncSnackbar(
        context,
        icon: Icons.check_circle_rounded,
        iconColor: AppColors.healthyGreen,
        message: '${_typeLabel(entry.type)} already synced',
        backgroundColor: AppColors.healthyGreen,
      );
    } else {
      HapticFeedback.heavyImpact();
      _showSyncSnackbar(
        context,
        icon: Icons.sync_rounded,
        iconColor: AppColors.accent,
        message: 'Retrying ${_typeLabel(entry.type)}…',
        backgroundColor: AppColors.accent,
        isRetrying: true,
      );

      // Attempt to re-sync.
      ref.read(syncManagerProvider).syncNow().then((count) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          if (count > 0) {
            HapticFeedback.mediumImpact();
            _showSyncSnackbar(
              context,
              icon: Icons.check_circle_rounded,
              iconColor: AppColors.healthyGreen,
              message: '${_typeLabel(entry.type)} synced successfully!',
              backgroundColor: AppColors.healthyGreen,
            );
          } else {
            _showSyncSnackbar(
              context,
              icon: Icons.error_rounded,
              iconColor: AppColors.dangerRed,
              message: '${_typeLabel(entry.type)} sync failed',
              backgroundColor: AppColors.dangerRed,
            );
          }
        }
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Animated snackbar
  // ---------------------------------------------------------------------------

  void _showSyncSnackbar(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String message,
    required Color backgroundColor,
    bool isRetrying = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            // Animated icon
            _AnimatedSnackbarIcon(
              icon: icon,
              color: iconColor,
              spin: isRetrying,
            ),
            AppSpacing.hGapSm,
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: Duration(seconds: isRetrying ? 4 : 2),
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Animated snackbar icon
// ---------------------------------------------------------------------------

class _AnimatedSnackbarIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final bool spin;

  const _AnimatedSnackbarIcon({
    required this.icon,
    required this.color,
    this.spin = false,
  });

  @override
  State<_AnimatedSnackbarIcon> createState() => _AnimatedSnackbarIconState();
}

class _AnimatedSnackbarIconState extends State<_AnimatedSnackbarIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: 1.2.s,
    );
    _rotation = Tween<double>(begin: 0, end: 2 * 3.14159).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
    if (widget.spin) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(_AnimatedSnackbarIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.spin && !oldWidget.spin) {
      _controller.repeat();
    } else if (!widget.spin && oldWidget.spin) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.spin) {
      return AnimatedBuilder(
        animation: _rotation,
        builder: (context, child) {
          return Transform.rotate(
            angle: _rotation.value,
            child: child,
          );
        },
        child: Icon(widget.icon, size: 20, color: widget.color),
      );
    }
    // Entrance scale + fade for non-spinning icons.
    return Icon(widget.icon, size: 20, color: widget.color)
        .animate()
        .scale(duration: 400.ms, curve: Curves.elasticOut)
        .fadeIn(duration: 300.ms);
  }
}

  Widget _typeIcon(OperationType type, bool success, ThemeData theme) {
    final iconData = switch (type) {
      OperationType.chatMessage => Icons.chat_rounded,
      OperationType.weatherRefresh => Icons.wb_sunny_rounded,
      OperationType.scanResult => Icons.document_scanner_rounded,
      OperationType.calendarSync => Icons.calendar_month_rounded,
    };
    final color = success ? AppColors.primary : AppColors.dangerRed;

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Icon(iconData, size: 14, color: color),
    );
  }

  String _typeLabel(OperationType type) {
    return switch (type) {
      OperationType.chatMessage => 'Chat message',
      OperationType.weatherRefresh => 'Weather sync',
      OperationType.scanResult => 'Scan result',
      OperationType.calendarSync => 'Calendar sync',
    };
  }
}
