import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/announcement_card.dart';

class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final announcementsAsync = ref.watch(announcementsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final canCreate = userAsync.valueOrNull?.isAdmin == true ||
        userAsync.valueOrNull?.isSecretary == true;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        title: Text(
          'Announcements',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
        ),
        backgroundColor:
            isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        actions: [
          if (canCreate)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () => context.push('/announcements/create'),
                icon: const Icon(Icons.add_rounded,
                    size: 18, color: AppColors.accent),
                label: Text(
                  'Post',
                  style: GoogleFonts.outfit(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: announcementsAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return _EmptyAnnouncements();
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final a = list[i];
              final isAdmin = userAsync.valueOrNull?.isAdmin == true;
              return AnnouncementCard(
                announcement: a,
                canDelete: isAdmin,
                onDelete: isAdmin
                    ? () => _confirmDelete(context, ref, a.id)
                    : null,
              ).animate(delay: (i * 60).ms).fadeIn().slideY(begin: 0.1, end: 0);
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (e, _) => Center(
          child: Text('Error: $e',
              style: const TextStyle(color: AppColors.error)),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Announcement',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content: Text('This action cannot be undone.',
            style: GoogleFonts.outfit()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.outfit()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(announcementNotifierProvider.notifier).delete(id);
            },
            child: Text('Delete',
                style: GoogleFonts.outfit(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _EmptyAnnouncements extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.campaign_outlined,
            size: 56,
            color:
                isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'No announcements yet',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textDarkSecondary
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Check back later for updates.',
            style: GoogleFonts.outfit(
              fontSize: 13,
              color:
                  isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
