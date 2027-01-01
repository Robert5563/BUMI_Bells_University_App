import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/common/announcement_card.dart';
import '../../widgets/common/group_tile.dart';
import '../../widgets/dashboard/dashboard_section.dart';
import '../../widgets/dashboard/welcome_card.dart';

class StaffDashboard extends ConsumerWidget {
  const StaffDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return userAsync.when(
      data: (user) {
        if (user == null) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => context.go('/home'));
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        return _buildScaffold(context, ref, user, isDark);
      },
      loading: () => const Scaffold(
        body: Center(
            child: CircularProgressIndicator(color: AppColors.accent)),
      ),
      error: (e, _) =>
          Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  Scaffold _buildScaffold(
      BuildContext context, WidgetRef ref, UserModel user, bool isDark) {
    final positionLabel = user.position != StaffPosition.none
        ? '${user.position.displayName} Portal'
        : 'Staff Portal';

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        title: Text(positionLabel,
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.black),
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DashboardWelcomeCard(user: user),
            const SizedBox(height: 24),

            // Staff announcements
            _StaffAnnouncementsSection(isDark: isDark)
                .animate(delay: 100.ms)
                .fadeIn(),
            const SizedBox(height: 24),

            // Department staff group
            _StaffGroupsSection(isDark: isDark, user: user)
                .animate(delay: 150.ms)
                .fadeIn(),
            const SizedBox(height: 24),

            // Leadership group — only HOD / Dean
            if (user.hasLeadershipAccess) ...[
              _LeadershipSection(isDark: isDark)
                  .animate(delay: 200.ms)
                  .fadeIn(),
              const SizedBox(height: 24),
            ],

            // Quick actions
            _QuickActionsSection(isDark: isDark, user: user)
                .animate(delay: 250.ms)
                .fadeIn(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ─── Announcements ────────────────────────────────────────────────────────────

class _StaffAnnouncementsSection extends ConsumerWidget {
  final bool isDark;
  const _StaffAnnouncementsSection({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsProvider);

    return DashboardSection(
      title: 'Staff Notices',
      actionLabel: 'See all',
      onAction: () => context.push('/announcements'),
      child: announcementsAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return const DashboardEmptyState(
              icon: Icons.campaign_outlined,
              message: 'No announcements for your department yet.',
            );
          }
          return Column(
            children: list
                .take(3)
                .toList()
                .asMap()
                .entries
                .map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AnnouncementCard(announcement: e.value)
                          .animate(delay: (e.key * 60).ms)
                          .fadeIn(),
                    ))
                .toList(),
          );
        },
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
        ),
        error: (e, _) => Text('Error: $e',
            style: const TextStyle(color: AppColors.error)),
      ),
    );
  }
}

// ─── Staff groups ─────────────────────────────────────────────────────────────

class _StaffGroupsSection extends ConsumerWidget {
  final bool isDark;
  final UserModel user;
  const _StaffGroupsSection({required this.isDark, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsProvider);

    return DashboardSection(
      title: 'Department Group',
      child: groupsAsync.when(
        data: (groups) {
          final staffGroups = groups
              .where((g) => g.type == GroupType.staff)
              .toList();

          if (staffGroups.isEmpty) {
            return DashboardEmptyState(
              icon: Icons.people_outline,
              message: 'No staff group found for ${user.department ?? 'your department'}.',
            );
          }

          return Column(
            children: staffGroups
                .asMap()
                .entries
                .map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GroupTile(
                        group: e.value,
                        onTap: () => context.push(
                            '/chat/${e.value.id}',
                            extra: e.value),
                      ).animate(delay: (e.key * 60).ms).fadeIn(),
                    ))
                .toList(),
          );
        },
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
        ),
        error: (e, _) => Text('Error: $e',
            style: const TextStyle(color: AppColors.error)),
      ),
    );
  }
}

// ─── Leadership group ─────────────────────────────────────────────────────────

class _LeadershipSection extends ConsumerWidget {
  final bool isDark;
  const _LeadershipSection({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsProvider);

    return DashboardSection(
      title: 'Leadership Communication',
      child: groupsAsync.when(
        data: (groups) {
          final leadership = groups
              .where((g) => g.type == GroupType.leadership)
              .toList();

          if (leadership.isEmpty) {
            return _LeadershipPlaceholder(isDark: isDark);
          }

          return Column(
            children: leadership
                .map((g) => GroupTile(
                      group: g,
                      onTap: () =>
                          context.push('/chat/${g.id}', extra: g),
                    ))
                .toList(),
          );
        },
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
        ),
        error: (e, _) => Text('Error: $e',
            style: const TextStyle(color: AppColors.error)),
      ),
    );
  }
}

class _LeadershipPlaceholder extends StatelessWidget {
  final bool isDark;
  const _LeadershipPlaceholder({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.hodColor.withValues(alpha: 0.15),
            AppColors.deanColor.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.hodColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.hodColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.workspace_premium_rounded,
                color: AppColors.hodColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dean & HOD Communication',
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: isDark
                            ? AppColors.textDarkPrimary
                            : AppColors.textPrimary)),
                Text(
                  'No group created yet. Admin must create the leadership group in Firestore.',
                  style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Quick actions ────────────────────────────────────────────────────────────

class _QuickActionsSection extends StatelessWidget {
  final bool isDark;
  final UserModel user;
  const _QuickActionsSection({required this.isDark, required this.user});

  @override
  Widget build(BuildContext context) {
    return DashboardSection(
      title: 'Quick Actions',
      child: Column(
        children: [
          _ActionTile(
            icon: Icons.folder_rounded,
            title: 'Resource Hub',
            subtitle: 'Lecture notes, past questions & more',
            color: AppColors.accent,
            onTap: () => context.push('/resources'),
            isDark: isDark,
          ),
          if (user.hasLeadershipAccess) ...[
            const SizedBox(height: 10),
            ComingSoonCard(
              icon: Icons.analytics_rounded,
              title: 'Department Overview',
              subtitle: 'View departmental statistics and reports',
              color: AppColors.hodColor,
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool isDark;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textDarkPrimary
                              : AppColors.textPrimary)),
                  Text(subtitle,
                      style: GoogleFonts.outfit(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textMuted)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 13,
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
