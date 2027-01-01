import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

class HomePlaceholderScreen extends ConsumerStatefulWidget {
  const HomePlaceholderScreen({super.key});

  @override
  ConsumerState<HomePlaceholderScreen> createState() =>
      _HomePlaceholderScreenState();
}

class _HomePlaceholderScreenState
    extends ConsumerState<HomePlaceholderScreen> {
  int _carouselIndex = 0;

  // ─── Static data ────────────────────────────────────────────────────────────

  static const _campusImages = [
    (color: Color(0xFF1E3A5F), label: 'Main Campus Gate', icon: Icons.villa_rounded),
    (color: Color(0xFF0A4D3C), label: 'Engineering Complex', icon: Icons.engineering_rounded),
    (color: Color(0xFF3D1A6E), label: 'ICT Centre', icon: Icons.computer_rounded),
    (color: Color(0xFF6B2D0A), label: 'University Library', icon: Icons.local_library_rounded),
    (color: Color(0xFF1A3D6B), label: 'Sports Complex', icon: Icons.sports_soccer_rounded),
  ];

  static const _departments = [
    (
      name: 'COLCOMP',
      faculty: 'College of Computing',
      icon: Icons.computer_rounded,
      color: AppColors.info,
      departments: <String>[
        'Computer Science',
        'Information Technology',
        'Software Engineering',
        'Computer Architecture',
      ],
    ),
    (
      name: 'COLNAS',
      faculty: 'College of Natural & Applied Sciences',
      icon: Icons.science_rounded,
      color: AppColors.secondary,
      departments: <String>[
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
      faculty: 'College of Food, Agricultural Science & Technology',
      icon: Icons.agriculture_rounded,
      color: Color(0xFF4CAF50),
      departments: <String>[
        'Food Technology',
        'Nutrition and Dietetics',
        'Agriculture and Agricultural Technology',
      ],
    ),
    (
      name: 'COLENVS',
      faculty: 'College of Environmental Sciences',
      icon: Icons.park_rounded,
      color: Color(0xFF00897B),
      departments: <String>[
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
      faculty: 'College of Engineering',
      icon: Icons.engineering_rounded,
      color: AppColors.hodColor,
      departments: <String>[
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
      faculty: 'College of Management Sciences',
      icon: Icons.account_balance_rounded,
      color: AppColors.accent,
      departments: <String>[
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

  static const _announcements = [
    (title: 'Second Semester Exams Timetable', body: 'The examination timetable for the 2023/2024 second semester has been released. Students are advised to check the portal.', date: 'May 28, 2025'),
    (title: 'Post-UTME Screening Exercise', body: 'All candidates who applied to Bells University for the 2025/2026 session should note that the screening exercise begins June 10.', date: 'May 25, 2025'),
    (title: 'Student Union Week', body: 'The annual Student Union Week activities hold from June 2–7, 2025. All students are encouraged to participate.', date: 'May 20, 2025'),
  ];

  static const _events = [
    (title: 'Matriculation Ceremony', date: 'June 15, 2025', icon: Icons.school_rounded, color: AppColors.primary),
    (title: 'STEM Innovation Fair', date: 'June 22, 2025', icon: Icons.science_rounded, color: AppColors.secondary),
    (title: 'Convocation 2025', date: 'July 5, 2025', icon: Icons.workspace_premium_rounded, color: AppColors.accent),
    (title: 'Open Day for Prospects', date: 'July 19, 2025', icon: Icons.tour_rounded, color: AppColors.info),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.offWhite,
      body: CustomScrollView(
        slivers: [
          _buildHeroAppBar(context, isDark),
          SliverList(
            delegate: SliverChildListDelegate([
              _buildCTABanner(context, isDark),
              _buildCampusCarousel(isDark),
              _buildAboutSection(context, isDark),
              _buildDepartmentsSection(context, isDark),
              _buildAnnouncementsSection(context, isDark),
              _buildEventsSection(context, isDark),
              _buildContactSection(context, isDark),
              const SizedBox(height: 40),
            ]),
          ),
        ],
      ),
    );
  }

  // ─── Hero App Bar ────────────────────────────────────────────────────────────

  Widget _buildHeroAppBar(BuildContext context, bool isDark) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.primary,
      actions: const [],
      flexibleSpace: FlexibleSpaceBar(
        title: Text(AppStrings.appName,
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w700,
                color: AppColors.white,
                fontSize: 16)),
        titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: Stack(
            children: [
              // Decorative circles
              Positioned(
                top: -30, right: -30,
                child: Container(
                  width: 160, height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withValues(alpha: 0.07),
                  ),
                ),
              ),
              Positioned(
                bottom: 20, left: -40,
                child: Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white.withValues(alpha: 0.04),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 30),
                    Container(
                      width: 76, height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                            colors: [AppColors.accent, AppColors.accentDark]),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.4),
                            blurRadius: 24, offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.school_rounded,
                          size: 38, color: AppColors.white),
                    ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                    const SizedBox(height: 14),
                    Text(AppStrings.appFullName,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                            fontSize: 17, fontWeight: FontWeight.w700,
                            color: AppColors.white))
                        .animate(delay: 200.ms).fadeIn(),
                    const SizedBox(height: 4),
                    Text(AppStrings.appTagline,
                        style: GoogleFonts.outfit(
                            fontSize: 11, color: AppColors.accent,
                            letterSpacing: 1.2))
                        .animate(delay: 300.ms).fadeIn(),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.2)),
                      ),
                      child: Text('Ota, Ogun State — Est. 2005',
                          style: GoogleFonts.outfit(
                              fontSize: 11,
                              color: AppColors.white.withValues(alpha: 0.85))),
                    ).animate(delay: 400.ms).fadeIn(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── CTA Banner ──────────────────────────────────────────────────────────────

  Widget _buildCTABanner(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [AppColors.accent, AppColors.accentDark],
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: AppColors.accent.withValues(alpha: 0.3),
                blurRadius: 20, offset: const Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.rocket_launch_rounded,
                color: AppColors.white, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Student & Staff Portal',
                      style: GoogleFonts.outfit(
                          fontSize: 15, fontWeight: FontWeight.w700,
                          color: AppColors.white)),
                  Text('Sign in or register with your ID',
                      style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppColors.white.withValues(alpha: 0.8))),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () => context.push('/login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.accentDark,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
              child: Text('Login',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ],
        ),
      ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
    );
  }

  // ─── Campus Carousel ─────────────────────────────────────────────────────────

  Widget _buildCampusCarousel(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 28, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SectionTitle(title: 'Campus Life'),
          ),
          const SizedBox(height: 14),
          CarouselSlider(
            options: CarouselOptions(
              height: 180,
              viewportFraction: 0.82,
              enlargeCenterPage: true,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 3),
              autoPlayCurve: Curves.easeInOut,
              onPageChanged: (i, _) =>
                  setState(() => _carouselIndex = i),
            ),
            items: _campusImages.map((img) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: img.color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.5),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Icon(img.icon,
                          size: 56,
                          color: AppColors.white.withValues(alpha: 0.25)),
                    ),
                    Positioned(
                      left: 16, bottom: 16,
                      child: Text(img.label,
                          style: GoogleFonts.outfit(
                              fontSize: 14, fontWeight: FontWeight.w600,
                              color: AppColors.white)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Center(
            child: AnimatedSmoothIndicator(
              activeIndex: _carouselIndex,
              count: _campusImages.length,
              effect: const WormEffect(
                dotColor: Color(0xFFCBD5E1),
                activeDotColor: AppColors.accent,
                dotHeight: 7, dotWidth: 7,
              ),
            ),
          ),
        ],
      ).animate().fadeIn(delay: 150.ms),
    );
  }

  // ─── About Section ───────────────────────────────────────────────────────────

  Widget _buildAboutSection(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'About Bells University'),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: isDark
                      ? AppColors.darkBorder
                      : const Color(0xFFE8EDF4)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.account_balance_rounded,
                          color: AppColors.accent, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('Bells University of Technology',
                          style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: isDark
                                  ? AppColors.textDarkPrimary
                                  : AppColors.textPrimary)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(AppStrings.aboutBells,
                    style: GoogleFonts.outfit(
                        fontSize: 13, height: 1.7,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textSecondary)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatChip(label: '6 Colleges', isDark: isDark),
                    const SizedBox(width: 10),
                    _StatChip(label: 'NUC Accredited', isDark: isDark),
                    const SizedBox(width: 10),
                    _StatChip(label: 'Est. 2005', isDark: isDark),
                  ],
                ),
              ],
            ),
          ),
        ],
      ).animate().fadeIn(delay: 200.ms),
    );
  }

  // ─── Departments ─────────────────────────────────────────────────────────────

  Widget _buildDepartmentsSection(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Colleges & Faculties'),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: _departments.asMap().entries.map((e) {
              final d = e.value;
              return _DeptCard(
                name: d.name,
                faculty: d.faculty,
                icon: d.icon,
                color: d.color,
                isDark: isDark,
                departments: d.departments,
              ).animate(delay: (e.key * 60).ms).fadeIn().slideY(begin: 0.1, end: 0);
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ─── Announcements ───────────────────────────────────────────────────────────

  Widget _buildAnnouncementsSection(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Public Announcements'),
          const SizedBox(height: 14),
          ..._announcements.asMap().entries.map((e) {
            final a = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AnnouncementCard(
                      title: a.title, body: a.body, date: a.date,
                      isDark: isDark)
                  .animate(delay: (e.key * 80).ms).fadeIn(),
            );
          }),
        ],
      ),
    );
  }

  // ─── Events ──────────────────────────────────────────────────────────────────

  Widget _buildEventsSection(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _SectionTitle(title: 'Upcoming Events'),
              TextButton(
                onPressed: () => context.push('/events'),
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _events.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final ev = _events[i];
                return GestureDetector(
                  onTap: () => context.push('/events'),
                  child: _EventCard(
                    title: ev.title, date: ev.date,
                    icon: ev.icon, color: ev.color, isDark: isDark,
                  ).animate(delay: (i * 70).ms).fadeIn().slideX(begin: 0.1, end: 0),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── Contact ─────────────────────────────────────────────────────────────────

  Widget _buildContactSection(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Contact Information'),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: isDark
                      ? AppColors.darkBorder
                      : const Color(0xFFE8EDF4)),
            ),
            child: Column(
              children: [
                _ContactRow(Icons.location_on_rounded,
                    AppStrings.universityLocation),
                const Divider(height: 24),
                _ContactRow(
                    Icons.phone_rounded, AppStrings.universityPhone),
                const Divider(height: 24),
                _ContactRow(
                    Icons.email_rounded, AppStrings.universityEmail),
                const Divider(height: 24),
                _ContactRow(
                    Icons.language_rounded, AppStrings.universityWebsite),
              ],
            ),
          ),
        ],
      ).animate().fadeIn(delay: 250.ms),
    );
  }
}

