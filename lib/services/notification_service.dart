import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    _initialized = true;
  }

  Future<void> scheduleReminders() async {
    await init();
    // Daily evening reminder to log expenses
    await _plugin.periodicallyShow(
      1,
      '💰 Don\'t forget to log today\'s expenses!',
      'Tap to quickly add your transactions for today.',
      RepeatInterval.daily,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'reminders', 'Daily Reminders',
          channelDescription: 'Daily expense logging reminders',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> sendBudgetAlert({
    required String budgetName,
    required double percentage,
  }) async {
    await init();
    final isOver = percentage >= 1.0;
    await _plugin.show(
      2,
      isOver ? '🚨 Budget Exceeded!' : '⚠️ Budget Warning',
      isOver
          ? 'You\'ve exceeded your $budgetName budget!'
          : '$budgetName budget is at ${(percentage * 100).toStringAsFixed(0)}%',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_alerts', 'Budget Alerts',
          channelDescription: 'Budget overspending alerts',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> sendGoalAchieved(String goalName) async {
    await init();
    await _plugin.show(
      3,
      '🎉 Goal Achieved!',
      'You\'ve reached your "$goalName" goal! Amazing work!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'goal_alerts', 'Goal Alerts',
          channelDescription: 'Goal milestone notifications',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
