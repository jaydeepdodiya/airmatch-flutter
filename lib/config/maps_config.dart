/// Google Maps / Places configuration.
///
/// Pass the same key at run time:
/// `flutter run --dart-define=GOOGLE_MAPS_API_KEY=your_key`
///
/// Android: also add `GOOGLE_MAPS_API_KEY=your_key` to `android/local.properties`.
/// iOS: set `GMSApiKey` in `ios/Runner/Info.plist`.
class MapsConfig {
  static const googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );

  static bool get isConfigured => googleMapsApiKey.isNotEmpty;

  /// Default map center near SFO — sensible for airport ride matching.
  static const defaultLat = 37.6213;
  static const defaultLng = -122.3790;
}
