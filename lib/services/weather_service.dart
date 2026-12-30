import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherException implements Exception {
  final String message;
  const WeatherException(this.message);

  @override
  String toString() => message;
}

class WeatherService {
  static const _timeout = Duration(seconds: 10);

  Future<WeatherModel> fetchWeatherByCity(String rawCity) async {
    final city = rawCity.trim();
    if (city.isEmpty) {
      throw const WeatherException('Please enter a city name.');
    }

    try {
      // Step 1: Resolve city name to lat/lon using Open-Meteo geocoding
      final geoUri = Uri.https(
        'geocoding-api.open-meteo.com',
        '/v1/search',
        {'name': city, 'count': '1', 'language': 'en', 'format': 'json'},
      );

      final geoRes = await http.get(geoUri).timeout(_timeout);
      _checkStatus(geoRes.statusCode);

      final geoData = jsonDecode(geoRes.body) as Map<String, dynamic>;
      final results = geoData['results'] as List<dynamic>?;

      if (results == null || results.isEmpty) {
        throw WeatherException('No city found for "$city". Check the spelling.');
      }

      final place = results.first as Map<String, dynamic>;
      final lat = (place['latitude'] as num).toDouble();
      final lon = (place['longitude'] as num).toDouble();
      final resolvedName = place['name'] as String;
      final country = place['country'] as String? ?? '';

      // Step 2: Fetch current weather for those coordinates
      final weatherUri = Uri.https(
        'api.open-meteo.com',
        '/v1/forecast',
        {
          'latitude': lat.toString(),
          'longitude': lon.toString(),
          'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m',
          'timezone': 'auto',
        },
      );

      final weatherRes = await http.get(weatherUri).timeout(_timeout);
      _checkStatus(weatherRes.statusCode);

      final weatherData = jsonDecode(weatherRes.body) as Map<String, dynamic>;
      final current = weatherData['current'] as Map<String, dynamic>;

      return WeatherModel(
        cityName: resolvedName,
        country: country,
        temperature: (current['temperature_2m'] as num).toDouble(),
        feelsLike: (current['apparent_temperature'] as num).toDouble(),
        humidity: (current['relative_humidity_2m'] as num).toInt(),
        windSpeed: (current['wind_speed_10m'] as num).toDouble(),
        weatherCode: (current['weather_code'] as num).toInt(),
        isDay: (current['is_day'] as num).toInt() == 1,
        updatedAt: DateTime.now(),
      );
    } on SocketException {
      throw const WeatherException('No internet connection. Showing last saved data if available.');
    } on TimeoutException {
      throw const WeatherException('Request timed out. Please try again.');
    } on WeatherException {
      rethrow;
    } catch (_) {
      throw const WeatherException('Something went wrong while fetching weather.');
    }
  }

  void _checkStatus(int statusCode) {
    if (statusCode == 429) {
      throw const WeatherException('Too many requests right now. Wait a moment and try again.');
    }
    if (statusCode < 200 || statusCode >= 300) {
      throw WeatherException('Weather service returned an error ($statusCode).');
    }
  }
}