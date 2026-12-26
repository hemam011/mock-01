import 'dart:math';

import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/calm_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/upper_case_text_formatter.dart';

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  static const _types = [
    _CounsellorType(
      name: 'General counsellor',
      description: 'Everyday stress, studies, and campus life.',
      icon: Icons.support_agent_rounded,
      color: AppColors.lavenderDeep,
      soft: AppColors.lavenderSoft,
    ),
    _CounsellorType(
      name: 'Academic counsellor',
      description: 'Study pressure, focus, and workload balance.',
      icon: Icons.menu_book_rounded,
      color: AppColors.blueAccent,
      soft: AppColors.blueSoft,
    ),
    _CounsellorType(
      name: 'Wellness coach',
      description: 'Sleep, routines, and calming habits.',
      icon: Icons.spa_rounded,
      color: AppColors.mintDeep,
      soft: AppColors.mintSoft,
    ),
    _CounsellorType(
      name: 'Peer listener',
      description: 'A friendly, understanding ear from a trained peer.',
      icon: Icons.favorite_rounded,
      color: Color(0xFFC07A8A),
      soft: Color(0xFFFBEFF2),
    ),
  ];

  static const _styleByName = {
    'General counsellor': (
      icon: Icons.support_agent_rounded,
      color: AppColors.lavenderDeep,
      soft: AppColors.lavenderSoft,
    ),
    'Academic counsellor': (
      icon: Icons.menu_book_rounded,
      color: AppColors.blueAccent,
      soft: AppColors.blueSoft,
    ),
    'Wellness coach': (
      icon: Icons.spa_rounded,
      color: AppColors.mintDeep,
      soft: AppColors.mintSoft,
    ),
    'Peer listener': (
      icon: Icons.favorite_rounded,
      color: Color(0xFFC07A8A),
      soft: Color(0xFFFBEFF2),
    ),
  };

  static const _channels = [
    (label: 'Private chat', icon: Icons.chat_bubble_outline_rounded),
    (label: 'Voice call', icon: Icons.call_outlined),
    (label: 'In person', icon: Icons.meeting_room_outlined),
  ];

  List<_CounsellorType> _counsellorTypes(List<CounsellorProfile> profiles) {
    return profiles.map((profile) {
      final style =
          _styleByName[profile.role] ??
          _styleByName[(_types.firstWhere(
            (t) => t.name == profile.role,
            orElse: () => _types.first,
          )).name]!;
      return _CounsellorType(
        name: profile.role,
        description: profile.speciality,
        icon: style.icon,
        color: style.color,
        soft: style.soft,
      );
    }).toList();
  }

  int _typeIndex = 0;
  late final List<DateTime> _dates;
  int _dateIndex = 0;
  int _slotIndex = 1;
  int _channelIndex = 0;
  bool _hasBookingConsent = false;
  String? _confirmedBookingId;
  String? _confirmedWhenLabel;
  final _trackController = TextEditingController();
  String? _trackMessage;
  Appointment? _trackedAppointment;

  @override
  void dispose() {
    _trackController.dispose();
    super.dispose();
  }

  void _trackRequest() {
    final query = _trackController.text.trim().toUpperCase();
    if (query.isEmpty) {
      setState(() {
        _trackedAppointment = null;
        _trackMessage =
            'Enter your private booking ID to find a local request.';
      });
      return;
    }
    final match = ref
        .read(appointmentsProvider)
        .cast<Appointment?>()
        .firstWhere(
          (a) => a?.bookingId?.toUpperCase() == query,
          orElse: () => null,
        );
    setState(() {
      _trackedAppointment = match;
      _trackMessage = match == null
          ? 'No request with this ID is saved on this device.'
          : null;
    });
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _dates = List.generate(7, (i) => today.add(Duration(days: i)));
  }

  String _dateLabel(DateTime d) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = d.difference(today).inDays;
    final prefix = diff == 0
        ? 'Today'
        : diff == 1
        ? 'Tomorrow'
        : days[d.weekday - 1];
    return '$prefix, ${months[d.month - 1]} ${d.day}';
  }

  String _shortDate(DateTime d) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]}\n${d.day}';
  }

  String _generateBookingId() {
    final rand = Random();
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    String chunk(int n) =>
        List.generate(n, (_) => chars[rand.nextInt(chars.length)]).join();
    return 'CC-${chunk(4)}-${chunk(4)}';
  }

  Future<void> _confirm() async {
    if (!_hasBookingConsent) return;
    final types = _counsellorTypes(ref.read(counsellorProfilesProvider));
    final type = types[_typeIndex.clamp(0, types.length - 1)];
    final date = _dates[_dateIndex];
    final availability = ref.read(counsellorAvailabilityProvider);
    final availableSlots = counsellorSlots
        .where((s) => availability.isSlotAvailable(date, s))
        .toList();
    if (!availability.acceptingRequests || availableSlots.isEmpty) return;
    final slot = availableSlots.contains(counsellorSlots[_slotIndex])
        ? counsellorSlots[_slotIndex]
        : availableSlots.first;
    final channel = _channels[_channelIndex].label;
    final bookingId = _generateBookingId();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'calm_campus_booking_consent_v1',
      DateTime.now().toUtc().toIso8601String(),
    );
    final appointment = Appointment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: AppointmentType.counselling,
      title: 'Anonymous counselling',
      subtitle: type.name,
      whenLabel: '${_dateLabel(date)}, $slot',
      channel: channel,
      anonymous: true,
      bookingId: bookingId,
      counsellorType: type.name,
      scheduledAt: DateTime(date.year, date.month, date.day),
      timeSlot: slot,
      status: AppointmentStatus.pending,
    );
    await ref.read(appointmentsProvider.notifier).add(appointment);
    if (!mounted) return;
    setState(() {
      _confirmedBookingId = bookingId;
      _confirmedWhenLabel = '${_dateLabel(date)}, $slot';
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final confirmed = _confirmedBookingId;
    final types = _counsellorTypes(ref.watch(counsellorProfilesProvider));
    final selectedTypeIndex = _typeIndex.clamp(0, types.length - 1);
    final availability = ref.watch(counsellorAvailabilityProvider);
    final selectedDate = _dates[_dateIndex];
    final availableSlots = counsellorSlots
        .where((s) => availability.isSlotAvailable(selectedDate, s))
        .toList();
    final canConfirm =
        availability.acceptingRequests &&
        availableSlots.isNotEmpty &&
        _hasBookingConsent;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Back',
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Book counselling',
                      style: textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Choose a counsellor type and a time that feels right. No personal identification required.',
                  style: textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                color: AppColors.mintSoft.withValues(alpha: 0.55),
                borderColor: AppColors.mint,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_rounded,
                      size: 18,
                      color: AppColors.mintDeep,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Anonymous by default. A private booking ID is generated so you can track this request without sharing your name.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              if (confirmed != null) ...[
                _ConfirmationCard(
                  bookingId: confirmed,
                  counsellorType: types[selectedTypeIndex].name,
                  whenLabel: _confirmedWhenLabel ?? '',
                  channel: _channels[_channelIndex].label,
                  onDone: () => context.pop(),
                  onViewAppointments: () {
                    context.pop();
                    context.push('/appointments');
                  },
                  onBookAnother: () =>
                      setState(() => _confirmedBookingId = null),
                ),
              ] else ...[
                SectionHeading(
                  title: 'Counsellor type',
                  subtitle: 'Pick the kind of support you prefer.',
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < types.length; i++) ...[
                  _TypeOption(
                    type: types[i],
                    selected: selectedTypeIndex == i,
                    onTap: () => setState(() => _typeIndex = i),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 14),
                SectionHeading(
                  title: 'Available date',
                  subtitle: 'Next 7 days.',
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _dates.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final selected = _dateIndex == i;
                      return GestureDetector(
                        key: Key('booking-date-$i'),
                        onTap: () => setState(() => _dateIndex = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 62,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.lavenderDeep
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected
                                  ? AppColors.lavenderDeep
                                  : AppColors.border,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _shortDate(_dates[i]),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              fontWeight: FontWeight.w700,
                              color: selected ? AppColors.white : AppColors.ink,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                SectionHeading(
                  title: 'Time slot',
                  subtitle: availability.acceptingRequests
                      ? 'Choose an available time.'
                      : 'The counsellor is not accepting new requests right now.',
                ),
                const SizedBox(height: 12),
                if (!availability.acceptingRequests)
                  AppCard(
                    key: const Key('booking-paused'),
                    color: AppColors.lavenderSoft.withValues(alpha: 0.55),
                    borderColor: AppColors.lavender,
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      'New bookings are paused at the moment. Please check back soon — your space is still here for you.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  )
                else if (availableSlots.isEmpty)
                  AppCard(
                    key: const Key('booking-no-slots'),
                    color: AppColors.blueSoft.withValues(alpha: 0.45),
                    borderColor: AppColors.lightBlue,
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      'No slots are available on this day. Please choose another day.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  )
                else
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (var i = 0; i < counsellorSlots.length; i++)
                        Builder(
                          builder: (context) {
                            final slot = counsellorSlots[i];
                            final available = availableSlots.contains(slot);
                            final selected = available && _slotIndex == i;
                            return ChoiceChip(
                              key: Key('booking-slot-$i'),
                              label: Text(slot),
                              selected: selected,
                              onSelected: available
                                  ? (_) => setState(() => _slotIndex = i)
                                  : null,
                              avatar: available
                                  ? null
                                  : const Icon(
                                      Icons.lock_clock_rounded,
                                      size: 15,
                                    ),
                            );
                          },
                        ),
                    ],
                  ),
                const SizedBox(height: 20),
                SectionHeading(
                  title: 'How would you like to connect?',
                  subtitle: 'You can keep this anonymous.',
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < _channels.length; i++) ...[
                  _ChannelOption(
                    label: _channels[i].label,
                    icon: _channels[i].icon,
                    selected: _channelIndex == i,
                    onTap: () => setState(() => _channelIndex = i),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 20),
                AppCard(
                  color: AppColors.blueSoft.withValues(alpha: 0.45),
                  borderColor: AppColors.lightBlue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Before you book',
                        style: textTheme.titleSmall?.copyWith(
                          color: AppColors.blueAccent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'This demo saves your booking ID and appointment details on this device only. It is not monitored in real time. Confidentiality can have safety or legal limits; if you may be in immediate danger, contact local emergency services or campus support.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                      Material(
                        color: Colors.transparent,
                        child: CheckboxListTile(
                          key: const Key('booking-consent'),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: _hasBookingConsent,
                          onChanged: (value) => setState(
                            () => _hasBookingConsent = value ?? false,
                          ),
                          title: const Text(
                            'I understand and consent to storing these booking details locally.',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  key: const Key('booking-confirm'),
                  onPressed: canConfirm ? _confirm : null,
                  icon: const Icon(Icons.lock_rounded, size: 18),
                  label: const Text('Confirm anonymous booking'),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'You’ll get a private booking ID to track this request.',
                    style: textTheme.labelMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 16),
              SectionHeading(
                title: 'Track a request',
                subtitle:
                    'Use your private booking ID. No personal details needed.',
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('track-booking-id'),
                controller: _trackController,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(16),
                  UpperCaseTextFormatter(),
                ],
                decoration: InputDecoration(
                  hintText: 'CC-XXXX-XXXX',
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('track-request'),
                onPressed: _trackRequest,
                icon: const Icon(Icons.fact_check_outlined, size: 18),
                label: const Text('Track request'),
              ),
              if (_trackMessage != null) ...[
                const SizedBox(height: 10),
                Text(_trackMessage!, style: textTheme.bodyMedium),
              ],
              if (_trackedAppointment != null) ...[
                const SizedBox(height: 10),
                AppCard(
                  color: AppColors.blueSoft.withValues(alpha: 0.45),
                  borderColor: AppColors.lightBlue,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Private ID: ${_trackedAppointment!.bookingId}',
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.blueAccent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Counsellor type: ${_trackedAppointment!.subtitle}',
                        style: textTheme.bodyMedium,
                      ),
                      Text(
                        'When: ${_trackedAppointment!.whenLabel}',
                        style: textTheme.bodyMedium,
                      ),
                      Text(
                        'Channel: ${_trackedAppointment!.channel}',
                        style: textTheme.bodyMedium,
                      ),
                      Text(
                        'Status: Request saved privately (anonymous)',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CounsellorType {
  const _CounsellorType({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.soft,
  });
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final Color soft;
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.type,
    required this.selected,
    required this.onTap,
  });
  final _CounsellorType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      color: selected ? type.soft : AppColors.white,
      borderColor: selected
          ? type.color.withValues(alpha: 0.6)
          : AppColors.border,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          IconBadge(
            icon: type.icon,
            background: selected ? AppColors.white : type.soft,
            foreground: type.color,
            size: 44,
            iconSize: 22,
            radius: 14,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.name,
                  style: textTheme.titleMedium?.copyWith(
                    color: selected ? type.color : AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(type.description, style: textTheme.bodyMedium),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: selected ? type.color : AppColors.border,
          ),
        ],
      ),
    );
  }
}

class _ChannelOption extends StatelessWidget {
  const _ChannelOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      color: selected ? AppColors.lavenderSoft : AppColors.white,
      borderColor: selected ? AppColors.lavender : AppColors.border,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(
            icon,
            color: selected ? AppColors.lavenderDeep : AppColors.muted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: textTheme.titleMedium?.copyWith(fontSize: 15),
            ),
          ),
          if (selected)
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.lavenderDeep,
              size: 20,
            ),
        ],
      ),
    );
  }
}

class _ConfirmationCard extends StatelessWidget {
  const _ConfirmationCard({
    required this.bookingId,
    required this.counsellorType,
    required this.whenLabel,
    required this.channel,
    required this.onDone,
    required this.onViewAppointments,
    required this.onBookAnother,
  });

  final String bookingId;
  final String counsellorType;
  final String whenLabel;
  final String channel;
  final VoidCallback onDone;
  final VoidCallback onViewAppointments;
  final VoidCallback onBookAnother;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      color: AppColors.mintSoft.withValues(alpha: 0.45),
      borderColor: AppColors.mint,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(
                icon: Icons.check_circle_rounded,
                background: AppColors.white,
                foreground: AppColors.mintDeep,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Booking requested anonymously',
                  style: textTheme.titleLarge?.copyWith(fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Local demo confirmation: saved on this device only; no counsellor was notified.',
            key: Key('booking-local-confirmation'),
          ),
          const SizedBox(height: 10),
          Text('Your private booking ID', style: textTheme.labelMedium),
          const SizedBox(height: 6),
          Container(
            key: const Key('booking-id'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.mint),
            ),
            child: Text(
              bookingId,
              style: textTheme.headlineMedium?.copyWith(
                fontSize: 24,
                color: AppColors.mintDeep,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Save this ID privately. It lets you track this request without giving your name or any personal details.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          _detail('Counsellor type', counsellorType, textTheme),
          _detail('When', whenLabel, textTheme),
          _detail('Channel', channel, textTheme),
          _detail('Identification', 'Not required (anonymous)', textTheme),
          const SizedBox(height: 18),
          FilledButton(
            key: const Key('booking-done'),
            onPressed: onDone,
            style: FilledButton.styleFrom(backgroundColor: AppColors.mintDeep),
            child: const Text('Done'),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              key: const Key('booking-view-appointments'),
              onPressed: onViewAppointments,
              child: const Text('View in appointments'),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: onBookAnother,
              child: const Text('Book another session'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, String value, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: textTheme.labelMedium),
          ),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
