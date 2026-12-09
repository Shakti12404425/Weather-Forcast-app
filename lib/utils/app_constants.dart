import 'package:flutter/material.dart';

/// App-wide constants and small helpers (no secrets here).
class AppConstants {
  AppConstants._();

  // --- API ---
  static const String apiHost = 'api.openweathermap.org';
  static const String currentWeatherPath = '/data/2.5/weather';
  static const String forecastPath = '/data/2.5/forecast';
  static const Duration requestTimeout = Duration(seconds: 10);

  /// City loaded when the app starts (its weather is still fetched live).
  static const String defaultCity = 'Delhi';

  /// Number of forecast days shown.
  static const int forecastDays = 5;

  /// Weather icon image served by OpenWeatherMap, e.g. "10d".
  static String iconUrl(String iconCode) =>
      'https://openweathermap.org/img/wn/$iconCode@2x.png';

  // --- Date labels ---
  static const List<String> weekdaysShort = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];
  static const List<String> monthsShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  // --- Theming ---
  static const List<Color> defaultGradient = [
    Color(0xFF2193B0),
    Color(0xFF1E3C72),
  ];

  /// Picks a background gradient based on the weather condition and
  /// whether it is day or night (icon codes end with "d" or "n").
  static List<Color> gradientFor(String condition, String iconCode) {
    final isNight = iconCode.endsWith('n');
    switch (condition.toLowerCase()) {
      case 'clear':
        return isNight
            ? const [Color(0xFF0F2027), Color(0xFF2C5364)]
            : const [Color(0xFF2193B0), Color(0xFF6DD5ED)];
      case 'clouds':
        return isNight
            ? const [Color(0xFF232526), Color(0xFF414345)]
            : const [Color(0xFF606C88), Color(0xFF3F4C6B)];
      case 'rain':
      case 'drizzle':
        return const [Color(0xFF373B44), Color(0xFF4286F4)];
      case 'thunderstorm':
        return const [Color(0xFF1F1C2C), Color(0xFF928DAB)];
      case 'snow':
        return const [Color(0xFF5C7AA8), Color(0xFFA8C0E0)];
      default: // mist, haze, fog, smoke, dust...
        return const [Color(0xFF485563), Color(0xFF29323C)];
    }
  }
}
