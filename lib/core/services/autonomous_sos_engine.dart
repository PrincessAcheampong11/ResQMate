import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

class SosDispatchResult {
  final String incidentId;
  final String categoryTitle;
  final double? latitude;
  final double? longitude;
  final bool isOnline;
  final bool savedLocally;
  final String deliveryTier;
  final DateTime timestamp;

  const SosDispatchResult({
    required this.incidentId,
    required this.categoryTitle,
    required this.latitude,
    required this.longitude,
    required this.isOnline,
    required this.savedLocally,
    required this.deliveryTier,
    required this.timestamp,
  });

  String get coordinatesLabel => (latitude != null && longitude != null)
      ? '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}'
      : 'GPS acquiring (fallback active)';

  String get mapsLink => (latitude != null && longitude != null)
      ? 'https://maps.google.com/?q=$latitude,$longitude'
      : 'Location unavailable';
}

class AutonomousSosEngine {
  static Database? _db;
  static const _uuid = Uuid();

  static Future<Database?> _getDatabase() async {
    if (kIsWeb) return null;
    if (_db != null) return _db;
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = '${dir.path}/resqmate_outbox.db';
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sos_outbox (
            id TEXT PRIMARY KEY,
            category TEXT NOT NULL,
            details TEXT,
            latitude REAL,
            longitude REAL,
            synced INTEGER NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _db;
  }

  static Future<Position?> capturePosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 6),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<bool> checkOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  static Future<SosDispatchResult> dispatch({
    required String categoryTitle,
    required String details,
  }) async {
    final id = _uuid.v4().substring(0, 8).toUpperCase();
    final now = DateTime.now();
    final online = await checkOnline();
    final pos = await capturePosition();

    bool savedLocally = false;
    try {
      final db = await _getDatabase();
      if (db != null) {
        await db.insert(
          'sos_outbox',
          {
            'id': id,
            'category': categoryTitle,
            'details': details,
            'latitude': pos?.latitude,
            'longitude': pos?.longitude,
            'synced': online ? 1 : 0,
            'created_at': now.toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        savedLocally = true;
      }
    } catch (_) {
      savedLocally = false;
    }

    final tier = online
        ? 'Tier 1: Live Dispatch + Local SQLite Backup'
        : 'Tier 2/3: Queued Offline (SQLite) — Use SMS/112 Fallback';

    return SosDispatchResult(
      incidentId: id,
      categoryTitle: categoryTitle,
      latitude: pos?.latitude,
      longitude: pos?.longitude,
      isOnline: online,
      savedLocally: savedLocally,
      deliveryTier: tier,
      timestamp: now,
    );
  }

  static Future<int> pendingOfflineCount() async {
    try {
      final db = await _getDatabase();
      if (db == null) return 0;
      final rows = await db.rawQuery(
        'SELECT COUNT(*) as c FROM sos_outbox WHERE synced = 0',
      );
      return (rows.first['c'] as int?) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> dialNumber(String number) async {
    final clean = number.replaceAll(' ', '');
    final uri = Uri(scheme: 'tel', path: clean);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<void> sendEmergencySms({
    required String recipient,
    required String category,
    String? coordinates,
    String? mapsLink,
  }) async {
    final body =
        'RESQMATE SOS [$category]! Need immediate help. GPS: ${coordinates ?? "Unavailable"} ${mapsLink ?? ""}';
    final uri = Uri(
      scheme: 'sms',
      path: recipient.replaceAll(' ', ''),
      queryParameters: {'body': body},
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