// ─── Reusable sub-widgets ─────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 4, height: 18,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: GoogleFonts.outfit(
                fontSize: 16, fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.textDarkPrimary
                    : AppColors.textPrimary)),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final bool isDark;
  const _StatChip({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: GoogleFonts.outfit(
              fontSize: 11, fontWeight: FontWeight.w600,
              color: isDark ? AppColors.accent : AppColors.primary)),
    );
  }
}

class _DeptCard extends StatelessWidget {
  final String name, faculty;
  final IconData icon;
  final Color color;
  final bool isDark;
  final List<String> departments;
  const _DeptCard({
    required this.name,
    required this.faculty,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.departments,
  });

  void _openSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CollegeSheet(
        name: name,
        faculty: faculty,
        icon: icon,
        color: color,
        departments: departments,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? AppColors.darkCard : AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => _openSheet(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4)),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                        color: color.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3)),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  Icon(Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted),
                ],
              ),
              const Spacer(),
              Text(name,
                  style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.textPrimary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(faculty,
                  style: GoogleFonts.outfit(
                      fontSize: 10,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── College departments bottom sheet ────────────────────────────────────────

class _CollegeSheet extends StatelessWidget {
  final String name, faculty;
  final IconData icon;
  final Color color;
  final List<String> departments;

  const _CollegeSheet({
    required this.name,
    required this.faculty,
    required this.icon,
    required this.color,
    required this.departments,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBorder : const Color(0xFFDDE3ED),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: color)),
                      Text(faculty,
                          style: GoogleFonts.outfit(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.textDarkSecondary
                                  : AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Dept count chip
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${departments.length} Department${departments.length > 1 ? 's' : ''}',
                  style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Divider(
              color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4)),
          // Department list
          ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.45),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              itemCount: departments.length,
              separatorBuilder: (_, __) => Divider(
                  height: 1,
                  color: isDark
                      ? AppColors.darkBorder
                      : const Color(0xFFF0F3F8)),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('${i + 1}',
                          style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: color)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(departments[i],
                          style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? AppColors.textDarkPrimary
                                  : AppColors.textPrimary)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final String title, body, date;
  final bool isDark;
  const _AnnouncementCard({
    required this.title, required this.body,
    required this.date, required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Announcement',
                    style: GoogleFonts.outfit(
                        fontSize: 10, fontWeight: FontWeight.w600,
                        color: AppColors.info)),
              ),
              const Spacer(),
              Text(date,
                  style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 10),
          Text(title,
              style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textDarkPrimary
                      : AppColors.textPrimary)),
          const SizedBox(height: 6),
          Text(body,
              style: GoogleFonts.outfit(
                  fontSize: 12, height: 1.5,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textSecondary),
              maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final String title, date;
  final IconData icon;
  final Color color;
  final bool isDark;
  const _EventCard({
    required this.title, required this.date,
    required this.icon, required this.color, required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4)),
        boxShadow: isDark ? null : [
          BoxShadow(color: color.withValues(alpha: 0.06),
              blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text('Upcoming',
                    style: GoogleFonts.outfit(
                        fontSize: 9, fontWeight: FontWeight.w600,
                        color: AppColors.success)),
              ),
            ],
          ),
          const Spacer(),
          Text(title,
              style: GoogleFonts.outfit(
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textDarkPrimary
                      : AppColors.textPrimary),
              maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(date,
              style: GoogleFonts.outfit(
                  fontSize: 10,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ContactRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text,
              style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textSecondary)),
        ),
      ],
    );
  }
}
