import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_planner/features/settings/settings_model.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('settings survive a new model (a restart)', () async {
    final first = SettingsModel(await SharedPreferences.getInstance());
    await first.setDarkMode(true);
    await first.setDefaultRegion('Asia');

    final again = SettingsModel(await SharedPreferences.getInstance());

    expect(again.darkMode, isTrue);
    expect(again.defaultRegion, 'Asia');
  });

  test('defaults: light theme and all regions', () async {
    final settings = SettingsModel(await SharedPreferences.getInstance());

    expect(settings.darkMode, isFalse);
    expect(settings.defaultRegion, isNull);
  });
}
