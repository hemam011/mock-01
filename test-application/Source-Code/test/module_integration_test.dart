import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:calm_campus/data/app_database.dart';
import 'package:calm_campus/data/counsellor_view.dart';
import 'package:calm_campus/main.dart';
import 'package:calm_campus/state/calm_state.dart';
import 'package:calm_campus/state/launch_state.dart';
import 'package:calm_campus/state/session_state.dart';

Future<void> _settleDatabase() async {
  await AppDatabase.instance.database;
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDatabase.instance.resetForTest();
    splashCompleted.value = true;
    onboardingCompleted.value = true;
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
  });

  tearDown(() async {
    await AppDatabase.instance.resetForTest();
  });

  test('student booking flows to counsellor workspace and back through SQLite', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(appointmentsProvider.notifier);
    await _settleDatabase();

    final booking = Appointment(
      id: 'integration-1',
      type: AppointmentType.counselling,
      title: 'Anonymous counselling',
      subtitle: 'General counsellor',
      whenLabel: 'Tomorrow, 10:00 AM',
      channel: 'Private chat',
      anonymous: true,
      bookingId: 'CC-INTEG-0001',
      counsellorType: 'General counsellor',
      status: AppointmentStatus.pending,
    );
    await notifier.add(booking);
    await _settleDatabase();

    Future<Map<String, Object?>> bookingRow() async =>
        (await AppDatabase.instance.listBookingIds()).firstWhere(
          (r) => r['booking_id'] == 'CC-INTEG-0001',
        );
    Appointment current() => container
        .read(appointmentsProvider)
        .firstWhere((a) => a.id == 'integration-1');

    // Counsellor whitelist sees only the anonymous operational booking.
    final counsellorView = counsellorBookingsFrom(
      container.read(appointmentsProvider),
    ).firstWhere((b) => b.bookingId == 'CC-INTEG-0001');
    expect(counsellorView.status, AppointmentStatus.pending);
    expect((await bookingRow())['status'], 'pending');

    // Authorised counsellor accepts the request.
    sessionProfile.value = const SessionProfile(role: SessionRole.counsellor);
    await notifier.acceptRequest(booking.id);
    await _settleDatabase();
    expect(current().status, AppointmentStatus.confirmed);
    expect((await bookingRow())['status'], 'confirmed');

    // Anonymous student requests cancellation; counsellor sees the flag.
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
    await notifier.requestCancel(booking.id);
    await _settleDatabase();
    expect(
      counsellorBookingsFrom(container.read(appointmentsProvider))
          .firstWhere((b) => b.bookingId == 'CC-INTEG-0001')
          .cancelRequested,
      isTrue,
    );
    final rows = await AppDatabase.instance.listAppointments();
    expect(
      rows.firstWhere((r) => r['id'] == 'integration-1')['cancel_requested'],
      1,
    );
    expect((await bookingRow())['status'], 'confirmed');

    // Counsellor completes the cancellation.
    sessionProfile.value = const SessionProfile(role: SessionRole.counsellor);
    await notifier.updateStatusAsCounsellor(
      booking.id,
      AppointmentStatus.cancelled,
    );
    await _settleDatabase();
    expect(current().status, AppointmentStatus.cancelled);
    expect((await bookingRow())['status'], 'cancelled');

    // Removing the appointment purges both the appointment and its booking ID.
    await notifier.remove(booking.id);
    await _settleDatabase();
    expect(
      (await AppDatabase.instance.listAppointments()).where(
        (r) => r['id'] == 'integration-1',
      ),
      isEmpty,
    );
    expect(
      (await AppDatabase.instance.listBookingIds()).where(
        (r) => r['booking_id'] == 'CC-INTEG-0001',
      ),
      isEmpty,
    );
  });

  test('booking and reschedule state restore from SQLite after preferences are cleared', () async {
    final firstSession = ProviderContainer();
    final notifier = firstSession.read(appointmentsProvider.notifier);
    await _settleDatabase();

    await notifier.add(
      Appointment(
        id: 'restart-1',
        type: AppointmentType.counselling,
        title: 'Anonymous counselling',
        subtitle: 'General counsellor',
        whenLabel: 'Tomorrow, 10:00 AM',
        channel: 'Private chat',
        anonymous: true,
        bookingId: 'CC-REOPEN-0001',
        counsellorType: 'General counsellor',
        status: AppointmentStatus.pending,
      ),
    );
    await notifier.requestReschedule('restart-1', whenLabel: 'Friday, 2:30 PM');

    final stored = (await AppDatabase.instance.listAppointments()).firstWhere(
      (row) => row['id'] == 'restart-1',
    );
    expect(stored['booking_id'], 'CC-REOPEN-0001');
    expect(stored['reschedule_requested'], 1);
    expect(stored['requested_when_label'], 'Friday, 2:30 PM');

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('calm_campus_appointments_v1');
    firstSession.dispose();

    final reopenedSession = ProviderContainer();
    addTearDown(reopenedSession.dispose);
    reopenedSession.read(appointmentsProvider);
    await _settleDatabase();

    final restored = reopenedSession
        .read(appointmentsProvider)
        .singleWhere((appointment) => appointment.id == 'restart-1');
    expect(restored.bookingId, 'CC-REOPEN-0001');
    expect(restored.rescheduleRequested, isTrue);
    expect(restored.requestedWhenLabel, 'Friday, 2:30 PM');
  });

  test(
    'preferences and counsellor profiles read and write SQLite settings',
    () async {
      final db = await AppDatabase.instance.database;
      await db.insert('counsellor_details', {
        'id': 'c-general',
        'display_name': 'General Support',
        'role': 'General support',
        'speciality': 'Everyday stress support',
        'contact_note': 'Private chat',
        'active': 1,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(remindersEnabledProvider.notifier).toggle(false);
      container.read(breatheMinutesProvider.notifier).select(5);
      container.read(selectedMoodProvider.notifier).select('Calm');
      await _settleDatabase();

      expect(
        await AppDatabase.instance.getSetting('calm_campus_reminders_enabled'),
        '0',
      );
      expect(
        await AppDatabase.instance.getSetting('calm_campus_breathe_minutes'),
        '5',
      );
      expect(
        await AppDatabase.instance.getSetting('calm_campus_selected_mood'),
        'Calm',
      );

      container.read(counsellorProfilesProvider);
      await _settleDatabase();
      final profiles = container.read(counsellorProfilesProvider);
      expect(profiles.map((p) => p.role), contains('General support'));
      expect(
        profiles.firstWhere((p) => p.id == 'c-general').speciality,
        'Everyday stress support',
      );
    },
  );

  test(
    'new appointment data is retained after a prior privacy deletion',
    () async {
      await AppDatabase.instance.deleteLocalUserData();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('calm_campus_data_cleared_v1'), '1');

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(appointmentsProvider);
      await _settleDatabase();
      await container
          .read(appointmentsProvider.notifier)
          .add(
            Appointment(
              id: 'after-delete-1',
              type: AppointmentType.counselling,
              title: 'Anonymous counselling',
              subtitle: 'General counsellor',
              whenLabel: 'Tomorrow, 10:00 AM',
              channel: 'Private chat',
              anonymous: true,
              bookingId: 'CC-NEW-0001',
              counsellorType: 'General counsellor',
              status: AppointmentStatus.pending,
            ),
          );
      await _settleDatabase();

      expect(prefs.getString('calm_campus_data_cleared_v1'), isNull);
      expect(await AppDatabase.instance.getSetting('user_data_cleared'), '0');
      expect(
        (await AppDatabase.instance.listAppointments()).single['booking_id'],
        'CC-NEW-0001',
      );
    },
  );

  testWidgets(
    'dashboard cancel button requests cancellation instead of deleting',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
      await tester.pumpAndSettle();

      final cancelButton = find.text('Cancel').first;
      await tester.ensureVisible(cancelButton);
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      final appointments =
          jsonDecode(prefs.getString('calm_campus_appointments_v1')!) as List;
      expect(appointments.any((a) => a['id'] == 'seed-1'), isTrue);
      final cancelled = appointments.firstWhere((a) => a['id'] == 'seed-1');
      expect(cancelled['cancelRequested'], isTrue);
      expect(
        find.text(
          'Local demo notification: cancellation request saved on this device. No counsellor was notified.',
        ),
        findsOneWidget,
      );
    },
  );
}
