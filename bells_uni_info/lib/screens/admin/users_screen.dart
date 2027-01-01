import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_stats_provider.dart';

class UsersScreen extends ConsumerStatefulWidget {
  final int initialTab;
  const UsersScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(
        length: 3, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statsAsync = ref.watch(userStatsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        elevation: 0,
        title: Text('User Statistics',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: TabBar(
          controller: _tab,
          labelStyle:
              GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600),
          unselectedLabelStyle:
              GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w500),
          labelColor: AppColors.accent,
          unselectedLabelColor:
              isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
          indicatorColor: AppColors.accent,
          indicatorSize: TabBarIndicatorSize.tab,
          tabs: const [
            Tab(text: 'Registered'),
            Tab(text: 'Students'),
            Tab(text: 'Staff'),
          ],
        ),
      ),
      body: statsAsync.when(
        data: (stats) => TabBarView(
          controller: _tab,
          children: [
            _RegisteredTab(stats: stats, isDark: isDark),
            _StudentBreakdownTab(stats: stats, isDark: isDark),
            _StaffDirectoryTab(stats: stats, isDark: isDark),
          ],
        ),
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

// ─── Tab 1: Registered Users ─────────────────────────────────────────────────

class _RegisteredTab extends StatefulWidget {
  final UserStats stats;
  final bool isDark;
  const _RegisteredTab({required this.stats, required this.isDark});

  @override
  State<_RegisteredTab> createState() => _RegisteredTabState();
}

class _RegisteredTabState extends State<_RegisteredTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = widget.stats.all;
    final filtered = _query.isEmpty
        ? all
        : all
            .where((u) =>
                u.name.toLowerCase().contains(_query.toLowerCase()) ||
                u.loginId.toLowerCase().contains(_query.toLowerCase()) ||
                (u.department ?? '').toLowerCase().contains(_query.toLowerCase()))
            .toList();

    final students = widget.stats.students.length;
    final staff = widget.stats.staff.length;
    final admins = widget.stats.admins.length;

    return Column(
      children: [
        // Summary bar
        Container(
          color: widget.isDark ? AppColors.darkSurface : AppColors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              _SummaryChip('Total', '${all.length}', AppColors.accent,
                  widget.isDark),
              const SizedBox(width: 8),
              _SummaryChip('Students', '$students', AppColors.studentColor,
                  widget.isDark),
              const SizedBox(width: 8),
              _SummaryChip('Staff', '$staff', AppColors.staffColor,
                  widget.isDark),
              const SizedBox(width: 8),
              _SummaryChip('Admin', '$admins', AppColors.adminColor,
                  widget.isDark),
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
              hintText: 'Search by name, ID or department…',
              hintStyle: GoogleFonts.outfit(
                  fontSize: 13,
                  color: widget.isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textMuted),
              prefixIcon: const Icon(Icons.search_rounded,
                  size: 18, color: AppColors.textMuted),
              filled: true,
              fillColor:
                  widget.isDark ? AppColors.darkCard : AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text('No users match "$_query"',
                      style: GoogleFonts.outfit(
                          color: widget.isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textMuted)))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) =>
                      _UserTile(user: filtered[i], isDark: widget.isDark),
                ),
        ),
      ],
    );
  }
}

// ─── Tab 2: Student Breakdown ─────────────────────────────────────────────────

