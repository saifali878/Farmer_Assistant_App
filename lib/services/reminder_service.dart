import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class ReminderService {
  ReminderService._();

  static final FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    final localTimeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localTimeZone.identifier));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(android: androidSettings);

    await notifications.initialize(settings);

    final android = notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();

    _initialized = true;
  }

  static String get _uid {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Please login first.');
    return user.uid;
  }

  static CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .collection('reminders');

  static Stream<QuerySnapshot<Map<String, dynamic>>> getReminders() {
    return _collection.orderBy('scheduledAt').snapshots();
  }

  static Future<void> addReminder({
    required String title,
    required String type,
    required String notes,
    required DateTime scheduledAt,
  }) async {
    if (!_initialized) await initialize();

    if (scheduledAt.isBefore(DateTime.now())) {
      throw Exception('Please select a future date and time.');
    }

    final doc = _collection.doc();

    await doc.set({
      'title': title,
      'type': type,
      'notes': notes,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'createdAt': FieldValue.serverTimestamp(),
      'completed': false,
    });

    try {
      await scheduleNotification(
        id: doc.id.hashCode & 0x7fffffff,
        title: title,
        body: notes.isEmpty ? 'Your farming reminder is due.' : notes,
        scheduledAt: scheduledAt,
      );
    } catch (e) {
      await doc.delete();
      rethrow;
    }
  }

  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    final scheduled = tz.TZDateTime.from(scheduledAt, tz.local);

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'farmer_reminders',
        'Farming Reminders',
        channelDescription: 'Crop and farm activity reminders',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );

    await notifications.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  static Future<void> deleteReminder(String id) async {
    await notifications.cancel(id.hashCode & 0x7fffffff);
    await _collection.doc(id).delete();
  }
}
