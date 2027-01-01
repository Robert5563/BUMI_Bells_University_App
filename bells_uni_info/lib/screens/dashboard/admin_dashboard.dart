import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/user_stats_provider.dart';
import '../../widgets/common/announcement_card.dart';
import '../../widgets/common/group_tile.dart';
import '../../widgets/dashboard/dashboard_section.dart';
import '../../widgets/dashboard/welcome_card.dart';

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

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
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        title: Text('Admin Panel',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Post announcement',
            onPressed: () => context.push('/announcements/create'),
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

            // Overview stats
            _OverviewStats(isDark: isDark)
                .animate(delay: 80.ms)
                .fadeIn(),
            const SizedBox(height: 24),

            // Quick actions row
            _AdminQuickActions(isDark: isDark)
                .animate(delay: 120.ms)
                .fadeIn(),
            const SizedBox(height: 24),

            // All announcements
            _AllAnnouncementsSection(isDark: isDark)
                .animate(delay: 160.ms)
                .fadeIn(),
            const SizedBox(height: 24),

            // Group management preview
            _GroupManagementSection(isDark: isDark)
                .animate(delay: 200.ms)
                .fadeIn(),
            const SizedBox(height: 24),

            // User stats placeholder
            _UserStatsSection(isDark: isDark)
                .animate(delay: 240.ms)
                .fadeIn(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ─── Overview stats ───────────────────────────────────────────────────────────

class _OverviewStats extends ConsumerWidget {
  final bool isDark;
  const _OverviewStats({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsProvider);
    final groupsAsync = ref.watch(groupsProvider);

    final totalAnnouncements = announcementsAsync.valueOrNull?.length ?? 0;
    final totalGroups = groupsAsync.valueOrNull?.length ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('University Overview',
              style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textDarkPrimary
                      : AppColors.textPrimary)),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatTile(
                label: 'Announcements',
                value: '$totalAnnouncements',
                icon: Icons.campaign_rounded,
                color: AppColors.info,
                isDark: isDark,
              ),
              const SizedBox(width: 12),
              _StatTile(
                label: 'Active Groups',
                value: '$totalGroups',
                icon: Icons.forum_rounded,
                color: AppColors.secondary,
                isDark: isDark,
              ),
              const SizedBox(width: 12),
              _StatTile(
                label: 'Colleges',
                value: '6',
                icon: Icons.account_balance_rounded,
                color: AppColors.accent,
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  final bool isDark;
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(value,
                style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: color)),
            Text(label,
                style: GoogleFonts.outfit(
                    fontSize: 10,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ─── Quick actions ────────────────────────────────────────────────────────────

class _AdminQuickActions extends StatelessWidget {
  final bool isDark;
  const _AdminQuickActions({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return DashboardSection(
      title: 'Quick Actions',
      child: Row(
        children: [
          _ActionBtn(
            icon: Icons.campaign_rounded,
            label: 'Post Notice',
            color: AppColors.accent,
            onTap: () => context.push('/announcements/create'),
          ),
          const SizedBox(width: 10),
          _ActionBtn(
            icon: Icons.group_add_rounded,
            label: 'Add Group',
            color: AppColors.secondary,
            onTap: () => context.push('/groups/create'),
          ),
          const SizedBox(width: 10),
          _ActionBtn(
            icon: Icons.folder_rounded,
            label: 'Resources',
            color: AppColors.info,
            onTap: () => context.push('/resources'),
          ),
          const SizedBox(width: 10),
          _ActionBtn(
            icon: Icons.calendar_month_rounded,
            label: 'Events',
            color: AppColors.hodColor,
            onTap: () => context.push('/events'),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(label,
                  style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── All announcements ────────────────────────────────────────────────────────

class _AllAnnouncementsSection extends ConsumerWidget {
  final bool isDark;
  const _AllAnnouncementsSection({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsProvider);

    return DashboardSection(
      title: 'All Announcements',
      actionLabel: '+ Post',
      onAction: () => context.push('/announcements/create'),
      child: announcementsAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return const DashboardEmptyState(
              icon: Icons.campaign_outlined,
              message: 'No announcements yet. Tap "+ Post" to create one.',
            );
          }
          return Column(
            children: list
                .take(5)
                .toList()
                .asMap()
                .entries
                .map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AnnouncementCard(
                        announcement: e.value,
                        canDelete: true,
                        onDelete: () => ref
                            .read(announcementNotifierProvider.notifier)
                            .delete(e.value.id),
                      ).animate(delay: (e.key * 50).ms).fadeIn(),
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

// ─── Group management ─────────────────────────────────────────────────────────

class _GroupManagementSection extends ConsumerWidget {
  final bool isDark;
  const _GroupManagementSection({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsProvider);

    return DashboardSection(
      title: 'Group Management',
      actionLabel: '+ Create',
      onAction: () => context.push('/groups/create'),
      child: groupsAsync.when(
        data: (groups) {
          if (groups.isEmpty) {
            return const DashboardEmptyState(
              icon: Icons.forum_outlined,
              message: 'No groups created yet.\nSeed groups in Firestore to get started.',
            );
          }
          return Column(
            children: groups
                .take(4)
                .toList()
                .asMap()
                .entries
                .map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GroupTile(
                        group: e.value,
                        onTap: () => context.push(
                            '/chat/${e.value.id}',
                            extra: e.value),
                      ).animate(delay: (e.key * 50).ms).fadeIn(),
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

// ─── User statistics ──────────────────────────────────────────────────────────

class _UserStatsSection extends ConsumerWidget {
  final bool isDark;
  const _UserStatsSection({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(userStatsProvider);

    return DashboardSection(
      title: 'User Statistics',
      actionLabel: 'View all',
      onAction: () => context.push('/users'),
      child: statsAsync.when(
        data: (stats) => Column(
          children: [
            _StatRow(
              icon: Icons.people_rounded,
              label: 'Registered Users',
              subtitle: '${stats.all.length} total accounts',
              value: '${stats.all.length}',
              color: AppColors.adminColor,
              isDark: isDark,
              onTap: () => context.push('/users', extra: 0),
            ),
            const SizedBox(height: 10),
            _StatRow(
              icon: Icons.school_rounded,
              label: 'Student Breakdown',
              subtitle:
                  '${stats.students.length} students · ${stats.studentsByDeptAndLevel.length} dept${stats.studentsByDeptAndLevel.length == 1 ? '' : 's'}',
              value: '${stats.students.length}',
              color: AppColors.studentColor,
              isDark: isDark,
              onTap: () => context.push('/users', extra: 1),
            ),
            const SizedBox(height: 10),
            _StatRow(
              icon: Icons.badge_rounded,
              label: 'Staff Directory',
              subtitle:
                  '${stats.staff.length} staff · ${stats.staffByDept.length} dept${stats.staffByDept.length == 1 ? '' : 's'}',
              value: '${stats.staff.length}',
              color: AppColors.staffColor,
              isDark: isDark,
              onTap: () => context.push('/users', extra: 2),
            ),
          ],
        ),
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
        ),
        error: (e, _) =>
            Text('Error: $e', style: const TextStyle(color: AppColors.error)),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final String value;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF5),
          ),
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
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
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
            Text(value,
                style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: color)),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded,
                size: 18,
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
