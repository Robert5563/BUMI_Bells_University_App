import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/group_model.dart';
import '../models/user_model.dart';

const _kChannelId = 'bumi_channel';
const _kChannelName = 'BUMI Notifications';

class NotificationService {
  static final instance = NotificationService._();
  NotificationService._();

  final _fcm = FirebaseMessaging.instance;
  final _localNotifications = FlutterLocalNotificationsPlugin();

  final _routeController = StreamController<String>.broadcast();

  /// Listen to navigate to a route when a notification is tapped.
  Stream<String> get navigationStream => _routeController.stream;

  // Tracks currently subscribed topics so we don't re-subscribe on every build.
  final _subscribedTopics = <String>{};

  Future<void> init() async {
    await _setupLocalNotifications();

    // Request permission (Android 13+, iOS)
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Show notifications while app is in foreground on iOS
    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Foreground messages — show via local notifications
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Notification tapped while app was in background
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageTapped);

    // Notification tapped when app was fully terminated
    final initial = await _fcm.getInitialMessage();
    if (initial != null) _onMessageTapped(initial);
  }

  // ─── Topic management ──────────────────────────────────────────────────────

  Future<void> subscribeForUser(
      UserModel user, List<GroupModel> groups) async {
    final needed = <String>{};

    // Department topic for announcements
    if (user.department != null) {
      needed.add('dept_${_sanitize(user.department!)}');
    }
    needed.add('all_announcements');

    // Group topics for chat
    for (final g in groups) {
      needed.add('group_${g.id}');
    }

    // Subscribe to new topics
    for (final topic in needed.difference(_subscribedTopics)) {
      await _fcm.subscribeToTopic(topic);
    }

    // Unsubscribe from stale topics
    for (final topic in _subscribedTopics.difference(needed)) {
      await _fcm.unsubscribeFromTopic(topic);
    }

    _subscribedTopics
      ..clear()
      ..addAll(needed);
  }

  Future<void> unsubscribeAll() async {
    for (final topic in _subscribedTopics) {
      await _fcm.unsubscribeFromTopic(topic);
    }
    _subscribedTopics.clear();
  }

  // ─── Internal handlers ─────────────────────────────────────────────────────

  void _onForegroundMessage(RemoteMessage msg) {
    final notification = msg.notification;
    if (notification == null) return;
    final route = _routeFromData(msg.data);
    _localNotifications.show(
      msg.hashCode,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _kChannelId,
          _kChannelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: route,
    );
  }

  void _onMessageTapped(RemoteMessage msg) {
    final route = _routeFromData(msg.data);
    if (route != null) _routeController.add(route);
  }

  String? _routeFromData(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    if (type == 'chat') {
      final groupId = data['groupId'] as String?;
      if (groupId != null) return '/chat/$groupId';
    }
    if (type == 'announcement') return '/announcements';
    return null;
  }

  // ─── Local notifications setup ─────────────────────────────────────────────

  Future<void> _setupLocalNotifications() async {
    const androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        if (payload != null) _routeController.add(payload);
      },
    );

    // Create the high-importance Android channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _kChannelId,
            _kChannelName,
            description: 'Chat messages and announcements',
            importance: Importance.high,
          ),
        );
  }

  String _sanitize(String value) =>
      value.replaceAll(' ', '_').replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '');
}
