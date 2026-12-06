import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/fetch_current_user.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/register.dart';
import '../../features/auth/domain/usecases/send_password_reset.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/update_display_name.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/cubit/forgot_password_cubit.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/profile_cubit.dart';
import '../../features/auth/presentation/cubit/register_cubit.dart';
import '../../features/notes/data/repositories/notes_repository_impl.dart';
import '../../features/notes/domain/repositories/notes_repository.dart';
import '../../features/notes/domain/usecases/create_note.dart';
import '../../features/notes/domain/usecases/delete_note.dart';
import '../../features/notes/domain/usecases/get_note.dart';
import '../../features/notes/domain/usecases/update_note.dart';
import '../../features/notes/domain/usecases/watch_notes.dart';
import '../../features/notes/presentation/cubit/note_editor_cubit.dart';
import '../../features/notes/presentation/cubit/notes_cubit.dart';
import '../../features/study_tools/data/repositories/study_ai_repository_impl.dart';
import '../../features/study_tools/domain/repositories/study_ai_repository.dart';
import '../../features/study_tools/domain/usecases/generate_flashcards.dart';
import '../../features/study_tools/domain/usecases/generate_quiz.dart';
import '../../features/study_tools/domain/usecases/summarize_note.dart';
import '../../features/study_tools/presentation/cubit/flashcards_cubit.dart';
import '../../features/study_tools/presentation/cubit/quiz_cubit.dart';
import '../../features/study_tools/presentation/cubit/study_hub_cubit.dart';
import '../../features/study_tools/presentation/cubit/summary_cubit.dart';
import '../../features/subjects/data/repositories/subjects_repository_impl.dart';
import '../../features/subjects/domain/repositories/subjects_repository.dart';
import '../../features/subjects/domain/usecases/count_subject_notes.dart';
import '../../features/subjects/domain/usecases/create_subject.dart';
import '../../features/subjects/domain/usecases/delete_subject.dart';
import '../../features/subjects/domain/usecases/get_subject.dart';
import '../../features/subjects/domain/usecases/rename_subject.dart';
import '../../features/subjects/domain/usecases/watch_subjects.dart';
import '../../features/subjects/presentation/cubit/subjects_cubit.dart';
import '../router/app_router.dart';

final sl = GetIt.instance;

/// Registers core and feature dependencies in the service locator.
Future<void> initDependencies() async {
  // External Firebase SDKs
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<FirebaseAppCheck>(() => FirebaseAppCheck.instance);
  sl.registerLazySingleton<FirebaseAI>(() => FirebaseAI.googleAI());

  // Auth feature
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton(() => WatchAuthState(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => FetchCurrentUser(sl()));
  sl.registerLazySingleton(() => SignIn(sl()));
  sl.registerLazySingleton(() => Register(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => SendPasswordReset(sl()));
  sl.registerLazySingleton(() => UpdateDisplayName(sl()));
  sl.registerFactory(() => LoginCubit(sl()));
  sl.registerFactory(() => RegisterCubit(sl()));
  sl.registerFactory(() => ForgotPasswordCubit(sl()));
  sl.registerFactory(() => ProfileCubit(sl(), sl(), sl()));

  // Subjects feature
  sl.registerLazySingleton<SubjectsRepository>(
    () => SubjectsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton(() => WatchSubjects(sl()));
  sl.registerLazySingleton(() => GetSubject(sl()));
  sl.registerLazySingleton(() => CreateSubject(sl()));
  sl.registerLazySingleton(() => RenameSubject(sl()));
  sl.registerLazySingleton(() => CountSubjectNotes(sl()));
  sl.registerLazySingleton(() => DeleteSubject(sl()));
  sl.registerFactory(() => SubjectsCubit(sl(), sl(), sl(), sl(), sl()));

  // Notes feature
  sl.registerLazySingleton<NotesRepository>(
    () => NotesRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton(() => WatchNotes(sl()));
  sl.registerLazySingleton(() => GetNote(sl()));
  sl.registerLazySingleton(() => CreateNote(sl()));
  sl.registerLazySingleton(() => UpdateNote(sl()));
  sl.registerLazySingleton(() => DeleteNote(sl()));
  sl.registerFactory(() => NotesCubit(sl(), sl(), sl(), sl()));
  sl.registerFactory(() => NoteEditorCubit(sl(), sl(), sl(), sl()));

  // AI Study Tools feature
  sl.registerLazySingleton<StudyAiRepository>(
    () => StudyAiRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => SummarizeNote(sl(), sl()));
  sl.registerLazySingleton(() => GenerateQuiz(sl()));
  sl.registerLazySingleton(() => GenerateFlashcards(sl()));
  sl.registerFactory(() => StudyHubCubit(sl()));
  sl.registerFactory(() => SummaryCubit(sl()));
  sl.registerFactory(() => QuizCubit(sl()));
  sl.registerFactory(() => FlashcardsCubit(sl()));

  // Router
  sl.registerLazySingleton<GoRouter>(
    () => createAppRouter(getCurrentUser: sl(), watchAuthState: sl()),
  );
}
