import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/auth/auth_model.dart';
import 'package:travel_planner/features/auth/fake_auth_repository.dart';

import '../../core/storage/memory_secure_store.dart';

void main() {
  late MemorySecureStore store;
  late AuthModel auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = MemorySecureStore();
    auth = AuthModel(
      FakeAuthRepository(store, delay: Duration.zero),
      await SharedPreferences.getInstance(),
    );
  });

  test('a wrong password shows the server error and stores no token', () async {
    final ok = await auth.signIn('emily', 'wrong-pass');

    expect(ok, isFalse);
    expect(auth.error, isA<ClientErrorException>());
    expect(store.token, isNull);
  });

  test('sign in stores the token, sign out deletes it', () async {
    final ok = await auth.signIn('emily', FakeAuthRepository.demoPassword);
    expect(ok, isTrue);
    expect(await auth.hasSession(), isTrue);

    await auth.signOut();

    expect(store.token, isNull);
    expect(await auth.hasSession(), isFalse);
  });
}
