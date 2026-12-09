import 'dart:math' as math;

import '../utils/app_constants.dart';

/// One day of forecast data.
///
/// The free OpenWeatherMap `/forecast` endpoint returns 40 entries (one
/// every 3 hours for 5 days). [ForecastModel.listFromJson] groups them by
/// calendar day (in the city's local time) to produce daily summaries.
class ForecastModel {
  final DateTime date;
  final double tempMin; // °C
  final double tempMax; // °C
  final String condition;
  final String description;
  final String iconCode;

  const ForecastModel({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.condition,
    required this.description,
    required this.iconCode,
  });

  static List<ForecastModel> listFromJson(Map<String, dynamic> json) {
    final city = json['city'] as Map<String, dynamic>?;
    final offsetSeconds = (city?['timezone'] as num?)?.toInt() ?? 0;
    final entries = json['list'] as List;

    // Group the 3-hour slots by local calendar day (insertion-ordered).
    final Map<DateTime, List<_Slot>> byDay = {};
    for (final item in entries) {
      final map = item as Map<String, dynamic>;
      final unixSeconds = (map['dt'] as num).toInt() + offsetSeconds;
      final local = DateTime.fromMillisecondsSinceEpoch(
        unixSeconds * 1000,
        isUtc: true,
      );
      final day = DateTime.utc(local.year, local.month, local.day);
      byDay.putIfAbsent(day, () => []).add(_Slot(local, map));
    }

    final days = <ForecastModel>[];
    byDay.forEach((day, slots) {
      double min = double.infinity;
      double max = -double.infinity;
      for (final slot in slots) {
        final main = slot.data['main'] as Map<String, dynamic>;
        min = math.min(min, (main['temp_min'] as num).toDouble());
        max = math.max(max, (main['temp_max'] as num).toDouble());
      }

      // Use the slot closest to midday as the day's representative weather.
      final rep = slots.reduce(
        (a, b) =>
            (a.time.hour - 12).abs() <= (b.time.hour - 12).abs() ? a : b,
      );
      final weather = (rep.data['weather'] as List).first as Map<String, dynamic>;
      final icon = weather['icon'] as String;

      days.add(ForecastModel(
        date: day,
        tempMin: min,
        tempMax: max,
        condition: weather['main'] as String,
        description: weather['description'] as String,
        // Daily summary always uses the daytime version of the icon.
        iconCode: icon.endsWith('n')
            ? '${icon.substring(0, icon.length - 1)}d'
            : icon,
      ));
    });

    return days.take(AppConstants.forecastDays).toList();
  }
}

class _Slot {
  final DateTime time;
  final Map<String, dynamic> data;
  const _Slot(this.time, this.data);
}
