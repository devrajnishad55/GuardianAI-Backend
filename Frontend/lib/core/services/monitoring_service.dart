import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import 'storage_service.dart';

class MonitoringService {
  // =========================================================
  // NATIVE ANDROID CHANNEL
  // =========================================================

  static const MethodChannel _nativeCameraChannel =
      MethodChannel('guardian_ai/native_camera');

  // =========================================================
  // NOTIFICATION
  // =========================================================

  static const String notificationChannelId =
      'guardian_ai_monitoring';

  static const int notificationId = 888;

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // =========================================================
  // MONITORING STATE
  // =========================================================

  static bool _monitoring = false;

  static int? _monitoringUserId;

  // =========================================================
  // INITIALIZE
  // =========================================================

  static Future<void> initialize() async {
    print(
      '========================================',
    );
    print(
      'INITIALIZING GUARDIAN AI MONITORING',
    );
    print(
      '========================================',
    );

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      settings: initializationSettings,
    );

    const AndroidNotificationChannel channel =
        AndroidNotificationChannel(
      notificationChannelId,
      'Guardian AI Monitoring',
      description:
          'Notification shown while Guardian AI monitoring is active.',
      importance: Importance.low,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          channel,
        );

    print(
      'Guardian AI monitoring initialized.',
    );
  }

  // =========================================================
  // START MONITORING
  // =========================================================

  static Future<void> startMonitoring() async {
    print(
      '========================================',
    );
    print(
      'STARTING GUARDIAN AI MONITORING',
    );
    print(
      '========================================',
    );

    // =======================================================
    // CAMERA PERMISSION
    // =======================================================

    PermissionStatus cameraStatus =
        await Permission.camera.status;

    print(
      'Camera permission status: $cameraStatus',
    );

    if (!cameraStatus.isGranted) {
      print(
        'Requesting camera permission...',
      );

      cameraStatus =
          await Permission.camera.request();

      print(
        'Camera permission result: $cameraStatus',
      );
    }

    if (!cameraStatus.isGranted) {
      throw Exception(
        'Camera permission is required for Guardian AI monitoring.',
      );
    }

    // =======================================================
    // LOCATION PERMISSION
    // =======================================================

    PermissionStatus locationStatus =
        await Permission.locationWhenInUse.status;

    print(
      'Location permission status: $locationStatus',
    );

    if (!locationStatus.isGranted) {
      print(
        'Requesting location permission...',
      );

      locationStatus =
          await Permission.locationWhenInUse.request();

      print(
        'Location permission result: $locationStatus',
      );
    }

    if (!locationStatus.isGranted) {
      throw Exception(
        'Location permission is required for Guardian AI monitoring.',
      );
    }

    // =======================================================
    // USER ID
    // =======================================================

    final userId =
        await StorageService.getUserId();

    if (userId == null) {
      throw Exception(
        'Logged-in user ID not found.',
      );
    }

    _monitoringUserId = userId;

    print(
      '========================================',
    );
    print(
      'MONITORING USER ID',
    );
    print(
      'User ID : $userId',
    );
    print(
      '========================================',
    );

    // =======================================================
    // AUTH TOKEN
    // =======================================================

    final token =
        await StorageService.getToken();

    if (token == null || token.trim().isEmpty) {
      print(
        '========================================',
      );
      print(
        'AUTHENTICATION TOKEN NOT FOUND',
      );
      print(
        '========================================',
      );

      throw Exception(
        'Authentication token not found. Please login again.',
      );
    }

    print(
      'Authentication token available.',
    );

    // IMPORTANT:
    // Token itself is NOT printed for security reasons.

    // =======================================================
    // CHECK CURRENT STATE
    // =======================================================

    if (_monitoring) {
      print(
        'Guardian AI monitoring already running.',
      );

      return;
    }

    // =======================================================
    // START NATIVE CAMERA SERVICE
    // =======================================================

    print(
      '========================================',
    );
    print(
      'STARTING NATIVE CAMERA SERVICE',
    );
    print(
      '========================================',
    );

    try {
      final result =
          await _nativeCameraChannel.invokeMethod<bool>(
        'startNativeCamera',
        {
          'userId': userId,

          // =================================================
          // IMPORTANT
          // JWT TOKEN SENT TO NATIVE ANDROID SERVICE
          // =================================================
          'token': token,
        },
      );

      if (result != true) {
        throw Exception(
          'Native Guardian Camera Service failed to start.',
        );
      }

      _monitoring = true;

      print(
        '========================================',
      );
      print(
        'GUARDIAN AI NATIVE MONITORING STARTED',
      );
      print(
        'User ID : $userId',
      );
      print(
        'Authentication token sent to native service.',
      );
      print(
        '========================================',
      );
    } on PlatformException catch (e) {
      _monitoring = false;

      print(
        '========================================',
      );
      print(
        'NATIVE CAMERA SERVICE ERROR',
      );
      print(
        'Code    : ${e.code}',
      );
      print(
        'Message : ${e.message}',
      );
      print(
        'Details : ${e.details}',
      );
      print(
        '========================================',
      );

      throw Exception(
        'Unable to start Guardian AI native camera service.',
      );
    } catch (e) {
      _monitoring = false;

      print(
        '========================================',
      );
      print(
        'MONITORING START ERROR',
      );
      print(
        'Error: $e',
      );
      print(
        '========================================',
      );

      rethrow;
    }
  }

  // =========================================================
  // STOP MONITORING
  // =========================================================

  static Future<void> stopMonitoring() async {
    print(
      '========================================',
    );
    print(
      'STOPPING GUARDIAN AI MONITORING',
    );
    print(
      '========================================',
    );

    try {
      await _nativeCameraChannel.invokeMethod(
        'stopNativeCamera',
      );

      _monitoring = false;
      _monitoringUserId = null;

      print(
        '========================================',
      );
      print(
        'GUARDIAN AI MONITORING STOPPED',
      );
      print(
        '========================================',
      );
    } on PlatformException catch (e) {
      print(
        '========================================',
      );
      print(
        'NATIVE CAMERA STOP ERROR',
      );
      print(
        'Code    : ${e.code}',
      );
      print(
        'Message : ${e.message}',
      );
      print(
        '========================================',
      );

      _monitoring = false;
      _monitoringUserId = null;
    } catch (e) {
      print(
        'Monitoring stop error: $e',
      );

      _monitoring = false;
      _monitoringUserId = null;
    }
  }

  // =========================================================
  // MONITORING STATUS
  // =========================================================

  static Future<bool> isMonitoringRunning() async {
    print(
      'Guardian AI monitoring status: $_monitoring',
    );

    return _monitoring;
  }

  // =========================================================
  // CURRENT USER ID
  // =========================================================

  static int? get monitoringUserId {
    return _monitoringUserId;
  }
}