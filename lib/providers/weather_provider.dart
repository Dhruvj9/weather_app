import 'package:flutter/foundation.dart';
import '../models/weather_model.dart';
import '../services/weather_cache_service.dart';
import '../services/weather_service.dart';

enum WeatherStatus { initial, loading, refreshing, success, error }

class WeatherProvider extends ChangeNotifier {
  final WeatherService _service;
  final WeatherCacheService _cache;

  WeatherProvider({
    WeatherService? service,
    WeatherCacheService? cache,
  })  : _service = service ?? WeatherService(),
        _cache = cache ?? WeatherCacheService();

  WeatherModel? _weather;
  WeatherStatus _status = WeatherStatus.initial;
  String? _errorMessage;
  String _lastCity = 'Ahmedabad';
  bool _isShowingCached = false;

  WeatherModel? get weather => _weather;
  WeatherStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get lastCity => _lastCity;
  bool get isShowingCached => _isShowingCached;
  bool get isLoading => _status == WeatherStatus.loading;
  bool get isRefreshing => _status == WeatherStatus.refreshing;

  /// Loads cached weather immediately if available, then tries a live fetch.
  Future<void> initialize() async {
    final cached = await _cache.loadLast();
    if (cached != null) {
      _weather = cached;
      _lastCity = cached.cityName;
      _isShowingCached = true;
      _status = WeatherStatus.success;
      notifyListeners();
    }
    await fetchCity(_lastCity, isRefresh: cached != null);
  }

  Future<void> fetchCity(String city, {bool isRefresh = false}) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) return;

    _errorMessage = null;
    _status = (_weather != null || isRefresh)
        ? WeatherStatus.refreshing
        : WeatherStatus.loading;
    notifyListeners();

    try {
      final result = await _service.fetchWeatherByCity(trimmed);
      _weather = result;
      _lastCity = result.cityName;
      _isShowingCached = false;
      _status = WeatherStatus.success;
      await _cache.save(result);
    } on WeatherException catch (e) {
      _errorMessage = e.message;
      // Keep previous weather visible if we already have it
      _status = _weather != null ? WeatherStatus.success : WeatherStatus.error;
    } catch (_) {
      _errorMessage = 'Could not update weather. Please try again.';
      _status = _weather != null ? WeatherStatus.success : WeatherStatus.error;
    }

    notifyListeners();
  }

  Future<void> refresh() => fetchCity(_lastCity, isRefresh: true);

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}