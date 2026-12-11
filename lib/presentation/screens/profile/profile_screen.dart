import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/core/widgets/app_card.dart';
import 'package:khetify/core/widgets/connectivity_indicator.dart';
import 'package:khetify/core/widgets/app_button.dart';
import 'package:khetify/presentation/providers/settings_provider.dart';
import 'package:khetify/core/constants/app_constants.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider);
    final currentLocale = ref.watch(languageProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(theme, profile, isDark),
              AppSpacing.vGapLg,

              // Profile card
              _buildProfileCard(theme, profile, isDark, ref),
              AppSpacing.vGapLg,

              // Settings
              Text(
                'Settings',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ).animate().fadeIn(delay: 200.ms),
              AppSpacing.vGapMd,

              // Theme toggle
              _buildSettingsTile(
                theme: theme,
                icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                title: 'Dark Mode',
                trailing: Switch.adaptive(
                  value: isDark,
                  onChanged: (_) {
                    ref.read(themeModeProvider.notifier).toggleTheme();
                    HapticFeedback.lightImpact();
                  },
                ),
                delay: 250,
              ),

              // Language
              _buildSettingsTile(
                theme: theme,
                icon: Icons.language_rounded,
                title: 'Language',
                subtitle: _getLanguageName(currentLocale.languageCode),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showLanguagePicker(context, ref),
                delay: 300,
              ),

              // Notifications
              _buildSettingsTile(
                theme: theme,
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                trailing: Switch.adaptive(
                  value: profile.notificationsEnabled,
                  onChanged: (_) {
                    ref.read(profileProvider.notifier).toggleNotifications();
                    HapticFeedback.lightImpact();
                  },
                ),
                delay: 350,
              ),

              // Offline mode
              _buildSettingsTile(
                theme: theme,
                icon: Icons.offline_pin_rounded,
                title: 'Offline Mode',
                subtitle: 'Work without internet',
                trailing: Switch.adaptive(
                  value: profile.offlineMode,
                  onChanged: (_) {
                    ref.read(profileProvider.notifier).toggleOfflineMode();
                    HapticFeedback.lightImpact();
                  },
                ),
                delay: 400,
              ),

              AppSpacing.vGapLg,

              // About
              Text(
                'About',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ).animate().fadeIn(delay: 450.ms),
              AppSpacing.vGapMd,

              _buildSettingsTile(
                theme: theme,
                icon: Icons.info_outline_rounded,
                title: 'App Version',
                subtitle: AppConstants.appVersion,
                delay: 500,
                showDivider: false,
              ),

              _buildSettingsTile(
                theme: theme,
                icon: Icons.star_outline_rounded,
                title: 'Rate the App',
                onTap: () {},
                delay: 550,
                showDivider: false,
              ),

              _buildSettingsTile(
                theme: theme,
                icon: Icons.share_outlined,
                title: 'Share with Friends',
                onTap: () {},
                delay: 600,
                showDivider: false,
              ),

              _buildSettingsTile(
                theme: theme,
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                onTap: () {},
                delay: 650,
                showDivider: false,
              ),

              AppSpacing.vGapLg,

              // Logout button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: AppButton(
                  label: 'Reset Onboarding',
                  onPressed: () {
                    ref.read(onboardingProvider.notifier).resetOnboarding();
                  },
                  variant: AppButtonVariant.outline,
                  icon: Icons.refresh_rounded,
                ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.2),
              ),

              // Footer
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.eco_rounded,
                        size: 24,
                        color: AppColors.primary.withOpacity(0.5),
                      ),
                      AppSpacing.vGapSm,
                      Text(
                        '${AppConstants.appName} v${AppConstants.appVersion}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                        ),
                      ),
                      Text(
                        'Made with ❤️ for Indian Farmers',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 800.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, ProfileState profile, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
          splashRadius: 20,
        ),
        Text(
          'Profile',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const ConnectivityIndicator(),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildProfileCard(ThemeData theme, ProfileState profile, bool isDark, WidgetRef ref) {
    return AppCard(
      animate: true,
      animationDelay: 100,
      child: Row(
        children: [
          // Avatar
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                profile.name[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          AppSpacing.hGapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  profile.farmLocation ?? 'Add your farm location',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showEditProfileDialog(context, ref),
            splashRadius: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required ThemeData theme,
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    required int delay,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          title: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              : null,
          trailing: trailing,
          onTap: onTap,
          contentPadding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ).animate().fadeIn(delay: delay.ms).slideX(begin: 0.1, curve: Curves.easeOutCubic),
        if (showDivider)
          Divider(
            height: 1,
            color: theme.colorScheme.outlineVariant.withOpacity(0.5),
          ),
      ],
    );
  }

  String _getLanguageName(String code) {
    final languages = LanguageNotifier.supportedLanguages;
    final lang = languages.firstWhere(
      (l) => l['code'] == code,
      orElse: () => {'code': 'en', 'name': 'English', 'native': 'English'},
    );
    return '${lang['native']} (${lang['name']})';
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final currentLocale = ref.watch(languageProvider);
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              AppSpacing.vGapLg,
              Text(
                'Select Language',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppSpacing.vGapMd,
              ...LanguageNotifier.supportedLanguages.map((lang) {
                final isSelected = currentLocale.languageCode == lang['code'];
                return ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        lang['native']!.substring(0, 1),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? AppColors.primary : null,
                        ),
                      ),
                    ),
                  ),
                  title: Text(lang['native']!),
                  subtitle: Text(lang['name']!),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                      : null,
                  onTap: () {
                    ref.read(languageProvider.notifier).setLanguage(lang['code']!);
                    Navigator.of(context).pop();
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showEditProfileDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController(
      text: ref.read(profileProvider).name,
    );
    final locationController = TextEditingController(
      text: ref.read(profileProvider).farmLocation ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Your Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            AppSpacing.vGapMd,
            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: 'Farm Location',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                ref.read(profileProvider.notifier).updateName(nameController.text.trim());
                if (locationController.text.trim().isNotEmpty) {
                  ref.read(profileProvider.notifier).updateFarmLocation(locationController.text.trim());
                }
                Navigator.of(context).pop();
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
