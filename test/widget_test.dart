import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/app.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

class _MockGetCurrentUser extends Mock implements GetCurrentUser {}

class _MockWatchAuthState extends Mock implements WatchAuthState {}

class _MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  testWidgets('StudyBuddyApp renders subjects route when signed in', (
    WidgetTester tester,
  ) async {
    await sl.reset();
    final getCurrentUser = _MockGetCurrentUser();
    final watchAuthState = _MockWatchAuthState();
    final subjectsCubit = _MockSubjectsCubit();
    when(() => getCurrentUser()).thenReturn(
      const AppUser(id: 'uid-1', email: 'sara@uni.edu', displayName: 'Sara'),
    );
    when(() => watchAuthState()).thenAnswer((_) => const Stream.empty());
    when(() => subjectsCubit.state).thenReturn(
      const SubjectsState(status: SubjectsStatus.success, subjects: []),
    );
    when(() => subjectsCubit.watch()).thenAnswer((_) async {});
    sl.registerFactory<SubjectsCubit>(() => subjectsCubit);

    final router = createAppRouter(
      getCurrentUser: getCurrentUser,
      watchAuthState: watchAuthState,
    );

    await tester.pumpWidget(StudyBuddyApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Subjects'), findsWidgets);
    router.dispose();
    await sl.reset();
  });
}
