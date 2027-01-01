import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_stats_provider.dart';

class StudentRecordsScreen extends ConsumerStatefulWidget {
  const StudentRecordsScreen({super.key});

  @override
  ConsumerState<StudentRecordsScreen> createState() =>
      _StudentRecordsScreenState();
}

class _StudentRecordsScreenState extends ConsumerState<StudentRecordsScreen> {
  String _query = '';
  String? _levelFilter;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    final dept = currentUser?.department ?? '';

    final allAsync = ref.watch(allUsersProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Student Records',
                style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
            if (dept.isNotEmpty)
              Text(dept,
                  style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted)),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: allAsync.when(
        data: (all) {
          final deptStudents = all
              .where((u) =>
                  u.role == UserRole.student &&
                  (dept.isEmpty ||
                      (u.department ?? '').toLowerCase() ==
                          dept.toLowerCase()))
              .toList();

          final levels = deptStudents
              .map((u) => _fmtLevel(u.level))
              .toSet()
              .toList()
            ..sort();

          final filtered = deptStudents.where((u) {
            final matchQuery = _query.isEmpty ||
                u.name.toLowerCase().contains(_query.toLowerCase()) ||
                u.loginId.toLowerCase().contains(_query.toLowerCase());
            final matchLevel = _levelFilter == null ||
                _fmtLevel(u.level) == _levelFilter;
            return matchQuery && matchLevel;
          }).toList();

          return Column(
            children: [
              // Summary
              Container(
                color: isDark ? AppColors.darkSurface : AppColors.white,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Row(
                  children: [
                    _chip('All', deptStudents.length, null, isDark),
                    const SizedBox(width: 8),
                    ...levels.map((l) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _chip(
                              l,
                              deptStudents
                                  .where((u) => _fmtLevel(u.level) == l)
                                  .length,
                              l,
                              isDark),
                        )),
                  ],
                ),
              ),
              // Search
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: GoogleFonts.outfit(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search by name or matric number…',
                    hintStyle: GoogleFonts.outfit(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textMuted),
                    prefixIcon: const Icon(Icons.search_rounded,
                        size: 18, color: AppColors.textMuted),
                    filled: true,
                    fillColor:
                        isDark ? AppColors.darkCard : AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                ),
              ),
              // List
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.people_outline,
                                size: 48,
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.textMuted),
                            const SizedBox(height: 12),
                            Text(
                              _query.isNotEmpty
                                  ? 'No students match "$_query"'
                                  : 'No students registered in $dept yet',
                              style: GoogleFonts.outfit(
                                  color: isDark
                                      ? AppColors.textDarkSecondary
                                      : AppColors.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (_, i) =>
                            _StudentCard(user: filtered[i], isDark: isDark),
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _chip(String label, int count, String? level, bool isDark) {
    final selected = _levelFilter == level;
    return GestureDetector(
      onTap: () => setState(() => _levelFilter = level),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.studentColor.withValues(alpha: 0.15)
              : (isDark ? AppColors.darkCard : AppColors.surface),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.studentColor
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          '$label ($count)',
          style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight:
                  selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? AppColors.studentColor
                  : (isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textSecondary)),
        ),
      ),
    );
  }

  static String _fmtLevel(String? raw) {
    if (raw == null) return 'Unknown';
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? raw : '${digits}L';
  }
}

class _StudentCard extends StatelessWidget {
  final UserModel user;
  final bool isDark;
  const _StudentCard({required this.user, required this.isDark});

  static String _fmtLevel(String? raw) {
    if (raw == null) return '—';
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? raw : '${digits}L';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF5),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor:
                AppColors.studentColor.withValues(alpha: 0.15),
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
              style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.studentColor),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textDarkPrimary
                            : AppColors.textPrimary)),
                Text(user.loginId,
                    style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textMuted)),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.studentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(_fmtLevel(user.level),
                style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.studentColor)),
          ),
        ],
      ),
    );
  }
}
