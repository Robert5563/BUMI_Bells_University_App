import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app/router.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../services/notification_service.dart';

class BellsApp extends ConsumerStatefulWidget {
  const BellsApp({super.key});

  @override
  ConsumerState<BellsApp> createState() => _BellsAppState();
}

class _BellsAppState extends ConsumerState<BellsApp> {
  StreamSubscription<String>? _notifSub;

  @override
  void initState() {
    super.initState();
    _notifSub =
        NotificationService.instance.navigationStream.listen((route) {
      // Push the route on the GoRouter once the widget tree is ready.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(routerProvider).push(route);
      });
    });
  }

  @override
  void dispose() {
    _notifSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final isDarkMode = ref.watch(themeModeProvider);

    // Keep FCM topic subscriptions in sync with the current user & groups.
    ref.watch(notificationSetupProvider);

    return MaterialApp.router(
      title: 'Bells University',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
    );
  }
}
