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
import '../../providers/event_provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/common/announcement_card.dart';
import '../../widgets/common/group_tile.dart';
import '../../widgets/dashboard/dashboard_section.dart';
import '../../widgets/dashboard/welcome_card.dart';

class SecretaryDashboard extends ConsumerWidget {
  const SecretaryDashboard({super.key});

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
        title: Text('Secretary Portal',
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

            // Create announcement CTA
            _CreateAnnouncementBanner(isDark: isDark, user: user)
                .animate(delay: 80.ms)
                .fadeIn()
                .slideY(begin: 0.06, end: 0),
            const SizedBox(height: 24),

            // Department announcements
            _DeptAnnouncementsSection(isDark: isDark)
                .animate(delay: 130.ms)
                .fadeIn(),
            const SizedBox(height: 24),

            // Staff group
            _SecretaryGroupSection(isDark: isDark, user: user)
                .animate(delay: 180.ms)
                .fadeIn(),
            const SizedBox(height: 24),

            // Resource Hub
            DashboardSection(
              title: 'Resource Hub',
              actionLabel: 'Browse',
              onAction: () => context.push('/resources'),
              child: _ResourceTile(isDark: isDark),
            ).animate(delay: 210.ms).fadeIn(),
            const SizedBox(height: 24),

            // Events
            _SecretaryEventsSection(isDark: isDark, user: user)
                .animate(delay: 230.ms)
                .fadeIn(),
            const SizedBox(height: 24),

            // Department management
            DashboardSection(
              title: 'Department Management',
              child: Column(
                children: [
                  _DeptMgmtTile(
                    icon: Icons.people_rounded,
                    title: 'Student Records',
                    subtitle: 'View students in your department',
                    color: AppColors.info,
                    onTap: () => context.push('/secretary/students'),
                    isDark: isDark,
                  ),
                  const SizedBox(height: 10),
                  _DeptMgmtTile(
                    icon: Icons.folder_shared_rounded,
                    title: 'Document Management',
                    subtitle: 'Upload & manage department resources',
                    color: AppColors.secondary,
                    onTap: () => context.push('/resources'),
                    isDark: isDark,
                  ),
                ],
              ),
            ).animate(delay: 260.ms).fadeIn(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ─── Create announcement banner ───────────────────────────────────────────────

class _CreateAnnouncementBanner extends StatelessWidget {
  final bool isDark;
  final UserModel user;
  const _CreateAnnouncementBanner(
      {required this.isDark, required this.user});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/announcements/create'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.secretaryColor, Color(0xFF2E7D5E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.secretaryColor.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.campaign_rounded,
                  color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Post Announcement',
                      style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  Text(
                    'Post a notice to ${user.department ?? 'your department'}',
                    style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.8)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}

// ─── Announcements ────────────────────────────────────────────────────────────

class _DeptAnnouncementsSection extends ConsumerWidget {
  final bool isDark;
  const _DeptAnnouncementsSection({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsProvider);

    return DashboardSection(
      title: 'Department Notices',
      actionLabel: 'Post New',
      onAction: () => context.push('/announcements/create'),
      child: announcementsAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return const DashboardEmptyState(
              icon: Icons.campaign_outlined,
              message: 'No announcements posted yet.\nTap "Post New" to create one.',
            );
          }

          final user = ref.read(currentUserProvider).valueOrNull;
          return Column(
            children: list
                .take(4)
                .toList()
                .asMap()
                .entries
                .map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AnnouncementCard(
                        announcement: e.value,
                        canDelete: user?.isAdmin == true,
                        onDelete: user?.isAdmin == true
                            ? () => ref
                                .read(announcementNotifierProvider.notifier)
                                .delete(e.value.id)
                            : null,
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
}

// ─── Staff group ──────────────────────────────────────────────────────────────

class _SecretaryGroupSection extends ConsumerWidget {
  final bool isDark;
  final UserModel user;
  const _SecretaryGroupSection(
      {required this.isDark, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsProvider);

    return DashboardSection(
      title: 'Staff Group',
      child: groupsAsync.when(
        data: (groups) {
          final staffGroups = groups
              .where((g) => g.type == GroupType.staff)
              .toList();

          if (staffGroups.isEmpty) {
            return DashboardEmptyState(
              icon: Icons.people_outline,
              message:
                  'No staff group found for ${user.department ?? 'your department'}.',
            );
          }

          return Column(
            children: staffGroups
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

// ─── Resource Hub tile ────────────────────────────────────────────────────────

class _ResourceTile extends StatelessWidget {
  final bool isDark;
  const _ResourceTile({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/resources'),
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
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.folder_rounded,
                  color: AppColors.accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resource Hub',
                      style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textDarkPrimary
                              : AppColors.textPrimary)),
                  Text('Upload & manage department resources',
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
                color:
                    isDark ? AppColors.textDarkSecondary : AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

// ─── Secretary Events section ─────────────────────────────────────────────────

class _SecretaryEventsSection extends ConsumerWidget {
  final bool isDark;
  final UserModel user;
  const _SecretaryEventsSection(
      {required this.isDark, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(upcomingEventsProvider);

    return DashboardSection(
      title: 'Upcoming Events',
      actionLabel: '+ Add',
      onAction: () => context.push('/events/create'),
      child: eventsAsync.when(
        data: (events) {
          // Filter to events that include this secretary's dept or are university-wide
          final dept = user.department?.toLowerCase() ?? '';
          final visible = events.where((e) {
            if (e.departments.isEmpty) return true;
            return e.departments
                .any((d) => d.toLowerCase() == dept);
          }).toList();

          if (visible.isEmpty) {
            return DashboardEmptyState(
              icon: Icons.event_busy_rounded,
              message:
                  'No upcoming events for ${user.department ?? 'your department'}.\nTap "+ Add" to create one.',
            );
          }

          return Column(
            children: visible.take(3).toList().asMap().entries.map((e) {
              final ev = e.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => context.push('/events'),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppColors.darkCard : AppColors.white,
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
                          width: 44,
                          padding:
                              const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.info.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _mon(ev.eventDate),
                                style: GoogleFonts.outfit(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.info,
                                    letterSpacing: 0.8),
                              ),
                              Text(
                                '${ev.eventDate.day}',
                                style: GoogleFonts.outfit(
                                    fontSize: 17,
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
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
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
                        const Icon(Icons.chevron_right_rounded,
                            size: 16, color: AppColors.textMuted),
                      ],
                    ),
                  ).animate(delay: (e.key * 50).ms).fadeIn(),
                ),
              );
            }).toList(),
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

  static String _mon(DateTime d) {
    const months = [
      'JAN','FEB','MAR','APR','MAY','JUN',
      'JUL','AUG','SEP','OCT','NOV','DEC'
    ];
    return months[d.month - 1];
  }
}

// ─── Department management tile ───────────────────────────────────────────────

class _DeptMgmtTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool isDark;

  const _DeptMgmtTile({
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
          color: isDark ? AppColors.darkCard : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? AppColors.darkBorder
                : const Color(0xFFE8EDF5),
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
                size: 14,
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
