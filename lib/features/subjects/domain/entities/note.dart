import 'package:equatable/equatable.dart';

class Note extends Equatable {
  const Note({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.summaryUpdatedAt,
    this.updatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;

  /// Set by F3 (AI summary).
  final String? summary;
  final DateTime? summaryUpdatedAt;

  /// Null while a local write waits for its server timestamp.
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    subjectId,
    title,
    content,
    summary,
    summaryUpdatedAt,
    updatedAt,
  ];
}
