import '../../core/api/json_read.dart';

/// The signed-in user. Deliberately has no token field (R9).
class AuthUser {
  const AuthUser({required this.username, required this.displayName});

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final first = json.readOrNull<String>('firstName') ?? '';
    final last = json.readOrNull<String>('lastName') ?? '';
    final username = json.read<String>('username');
    final name = '$first $last'.trim();
    return AuthUser(
      username: username,
      displayName: name.isEmpty ? username : name,
    );
  }

  final String username;
  final String displayName;
}
