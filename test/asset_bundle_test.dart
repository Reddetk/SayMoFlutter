import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Icons live in the saymo_design package now. A missing `package:` argument on
/// SvgPicture.asset does not throw — the icon just renders nothing — so the only
/// honest check is that the bundle really carries the assets.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final file in [
    'check.svg',
    'linear_menu.svg',
    'linear_chevron_left.svg',
    'saymo_launch_logo.svg',
  ]) {
    test('$file is bundled from saymo_design', () async {
      final data = await rootBundle.load('packages/saymo_design/assets/icons/$file');
      expect(data.lengthInBytes, greaterThan(0));
    });
  }
}
