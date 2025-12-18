import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? null : null,
  );

  User? get currentUser => _firebaseAuth.currentUser;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.setCustomParameters({'prompt': 'select_account'});
        return await _firebaseAuth.signInWithPopup(googleProvider);
      } else {
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

        if (googleUser == null) {
          return null;
        }

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        return await _firebaseAuth.signInWithCredential(credential);
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Помилка входу через Google: ${e.toString()}');
    }
  }

  Future<void> signOut() async {
    if (kIsWeb) {
      // On Web, only sign out from Firebase Auth
      await _firebaseAuth.signOut();
    } else {
      // On mobile, sign out from both
      await Future.wait([_firebaseAuth.signOut(), _googleSignIn.signOut()]);
    }
  }

  Exception _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return Exception('Користувача не знайдено');
      case 'wrong-password':
        return Exception('Невірний пароль');
      case 'invalid-credential':
        return Exception('Невірний email або пароль');
      case 'email-already-in-use':
        return Exception('Цей email вже використовується');
      case 'weak-password':
        return Exception('Пароль занадто слабкий');
      case 'invalid-email':
        return Exception('Невірний формат email');
      case 'user-disabled':
        return Exception('Цей акаунт заблокований');
      case 'too-many-requests':
        return Exception('Забагато спроб. Спробуйте пізніше');
      case 'operation-not-allowed':
        return Exception('Операція недоступна');
      case 'requires-recent-login':
        return Exception('Потрібна повторна авторизація');
      default:
        return Exception('Сталася помилка: ${e.message}');
    }
  }
}
