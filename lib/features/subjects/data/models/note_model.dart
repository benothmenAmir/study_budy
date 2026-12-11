import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:study_budy_exam/features/subjects/data/models/firestore_date.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

class NoteModel {
  const NoteModel({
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
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final DateTime? updatedAt;

  factory NoteModel.fromMap(
    String id,
    String subjectId,
    Map<String, dynamic> map,
  ) {
    return NoteModel(
      id: id,
      subjectId: subjectId,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      summary: map['summary'] as String?,
      summaryUpdatedAt: readFirestoreDate(map['summaryUpdatedAt']),
      updatedAt: readFirestoreDate(map['updatedAt']),
    );
  }

  /// Fields written on create.
  Map<String, dynamic> toCreateMap() => {
    'title': title,
    'content': content,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Fields written on edit: never touches the summary or createdAt.
  Map<String, dynamic> toUpdateMap() => {
    'title': title,
    'content': content,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Note toEntity() => Note(
    id: id,
    subjectId: subjectId,
    title: title,
    content: content,
    summary: summary,
    summaryUpdatedAt: summaryUpdatedAt,
    updatedAt: updatedAt,
  );
}
