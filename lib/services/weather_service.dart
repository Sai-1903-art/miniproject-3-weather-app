import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

/// User-friendly exception raised when fetching or parsing weather data fails.
class WeatherApiException implements Exception {
  const WeatherApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Client for Open-Meteo Geocoding and Current Weather Forecast APIs.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  static const Duration requestTimeout = Duration(seconds: 10);
  static const String _geocodingHost = 'geocoding-api.open-meteo.com';
  static const String _forecastHost = 'api.open-meteo.com';

  final http.Client _client;

  /// Resolves [city] via Open-Meteo Geocoding and fetches current weather data.
  Future<WeatherData> fetchWeatherForCity(String city) async {
    final trimmedCity = city.trim();
    if (trimmedCity.isEmpty) {
      throw const WeatherApiException('Please enter a city name.');
    }

    try {
      final geoUri = Uri.https(_geocodingHost, '/v1/search', {
        'name': trimmedCity,
        'count': '1',
        'language': 'en',
        'format': 'json',
      });

      final geoJson = await _getJsonMap(geoUri);
      final results = geoJson['results'];
      if (results is! List || results.isEmpty) {
        throw WeatherApiException(
          'No city found matching "$trimmedCity". Try checking the spelling.',
        );
      }

      final firstMatch = results.first;
      if (firstMatch is! Map<String, dynamic>) {
        throw const FormatException('Invalid geocoding result entry.');
      }

      final latitude = firstMatch['latitude'];
      final longitude = firstMatch['longitude'];
      if (latitude is! num || longitude is! num) {
        throw const FormatException('Missing coordinates in geocoding result.');
      }

      final forecastUri = Uri.https(_forecastHost, '/v1/forecast', {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
        'wind_speed_unit': 'kmh',
      });

      final forecastJson = await _getJsonMap(forecastUri);
      return WeatherData.fromOpenMeteo(
        geoJson: firstMatch,
        forecastJson: forecastJson,
      );
    } on WeatherApiException {
      rethrow;
    } on TimeoutException {
      throw const WeatherApiException(
        'Request timed out after 10 seconds. Please check your connection and try again.',
      );
    } on SocketException {
      throw const WeatherApiException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException {
      throw const WeatherApiException(
        'Unable to reach the weather service. Please try again shortly.',
      );
    } on FormatException {
      throw const WeatherApiException(
        'Received malformed data from the weather service.',
      );
    } on TypeError {
      throw const WeatherApiException(
        'Received unexpected data from the weather service.',
      );
    }
  }

  Future<Map<String, dynamic>> _getJsonMap(Uri uri) async {
    final response = await _client.get(uri).timeout(requestTimeout);
    if (response.statusCode != 200) {
      throw WeatherApiException(
        'Weather service error (HTTP ${response.statusCode}). Please try again later.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object response.');
    }
    return decoded;
  }

  void dispose() {
    _client.close();
  }
}
