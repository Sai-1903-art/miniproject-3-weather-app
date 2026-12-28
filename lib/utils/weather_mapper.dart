import 'package:material_ui/material_ui.dart';

/// Visual presentation metadata for a WMO weather condition code.
class WeatherVisualInfo {
  const WeatherVisualInfo({
    required this.label,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final IconData icon;
  final Color accentColor;
}

/// Maps Open-Meteo WMO weather interpretation codes to label, icon, and accent color.
WeatherVisualInfo mapWeatherCode(int code) {
  switch (code) {
    case 0:
      return const WeatherVisualInfo(
        label: 'Clear Sky',
        icon: Icons.wb_sunny_rounded,
        accentColor: Colors.amber,
      );
    case 1:
      return const WeatherVisualInfo(
        label: 'Mainly Clear',
        icon: Icons.wb_sunny_outlined,
        accentColor: Colors.orangeAccent,
      );
    case 2:
      return const WeatherVisualInfo(
        label: 'Partly Cloudy',
        icon: Icons.cloud_queue_rounded,
        accentColor: Colors.lightBlue,
      );
    case 3:
      return const WeatherVisualInfo(
        label: 'Overcast',
        icon: Icons.cloud_rounded,
        accentColor: Colors.blueGrey,
      );
    case 45:
    case 48:
      return const WeatherVisualInfo(
        label: 'Foggy',
        icon: Icons.foggy,
        accentColor: Colors.grey,
      );
    case 51:
    case 53:
    case 55:
      return const WeatherVisualInfo(
        label: 'Drizzle',
        icon: Icons.grain_rounded,
        accentColor: Colors.lightBlueAccent,
      );
    case 56:
    case 57:
      return const WeatherVisualInfo(
        label: 'Freezing Drizzle',
        icon: Icons.ac_unit_rounded,
        accentColor: Colors.cyan,
      );
    case 61:
    case 63:
    case 65:
      return const WeatherVisualInfo(
        label: 'Rain',
        icon: Icons.water_drop_rounded,
        accentColor: Colors.blue,
      );
    case 66:
    case 67:
      return const WeatherVisualInfo(
        label: 'Freezing Rain',
        icon: Icons.ac_unit_rounded,
        accentColor: Colors.cyanAccent,
      );
    case 71:
    case 73:
    case 75:
    case 77:
      return const WeatherVisualInfo(
        label: 'Snowfall',
        icon: Icons.ac_unit_rounded,
        accentColor: Colors.lightBlue,
      );
    case 80:
    case 81:
    case 82:
      return const WeatherVisualInfo(
        label: 'Rain Showers',
        icon: Icons.umbrella_rounded,
        accentColor: Colors.indigo,
      );
    case 85:
    case 86:
      return const WeatherVisualInfo(
        label: 'Snow Showers',
        icon: Icons.cloudy_snowing,
        accentColor: Colors.cyan,
      );
    case 95:
      return const WeatherVisualInfo(
        label: 'Thunderstorm',
        icon: Icons.thunderstorm_rounded,
        accentColor: Colors.deepPurple,
      );
    case 96:
    case 99:
      return const WeatherVisualInfo(
        label: 'Thunderstorm with Hail',
        icon: Icons.thunderstorm_rounded,
        accentColor: Colors.deepPurpleAccent,
      );
    default:
      return const WeatherVisualInfo(
        label: 'Unknown Conditions',
        icon: Icons.help_outline_rounded,
        accentColor: Colors.teal,
      );
  }
}
