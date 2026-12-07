import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/booking.dart';
import 'booking_cubit.dart';
import 'booking_labels.dart';

class ReservationsPage extends StatelessWidget {
  const ReservationsPage({super.key});

  Future<void> _cancel(BuildContext context, Reservation reservation) async {
    final text = AppLocalizations.of(context)!;
    final cubit = context.read<BookingCubit>();
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(text.confirmCancel),
        content: Text(windowLabel(context, cubit.calendar, reservation.window)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(text.dismiss),
          ),
          FilledButton(
            key: const Key('confirm-cancel'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(text.cancelBooking),
          ),
        ],
      ),
    );
    if (context.mounted && confirmation == true) {
      await cubit.cancel(reservation);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    final state = context.watch<BookingCubit>().state;
    final calendar = context.read<BookingCubit>().calendar;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      children: [
        Text(
          text.bookingsHeading,
          style: theme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 6),
        Text(text.venueHours),
        const SizedBox(height: 18),
        if (state.reservations.isEmpty && !state.loading && state.issue == null)
          Text(text.noBookings),
        for (final record in state.reservations)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ReservationCard(
              record: record,
              kind: state.catalogue
                  .where((item) => item.id == record.equipmentId)
                  .firstOrNull
                  ?.kind,
              calendar: calendar,
              cancel:
                  state.ready &&
                      !state.sending &&
                      record.window.startsAt.isAfter(calendar.now)
                  ? () => _cancel(context, record)
                  : null,
            ),
          ),
      ],
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.record,
    required this.kind,
    required this.calendar,
    required this.cancel,
  });

  final Reservation record;
  final EquipmentKind? kind;
  final WorkshopCalendar calendar;
  final VoidCallback? cancel;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final equipment = kind;
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  equipment == null
                      ? Icons.handyman_outlined
                      : equipmentIcon(equipment),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    equipment == null
                        ? text.unknownEquipment
                        : equipmentLabel(text, equipment),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              MaterialLocalizations.of(context)
                  .formatFullDate(calendar.dateOf(record.window.startsAt)),
            ),
            Text(
              windowLabel(context, calendar, record.window),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (cancel != null)
              TextButton.icon(
                onPressed: cancel,
                icon: const Icon(Icons.event_busy_outlined),
                label: Text(text.cancelBooking),
              ),
          ],
        ),
      ),
    );
  }
}
