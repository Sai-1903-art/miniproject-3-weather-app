import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:weather_app/main.dart';
import 'package:weather_app/screens/weather_home_screen.dart';
import 'package:weather_app/services/weather_service.dart';
import 'package:weather_app/utils/weather_mapper.dart';

void main() {
  group('WeatherData & WeatherService', () {
    test('parses valid Open-Meteo geocoding and forecast JSON', () async {
      final client = MockClient((request) async {
        if (request.url.host == 'geocoding-api.open-meteo.com') {
          return http.Response(
            jsonEncode({
              'results': [
                {
                  'name': 'London',
                  'country': 'United Kingdom',
                  'latitude': 51.5085,
                  'longitude': -0.1257,
                },
              ],
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'current': {
              'temperature_2m': 14.5,
              'apparent_temperature': 13.0,
              'relative_humidity_2m': 72,
              'wind_speed_10m': 18.2,
              'weather_code': 2,
            },
          }),
          200,
        );
      });

      final service = WeatherService(client: client);
      final data = await service.fetchWeatherForCity('London');

      expect(data.cityName, 'London');
      expect(data.country, 'United Kingdom');
      expect(data.temperatureC, 14.5);
      expect(data.feelsLikeC, 13.0);
      expect(data.humidity, 72);
      expect(data.windSpeedKmh, 18.2);
      expect(data.weatherCode, 2);
    });

    test('throws WeatherApiException on empty input', () async {
      final service = WeatherService(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      expect(
        () => service.fetchWeatherForCity('   '),
        throwsA(isA<WeatherApiException>()),
      );
    });

    test('throws WeatherApiException on unknown city', () async {
      final service = WeatherService(
        client: MockClient((_) async => http.Response('{"results": []}', 200)),
      );

      expect(
        () => service.fetchWeatherForCity('XyzUnknownCity'),
        throwsA(isA<WeatherApiException>()),
      );
    });

    test('throws WeatherApiException on malformed JSON', () async {
      final service = WeatherService(
        client: MockClient((_) async => http.Response('{not-json', 200)),
      );

      expect(
        () => service.fetchWeatherForCity('Tokyo'),
        throwsA(isA<WeatherApiException>()),
      );
    });

    test('throws WeatherApiException on timeout', () async {
      final service = WeatherService(
        client: MockClient((_) async {
          throw TimeoutException('Timed out');
        }),
      );

      expect(
        () => service.fetchWeatherForCity('Paris'),
        throwsA(isA<WeatherApiException>()),
      );
    });
  });

  test('mapWeatherCode returns expected condition metadata', () {
    final clear = mapWeatherCode(0);
    expect(clear.label, 'Clear Sky');
    expect(clear.icon, Icons.wb_sunny_rounded);

    final storm = mapWeatherCode(95);
    expect(storm.label, 'Thunderstorm');
    expect(storm.icon, Icons.thunderstorm_rounded);

    final unknown = mapWeatherCode(999);
    expect(unknown.label, 'Unknown Conditions');
  });

  testWidgets('WeatherApp toggles light and dark themes', (tester) async {
    await tester.pumpWidget(const WeatherApp());

    expect(find.text('Weather Live'), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
  });

  testWidgets('WeatherHomeScreen displays metrics and deduplicates history', (
    tester,
  ) async {
    var callCount = 0;
    final client = MockClient((request) async {
      callCount++;
      if (request.url.host == 'geocoding-api.open-meteo.com') {
        final name = request.url.queryParameters['name'] ?? 'City';
        return http.Response(
          jsonEncode({
            'results': [
              {
                'name': name[0].toUpperCase() + name.substring(1).toLowerCase(),
                'country': 'Japan',
                'latitude': 35.6895,
                'longitude': 139.6917,
              },
            ],
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'current': {
            'temperature_2m': 21.0,
            'apparent_temperature': 20.5,
            'relative_humidity_2m': 60,
            'wind_speed_10m': 12.0,
            'weather_code': 0,
          },
        }),
        200,
      );
    });

    final service = WeatherService(client: client);
    await tester.pumpWidget(
      MaterialApp(
        home: WeatherHomeScreen(
          isDarkMode: false,
          onToggleTheme: () {},
          weatherService: service,
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'tokyo');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Tokyo, Japan'), findsOneWidget);
    expect(find.text('21.0°C'), findsOneWidget);
    expect(find.text('Feels Like'), findsOneWidget);
    expect(find.text('Humidity'), findsOneWidget);
    expect(find.text('Wind Speed'), findsOneWidget);
    expect(find.text('Weather Code'), findsOneWidget);
    expect(find.text('WMO 0'), findsOneWidget);
    expect(find.text('Tokyo'), findsOneWidget);
    expect(callCount, 2);

    // Searching same city in different case keeps only 1 chip
    await tester.enterText(find.byType(TextField), 'TOKYO');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.byType(ActionChip), findsOneWidget);
  });
}
