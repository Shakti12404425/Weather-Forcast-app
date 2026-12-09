/// Current weather for one city, parsed from the OpenWeatherMap
/// `/data/2.5/weather` endpoint.
class WeatherModel {
  final String cityName;
  final String country;
  final double temperature; // °C
  final double feelsLike; // °C
  final double tempMin; // °C
  final double tempMax; // °C
  final int humidity; // %
  final int pressure; // hPa
  final double windSpeedKmh; // converted from m/s
  final String condition; // e.g. "Clouds"
  final String description; // e.g. "broken clouds"
  final String iconCode; // e.g. "04d"

  const WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.windSpeedKmh,
    required this.condition,
    required this.description,
    required this.iconCode,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weather = (json['weather'] as List).first as Map<String, dynamic>;
    final wind = (json['wind'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final sys = (json['sys'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    return WeatherModel(
      cityName: json['name'] as String? ?? 'Unknown',
      country: sys['country'] as String? ?? '',
      temperature: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      tempMin: (main['temp_min'] as num).toDouble(),
      tempMax: (main['temp_max'] as num).toDouble(),
      humidity: (main['humidity'] as num).toInt(),
      pressure: (main['pressure'] as num).toInt(),
      // The API returns metres/second; 1 m/s = 3.6 km/h.
      windSpeedKmh: ((wind['speed'] as num?) ?? 0).toDouble() * 3.6,
      condition: weather['main'] as String,
      description: weather['description'] as String,
      iconCode: weather['icon'] as String,
    );
  }
}
