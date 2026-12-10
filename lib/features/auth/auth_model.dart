import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

/// Sign-in state. The token itself never reaches this class.
class AuthModel extends ChangeNotifier {
  AuthModel(this._repository, this._prefs);

  static const _nameKey = 'display_name';

  final AuthRepository _repository;
  final SharedPreferences _prefs;

  bool busy = false;
  ApiException? error;

  String get displayName => _prefs.getString(_nameKey) ?? 'Traveller';

  Future<bool> hasSession() => _repository.hasSession();

  /// Returns true on success. A second call while busy is ignored.
  Future<bool> signIn(String username, String password) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final user = await _repository.signIn(username, password);
      await _prefs.setString(_nameKey, user.displayName);
      return true;
    } on ApiException catch (e) {
      error = e;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    await _prefs.remove(_nameKey);
    notifyListeners();
  }
}
