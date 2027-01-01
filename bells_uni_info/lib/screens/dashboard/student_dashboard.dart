import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/common/announcement_card.dart';
import '../../widgets/common/group_tile.dart';
import '../../widgets/dashboard/dashboard_section.dart';
import '../../widgets/dashboard/welcome_card.dart';

class StudentDashboard extends ConsumerWidget {
  const StudentDashboard({super.key});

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
        return Scaffold(
          backgroundColor:
              isDark ? AppColors.darkBg : AppColors.offWhite,
          appBar: _appBar(context, ref, isDark),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardWelcomeCard(user: user),
                const SizedBox(height: 24),

                // Quick overview
                _QuickOverviewCard(isDark: isDark)
                    .animate(delay: 100.ms)
                    .fadeIn(),
                const SizedBox(height: 24),

                // Role-specific quick actions (Course Rep / Course President / BUSA PRO)
                if (user.isCourseRep || user.isCoursePresident || user.isBusaPro) ...[
                  _RoleActionsCard(user: user, isDark: isDark)
                      .animate(delay: 125.ms)
                      .fadeIn(),
                  const SizedBox(height: 24),
                ],

                // Announcements
                _AnnouncementsSection(isDark: isDark)
                    .animate(delay: 150.ms)
                    .fadeIn(),
                const SizedBox(height: 24),

                // Groups
                _StudentGroupsSection(isDark: isDark)
                    .animate(delay: 200.ms)
                    .fadeIn(),
                const SizedBox(height: 24),

                // Events
                _UpcomingEventsSection(isDark: isDark)
                    .animate(delay: 250.ms)
                    .fadeIn(),
                const SizedBox(height: 24),

                // Resources
                DashboardSection(
                  title: 'Notes & Resources',
                  actionLabel: 'Browse',
                  onAction: () => context.push('/resources'),
                  child: _ResourceHubCard(isDark: isDark),
                ).animate(delay: 300.ms).fadeIn(),

                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(
            child: CircularProgressIndicator(color: AppColors.accent)),
      ),
      error: (e, _) => Scaffold(
          body: Center(child: Text('Error: $e'))),
    );
  }

  AppBar _appBar(BuildContext context, WidgetRef ref, bool isDark) {
    return AppBar(
      title: Text('Student Portal',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {},
          tooltip: 'Notifications',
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
    );
  }
}

// ─── Quick overview card ──────────────────────────────────────────────────────

class _QuickOverviewCard extends StatelessWidget {
  final bool isDark;
  const _QuickOverviewCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4)),
      ),
      child: Row(
        children: [
          _Stat(label: 'Current Level', value: '—', color: AppColors.info),
          _divider(),
          _Stat(label: 'Semester', value: '2nd', color: AppColors.secondary),
          _divider(),
          _Stat(label: 'Session', value: '2024/25', color: AppColors.accent),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1, height: 36,
        color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4),
        margin: const EdgeInsets.symmetric(horizontal: 14),
      );
}

class _Stat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: GoogleFonts.outfit(
                  fontSize: 16, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 10,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textMuted),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ─── Announcements section ────────────────────────────────────────────────────

