// Helper parsing dokumen. Semua model toleran terhadap field yang hilang
// (data lama, atau serverTimestamp yang masih pending di cache lokal).

import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? dateFrom(Object? value) => switch (value) {
  Timestamp timestamp => timestamp.toDate(),
  DateTime date => date,
  // Realtime Database menyimpan waktu sebagai milidetik.
  int millis => DateTime.fromMillisecondsSinceEpoch(millis),
  _ => null,
};

Timestamp? timestampFrom(DateTime? value) =>
    value == null ? null : Timestamp.fromDate(value);

String stringFrom(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

String? stringOrNull(Object? value) =>
    value is String && value.isNotEmpty ? value : null;

int? intOrNull(Object? value) => value is num ? value.toInt() : null;

double? doubleOrNull(Object? value) => value is num ? value.toDouble() : null;

List<String> stringListFrom(Object? value) =>
    value is List ? value.whereType<String>().toList() : <String>[];

List<int> intListFrom(Object? value) => value is List
    ? value.whereType<num>().map((number) => number.toInt()).toList()
    : <int>[];

Map<String, Object?>? mapOrNull(Object? value) => value is Map
    ? value.map((key, item) => MapEntry('$key', item))
    : null;
