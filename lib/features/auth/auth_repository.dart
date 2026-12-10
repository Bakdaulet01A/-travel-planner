import 'auth_user.dart';

abstract interface class AuthRepository {
  /// Signs in and keeps the token in secure storage.
  Future<AuthUser> signIn(String username, String password);

  Future<bool> hasSession();

  /// Deletes the stored token.
  Future<void> signOut();
}
