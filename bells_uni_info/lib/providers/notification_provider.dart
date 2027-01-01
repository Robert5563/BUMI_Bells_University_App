import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/notification_service.dart';
import 'auth_provider.dart';
import 'group_provider.dart';

final notificationServiceProvider =
    Provider<NotificationService>((_) => NotificationService.instance);

/// Watches user + groups and keeps FCM topic subscriptions in sync.
/// Must be watched somewhere high in the widget tree (BellsApp).
final notificationSetupProvider = Provider<void>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  final groups = ref.watch(groupsProvider).valueOrNull ?? [];

  if (user != null) {
    NotificationService.instance.subscribeForUser(user, groups);
  } else {
    NotificationService.instance.unsubscribeAll();
  }
});
