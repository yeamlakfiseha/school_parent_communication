import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_config.dart';
import '../data/firebase_auth_repository.dart';
import '../data/in_memory_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';

final useFirebaseProvider = Provider<bool>(
  (ref) =>
      FirebaseConfig.fromEnvironment().isConfigured && Firebase.apps.isNotEmpty,
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ref.watch(useFirebaseProvider)
      ? FirebaseAuthRepository()
      : InMemoryAuthRepository(),
);

final authControllerProvider =
    AsyncNotifierProvider<AuthController, User?>(AuthController.new);

class AuthController extends AsyncNotifier<User?> {
  @override
  Future<User?> build() => ref.read(authRepositoryProvider).currentUser();

  Future<bool> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref
        .read(authRepositoryProvider)
        .signIn(email: email, password: password));
    state = result;
    return result.asData?.value != null;
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(null);
  }
}
