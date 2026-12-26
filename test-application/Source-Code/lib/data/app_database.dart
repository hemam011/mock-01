import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Local SQLite database for CalmCampus.
///
/// Privacy model (anonymous-first):
/// - booking_ids: anonymous booking token + channel/status only. No name/email/id.
/// - appointments: session logistics/status. No student identity columns.
/// - mood_records: private on-device mood/journal. No identity columns.
/// - counsellor_details: service role metadata (not student data).
/// - counsellor_availability: weekly slot configuration.
/// - app_settings: local consent/privacy flags.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const _dbName = 'calm_campus.db';
  static const _dbVersion = 1;

  Database? _db;
  Future<Database>? _opening;

  Future<Database> get database {
    final existing = _db;
    if (existing != null) return Future.value(existing);
    final pending = _opening;
    if (pending != null) return pending;
    final future = _open();
    _opening = future;
    return future.then((db) {
      _db = db;
      _opening = null;
      return db;
    });
  }

  @visibleForTesting
  void setTestDatabase(Database db) {
    _db = db;
  }

  @visibleForTesting
  Future<void> resetForTest() async {
    final db = _db;
    _db = null;
    _opening = null;
    if (db != null) await db.close();
  }

  /// In unit/widget tests (no native SQLite plugin), use an in-memory database
  /// so legacy SharedPreferences migration is exercised per test isolate.
  static bool useInMemoryForTests = false;

  Future<Database> _open() async {
    if (useInMemoryForTests) {
      final db = await openDatabase(
        inMemoryDatabasePath,
        version: _dbVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _create,
        onOpen: (db) async {
          await _seedCounsellors(db);
        },
      );
      await _migrateFromPrefsIfNeeded(db);
      return db;
    }
    final dbPath = await getDatabasesPath();
    final path = kIsWeb ? _dbName : p.join(dbPath, _dbName);
    final db = await openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _create,
      onOpen: (db) async {
        await _seedCounsellors(db);
      },
    );
    await _migrateFromPrefsIfNeeded(db);
    return db;
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE booking_ids (
        booking_id TEXT PRIMARY KEY,
        created_at TEXT NOT NULL,
        channel TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE appointments (
        id TEXT PRIMARY KEY,
        booking_id TEXT,
        type TEXT NOT NULL,            -- counselling | wellness
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        counsellor_type TEXT,
        when_label TEXT NOT NULL,
        scheduled_at TEXT,
        time_slot TEXT,
        channel TEXT NOT NULL,
        anonymous INTEGER NOT NULL DEFAULT 1,
        status TEXT NOT NULL,          -- pending|confirmed|completed|rejected|cancelled
        cancel_requested INTEGER NOT NULL DEFAULT 0,
        reschedule_requested INTEGER NOT NULL DEFAULT 0,
        requested_when_label TEXT,
        suggested_when_label TEXT,
        decision TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (booking_id) REFERENCES booking_ids(booking_id)
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_appointments_booking_id ON appointments(booking_id)',
    );
    await db.execute(
      'CREATE INDEX idx_appointments_status ON appointments(status)',
    );
    await db.execute(
      'CREATE INDEX idx_appointments_type ON appointments(type)',
    );

    await db.execute('''
      CREATE TABLE mood_records (
        id TEXT PRIMARY KEY,
        mood TEXT NOT NULL,
        journal TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_mood_records_created_at ON mood_records(created_at DESC)',
    );

    await db.execute('''
      CREATE TABLE counsellor_details (
        id TEXT PRIMARY KEY,
        display_name TEXT NOT NULL,
        role TEXT NOT NULL,
        speciality TEXT NOT NULL,
        contact_note TEXT NOT NULL,
        active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE counsellor_availability (
        weekday INTEGER NOT NULL,      -- 1=Mon .. 7=Sun (DateTime.weekday)
        time_slot TEXT NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1,
        PRIMARY KEY (weekday, time_slot)
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedCounsellors(Database db) async {
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM counsellor_details'),
        ) ??
        0;
    if (count > 0) return;
    const rows = [
      {
        'id': 'c-general',
        'display_name': 'Campus Counsellor',
        'role': 'General counsellor',
        'speciality': 'Everyday stress, studies, and campus life',
        'contact_note': 'Available through private chat, voice, or in person',
        'active': 1,
      },
      {
        'id': 'c-academic',
        'display_name': 'Academic Counsellor',
        'role': 'Academic counsellor',
        'speciality': 'Study pressure, focus, and workload balance',
        'contact_note': 'Available through private chat, voice, or in person',
        'active': 1,
      },
      {
        'id': 'c-wellness',
        'display_name': 'Wellness Coach',
        'role': 'Wellness coach',
        'speciality': 'Sleep, routines, and calming habits',
        'contact_note': 'Available through private chat, voice, or in person',
        'active': 1,
      },
      {
        'id': 'c-peer',
        'display_name': 'Peer Listener',
        'role': 'Peer listener',
        'speciality': 'A friendly, understanding ear from a trained peer',
        'contact_note': 'Available through private chat or in person',
        'active': 1,
      },
    ];
    for (final row in rows) {
      await db.insert(
        'counsellor_details',
        row,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> _migrateFromPrefsIfNeeded(Database db) async {
    Future<String?> readSetting(String key) async {
      final rows = await db.query(
        'app_settings',
        columns: ['value'],
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );
      return rows.isEmpty ? null : rows.first['value'] as String?;
    }

    Future<void> writeSetting(String key, String value) async {
      await db.insert('app_settings', {
        'key': key,
        'value': value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    final migrated = await readSetting('migrated_from_prefs_v1');
    if (migrated == '1') return;
    try {
      final prefs = await SharedPreferences.getInstance();

      final apptRaw = prefs.getString('calm_campus_appointments_v1');
      if (apptRaw != null && apptRaw.isNotEmpty) {
        final decoded = jsonDecode(apptRaw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is! Map) continue;
            final map = Map<String, dynamic>.from(item);
            final bookingId = map['bookingId'] as String?;
            if (bookingId != null && bookingId.isNotEmpty) {
              await db.insert('booking_ids', {
                'booking_id': bookingId,
                'created_at': _nowIso(),
                'channel': (map['channel'] as String?) ?? 'Private chat',
                'status': (map['status'] as String?) ?? 'pending',
              }, conflictAlgorithm: ConflictAlgorithm.ignore);
            }
            await db.insert(
              'appointments',
              _appointmentRowFromLegacy(map),
              conflictAlgorithm: ConflictAlgorithm.ignore,
            );
          }
        }
      }

      final moodRaw = prefs.getString('calm_campus_mood_checkins_v1');
      if (moodRaw != null && moodRaw.isNotEmpty) {
        final decoded = jsonDecode(moodRaw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is! Map) continue;
            final map = Map<String, dynamic>.from(item);
            await db.insert('mood_records', {
              'id': (map['id'] ?? '').toString(),
              'mood': (map['mood'] ?? 'Okay').toString(),
              'journal': (map['journal'] ?? '').toString(),
              'created_at': (map['createdAt'] ?? _nowIso()).toString(),
            }, conflictAlgorithm: ConflictAlgorithm.ignore);
          }
        }
      }

      final availRaw = prefs.getString(
        'calm_campus_counsellor_availability_v1',
      );
      if (availRaw != null && availRaw.isNotEmpty) {
        final decoded = jsonDecode(availRaw);
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          await writeSetting(
            'counsellor_accepting_requests',
            map['acceptingRequests'] != false ? '1' : '0',
          );
          final slots = map['enabledSlots'];
          if (slots is List) {
            await db.delete('counsellor_availability');
            for (final s in slots.whereType<String>()) {
              final parts = s.split('-');
              if (parts.length < 2) continue;
              final weekday = int.tryParse(parts.first);
              final slot = parts.sublist(1).join('-');
              if (weekday == null) continue;
              await db.insert('counsellor_availability', {
                'weekday': weekday,
                'time_slot': slot,
                'enabled': 1,
              }, conflictAlgorithm: ConflictAlgorithm.ignore);
            }
          }
        }
      }

      await writeSetting('migrated_from_prefs_v1', '1');
    } catch (e) {
      debugPrint('Prefs->DB migration skipped: $e');
      await writeSetting('migrated_from_prefs_v1', '1');
    }
  }

  Map<String, Object?> _appointmentRowFromLegacy(Map<String, dynamic> map) {
    final now = _nowIso();
    final scheduledAt = map['scheduledAt'];
    return {
      'id': (map['id'] ?? '').toString(),
      'booking_id': map['bookingId'],
      'type': (map['type'] ?? 'counselling').toString(),
      'title': (map['title'] ?? 'Appointment').toString(),
      'subtitle': (map['subtitle'] ?? '').toString(),
      'counsellor_type': map['counsellorType'],
      'when_label': (map['whenLabel'] ?? '').toString(),
      'scheduled_at': scheduledAt is String ? scheduledAt : null,
      'time_slot': map['timeSlot'],
      'channel': (map['channel'] ?? 'Private chat').toString(),
      'anonymous': (map['anonymous'] == false) ? 0 : 1,
      'status': (map['status'] ?? 'pending').toString(),
      'cancel_requested': map['cancelRequested'] == true ? 1 : 0,
      'reschedule_requested': map['rescheduleRequested'] == true ? 1 : 0,
      'requested_when_label': map['requestedWhenLabel'],
      'suggested_when_label': map['suggestedWhenLabel'],
      'decision': map['decision'],
      'created_at': now,
      'updated_at': now,
    };
  }

  String _nowIso() => DateTime.now().toIso8601String();

  // Settings -----------------------------------------------------------------
  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert('app_settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Booking IDs (anonymous) --------------------------------------------------
  Future<void> insertBookingId({
    required String bookingId,
    required String channel,
    required String status,
  }) async {
    final db = await database;
    await db.insert('booking_ids', {
      'booking_id': bookingId,
      'created_at': _nowIso(),
      'channel': channel,
      'status': status,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> updateBookingIdStatus(String bookingId, String status) async {
    final db = await database;
    await db.update(
      'booking_ids',
      {'status': status},
      where: 'booking_id = ?',
      whereArgs: [bookingId],
    );
  }

  Future<List<Map<String, Object?>>> listBookingIds() async {
    final db = await database;
    return db.query('booking_ids', orderBy: 'created_at DESC');
  }

  // Appointments -------------------------------------------------------------
  Future<List<Map<String, Object?>>> listAppointments() async {
    final db = await database;
    return db.query('appointments', orderBy: 'created_at DESC, id DESC');
  }

  Future<void> upsertAppointment(Map<String, Object?> row) async {
    final db = await database;
    final data = Map<String, Object?>.from(row);
    data['updated_at'] = _nowIso();
    data.putIfAbsent('created_at', () => _nowIso());
    final bookingId = data['booking_id'] as String?;
    if (bookingId != null && bookingId.isNotEmpty) {
      await insertBookingId(
        bookingId: bookingId,
        channel: (data['channel'] as String?) ?? 'Private chat',
        status: (data['status'] as String?) ?? 'pending',
      );
    }
    await db.insert(
      'appointments',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    if (bookingId != null && bookingId.isNotEmpty) {
      await updateBookingIdStatus(
        bookingId,
        (data['status'] as String?) ?? 'pending',
      );
    }
  }

  /// Synchronises the appointments and anonymous booking ID tables with the
  /// current in-memory list in one transaction. Removed rows (e.g. deleted
  /// appointments) are purged so they never reappear after a restart.
  Future<void> replaceAppointments(List<Map<String, Object?>> rows) async {
    final db = await database;
    await db.transaction((txn) async {
      final now = _nowIso();
      if (rows.isNotEmpty) {
        await txn.insert('app_settings', {
          'key': 'user_data_cleared',
          'value': '0',
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      final existing = await txn.query(
        'appointments',
        columns: ['id', 'created_at'],
      );
      final createdAtById = <String, String>{
        for (final r in existing)
          (r['id'] ?? '').toString(): (r['created_at'] ?? now).toString(),
      };
      final keepIds = <String>[];
      for (final row in rows) {
        final data = Map<String, Object?>.from(row);
        final id = (data['id'] ?? '').toString();
        if (id.isEmpty) continue;
        keepIds.add(id);
        data['created_at'] = createdAtById[id] ?? now;
        data['updated_at'] = now;
        final bookingId = data['booking_id'] as String?;
        final status = (data['status'] as String?) ?? 'pending';
        if (bookingId != null && bookingId.isNotEmpty) {
          await txn.insert('booking_ids', {
            'booking_id': bookingId,
            'created_at': now,
            'channel': (data['channel'] as String?) ?? 'Private chat',
            'status': status,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
          await txn.update(
            'booking_ids',
            {'status': status},
            where: 'booking_id = ?',
            whereArgs: [bookingId],
          );
        }
        await txn.insert(
          'appointments',
          data,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      if (keepIds.isEmpty) {
        await txn.delete('appointments');
      } else {
        final placeholders = List.filled(keepIds.length, '?').join(', ');
        await txn.delete(
          'appointments',
          where: 'id NOT IN ($placeholders)',
          whereArgs: keepIds,
        );
      }
      // Purge anonymous booking tokens that no longer have an appointment.
      final activeTokens = (await txn.query(
        'appointments',
        columns: ['booking_id'],
      )).map((r) => r['booking_id']).whereType<String>().toSet();
      final tokens = await txn.query('booking_ids', columns: ['booking_id']);
      for (final token in tokens) {
        final bookingId = token['booking_id'] as String?;
        if (bookingId != null && !activeTokens.contains(bookingId)) {
          await txn.delete(
            'booking_ids',
            where: 'booking_id = ?',
            whereArgs: [bookingId],
          );
        }
      }
    });
  }

  Future<void> deleteAppointment(String id) async {
    final db = await database;
    await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
    final remaining = await db.query('appointments', columns: ['booking_id']);
    final active = remaining
        .map((r) => r['booking_id'])
        .whereType<String>()
        .toSet();
    final tokens = await db.query('booking_ids', columns: ['booking_id']);
    for (final token in tokens) {
      final bookingId = token['booking_id'] as String?;
      if (bookingId != null && !active.contains(bookingId)) {
        await db.delete(
          'booking_ids',
          where: 'booking_id = ?',
          whereArgs: [bookingId],
        );
      }
    }
  }

  // Mood records (local only, no identity) -----------------------------------
  Future<List<Map<String, Object?>>> listMoodRecords() async {
    final db = await database;
    return db.query('mood_records', orderBy: 'created_at DESC');
  }

  Future<void> insertMoodRecord(Map<String, Object?> row) async {
    final db = await database;
    await db.insert(
      'mood_records',
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMoodRecord(String id) async {
    final db = await database;
    await db.delete('mood_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearMoodRecords() async {
    final db = await database;
    await db.delete('mood_records');
  }

  // Counsellor details / availability ----------------------------------------
  Future<List<Map<String, Object?>>> listCounsellors() async {
    final db = await database;
    return db.query(
      'counsellor_details',
      where: 'active = 1',
      orderBy:
          "CASE id WHEN 'c-general' THEN 0 WHEN 'c-academic' THEN 1 "
          "WHEN 'c-wellness' THEN 2 WHEN 'c-peer' THEN 3 ELSE 4 END, id",
    );
  }

  Future<({bool accepting, Set<String> slots})> getAvailability() async {
    final db = await database;
    final accepting =
        (await getSetting('counsellor_accepting_requests')) != '0';
    final rows = await db.query(
      'counsellor_availability',
      where: 'enabled = 1',
    );
    if (rows.isEmpty && await getSetting('availability_initialized') != '1') {
      // default: all enabled; mark initialized so an intentional empty set is respected.
      return (accepting: accepting, slots: <String>{});
    }
    return (
      accepting: accepting,
      slots: rows.map((r) => '${r['weekday']}-${r['time_slot']}').toSet(),
    );
  }

  Future<void> setAvailability({
    required bool acceptingRequests,
    required Set<String> enabledSlots,
  }) async {
    final db = await database;
    await setSetting(
      'counsellor_accepting_requests',
      acceptingRequests ? '1' : '0',
    );
    await setSetting('availability_initialized', '1');
    await db.transaction((txn) async {
      await txn.delete('counsellor_availability');
      for (final s in enabledSlots) {
        final parts = s.split('-');
        if (parts.length < 2) continue;
        final weekday = int.tryParse(parts.first);
        final slot = parts.sublist(1).join('-');
        if (weekday == null) continue;
        await txn.insert('counsellor_availability', {
          'weekday': weekday,
          'time_slot': slot,
          'enabled': 1,
        });
      }
    });
  }

  // Data deletion (privacy) --------------------------------------------------
  /// Deletes local mood records, appointments and anonymous booking IDs.
  /// Does NOT delete counsellor service configuration.
  Future<void> deleteLocalUserData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('mood_records');
      await txn.delete('appointments');
      await txn.delete('booking_ids');
      await txn.delete(
        'app_settings',
        where: 'key IN (?, ?, ?)',
        whereArgs: [
          'calm_campus_selected_mood',
          'calm_campus_reminders_enabled',
          'calm_campus_breathe_minutes',
        ],
      );
    });
    await setSetting('user_data_cleared', '1');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('calm_campus_mood_checkins_v1');
    await prefs.remove('calm_campus_appointments_v1');
    await prefs.remove('calm_campus_selected_mood');
    await prefs.remove('calm_campus_reminders_enabled');
    await prefs.remove('calm_campus_breathe_minutes');
    await prefs.remove('calm_campus_booking_consent_v1');
    await prefs.remove('calm_campus_session_role');
    await prefs.remove('calm_campus_session_name');
    await prefs.remove('calm_campus_session_email');
    await prefs.setString('calm_campus_data_cleared_v1', '1');
  }
}
