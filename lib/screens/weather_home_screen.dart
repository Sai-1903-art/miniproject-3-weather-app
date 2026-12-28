import 'package:material_ui/material_ui.dart';

import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/weather_mapper.dart';
import '../widgets/metric_tile.dart';
import '../widgets/search_history_bar.dart';

/// Main screen for searching cities and displaying live Open-Meteo weather data.
class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.weatherService,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final WeatherService? weatherService;

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen> {
  static const int _maxHistoryItems = 6;

  final TextEditingController _searchController = TextEditingController();
  final List<String> _searchHistory = [];

  late final WeatherService _weatherService;
  late final bool _ownsService;

  WeatherData? _weather;
  bool _isLoading = false;
  String? _errorMessage;
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    _ownsService = widget.weatherService == null;
    _weatherService = widget.weatherService ?? WeatherService();
    _searchController.addListener(_handleSearchTextChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearchTextChanged);
    _searchController.dispose();
    if (_ownsService) {
      _weatherService.dispose();
    }
    super.dispose();
  }

  void _handleSearchTextChanged() {
    setState(() {});
  }

  void _addToHistory(String city) {
    final normalized = city.trim();
    if (normalized.isEmpty) return;

    _searchHistory.removeWhere(
      (item) => item.toLowerCase() == normalized.toLowerCase(),
    );
    _searchHistory.insert(0, normalized);
    if (_searchHistory.length > _maxHistoryItems) {
      _searchHistory.removeRange(_maxHistoryItems, _searchHistory.length);
    }
  }

  Future<void> _searchWeather([String? presetCity]) async {
    final query = (presetCity ?? _searchController.text).trim();
    if (presetCity != null) {
      _searchController.text = query;
      _searchController.selection = TextSelection.fromPosition(
        TextPosition(offset: query.length),
      );
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _lastQuery = query;
    });

    try {
      final result = await _weatherService.fetchWeatherForCity(query);
      if (!mounted) return;
      setState(() {
        _weather = result;
        _addToHistory(result.cityName);
      });
    } on WeatherApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'An unexpected error occurred. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.cloud_sync_rounded),
            SizedBox(width: 10),
            Text('Weather Live'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            tooltip: widget.isDarkMode
                ? 'Switch to Light Mode'
                : 'Switch to Dark Mode',
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSearchBar(colorScheme),
                  if (_searchHistory.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    SearchHistoryBar(
                      history: _searchHistory,
                      activeCity: _weather?.cityName,
                      onSelected: (city) => _searchWeather(city),
                      onClear: () {
                        setState(() {
                          _searchHistory.clear();
                        });
                      },
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (_isLoading) _buildLoadingCard(theme, colorScheme),
                  if (!_isLoading && _errorMessage != null)
                    _buildErrorBanner(theme, colorScheme),
                  if (!_isLoading && _weather != null) ...[
                    if (_errorMessage != null) const SizedBox(height: 16),
                    _buildWeatherContent(theme, colorScheme, _weather!),
                  ],
                  if (!_isLoading && _weather == null && _errorMessage == null)
                    _buildEmptyState(theme, colorScheme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) {
              if (!_isLoading) {
                _searchWeather();
              }
            },
            decoration: InputDecoration(
              hintText: 'Search city (e.g., London, Tokyo)',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear input',
                      onPressed: () {
                        _searchController.clear();
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
              filled: true,
              fillColor: colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.45,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        FilledButton.icon(
          onPressed: _isLoading ? null : () => _searchWeather(),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
          label: const Text('Search'),
        ),
      ],
    );
  }

  Widget _buildLoadingCard(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Fetching live weather...',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      color: colorScheme.errorContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Unable to load weather',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _errorMessage!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                  if (_lastQuery.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => _searchWeather(_lastQuery),
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.onErrorContainer,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Try Again'),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Dismiss error',
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                });
              },
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: colorScheme.onErrorContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.travel_explore_rounded,
                size: 40,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Check Live Weather',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter any city above to view real-time temperature, humidity, wind speed, and conditions powered by Open-Meteo.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherContent(
    ThemeData theme,
    ColorScheme colorScheme,
    WeatherData weather,
  ) {
    final visual = mapWeatherCode(weather.weatherCode);
    final locationLabel = weather.country.isNotEmpty
        ? '${weather.cityName}, ${weather.country}'
        : weather.cityName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: visual.accentColor.withValues(alpha: 0.35),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  visual.accentColor.withValues(alpha: 0.22),
                  colorScheme.surfaceContainerHigh,
                ],
              ),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        locationLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${weather.temperatureC.toStringAsFixed(1)}°C',
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: visual.accentColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              visual.label,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: visual.accentColor.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        visual.icon,
                        size: 56,
                        color: visual.accentColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Weather Metrics',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.35,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            MetricTile(
              icon: Icons.thermostat_rounded,
              label: 'Feels Like',
              value: '${weather.feelsLikeC.toStringAsFixed(1)}°C',
              accentColor: Colors.deepOrange,
            ),
            MetricTile(
              icon: Icons.water_drop_outlined,
              label: 'Humidity',
              value: '${weather.humidity}%',
              accentColor: Colors.blue,
            ),
            MetricTile(
              icon: Icons.air_rounded,
              label: 'Wind Speed',
              value: '${weather.windSpeedKmh.toStringAsFixed(1)} km/h',
              accentColor: Colors.teal,
            ),
            MetricTile(
              icon: Icons.tag_rounded,
              label: 'Weather Code',
              value: 'WMO ${weather.weatherCode}',
              accentColor: visual.accentColor,
            ),
          ],
        ),
      ],
    );
  }
}
