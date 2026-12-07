import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/booking.dart';
import 'booking_cubit.dart';
import 'booking_labels.dart';
import 'workshop_widgets.dart';

class AvailabilityPage extends StatelessWidget {
  const AvailabilityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final cubit = context.read<BookingCubit>();
    final state = context.watch<BookingCubit>().state;
    final selected = state.equipment;
    final windows = cubit.calendar.windows(state.day, state.duration);
    final open = state.ready
        ? windows.where((window) => !state.busy.any(window.overlaps)).length
        : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroBanner(
            title: text.heading,
            subtitle: text.venueHours,
            icon: Icons.precision_manufacturing_rounded,
            stats: [
              if (selected != null)
                HeroStat(
                  icon: equipmentIcon(selected.kind),
                  label: equipmentLabel(text, selected.kind),
                ),
              if (open != null)
                HeroStat(
                  icon: Icons.event_available_rounded,
                  label: text.openSlots(open),
                ),
            ],
          ),
          const SizedBox(height: 22),
          if (state.catalogue.isEmpty) ...[
            if (!state.loading && state.issue == null)
              EmptyState(
                icon: Icons.handyman_outlined,
                message: text.noEquipment,
              ),
          ] else ...[
            SectionLabel(
              icon: Icons.construction_rounded,
              label: text.equipment,
            ),
            _EquipmentPicker(state: state),
            const SizedBox(height: 22),
            SectionLabel(icon: Icons.calendar_today_rounded, label: text.date),
            _DateBar(state: state),
            const SizedBox(height: 22),
            SectionLabel(icon: Icons.timelapse_rounded, label: text.duration),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final minutes in WorkshopCalendar.durations)
                  ChoiceChip(
                    key: ValueKey('duration-$minutes'),
                    avatar: Icon(
                      Icons.timer_outlined,
                      size: 18,
                      color: state.duration == minutes
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : null,
                    ),
                    label: Text(text.minute(minutes)),
                    selected: state.duration == minutes,
                    onSelected: state.sending
                        ? null
                        : (_) => cubit.changeDuration(minutes),
                  ),
              ],
            ),
            const SizedBox(height: 26),
            if (selected != null) _Times(equipment: selected, state: state),
          ],
        ],
      ),
    );
  }
}

class _EquipmentPicker extends StatelessWidget {
  const _EquipmentPicker({required this.state});

  final BookingState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingCubit>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 300
            ? state.catalogue.length.clamp(1, 3)
            : 1;
        final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final equipment in state.catalogue)
              SizedBox(
                width: width,
                child: _EquipmentTile(
                  key: ValueKey('equipment-${equipment.id}'),
                  kind: equipment.kind,
                  selected: state.equipment?.id == equipment.id,
                  onTap: state.sending
                      ? null
                      : () => cubit.selectEquipment(equipment),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EquipmentTile extends StatelessWidget {
  const _EquipmentTile({
    required this.kind,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final EquipmentKind kind;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = equipmentColor(context, kind);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? Color.alphaBlend(
                accent.withValues(alpha: 0.10),
                colors.surfaceContainerLowest,
              )
            : colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? accent : colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    EquipmentAvatar(kind: kind, size: 38),
                    const Spacer(),
                    AnimatedOpacity(
                      opacity: selected ? 1 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: accent,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  equipmentLabel(text, kind),
                  maxLines: 2,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  equipmentHint(text, kind),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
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
    final colors = theme.colorScheme;
    final cubit = context.read<BookingCubit>();
    final day = state.day;
    final calendar = cubit.calendar;
    final previous = day.subtract(const Duration(days: 1));
    final next = day.add(const Duration(days: 1));
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          children: [
            IconButton.filledTonal(
              tooltip: text.previous,
              onPressed: !state.sending && calendar.canBrowse(previous)
                  ? () => cubit.selectDay(previous)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: colors.onSurface,
                  minimumSize: const Size(0, 48),
                ),
                icon: Icon(Icons.event_rounded, color: colors.primary),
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
                label: Text(
                  material.formatFullDate(day),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: text.next,
              onPressed: !state.sending && calendar.canBrowse(next)
                  ? () => cubit.selectDay(next)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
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
        icon: Center(
          heightFactor: 1,
          child: EquipmentAvatar(kind: equipment.kind, size: 52),
        ),
        title: Text(text.confirmBooking),
        content: _ConfirmDetails(
          lines: [
            (
              equipmentIcon(equipment.kind),
              equipmentLabel(text, equipment.kind),
            ),
            (Icons.event_rounded, date),
            (Icons.schedule_rounded, range),
            (Icons.place_outlined, text.venueHours),
          ],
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
    final palette = WorkshopPalette.of(context);
    final cubit = context.read<BookingCubit>();
    final windows = cubit.calendar.windows(state.day, state.duration).toList();
    final enabled = state.ready && !state.loading && !state.sending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(icon: Icons.access_time_rounded, label: text.startTime),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                text.selectTime,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              ExcludeSemantics(
                child: Wrap(
                  spacing: 6,
                  children: [
                    StatusPill(
                      icon: Icons.check_rounded,
                      label: text.available,
                      foreground: palette.available,
                      background: palette.availableContainer,
                    ),
                    StatusPill(
                      icon: Icons.lock_outline_rounded,
                      label: text.booked,
                      foreground: palette.busy,
                      background: palette.busyContainer,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (windows.isEmpty)
          EmptyState(icon: Icons.event_busy_outlined, message: text.noTimes)
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / 104).floor().clamp(1, 6);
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

class _ConfirmDetails extends StatelessWidget {
  const _ConfirmDetails({required this.lines});

  final List<(IconData, String)> lines;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, (icon, label)) in lines.indexed)
            Padding(
              padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontWeight: index == 0 || index == 2
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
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
    final palette = WorkshopPalette.of(context);
    final colors = Theme.of(context).colorScheme;
    final status = busy ? text.booked : text.available;
    final foreground = busy ? palette.busy : palette.available;
    final background = busy
        ? palette.busyContainer.withValues(alpha: 0.55)
        : Color.alphaBlend(
            palette.availableContainer.withValues(alpha: 0.45),
            colors.surfaceContainerLowest,
          );
    final stale = !busy && onSelected == null;
    return Semantics(
      label: text.slotLabel(time, status),
      button: true,
      enabled: !busy && onSelected != null,
      onTap: busy ? null : onSelected,
      excludeSemantics: true,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          minimumSize: const Size(0, 68),
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: stale
              ? colors.surfaceContainerLow
              : background,
          disabledForegroundColor: stale
              ? colors.onSurfaceVariant.withValues(alpha: 0.6)
              : foreground,
          side: BorderSide(
            color: stale
                ? colors.outlineVariant
                : foreground.withValues(alpha: busy ? 0.25 : 0.45),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: busy ? null : onSelected,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              time,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: busy ? colors.onSurfaceVariant : colors.onSurface,
                decoration: busy ? TextDecoration.lineThrough : null,
                decorationColor: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  busy ? Icons.lock_outline_rounded : Icons.check_rounded,
                  size: 13,
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    status,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
