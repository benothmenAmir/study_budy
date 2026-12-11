import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:study_budy_exam/features/subjects/data/models/firestore_date.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject_palette.dart';

class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  final String id;
  final String name;
  final int colorValue;
  final DateTime? createdAt;

  /// Early builds stored colors as names ('red', 'blue', ...). Each known name
  /// maps to the matching palette color.
  static const Map<String, int> legacyColorNames = {
    'red': SubjectPalette.red,
    'orange': SubjectPalette.orange,
    'yellow': SubjectPalette.yellow,
    'green': SubjectPalette.green,
    'teal': SubjectPalette.teal,
    'blue': SubjectPalette.blue,
    'purple': SubjectPalette.purple,
    'pink': SubjectPalette.pink,
  };

  /// ARGB ints are kept as-is; known legacy names map to the palette;
  /// anything else uses [SubjectPalette.fallback].
  static int parseColor(Object? raw) => switch (raw) {
    int() => raw,
    num() => raw.toInt(),
    String() =>
      legacyColorNames[raw.trim().toLowerCase()] ?? SubjectPalette.fallback,
    _ => SubjectPalette.fallback,
  };

  factory SubjectModel.fromMap(String id, Map<String, dynamic> map) {
    return SubjectModel(
      id: id,
      name: map['name'] as String? ?? '',
      colorValue: parseColor(map['colorValue']),
      createdAt: readFirestoreDate(map['createdAt']),
    );
  }

  /// Fields written on create (the server sets `createdAt`).
  Map<String, dynamic> toMap() => {
    'name': name,
    'colorValue': colorValue,
    'createdAt': FieldValue.serverTimestamp(),
  };

  Subject toEntity() =>
      Subject(id: id, name: name, colorValue: colorValue, createdAt: createdAt);
}
