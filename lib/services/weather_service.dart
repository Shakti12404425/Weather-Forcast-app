import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/forecast_model.dart';
import '../models/weather_model.dart';
import '../utils/app_constants.dart';

/// An error with a message that is safe to show to the user.
class WeatherException implements Exception {
  final String message;
  const WeatherException(this.message);

  @override
  String toString() => message;
}

/// Talks to the OpenWeatherMap REST API.
class WeatherService {
  WeatherService({http.Client? client, String? apiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey ?? ApiConfig.apiKey;

  final http.Client _client;
  final String _apiKey;

  /// Current weather for [city].
  Future<WeatherModel> fetchCurrentWeather(String city) async {
    final json = await _getJson(AppConstants.currentWeatherPath, city);
    try {
      return WeatherModel.fromJson(json);
    } catch (_) {
      throw const WeatherException(
          'Received unexpected data from the weather service.');
    }
  }

  /// 5-day forecast (one summary per day) for [city].
  Future<List<ForecastModel>> fetchForecast(String city) async {
    final json = await _getJson(AppConstants.forecastPath, city);
    try {
      return ForecastModel.listFromJson(json);
    } catch (_) {
      throw const WeatherException(
          'Received unexpected forecast data from the weather service.');
    }
  }

  /// Performs the GET request, maps failures to [WeatherException]s, and
  /// returns the decoded JSON object.
  Future<Map<String, dynamic>> _getJson(String path, String city) async {
    if (_apiKey.isEmpty || _apiKey == 'YOUR_API_KEY_HERE') {
      throw const WeatherException(
          'API key not configured. Add your OpenWeatherMap key to '
          'lib/config/api_config.dart (see README).');
    }

    final uri = Uri.https(AppConstants.apiHost, path, {
      'q': city,
      'appid': _apiKey,
      'units': 'metric', // Celsius
    });

    http.Response response;
    try {
      response = await _client.get(uri).timeout(AppConstants.requestTimeout);
    } on TimeoutException {
      throw const WeatherException(
          'The request timed out. Please check your connection and try again.');
    } on http.ClientException {
      throw const WeatherException(
          'No internet connection. Please check your network and try again.');
    }

    switch (response.statusCode) {
      case 200:
        break;
      case 401:
        throw const WeatherException(
            'Invalid API key. New keys can take up to a couple of hours to '
            'activate - check your key and try again later.');
      case 404:
        throw const WeatherException(
            'City not found. Please check the spelling and try again.');
      case 429:
        throw const WeatherException(
            'Too many requests. Please wait a moment and try again.');
      default:
        throw WeatherException(
            'Weather service error (code ${response.statusCode}). '
            'Please try again later.');
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) throw const FormatException();
      return decoded;
    } on FormatException {
      throw const WeatherException(
          'Received an invalid response from the weather service.');
    }
  }

  void dispose() => _client.close();
}
