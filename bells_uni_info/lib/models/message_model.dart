import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class MessageModel extends Equatable {
  final String id;
  final String senderName;
  final String senderRole;
  final String senderUid;
  final String message;
  final DateTime timestamp;
  // 'text' | 'image' | 'file'
  final String messageType;
  final String? attachmentUrl;
  final String? attachmentName;
  final bool pinned;
  final bool deleted;

  const MessageModel({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.senderUid,
    required this.message,
    required this.timestamp,
    this.messageType = 'text',
    this.attachmentUrl,
    this.attachmentName,
    this.pinned = false,
    this.deleted = false,
  });

  bool get isText => messageType == 'text';
  bool get isImage => messageType == 'image';
  bool get isFile => messageType == 'file';
  bool get hasAttachment => attachmentUrl != null;

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      senderName: data['senderName'] as String? ?? '',
      senderRole: data['senderRole'] as String? ?? '',
      senderUid: data['senderUid'] as String? ?? '',
      message: data['message'] as String? ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      messageType: data['messageType'] as String? ?? 'text',
      attachmentUrl: data['attachmentUrl'] as String?,
      attachmentName: data['attachmentName'] as String?,
      pinned: data['pinned'] as bool? ?? false,
      deleted: data['deleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'senderName': senderName,
      'senderRole': senderRole,
      'senderUid': senderUid,
      'message': message,
      'timestamp': Timestamp.fromDate(timestamp),
      'messageType': messageType,
      if (attachmentUrl != null) 'attachmentUrl': attachmentUrl,
      if (attachmentName != null) 'attachmentName': attachmentName,
      'pinned': pinned,
      'deleted': deleted,
    };
  }

  @override
  List<Object?> get props => [id, senderUid, message, timestamp, pinned, deleted];
}
