import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'user_model.dart';

enum GroupType { student, staff, leadership, broadcast }

extension GroupTypeExtension on GroupType {
  String get name {
    switch (this) {
      case GroupType.student:
        return 'student';
      case GroupType.staff:
        return 'staff';
      case GroupType.leadership:
        return 'leadership';
      case GroupType.broadcast:
        return 'broadcast';
    }
  }

  static GroupType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'staff':
        return GroupType.staff;
      case 'leadership':
        return GroupType.leadership;
      case 'broadcast':
        return GroupType.broadcast;
      default:
        return GroupType.student;
    }
  }
}

class GroupModel extends Equatable {
  final String id;
  final String name;
  final String department;
  final String? level;
  final GroupType type;
  // 'interactive' (default) | 'read_only'
  final String chatMode;
  // Empty list = anyone can post (when interactive); nobody except admin (when read_only)
  final List<String> allowedRolesToPost;
  final String createdBy;
  final DateTime createdAt;

  GroupModel({
    required this.id,
    required this.name,
    required this.department,
    this.level,
    required this.type,
    this.chatMode = 'interactive',
    this.allowedRolesToPost = const [],
    this.createdBy = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime(2025);

  bool get isReadOnly => chatMode == 'read_only';

  bool canUserPost(UserModel user) {
    if (user.isAdmin) return true;
    final inAllowed = allowedRolesToPost.contains(user.role.name) ||
        (user.position != StaffPosition.none &&
            allowedRolesToPost.contains(user.position.name));
    if (chatMode == 'read_only') return inAllowed;
    return allowedRolesToPost.isEmpty || inAllowed;
  }

  factory GroupModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GroupModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      department: data['department'] as String? ?? '',
      level: data['level']?.toString(),
      type: GroupTypeExtension.fromString(data['type'] as String? ?? ''),
      chatMode: data['chatMode'] as String? ?? 'interactive',
      allowedRolesToPost: (data['allowedRolesToPost'] as List<dynamic>? ?? [])
          .whereType<String>()
          .toList(),
      createdBy: data['createdBy'] as String? ?? '',
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2025),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'department': department,
      'level': level,
      'type': type.name,
      'chatMode': chatMode,
      'allowedRolesToPost': allowedRolesToPost,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  @override
  List<Object?> get props =>
      [id, name, department, level, type, chatMode, allowedRolesToPost];
}
