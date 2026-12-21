import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

enum FirebaseFailureKind {
  invalidCredentials,
  userNotFound,
  userDisabled,
  permissionDenied,
  notFound,
  network,
  unavailable,
  invalidData,
  unknown,
}

class FirebaseFailure implements Exception {
  const FirebaseFailure(
    this.kind,
    this.message, {
    this.code,
    this.canRetry = false,
  });

  final FirebaseFailureKind kind;
  final String message;
  final String? code;
  final bool canRetry;

  @override
  String toString() => message;
}

FirebaseFailure mapFirebaseAuthException(FirebaseAuthException error) {
  switch (error.code) {
    case 'invalid-email':
      return const FirebaseFailure(
        FirebaseFailureKind.invalidCredentials,
        'Enter a valid email address.',
        code: 'invalid-email',
      );
    case 'wrong-password':
    case 'invalid-credential':
      return const FirebaseFailure(
        FirebaseFailureKind.invalidCredentials,
        'Incorrect email or password.',
        code: 'invalid-credential',
      );
    case 'user-not-found':
      return const FirebaseFailure(
        FirebaseFailureKind.userNotFound,
        'No account found for this email.',
        code: 'user-not-found',
      );
    case 'user-disabled':
      return const FirebaseFailure(
        FirebaseFailureKind.userDisabled,
        'This account has been disabled. Contact a school administrator.',
        code: 'user-disabled',
      );
    case 'too-many-requests':
      return const FirebaseFailure(
        FirebaseFailureKind.unavailable,
        'Too many sign-in attempts. Wait a moment and try again.',
        code: 'too-many-requests',
        canRetry: true,
      );
    case 'network-request-failed':
      return const FirebaseFailure(
        FirebaseFailureKind.network,
        'Network error while signing in. Check your connection and try again.',
        code: 'network-request-failed',
        canRetry: true,
      );
    default:
      return FirebaseFailure(
        FirebaseFailureKind.unknown,
        error.message?.trim().isNotEmpty == true
            ? error.message!
            : 'Authentication failed. Please try again.',
        code: error.code,
        canRetry: true,
      );
  }
}

FirebaseFailure mapFirebaseException(FirebaseException error) {
  switch (error.code) {
    case 'permission-denied':
    case 'unauthenticated':
      return FirebaseFailure(
        FirebaseFailureKind.permissionDenied,
        'You do not have permission to access this data.',
        code: error.code,
      );
    case 'not-found':
      return const FirebaseFailure(
        FirebaseFailureKind.notFound,
        'Requested record was not found.',
        code: 'not-found',
      );
    case 'unavailable':
    case 'deadline-exceeded':
      return FirebaseFailure(
        FirebaseFailureKind.unavailable,
        'School data service is temporarily unavailable. Please try again.',
        code: error.code,
        canRetry: true,
      );
    default:
      return FirebaseFailure(
        FirebaseFailureKind.unknown,
        error.message?.trim().isNotEmpty == true
            ? error.message!
            : 'Could not complete Firebase request.',
        code: error.code,
        canRetry: true,
      );
  }
}
