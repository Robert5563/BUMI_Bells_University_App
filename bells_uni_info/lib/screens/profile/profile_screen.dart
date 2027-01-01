import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/auth/role_badge.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        title: Text(
          'My Profile',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
        ),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) return const SizedBox.shrink();
          return _buildProfile(context, ref, user, isDark);
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildProfile(
      BuildContext context, WidgetRef ref, UserModel user, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Avatar card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.accent.withValues(alpha: 0.2),
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  user.name,
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  user.loginId,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: AppColors.white.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 12),
                RoleBadge(role: user.role, position: user.position),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 24),

          // Info tiles
          _InfoSection(
            isDark: isDark,
            items: [
              _InfoItem(
                icon: Icons.badge_outlined,
                label: user.isStudent ? 'Matric Number' : 'Staff / Admin ID',
                value: user.loginId,
              ),
              if (user.department != null)
                _InfoItem(
                  icon: Icons.account_balance_rounded,
                  label: 'Department',
                  value: user.department!,
                ),
              if (user.level != null)
                _InfoItem(
                  icon: Icons.school_rounded,
                  label: 'Level',
                  value: user.level!,
                ),
              if (user.position != StaffPosition.none)
                _InfoItem(
                  icon: Icons.workspace_premium_rounded,
                  label: 'Position',
                  value: user.position.displayName,
                ),
              _InfoItem(
                icon: Icons.verified_user_rounded,
                label: 'Role',
                value: user.role.displayName,
              ),
              _InfoItem(
                icon: Icons.calendar_today_rounded,
                label: 'Member Since',
                value: _formatDate(user.createdAt),
              ),
            ],
          ).animate(delay: 150.ms).fadeIn(),

          const SizedBox(height: 24),

          // Settings
          _SettingsSection(isDark: isDark, ref: ref),

          const SizedBox(height: 24),

          // Sign out
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await ref.read(authNotifierProvider.notifier).signOut();
                if (context.mounted) context.go('/home');
              },
              icon: const Icon(Icons.logout_rounded, color: AppColors.error),
              label: Text(
                'Sign Out',
                style: GoogleFonts.outfit(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ).animate(delay: 300.ms).fadeIn(),

          const SizedBox(height: 12),

          Text(
            AppStrings.appFullName,
            style: GoogleFonts.outfit(
              fontSize: 11,
              color: isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;
  const _InfoItem({required this.icon, required this.label, required this.value});
}

class _InfoSection extends StatelessWidget {
  final bool isDark;
  final List<_InfoItem> items;
  const _InfoSection({required this.isDark, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4),
        ),
      ),
      child: Column(
        children: items.asMap().entries.map((e) {
          final i = e.key;
          final item = e.value;
          return Column(
            children: [
              if (i > 0)
                Divider(
                  height: 1,
                  color: isDark
                      ? AppColors.darkBorder
                      : const Color(0xFFE8EDF4),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(item.icon,
                          size: 18, color: AppColors.primaryLight),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.textDarkSecondary
                                : AppColors.textMuted,
                          ),
                        ),
                        Text(
                          item.value,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.textDarkPrimary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final bool isDark;
  final WidgetRef ref;
  const _SettingsSection({required this.isDark, required this.ref});

  @override
  Widget build(BuildContext context) {
    final themeIsLight = !ref.watch(themeModeProvider);
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4),
        ),
      ),
      child: Column(
        children: [
          SwitchListTile(
            value: !themeIsLight,
            onChanged: (_) =>
                ref.read(themeModeProvider.notifier).update((s) => !s),
            title: Text(
              'Dark Mode',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w500,
                color:
                    isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
              ),
            ),
            secondary: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: AppColors.accent,
            ),
            activeColor: AppColors.accent,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ],
      ),
    );
  }
}
