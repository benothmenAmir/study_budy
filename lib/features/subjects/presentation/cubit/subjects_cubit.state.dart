import 'package:equatable/equatable.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject.dart';

enum SubjectsStatus { initial, loading, success, failure }

class SubjectsState extends Equatable {
  const SubjectsState({
    this.status = SubjectsStatus.initial,
    this.subjects = const [],
    this.errorMessage,
    this.actionError,
  });

  final SubjectsStatus status;
  final List<Subject> subjects;

  /// Why the list could not be loaded (shown with a Retry button).
  final String? errorMessage;

  /// One-off error from create / rename / delete (shown in a snackbar).
  final String? actionError;

  SubjectsState copyWith({
    SubjectsStatus? status,
    List<Subject>? subjects,
    String? errorMessage,
    String? actionError,
  }) {
    return SubjectsState(
      status: status ?? this.status,
      subjects: subjects ?? this.subjects,
      errorMessage: errorMessage,
      actionError: actionError,
    );
  }

  @override
  List<Object?> get props => [status, subjects, errorMessage, actionError];
}
