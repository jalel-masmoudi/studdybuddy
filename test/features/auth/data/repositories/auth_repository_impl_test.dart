import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class _MockUserCredential extends Mock implements UserCredential {}

class _MockUser extends Mock implements User {}

// ignore: subtype_of_sealed_class
class _MockUsersCollection extends Mock
    implements CollectionReference<Map<String, Object?>> {}

// ignore: subtype_of_sealed_class
class _MockUserDoc extends Mock
    implements DocumentReference<Map<String, Object?>> {}

void main() {
  late _MockFirebaseAuth auth;
  late _MockFirebaseFirestore firestore;
  late _MockUsersCollection usersCollection;
  late _MockUserDoc userDoc;
  late _MockUserCredential credential;
  late _MockUser firebaseUser;
  late StreamController<User?> firebaseAuthController;
  late AuthRepositoryImpl repository;

  setUp(() {
    auth = _MockFirebaseAuth();
    firestore = _MockFirebaseFirestore();
    usersCollection = _MockUsersCollection();
    userDoc = _MockUserDoc();
    credential = _MockUserCredential();
    firebaseUser = _MockUser();
    firebaseAuthController = StreamController<User?>.broadcast();

    when(() => auth.authStateChanges())
        .thenAnswer((_) => firebaseAuthController.stream);
    when(() => auth.currentUser).thenReturn(null);
    when(() => firestore.collection('users')).thenReturn(usersCollection);
    when(() => usersCollection.doc('uid-1')).thenReturn(userDoc);
    when(() => credential.user).thenReturn(firebaseUser);
    when(() => firebaseUser.uid).thenReturn('uid-1');
    when(() => firebaseUser.email).thenReturn('sara@uni.edu');
    when(() => firebaseUser.displayName).thenReturn('Sara');
    when(() => firebaseUser.updateDisplayName(any())).thenAnswer((_) async {});
    when(() => auth.signOut()).thenAnswer((_) async {
      when(() => auth.currentUser).thenReturn(null);
      firebaseAuthController.add(null);
    });

    repository = AuthRepositoryImpl(auth, firestore);
  });

  tearDown(() async {
    await firebaseAuthController.close();
  });

  test('register defers auth emission until Firestore write finishes and succeeds on retry', () async {
    final emitted = <AppUser?>[];
    final sub = repository.authStateChanges().listen(emitted.add);
    final writeGate = Completer<void>();
    var attempts = 0;

    when(
      () => auth.createUserWithEmailAndPassword(
        email: 'sara@uni.edu',
        password: 'password123',
      ),
    ).thenAnswer((_) async {
      when(() => auth.currentUser).thenReturn(firebaseUser);
      firebaseAuthController.add(firebaseUser);
      return credential;
    });

    when(() => userDoc.set(any())).thenAnswer((_) async {
      attempts++;
      if (attempts == 1) {
        await writeGate.future;
        throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
      }
    });

    final future = repository.register(
      displayName: 'Sara',
      email: 'sara@uni.edu',
      password: 'password123',
    );
    await pumpEventQueue();

    expect(repository.currentUser, isNull);
    expect(emitted, isEmpty);

    writeGate.complete();
    final result = await future;
    await pumpEventQueue();

    expect(attempts, 2);
    expect(
      result,
      const AppUser(id: 'uid-1', email: 'sara@uni.edu', displayName: 'Sara'),
    );
    expect(repository.currentUser, result);
    expect(emitted, [result]);

    await sub.cancel();
  });

  test('register signs out and throws Failure without emitting user when Firestore retry fails', () async {
    final emitted = <AppUser?>[];
    final sub = repository.authStateChanges().listen(emitted.add);

    when(
      () => auth.createUserWithEmailAndPassword(
        email: 'sara@uni.edu',
        password: 'password123',
      ),
    ).thenAnswer((_) async {
      when(() => auth.currentUser).thenReturn(firebaseUser);
      firebaseAuthController.add(firebaseUser);
      return credential;
    });

    when(() => userDoc.set(any())).thenThrow(
      FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
    );

    await expectLater(
      () => repository.register(
        displayName: 'Sara',
        email: 'sara@uni.edu',
        password: 'password123',
      ),
      throwsA(isA<NetworkFailure>()),
    );
    await pumpEventQueue();

    verify(() => userDoc.set(any())).called(2);
    verify(() => auth.signOut()).called(1);
    expect(repository.currentUser, isNull);
    expect(emitted, [null]);

    await sub.cancel();
  });
}
