import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_constants.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/locale_provider.dart';
import 'core/router/app_router.dart';
import 'core/services/ads_service.dart';
import 'core/services/firebase_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/preferences_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Persistent Preferences
  final prefsService = await PreferencesService.init();

  // Initialize Firebase (with resilient offline/demo fallback)
  await FirebaseService.initialize();

  // Initialize Google Mobile Ads (Official test ad IDs)
  await AdsService.instance.initialize();

  // Initialize Push Notifications & FCM Service
  await NotificationService.instance.initialize();
  if (FirebaseService.isInitialized &&
      NotificationService.instance.isFcmSupported) {
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      debugPrint('[Main] FCM background registration notice: $e');
    }
  }

  // Wire Deep-link routing for Notification Taps
  NotificationService.instance.setOnNotificationTap((data) {
    debugPrint('[Main] Handling notification tap navigation: $data');
    final pipelineId = data['pipelineId']?.toString();
    if (pipelineId != null && pipelineId.isNotEmpty) {
      rootNavigatorKey.currentState?.context.push('/pipelines/$pipelineId');
    } else if (data['projectId'] != null) {
      rootNavigatorKey.currentState?.context.push('/projects/${data['projectId']}');
    }
  });

  runApp(
    ProviderScope(
      overrides: [
        preferencesServiceProvider.overrideWithValue(prefsService),
      ],
      child: const DevOpsFlowApp(),
    ),
  );
}

class DevOpsFlowApp extends ConsumerWidget {
  const DevOpsFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,

      // Routing
      routerConfig: router,

      // Themes (Persistent Light & Dark Mode)
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,

      // Multilingual Localization (English, French, Arabic RTL)
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