class _StudentBreakdownTab extends StatelessWidget {
  final UserStats stats;
  final bool isDark;
  const _StudentBreakdownTab(
      {required this.stats, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final byDeptLevel = stats.studentsByDeptAndLevel;

    if (byDeptLevel.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.school_outlined,
                size: 48,
                color:
                    isDark ? AppColors.textDarkSecondary : AppColors.textMuted),
            const SizedBox(height: 12),
            Text('No students registered yet',
                style: GoogleFonts.outfit(
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textSecondary)),
          ],
        ),
      );
    }

    final depts = byDeptLevel.keys.toList()..sort();

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: depts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final dept = depts[i];
        final levelMap = byDeptLevel[dept]!;
        final levels = levelMap.keys.toList()..sort();
        final totalInDept =
            levelMap.values.fold(0, (sum, list) => sum + list.length);

        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  isDark ? AppColors.darkBorder : const Color(0xFFE8EDF5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dept header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(dept,
                          style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.textDarkPrimary
                                  : AppColors.textPrimary)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.studentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('$totalInDept student${totalInDept == 1 ? '' : 's'}',
                          style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.studentColor)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Level rows
              ...levels.map((level) {
                final count = levelMap[level]!.length;
                return _LevelRow(
                    level: level, count: count, isDark: isDark);
              }),
              const SizedBox(height: 4),
            ],
          ),
        );
      },
    );
  }
}

class _LevelRow extends StatelessWidget {
  final String level;
  final int count;
  final bool isDark;
  const _LevelRow(
      {required this.level, required this.count, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 48,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(level,
                style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: count / 200,
                backgroundColor: isDark
                    ? AppColors.darkBorder
                    : const Color(0xFFE8EDF5),
                color: AppColors.studentColor,
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 32,
            child: Text('$count',
                style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.textPrimary),
                textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

// ─── Tab 3: Staff Directory ───────────────────────────────────────────────────

class _StaffDirectoryTab extends StatelessWidget {
  final UserStats stats;
  final bool isDark;
  const _StaffDirectoryTab(
      {required this.stats, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final byDept = stats.staffByDept;

    if (byDept.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.badge_outlined,
                size: 48,
                color:
                    isDark ? AppColors.textDarkSecondary : AppColors.textMuted),
            const SizedBox(height: 12),
            Text('No staff registered yet',
                style: GoogleFonts.outfit(
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textSecondary)),
          ],
        ),
      );
    }

    final depts = byDept.keys.toList()..sort();

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: depts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final dept = depts[i];
        final members = byDept[dept]!;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  isDark ? AppColors.darkBorder : const Color(0xFFE8EDF5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(dept,
                          style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.textDarkPrimary
                                  : AppColors.textPrimary)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.staffColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                          '${members.length} member${members.length == 1 ? '' : 's'}',
                          style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.staffColor)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ...members.map((u) => _StaffRow(user: u, isDark: isDark)),
              const SizedBox(height: 4),
            ],
          ),
        );
      },
    );
  }
}

class _StaffRow extends ConsumerWidget {
  final UserModel user;
  final bool isDark;
  const _StaffRow({required this.user, required this.isDark});

  static const _positions = [
    (StaffPosition.none, 'No Position', Icons.person_outline_rounded),
    (StaffPosition.lecturer, 'Lecturer', Icons.school_rounded),
    (StaffPosition.secretary, 'Secretary', Icons.assignment_ind_rounded),
    (StaffPosition.hod, 'HOD', Icons.workspace_premium_rounded),
    (StaffPosition.dean, 'Dean', Icons.star_rounded),
  ];

