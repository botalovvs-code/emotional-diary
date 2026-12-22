import 'package:emotional_diary/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Formats an entry timestamp in the current locale, for example
/// `Mar 10, 2026, 09:30` in English or its localized equivalent in RU / UK.
String formatEntryDateTime(BuildContext context, DateTime timestamp) {
  final localeName = AppLocalizations.of(context).localeName;
  return DateFormat.yMMMd(localeName).add_Hm().format(timestamp.toLocal());
}

/// Formats the inclusive date range of a week, for example
/// `Mar 9 – Mar 15, 2026`. [weekEnd] is exclusive (next Monday 00:00).
String formatWeekRange(
  BuildContext context, {
  required DateTime weekStart,
  required DateTime weekEnd,
}) {
  final localeName = AppLocalizations.of(context).localeName;
  final lastDay = DateTime(weekEnd.year, weekEnd.month, weekEnd.day - 1);
  final shortDate = DateFormat.MMMd(localeName).format(weekStart.toLocal());
  final fullDate = DateFormat.yMMMd(localeName).format(lastDay.toLocal());
  return '$shortDate – $fullDate';
}
