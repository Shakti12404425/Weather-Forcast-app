import 'package:flutter/material.dart';

import '../utils/app_constants.dart';

/// Shows the OpenWeatherMap icon for [iconCode], with a fallback icon if
/// the image cannot be loaded.
class WeatherIcon extends StatelessWidget {
  const WeatherIcon({super.key, required this.iconCode, this.size = 64});

  final String iconCode;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      AppConstants.iconUrl(iconCode),
      width: size,
      height: size,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : SizedBox(width: size, height: size),
      errorBuilder: (context, error, stackTrace) => SizedBox(
        width: size,
        height: size,
        child: Icon(Icons.wb_cloudy_outlined,
            size: size * 0.7, color: Colors.white),
      ),
    );
  }
}
