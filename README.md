# SkyPulse Weather

A Flutter weather application built for the Anglara Digital Solutions Flutter Intern Interview Task. It fetches live weather data using the Open-Meteo API, supports manual refresh and offline caching, and uses `Provider` for state management.

## Features
- Branded splash screen with a smooth fade transition into the main weather view.
- Current weather display: temperature, feels-like temperature, humidity, wind speed, condition label, and icon.
- City search using Open-Meteo's geocoding API.
- Pull-to-refresh and a dedicated refresh button in the header.
- Offline caching of the last successful weather response using `shared_preferences`.
- Graceful error handling (no internet, timeout, invalid city, rate limit). If a refresh fails, the previous weather data stays visible with a dismissible error banner.

## Architecture & Folder Structure
```text
lib/
├── main.dart                         # App entry point & ChangeNotifierProvider setup
├── models/
│   └── weather_model.dart            # Data model & JSON serialization
├── services/
│   ├── weather_service.dart          # Open-Meteo geocoding + forecast API calls
│   └── weather_cache_service.dart    # Local caching via shared_preferences
├── providers/
│   └── weather_provider.dart         # State management (loading/refreshing/success/error)
├── screens/
│   ├── splash_screen.dart            # Animated splash screen
│   └── weather_screen.dart           # Main weather UI & pull-to-refresh
└── widgets/
    ├── search_city_bar.dart          # Reusable city search input
    └── weather_metric_tile.dart      # Reusable stat card widget