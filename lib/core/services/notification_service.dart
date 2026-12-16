import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import 'firebase_service.dart';

// Top-level background handler for FCM
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[NotificationService] Background message received: ${message.messageId}');
  debugPrint('[NotificationService] Background payload: ${message.data}');
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  FirebaseMessaging? _fcm;

  /// Lazily resolved so [FirebaseMessaging.instance] is never touched unless
  /// Firebase is actually initialized (it's disabled in local/demo mode).
  FirebaseMessaging get _fcmInstance => _fcm ??= FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  Function(Map<String, dynamic> data)? _onNotificationTapCallback;

  void setOnNotificationTap(Function(Map<String, dynamic> data) callback) {
    _onNotificationTapCallback = callback;
  }

  bool get isFcmSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  Future<void> initialize() async {
    // 1. Initialize Flutter Local Notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload != null && response.payload!.isNotEmpty) {
          try {
            final data = jsonDecode(response.payload!) as Map<String, dynamic>;
            _handleNotificationData(data);
          } catch (e) {
            debugPrint('[NotificationService] Error parsing payload: $e');
          }
        }
      },
    );

    // Create high-importance Android channel
    if (!kIsWeb && Platform.isAndroid) {
      const channel = AndroidNotificationChannel(
        'devopsflow_pipeline_channel',
        'DevOpsFlow CI/CD Alerts',
        description: 'Notifications for GitHub Actions pipeline events and deployments',
        importance: Importance.max,
        enableVibration: true,
      );

      final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(channel);
    }

    if (!FirebaseService.isInitialized || !isFcmSupported) {
      debugPrint('[NotificationService] Firebase not initialized or platform unsupported for FCM.');
      return;
    }

    // 2. Request FCM permissions
    try {
      final settings = await _fcmInstance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      debugPrint('[NotificationService] User granted permission: ${settings.authorizationStatus}');

      // 3. Get FCM Token
      _fcmToken = await _fcmInstance.getToken();
      debugPrint('[NotificationService] FCM Token: $_fcmToken');

      // Listen for token refreshes
      _fcmInstance.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        debugPrint('[NotificationService] FCM Token Refreshed: $newToken');
      });

      // 4. Foreground FCM Message Handler
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('[NotificationService] Foreground message received: ${message.notification?.title}');
        _showLocalNotification(message);
      });

      // 5. Notification opened from background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('[NotificationService] Notification opened from background');
        _handleNotificationData(message.data);
      });

      // 6. Check if app was opened from terminated state
      final initialMessage = await _fcmInstance.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('[NotificationService] Initial message from terminated state');
        _handleNotificationData(initialMessage.data);
      }
    } catch (e) {
      debugPrint('[NotificationService] Error initializing FCM: $e');
    }
  }

  Future<void> saveTokenToFirestore(String userId) async {
    if (!FirebaseService.isInitialized || _fcmToken == null || userId.isEmpty) return;
    try {
      final userDoc = FirebaseFirestore.instance.collection(AppConstants.usersCollection).doc(userId);
      await userDoc.set({
        'fcmTokens': FieldValue.arrayUnion([_fcmToken]),
        'lastTokenUpdate': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      debugPrint('[NotificationService] FCM token saved to Firestore for user $userId');
    } catch (e) {
      debugPrint('[NotificationService] Error saving FCM token to Firestore: $e');
    }
  }

  void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    final androidDetails = const AndroidNotificationDetails(
      'devopsflow_pipeline_channel',
      'DevOpsFlow CI/CD Alerts',
      channelDescription: 'Notifications for GitHub Actions pipeline events and deployments',
      importance: Importance.max,
      priority: Priority.high,
      color: AppColors.primary,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    _localNotifications.show(
      message.hashCode,
      notification.title,
      notification.body,
      details,
      payload: jsonEncode(message.data),
    );
  }

  void _handleNotificationData(Map<String, dynamic> data) {
    debugPrint('[NotificationService] Handling notification data payload: $data');
    if (_onNotificationTapCallback != null) {
      _onNotificationTapCallback!(data);
    }
  }

  /// Helper to trigger a local test notification (useful for testing on any device)
  Future<void> triggerTestNotification({
    required String title,
    required String body,
    required String pipelineId,
    String? projectName,
    String status = 'failed',
  }) async {
    final payload = {
      'notificationType': 'pipeline_status_changed',
      'pipelineId': pipelineId,
      'projectName': projectName ?? 'DevOpsFlow App',
      'status': status,
    };

    const androidDetails = AndroidNotificationDetails(
      'devopsflow_pipeline_channel',
      'DevOpsFlow CI/CD Alerts',
      importance: Importance.max,
      priority: Priority.high,
      color: AppColors.failed,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails();
    final details = const NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: jsonEncode(payload),
    );
  }
}
