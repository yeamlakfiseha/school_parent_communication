import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

import '../../../core/firebase/firebase_failure.dart';
import '../../../core/firebase/firestore_collections.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';

/// Firebase Authentication + Firestore user-profile implementation of [AuthRepository].
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    fb_auth.FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? fb_auth.FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final fb_auth.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      throw const FirebaseFailure(
        FirebaseFailureKind.invalidCredentials,
        'Enter both your email and password.',
      );
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const FirebaseFailure(
          FirebaseFailureKind.userNotFound,
          'No authenticated user was returned.',
        );
      }
      return await _loadUserProfile(firebaseUser);
    } on fb_auth.FirebaseAuthException catch (error) {
      throw mapFirebaseAuthException(error);
    } on FirebaseException catch (error) {
      throw mapFirebaseException(error);
    }
  }

  /// Returns the currently signed-in [User] profile, or `null` when signed out.
  @override
  Future<User?> currentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    try {
      return await _loadUserProfile(firebaseUser);
    } on FirebaseException catch (error) {
      throw mapFirebaseException(error);
    }
  }

  Future<User> _loadUserProfile(fb_auth.User firebaseUser) async {
    final doc = await _firestore
        .collection(FirestoreCollections.users)
        .doc(firebaseUser.uid)
        .get();
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw const FirebaseFailure(
        FirebaseFailureKind.notFound,
        'User profile was not found. Contact a school administrator.',
      );
    }
    try {
      final normalized = Map<String, dynamic>.from(data);
      normalized['id'] ??= firebaseUser.uid;
      normalized['email'] ??= firebaseUser.email ?? '';
      normalized['name'] ??= firebaseUser.displayName ?? '';
      return User.fromJson(normalized);
    } on Object {
      throw const FirebaseFailure(
        FirebaseFailureKind.invalidData,
        'User profile data is invalid.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseException catch (error) {
      throw mapFirebaseException(error);
    }
  }
}
