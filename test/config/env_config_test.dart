import 'package:flutter_test/flutter_test.dart';

import 'package:airmatch/config/env_config.dart';

void main() {
  test('EnvConfig defaults to development label', () {
    expect(EnvConfig.environment.label, 'development');
  });
}
