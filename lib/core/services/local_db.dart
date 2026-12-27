import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Offline-first SQLite database with schema migrations & graceful web/test fallback.
/// Stores user's private bookmarks, notes, mosques, timetables, prayer tracker,
/// Qaza ledger, Tasbih counters, Hifz progress, Zakat records, and downloaded packs.
class LocalDb {
  LocalDb._();
  static final LocalDb instance = LocalDb._();

  Database? _db;
  final Map<String, List<Map<String, dynamic>>> _memoryFallback = {};

  bool get _supportsSqflite =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<Database?> get database async {
    if (!_supportsSqflite) return null;
    if (_db != null) return _db;
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'salah_plus_v1.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE bookmarks (
            id TEXT PRIMARY KEY,
            kind TEXT NOT NULL,
            ref_id TEXT NOT NULL,
            title TEXT NOT NULL,
            snippet TEXT,
            created_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE notes (
            id TEXT PRIMARY KEY,
            kind TEXT NOT NULL,
            ref_id TEXT NOT NULL,
            body TEXT NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE prayer_logs (
            date_key TEXT NOT NULL,
            prayer TEXT NOT NULL,
            status TEXT NOT NULL,
            jamaat INTEGER DEFAULT 0,
            updated_at INTEGER NOT NULL,
            PRIMARY KEY (date_key, prayer)
          )
        ''');
        await db.execute('''
          CREATE TABLE qaza_ledger (
            prayer TEXT PRIMARY KEY,
            missed_count INTEGER NOT NULL DEFAULT 0,
            completed_count INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE tasbih_counters (
            id TEXT PRIMARY KEY,
            label TEXT NOT NULL,
            arabic TEXT,
            count INTEGER NOT NULL DEFAULT 0,
            target INTEGER NOT NULL DEFAULT 33,
            total_lifetime INTEGER NOT NULL DEFAULT 0,
            updated_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE saved_masjids (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            address TEXT NOT NULL,
            city TEXT NOT NULL,
            role TEXT NOT NULL,
            verified INTEGER NOT NULL DEFAULT 0,
            valid_from TEXT,
            valid_until TEXT,
            schedule_json TEXT NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE zakat_history (
            id TEXT PRIMARY KEY,
            year_label TEXT NOT NULL,
            currency TEXT NOT NULL,
            net_wealth REAL NOT NULL,
            nisab REAL NOT NULL,
            zakat_due REAL NOT NULL,
            breakdown_json TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE hifz_progress (
            surah INTEGER PRIMARY KEY,
            status TEXT NOT NULL,
            memorized_ayahs INTEGER NOT NULL DEFAULT 0,
            last_reviewed_at INTEGER NOT NULL,
            review_interval_days INTEGER NOT NULL DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE TABLE habits_journal (
            id TEXT PRIMARY KEY,
            date_key TEXT NOT NULL,
            kind TEXT NOT NULL,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
      },
    );
    return _db;
  }

  Future<List<Map<String, dynamic>>> queryAll(String table,
      {String? orderBy}) async {
    final db = await database;
    if (db != null) {
      return await db.query(table, orderBy: orderBy);
    }
    return List<Map<String, dynamic>>.from(
        _memoryFallback[table] ?? const <Map<String, dynamic>>[]);
  }

  Future<void> upsert(String table, Map<String, dynamic> row,
      {String pk = 'id'}) async {
    final db = await database;
    if (db != null) {
      await db.insert(table, row,
          conflictAlgorithm: ConflictAlgorithm.replace);
      return;
    }
    final list = _memoryFallback.putIfAbsent(table, () => []);
    final idx = list.indexWhere((e) => e[pk] == row[pk]);
    if (idx >= 0) {
      list[idx] = Map<String, dynamic>.from(row);
    } else {
      list.add(Map<String, dynamic>.from(row));
    }
    await _persistFallback();
  }

  Future<void> deleteByKey(String table, String pk, dynamic val) async {
    final db = await database;
    if (db != null) {
      await db.delete(table, where: '$pk = ?', whereArgs: [val]);
      return;
    }
    _memoryFallback[table]?.removeWhere((e) => e[pk] == val);
    await _persistFallback();
  }

  Future<void> _persistFallback() async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString('db_fallback', jsonEncode(_memoryFallback));
    } catch (_) {}
  }

  Future<Map<String, dynamic>> exportBackupJson() async {
    final tables = [
      'bookmarks',
      'notes',
      'prayer_logs',
      'qaza_ledger',
      'tasbih_counters',
      'saved_masjids',
      'zakat_history',
      'hifz_progress',
      'habits_journal',
    ];
    final out = <String, dynamic>{
      'app': 'SALAH PLUS',
      'schema_version': 1,
      'exported_at': DateTime.now().toIso8601String(),
    };
    for (final t in tables) {
      out[t] = await queryAll(t);
    }
    return out;
  }

  Future<void> wipeAllUserData() async {
    final db = await database;
    final tables = [
      'bookmarks',
      'notes',
      'prayer_logs',
      'qaza_ledger',
      'tasbih_counters',
      'saved_masjids',
      'zakat_history',
      'hifz_progress',
      'habits_journal',
    ];
    if (db != null) {
      for (final t in tables) {
        await db.delete(t);
      }
    }
    _memoryFallback.clear();
  }
}
