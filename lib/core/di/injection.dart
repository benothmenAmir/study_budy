import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import 'package:study_budy_exam/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:study_budy_exam/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/register.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/send_password_reset.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/sign_in.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/sign_out.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/update_display_name.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/login_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/register_cubit.dart';
import 'package:study_budy_exam/features/subjects/data/repositories/notes_repository_impl.dart';
import 'package:study_budy_exam/features/subjects/data/repositories/subjects_repository_impl.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/notes_repository.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/create_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/delete_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/get_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/update_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/watch_notes.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/count_notes.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/create_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/delete_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/rename_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/watch_subjects.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/note_editor_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/notes_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/subjects_cubit.dart';

import 'package:study_budy_exam/features/study_tools/data/datasources/firebase_gemini_client.dart';
import 'package:study_budy_exam/features/study_tools/data/datasources/gemini_client.dart';
import 'package:study_budy_exam/features/study_tools/data/repositories/study_ai_repository_impl.dart';
import 'package:study_budy_exam/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/summary_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(auth: sl(), firestore: sl()),
  );
  sl.registerLazySingleton<SubjectsRepository>(
    () => SubjectsRepositoryImpl(auth: sl(), firestore: sl()),
  );
  sl.registerLazySingleton<NotesRepository>(
    () => NotesRepositoryImpl(auth: sl(), firestore: sl()),
  );

  // Auth use cases
  sl.registerLazySingleton(() => WatchAuthState(sl()));
  sl.registerLazySingleton(() => SignIn(sl()));
  sl.registerLazySingleton(() => Register(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => SendPasswordReset(sl()));
  sl.registerLazySingleton(() => UpdateDisplayName(sl()));

  // Subjects use cases
  sl.registerLazySingleton(() => WatchSubjects(sl()));
  sl.registerLazySingleton(() => CreateSubject(sl()));
  sl.registerLazySingleton(() => RenameSubject(sl()));
  sl.registerLazySingleton(() => DeleteSubject(sl()));
  sl.registerLazySingleton(() => CountNotes(sl()));

  // Notes use cases
  sl.registerLazySingleton(() => WatchNotes(sl()));
  sl.registerLazySingleton(() => GetNote(sl()));
  sl.registerLazySingleton(() => CreateNote(sl()));
  sl.registerLazySingleton(() => UpdateNote(sl()));
  sl.registerLazySingleton(() => DeleteNote(sl()));

  // Cubits (a new instance per screen)
  sl.registerFactory(() => LoginCubit(sl()));
  sl.registerFactory(() => RegisterCubit(sl()));
  sl.registerFactory(() => ForgotPasswordCubit(sl()));
  sl.registerFactory(() => ProfileCubit(sl(), sl(), sl()));
  sl.registerFactory(() => SubjectsCubit(sl(), sl(), sl(), sl(), sl()));
  sl.registerFactory(() => NotesCubit(sl(), sl()));
  sl.registerFactory(() => NoteEditorCubit(sl(), sl(), sl(), sl()));

  // Study tools (F3)
  sl.registerLazySingleton<GeminiClient>(() => FirebaseGeminiClient());
  sl.registerLazySingleton<StudyAiRepository>(
    () => StudyAiRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => SummarizeNote(sl(), sl()));
  sl.registerFactory(() => StudyHubCubit(sl()));
  sl.registerLazySingleton(() => GenerateQuiz(sl()));
  sl.registerFactory(() => SummaryCubit(sl()));
  sl.registerFactory(() => QuizCubit(sl()));
  sl.registerLazySingleton(() => GenerateFlashcards(sl()));
  sl.registerFactory(() => FlashcardsCubit(sl()));
}
