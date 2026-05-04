import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:find_app/models/user_model.dart';
import 'package:find_app/services/auth_service.dart';
import 'package:find_app/services/firebase_service.dart';

// Auth notifier using Riverpod 3.x Notifier API
class AuthNotifier extends Notifier<User?> {
  final AuthService authService;
  final FirebaseService firebaseService;

  AuthNotifier(this.authService, this.firebaseService);

  @override
  User? build() {
    return authService.currentUser;
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final credential = await authService.signUp(
        email: email,
        password: password,
      );
      await firebaseService.createUserDocument(
        uid: credential.user!.uid,
        email: email,
        fullName: fullName,
      );
      state = credential.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await authService.signIn(
        email: email,
        password: password,
      );
      state = credential.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await authService.signOut();
      state = null;
    } catch (e) {
      rethrow;
    }
  }
}

final authServiceProvider = Provider((ref) => AuthService());

final firebaseServiceProvider = Provider((ref) => FirebaseService());

// Current user stream
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges();
});

// Auth notifier provider
final authNotifierProvider = NotifierProvider<AuthNotifier, User?>(() {
  final authService = AuthService();
  final firebaseService = FirebaseService();
  return AuthNotifier(authService, firebaseService);
});
