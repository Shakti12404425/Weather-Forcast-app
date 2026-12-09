import 'package:flutter/material.dart';

import '../models/forecast_model.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/app_constants.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/forecast_card.dart';
import '../widgets/glass_container.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/weather_details_card.dart';

/// The only screen: search bar + current weather + details + forecast.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _service = WeatherService();

  WeatherModel? _weather;
  List<ForecastModel> _forecast = [];
  bool _isLoading = false;
  String? _error;
  String _lastCity = AppConstants.defaultCity;

  @override
  void initState() {
    super.initState();
    _loadWeather(AppConstants.defaultCity);
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  /// Fetches current weather and forecast together for [city].
  Future<void> _loadWeather(String city) async {
    final query = city.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await Future.wait<Object>([
        _service.fetchCurrentWeather(query),
        _service.fetchForecast(query),
      ]);
      if (!mounted) return;
      setState(() {
        _weather = results[0] as WeatherModel;
        _forecast = results[1] as List<ForecastModel>;
        _lastCity = query;
        _isLoading = false;
      });
    } on WeatherException catch (e) {
      _handleError(e.message);
    } catch (_) {
      _handleError('Something went wrong. Please try again.');
    }
  }

  /// With no data on screen, show a full error view; otherwise keep the
  /// previous results and show a SnackBar.
  void _handleError(String message) {
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (_weather == null) _error = message;
    });
    if (_weather != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final weather = _weather;
    final gradient = weather == null
        ? AppConstants.defaultGradient
        : AppConstants.gradientFor(weather.condition, weather.iconCode);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradient,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              // Keeps the layout readable on tablets / web.
              constraints: const BoxConstraints(maxWidth: 600),
              child: RefreshIndicator(
                onRefresh: () => _loadWeather(_lastCity),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    SearchBarWidget(
                      onSearch: _loadWeather,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 12),
                    if (_isLoading && weather != null)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: LinearProgressIndicator(
                          color: Colors.white,
                          backgroundColor: Color(0x33FFFFFF),
                        ),
                      ),
                    _buildBody(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final weather = _weather;

    if (weather == null) {
      if (_isLoading) {
        return const Padding(
          padding: EdgeInsets.only(top: 140),
          child: Center(child: CircularProgressIndicator(color: Colors.white)),
        );
      }
      if (_error != null) {
        return _ErrorView(
          message: _error!,
          onRetry: () => _loadWeather(_lastCity),
        );
      }
      return const SizedBox.shrink();
    }

    // AnimatedSwitcher fades between results when a new city loads.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: Column(
        key: ValueKey('${weather.cityName}-${weather.temperature}'),
        children: [
          CurrentWeatherCard(weather: weather),
          const SizedBox(height: 16),
          WeatherDetailsCard(weather: weather),
          const SizedBox(height: 16),
          if (_forecast.isNotEmpty) _buildForecast(),
          const SizedBox(height: 16),
          const Text(
            'Data provided by OpenWeatherMap',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildForecast() {
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_outlined,
                  color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                '${_forecast.length}-Day Forecast',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _forecast.length; i++) ...[
            if (i > 0) const Divider(color: Color(0x33FFFFFF), height: 1),
            ForecastCard(forecast: _forecast[i], isToday: i == 0),
          ],
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: GlassContainer(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.cloud_off_outlined, color: Colors.white, size: 56),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
