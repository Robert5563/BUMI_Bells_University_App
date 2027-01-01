import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../models/message_model.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final VoidCallback? onPin;
  final VoidCallback? onUnpin;
  final VoidCallback? onDelete;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onPin,
    this.onUnpin,
    this.onDelete,
  });

  bool get _hasActions => onPin != null || onUnpin != null || onDelete != null;

  void _showActions(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : const Color(0xFFCDD5DF),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (onPin != null)
              _ActionItem(
                icon: Icons.push_pin_rounded,
                label: 'Pin message',
                color: AppColors.accent,
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  onPin!();
                },
              ),
            if (onUnpin != null)
              _ActionItem(
                icon: Icons.push_pin_outlined,
                label: 'Unpin message',
                color: AppColors.textMuted,
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  onUnpin!();
                },
              ),
            if (onDelete != null)
              _ActionItem(
                icon: Icons.delete_outline_rounded,
                label: 'Delete message',
                color: AppColors.error,
                isDark: isDark,
                onTap: () {
                  Navigator.pop(context);
                  onDelete!();
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (message.deleted) return _deletedBubble(isDark);

    final bubble = Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) _avatar(isDark),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMe)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 3),
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: message.senderName,
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.textDarkPrimary
                                  : AppColors.textPrimary,
                            ),
                          ),
                          TextSpan(
                            text: '  ${message.senderRole}',
                            style: GoogleFonts.outfit(
                              fontSize: 10,
                              color: AppColors.accent,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (message.pinned)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.push_pin_rounded,
                            size: 11, color: AppColors.accent),
                        const SizedBox(width: 3),
                        Text('Pinned',
                            style: GoogleFonts.outfit(
                                fontSize: 10, color: AppColors.accent)),
                      ],
                    ),
                  ),
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.72,
                  ),
                  decoration: BoxDecoration(
                    color: isMe
                        ? AppColors.primary
                        : (isDark
                            ? AppColors.darkCard
                            : const Color(0xFFF0F2F8)),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isMe ? 16 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 16),
                    ),
                    border: isMe
                        ? null
                        : Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : const Color(0xFFE2E8F0),
                          ),
                  ),
                  child: _bubbleContent(isDark),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 3, left: 4, right: 4),
                  child: Text(
                    DateFormat('h:mm a').format(message.timestamp),
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isMe) const SizedBox(width: 8),
        ],
      ),
    );

    if (!_hasActions) return bubble;
    return GestureDetector(
      onLongPress: () => _showActions(context, isDark),
      child: bubble,
    );
  }

  Widget _bubbleContent(bool isDark) {
    if (message.isImage && message.attachmentUrl != null) {
      return _imageBubble(isDark);
    }
    if (message.isFile && message.attachmentUrl != null) {
      return _fileBubble(isDark);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Text(
        message.message,
        style: GoogleFonts.outfit(
          fontSize: 14,
          height: 1.45,
          color: isMe ? AppColors.white : (isDark ? AppColors.textDarkPrimary : AppColors.textPrimary),
        ),
      ),
    );
  }

  Widget _imageBubble(bool isDark) {
    return GestureDetector(
      onTap: () => _openUrl(message.attachmentUrl!),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isMe ? 16 : 4),
          bottomRight: Radius.circular(isMe ? 4 : 16),
        ),
        child: CachedNetworkImage(
          imageUrl: message.attachmentUrl!,
          width: 220,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            width: 220,
            height: 160,
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4),
            child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          errorWidget: (_, __, ___) => Container(
            width: 220,
            height: 80,
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4),
            child: const Icon(Icons.broken_image_rounded,
                color: AppColors.textMuted),
          ),
        ),
      ),
    );
  }

  Widget _fileBubble(bool isDark) {
    return GestureDetector(
      onTap: () => _openUrl(message.attachmentUrl!),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.insert_drive_file_rounded,
              size: 22,
              color: isMe ? AppColors.white.withValues(alpha: 0.9) : AppColors.info,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.attachmentName ?? message.message,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isMe
                          ? AppColors.white
                          : (isDark
                              ? AppColors.textDarkPrimary
                              : AppColors.textPrimary),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Tap to download',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: isMe
                          ? AppColors.white.withValues(alpha: 0.7)
                          : (isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.download_rounded,
              size: 18,
              color: isMe
                  ? AppColors.white.withValues(alpha: 0.8)
                  : AppColors.info,
            ),
          ],
        ),
      ),
    );
  }

  Widget _deletedBubble(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : const Color(0xFFF0F2F8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.block_rounded,
                    size: 14,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted),
                const SizedBox(width: 6),
                Text(
                  'Message deleted',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(bool isDark) {
    final initial = message.senderName.isNotEmpty
        ? message.senderName[0].toUpperCase()
        : '?';
    return CircleAvatar(
      radius: 16,
      backgroundColor: AppColors.primaryLight,
      child: Text(
        initial,
        style: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.accent,
        ),
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

// ─── Bottom-sheet action item ─────────────────────────────────────────────────

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(
        label,
        style: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    );
  }
}
