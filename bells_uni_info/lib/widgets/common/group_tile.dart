import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/group_model.dart';

class GroupTile extends StatelessWidget {
  final GroupModel group;
  final VoidCallback onTap;

  const GroupTile({super.key, required this.group, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = _colorFor(group.type);
    final icon = _iconFor(group.type);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8EDF4),
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.name,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _subtitle(group),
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
            if (group.isReadOnly)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(Icons.volume_up_rounded,
                    size: 16,
                    color:
                        isDark ? AppColors.textDarkSecondary : AppColors.textMuted),
              ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.textDarkSecondary : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Color _colorFor(GroupType type) {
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

  IconData _iconFor(GroupType type) {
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

  String _subtitle(GroupModel g) {
    final parts = <String>[g.department];
    if (g.level != null) parts.add(g.level!);
    parts.add(_typeLabel(g.type));
    if (g.isReadOnly) parts.add('Read-only');
    return parts.join(' · ');
  }

  String _typeLabel(GroupType type) {
    switch (type) {
      case GroupType.student:
        return 'Student Group';
      case GroupType.staff:
        return 'Staff Group';
      case GroupType.leadership:
        return 'Leadership';
      case GroupType.broadcast:
        return 'Broadcast Channel';
    }
  }
}
