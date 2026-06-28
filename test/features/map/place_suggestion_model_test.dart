import 'package:flutter_test/flutter_test.dart';

import 'package:airmatch/features/map/data/models/place_suggestion_model.dart';

void main() {
  test('PlaceSuggestionModel parses autocomplete JSON', () {
    final model = PlaceSuggestionModel.fromJson({
      'place_id': 'abc123',
      'description': 'San Francisco, CA, USA',
    });

    expect(model.placeId, 'abc123');
    expect(model.description, 'San Francisco, CA, USA');
  });
}
