import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Represents a document in the `authorized_users` Firestore collection.
///
/// Documents use auto-generated IDs. The matric/staff/admin ID is stored in
/// the `verificationId` field so values containing '/' (e.g. "2021/10414")
/// are supported — Firestore forbids '/' in document IDs.
class AuthorizedUserModel extends Equatable {
  final String docId;          // Firestore document ID (auto-generated)
  final String verificationId; // actual matric / staff / admin ID
  final String name;
  final String role;
  final String? department;
  final String? level;
  final String? position;
  final bool used;

  const AuthorizedUserModel({
    required this.docId,
    required this.verificationId,
    required this.name,
    required this.role,
    this.department,
    this.level,
    this.position,
    required this.used,
  });

  factory AuthorizedUserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Resolve the login ID from whichever field the document uses.
    // Documents may use matricNumber, staffId, adminId, or the generic
    // verificationId depending on how they were created.
    final verificationId = data['verificationId'] as String? ??
        data['matricNumber'] as String? ??
        data['staffId'] as String? ??
        data['adminId'] as String? ??
        doc.id;

    // level may be stored as an int (e.g. 200) or a String (e.g. "200").
    final rawLevel = data['level'];
    final level = rawLevel?.toString();

    return AuthorizedUserModel(
      docId: doc.id,
      verificationId: verificationId,
      name: data['name'] as String? ?? '',
      role: data['role'] as String? ?? '',
      department: data['department'] as String?,
      level: level,
      position: data['position'] as String?,
      used: data['used'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'verificationId': verificationId,
      'name': name,
      'role': role,
      'department': department,
      'level': level,
      'position': position,
      'used': used,
    };
  }

  @override
  List<Object?> get props =>
      [docId, verificationId, name, role, department, level, position, used];
}
