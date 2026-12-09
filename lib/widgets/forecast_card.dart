import 'package:flutter/material.dart';

import '../models/forecast_model.dart';
import '../utils/app_constants.dart';
import 'weather_icon.dart';

/// One row of the 5-day forecast: day, icon, condition, max / min.
class ForecastCard extends StatelessWidget {
  const ForecastCard({super.key, required this.forecast, this.isToday = false});

  final ForecastModel forecast;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final weekday = AppConstants.weekdaysShort[forecast.date.weekday - 1];
    final month = AppConstants.monthsShort[forecast.date.month - 1];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday ? 'Today' : weekday,
                  style: textTheme.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${forecast.date.day} $month',
                  style: textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          WeatherIcon(iconCode: forecast.iconCode, size: 48),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              forecast.condition,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(color: Colors.white),
            ),
          ),
          Text(
            '${forecast.tempMax.round()}° / ${forecast.tempMin.round()}°',
            style: textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
