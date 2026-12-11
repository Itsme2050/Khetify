import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/services/connectivity_service.dart';
import 'package:khetify/core/widgets/sync_history_dropdown.dart';
import 'package:khetify/presentation/providers/connectivity_provider.dart';

/// A compact connectivity indicator that can be placed in any app bar or
/// header row.
///
/// Shows a small status dot (wifi/cloud-off) and, when online, a "Last synced
/// … ago" timestamp badge beside it.
///
/// - **Online:**  solid wifi icon + grey timestamp badge.
/// - **Offline:** cloud-off icon with a slow pulsing opacity animation; tapping
///   attempts a re-sync via [SyncManager].
class ConnectivityIndicator extends ConsumerStatefulWidget {
  /// The background / container colour.  Defaults to [surfaceVariant] when
  /// online and a soft orange when offline.
  final Color? backgroundColor;

  /// Icon colour.  Defaults to [primary] when online and [accent] when offline.
  final Color? iconColor;

  /// Whether to show the "Last synced … ago" text badge next to the dot.
  ///
  /// Defaults to `true`.  Set to `false` when horizontal space is extremely
  /// tight (unlikely on most screens).
  final bool showTimestamp;

  const ConnectivityIndicator({
    super.key,
    this.backgroundColor,
    this.iconColor,
    this.showTimestamp = true,
  });

  @override
  ConsumerState<ConnectivityIndicator> createState() =>
      _ConnectivityIndicatorState();
}

class _ConnectivityIndicatorState extends ConsumerState<ConnectivityIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  /// Used to toggle the sync-history dropdown anchored below this widget.
  final GlobalKey<SyncHistoryDropdownState> _dropdownKey =
      GlobalKey<SyncHistoryDropdownState>();

  /// Track the previous status so we know when to start / stop the pulse.
  ConnectionStatus _previousStatus = ConnectionStatus.online;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: 1.5.s,
    );
    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onStatusChanged(ConnectionStatus status) {
    if (status == ConnectionStatus.offline) {
      _pulseController.repeat(reverse: true);
      // Dismiss the dropdown when connectivity is lost.
      _dropdownKey.currentState?.dismiss();
    } else if (_previousStatus == ConnectionStatus.offline) {
      _pulseController.stop();
      _pulseController.value = 1.0; // fully opaque
      // Force rebuild so the build method re-reads the (now-updated)
      // lastSyncedAt from SyncManager.
      setState(() {});
    }
    _previousStatus = status;
  }

  // ---------------------------------------------------------------------------
  // Relative-time formatting
  // ---------------------------------------------------------------------------

  /// Returns a human-friendly string like "Last synced 5m ago" or
  /// "Last synced 2h ago".  Falls back to "Last synced just now" for items
  /// less than 30 seconds old.
  String _formatLastSynced(DateTime ts) {
    final diff = DateTime.now().difference(ts);

    if (diff.inSeconds < 30) return 'Last synced just now';
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      return 'Last synced ${m}m ago';
    }
    if (diff.inHours < 24) {
      final h = diff.inHours;
      return 'Last synced ${h}h ago';
    }
    if (diff.inDays < 7) {
      final d = diff.inDays;
      return 'Last synced ${d}d ago';
    }
    // Older than a week — show date instead
    final months = ['Jan','Feb','Mar','Apr','May','Jun',
                    'Jul','Aug','Sep','Oct','Nov','Dec'];
    return 'Last synced ${months[ts.month - 1]} ${ts.day}';
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    ref.listen<ConnectionStatus>(connectivityProvider, (_, next) {
      _onStatusChanged(next);
    });

    final isOffline = ref.watch(isOfflineProvider);
    // Read the timestamp directly from the manager each build.
    // Reactivity is driven by isOfflineProvider + explicit setState calls
    // in _onStatusChanged (so the badge updates after sync completes).
    final syncManager = ref.read(syncManagerProvider);
    final lastSynced = syncManager.lastSyncedAt;
    final theme = Theme.of(context);

    // Determine colours
    final bgColor = widget.backgroundColor ??
        (isOffline
            ? AppColors.accent.withOpacity(0.15)
            : theme.colorScheme.surfaceVariant);

    final fgColor = widget.iconColor ??
        (isOffline ? AppColors.accent : theme.colorScheme.primary);

    final icon = isOffline ? Icons.cloud_off_rounded : Icons.wifi_rounded;
    final tooltip = isOffline ? 'Offline — using saved data' : 'Connected';

    // ---- Status dot ----
    Widget dot = Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Tooltip(
        message: lastSynced != null && !isOffline
            ? '$tooltip • ${_formatLastSynced(lastSynced)}'
            : tooltip,
        child: GestureDetector(
          onTap: isOffline
              ? () {
                  HapticFeedback.lightImpact();
                  ref.read(syncManagerProvider).syncNow();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Attempting to reconnect…'),
                      duration: Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              : () {
                  HapticFeedback.lightImpact();
                  _dropdownKey.currentState?.toggle();
                },
          child: AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Opacity(
                opacity: isOffline ? _pulseAnimation.value : 1.0,
                child: Icon(icon, size: 16, color: fgColor),
              );
            },
          ),
        ),
      ),
    );

    // ---- Timestamp badge (online only) ----
    if (widget.showTimestamp && lastSynced != null && !isOffline) {
      final label = _formatLastSynced(lastSynced);
      final badge = Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
            fontSize: 10,
          ),
        ),
      );

      dot = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          dot,
          badge,
        ],
      );
    }

    // ---- Wrap in dropdown + entrance animation ----
    final animated = dot
        .animate()
        .fadeIn(duration: 400.ms, curve: Curves.easeOutCubic)
        .scaleX(begin: 0.5, duration: 400.ms, curve: Curves.elasticOut);

    return SyncHistoryDropdown(
      key: _dropdownKey,
      anchor: animated,
      history: syncManager.syncHistory,
    );
  }
}
