import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/announcement_model.dart';
import '../../models/group_model.dart';
import '../../models/message_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/chat/chat_input_bar.dart';
import '../../widgets/chat/message_bubble.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String groupId;
  final String groupName;
  final GroupModel? group;

  const ChatScreen({
    super.key,
    required this.groupId,
    required this.groupName,
    this.group,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scrollController = ScrollController();
  bool _pinBannerDismissed = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _scrollToIndex(int index, int total) {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final target = total <= 1 ? 0.0 : (index / (total - 1)) * max;
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    // Capture navigator before any async gap.
    final nav = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Group',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content: Text(
          'This will permanently delete the group and all its messages. This cannot be undone.',
          style: GoogleFonts.outfit(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.outfit()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete',
                style: GoogleFonts.outfit(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(groupRepositoryProvider).deleteGroup(widget.groupId);
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    final messagesAsync = ref.watch(messagesProvider(widget.groupId));
    final chatState = ref.watch(chatNotifierProvider);
    // Always fetch the live group from Firestore so chatMode is never stale.
    final liveGroup = ref.watch(liveGroupProvider(widget.groupId)).valueOrNull
        ?? widget.group;

    final canPost = liveGroup == null ||
        (currentUser != null && liveGroup.canUserPost(currentUser));

    final canPin = currentUser?.isAdmin == true ||
        currentUser?.hasLeadershipAccess == true;
    final isAdmin = currentUser?.isAdmin == true;

    ref.listen(messagesProvider(widget.groupId), (_, __) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor:
                  _groupColor(liveGroup?.type).withValues(alpha: 0.15),
              child: Icon(
                _groupIcon(liveGroup?.type),
                size: 18,
                color: _groupColor(liveGroup?.type),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    liveGroup?.name ?? widget.groupName,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    liveGroup?.isReadOnly == true
                        ? (liveGroup?.type == GroupType.broadcast
                            ? 'Broadcast Channel'
                            : 'Read-only Group')
                        : 'Group Chat',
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
          ],
        ),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              tooltip: 'Delete group',
              onPressed: () => _confirmDelete(context),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return _EmptyChat(isDark: isDark);
                }

                // Find latest pinned message for the banner
                final pinnedIndex = messages.lastIndexWhere((m) => m.pinned && !m.deleted);
                final pinnedMsg = pinnedIndex >= 0 ? messages[pinnedIndex] : null;

                return Column(
                  children: [
                    if (pinnedMsg != null && !_pinBannerDismissed)
                      _PinnedMessageBanner(
                        message: pinnedMsg,
                        isDark: isDark,
                        onTap: () => _scrollToIndex(pinnedIndex, messages.length),
                        onDismiss: () => setState(() => _pinBannerDismissed = true),
                      ),
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        itemCount: messages.length,
                        itemBuilder: (context, i) {
                          final msg = messages[i];
                          final isMe = msg.senderUid == currentUser?.uid;
                          final canDelete = isMe || (currentUser?.isAdmin == true);
                          return MessageBubble(
                            message: msg,
                            isMe: isMe,
                            onPin: (canPin && !msg.pinned && !msg.deleted)
                                ? () => ref.read(chatNotifierProvider.notifier)
                                    .pinMessage(widget.groupId, msg.id, true)
                                : null,
                            onUnpin: (canPin && msg.pinned)
                                ? () => ref.read(chatNotifierProvider.notifier)
                                    .pinMessage(widget.groupId, msg.id, false)
                                : null,
                            onDelete: (canDelete && !msg.deleted)
                                ? () => ref.read(chatNotifierProvider.notifier)
                                    .deleteMessage(widget.groupId, msg.id)
                                : null,
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              ),
              error: (e, _) => Center(
                child: Text('Error loading messages: $e'),
              ),
            ),
          ),
          if (canPost)
            ChatInputBar(
              isSending: chatState.isSending,
              onSend: (text, {LocalAttachment? attachment}) =>
                  ref.read(chatNotifierProvider.notifier).sendMessage(
                        widget.groupId,
                        text,
                        attachment: attachment,
                      ),
            )
          else
            _ReadOnlyBanner(isDark: isDark),
        ],
      ),
    );
  }

  Color _groupColor(GroupType? type) {
    switch (type) {
      case GroupType.student:
        return AppColors.studentColor;
      case GroupType.staff:
        return AppColors.staffColor;
      case GroupType.leadership:
        return AppColors.hodColor;
      case GroupType.broadcast:
        return const Color(0xFFF59E0B);
      default:
        return AppColors.accent;
    }
  }

  IconData _groupIcon(GroupType? type) {
    switch (type) {
      case GroupType.student:
        return Icons.school_rounded;
      case GroupType.staff:
        return Icons.people_rounded;
      case GroupType.leadership:
        return Icons.workspace_premium_rounded;
      case GroupType.broadcast:
        return Icons.campaign_rounded;
      default:
        return Icons.forum_rounded;
    }
  }
}

// ─── Read-only banner ─────────────────────────────────────────────────────────

class _ReadOnlyBanner extends StatelessWidget {
  final bool isDark;
  const _ReadOnlyBanner({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.volume_up_rounded,
              size: 15,
              color:
                  isDark ? AppColors.textDarkSecondary : AppColors.textMuted),
          const SizedBox(width: 8),
          Text(
            'You can only read messages in this channel.',
            style: GoogleFonts.outfit(
              fontSize: 12,
              color:
                  isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Pinned message banner ────────────────────────────────────────────────────

class _PinnedMessageBanner extends StatelessWidget {
  final MessageModel message;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _PinnedMessageBanner({
    required this.message,
    required this.isDark,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          border: Border(
            bottom: BorderSide(
              color: AppColors.accent.withValues(alpha: 0.25),
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.push_pin_rounded,
                size: 14, color: AppColors.accent),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pinned message',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                  Text(
                    message.isText
                        ? message.message
                        : (message.attachmentName ?? 'Attachment'),
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.close_rounded,
                  size: 16,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textMuted),
              onPressed: onDismiss,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyChat extends StatelessWidget {
  final bool isDark;
  const _EmptyChat({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: 52,
            color: isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
          ),
          const SizedBox(height: 14),
          Text(
            'No messages yet',
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textDarkSecondary
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Be the first to say something!',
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
