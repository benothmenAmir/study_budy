import 'package:cloud_firestore/cloud_firestore.dart';

/// Reads a Firestore date field. Returns null for a pending server timestamp.
DateTime? readFirestoreDate(Object? value) => switch (value) {
  Timestamp() => value.toDate(),
  DateTime() => value,
  _ => null,
};
