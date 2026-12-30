extension StringX on String {
  /// Maksimal dua huruf awal untuk fallback avatar: "Budi Santoso" -> "BS".
  String get initials => trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => String.fromCharCode(word.runes.first).toUpperCase())
      .join();
}
