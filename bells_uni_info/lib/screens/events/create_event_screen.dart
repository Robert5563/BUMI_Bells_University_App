import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';

// ─── Department data (matches home screen) ────────────────────────────────────

const _colleges = [
  (
    name: 'COLCOMP',
    label: 'College of Computing',
    depts: [
      'Computer Science',
      'Information Technology',
      'Software Engineering',
      'Computer Architecture',
    ],
  ),
  (
    name: 'COLNAS',
    label: 'College of Natural & Applied Sciences',
    depts: [
      'Microbiology',
      'Biochemistry',
      'Industrial Chemistry',
      'Physics with Electronics',
      'Applied Mathematics',
      'Statistics',
      'Biotechnology',
    ],
  ),
  (
    name: 'COLFAST',
    label: 'College of Food, Agricultural Science & Technology',
    depts: [
      'Food Technology',
      'Nutrition and Dietetics',
      'Agriculture and Agricultural Technology',
    ],
  ),
  (
    name: 'COLENVS',
    label: 'College of Environmental Sciences',
    depts: [
      'Architecture',
      'Building Technology',
      'Estate Management',
      'Quantity Surveying',
      'Surveying and Geoinformatics',
      'Urban and Regional Planning',
    ],
  ),
  (
    name: 'COLENG',
    label: 'College of Engineering',
    depts: [
      'Agricultural and Biosystems Engineering',
      'Mechanical Engineering',
      'Mechatronics Engineering',
      'Civil Engineering',
      'Biomedical Engineering',
      'Computer Engineering',
      'Electrical and Electronics Engineering',
    ],
  ),
  (
    name: 'COLMANS',
    label: 'College of Management Sciences',
    depts: [
      'Business Administration',
      'Human Resource Management',
      'Marketing',
      'Accounting',
      'Economics',
      'Finance and Banking',
      'Management Technology',
    ],
  ),
];

// ─── Screen ───────────────────────────────────────────────────────────────────

class CreateEventScreen extends ConsumerStatefulWidget {
  const CreateEventScreen({super.key});

  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends ConsumerState<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  DateTime _eventDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _eventTime = const TimeOfDay(hour: 10, minute: 0);
  String _category = 'academic';
  final Set<String> _selectedDepts = {};

