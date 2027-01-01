import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';

class StudentPlaceholderScreen extends ConsumerWidget {
  const StudentPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return _DashboardShell(
      role: 'Student',
      color: AppColors.studentColor,
      icon: Icons.school_rounded,
      user: user,
      isDark: isDark,
      ref: ref,
      features: const [
        (icon: Icons.campaign_rounded, label: 'Announcements', color: AppColors.info),
        (icon: Icons.forum_rounded, label: 'My Group Chat', color: AppColors.secondary),
        (icon: Icons.folder_rounded, label: 'Resources', color: AppColors.accent),
        (icon: Icons.calendar_month_rounded, label: 'Timetable', color: AppColors.hodColor),
      ],
    );
  }
}

class StaffPlaceholderScreen extends ConsumerWidget {
  const StaffPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return _DashboardShell(
      role: user?.position != StaffPosition.none
          ? user!.position.displayName
          : 'Staff',
      color: AppColors.staffColor,
      icon: Icons.people_rounded,
      user: user,
      isDark: isDark,
      ref: ref,
      features: const [
        (icon: Icons.campaign_rounded, label: 'Announcements', color: AppColors.info),
        (icon: Icons.forum_rounded, label: 'Staff Group', color: AppColors.secondary),
        (icon: Icons.workspace_premium_rounded, label: 'Leadership', color: AppColors.hodColor),
        (icon: Icons.people_rounded, label: 'My Department', color: AppColors.staffColor),
      ],
    );
  }
}

class SecretaryPlaceholderScreen extends ConsumerWidget {
  const SecretaryPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return _DashboardShell(
      role: 'Secretary',
      color: AppColors.secretaryColor,
      icon: Icons.assignment_ind_rounded,
      user: user,
      isDark: isDark,
      ref: ref,
      features: const [
        (icon: Icons.campaign_rounded, label: 'Post Notice', color: AppColors.accent),
        (icon: Icons.forum_rounded, label: 'Dept. Chat', color: AppColors.secondary),
        (icon: Icons.people_rounded, label: 'Staff List', color: AppColors.staffColor),
        (icon: Icons.edit_document, label: 'Manage Docs', color: AppColors.info),
      ],
    );
  }
}

class AdminPlaceholderScreen extends ConsumerWidget {
  const AdminPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return _DashboardShell(
      role: 'Admin',
      color: AppColors.adminColor,
      icon: Icons.admin_panel_settings_rounded,
      user: user,
      isDark: isDark,
      ref: ref,
      features: const [
        (icon: Icons.campaign_rounded, label: 'Announcements', color: AppColors.accent),
        (icon: Icons.group_rounded, label: 'Manage Users', color: AppColors.info),
        (icon: Icons.forum_rounded, label: 'All Groups', color: AppColors.secondary),
        (icon: Icons.analytics_rounded, label: 'Overview', color: AppColors.success),
      ],
    );
  }
}

// ─── Shared dashboard shell ───────────────────────────────────────────────────

class _DashboardShell extends StatelessWidget {
  final String role;
  final Color color;
  final IconData icon;
  final UserModel? user;
  final bool isDark;
  final WidgetRef ref;
  final List<({IconData icon, String label, Color color})> features;

  const _DashboardShell({
    required this.role,
    required this.color,
    required this.icon,
    required this.user,
    required this.isDark,
    required this.ref,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        title: Text('Bells University',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) context.go('/home');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome card
            _WelcomeCard(
                    role: role, color: color, icon: icon,
                    user: user, isDark: isDark)
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1, end: 0),

            const SizedBox(height: 28),

            // Phase notice
            _PhaseNotice(isDark: isDark)
                .animate(delay: 150.ms)
                .fadeIn(),

            const SizedBox(height: 28),

            // Feature preview grid
            Text('Coming in Phase 2',
                    style: GoogleFonts.outfit(
                        fontSize: 15, fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textDarkPrimary
                            : AppColors.textPrimary))
                .animate(delay: 200.ms)
                .fadeIn(),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: features.asMap().entries.map((e) {
                final f = e.value;
                return _FeatureCard(
                        label: f.label, icon: f.icon,
                        color: f.color, isDark: isDark)
                    .animate(delay: (250 + e.key * 60).ms)
                    .fadeIn()
                    .slideY(begin: 0.1, end: 0);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  final String role;
  final Color color;
  final IconData icon;
  final UserModel? user;
  final bool isDark;
  const _WelcomeCard({
    required this.role, required this.color, required this.icon,
    required this.user, required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 20, offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.accent.withValues(alpha: 0.2),
                child: Icon(icon, color: AppColors.accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome,',
                        style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: AppColors.white.withValues(alpha: 0.65))),
                    Text(user?.name ?? role,
                        style: GoogleFonts.outfit(
                            fontSize: 18, fontWeight: FontWeight.w700,
                            color: AppColors.white),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(role,
                    style: GoogleFonts.outfit(
                        fontSize: 11, fontWeight: FontWeight.w700,
                        color: AppColors.white)),
              ),
            ],
          ),
          if (user?.department != null) ...[
            const SizedBox(height: 16),
            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              children: [
                _chip(Icons.account_balance_rounded, user!.department!),
                if (user!.level != null)
                  _chip(Icons.school_rounded, user!.level!),
                _chip(Icons.badge_outlined, user!.loginId),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _chip(IconData ic, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ic, size: 12,
              color: AppColors.white.withValues(alpha: 0.6)),
          const SizedBox(width: 5),
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: AppColors.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500)),
        ],
      );
}

class _PhaseNotice extends StatelessWidget {
  final bool isDark;
  const _PhaseNotice({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppColors.success, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Phase 1 complete — Authentication and role detection are fully working. '
              'Full dashboards, chats, and announcements arrive in Phase 2.',
              style: GoogleFonts.outfit(
                  fontSize: 13, height: 1.5,
                  color: AppColors.success),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isDark;
  const _FeatureCard({
    required this.label, required this.icon,
    required this.color, required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDark
                ? AppColors.darkBorder
                : const Color(0xFFE8EDF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const Spacer(),
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.textDarkPrimary
                      : AppColors.textPrimary)),
          Text('Phase 2',
              style: GoogleFonts.outfit(
                  fontSize: 10, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
