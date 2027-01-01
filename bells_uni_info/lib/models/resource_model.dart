import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class ResourceModel extends Equatable {
  final String id;
  final String title;
  final String description;
  // 'all' = visible to all departments; otherwise a specific department slug
  final String department;
  final String? level;
  // 'lecture_note' | 'assignment' | 'past_question' | 'memo' | 'timetable' | 'circular'
  final String category;
  final String fileUrl;
  // 'pdf' | 'docx' | 'ppt' | 'image' | 'other'
  final String fileType;
  final String fileName;
  final String uploadedBy;
  final String uploaderRole;
  final DateTime uploadedAt;
  final int sizeBytes;
  final int downloadCount;

  const ResourceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.department,
    this.level,
    required this.category,
    required this.fileUrl,
    required this.fileType,
    required this.fileName,
    required this.uploadedBy,
    required this.uploaderRole,
    required this.uploadedAt,
    required this.sizeBytes,
    this.downloadCount = 0,
  });

  bool get isImage => fileType == 'image';
  bool get isPdf => fileType == 'pdf';

  String get displaySize {
    if (sizeBytes < 1024) return '${sizeBytes}B';
    if (sizeBytes < 1048576) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)}KB';
    }
    return '${(sizeBytes / 1048576).toStringAsFixed(1)}MB';
  }

  factory ResourceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ResourceModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      department: data['department'] as String? ?? 'all',
      level: data['level']?.toString(),
      category: data['category'] as String? ?? 'other',
      fileUrl: data['fileUrl'] as String? ?? '',
      fileType: data['fileType'] as String? ?? 'other',
      fileName: data['fileName'] as String? ?? '',
      uploadedBy: data['uploadedBy'] as String? ?? '',
      uploaderRole: data['uploaderRole'] as String? ?? '',
      uploadedAt:
          (data['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      sizeBytes: (data['sizeBytes'] as num?)?.toInt() ?? 0,
      downloadCount: (data['downloadCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'title': title,
        'description': description,
        'department': department,
        'level': level,
        'category': category,
        'fileUrl': fileUrl,
        'fileType': fileType,
        'fileName': fileName,
        'uploadedBy': uploadedBy,
        'uploaderRole': uploaderRole,
        'uploadedAt': Timestamp.fromDate(uploadedAt),
        'sizeBytes': sizeBytes,
        'downloadCount': downloadCount,
      };

  @override
  List<Object?> get props =>
      [id, title, department, category, uploadedAt, downloadCount];
}
