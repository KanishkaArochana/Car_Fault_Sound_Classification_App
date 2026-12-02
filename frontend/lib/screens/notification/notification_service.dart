import 'package:flutter/foundation.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
  });
}

class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'notif_1',
      title: 'Maintenance Reminder: Toyota Corolla',
      body: 'Your routine oil & filter service is due in 500 km. Check your Maintenance Log for details.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
      isRead: false,
    ),
    AppNotification(
      id: 'notif_2',
      title: 'Diagnostic Alert: P0301 Misfire',
      body: 'Cylinder 1 Misfire was flagged in your recent check. Tap to review recommended repair steps.',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      isRead: false,
    ),
    AppNotification(
      id: 'notif_3',
      title: 'Brake Inspection In Progress',
      body: 'Honda Civic (WP-KX-8910) front brake pad inspection has been marked as In Progress.',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    AppNotification(
      id: 'notif_4',
      title: 'Welcome to Car Fault Sound AI',
      body: 'Use Sound Detection to diagnose unusual engine noises or look up OBD-II codes anytime.',
      timestamp: DateTime.now().subtract(const Duration(days: 4)),
      isRead: true,
    ),
  ];

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void toggleReadStatus(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = !_notifications[index].isRead;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    bool changed = false;
    for (final n in _notifications) {
      if (!n.isRead) {
        n.isRead = true;
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  void deleteNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void clearAllNotifications() {
    if (_notifications.isNotEmpty) {
      _notifications.clear();
      notifyListeners();
    }
  }
}
