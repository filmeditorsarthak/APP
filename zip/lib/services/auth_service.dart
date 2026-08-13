import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> login({required String email, required String password}) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } catch (_) {
      throw const AuthServiceException('Unable to sign in. Please try again.');
    }
  }

  Future<UserCredential> signUpClient({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } catch (_) {
      throw const AuthServiceException('Unable to create account. Please try again.');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Exception _mapAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return const AuthServiceException('No account found with that email.');
      case 'wrong-password':
        return const AuthServiceException('Incorrect password. Please try again.');
      case 'email-already-in-use':
        return const AuthServiceException('This email is already registered.');
      case 'weak-password':
        return const AuthServiceException('Password is too weak. Choose a stronger password.');
      case 'network-request-failed':
      case 'too-many-requests':
        return const AuthServiceException('Network error. Please check your connection and try again.');
      case 'invalid-email':
        return const AuthServiceException('Please enter a valid email address.');
      default:
        return AuthServiceException(e.message ?? 'Authentication failed.');
    }
  }
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
