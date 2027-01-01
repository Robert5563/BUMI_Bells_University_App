import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/announcement_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/resource_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class UploadResourceScreen extends ConsumerStatefulWidget {
  const UploadResourceScreen({super.key});

  @override
  ConsumerState<UploadResourceScreen> createState() =>
      _UploadResourceScreenState();
}

class _UploadResourceScreenState
    extends ConsumerState<UploadResourceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _category = AppStrings.catLectureNote;
  String? _level;
  LocalAttachment? _selectedFile;

  static const _levels = ['100', '200', '300', '400', '500'];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'pdf',
        'doc',
        'docx',
        'ppt',
        'pptx',
        'xls',
        'xlsx',
        'txt',
        'jpg',
        'jpeg',
        'png',
      ],
    );
    if (result == null || result.files.isEmpty) return;
    final f = result.files.first;
    if (f.path == null) return;
    setState(() {
      _selectedFile = LocalAttachment(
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
    final user = ref.watch(currentUserProvider).valueOrNull;
    final opState = ref.watch(resourceNotifierProvider);

    ref.listen(resourceNotifierProvider, (_, next) {
      if (next.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Resource uploaded!'),
          backgroundColor: AppColors.success,
        ));
        ref.read(resourceNotifierProvider.notifier).reset();
        context.pop();
      }
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.errorMessage ?? 'Upload failed.'),
          backgroundColor: AppColors.error,
        ));
        ref.read(resourceNotifierProvider.notifier).reset();
      }
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        title: Text('Upload Resource',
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
              AppTextField(
                controller: _titleCtrl,
                label: 'Title',
                hint: 'e.g. Intro to Data Structures — Week 4 Notes',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Title is required.' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _descCtrl,
                label: 'Description (optional)',
                hint: 'Brief description of this resource…',
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // ── Category ─────────────────────────────────────────────────
              _label('Category', isDark),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppStrings.resourceCategoryLabels.entries.map((e) {
                  final selected = _category == e.key;
                  return GestureDetector(
                    onTap: () => setState(() => _category = e.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.accent.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? AppColors.accent
                              : (isDark
                                  ? AppColors.darkBorder
                                  : const Color(0xFFD0D5DD)),
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        e.value,
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: selected
                              ? AppColors.accent
                              : (isDark
                                  ? AppColors.textDarkSecondary
                                  : AppColors.textMuted),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // ── Level (optional) ──────────────────────────────────────────
              _label('Level (optional)', isDark),
              const SizedBox(height: 4),
              Text(
                'Leave blank if relevant to all levels.',
                style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _LevelChip(
                    label: 'All',
                    selected: _level == null,
                    onTap: () => setState(() => _level = null),
                    isDark: isDark,
                  ),
                  ..._levels.map((l) => _LevelChip(
                        label: '${l}L',
                        selected: _level == l,
                        onTap: () => setState(() => _level = l),
                        isDark: isDark,
                      )),
                ],
              ),
              const SizedBox(height: 24),

              // ── File ──────────────────────────────────────────────────────
              _label('File', isDark),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickFile,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedFile != null
                          ? AppColors.accent
                          : (isDark
                              ? AppColors.darkBorder
                              : const Color(0xFFD0D5DD)),
                      width: _selectedFile != null ? 1.5 : 1,
                    ),
                  ),
                  child: _selectedFile == null
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.upload_file_rounded,
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.textMuted),
                            const SizedBox(width: 10),
                            Text(
                              'Tap to select a file',
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                color: AppColors.success, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedFile!.name,
                                    style: GoogleFonts.outfit(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.textDarkPrimary
                                          : AppColors.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    _selectedFile!.displaySize,
                                    style: GoogleFonts.outfit(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppColors.textDarkSecondary
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  size: 18, color: AppColors.error),
                              onPressed: () =>
                                  setState(() => _selectedFile = null),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 32),
              AppButton(
                label: opState.isLoading ? 'Uploading…' : 'Upload Resource',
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

  Future<void> _submit(dynamic user) async {
    if (user == null) return;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please select a file to upload.'),
        backgroundColor: AppColors.error,
      ));
      return;
    }

    await ref.read(resourceNotifierProvider.notifier).upload(
          uploader: user,
          title: _titleCtrl.text,
          description: _descCtrl.text,
          category: _category,
          level: _level,
          file: _selectedFile!,
        );
  }
}

// ─── Level chip ───────────────────────────────────────────────────────────────

class _LevelChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool isDark;

  const _LevelChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.accent
                : (isDark
                    ? AppColors.darkBorder
                    : const Color(0xFFD0D5DD)),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected
                ? AppColors.accent
                : (isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textMuted),
          ),
        ),
      ),
    );
  }
}
