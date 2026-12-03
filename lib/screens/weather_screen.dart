import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../providers/weather_providers.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherProvider);
    final selectedCity = ref.watch(selectedCityProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Weather'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(weatherProvider),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final city in cities)
                  ChoiceChip(
                    label: Text(city.name),
                    selected: city.name == selectedCity.name,
                    onSelected: (_) => ref
                        .read(selectedCityProvider.notifier)
                        .selectCity(city),
                  ),
              ],
            ),
            Expanded(
              child: Center(
                child: weatherAsync.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stackTrace) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.wifi_off, size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      const Text(
                        'Could not load the weather.\nPlease check your internet connection.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => ref.invalidate(weatherProvider),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                    ],
                  ),
                  data: (weather) =>
                      WeatherView(city: selectedCity, weather: weather),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WeatherView extends StatelessWidget {
  final City city;
  final Weather weather;

  const WeatherView({super.key, required this.city, required this.weather});

  ({IconData icon, Color color}) _iconFor(double temp) {
    if (temp >= 30) return (icon: Icons.wb_sunny, color: Colors.orange);
    if (temp >= 18) return (icon: Icons.wb_cloudy, color: Colors.amber);
    return (icon: Icons.ac_unit, color: Colors.lightBlue);
  }

  @override
  Widget build(BuildContext context) {
    final style = _iconFor(weather.temperature);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          city.name,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        Icon(style.icon, size: 80, color: style.color),
        const SizedBox(height: 16),
        Text(
          '${weather.temperature.toStringAsFixed(1)} °C',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.air),
            const SizedBox(width: 8),
            Text(
              'Wind: ${weather.windSpeed.toStringAsFixed(1)} km/h',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
      ],
    );
  }
}
