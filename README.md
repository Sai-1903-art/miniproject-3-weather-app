# Weather App with Live API (Flutter Week 03 Minor Project)

## Project Overview
A clean, responsive Flutter weather application built with Material 3 that fetches real-time weather conditions for any city worldwide using the Open-Meteo Geocoding and Forecast APIs without requiring an API key.

## Features Implemented
- **City Search**: Search bar with search button, clear button, and keyboard submit (`TextInputAction.search`).
- **Live Weather Hero Card**: Displays resolved city & country, current temperature (°C), weather condition badge, and dynamic WMO weather icon & accent color.
- **2-Column Metrics Grid**: Reusable `MetricTile` cards showing **Feels Like**, **Humidity**, **Wind Speed (km/h)**, and **WMO Weather Code**.
- **Recent Search History**: Interactive, deduplicated `SearchHistoryBar` chips storing up to 6 recent cities for one-tap re-fetching.
- **Robust Error & Loading States**: Loading indicator, Material 3 error banner card with retry support, and user-friendly `WeatherApiException` messages for empty input, unknown cities, network failures, 10s timeouts, HTTP errors, and malformed JSON.
- **Light & Dark Theme Toggle**: Material 3 light and dark theme switching directly from the `AppBar`.

## API Used
Powered by [Open-Meteo](https://open-meteo.com/) (free, no API key required):
1. **Geocoding API**:
   `https://geocoding-api.open-meteo.com/v1/search?name={city}&count=1&language=en&format=json`
2. **Current Weather Forecast API**:
   `https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lon}&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&wind_speed_unit=kmh`

## Folder Structure
```text
lib/
├── main.dart
├── models/
│   └── weather_model.dart
├── screens/
│   └── weather_home_screen.dart
├── services/
│   └── weather_service.dart
├── utils/
│   └── weather_mapper.dart
└── widgets/
    ├── metric_tile.dart
    └── search_history_bar.dart
```

## Installation Steps
1. **Verify Flutter SDK**:
   ```bash
   flutter --version
   ```
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run static analysis & tests**:
   ```bash
   flutter analyze
   flutter test
   ```
4. **Launch the app**:
   ```bash
   flutter run
   ```

## Screenshots
> _Add screenshots of the app in Light Mode, Dark Mode, and Error/Search states below:_
>
> | Light Mode | Dark Mode | Search History & Metrics |
> | :---: | :---: | :---: |
> | _Placeholder_ | _Placeholder_ | _Placeholder_ |
