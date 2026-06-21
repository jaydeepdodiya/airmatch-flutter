import 'package:flutter_test/flutter_test.dart';

import 'package:airmatch/core/constants/app_strings.dart';

void main() {
  test('App branding constants are set', () {
    expect(AppStrings.appName, 'AirMatch');
    expect(AppStrings.tagline, isNotEmpty);
  });
}
