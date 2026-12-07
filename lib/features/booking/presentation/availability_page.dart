import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/booking.dart';
import 'booking_cubit.dart';
import 'booking_labels.dart';

class AvailabilityPage extends StatelessWidget {
  const AvailabilityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    final cubit = context.read<BookingCubit>();
    final state = context.watch<BookingCubit>().state;
    final selected = state.equipment;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            text.heading,
            style: theme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(text.venueHours, style: theme.bodyMedium),
          const SizedBox(height: 22),
          if (state.catalogue.isEmpty) ...[
            if (!state.loading && state.issue == null) Text(text.noEquipment),
          ] else ...[
            Text(text.equipment, style: theme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final equipment in state.catalogue)
                  ChoiceChip(
                    key: ValueKey('equipment-${equipment.id}'),
                    selected: selected?.id == equipment.id,
                    avatar: Icon(equipmentIcon(equipment.kind), size: 18),
                    label: Text(equipmentLabel(text, equipment.kind)),
                    onSelected: state.sending
                        ? null
                        : (_) => cubit.selectEquipment(equipment),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            _DateBar(state: state),
            const SizedBox(height: 16),
            Text(text.duration, style: theme.titleMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final minutes in WorkshopCalendar.durations)
                  ChoiceChip(
                    key: ValueKey('duration-$minutes'),
                    label: Text(text.minute(minutes)),
                    selected: state.duration == minutes,
                    onSelected: state.sending
                        ? null
                        : (_) => cubit.changeDuration(minutes),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            if (selected != null) _Times(equipment: selected, state: state),
          ],
        ],
      ),
    );
  }
}

class _DateBar extends StatelessWidget {
  const _DateBar({required this.state});

  final BookingState state;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final cubit = context.read<BookingCubit>();
    final day = state.day;
    final calendar = cubit.calendar;
    final previous = day.subtract(const Duration(days: 1));
    final next = day.add(const Duration(days: 1));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: text.previous,
            onPressed: !state.sending && calendar.canBrowse(previous)
                ? () => cubit.selectDay(previous)
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: TextButton(
              onPressed: state.sending
                  ? null
                  : () async {
                      final today = calendar.today;
                      DateTime civil(DateTime date) =>
                          DateTime(date.year, date.month, date.day);
                      final selection = await showDatePicker(
                        context: context,
                        helpText: text.selectDate,
                        initialDate: civil(
                          calendar.canBrowse(day) ? day : today,
                        ),
                        firstDate: civil(today),
                        lastDate: civil(
                          today.add(
                            const Duration(
                              days: WorkshopCalendar.daysInAdvance,
                            ),
                          ),
                        ),
                      );
                      if (context.mounted && selection != null) {
                        await cubit.selectDay(
                          DateTime.utc(
                            selection.year,
                            selection.month,
                            selection.day,
                          ),
                        );
                      }
                    },
              child: Text(
                material.formatFullDate(day),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          IconButton(
            tooltip: text.next,
            onPressed: !state.sending && calendar.canBrowse(next)
                ? () => cubit.selectDay(next)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _Times extends StatelessWidget {
  const _Times({required this.equipment, required this.state});

  final Equipment equipment;
  final BookingState state;

  Future<void> _confirm(BuildContext context, TimeWindow window) async {
    final text = AppLocalizations.of(context)!;
    final cubit = context.read<BookingCubit>();
    final date = MaterialLocalizations.of(context).formatFullDate(state.day);
    final range = windowLabel(context, cubit.calendar, window);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(text.confirmBooking),
        content: Text(
          '${equipmentLabel(text, equipment.kind)}\n$date\n$range\n${text.venueHours}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(text.dismiss),
          ),
          FilledButton(
            key: const Key('confirm-booking'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(text.book),
          ),
        ],
      ),
    );
    if (context.mounted && confirm == true) await cubit.book(equipment, window);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cubit = context.read<BookingCubit>();
    final windows = cubit.calendar.windows(state.day, state.duration).toList();
    final enabled = state.ready && !state.loading && !state.sending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          text.startTime,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(text.selectTime, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        if (windows.isEmpty)
          Text(text.noTimes)
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / 112).floor().clamp(1, 5);
              final width =
                  (constraints.maxWidth - (columns - 1) * 8) / columns;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (index, window) in windows.indexed)
                    SizedBox(
                      width: width,
                      child: _WindowButton(
                        key: ValueKey('slot-$index'),
                        time: timeLabel(
                          context,
                          cubit.calendar,
                          window.startsAt,
                        ),
                        busy: state.busy.any(window.overlaps),
                        onSelected: enabled
                            ? () => _confirm(context, window)
                            : null,
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _WindowButton extends StatelessWidget {
  const _WindowButton({
    required this.time,
    required this.busy,
    required this.onSelected,
    super.key,
  });

  final String time;
  final bool busy;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final status = busy ? text.booked : text.available;
    return Semantics(
      label: text.slotLabel(time, status),
      button: true,
      enabled: !busy && onSelected != null,
      onTap: busy ? null : onSelected,
      excludeSemantics: true,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          minimumSize: const Size(0, 64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: busy ? null : onSelected,
        child: Column(
          children: [
            Text(time, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(status, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
