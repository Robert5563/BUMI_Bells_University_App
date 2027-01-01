import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/announcement_model.dart';

class ChatInputBar extends StatefulWidget {
  final void Function(String text, {LocalAttachment? attachment}) onSend;
  final bool isSending;

  const ChatInputBar({
    super.key,
    required this.onSend,
    this.isSending = false,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _controller = TextEditingController();
  bool _hasText = false;
  LocalAttachment? _pending;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSend => (_hasText || _pending != null) && !widget.isSending;

  void _send() {
    if (!_canSend) return;
    final text = _controller.text.trim();
    widget.onSend(text, attachment: _pending);
    _controller.clear();
    setState(() => _pending = null);
  }

  Future<void> _showAttachmentPicker() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF5C6BC0),
                child: Icon(Icons.image_rounded, color: Colors.white, size: 20),
              ),
              title: Text('Image', style: GoogleFonts.outfit()),
              subtitle: Text('Send a photo', style: GoogleFonts.outfit(fontSize: 12)),
              onTap: () => Navigator.pop(context, 'image'),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF26A69A),
                child: Icon(Icons.insert_drive_file_rounded,
                    color: Colors.white, size: 20),
              ),
              title: Text('File', style: GoogleFonts.outfit()),
              subtitle: Text('Send a document', style: GoogleFonts.outfit(fontSize: 12)),
              onTap: () => Navigator.pop(context, 'file'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (choice == null || !mounted) return;

    FilePickerResult? result;
    if (choice == 'image') {
      result = await FilePicker.platform.pickFiles(type: FileType.image);
    } else {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'txt', 'xls', 'xlsx'],
      );
    }

    if (result == null || result.files.isEmpty || !mounted) return;
    final f = result.files.first;
    if (f.path == null) return;

    setState(() {
      _pending = LocalAttachment(
        path: f.path!,
        name: f.name,
        sizeBytes: f.size,
        type: LocalAttachment.inferType(f.extension ?? ''),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0),
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Pending attachment chip ────────────────────────────────
            if (_pending != null)
              Container(
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      _pending!.type == 'image'
                          ? Icons.image_rounded
                          : Icons.insert_drive_file_rounded,
                      size: 16,
                      color: AppColors.info,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _pending!.name,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.info,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _pending!.displaySize,
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => setState(() => _pending = null),
                      child: const Icon(Icons.close_rounded,
                          size: 16, color: AppColors.error),
                    ),
                  ],
                ),
              ),
            // ── Input row ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.add_circle_outline_rounded,
                      size: 22,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted,
                    ),
                    onPressed: _showAttachmentPicker,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 36, minHeight: 36),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLines: 4,
                      minLines: 1,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _send(),
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.textDarkPrimary
                            : AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Type a message…',
                        hintStyle: GoogleFonts.outfit(
                          fontSize: 14,
                          color: isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textMuted,
                        ),
                        filled: true,
                        fillColor: isDark
                            ? AppColors.darkCard
                            : const Color(0xFFF0F2F8),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _canSend
                          ? AppColors.accent
                          : AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: widget.isSending
                        ? const Padding(
                            padding: EdgeInsets.all(10),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : IconButton(
                            icon: const Icon(Icons.send_rounded,
                                color: AppColors.white, size: 20),
                            onPressed: _canSend ? _send : null,
                            padding: EdgeInsets.zero,
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
