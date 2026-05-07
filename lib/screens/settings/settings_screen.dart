import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../services/sync_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider);
    final isSyncing = ref.watch(isSyncingProvider);
    final isOnline = ref.watch(isOnlineProvider);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            title: const Text('Settings ⚙️'),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Profile card
                _buildProfileCard(context),
                const SizedBox(height: 24),

                // Appearance
                _buildSectionLabel(context, 'APPEARANCE'),
                _buildSettingsTile(
                  context,
                  icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  iconColor: AppColors.accent,
                  title: 'Dark Mode',
                  subtitle: isDark ? 'Currently dark theme' : 'Currently light theme',
                  trailing: Switch.adaptive(
                    value: isDark,
                    onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
                    activeColor: AppColors.primaryStart,
                  ),
                ),
                const SizedBox(height: 20),

                // Data & Sync
                _buildSectionLabel(context, 'DATA & SYNC'),
                _buildSettingsTile(
                  context,
                  icon: Icons.cloud_sync_rounded,
                  iconColor: isOnline ? AppColors.success : AppColors.error,
                  title: 'Sync Status',
                  subtitle: isOnline
                      ? (isSyncing ? 'Syncing in progress...' : 'Online – Data is synced')
                      : 'Offline – Data saved locally',
                  trailing: isSyncing
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(
                          isOnline ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                          color: isOnline ? AppColors.success : AppColors.error,
                        ),
                ),
                _buildSettingsTile(
                  context,
                  icon: Icons.sync_rounded,
                  iconColor: AppColors.info,
                  title: 'Manual Sync',
                  subtitle: 'Push pending data to cloud',
                  onTap: () async {
                    ref.read(isSyncingProvider.notifier).state = true;
                    final result = await SyncService().syncPendingData();
                    ref.read(isSyncingProvider.notifier).state = false;
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(result.message)),
                      );
                    }
                  },
                ),
                const SizedBox(height: 20),

                // About
                _buildSectionLabel(context, 'ABOUT'),
                _buildSettingsTile(
                  context,
                  icon: Icons.info_outline_rounded,
                  iconColor: AppColors.primaryStart,
                  title: 'App Version',
                  subtitle: AppConstants.appVersion,
                ),
                _buildSettingsTile(
                  context,
                  icon: Icons.star_rounded,
                  iconColor: AppColors.warning,
                  title: 'Rate the App',
                  subtitle: 'Enjoying the app? Leave a review',
                  onTap: () {},
                ),
                _buildSettingsTile(
                  context,
                  icon: Icons.policy_rounded,
                  iconColor: AppColors.lightSubtext,
                  title: 'Privacy Policy',
                  subtitle: 'How we handle your data',
                  onTap: () {},
                ),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryStart.withValues(alpha: 0.4),
            blurRadius: 20, offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.2),
            ),
            alignment: Alignment.center,
            child: const Text('👤', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Smart Traveler',
                  style: TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Travel · Plan · Split',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1);
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 11,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Theme.of(context).cardTheme.color,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: iconColor.withValues(alpha: 0.12),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
        trailing: trailing ?? (onTap != null
            ? const Icon(Icons.chevron_right_rounded, color: AppColors.lightSubtext)
            : null),
        onTap: onTap,
      ),
    );
  }
}
