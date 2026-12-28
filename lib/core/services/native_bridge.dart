import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class CompassReading {
  final bool available;
  final double heading;
  final int accuracy;
  final double magneticField;
  final double declination;

  const CompassReading({
    required this.available,
    required this.heading,
    required this.accuracy,
    required this.magneticField,
    this.declination = 0,
  });

  bool get hasInterference => magneticField > 65.0;
}

class NotificationHealth {
  final bool notificationsEnabled;
  final bool exactAlarmAllowed;
  final bool ignoringBatteryOptimization;
  final bool dndAccessGranted;
  final bool adhanChannelMuted;
  final int scheduledAlarmCount;
  final String manufacturer;
  final String model;
  final int sdkInt;

  const NotificationHealth({
    required this.notificationsEnabled,
    required this.exactAlarmAllowed,
    required this.ignoringBatteryOptimization,
    required this.dndAccessGranted,
    required this.adhanChannelMuted,
    required this.scheduledAlarmCount,
    required this.manufacturer,
    required this.model,
    required this.sdkInt,
  });

  factory NotificationHealth.unavailable() => const NotificationHealth(
        notificationsEnabled: false,
        exactAlarmAllowed: false,
        ignoringBatteryOptimization: false,
        dndAccessGranted: false,
        adhanChannelMuted: false,
        scheduledAlarmCount: 0,
        manufacturer: 'Non-Android',
        model: '',
        sdkInt: 0,
      );

  bool get isHealthy =>
      notificationsEnabled && exactAlarmAllowed && !adhanChannelMuted;
}

class NativeBridge {
  static const _channel = MethodChannel('com.salahplus.app/native');
  static const _compassChannel = EventChannel('com.salahplus.app/compass');
  static const _audioEventsChannel =
      EventChannel('com.salahplus.app/audio_events');

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<bool> requestNotificationPermission() async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('requestNotificationPermission') ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> requestLocationPermission() async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('requestLocationPermission') ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setCompassLocation(double lat, double lng) async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('setCompassLocation', {'lat': lat, 'lng': lng});
    } catch (_) {}
  }

  static Future<({String uri, String name})?> pickAudioFile() async {
    if (!_isAndroid) return null;
    try {
      final map = await _channel.invokeMapMethod<String, dynamic>('pickAudioFile');
      if (map == null || map['uri'] == null) return null;
      return (uri: map['uri'].toString(), name: (map['name'] ?? 'Custom Audio').toString());
    } catch (_) {
      return null;
    }
  }

  static Future<bool> scheduleAlarms(List<Map<String, dynamic>> alarms) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('scheduleAlarms', {
            'alarmsJson': jsonEncode(alarms),
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> cancelAllAlarms() async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('cancelAllAlarms') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> testAdhan({
    required String title,
    required String body,
    String audioUrl = 'raw://adhan_makkah',
  }) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('testAdhan', {
            'title': title,
            'body': body,
            'audioUrl': audioUrl,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<NotificationHealth> getNotificationHealth() async {
    if (!_isAndroid) return NotificationHealth.unavailable();
    try {
      final map = await _channel
          .invokeMapMethod<String, dynamic>('getNotificationHealth');
      if (map == null) return NotificationHealth.unavailable();
      return NotificationHealth(
        notificationsEnabled: map['notificationsEnabled'] == true,
        exactAlarmAllowed: map['exactAlarmAllowed'] == true,
        ignoringBatteryOptimization: map['ignoringBatteryOptimization'] == true,
        dndAccessGranted: map['dndAccessGranted'] == true,
        adhanChannelMuted: map['adhanChannelMuted'] == true,
        scheduledAlarmCount: (map['scheduledAlarmCount'] as num?)?.toInt() ?? 0,
        manufacturer: (map['manufacturer'] ?? '').toString(),
        model: (map['model'] ?? '').toString(),
        sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return NotificationHealth.unavailable();
    }
  }

  static Future<void> openNotificationSettings() async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('openNotificationSettings');
    } catch (_) {}
  }

  static Future<void> openExactAlarmSettings() async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('openExactAlarmSettings');
    } catch (_) {}
  }

  static Future<void> openBatterySettings() async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('openBatterySettings');
    } catch (_) {}
  }

  static Future<void> openDndSettings() async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('openDndSettings');
    } catch (_) {}
  }

  static Future<bool> setMosqueSilentMode(bool enabled) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('setMosqueSilentMode', {
            'enabled': enabled,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> playAudio({
    required String url,
    required String title,
    String subtitle = '',
    double speed = 1.0,
  }) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('playAudio', {
            'url': url,
            'title': title,
            'subtitle': subtitle,
            'speed': speed,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> playAudioQueue({
    required List<String> urls,
    required List<String> titles,
    int startIndex = 0,
    String subtitle = 'Quran Recitation',
    double speed = 1.0,
  }) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('playAudioQueue', {
            'urls': urls,
            'titles': titles,
            'startIndex': startIndex,
            'subtitle': subtitle,
            'speed': speed,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<({String route, String adhanId, String title})?> consumeLaunchRoute() async {
    if (!_isAndroid) return null;
    try {
      final map = await _channel.invokeMapMethod<String, dynamic>('consumeLaunchRoute');
      if (map == null || map['route'] == null) return null;
      return (
        route: map['route'].toString(),
        adhanId: (map['adhanId'] ?? 'adhan_makkah').toString(),
        title: (map['title'] ?? 'Adhan Call to Prayer').toString(),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<bool> downloadAndInstallApk({
    required String url,
    String fileName = 'SalahPlus-update.apk',
  }) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('downloadAndInstallApk', {
            'url': url,
            'fileName': fileName,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> speakText({required String text, String lang = 'ar'}) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('speakText', {
            'text': text,
            'lang': lang,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> pauseAudio() async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('pauseAudio');
    } catch (_) {}
  }

  static Future<void> resumeAudio() async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('resumeAudio');
    } catch (_) {}
  }

  static Future<void> stopAudio() async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('stopAudio');
    } catch (_) {}
  }

  static Future<void> updateWidgets(Map<String, String> payload) async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('updateWidgets', payload);
    } catch (_) {}
  }

  static Future<({double lat, double lng})?> getLastLocation() async {
    if (!_isAndroid) return null;
    try {
      final map =
          await _channel.invokeMapMethod<String, dynamic>('getLastLocation');
      if (map == null) return null;
      return (
        lat: (map['lat'] as num).toDouble(),
        lng: (map['lng'] as num).toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  static Stream<Map<String, dynamic>> audioEventsStream() {
    if (!_isAndroid) return const Stream.empty();
    return _audioEventsChannel
        .receiveBroadcastStream()
        .map((e) => (e is Map) ? Map<String, dynamic>.from(e) : <String, dynamic>{})
        .handleError((_) {});
  }

  static Stream<CompassReading> compassStream() {
    if (!_isAndroid) {
      return Stream.value(const CompassReading(
        available: false,
        heading: 0,
        accuracy: 0,
        magneticField: 0,
      ));
    }
    return _compassChannel.receiveBroadcastStream().map((event) {
      if (event is Map) {
        return CompassReading(
          available: event['available'] == true,
          heading: (event['heading'] as num?)?.toDouble() ?? 0.0,
          accuracy: (event['accuracy'] as num?)?.toInt() ?? 0,
          magneticField: (event['magneticField'] as num?)?.toDouble() ?? 45.0,
          declination: (event['declination'] as num?)?.toDouble() ?? 0.0,
        );
      }
      return const CompassReading(
        available: false,
        heading: 0,
        accuracy: 0,
        magneticField: 0,
      );
    }).handleError((_) {});
  }
}
