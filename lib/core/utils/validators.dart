import '../constants/app_strings.dart';

abstract final class Validators {
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.required;
    return null;
  }

  static String? email(String? value) {
    if (value == null || !value.contains('@')) return AppStrings.invalidEmail;
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.length < 6) return AppStrings.passwordMinLength;
    return null;
  }

  static String? airportIata(String? value) {
    if (value == null || value.trim().length != 3) {
      return AppStrings.airportCodeHint;
    }
    return null;
  }
}
