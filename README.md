# ☀️ Weather Forecast App

A clean, responsive Flutter weather app with live data from the
[OpenWeatherMap](https://openweathermap.org/api) REST API. Search any city
worldwide and see current conditions plus a 5-day forecast.

## 📸 Screenshots

| Home | Search | Forecast |
|------|--------|----------|
| ![Home](screenshots/home.png) | ![Search](screenshots/search.png) | ![Forecast](screenshots/forecast.png) |

> Add your own screenshots to a `screenshots/` folder and update the paths above.

## ✨ Features

- **Current weather**: temperature (°C), city & country, condition, feels-like,
  humidity, wind speed, pressure, min/max temperature
- **City search** for any city worldwide, with friendly error messages
- **5-day forecast** with daily min/max temperature, condition and icons
- **Robust error handling**: invalid city, bad API key, rate limits, timeouts,
  no internet, malformed responses
- **Loading indicators**, pull-to-refresh, animated gradient background that
  changes with the weather and time of day
- **Material Design 3**, responsive layout, reusable widgets
- Unit tests for JSON parsing, forecast grouping and the service layer

## 🛠 Tech Stack

- Flutter & Dart
- OpenWeatherMap REST API (Current Weather + 5 Day / 3 Hour Forecast)
- `http` package, JSON parsing into Dart model classes
- Material Design 3

## 📁 Project Structure

```
lib/
├── main.dart                     # App entry point + theme
├── config/
│   ├── api_config.dart           # YOUR API KEY (git-ignored)
│   └── api_config.example.dart   # Template (committed)
├── models/
│   ├── weather_model.dart        # Current weather
│   └── forecast_model.dart       # Daily forecast (groups 3-hour slots)
├── services/
│   └── weather_service.dart      # HTTP calls + error handling
├── screens/
│   └── home_screen.dart          # State management + layout
├── widgets/
│   ├── current_weather_card.dart
│   ├── weather_details_card.dart
│   ├── forecast_card.dart
│   ├── search_bar_widget.dart
│   ├── glass_container.dart      # Shared translucent card
│   └── weather_icon.dart         # Network icon with fallback
└── utils/
    └── app_constants.dart        # Endpoints, labels, gradients
test/
└── weather_app_test.dart
```

## 🔑 API Key Setup

1. Create a free account at <https://home.openweathermap.org/users/sign_up>.
2. Open **API keys** in your profile and copy your key
   (<https://home.openweathermap.org/api_keys>).
   New keys can take up to ~2 hours to activate (until then the app shows an
   "Invalid API key" message).
3. Copy the template and add your key:

   ```bash
   cp lib/config/api_config.example.dart lib/config/api_config.dart
   ```

   ```dart
   class ApiConfig {
     ApiConfig._();
     static const String apiKey = 'PASTE_YOUR_KEY_HERE';
   }
   ```

`lib/config/api_config.dart` is listed in `.gitignore`, so it is never pushed
to GitHub. Verify with: `git check-ignore -v lib/config/api_config.dart`

> Note: any key bundled in a client app can be extracted from the built app.
> For a production release, route requests through your own backend.

## 🚀 Installation & Running

Prerequisites: [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable).

```bash
git clone https://github.com/Shakti12404425/weather-forecast-app.git
cd weather-forecast-app

# Generate platform folders (android/, ios/, web/...) if they are not present
flutter create . --project-name weather_forecast_app

flutter pub get
cp lib/config/api_config.example.dart lib/config/api_config.dart   # then add your key
flutter run
```

**Android release builds** need internet permission. Add this inside the
`<manifest>` tag of `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

(macOS: enable `com.apple.security.network.client` in the entitlements files.)

## 🧪 Testing

```bash
flutter analyze
flutter test
```

## 🔮 Future Improvements

- Device location (GPS) weather
- °C / °F toggle, saved favourite cities
- Hourly forecast and weather alerts

## 📄 License

MIT: free to use and modify.

## 👤 Author

[Shakti12404425](https://github.com/Shakti12404425)
