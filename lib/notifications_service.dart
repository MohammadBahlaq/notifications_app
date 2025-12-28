import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:short_navigation/short_navigation.dart';
import 'package:timezone/data/latest.dart';
import 'package:timezone/timezone.dart';

class NotificationsService {
  NotificationsService._();

  static NotificationsService instance = NotificationsService._();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  final _locafNotifications = FlutterLocalNotificationsPlugin();

  bool _isFlutterLocalNotificationsInitialized = false;

  Future<void> initializeNotifications() async {
    initializeTimeZones();

    TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
    setLocalLocation(getLocation(info.localizedName!.name));

    await _setupLocalNotifications();
    await _setupMessageHandlers();

    // print("getToken: ${await _firebaseMessaging.getToken()}");
    //!dYdfbaGUT82MwzvbzFwNzJ:APA91bFaocLcqdWn_vyf8YUUkfFvrPYgZ2zIlH-1-BwQew2h7fUrmLAKrFe2jN0aAxyUiS__b7te_s18jIyScYg-mP5sxJWUUtQ8FAVsNyAqwlL9RGQtSUg
  }

  AndroidNotificationChannel get getAndroidChannel {
    return const AndroidNotificationChannel(
      'high_importance_channel', // id
      'High Importance Notifications', // title
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
      playSound: true,
    );
  }

  NotificationDetails get getNotificationDetailes {
    final channel = getAndroidChannel;

    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        importance: Importance.max,
        priority: Priority.max,
        // icon: '@mipmap/launcher_icon',
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  Future<void> showNotification(String title, String body) async {
    await _locafNotifications.show(
      1,
      title,
      body,
      getNotificationDetailes,
      payload: "payload",
    );
  }

  Future<void> schedualNotifications(
    String title,
    String body,
    int hour,
    int minits,
  ) async {
    DateTime currentDate = DateTime.now();
    TZDateTime tzDateTime = TZDateTime(
      local,
      currentDate.year,
      currentDate.month,
      currentDate.day,
      hour,
      minits,
    );

    await _locafNotifications.zonedSchedule(
      0,
      title,
      body,
      tzDateTime,
      // TZDateTime.now(local).add(Duration(seconds: 3)),
      getNotificationDetailes,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  //!Set Notifications Handlers
  Future<void> _setupMessageHandlers() async {
    FirebaseMessaging.onMessage.listen(_showForGroundNotifications);

    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

    // FirebaseMessaging.instance.onTokenRefresh.listen((event) {});

    final initialMessage = await _firebaseMessaging.getInitialMessage();

    if (initialMessage != null) _handleBackgroundMessage(initialMessage);
  }

  Future<void> _showForGroundNotifications(RemoteMessage? message) async {
    final RemoteNotification? notification = message?.notification;
    // final AndroidNotification? android = message?.notification?.android;
    // final AppleNotification? apple = message?.notification?.apple;

    if (notification != null) {
      _locafNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        getNotificationDetailes,
        payload: json.encode(message?.data),
      );
    }
  }

  Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    if (message.data['type'] == 'chat') {
      //open chat screen
      Go.to(Scaffold(body: Container(color: Colors.blue)));
    }
  }

  //!Set Local Notifications
  Future<void> _setupLocalNotifications() async {
    if (_isFlutterLocalNotificationsInitialized) return;

    await _implementationChanel();

    await _initializeLocalNotifications();

    await _requestPermision();

    _isFlutterLocalNotificationsInitialized = true;
  }

  Future<void> _implementationChanel() async {
    if (Platform.isAndroid) {
      await _locafNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(getAndroidChannel);
    } else if (Platform.isIOS) {
      await _locafNotifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const initializationSettingsIOS = DarwinInitializationSettings();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('mipmap/ic_launcher');

    const initializationSettings = InitializationSettings(
      iOS: initializationSettingsIOS,
      android: initializationSettingsAndroid,
    );

    await _locafNotifications.initialize(initializationSettings);

    // onDidReceiveNotificationResponse: (notificationResponse) async {
    //   log("onDidReceiveNotificationResponse");
    // },
  }

  Future<void> _requestPermision() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }
}
