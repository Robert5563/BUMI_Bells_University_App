import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

// ─── Attachment (stored in Firestore) ────────────────────────────────────────

class AnnouncementAttachment extends Equatable {
  final String url;
  final String name;
  final String type; // 'image', 'pdf', 'doc', 'file'
  final int sizeBytes;

  const AnnouncementAttachment({
    required this.url,
    required this.name,
    required this.type,
    required this.sizeBytes,
  });

  bool get isImage => type == 'image';

  factory AnnouncementAttachment.fromMap(Map<String, dynamic> map) {
    return AnnouncementAttachment(
      url: map['url'] as String? ?? '',
      name: map['name'] as String? ?? '',
      type: map['type'] as String? ?? 'file',
      sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'url': url,
        'name': name,
        'type': type,
        'sizeBytes': sizeBytes,
      };

  @override
  List<Object?> get props => [url, name, type, sizeBytes];
}

// ─── Local attachment (selected but not yet uploaded) ─────────────────────────

class LocalAttachment {
  final String path;
  final String name;
  final int sizeBytes;
  final String type; // 'image', 'pdf', 'doc', 'file'

  const LocalAttachment({
    required this.path,
    required this.name,
    required this.sizeBytes,
    required this.type,
  });

  static String inferType(String extension) {
    final ext = extension.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif', 'webp', 'heic'].contains(ext)) {
      return 'image';
    }
    if (ext == 'pdf') return 'pdf';
    if (['doc', 'docx'].contains(ext)) return 'doc';
    return 'file';
  }

  String get displaySize {
    if (sizeBytes < 1024) return '${sizeBytes}B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)}KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }
}

// ─── Announcement ─────────────────────────────────────────────────────────────

class AnnouncementModel extends Equatable {
  final String id;
  final String title;
  final String message;
  final String? department;
  final String? level;
  final String? targetRole;
  final String createdBy;
  final String createdByRole;
  final DateTime timestamp;
  final List<AnnouncementAttachment> attachments;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    this.department,
    this.level,
    this.targetRole,
    required this.createdBy,
    required this.createdByRole,
    required this.timestamp,
    this.attachments = const [],
  });

  bool get isGlobal => department == null;

  factory AnnouncementModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AnnouncementModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      message: data['message'] as String? ?? '',
      department: data['department'] as String?,
      level: data['level']?.toString(),
      targetRole: data['targetRole'] as String?,
      createdBy: data['createdBy'] as String? ?? '',
      createdByRole: data['createdByRole'] as String? ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      attachments: (data['attachments'] as List<dynamic>? ?? [])
          .map((e) => AnnouncementAttachment.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'message': message,
      'department': department,
      'level': level,
      'targetRole': targetRole,
      'createdBy': createdBy,
      'createdByRole': createdByRole,
      'timestamp': Timestamp.fromDate(timestamp),
      'attachments': attachments.map((a) => a.toMap()).toList(),
    };
  }

  @override
  List<Object?> get props =>
      [id, title, message, department, level, targetRole, timestamp, attachments];
}
