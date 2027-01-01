import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/announcement_model.dart';
import '../../models/user_model.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class CreateAnnouncementScreen extends ConsumerStatefulWidget {
  const CreateAnnouncementScreen({super.key});

  @override
  ConsumerState<CreateAnnouncementScreen> createState() =>
      _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState
    extends ConsumerState<CreateAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  String? _department;
  String _audience = 'all';
  String? _level;
  bool _initialized = false;

  final List<LocalAttachment> _attachments = [];

  static const _levels = ['100', '200', '300', '400', '500'];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _initFromUser(UserModel user) {
    if (_initialized) return;
    _initialized = true;
    if (user.isBusaPro) {
      // Global announcements only
      _department = null;
    } else if (user.isCoursePresident) {
      // Locked to their department, students only
      _department = user.department;
      _audience = 'students';
    } else if (!user.isAdmin) {
      _department = user.department;
    }
  }

  Future<void> _pickImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result == null) return;
    setState(() {
      for (final f in result.files) {
        if (f.path == null) continue;
        _attachments.add(LocalAttachment(
          path: f.path!,
          name: f.name,
          sizeBytes: f.size,
          type: LocalAttachment.inferType(f.extension ?? ''),
        ));
      }
    });
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt'],
      allowMultiple: true,
    );
    if (result == null) return;
    setState(() {
      for (final f in result.files) {
        if (f.path == null) continue;
        _attachments.add(LocalAttachment(
          path: f.path!,
          name: f.name,
          sizeBytes: f.size,
          type: LocalAttachment.inferType(f.extension ?? ''),
        ));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userAsync = ref.watch(currentUserProvider);
    final opState = ref.watch(announcementNotifierProvider);
    final user = userAsync.valueOrNull;

    if (user != null) _initFromUser(user);

    ref.listen(announcementNotifierProvider, (_, next) {
      if (next.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Announcement posted!'),
            backgroundColor: AppColors.success,
          ),
        );
        ref.read(announcementNotifierProvider.notifier).reset();
        context.pop();
      }
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage ?? 'Failed to post.'),
            backgroundColor: AppColors.error,
          ),
        );
        ref.read(announcementNotifierProvider.notifier).reset();
      }
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        title: Text('Post Announcement',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Department ─────────────────────────────────────────────────
              _label('Department', isDark),
              const SizedBox(height: 10),
              if (user?.isAdmin == true) ...[
                Row(children: [
                  _Chip(
                    label: 'Global',
                    icon: Icons.public_rounded,
                    selected: _department == null,
                    color: AppColors.accent,
                    onTap: () => setState(() => _department = null),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),
                  _Chip(
                    label: 'Departmental',
                    icon: Icons.account_balance_rounded,
                    selected: _department != null,
                    color: AppColors.info,
                    onTap: () => setState(() => _department ??= user?.department),
                    isDark: isDark,
                  ),
                ]),
              ] else if (user?.isBusaPro == true) ...[
                _LockedChip(
                  label: 'Global (University-wide)',
                  icon: Icons.public_rounded,
                  color: AppColors.accent,
                  isDark: isDark,
                ),
              ] else if (user?.isCoursePresident == true) ...[
                _LockedChip(
                  label: _formatDept(user?.department),
                  icon: Icons.account_balance_rounded,
                  color: AppColors.info,
                  isDark: isDark,
                ),
              ] else ...[
                _LockedChip(label: _formatDept(user?.department), isDark: isDark),
              ],
              const SizedBox(height: 24),

              // ── Audience ───────────────────────────────────────────────────
              _label('Audience', isDark),
              const SizedBox(height: 10),
              // Course President → students only (locked)
              if (user?.isCoursePresident == true) ...[
                _LockedChip(
                  label: 'Students only',
                  isDark: isDark,
                  icon: Icons.school_rounded,
                  color: AppColors.studentColor,
                ),
              ] else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip(
                      label: 'Everyone',
                      icon: Icons.groups_rounded,
                      selected: _audience == 'all',
                      color: AppColors.secondary,
                      onTap: () => setState(() { _audience = 'all'; _level = null; }),
                      isDark: isDark,
                    ),
                    _Chip(
                      label: 'Staff only',
                      icon: Icons.badge_rounded,
                      selected: _audience == 'staff',
                      color: AppColors.staffColor,
                      onTap: () => setState(() { _audience = 'staff'; _level = null; }),
                      isDark: isDark,
                    ),
                    _Chip(
                      label: 'Students',
                      icon: Icons.school_rounded,
                      selected: _audience == 'student',
                      color: AppColors.studentColor,
                      onTap: () => setState(() => _audience = 'student'),
                      isDark: isDark,
                    ),
                  ],
                ),

              // ── Level ──────────────────────────────────────────────────────
              if (_audience == 'student') ...[
                const SizedBox(height: 20),
                _label('Level', isDark),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip(
                      label: 'All levels',
                      icon: Icons.layers_rounded,
                      selected: _level == null,
                      color: AppColors.accent,
                      onTap: () => setState(() => _level = null),
                      isDark: isDark,
                    ),
                    ..._levels.map((l) => _Chip(
                          label: '${l}L',
                          icon: Icons.tag_rounded,
                          selected: _level == l,
                          color: AppColors.accent,
                          onTap: () => setState(() => _level = l),
                          isDark: isDark,
                        )),
                  ],
                ),
              ],
              const SizedBox(height: 24),

              // ── Title & Message ────────────────────────────────────────────
              AppTextField(
                controller: _titleCtrl,
                label: 'Title',
                hint: 'e.g. Exam Timetable Released',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Title is required.' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _messageCtrl,
                label: 'Message',
                hint: 'Type your announcement here…',
                maxLines: 6,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Message is required.' : null,
              ),
              const SizedBox(height: 24),

              // ── Attachments ────────────────────────────────────────────────
              _label('Attachments', isDark),
              const SizedBox(height: 10),
              Row(
                children: [
                  _AttachBtn(
                    icon: Icons.image_rounded,
                    label: 'Image',
                    onTap: _pickImages,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),
                  _AttachBtn(
                    icon: Icons.attach_file_rounded,
                    label: 'File',
                    onTap: _pickFiles,
                    isDark: isDark,
                  ),
                ],
              ),

              if (_attachments.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _attachments.asMap().entries.map((e) {
                    final a = e.value;
                    return _AttachmentChip(
                      attachment: a,
                      onRemove: () => setState(() => _attachments.removeAt(e.key)),
                      isDark: isDark,
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 32),

              AppButton(
                label: opState.isLoading
                    ? (_attachments.isNotEmpty ? 'Uploading…' : 'Posting…')
                    : 'Post Announcement',
                isLoading: opState.isLoading,
                onPressed: () => _submit(user),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text, bool isDark) => Text(
        text,
        style: GoogleFonts.outfit(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
        ),
      );

  String _formatDept(String? dept) {
    if (dept == null || dept.isEmpty) return 'No department';
    return dept
        .split('_')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  Future<void> _submit(UserModel? user) async {
    if (user == null) return;
    if (!_formKey.currentState!.validate()) return;

    await ref.read(announcementNotifierProvider.notifier).create(
          author: user,
          title: _titleCtrl.text,
          message: _messageCtrl.text,
          department: _department,
          targetRole: _audience == 'all' ? null : _audience,
          level: _audience == 'student' ? _level : null,
          attachments: List.of(_attachments),
        );
  }
}

// ─── Selectable chip ──────────────────────────────────────────────────────────

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? color
                : (isDark ? AppColors.darkBorder : const Color(0xFFD0D5DD)),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 15,
                color: selected
                    ? color
                    : (isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted)),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected
                    ? color
                    : (isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Locked department chip ───────────────────────────────────────────────────

class _LockedChip extends StatelessWidget {
  final String label;
  final bool isDark;
  final IconData icon;
  final Color color;

  const _LockedChip({
    required this.label,
    required this.isDark,
    this.icon = Icons.account_balance_rounded,
    this.color = AppColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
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
          const SizedBox(width: 6),
          Icon(Icons.lock_outline_rounded, size: 13, color: color),
        ],
      ),
    );
  }
}

// ─── Attach button ────────────────────────────────────────────────────────────

class _AttachBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  const _AttachBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isDark ? AppColors.darkBorder : const Color(0xFFD0D5DD)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16,
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// ─── Selected attachment chip ─────────────────────────────────────────────────

class _AttachmentChip extends StatelessWidget {
  final LocalAttachment attachment;
  final VoidCallback onRemove;
  final bool isDark;

  const _AttachmentChip({
    required this.attachment,
    required this.onRemove,
    required this.isDark,
  });

  IconData get _icon {
    switch (attachment.type) {
      case 'image':
        return Icons.image_rounded;
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'doc':
        return Icons.description_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 14, color: AppColors.info),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Text(
              attachment.name,
              style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.info),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            attachment.displaySize,
            style: GoogleFonts.outfit(
                fontSize: 11,
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textMuted),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded,
                size: 14, color: AppColors.error),
          ),
        ],
      ),
    );
  }
}
