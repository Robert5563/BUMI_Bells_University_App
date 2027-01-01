import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/resource_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/resource_provider.dart';

class ResourceHubScreen extends ConsumerWidget {
  const ResourceHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider).valueOrNull;
    final resourcesAsync = ref.watch(resourcesProvider);
    final selectedCategory = ref.watch(resourceCategoryFilterProvider);
    final canUpload =
        user != null && (user.isStaff || user.isSecretary || user.isAdmin);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        title: Text('Resource Hub',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
      ),
      floatingActionButton: canUpload
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/resources/upload'),
              backgroundColor: AppColors.accent,
              icon: const Icon(Icons.upload_rounded, color: Colors.white),
              label: Text('Upload',
                  style: GoogleFonts.outfit(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            )
          : null,
      body: Column(
        children: [
          // ── Category filter ──────────────────────────────────────────────
          _CategoryBar(
            selected: selectedCategory,
            onSelect: (cat) => ref
                .read(resourceCategoryFilterProvider.notifier)
                .state = cat,
            isDark: isDark,
          ),
          // ── List ─────────────────────────────────────────────────────────
          Expanded(
            child: resourcesAsync.when(
              data: (resources) {
                if (resources.isEmpty) {
                  return _EmptyResources(isDark: isDark);
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  itemCount: resources.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final r = resources[i];
                    return ResourceTile(
                      resource: r,
                      canDelete: user?.isAdmin == true ||
                          user?.uid == r.uploadedBy,
                      onDelete: () => _confirmDelete(context, ref, r.id),
                    ).animate(delay: (i * 50).ms).fadeIn().slideY(
                        begin: 0.08, end: 0);
                  },
                );
              },
              loading: () => const Center(
                  child:
                      CircularProgressIndicator(color: AppColors.accent)),
              error: (e, _) => Center(
                  child: Text('Error: $e',
                      style: const TextStyle(color: AppColors.error))),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Resource',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content:
            Text('Remove this resource?', style: GoogleFonts.outfit()),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(resourceNotifierProvider.notifier).delete(id);
    }
  }
}

// ─── Category filter bar ──────────────────────────────────────────────────────

class _CategoryBar extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelect;
  final bool isDark;

  const _CategoryBar({
    required this.selected,
    required this.onSelect,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final categories = [
      (null, 'All', Icons.grid_view_rounded),
      ...AppStrings.resourceCategoryLabels.entries.map(
        (e) => (e.key as String?, e.value, _iconForCat(e.key)),
      ),
    ];

    return Container(
      color: isDark ? AppColors.darkSurface : AppColors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: categories.map((cat) {
            final isSelected = selected == cat.$1;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => onSelect(cat.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.accent
                        : (isDark
                            ? AppColors.darkCard
                            : const Color(0xFFF3F4F6)),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(cat.$3,
                          size: 14,
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                  ? AppColors.textDarkSecondary
                                  : AppColors.textMuted)),
                      const SizedBox(width: 6),
                      Text(
                        cat.$2,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                  ? AppColors.textDarkSecondary
                                  : AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  IconData _iconForCat(String key) {
    switch (key) {
      case 'lecture_note':
        return Icons.menu_book_rounded;
      case 'assignment':
        return Icons.assignment_rounded;
      case 'past_question':
        return Icons.quiz_rounded;
      case 'memo':
        return Icons.sticky_note_2_rounded;
      case 'timetable':
        return Icons.calendar_month_rounded;
      case 'circular':
        return Icons.article_rounded;
      default:
        return Icons.folder_rounded;
    }
  }
}

// ─── Resource tile ────────────────────────────────────────────────────────────

class ResourceTile extends StatelessWidget {
  final ResourceModel resource;
  final bool canDelete;
  final VoidCallback? onDelete;

  const ResourceTile({
    super.key,
    required this.resource,
    this.canDelete = false,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = _colorForType(resource.fileType);
    final icon = _iconForType(resource.fileType);
    final catLabel =
        AppStrings.resourceCategoryLabels[resource.category] ?? 'Resource';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.title,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  catLabel,
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    color: AppColors.accent,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (resource.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    resource.description,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      resource.displaySize,
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('·',
                        style: TextStyle(
                            color: isDark
                                ? AppColors.textDarkSecondary
                                : AppColors.textMuted)),
                    const SizedBox(width: 6),
                    Text(
                      resource.uploadedBy,
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textMuted,
                      ),
                    ),
                    if (resource.downloadCount > 0) ...[
                      const SizedBox(width: 6),
                      Text('·',
                          style: TextStyle(
                              color: isDark
                                  ? AppColors.textDarkSecondary
                                  : AppColors.textMuted)),
                      const SizedBox(width: 6),
                      Icon(Icons.download_rounded,
                          size: 11,
                          color: isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textMuted),
                      const SizedBox(width: 2),
                      Text(
                        '${resource.downloadCount}',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              IconButton(
                onPressed: () => _download(resource.fileUrl),
                icon: const Icon(Icons.download_rounded),
                color: AppColors.accent,
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              if (canDelete && onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: AppColors.error,
                  iconSize: 18,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'pdf':
        return Colors.redAccent;
      case 'docx':
      case 'doc':
        return Colors.blueAccent;
      case 'ppt':
        return Colors.orangeAccent;
      case 'image':
        return Colors.teal;
      default:
        return AppColors.info;
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'docx':
      case 'doc':
        return Icons.description_rounded;
      case 'ppt':
        return Icons.slideshow_rounded;
      case 'image':
        return Icons.image_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Future<void> _download(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyResources extends StatelessWidget {
  final bool isDark;
  const _EmptyResources({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.folder_open_rounded,
            size: 56,
            color: isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'No resources yet',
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
            'Staff can upload lecture notes, past questions, and more.',
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
