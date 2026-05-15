// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forums_repository/forums_repository.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'auth_repository_test.mocks.dart';

@GenerateMocks([FirebaseAuth, UserCredential, User])
void main() {
  late MockFirebaseAuth auth;
  late AuthRepository repo;

  setUp(() {
    auth = MockFirebaseAuth();
    repo = AuthRepository(firebaseAuth: auth);
  });

  group('AuthRepository.signIn', () {
    test('returns ForumUser on success', () async {
      final user = MockUser();
      final cred = MockUserCredential();
      when(user.uid).thenReturn('uid-1');
      when(user.email).thenReturn('a@b.com');
      when(user.displayName).thenReturn('Alice');
      when(cred.user).thenReturn(user);
      when(
        auth.signInWithEmailAndPassword(
          email: 'a@b.com',
          password: 'pw1234',
        ),
      ).thenAnswer((_) async => cred);

      final result = await repo.signIn(email: 'a@b.com', password: 'pw1234');

      expect(result.id, 'uid-1');
      expect(result.email, 'a@b.com');
      expect(result.authorName, 'Alice');
    });

    test('maps FirebaseAuthException(invalid-credential) to AuthFailure', () {
      when(
        auth.signInWithEmailAndPassword(
          email: anyNamed('email'),
          password: anyNamed('password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'invalid-credential'));

      expect(
        () => repo.signIn(email: 'a@b.com', password: 'bad'),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            contains('Incorrect email or password'),
          ),
        ),
      );
    });

    test('maps weak-password during signUp', () {
      when(
        auth.createUserWithEmailAndPassword(
          email: anyNamed('email'),
          password: anyNamed('password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'weak-password'));

      expect(
        () => repo.signUp(
          email: 'a@b.com',
          password: '123',
          displayName: 'A',
        ),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            contains('Password is too weak'),
          ),
        ),
      );
    });
  });

  test('signOut delegates to FirebaseAuth.signOut', () async {
    when(auth.signOut()).thenAnswer((_) async {});
    await repo.signOut();
    verify(auth.signOut()).called(1);
  });
}
