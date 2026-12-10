import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class AuthorityItem {
  final String id;
  final String title;
  final String bypasses;
  final Permission permission;
  final bool granted;
  final bool androidOnly;

  const AuthorityItem({
    required this.id,
    required this.title,
    required this.bypasses,
    required this.permission,
    required this.granted,
    this.androidOnly = false,
  });
}

class AuthorityService {
  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<List<AuthorityItem>> checkAll() async {
    final specs = <(String, String, String, Permission, bool)>[
      (
        'gps_foreground',
        'Precise GPS Location',
        'Locks onto meter-level coordinates immediately on SOS.',
        Permission.locationWhenInUse,
        false,
      ),
      (
        'gps_background',
        'Background Always-On GPS',
        'Continues live responder tracking even when the screen locks.',
        Permission.locationAlways,
        false,
      ),
      (
        'notifications',
        'High-Priority Emergency Alerts',
        'Delivers urgent alerts immediately (Time-Sensitive on iOS).',
        Permission.notification,
        false,
      ),
      (
        'battery',
        'Ignore Battery Optimization',
        'Prevents Android Doze & OEM battery killers from sleeping ResQMate.',
        Permission.ignoreBatteryOptimizations,
        true,
      ),
      (
        'dnd',
        'Bypass Do Not Disturb (DND)',
        'Rings through silent/DND modes when a nearby SOS arrives.',
        Permission.accessNotificationPolicy,
        true,
      ),
      (
        'overlay',
        'Display Over Other Apps / Lock Screen',
        'Pops emergency alerts above active apps and locked displays.',
        Permission.systemAlertWindow,
        true,
      ),
      (
        'call',
        'Direct Emergency Call Authority',
        'Enables rapid cellular dialing to 112/191/192/193 without data.',
        Permission.phone,
        true,
      ),
      (
        'sms',
        'Autonomous SMS SOS Fallback',
        'Dispatches GPS coordinates via SMS when mobile internet is down.',
        Permission.sms,
        true,
      ),
    ];

    final results = <AuthorityItem>[];
    for (final s in specs) {
      if (s.$5 && !_isAndroid && !kIsWeb) continue;
      bool isGranted = false;
      if (!kIsWeb) {
        try {
          final status = await s.$4.status;
          isGranted = status.isGranted || status.isLimited;
        } catch (_) {
          isGranted = false;
        }
      }
      results.add(
        AuthorityItem(
          id: s.$1,
          title: s.$2,
          bypasses: s.$3,
          permission: s.$4,
          granted: isGranted,
          androidOnly: s.$5,
        ),
      );
    }
    return results;
  }

  static Future<bool> requestOne(Permission permission) async {
    if (kIsWeb) return false;
    try {
      final status = await permission.request();
      if (status.isPermanentlyDenied || status.isRestricted) {
        await openAppSettings();
      }
      return status.isGranted || status.isLimited;
    } catch (_) {
      await openAppSettings();
      return false;
    }
  }

  static Future<void> requestAllCritical() async {
    if (kIsWeb) return;
    final items = await checkAll();
    for (final item in items) {
      if (!item.granted) {
        try {
          await item.permission.request();
        } catch (_) {}
      }
    }
  }
}
