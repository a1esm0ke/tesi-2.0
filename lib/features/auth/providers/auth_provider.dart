import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/app_models.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signInAnonymously() => _auth.signInAnonymously();

  Future<void> signOut() => _auth.signOut();

  String? get currentUserId => _auth.currentUser?.uid;
}

final Provider<AuthService> authServiceProvider =
    Provider<AuthService>((ProviderRef<AuthService> ref) => AuthService());

final StreamProvider<User?> authStateProvider =
    StreamProvider<User?>((StreamProviderRef<User?> ref) {
  final AuthService authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

final AutoDisposeStreamProvider<AuthState> authStateNotifierProvider =
    StreamProvider.autoDispose<AuthState>(
        (AutoDisposeStreamProviderRef<AuthState> ref) async* {
  final AuthService authService = ref.watch(authServiceProvider);
  try {
    User? user = authService.currentUser;
    if (user == null) {
      user = (await authService.signInAnonymously()).user;
    }
    if (user != null) {
      yield AuthAuthenticated(user.uid);
    }
  } catch (_) {
    // Firebase non disponibile: l'app continua in modalita locale
    yield const AuthAuthenticated('local-user');
    return;
  }
  await for (final User? user in authService.authStateChanges) {
    if (user != null) {
      yield AuthAuthenticated(user.uid);
    }
  }
});
