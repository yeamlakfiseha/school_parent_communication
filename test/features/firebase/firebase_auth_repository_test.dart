import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:parentlink/core/firebase/firebase_failure.dart';
import 'package:parentlink/core/firebase/firestore_collections.dart';
import 'package:parentlink/features/auth/data/firebase_auth_repository.dart';
import 'package:parentlink/features/auth/domain/user.dart';
import 'package:parentlink/features/auth/presentation/auth_controller.dart';

void main() {
  group('FirebaseAuthRepository', () {
    test('signs in, loads Firestore user profile, and restores session', () async {
      final mockUser = MockUser(
        uid: 'parent-1',
        email: 'parent@parentlink.test',
        displayName: 'Abebe Bikila',
      );
      final auth = MockFirebaseAuth(mockUser: mockUser);
      final firestore = FakeFirebaseFirestore();
      await firestore.collection(FirestoreCollections.users).doc('parent-1').set({
        'id': 'parent-1',
        'name': 'Abebe Bikila',
        'email': 'parent@parentlink.test',
        'role': 'parent',
      });

      final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);
      final user = await repo.signIn(
        email: 'parent@parentlink.test',
        password: 'password123',
      );

      expect(user, isNotNull);
      expect(user!.id, 'parent-1');
      expect(user.role, UserRole.parent);
      expect(await repo.currentUser(), user);

      // Verify AuthController restores the signed-in session on startup.
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      final restored = await container.read(authControllerProvider.future);
      expect(restored, user);

      await container.read(authControllerProvider.notifier).signOut();
      expect(await repo.currentUser(), isNull);
    });

    test('throws invalidCredentials when email or password is empty', () async {
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(),
        firestore: FakeFirebaseFirestore(),
      );

      await expectLater(
        repo.signIn(email: '  ', password: 'secret'),
        throwsA(
          isA<FirebaseFailure>().having(
            (e) => e.kind,
            'kind',
            FirebaseFailureKind.invalidCredentials,
          ),
        ),
      );
    });

    test('throws notFound when Firestore user profile is missing', () async {
      final mockUser = MockUser(
        uid: 'missing-profile',
        email: 'missing@parentlink.test',
      );
      final repo = FirebaseAuthRepository(
        auth: MockFirebaseAuth(mockUser: mockUser),
        firestore: FakeFirebaseFirestore(),
      );

      await expectLater(
        repo.signIn(email: 'missing@parentlink.test', password: 'password123'),
        throwsA(
          isA<FirebaseFailure>().having(
            (e) => e.kind,
            'kind',
            FirebaseFailureKind.notFound,
          ),
        ),
      );
    });

    test('maps Firestore failure when loading user profile fails', () async {
      final mockUser = MockUser(
        uid: 'parent-1',
        email: 'parent@parentlink.test',
      );
      final auth = MockFirebaseAuth(mockUser: mockUser, signedIn: true);
      final firestore = FakeFirebaseFirestore();
      final userRef = firestore
          .collection(FirestoreCollections.users)
          .doc('parent-1');
      whenCalling(Invocation.method(#get, null))
          .on(userRef)
          .thenThrow(
            FirebaseException(
              plugin: 'cloud_firestore',
              code: 'unavailable',
            ),
          );

      final repo = FirebaseAuthRepository(auth: auth, firestore: firestore);
      await expectLater(
        repo.currentUser(),
        throwsA(
          isA<FirebaseFailure>()
              .having((e) => e.kind, 'kind', FirebaseFailureKind.unavailable)
              .having((e) => e.canRetry, 'canRetry', isTrue),
        ),
      );
    });
  });

  group('mapFirebaseAuthException', () {
    test('maps common auth error codes to user-friendly failures', () {
      expect(
        mapFirebaseAuthException(
          fb_auth.FirebaseAuthException(code: 'wrong-password'),
        ).kind,
        FirebaseFailureKind.invalidCredentials,
      );
      expect(
        mapFirebaseAuthException(
          fb_auth.FirebaseAuthException(code: 'user-disabled'),
        ).kind,
        FirebaseFailureKind.userDisabled,
      );
      expect(
        mapFirebaseAuthException(
          fb_auth.FirebaseAuthException(code: 'user-not-found'),
        ).kind,
        FirebaseFailureKind.userNotFound,
      );
      expect(
        mapFirebaseAuthException(
          fb_auth.FirebaseAuthException(code: 'network-request-failed'),
        ).canRetry,
        isTrue,
      );
    });
  });
}
