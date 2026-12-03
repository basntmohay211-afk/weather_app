import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../repo/weather_repo.dart';

final dioProvider = Provider<Dio>((ref) => Dio());

final weatherRepoProvider = Provider<WeatherRepo>((ref) {
  return WeatherRepo(ref.watch(dioProvider));
});

class CityNotifier extends Notifier<City> {
  @override
  City build() => cities.first; // Cairo

  void selectCity(City city) {
    state = city;
  }
}

final selectedCityProvider =
    NotifierProvider<CityNotifier, City>(CityNotifier.new);

final weatherProvider = FutureProvider<Weather>(
  (ref) {
    final city = ref.watch(selectedCityProvider);
    final repo = ref.watch(weatherRepoProvider);
    return repo.getWeather(city.latitude, city.longitude);
  },
  // Riverpod 3 retries failed providers automatically. We turn that off so the
  // error state (and the "Try again" button) appears immediately.
  retry: (retryCount, error) => null,
);
