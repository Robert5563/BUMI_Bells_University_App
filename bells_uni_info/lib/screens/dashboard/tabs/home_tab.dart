import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/user_model.dart';
import '../../../providers/announcement_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/auth/role_badge.dart';
import '../../../widgets/common/announcement_card.dart';
import '../../../widgets/common/section_header.dart';

class HomeTab extends ConsumerWidget {
  final UserModel user;
  const HomeTab({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, ref),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 20),
                _WelcomeCard(user: user),
                const SizedBox(height: 28),
                if (user.isStudent) _studentQuickActions(context),
                if (user.isStaff || user.isSecretary) _staffQuickActions(context, user),
                if (user.isAdmin) _adminQuickActions(context),
                const SizedBox(height: 28),
                _RecentAnnouncementsSection(user: user),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SliverAppBar(
      pinned: true,
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.white,
      elevation: 0,
      title: Row(
        children: [
          ClipOval(
            child: ColorFiltered(
              colorFilter: const ColorFilter.matrix(<double>[
                1, 0, 0, 0, 0,
                0, 1, 0, 0, 0,
                0, 0, 1, 0, 0,
                -0.299, -0.587, -0.114, 1, 0,
              ]),
              child: Image.asset(
                'assets/images/logo.png',
                height: 32,
                width: 32,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.account_balance_rounded,
                  color: AppColors.accent,
                  size: 26,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            AppStrings.appName,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textDarkPrimary : AppColors.primary,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(
            ref.watch(themeModeProvider)
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
          ),
          onPressed: () =>
              ref.read(themeModeProvider.notifier).update((s) => !s),
        ),
      ],
    );
  }

  Widget _studentQuickActions(BuildContext context) {
    return _QuickActionsRow(actions: [
      _QuickAction(Icons.campaign_rounded, 'Notices', AppColors.info,
          () => context.go('/dashboard')),
      _QuickAction(Icons.forum_rounded, 'Groups', AppColors.secondary,
          () => context.go('/dashboard')),
      _QuickAction(Icons.school_rounded, 'My Dept', AppColors.accent,
          () {}),
      _QuickAction(Icons.calendar_month_rounded, 'Events', AppColors.hodColor,
          () => context.push('/events')),
    ]);
  }

  Widget _staffQuickActions(BuildContext context, UserModel user) {
    return _QuickActionsRow(actions: [
      _QuickAction(Icons.campaign_rounded, 'Notices', AppColors.info,
          () {}),
      _QuickAction(Icons.forum_rounded, 'Groups', AppColors.secondary,
          () {}),
      if (user.hasLeadershipAccess)
        _QuickAction(Icons.workspace_premium_rounded, 'Leadership',
            AppColors.hodColor, () {}),
      _QuickAction(Icons.people_rounded, 'Staff', AppColors.staffColor,
          () {}),
    ]);
  }

  Widget _adminQuickActions(BuildContext context) {
    return _QuickActionsRow(actions: [
      _QuickAction(Icons.campaign_rounded, 'Announce', AppColors.accent,
          () => context.push('/announcements/create')),
      _QuickAction(Icons.group_rounded, 'Users', AppColors.info, () {}),
      _QuickAction(Icons.forum_rounded, 'Groups', AppColors.secondary,
          () {}),
      _QuickAction(Icons.analytics_rounded, 'Overview', AppColors.success,
          () {}),
    ]);
  }
}

// ─── Welcome Card ─────────────────────────────────────────────────────────────

class _WelcomeCard extends StatelessWidget {
  final UserModel user;
  const _WelcomeCard({required this.user});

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
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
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
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting(),
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: AppColors.white.withValues(alpha: 0.65),
                      ),
                    ),
                    Text(
                      user.name,
                      style: GoogleFonts.outfit(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              RoleBadge(role: user.role, position: user.position),
            ],
          ),
          if (user.department != null) ...[
            const SizedBox(height: 14),
            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _chip(Icons.account_balance_rounded, user.department!),
                if (user.level != null) _chip(Icons.school_rounded, user.level!),
                if (user.position != StaffPosition.none)
                  _chip(Icons.badge_rounded, user.position.displayName),
              ],
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _chip(IconData icon, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.white.withValues(alpha: 0.65)),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: AppColors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

// ─── Quick Actions ────────────────────────────────────────────────────────────

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(this.icon, this.label, this.color, this.onTap);
}

class _QuickActionsRow extends StatelessWidget {
  final List<_QuickAction> actions;
  const _QuickActionsRow({required this.actions});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Quick Actions'),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: actions
              .map((a) => Expanded(child: _ActionCard(action: a, isDark: isDark)))
              .toList(),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final _QuickAction action;
  final bool isDark;
  const _ActionCard({required this.action, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: action.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: action.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(action.icon, color: action.color, size: 24),
            ),
            const SizedBox(height: 6),
            Text(
              action.label,
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Recent Announcements ─────────────────────────────────────────────────────

class _RecentAnnouncementsSection extends ConsumerWidget {
  final UserModel user;
  const _RecentAnnouncementsSection({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recent Notices',
          actionLabel: 'See all',
          onAction: () {},
        ),
        const SizedBox(height: 14),
        announcementsAsync.when(
          data: (list) {
            if (list.isEmpty) {
              return _EmptyState(
                icon: Icons.campaign_outlined,
                message: 'No announcements yet.',
              );
            }
            final preview = list.take(3).toList();
            return Column(
              children: preview
                  .map((a) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AnnouncementCard(announcement: a),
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
          error: (e, _) => Text('Error loading notices: $e'),
        ),
      ],
    ).animate(delay: 200.ms).fadeIn();
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36,
              color: isDark ? AppColors.textDarkSecondary : AppColors.textMuted),
          const SizedBox(height: 10),
          Text(
            message,
            style: GoogleFonts.outfit(
              color: isDark
                  ? AppColors.textDarkSecondary
                  : AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
