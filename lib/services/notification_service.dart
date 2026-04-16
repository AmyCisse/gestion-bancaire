// PATTERN OBSERVATEUR : les clients observent les crédits sur leurs comptes via FCM

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Interface Observer
abstract class NotificationObserver {
  void onNotificationReceived(String title, String body);
}

// Subject (Observable)
class NotificationService {
  // Singleton
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  final List<NotificationObserver> _observers = [];

  // ─── Observer Pattern ─────────────────────────────────────────
  void addObserver(NotificationObserver observer) {
    if (!_observers.contains(observer)) {
      _observers.add(observer);
    }
  }

  void removeObserver(NotificationObserver observer) {
    _observers.remove(observer);
  }

  void _notifyObservers(String title, String body) {
    for (final observer in _observers) {
      observer.onNotificationReceived(title, body);
    }
  }
  // ──────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    // Demander la permission
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    // Initialiser les notifications locales
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _localNotif.initialize(initSettings);

    // Écouter les messages en premier plan
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final title = message.notification?.title ?? 'Notification';
      final body = message.notification?.body ?? '';
      _showLocalNotification(title, body);
      _notifyObservers(title, body);
    });

    // Écouter les messages en arrière-plan
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final title = message.notification?.title ?? 'Notification';
      final body = message.notification?.body ?? '';
      _notifyObservers(title, body);
    });
  }

  Future<void> _showLocalNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'banking_channel',
      'Banking Notifications',
      channelDescription: 'Notifications for banking operations',
      importance: Importance.high,
      priority: Priority.high,
    );
    const notifDetails = NotificationDetails(android: androidDetails);
    await _localNotif.show(0, title, body, notifDetails);
  }

  Future<String?> getToken() async {
    return await _fcm.getToken();
  }
}
