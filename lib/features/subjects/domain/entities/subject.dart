import 'package:equatable/equatable.dart';

class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  final String id;
  final String name;

  /// ARGB color, one of [SubjectPalette.colors].
  final int colorValue;

  /// Null while a newly created subject waits for its server timestamp.
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, name, colorValue, createdAt];
}
