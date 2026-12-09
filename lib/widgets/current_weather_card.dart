import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import 'glass_container.dart';
import 'weather_icon.dart';

/// Main card: city, icon, temperature, condition and today's min/max.
class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({super.key, required this.weather});

  final WeatherModel weather;

  String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final location = weather.country.isEmpty
        ? weather.cityName
        : '${weather.cityName}, ${weather.country}';

    return GlassContainer(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on_outlined,
                  color: Colors.white, size: 20),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  location,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          WeatherIcon(iconCode: weather.iconCode, size: 110),
          Text(
            '${weather.temperature.round()}°C',
            style: textTheme.displayLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w300,
            ),
          ),
          Text(
            weather.condition,
            style: textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          Text(
            _capitalize(weather.description),
            style: textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.arrow_upward, color: Colors.white, size: 18),
              Text(' ${weather.tempMax.round()}°',
                  style: textTheme.titleMedium?.copyWith(color: Colors.white)),
              const SizedBox(width: 20),
              const Icon(Icons.arrow_downward, color: Colors.white, size: 18),
              Text(' ${weather.tempMin.round()}°',
                  style: textTheme.titleMedium?.copyWith(color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}
