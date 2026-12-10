import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_read.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';
import 'auth_user.dart';

/// DummyJSON login: POST /auth/login returns the user and an accessToken.
/// The token goes straight to secure storage and is never returned.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._store);

  final ApiClient _api;
  final SecureStore _store;

  @override
  Future<AuthUser> signIn(String username, String password) async {
    final json = await _api.post('/auth/login', {
      'username': username,
      'password': password,
      'expiresInMins': 60 * 24,
    });
    try {
      final map = json as Map<String, dynamic>;
      await _store.saveToken(map.read<String>('accessToken'));
      return AuthUser.fromJson(map);
    } on FormatException catch (error) {
      throw BadResponseException('auth: ${error.message}');
    } on TypeError catch (error) {
      throw BadResponseException('auth: $error');
    }
  }

  @override
  Future<bool> hasSession() async => await _store.readToken() != null;

  @override
  Future<void> signOut() => _store.deleteToken();
}
