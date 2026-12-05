import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:wakelock_plus/wakelock_plus.dart';

/// 휴식 종료 알림과 화면 꺼짐 방지.
/// 플러그인이 없는 환경(테스트 등)에서는 조용히 무시한다.
class RestNotifier {
  RestNotifier._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static bool _permissionAsked = false;
  static const _id = 531;

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> init() async {
    if (!_supported || _ready) return;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_rest'),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('RestNotifier.init 실패: $e');
    }
  }

  static AndroidFlutterLocalNotificationsPlugin? get _androidImpl =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// 첫 트레이닝 진입 시 한 번 알림 권한 요청 (Android 13+)
  static Future<void> ensurePermission() async {
    if (!_ready || _permissionAsked) return;
    _permissionAsked = true;
    try {
      await _androidImpl?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('알림 권한 요청 실패: $e');
    }
  }

  /// [at] 시각에 휴식 종료 알림 예약
  static Future<void> schedule(DateTime at, {required String body}) async {
    if (!_ready || !at.isAfter(DateTime.now())) return;
    try {
      final exact =
          await _androidImpl?.canScheduleExactNotifications() ?? false;
      await _plugin.zonedSchedule(
        id: _id,
        title: '휴식 끝!',
        body: body,
        scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'rest_timer',
            '휴식 타이머',
            channelDescription: '세트 사이 휴식이 끝나면 알려줍니다',
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.alarm,
            icon: 'ic_stat_rest',
            color: Color(0xFFD4FF3A),
          ),
        ),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('휴식 알림 예약 실패: $e');
    }
  }

  static Future<void> cancel() async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: _id);
    } catch (e) {
      debugPrint('휴식 알림 취소 실패: $e');
    }
  }

  /// 운동 중 화면 꺼짐 방지
  static Future<void> keepScreenOn(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (e) {
      debugPrint('화면 꺼짐 방지 설정 실패: $e');
    }
  }
}
