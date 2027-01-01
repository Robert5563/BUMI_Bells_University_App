import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    final isAdmin = currentUser?.canCreateEvents == true;
    final eventsAsync = ref.watch(upcomingEventsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        title: Text('Upcoming Events',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/events/create'),
              backgroundColor: AppColors.accent,
              icon: const Icon(Icons.add_rounded, color: AppColors.white),
              label: Text('Add Event',
                  style: GoogleFonts.outfit(
                      color: AppColors.white, fontWeight: FontWeight.w600)),
            )
          : null,
      body: eventsAsync.when(
        data: (events) {
          if (events.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_busy_rounded,
                      size: 56,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted),
                  const SizedBox(height: 14),
                  Text('No upcoming events',
                      style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Text(
                    isAdmin
                        ? 'Tap + to add an event.'
                        : 'Check back later for updates.',
                    style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textMuted),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(
                16, 16, 16, isAdmin ? 96 : 24),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _EventCard(
              event: events[i],
              isAdmin: isAdmin,
              isDark: isDark,
              onDelete: isAdmin
                  ? () => ref
                      .read(eventNotifierProvider.notifier)
                      .deleteEvent(events[i].id)
                  : null,
            ),
          );
        },
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

// ─── Event Card ───────────────────────────────────────────────────────────────

class _EventCard extends StatelessWidget {
  final EventModel event;
  final bool isAdmin;
  final bool isDark;
  final VoidCallback? onDelete;

  const _EventCard({
    required this.event,
    required this.isAdmin,
    required this.isDark,
    this.onDelete,
  });

  Color get _categoryColor {
    switch (event.category) {
      case 'academic':
        return AppColors.accent;
      case 'ceremony':
        return AppColors.hodColor;
      case 'sports':
        return AppColors.success;
      case 'social':
        return AppColors.secondary;
      default:
        return AppColors.info;
    }
  }

  IconData get _categoryIcon {
    switch (event.category) {
      case 'academic':
        return Icons.school_rounded;
      case 'ceremony':
        return Icons.workspace_premium_rounded;
      case 'sports':
        return Icons.sports_rounded;
      case 'social':
        return Icons.people_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor;
    final isToday = event.isToday;
    final dateStr = DateFormat('EEE, MMM d • h:mm a').format(event.eventDate);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isToday
              ? color
              : (isDark ? AppColors.darkBorder : const Color(0xFFE8EDF5)),
          width: isToday ? 1.5 : 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date badge
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    DateFormat('MMM').format(event.eventDate).toUpperCase(),
                    style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: color,
                        letterSpacing: 1),
                  ),
                  Text(
                    DateFormat('d').format(event.eventDate),
                    style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: color,
                        height: 1.1),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (isToday)
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('TODAY',
                              style: GoogleFonts.outfit(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.8)),
                        ),
                      Flexible(
                        child: Text(
                          event.title,
                          style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.textDarkPrimary
                                  : AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.description,
                    style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded,
                          size: 12,
                          color: isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textMuted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(dateStr,
                            style: GoogleFonts.outfit(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.textMuted)),
                      ),
                    ],
                  ),
                  if (event.location != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded,
                            size: 12,
                            color: isDark
                                ? AppColors.textDarkSecondary
                                : AppColors.textMuted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(event.location!,
                              style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.textDarkSecondary
                                      : AppColors.textMuted),
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(_categoryIcon, size: 12, color: color),
                      const SizedBox(width: 4),
                      Text(
                        event.category[0].toUpperCase() +
                            event.category.substring(1),
                        style: GoogleFonts.outfit(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: color),
                      ),
                      if (event.departments.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text('•',
                            style: GoogleFonts.outfit(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.textMuted)),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            event.departments.length == 1
                                ? event.departments.first
                                : '${event.departments.length} departments',
                            style: GoogleFonts.outfit(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.textMuted),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 18, color: AppColors.error),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),
      ),
    );
  }
}