  void _showPositionSheet(BuildContext context, WidgetRef ref) {
    final svc = ref.read(firestoreServiceProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : const Color(0xFFD0D5DD),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Assign Position',
                style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.textPrimary)),
            Text(user.name,
                style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted)),
            const SizedBox(height: 16),
            ..._positions.map((entry) {
              final (pos, label, icon) = entry;
              final isCurrent = user.position == pos;
              final color = _posColor(pos);
              return ListTile(
                leading: Icon(icon, color: color),
                title: Text(label,
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textDarkPrimary
                            : AppColors.textPrimary)),
                trailing: isCurrent
                    ? Icon(Icons.check_circle_rounded, color: color, size: 20)
                    : null,
                onTap: () async {
                  Navigator.pop(context);
                  await svc.updateStaffPosition(user.uid, pos);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final positionLabel = _posLabel(user.position);
    final posColor = _posColor(user.position);

    return InkWell(
      onTap: () => _showPositionSheet(context, ref),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.staffColor.withValues(alpha: 0.15),
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.staffColor),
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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (positionLabel != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: posColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(positionLabel,
                        style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: posColor)),
                  ),
                const SizedBox(width: 4),
                Icon(Icons.edit_rounded,
                    size: 13,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String? _posLabel(StaffPosition p) => switch (p) {
        StaffPosition.hod => 'HOD',
        StaffPosition.dean => 'Dean',
        StaffPosition.lecturer => 'Lecturer',
        StaffPosition.secretary => 'Secretary',
        _ => null,
      };

  Color _posColor(StaffPosition p) => switch (p) {
        StaffPosition.hod => AppColors.hodColor,
        StaffPosition.dean => AppColors.deanColor,
        StaffPosition.lecturer => AppColors.staffColor,
        StaffPosition.secretary => AppColors.secretaryColor,
        _ => AppColors.textMuted,
      };
}

// ─── Shared widgets ───────────────────────────────────────────────────────────

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isDark;
  const _SummaryChip(this.label, this.value, this.color, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(value,
                style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: color)),
            Text(label,
                style: GoogleFonts.outfit(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.8))),
          ],
        ),
      ),
    );
  }
}

class _UserTile extends ConsumerWidget {
  final UserModel user;
  final bool isDark;
  const _UserTile({required this.user, required this.isDark});

  Color get _roleColor => switch (user.role) {
        UserRole.student => AppColors.studentColor,
        UserRole.staff => AppColors.staffColor,
        UserRole.secretary => AppColors.secretaryColor,
        UserRole.admin => AppColors.adminColor,
        _ => AppColors.textMuted,
      };

  String get _roleLabel => switch (user.role) {
        UserRole.student => 'Student',
        UserRole.staff => 'Staff',
        UserRole.secretary => 'Secretary',
        UserRole.admin => 'Admin',
        _ => 'Guest',
      };

  void _showRoleSheet(BuildContext context, WidgetRef ref) {
    final svc = ref.read(firestoreServiceProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : const Color(0xFFD0D5DD),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Assign Student Role',
                style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.textPrimary)),
            Text(user.name,
                style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textMuted)),
            const SizedBox(height: 16),
            ...[
              (null, 'No special role', Icons.person_outline_rounded,
                  AppColors.textMuted),
              (StudentRole.courseRep, 'Course Rep', Icons.groups_rounded,
                  AppColors.studentColor),
              (StudentRole.coursePresident, 'Course President',
                  Icons.campaign_rounded, AppColors.info),
              (StudentRole.busaPro, 'BUSA P.R.O.', Icons.star_rounded,
                  AppColors.hodColor),
            ].map((entry) {
              final (role, label, icon, color) = entry;
              final isCurrent = user.studentRole == role;
              return ListTile(
                leading: Icon(icon, color: color),
                title: Text(label,
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textDarkPrimary
                            : AppColors.textPrimary)),
                trailing: isCurrent
                    ? Icon(Icons.check_circle_rounded, color: color, size: 20)
                    : null,
                onTap: () async {
                  Navigator.pop(context);
                  await svc.updateStudentRole(user.uid, role);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: user.isStudent ? () => _showRoleSheet(context, ref) : null,
      child: Container(
        padding: const EdgeInsets.all(12),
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
              backgroundColor: _roleColor.withValues(alpha: 0.15),
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _roleColor),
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
                  Text(
                    [
                      user.loginId,
                      if (user.department != null) user.department!,
                      if (user.level != null) user.level!,
                    ].join(' · '),
                    style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (user.studentRole != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      user.studentRole!.displayName,
                      style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.hodColor),
                    ),
                  ],
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _roleColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(_roleLabel,
                      style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: _roleColor)),
                ),
                if (user.isStudent) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.edit_rounded,
                      size: 14,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