class _AnnouncementsSection extends ConsumerWidget {
  final bool isDark;
  const _AnnouncementsSection({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsProvider);

    return DashboardSection(
      title: 'Department Notices',
      actionLabel: 'See all',
      onAction: () => context.push('/announcements'),
      child: announcementsAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return const DashboardEmptyState(
              icon: Icons.campaign_outlined,
              message: 'No announcements yet.\nCheck back later.',
            );
          }
          final preview = list.take(3).toList();
          return Column(
            children: preview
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

// ─── Groups section ───────────────────────────────────────────────────────────

class _StudentGroupsSection extends ConsumerWidget {
  final bool isDark;
  const _StudentGroupsSection({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsProvider);

    return DashboardSection(
      title: 'My Groups',
      child: groupsAsync.when(
        data: (groups) {
          final studentGroups = groups
              .where((g) => g.type == GroupType.student)
              .toList();

          if (studentGroups.isEmpty) {
            return const DashboardEmptyState(
              icon: Icons.group_outlined,
              message: 'No groups assigned yet.\n'
                  'Contact admin if this is unexpected.',
            );
          }

          return Column(
            children: studentGroups
                .asMap()
                .entries
                .map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GroupTile(
                        group: e.value,
                        onTap: () => _onGroupTap(context, e.value),
                      ).animate(delay: (e.key * 60).ms).fadeIn(),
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

  void _onGroupTap(BuildContext context, GroupModel group) {
    context.push('/chat/${group.id}', extra: group);
  }
}

// ─── Upcoming events section ──────────────────────────────────────────────────

class _UpcomingEventsSection extends ConsumerWidget {
  final bool isDark;
  const _UpcomingEventsSection({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(upcomingEventsProvider);

    return DashboardSection(
      title: 'Upcoming Events',
      actionLabel: 'See all',
      onAction: () => context.push('/events'),
      child: eventsAsync.when(
        data: (events) {
          if (events.isEmpty) {
            return const DashboardEmptyState(
              icon: Icons.event_busy_rounded,
              message: 'No upcoming events.\nCheck back later.',
            );
          }
          final preview = events.take(3).toList();
          return Column(
            children: preview
                .asMap()
                .entries
                .map((e) {
                  final ev = e.value;
                  final dateStr =
                      DateFormat('EEE, MMM d • h:mm a').format(ev.eventDate);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : const Color(0xFFE8EDF4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.info.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  DateFormat('MMM')
                                      .format(ev.eventDate)
                                      .toUpperCase(),
                                  style: GoogleFonts.outfit(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.info,
                                      letterSpacing: 0.8),
                                ),
                                Text(
                                  DateFormat('d').format(ev.eventDate),
                                  style: GoogleFonts.outfit(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.info,
                                      height: 1.1),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ev.title,
                                    style: GoogleFonts.outfit(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? AppColors.textDarkPrimary
                                            : AppColors.textPrimary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 2),
                                Text(dateStr,
                                    style: GoogleFonts.outfit(
                                        fontSize: 11,
                                        color: isDark
                                            ? AppColors.textDarkSecondary
                                            : AppColors.textMuted)),
                                if (ev.location != null)
                                  Text(ev.location!,
                                      style: GoogleFonts.outfit(
                                          fontSize: 11,
                                          color: isDark
                                              ? AppColors.textDarkSecondary
                                              : AppColors.textMuted),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate(delay: (e.key * 60).ms).fadeIn(),
                  );
                })
                .toList(),
          );
        },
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

// ─── Role-specific action card (Course Rep / Course President / BUSA PRO) ─────

class _RoleActionsCard extends StatelessWidget {
  final UserModel user;
  final bool isDark;
  const _RoleActionsCard({required this.user, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final (roleLabel, roleColor, roleIcon, actions) = _roleConfig(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: roleColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: roleColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(roleIcon, size: 18, color: roleColor),
            ),
            const SizedBox(width: 10),
            Text(roleLabel,
                style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: roleColor)),
          ]),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: actions
                .map((a) => _ActionBtn(
                      label: a.$1,
                      icon: a.$2,
                      color: roleColor,
                      isDark: isDark,
                      onTap: a.$3,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  (String, Color, IconData, List<(String, IconData, VoidCallback)>) _roleConfig(
      BuildContext context) {
    if (user.isCourseRep) {
      return (
        'Course Rep',
        AppColors.studentColor,
        Icons.groups_rounded,
        [
          ('New Group', Icons.add_rounded,
              () => context.push('/groups/create')),
          ('My Groups', Icons.forum_rounded, () => context.push('/groups')),
        ],
      );
    }
    if (user.isCoursePresident) {
      return (
        'Course President',
        AppColors.info,
        Icons.campaign_rounded,
        [
          ('Post Announcement', Icons.edit_rounded,
              () => context.push('/announcements/create')),
          ('View Announcements', Icons.inbox_rounded,
              () => context.push('/announcements')),
        ],
      );
    }
    // BUSA P.R.O.
    return (
      'BUSA P.R.O.',
      AppColors.hodColor,
      Icons.star_rounded,
      [
        ('Post Notice', Icons.campaign_rounded,
            () => context.push('/announcements/create')),
        ('Schedule Event', Icons.event_rounded,
            () => context.push('/events/create')),
        ('All Events', Icons.calendar_month_rounded,
            () => context.push('/events')),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;
  const _ActionBtn(
      {required this.label,
      required this.icon,
      required this.color,
      required this.isDark,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color)),
          ],
        ),
      ),
    );
  }
}

// ─── Resource hub card ────────────────────────────────────────────────────────

class _ResourceHubCard extends StatelessWidget {
  final bool isDark;
  const _ResourceHubCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/resources'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.folder_rounded,
                  color: AppColors.accent, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resource Hub',
                      style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textDarkPrimary
                              : AppColors.textPrimary)),
                  Text(
                    'Lecture notes, past questions & more',
                    style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textMuted),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14,
                color:
                    isDark ? AppColors.textDarkSecondary : AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
