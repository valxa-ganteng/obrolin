extension DateTimeX on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);

  /// Untuk DateDivider di ruang chat (waktu lokal).
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}
