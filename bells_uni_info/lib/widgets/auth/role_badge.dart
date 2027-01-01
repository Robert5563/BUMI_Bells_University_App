import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';

class RoleBadge extends StatelessWidget {
  final UserRole role;
  final StaffPosition position;
  final bool small;

  const RoleBadge({
    super.key,
    required this.role,
    this.position = StaffPosition.none,
    this.small = false,
  });

  Color get _color {
    switch (role) {
      case UserRole.student:
        return AppColors.studentColor;
      case UserRole.staff:
        if (position == StaffPosition.hod) return AppColors.hodColor;
        if (position == StaffPosition.dean) return AppColors.deanColor;
        if (position == StaffPosition.secretary) return AppColors.secretaryColor;
        return AppColors.staffColor;
      case UserRole.secretary:
        return AppColors.secretaryColor;
      case UserRole.admin:
        return AppColors.adminColor;
      default:
        return AppColors.textMuted;
    }
  }

  String get _label {
    if (role == UserRole.staff) {
      if (position == StaffPosition.hod) return 'HOD';
      if (position == StaffPosition.dean) return 'Dean';
      if (position == StaffPosition.secretary) return 'Secretary';
      return 'Lecturer';
    }
    return role.displayName;
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = small ? 10.0 : 11.0;
    final hPad = small ? 7.0 : 9.0;
    final vPad = small ? 3.0 : 4.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _color.withOpacity(0.4), width: 1),
      ),
      child: Text(
        _label,
        style: GoogleFonts.outfit(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: _color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
