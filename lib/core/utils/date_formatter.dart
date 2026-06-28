import 'package:intl/intl.dart';

/// Centralized date/time formatting for the app.
abstract final class DateFormatter {
  static final _arrivalFormat = DateFormat('MMM d, HH:mm');
  static final _fullFormat = DateFormat('EEE, MMM d · HH:mm');

  /// Trip card: "Jun 20, 14:30"
  static String arrival(DateTime dateTime) {
    return _arrivalFormat.format(dateTime.toLocal());
  }

  /// Create trip picker: "Thu, Jun 20 · 14:30"
  static String full(DateTime dateTime) {
    return _fullFormat.format(dateTime.toLocal());
  }

  static final _chatTimeFormat = DateFormat('HH:mm');

  /// Chat bubble: "14:30"
  static String chatTime(DateTime dateTime) {
    return _chatTimeFormat.format(dateTime.toLocal());
  }

  /// Relative: "in 45 min" or "2 hours ago"
  static String relative(DateTime dateTime) {
    final diff = dateTime.difference(DateTime.now());
    final minutes = diff.inMinutes.abs();

    if (minutes < 1) return 'now';
    if (minutes < 60) {
      return diff.isNegative ? '$minutes min ago' : 'in $minutes min';
    }

    final hours = diff.inHours.abs();
    if (hours < 24) {
      return diff.isNegative ? '$hours h ago' : 'in $hours h';
    }

    return arrival(dateTime);
  }
}
