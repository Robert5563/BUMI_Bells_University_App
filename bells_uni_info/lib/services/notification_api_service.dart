import 'dart:convert';
import 'package:http/http.dart' as http;

/// Calls the Cloudflare Worker to send a push notification to an FCM topic.
/// Paste your Worker URL below after deploying it.
class NotificationApiService {
  static final instance = NotificationApiService._();
  NotificationApiService._();

  // Replace this with your Cloudflare Worker URL after deploying
  static const _workerUrl = 'https://ancient-boat-7a1b.robertobiajulu.workers.dev';

  Future<void> sendToTopic({
    required String topic,
    required String title,
    required String body,
    required Map<String, String> data,
  }) async {
    if (_workerUrl.contains('YOUR_WORKER')) return; // not configured yet
    try {
      await http.post(
        Uri.parse(_workerUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'topic': topic,
          'title': title,
          'body': body,
          'data': data,
        }),
      );
    } catch (_) {
      // Notification failure is non-fatal — message is already in Firestore
    }
  }

  // ─── Convenience methods ──────────────────────────────────────────────────

  Future<void> notifyNewMessage({
    required String groupId,
    required String senderName,
    required String messageBody,
    required String messageType,
    String? attachmentName,
  }) {
    final body = messageType == 'text'
        ? messageBody.length > 100
            ? '${messageBody.substring(0, 97)}…'
            : messageBody
        : attachmentName != null
            ? '📎 $attachmentName'
            : '📎 Attachment';

    return sendToTopic(
      topic: 'group_$groupId',
      title: senderName,
      body: body,
      data: {'type': 'chat', 'groupId': groupId},
    );
  }

  Future<void> notifyNewAnnouncement({
    required String title,
    required String content,
    required String department,
  }) {
    final topic = department == 'all'
        ? 'all_announcements'
        : 'dept_${department.replaceAll(' ', '_').replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '')}';

    final body =
        content.length > 100 ? '${content.substring(0, 97)}…' : content;

    return sendToTopic(
      topic: topic,
      title: title,
      body: body,
      data: {'type': 'announcement'},
    );
  }
}
