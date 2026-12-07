import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/booking.dart';
import 'booking_cubit.dart';
import 'booking_labels.dart';
import 'workshop_widgets.dart';

class ReservationsPage extends StatelessWidget {
  const ReservationsPage({super.key});

  Future<void> _cancel(BuildContext context, Reservation reservation) async {
    final text = AppLocalizations.of(context)!;
    final cubit = context.read<BookingCubit>();
    final colors = Theme.of(context).colorScheme;
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        icon: Icon(Icons.event_busy_rounded, color: colors.error, size: 32),
        title: Text(text.confirmCancel),
        content: Text(
          windowLabel(context, cubit.calendar, reservation.window),
          textAlign: TextAlign.center,
          style: Theme.of(dialog).textTheme.titleLarge
              ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(text.dismiss),
          ),
          FilledButton(
            key: const Key('confirm-cancel'),
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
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
    final state = context.watch<BookingCubit>().state;
    final calendar = context.read<BookingCubit>().calendar;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        HeroBanner(
          title: text.bookingsHeading,
          subtitle: text.venueHours,
          icon: Icons.event_available_rounded,
          stats: [
            HeroStat(
              icon: Icons.bookmark_added_outlined,
              label: text.upcomingCount(state.reservations.length),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (state.reservations.isEmpty && !state.loading && state.issue == null)
          EmptyState(
            icon: Icons.event_available_outlined,
            message: text.noBookings,
          ),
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
    final colors = theme.colorScheme;
    final equipment = kind;
    final accent = equipmentColor(context, equipment);
    final minutes = record.window.endsAt
        .difference(record.window.startsAt)
        .inMinutes;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 6, color: accent),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        EquipmentAvatar(kind: equipment),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                equipment == null
                                    ? text.unknownEquipment
                                    : equipmentLabel(text, equipment),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                MaterialLocalizations.of(context)
                                    .formatFullDate(
                                      calendar.dateOf(record.window.startsAt),
                                    ),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 22,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            windowLabel(context, calendar, record.window),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 22,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        StatusPill(
                          icon: Icons.timer_outlined,
                          label: text.minute(minutes),
                          foreground: colors.onSecondaryContainer,
                          background: colors.secondaryContainer,
                        ),
                      ],
                    ),
                    if (cancel != null) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: colors.error,
                          ),
                          onPressed: cancel,
                          icon: const Icon(Icons.event_busy_outlined),
                          label: Text(text.cancelBooking),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
