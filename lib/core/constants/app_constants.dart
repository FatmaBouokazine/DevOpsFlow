import 'dart:io';
import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'DevOpsFlow';
  static const String appVersion = '1.0.0 (Part 1)';
  static const String appTagline = 'CI/CD Pipeline & Deployment Monitoring';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String projectsCollection = 'projects';
  static const String pipelinesCollection = 'pipelines';
  static const String deploymentsCollection = 'deployments';
  static const String activitiesCollection = 'activities';
  static const String notificationsCollection = 'notifications';

  // Shared Preferences Keys
  static const String prefThemeMode = 'pref_theme_mode';
  static const String prefLanguage = 'pref_language';
  static const String prefNotificationFailures = 'pref_notif_failures';
  static const String prefNotificationDeployments = 'pref_notif_deployments';

  // Google Mobile Ads Official Test Ad Unit IDs
  static String get bannerAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111'; // Google Official Test Banner Android
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716'; // Google Official Test Banner iOS
    }
    return '';
  }

  static String get interstitialAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/1033173712'; // Google Official Test Interstitial Android
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910'; // Google Official Test Interstitial iOS
    }
    return '';
  }
}
