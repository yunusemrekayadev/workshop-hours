import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/booking.dart';

String equipmentLabel(AppLocalizations text, EquipmentKind kind) =>
    switch (kind) {
      EquipmentKind.laser => text.laser,
      EquipmentKind.printer => text.printer,
      EquipmentKind.bench => text.bench,
    };

IconData equipmentIcon(EquipmentKind kind) => switch (kind) {
  EquipmentKind.laser => Icons.precision_manufacturing_outlined,
  EquipmentKind.printer => Icons.print_outlined,
  EquipmentKind.bench => Icons.handyman_outlined,
};

String bookingIssue(AppLocalizations text, BookingIssue issue) =>
    switch (issue) {
      BookingIssue.conflict => text.conflictError,
      BookingIssue.credentials => text.credentialsError,
      BookingIssue.session => text.sessionError,
      BookingIssue.invalid => text.invalidError,
      BookingIssue.unavailable => text.networkError,
    };

String timeLabel(
  BuildContext context,
  WorkshopCalendar calendar,
  DateTime time,
) => MaterialLocalizations.of(context).formatTimeOfDay(
  TimeOfDay.fromDateTime(calendar.local(time)),
  alwaysUse24HourFormat: true,
);

String windowLabel(
  BuildContext context,
  WorkshopCalendar calendar,
  TimeWindow window,
) {
  final text = AppLocalizations.of(context)!;
  return text.bookingRange(
    timeLabel(context, calendar, window.startsAt),
    timeLabel(context, calendar, window.endsAt),
  );
}

String equipmentHint(AppLocalizations text, EquipmentKind kind) =>
    switch (kind) {
      EquipmentKind.laser => text.laserHint,
      EquipmentKind.printer => text.printerHint,
      EquipmentKind.bench => text.benchHint,
    };
