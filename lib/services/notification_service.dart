import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

import '../core/api_config.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
        'kostreview_default_channel',
        'KostReview Notifications',
        description: 'Notifikasi utama aplikasi KostReview',
        importance: Importance.high,
      );

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  StreamSubscription<String>? _tokenRefreshSubscription;
  bool _isInitialized = false;
  String? _authToken;

  Future<void> initialize() async {
    if (_isInitialized) return;

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(),
    );

    await _localNotifications.initialize(settings: initializationSettings);

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(_androidChannel);
    await androidPlugin?.requestNotificationsPermission();

    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }

    _isInitialized = true;
  }

  Future<void> syncTokenWithServer({required String authToken}) async {
    _authToken = authToken;
    await initialize();

    final fcmToken = await _messaging.getToken();
    await _sendTokenToServer(fcmToken, authToken: authToken);

    _tokenRefreshSubscription ??= _messaging.onTokenRefresh.listen((token) {
      final currentAuthToken = _authToken;

      if (currentAuthToken == null) return;

      unawaited(_sendTokenToServer(token, authToken: currentAuthToken));
    });
  }

  Future<void> removeTokenFromServer({required String authToken}) async {
    final fcmToken = await _messaging.getToken();

    if (fcmToken == null || fcmToken.isEmpty) {
      _authToken = null;
      return;
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/fcm-token');

    try {
      await http
          .delete(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $authToken',
            },
            body: jsonEncode({'token': fcmToken}),
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Token lokal tetap boleh logout walau unregister ke server gagal.
    } finally {
      _authToken = null;
    }
  }

  Future<void> disposeTokenSync() async {
    _authToken = null;
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;
  }

  Future<void> _sendTokenToServer(
    String? fcmToken, {
    required String authToken,
  }) async {
    if (fcmToken == null || fcmToken.isEmpty) return;

    final uri = Uri.parse('${ApiConfig.baseUrl}/fcm-token');

    try {
      await http
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $authToken',
            },
            body: jsonEncode({
              'token': fcmToken,
              'platform': defaultTargetPlatform.name,
            }),
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Sinkronisasi token akan dicoba lagi saat token refresh/login berikutnya.
    }
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();

    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    await _localNotifications.show(
      id: message.hashCode,
      title: title ?? 'KostReview',
      body: body ?? '',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'kostreview_default_channel',
          'KostReview Notifications',
          channelDescription: 'Notifikasi utama aplikasi KostReview',
          importance: Importance.high,
          priority: Priority.high,
          icon: 'ic_notification',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('Notification opened: ${message.data}');
  }
}
