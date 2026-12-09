import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_forecast_app/models/forecast_model.dart';
import 'package:weather_forecast_app/models/weather_model.dart';
import 'package:weather_forecast_app/services/weather_service.dart';

// Sample payloads shaped like real OpenWeatherMap responses.
const _weatherJson = '''
{
  "name": "London",
  "sys": {"country": "GB"},
  "main": {"temp": 12.5, "feels_like": 11.0, "temp_min": 10.0,
           "temp_max": 14.0, "pressure": 1012, "humidity": 80},
  "wind": {"speed": 10},
  "weather": [{"main": "Clouds", "description": "broken clouds", "icon": "04d"}]
}
''';

Map<String, dynamic> _slot(int dt, double min, double max, String icon) => {
      'dt': dt,
      'main': {'temp_min': min, 'temp_max': max},
      'weather': [
        {'main': 'Clear', 'description': 'clear sky', 'icon': icon}
      ],
    };

void main() {
  group('WeatherModel', () {
    test('parses JSON and converts wind to km/h', () {
      final model = WeatherModel.fromJson(
        {
          'name': 'London',
          'sys': {'country': 'GB'},
          'main': {
            'temp': 12.5,
            'feels_like': 11.0,
            'temp_min': 10.0,
            'temp_max': 14.0,
            'pressure': 1012,
            'humidity': 80,
          },
          'wind': {'speed': 10},
          'weather': [
            {'main': 'Clouds', 'description': 'broken clouds', 'icon': '04d'}
          ],
        },
      );
      expect(model.cityName, 'London');
      expect(model.country, 'GB');
      expect(model.humidity, 80);
      expect(model.windSpeedKmh, closeTo(36, 0.001));
      expect(model.condition, 'Clouds');
    });
  });

  group('ForecastModel', () {
    test('groups 3-hour slots into days with min/max and daytime icon', () {
      final json = {
        'city': {'timezone': 0},
        'list': [
          _slot(1704099600, 5, 8, '01d'), // 2024-01-01 09:00 UTC
          _slot(1704110400, 6, 10, '02d'), // 2024-01-01 12:00 UTC
          _slot(1704196800, 3, 7, '10n'), // 2024-01-02 12:00 UTC
        ],
      };
      final days = ForecastModel.listFromJson(json);
      expect(days.length, 2);
      expect(days[0].tempMin, 5);
      expect(days[0].tempMax, 10);
      expect(days[0].iconCode, '02d');
      expect(days[1].iconCode, '10d'); // night icon converted to day
    });
  });

  group('WeatherService', () {
    test('returns a WeatherModel on HTTP 200', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['q'], 'London');
        expect(request.url.queryParameters['units'], 'metric');
        return http.Response(_weatherJson, 200);
      });
      final service = WeatherService(client: client, apiKey: 'test-key');
      final weather = await service.fetchCurrentWeather('London');
      expect(weather.cityName, 'London');
    });

    test('throws a friendly WeatherException on HTTP 404', () async {
      final client = MockClient((_) async =>
          http.Response('{"cod":"404","message":"city not found"}', 404));
      final service = WeatherService(client: client, apiKey: 'test-key');
      expect(
        () => service.fetchCurrentWeather('xyzxyz'),
        throwsA(isA<WeatherException>()
            .having((e) => e.message, 'message', contains('City not found'))),
      );
    });

    test('throws when the API key is not configured', () async {
      final service = WeatherService(
        client: MockClient((_) async => http.Response('{}', 200)),
        apiKey: 'YOUR_API_KEY_HERE',
      );
      expect(() => service.fetchCurrentWeather('London'),
          throwsA(isA<WeatherException>()));
    });
  });
}
