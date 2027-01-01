import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../models/announcement_model.dart';

class AnnouncementCard extends StatelessWidget {
  final AnnouncementModel announcement;
  final bool canDelete;
  final VoidCallback? onDelete;

  const AnnouncementCard({
    super.key,
    required this.announcement,
    this.canDelete = false,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isGlobal = announcement.isGlobal;
    final images = announcement.attachments.where((a) => a.isImage).toList();
    final files = announcement.attachments.where((a) => !a.isImage).toList();

    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ──────────────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (isGlobal ? AppColors.accent : AppColors.info)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isGlobal ? 'Global' : (announcement.department ?? 'Dept'),
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isGlobal ? AppColors.accent : AppColors.info,
                  ),
                ),
              ),
              if (announcement.targetRole != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    announcement.targetRole == 'staff' ? 'Staff' : 'Students',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                timeago.format(announcement.timestamp),
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textMuted,
                ),
              ),
              if (canDelete && onDelete != null) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.error.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // ── Title & message ──────────────────────────────────────────────
          Text(
            announcement.title,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            announcement.message,
            style: GoogleFonts.outfit(
              fontSize: 13,
              height: 1.5,
              color: isDark
                  ? AppColors.textDarkSecondary
                  : AppColors.textSecondary,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),

          // ── Image attachments ────────────────────────────────────────────
          if (images.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final img = images[i];
                  return GestureDetector(
                    onTap: () => _openUrl(img.url),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: img.url,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          width: 100,
                          height: 100,
                          color: isDark
                              ? AppColors.darkBorder
                              : const Color(0xFFE8EDF4),
                          child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          width: 100,
                          height: 100,
                          color: isDark
                              ? AppColors.darkBorder
                              : const Color(0xFFE8EDF4),
                          child: const Icon(Icons.broken_image_rounded,
                              color: AppColors.textMuted),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          // ── File attachments ─────────────────────────────────────────────
          if (files.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...files.map((f) => _FileTile(file: f, isDark: isDark)),
          ],

          // ── Footer ───────────────────────────────────────────────────────
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 13,
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                '${announcement.createdBy} · ${_capitalize(announcement.createdByRole)}',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textMuted,
                ),
              ),
              if (announcement.attachments.isNotEmpty) ...[
                const Spacer(),
                Icon(Icons.attach_file_rounded,
                    size: 13,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted),
                const SizedBox(width: 2),
                Text(
                  '${announcement.attachments.length}',
                  style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

// ─── File tile ────────────────────────────────────────────────────────────────

class _FileTile extends StatelessWidget {
  final AnnouncementAttachment file;
  final bool isDark;

  const _FileTile({required this.file, required this.isDark});

  IconData get _icon {
    switch (file.type) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'doc':
        return Icons.description_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color get _color {
    switch (file.type) {
      case 'pdf':
        return Colors.redAccent;
      case 'doc':
        return Colors.blueAccent;
      default:
        return AppColors.info;
    }
  }

  String get _displaySize {
    final b = file.sizeBytes;
    if (b < 1024) return '${b}B';
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(1)}KB';
    return '${(b / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  Future<void> _download() async {
    final uri = Uri.parse(file.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _download,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Icon(_icon, size: 18, color: _color),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    _displaySize,
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.download_rounded, size: 16, color: _color),
          ],
        ),
      ),
    );
  }
}
