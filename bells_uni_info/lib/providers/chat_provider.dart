import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/announcement_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/notification_api_service.dart';
import '../services/storage_service.dart';
import 'announcement_provider.dart' show storageServiceProvider;
import 'auth_provider.dart';

// Active group id — set before navigating to ChatScreen
final activeGroupIdProvider = StateProvider<String?>((ref) => null);

/// Message stream for a specific group
final messagesProvider =
    StreamProvider.family<List<MessageModel>, String>((ref, groupId) {
  final firestore = ref.read(firestoreServiceProvider);
  return firestore.streamMessages(groupId);
});

// ─── Send message notifier ────────────────────────────────────────────────────

enum SendStatus { idle, sending, error }

class ChatState {
  final SendStatus status;
  final String? errorMessage;
  const ChatState({this.status = SendStatus.idle, this.errorMessage});

  ChatState copyWith({SendStatus? status, String? errorMessage}) => ChatState(
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  bool get isSending => status == SendStatus.sending;
}

class ChatNotifier extends StateNotifier<ChatState> {
  final FirestoreService _firestore;
  final StorageService _storage;
  final UserModel _user;

  ChatNotifier(this._firestore, this._storage, this._user)
      : super(const ChatState());

  Future<void> sendMessage(
    String groupId,
    String text, {
    LocalAttachment? attachment,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty && attachment == null) return;

    state = state.copyWith(status: SendStatus.sending);
    try {
      String messageType = 'text';
      String? attachmentUrl;
      String? attachmentName;

      if (attachment != null) {
        attachmentUrl = await _storage.uploadChatAttachment(attachment, groupId);
        attachmentName = attachment.name;
        messageType = attachment.type == 'image' ? 'image' : 'file';
      }

      final msg = MessageModel(
        id: '',
        senderName: _user.name,
        senderRole: _user.isStaff && _user.position != StaffPosition.none
            ? _user.position.displayName
            : _user.role.displayName,
        senderUid: _user.uid,
        message: trimmed.isEmpty ? (attachmentName ?? '') : trimmed,
        timestamp: DateTime.now(),
        messageType: messageType,
        attachmentUrl: attachmentUrl,
        attachmentName: attachmentName,
      );
      await _firestore.sendMessage(groupId, msg);

      // Fire-and-forget push notification via Cloudflare Worker
      NotificationApiService.instance.notifyNewMessage(
        groupId: groupId,
        senderName: msg.senderName,
        messageBody: msg.message,
        messageType: messageType,
        attachmentName: attachmentName,
      );

      state = state.copyWith(status: SendStatus.idle);
    } catch (e) {
      state =
          state.copyWith(status: SendStatus.error, errorMessage: e.toString());
    }
  }

  Future<void> pinMessage(
      String groupId, String messageId, bool pinned) async {
    try {
      await _firestore.pinMessage(groupId, messageId, pinned);
    } catch (_) {}
  }

  Future<void> deleteMessage(String groupId, String messageId) async {
    try {
      await _firestore.softDeleteMessage(groupId, messageId);
    } catch (_) {}
  }

  void clearError() => state = const ChatState();
}

final chatNotifierProvider =
    StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final firestore = ref.read(firestoreServiceProvider);
  final storage = ref.read(storageServiceProvider);
  final user = ref.watch(currentUserProvider).valueOrNull;
  final safeUser = user ??
      UserModel(
        uid: '',
        loginId: '',
        name: 'Unknown',
        role: UserRole.guest,
        createdAt: DateTime.now(),
      );
  return ChatNotifier(firestore, storage, safeUser);
});
