import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';
import 'auth_user.dart';

/// Offline login for USE_FAKES=true. Accepts any user name with the
/// password [demoPassword]; anything else fails like the real server (400).
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(
    this._store, {
    this.delay = const Duration(milliseconds: 600),
  });

  static const demoPassword = 'demo123';

  final SecureStore _store;
  final Duration delay;
  int requestCount = 0;

  @override
  Future<AuthUser> signIn(String username, String password) async {
    requestCount++;
    await Future<void>.delayed(delay);
    if (password != demoPassword) {
      throw const ClientErrorException(400, 'Invalid credentials');
    }
    await _store.saveToken('fake-token-$username');
    return AuthUser(username: username, displayName: username);
  }

  @override
  Future<bool> hasSession() async => await _store.readToken() != null;

  @override
  Future<void> signOut() => _store.deleteToken();
}
