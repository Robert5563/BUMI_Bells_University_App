import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/group_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  GroupType _type = GroupType.student;
  String? _department;
  String? _level;
  String _chatMode = 'interactive';
  final Set<String> _allowedRoles = {};
  bool _isLoading = false;

  static const _postableRoles = [
    ('admin', 'Admin'),
    ('dean', 'Dean'),
    ('hod', 'HOD'),
    ('secretary', 'Secretary'),
    ('lecturer', 'Lecturer'),
    ('student', 'Student'),
  ];

  bool _courseRepLocked = false; // true when a Course Rep is creating

  bool get _needsDepartment =>
      _type == GroupType.student || _type == GroupType.staff;

  bool get _needsLevel => _type == GroupType.student;

  // For broadcast, 'all' is a valid department option
  bool get _allowAllDept =>
      _type == GroupType.broadcast || _type == GroupType.leadership;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider).valueOrNull;
      if (user != null && user.isCourseRep) {
        setState(() {
          _courseRepLocked = true;
          _type = GroupType.student;
          _department = user.department;
          _level = user.level;
        });
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider).valueOrNull;

    // Guard: only admin and course reps can create groups
    if (user != null && !user.canCreateGroups) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
        appBar: AppBar(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline_rounded,
                  size: 48, color: AppColors.textMuted),
              const SizedBox(height: 12),
              Text('Access denied',
                  style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.textPrimary)),
              const SizedBox(height: 6),
              Text('Only admins and Course Reps can create groups.',
                  style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        title: Text('Create Group',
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
              // ── Group name ───────────────────────────────────────────────
              AppTextField(
                controller: _nameCtrl,
                label: 'Group Name',
                hint: 'e.g. CS 300L Study Group',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required.' : null,
              ),
              const SizedBox(height: 24),

              // ── Group type ───────────────────────────────────────────────
              _label('Group Type', isDark),
              const SizedBox(height: 10),
              if (_courseRepLocked) ...[
                _LockedField(
                  label: 'Student Group',
                  icon: Icons.school_rounded,
                  isDark: isDark,
                ),
              ] else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: GroupType.values.map((t) {
                    return _TypeChip(
                      type: t,
                      selected: _type == t,
                      onTap: () => setState(() {
                        _type = t;
                        _department = null;
                        _level = null;
                      }),
                      isDark: isDark,
                    );
                  }).toList(),
                ),
              const SizedBox(height: 24),

              // ── Chat Mode ────────────────────────────────────────────────
              _label('Chat Mode', isDark),
              const SizedBox(height: 4),
              Text(
                _chatMode == 'read_only'
                    ? 'Only selected roles can send messages.'
                    : 'Everyone in the group can send messages.',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _ModeChip(
                    label: 'Interactive',
                    icon: Icons.forum_rounded,
                    selected: _chatMode == 'interactive',
                    color: AppColors.success,
                    onTap: () => setState(() {
                      _chatMode = 'interactive';
                      _allowedRoles.clear();
                    }),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),
                  _ModeChip(
                    label: 'Read-only',
                    icon: Icons.lock_outline_rounded,
                    selected: _chatMode == 'read_only',
                    color: const Color(0xFFF59E0B),
                    onTap: () => setState(() => _chatMode = 'read_only'),
                    isDark: isDark,
                  ),
                ],
              ),

              if (_chatMode == 'read_only') ...[
                const SizedBox(height: 16),
                _label('Who can post?', isDark),
                const SizedBox(height: 4),
                Text(
                  'Everyone else can only read.',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _postableRoles.map((r) {
                    final isSelected = _allowedRoles.contains(r.$1);
                    return FilterChip(
                      label: Text(r.$2,
                          style: GoogleFonts.outfit(
                              fontSize: 12,
                              color: Colors.black87)),
                      selected: isSelected,
                      onSelected: (_) => setState(() {
                        if (isSelected) {
                          _allowedRoles.remove(r.$1);
                        } else {
                          _allowedRoles.add(r.$1);
                        }
                      }),
                      selectedColor:
                          AppColors.accent.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.accent,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.accent
                            : (isDark
                                ? AppColors.darkBorder
                                : const Color(0xFFD0D5DD)),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 24),

              // ── Department ───────────────────────────────────────────────
              _label(
                _needsDepartment
                    ? 'Department *'
                    : 'Department (optional)',
                isDark,
              ),
              const SizedBox(height: 8),
              if (_courseRepLocked && _department != null) ...[
                _LockedField(
                  label: _department!,
                  icon: Icons.account_balance_rounded,
                  isDark: isDark,
                ),
                const SizedBox(height: 20),
              ] else
              DropdownButtonFormField<String>(
                value: _department,
                decoration: InputDecoration(
                  hintText: _allowAllDept
                      ? 'Select department or All'
                      : 'Select department',
                  hintStyle: GoogleFonts.outfit(
                      fontSize: 14,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted),
                  filled: true,
                  fillColor: isDark ? AppColors.darkCard : AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : const Color(0xFFD0D5DD)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : const Color(0xFFD0D5DD)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.accent, width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.error),
                  ),
                ),
                dropdownColor:
                    isDark ? AppColors.darkSurface : AppColors.white,
                style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.textPrimary),
                validator: _needsDepartment
                    ? (v) => v == null ? 'Please select a department.' : null
                    : null,
                onChanged: (v) => setState(() => _department = v),
                items: [
                  if (_allowAllDept)
                    DropdownMenuItem(
                      value: 'all',
                      child: Text('All Departments',
                          style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent)),
                    ),
                  ...AppStrings.departmentLabels.entries.map(
                    (e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value,
                          style: GoogleFonts.outfit(fontSize: 14)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Level (student only, required) ───────────────────────────
              if (_needsLevel) ...[
                _label('Level *', isDark),
                const SizedBox(height: 8),
                if (_courseRepLocked && _level != null) ...[
                  _LockedField(
                    label: _level!,
                    icon: Icons.tag_rounded,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 24),
                ] else
                FormField<String>(
                  initialValue: _level,
                  validator: (v) =>
                      v == null ? 'Please select a level.' : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppStrings.studentLevels.map((lvl) {
                          final selected = _level == lvl;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _level = lvl);
                              field.didChange(lvl);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 9),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.studentColor
                                        .withValues(alpha: 0.12)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.studentColor
                                      : (isDark
                                          ? AppColors.darkBorder
                                          : const Color(0xFFD0D5DD)),
                                  width: selected ? 1.5 : 1,
                                ),
                              ),
                              child: Text(
                                lvl,
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                  color: selected
                                      ? AppColors.studentColor
                                      : (isDark
                                          ? AppColors.textDarkSecondary
                                          : AppColors.textMuted),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            field.errorText!,
                            style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: AppColors.error),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              const SizedBox(height: 32),
              AppButton(
                label: 'Create Group',
                isLoading: _isLoading,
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
    if (_chatMode == 'read_only' && _allowedRoles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Select at least one role that can post in read-only mode.'),
        backgroundColor: AppColors.error,
      ));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final group = GroupModel(
        id: '',
        name: _nameCtrl.text.trim(),
        department: _department ?? 'all',
        level: _level,
        type: _type,
        chatMode: _chatMode,
        allowedRolesToPost: _allowedRoles.toList(),
        createdBy: user.name as String,
        createdAt: DateTime.now(),
      );
      await ref.read(groupRepositoryProvider).createGroup(group);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Group created!'),
          backgroundColor: AppColors.success,
        ));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.error,
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

// ─── Type chip ────────────────────────────────────────────────────────────────

class _TypeChip extends StatelessWidget {
  final GroupType type;
  final bool selected;
  final VoidCallback onTap;
  final bool isDark;

  const _TypeChip({
    required this.type,
    required this.selected,
    required this.onTap,
    required this.isDark,
  });

  String get _label {
    switch (type) {
      case GroupType.student:
        return 'Student';
      case GroupType.staff:
        return 'Staff';
      case GroupType.leadership:
        return 'Leadership';
      case GroupType.broadcast:
        return 'Broadcast';
    }
  }

  IconData get _icon {
    switch (type) {
      case GroupType.student:
        return Icons.school_rounded;
      case GroupType.staff:
        return Icons.people_rounded;
      case GroupType.leadership:
        return Icons.workspace_premium_rounded;
      case GroupType.broadcast:
        return Icons.campaign_rounded;
    }
  }

  Color get _color {
    switch (type) {
      case GroupType.student:
        return AppColors.studentColor;
      case GroupType.staff:
        return AppColors.staffColor;
      case GroupType.leadership:
        return AppColors.hodColor;
      case GroupType.broadcast:
        return const Color(0xFFF59E0B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _color;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color:
              selected ? c.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? c
                : (isDark
                    ? AppColors.darkBorder
                    : const Color(0xFFD0D5DD)),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon,
                size: 15,
                color: selected
                    ? c
                    : (isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted)),
            const SizedBox(width: 6),
            Text(
              _label,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
                color: selected
                    ? c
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

// ─── Locked field (Course Rep cannot change type/dept/level) ─────────────────

class _LockedField extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isDark;

  const _LockedField({
    required this.label,
    required this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.studentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.studentColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.studentColor),
          const SizedBox(width: 6),
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.studentColor)),
          const SizedBox(width: 6),
          const Icon(Icons.lock_outline_rounded,
              size: 13, color: AppColors.studentColor),
        ],
      ),
    );
  }
}

// ─── Mode chip ────────────────────────────────────────────────────────────────

class _ModeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final bool isDark;

  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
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
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? color
                : (isDark
                    ? AppColors.darkBorder
                    : const Color(0xFFD0D5DD)),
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
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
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
