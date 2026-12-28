/// Represents current weather conditions for a resolved city from Open-Meteo.
class WeatherData {
  const WeatherData({
    required this.cityName,
    required this.country,
    required this.temperatureC,
    required this.feelsLikeC,
    required this.humidity,
    required this.windSpeedKmh,
    required this.weatherCode,
  });

  final String cityName;
  final String country;
  final double temperatureC;
  final double feelsLikeC;
  final int humidity;
  final double windSpeedKmh;
  final int weatherCode;

  /// Parses combined Open-Meteo Geocoding result and Forecast `current` payload.
  factory WeatherData.fromOpenMeteo({
    required Map<String, dynamic> geoJson,
    required Map<String, dynamic> forecastJson,
  }) {
    final currentRaw = forecastJson['current'];
    if (currentRaw is! Map<String, dynamic>) {
      throw const FormatException('Missing "current" weather object.');
    }

    final cityName = (geoJson['name'] as String?)?.trim();
    if (cityName == null || cityName.isEmpty) {
      throw const FormatException('Missing city name in geocoding response.');
    }

    final country =
        (geoJson['country'] as String?)?.trim() ??
        (geoJson['country_code'] as String?)?.trim() ??
        '';

    return WeatherData(
      cityName: cityName,
      country: country,
      temperatureC: _readDouble(currentRaw, 'temperature_2m'),
      feelsLikeC: _readDouble(currentRaw, 'apparent_temperature'),
      humidity: _readInt(currentRaw, 'relative_humidity_2m'),
      windSpeedKmh: _readDouble(currentRaw, 'wind_speed_10m'),
      weatherCode: _readInt(currentRaw, 'weather_code'),
    );
  }

  static double _readDouble(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is num) {
      return value.toDouble();
    }
    throw FormatException('Expected numeric "$key" in weather payload.');
  }

  static int _readInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is num) {
      return value.round();
    }
    throw FormatException('Expected integer "$key" in weather payload.');
  }
}
