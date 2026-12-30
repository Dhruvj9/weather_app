class WeatherModel {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int weatherCode;
  final bool isDay;
  final DateTime updatedAt;

  const WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
    required this.isDay,
    required this.updatedAt,
  });

  String get conditionLabel {
    if (weatherCode == 0) return 'Clear Sky';
    if (weatherCode == 1 || weatherCode == 2) return 'Partly Cloudy';
    if (weatherCode == 3) return 'Overcast';
    if (weatherCode == 45 || weatherCode == 48) return 'Foggy';
    if (weatherCode >= 51 && weatherCode <= 57) return 'Drizzle';
    if (weatherCode >= 61 && weatherCode <= 67) return 'Rain';
    if (weatherCode >= 71 && weatherCode <= 77) return 'Snow';
    if (weatherCode >= 80 && weatherCode <= 82) return 'Rain Showers';
    if (weatherCode >= 95) return 'Thunderstorm';
    return 'Unknown';
  }

  Map<String, dynamic> toJson() => {
    'cityName': cityName,
    'country': country,
    'temperature': temperature,
    'feelsLike': feelsLike,
    'humidity': humidity,
    'windSpeed': windSpeed,
    'weatherCode': weatherCode,
    'isDay': isDay,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory WeatherModel.fromJson(Map<String, dynamic> json) => WeatherModel(
    cityName: json['cityName'] as String,
    country: json['country'] as String? ?? '',
    temperature: (json['temperature'] as num).toDouble(),
    feelsLike: (json['feelsLike'] as num).toDouble(),
    humidity: (json['humidity'] as num).toInt(),
    windSpeed: (json['windSpeed'] as num).toDouble(),
    weatherCode: (json['weatherCode'] as num).toInt(),
    isDay: json['isDay'] as bool? ?? true,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}