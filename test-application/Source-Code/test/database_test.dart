import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/data/app_database.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDatabase.instance.resetForTest();
  });

  tearDown(() async {
    await AppDatabase.instance.resetForTest();
  });

  test(
    'creates all required tables and keeps anonymous tables identity-free',
    () async {
      final db = await AppDatabase.instance.database;
      final tables = (await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      )).map((r) => r['name']).toSet();

      expect(
        tables,
        containsAll(<String>[
          'booking_ids',
          'appointments',
          'mood_records',
          'counsellor_details',
          'counsellor_availability',
          'app_settings',
        ]),
      );

      const forbiddenColumns = <String>[
        'name',
        'student_name',
        'email',
        'student_email',
        'student_id',
        'roll_number',
        'phone',
        'phone_number',
      ];
      for (final table in ['booking_ids', 'appointments', 'mood_records']) {
        final columns = (await db.rawQuery('PRAGMA table_info($table)'))
            .map((r) => (r['name'] ?? '').toString().toLowerCase())
            .toList();
        for (final column in forbiddenColumns) {
          expect(
            columns,
            isNot(contains(column)),
            reason: '$table must not store $column',
          );
        }
      }

      final counsellors = await AppDatabase.instance.listCounsellors();
      expect(counsellors.length, greaterThanOrEqualTo(4));
    },
  );

  test(
    'booking IDs and appointments persist with status kept in sync',
    () async {
      const bookingId = 'CC-1234-5678';
      await AppDatabase.instance.upsertAppointment({
        'id': 'appt-1',
        'booking_id': bookingId,
        'type': 'counselling',
        'title': 'Private counselling',
        'subtitle': 'General counsellor',
        'counsellor_type': 'General counsellor',
        'when_label': 'Tomorrow • 10:00',
        'scheduled_at': '2026-12-27T10:00:00.000',
        'time_slot': '10:00',
        'channel': 'Private chat',
        'anonymous': 1,
        'status': 'pending',
        'cancel_requested': 0,
        'reschedule_requested': 0,
      });

      var appointments = await AppDatabase.instance.listAppointments();
      expect(appointments.single['booking_id'], bookingId);
      var bookingIds = await AppDatabase.instance.listBookingIds();
      expect(bookingIds.single['booking_id'], bookingId);
      expect(bookingIds.single['status'], 'pending');

      await AppDatabase.instance.updateBookingIdStatus(bookingId, 'confirmed');
      bookingIds = await AppDatabase.instance.listBookingIds();
      expect(bookingIds.single['status'], 'confirmed');

      await AppDatabase.instance.upsertAppointment({
        'id': 'appt-1',
        'booking_id': bookingId,
        'type': 'counselling',
        'title': 'Private counselling',
        'subtitle': 'General counsellor',
        'counsellor_type': 'General counsellor',
        'when_label': 'Tomorrow • 11:00',
        'channel': 'Private chat',
        'anonymous': 1,
        'status': 'confirmed',
      });
      appointments = await AppDatabase.instance.listAppointments();
      expect(appointments.length, 1);
      expect(appointments.single['status'], 'confirmed');
      expect(appointments.single['when_label'], 'Tomorrow • 11:00');

      await AppDatabase.instance.deleteAppointment('appt-1');
      expect(await AppDatabase.instance.listAppointments(), isEmpty);
    },
  );

  test('mood records and counsellor availability round-trip locally', () async {
    await AppDatabase.instance.insertMoodRecord({
      'id': 'mood-1',
      'mood': 'Calm',
      'journal': 'Good walk after class',
      'created_at': '2026-12-26T09:00:00.000',
    });
    expect(
      (await AppDatabase.instance.listMoodRecords()).single['journal'],
      'Good walk after class',
    );

    await AppDatabase.instance.setAvailability(
      acceptingRequests: false,
      enabledSlots: {'1-10:00', '3-14:00'},
    );
    final availability = await AppDatabase.instance.getAvailability();
    expect(availability.accepting, isFalse);
    expect(availability.slots, {'1-10:00', '3-14:00'});

    await AppDatabase.instance.setAvailability(
      acceptingRequests: true,
      enabledSlots: const <String>{},
    );
    expect((await AppDatabase.instance.getAvailability()).slots, isEmpty);
  });

  test(
    'one-time migration copies legacy SharedPreferences data into SQLite',
    () async {
      SharedPreferences.setMockInitialValues({
        'calm_campus_appointments_v1': jsonEncode([
          {
            'id': 'legacy-1',
            'type': 'counselling',
            'title': 'Private counselling',
            'subtitle': 'General counsellor',
            'whenLabel': 'Friday • 09:00',
            'channel': 'Private chat',
            'anonymous': true,
            'bookingId': 'CC-LEG-0001',
            'status': 'confirmed',
          },
        ]),
        'calm_campus_mood_checkins_v1': jsonEncode([
          {
            'id': 'legacy-mood',
            'mood': 'Okay',
            'journal': 'Quiet evening',
            'createdAt': '2026-12-25T18:00:00.000',
          },
        ]),
      });
      await AppDatabase.instance.resetForTest();

      final appts = await AppDatabase.instance.listAppointments();
      expect(appts.single['booking_id'], 'CC-LEG-0001');
      expect(
        (await AppDatabase.instance.listBookingIds()).single['status'],
        'confirmed',
      );
      expect(
        (await AppDatabase.instance.listMoodRecords()).single['journal'],
        'Quiet evening',
      );
      expect(
        await AppDatabase.instance.getSetting('migrated_from_prefs_v1'),
        '1',
      );
    },
  );

  test(
    'deleteLocalUserData clears private data but keeps counsellor metadata',
    () async {
      await AppDatabase.instance.upsertAppointment({
        'id': 'appt-1',
        'booking_id': 'CC-9999-8888',
        'type': 'counselling',
        'title': 'Private counselling',
        'subtitle': 'General counsellor',
        'when_label': 'Tomorrow • 10:00',
        'channel': 'Private chat',
        'anonymous': 1,
        'status': 'pending',
      });
      await AppDatabase.instance.insertMoodRecord({
        'id': 'mood-1',
        'mood': 'Calm',
        'journal': 'Note',
        'created_at': '2026-12-26T09:00:00.000',
      });
      await AppDatabase.instance.setSetting(
        'calm_campus_selected_mood',
        'Calm',
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('calm_campus_session_email', 'student@campus.edu');
      await prefs.setString('calm_campus_booking_consent_v1', 'consented');

      await AppDatabase.instance.deleteLocalUserData();

      expect(await AppDatabase.instance.listAppointments(), isEmpty);
      expect(await AppDatabase.instance.listBookingIds(), isEmpty);
      expect(await AppDatabase.instance.listMoodRecords(), isEmpty);
      expect(
        await AppDatabase.instance.getSetting('calm_campus_selected_mood'),
        isNull,
      );
      expect(prefs.getString('calm_campus_session_email'), isNull);
      expect(prefs.getString('calm_campus_booking_consent_v1'), isNull);
      expect(prefs.getString('calm_campus_data_cleared_v1'), '1');
      expect(
        (await AppDatabase.instance.listCounsellors()).length,
        greaterThanOrEqualTo(4),
      );
    },
  );
}