  // Non-null when a secretary is creating — audience is locked to their dept
  String? _lockedDept;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider).valueOrNull;
      if (user != null && user.isSecretary && user.department != null) {
        setState(() {
          _lockedDept = user.department;
          _selectedDepts
            ..clear()
            ..add(user.department!);
        });
      }
    });
  }

  static const _categories = [
    ('academic', 'Academic', Icons.school_rounded),
    ('ceremony', 'Ceremony', Icons.workspace_premium_rounded),
    ('sports', 'Sports', Icons.sports_rounded),
    ('social', 'Social', Icons.people_rounded),
    ('other', 'Other', Icons.event_rounded),
  ];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _eventDate = picked);
  }

  Future<void> _pickTime() async {
    final picked =
        await showTimePicker(context: context, initialTime: _eventTime);
    if (picked != null) setState(() => _eventTime = picked);
  }

  DateTime get _combinedDateTime => DateTime(
        _eventDate.year,
        _eventDate.month,
        _eventDate.day,
        _eventTime.hour,
        _eventTime.minute,
      );

  void _toggleDept(String dept) {
    setState(() {
      if (_selectedDepts.contains(dept)) {
        _selectedDepts.remove(dept);
      } else {
        _selectedDepts.add(dept);
      }
    });
  }

  void _toggleCollege(List<String> depts) {
    final allSelected = depts.every(_selectedDepts.contains);
    setState(() {
      if (allSelected) {
        _selectedDepts.removeAll(depts);
      } else {
        _selectedDepts.addAll(depts);
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await ref.read(eventNotifierProvider.notifier).createEvent(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          eventDate: _combinedDateTime,
          location: _locationCtrl.text.trim().isEmpty
              ? null
              : _locationCtrl.text.trim(),
          category: _category,
          departments: _lockedDept != null
              ? [_lockedDept!]
              : _selectedDepts.toList(),
        );
    if (success && mounted) context.pop();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(eventNotifierProvider);

    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: isDark ? AppColors.darkCard : AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        title:
            Text('Create Event', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: state.isLoading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: state.isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text('Post',
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (state.error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(state.error!,
                    style:
                        GoogleFonts.outfit(fontSize: 13, color: AppColors.error)),
              ),

            _label('Event Title', isDark),
            TextFormField(
              controller: _titleCtrl,
              decoration: inputDecoration.copyWith(hintText: 'e.g. Convocation 2026'),
              style: GoogleFonts.outfit(),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Title required' : null,
            ),
            const SizedBox(height: 20),

            _label('Description', isDark),
            TextFormField(
              controller: _descCtrl,
              decoration: inputDecoration.copyWith(
                  hintText: 'Brief description of the event'),
              style: GoogleFonts.outfit(),
              maxLines: 3,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Description required' : null,
            ),
            const SizedBox(height: 20),

            _label('Date & Time', isDark),
            Row(
              children: [
                Expanded(
                  child: _DateTimeTile(
                    icon: Icons.calendar_today_rounded,
                    label: DateFormat('EEE, MMM d, yyyy').format(_eventDate),
                    onTap: _pickDate,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DateTimeTile(
                    icon: Icons.access_time_rounded,
                    label: _eventTime.format(context),
                    onTap: _pickTime,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _label('Location (optional)', isDark),
            TextFormField(
              controller: _locationCtrl,
              decoration: inputDecoration.copyWith(
                hintText: 'e.g. Main Auditorium',
                prefixIcon: const Icon(Icons.location_on_outlined,
                    size: 18, color: AppColors.textMuted),
              ),
              style: GoogleFonts.outfit(),
            ),
            const SizedBox(height: 20),

            _label('Category', isDark),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories
                  .map((c) => _CategoryChip(
                        label: c.$2,
                        icon: c.$3,
                        selected: _category == c.$1,
                        onTap: () => setState(() => _category = c.$1),
                        isDark: isDark,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 24),

            // ─── Department audience ─────────────────────────────────────────
            Text('Target Audience',
                style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textSecondary)),
            const SizedBox(height: 8),

            // Secretary: locked to their department
            if (_lockedDept != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.secretaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.secretaryColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded,
                        size: 16, color: AppColors.secretaryColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _lockedDept!,
                        style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secretaryColor),
                      ),
                    ),
                    Text('Your department only',
                        style: GoogleFonts.outfit(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.textDarkSecondary
                                : AppColors.textMuted)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],

            // Admin: full multi-select
            if (_lockedDept == null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedDepts.isEmpty
                          ? 'All departments (university-wide)'
                          : '${_selectedDepts.length} department${_selectedDepts.length == 1 ? '' : 's'} selected',
                      style: GoogleFonts.outfit(
                          fontSize: 11,
                          color: _selectedDepts.isEmpty
                              ? AppColors.success
                              : AppColors.accent),
                    ),
                  ),
                  if (_selectedDepts.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() => _selectedDepts.clear()),
                      child: Text('Clear all',
                          style: GoogleFonts.outfit(
                              fontSize: 12, color: AppColors.error)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            if (_lockedDept == null) ..._colleges.map((college) {
              final allSelected =
                  college.depts.every(_selectedDepts.contains);
              final someSelected =
                  college.depts.any(_selectedDepts.contains);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: someSelected
                        ? AppColors.accent.withValues(alpha: 0.5)
                        : (isDark
                            ? AppColors.darkBorder
                            : const Color(0xFFE8EDF5)),
                    width: someSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // College header with select-all toggle
                    InkWell(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(14)),
                      onTap: () => _toggleCollege(college.depts),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(college.label,
                                  style: GoogleFonts.outfit(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppColors.textDarkPrimary
                                          : AppColors.textPrimary)),
                            ),
                            // Select-all checkbox
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: allSelected
                                    ? AppColors.accent
                                    : someSelected
                                        ? AppColors.accent
                                            .withValues(alpha: 0.3)
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: allSelected || someSelected
                                      ? AppColors.accent
                                      : (isDark
                                          ? AppColors.darkBorder
                                          : const Color(0xFFCCD4E0)),
                                  width: 1.5,
                                ),
                              ),
                              child: allSelected
                                  ? const Icon(Icons.check_rounded,
                                      size: 13, color: Colors.white)
                                  : someSelected
                                      ? const Icon(Icons.remove_rounded,
                                          size: 13, color: Colors.white)
                                      : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    // Individual department checkboxes
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: college.depts.map((dept) {
                          final selected = _selectedDepts.contains(dept);
                          return GestureDetector(
                            onTap: () => _toggleDept(dept),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.accent.withValues(alpha: 0.12)
                                    : (isDark
                                        ? AppColors.darkSurface
                                        : AppColors.surface),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.accent
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                dept,
                                style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: selected
                                        ? AppColors.accent
                                        : (isDark
                                            ? AppColors.textDarkSecondary
                                            : AppColors.textSecondary)),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _label(String text, bool isDark) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textSecondary)),
      );
}

// ─── Helper widgets ───────────────────────────────────────────────────────────

class _DateTimeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  const _DateTimeTile({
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.accent),
            const SizedBox(width: 8),
            Flexible(
              child: Text(label,
                  style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final bool isDark;

  const _CategoryChip({
    required this.label,
    required this.icon,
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent.withValues(alpha: 0.15)
              : (isDark ? AppColors.darkCard : AppColors.surface),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.accent : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14,
                color: selected
                    ? AppColors.accent
                    : (isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textSecondary)),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? AppColors.accent
                        : (isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textSecondary))),
          ],
        ),
      ),
    );
  }
}
