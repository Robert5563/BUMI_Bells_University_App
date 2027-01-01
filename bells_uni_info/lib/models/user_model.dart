import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum UserRole { guest, student, staff, secretary, admin }

enum StaffPosition { lecturer, hod, dean, secretary, none }

// Special assignable roles for student accounts (assigned by admin)
enum StudentRole { courseRep, coursePresident, busaPro }

extension StudentRoleExtension on StudentRole {
  String get name {
    switch (this) {
      case StudentRole.courseRep:
        return 'course_rep';
      case StudentRole.coursePresident:
        return 'course_president';
      case StudentRole.busaPro:
        return 'busa_pro';
    }
  }

  String get displayName {
    switch (this) {
      case StudentRole.courseRep:
        return 'Course Rep';
      case StudentRole.coursePresident:
        return 'Course President';
      case StudentRole.busaPro:
        return 'BUSA P.R.O.';
    }
  }

  static StudentRole? fromString(String? value) {
    switch (value) {
      case 'course_rep':
        return StudentRole.courseRep;
      case 'course_president':
        return StudentRole.coursePresident;
      case 'busa_pro':
        return StudentRole.busaPro;
      default:
        return null;
    }
  }
}

extension UserRoleExtension on UserRole {
  String get name {
    switch (this) {
      case UserRole.guest:
        return 'guest';
      case UserRole.student:
        return 'student';
      case UserRole.staff:
        return 'staff';
      case UserRole.secretary:
        return 'secretary';
      case UserRole.admin:
        return 'admin';
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.guest:
        return 'Guest';
      case UserRole.student:
        return 'Student';
      case UserRole.staff:
        return 'Staff';
      case UserRole.secretary:
        return 'Secretary';
      case UserRole.admin:
        return 'Admin';
    }
  }

  static UserRole fromString(String value) {
    switch (value.toLowerCase().trim()) {
      case 'student':
        return UserRole.student;
      case 'staff':
        return UserRole.staff;
      case 'secretary':
        return UserRole.secretary;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.guest;
    }
  }
}

extension StaffPositionExtension on StaffPosition {
  String get name {
    switch (this) {
      case StaffPosition.lecturer:
        return 'lecturer';
      case StaffPosition.hod:
        return 'hod';
      case StaffPosition.dean:
        return 'dean';
      case StaffPosition.secretary:
        return 'secretary';
      case StaffPosition.none:
        return '';
    }
  }

  String get displayName {
    switch (this) {
      case StaffPosition.lecturer:
        return 'Lecturer';
      case StaffPosition.hod:
        return 'HOD';
      case StaffPosition.dean:
        return 'Dean';
      case StaffPosition.secretary:
        return 'Secretary';
      case StaffPosition.none:
        return '';
    }
  }

  static StaffPosition fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'hod':
        return StaffPosition.hod;
      case 'dean':
        return StaffPosition.dean;
      case 'lecturer':
        return StaffPosition.lecturer;
      case 'secretary':
        return StaffPosition.secretary;
      default:
        return StaffPosition.none;
    }
  }
}

class UserModel extends Equatable {
  final String uid;
  final String loginId; // matric / staff / admin ID
  final String name;
  final UserRole role;
  final String? department;
  final String? level;
  final StaffPosition position;
  final String? profileImage;
  final DateTime createdAt;
  final StudentRole? studentRole; // only set for student accounts

  const UserModel({
    required this.uid,
    required this.loginId,
    required this.name,
    required this.role,
    this.department,
    this.level,
    this.position = StaffPosition.none,
    this.profileImage,
    required this.createdAt,
    this.studentRole,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isStaff => role == UserRole.staff || role == UserRole.secretary;
  bool get isStudent => role == UserRole.student;
  bool get isSecretary =>
      position == StaffPosition.secretary || role == UserRole.secretary;
  bool get isGuest => role == UserRole.guest;

  bool get isHOD => position == StaffPosition.hod;
  bool get isDean => position == StaffPosition.dean;
  bool get isLecturer => position == StaffPosition.lecturer;

  bool get hasLeadershipAccess => isHOD || isDean;

  // ── Student special roles ──────────────────────────────────────────────────
  bool get isCourseRep => studentRole == StudentRole.courseRep;
  bool get isCoursePresident => studentRole == StudentRole.coursePresident;
  bool get isBusaPro => studentRole == StudentRole.busaPro;

  bool get canCreateGroups => isAdmin || isCourseRep;
  bool get canPostAnnouncement =>
      isAdmin || isSecretary || isCoursePresident || isBusaPro;
  bool get canCreateEvents => isAdmin || isBusaPro;

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: data['uid'] as String? ?? doc.id,
      loginId: data['loginId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      role: UserRoleExtension.fromString(data['role'] as String? ?? ''),
      department: data['department'] as String?,
      level: data['level'] as String?,
      position: StaffPositionExtension.fromString(data['position'] as String?),
      profileImage: data['profileImage'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      studentRole: StudentRoleExtension.fromString(
          data['studentRole'] as String?),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'loginId': loginId,
      'name': name,
      'role': role.name,
      'department': department,
      'level': level,
      'position': position.name,
      'profileImage': profileImage,
      'createdAt': Timestamp.fromDate(createdAt),
      'studentRole': studentRole?.name,
    };
  }

  UserModel copyWith({
    String? uid,
    String? loginId,
    String? name,
    UserRole? role,
    String? department,
    String? level,
    StaffPosition? position,
    String? profileImage,
    DateTime? createdAt,
    Object? studentRole = _sentinel,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      loginId: loginId ?? this.loginId,
      name: name ?? this.name,
      role: role ?? this.role,
      department: department ?? this.department,
      level: level ?? this.level,
      position: position ?? this.position,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt ?? this.createdAt,
      studentRole: studentRole == _sentinel
          ? this.studentRole
          : studentRole as StudentRole?,
    );
  }

  static const _sentinel = Object();

  @override
  List<Object?> get props =>
      [uid, loginId, name, role, department, level, position, profileImage, studentRole];
}
