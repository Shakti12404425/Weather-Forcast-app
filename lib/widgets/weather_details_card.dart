import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import 'glass_container.dart';

/// Grid of detail tiles: feels like, humidity, wind, pressure, min, max.
class WeatherDetailsCard extends StatelessWidget {
  const WeatherDetailsCard({super.key, required this.weather});

  final WeatherModel weather;

  @override
  Widget build(BuildContext context) {
    final items = <_DetailItem>[
      _DetailItem(Icons.thermostat, 'Feels like',
          '${weather.feelsLike.round()}°C'),
      _DetailItem(Icons.water_drop_outlined, 'Humidity',
          '${weather.humidity}%'),
      _DetailItem(Icons.air, 'Wind',
          '${weather.windSpeedKmh.toStringAsFixed(1)} km/h'),
      _DetailItem(Icons.speed, 'Pressure', '${weather.pressure} hPa'),
      _DetailItem(Icons.arrow_downward, 'Min temp',
          '${weather.tempMin.round()}°C'),
      _DetailItem(Icons.arrow_upward, 'Max temp',
          '${weather.tempMax.round()}°C'),
    ];

    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Details',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          // LayoutBuilder makes the grid responsive: 2 columns on phones,
          // 3 on wider screens.
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 12.0;
              final columns = constraints.maxWidth > 420 ? 3 : 2;
              final tileWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: items
                    .map((item) => SizedBox(
                          width: tileWidth,
                          child: _DetailTile(item: item),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DetailItem {
  final IconData icon;
  final String label;
  final String value;
  const _DetailItem(this.icon, this.label, this.value);
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.item});

  final _DetailItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(item.icon, color: Colors.white, size: 22),
          const SizedBox(height: 8),
          Text(item.label,
              style: textTheme.bodySmall?.copyWith(color: Colors.white70)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              item.value,
              style: textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
