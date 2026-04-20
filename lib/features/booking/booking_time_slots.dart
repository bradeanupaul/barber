/// Generates booking window dates and time slot starts (local time).
List<DateTime> bookingCalendarDays({int days = 14}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return List.generate(days, (i) => today.add(Duration(days: i)));
}

/// 30-minute slots from [openHour] to [closeHour] on [day].
List<DateTime> slotsForDay(
  DateTime day, {
  int openHour = 9,
  int closeHour = 18,
  int stepMinutes = 30,
}) {
  final start = DateTime(day.year, day.month, day.day, openHour);
  final end = DateTime(day.year, day.month, day.day, closeHour);
  final list = <DateTime>[];
  var t = start;
  while (t.isBefore(end)) {
    list.add(t);
    t = t.add(Duration(minutes: stepMinutes));
  }
  return list;
}

/// Removes slots that are in the past when [day] is today.
List<DateTime> filterPastSlots(DateTime day, List<DateTime> slots) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  if (day.year != today.year ||
      day.month != today.month ||
      day.day != today.day) {
    return slots;
  }
  return slots.where((s) => s.isAfter(now.add(const Duration(minutes: 5)))).toList();
}
