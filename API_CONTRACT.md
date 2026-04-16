# Smart Weather API Contract

This document is the single-page API contract for the Smart Weather app.
It uses OpenWeather free-plan-safe endpoints only.

## Base

- Host: `https://api.openweathermap.org`
- Auth: `appid={API_KEY}` query parameter
- Units used by app: `metric` (UI can display Celsius/Fahrenheit)
- App log tag: `SWX_WEATHER_TRACE`

## Request Flow

1. Geocode user city name into coordinates.
2. Fetch current weather by coordinates.
3. Fetch 5-day/3-hour forecast by coordinates.
4. Aggregate forecast entries into daily min/max rows (first 5 days).

## Endpoints

### 1) Geocoding (City -> Coordinates)

- Method: `GET`
- Path: `/geo/1.0/direct`
- Required params: `q`, `limit`, `appid`
- Sample:
  - `https://api.openweathermap.org/geo/1.0/direct?q=London&limit=1&appid={API_KEY}`
- Success shape:
  - Array of cities. App uses first item fields:
    - `name`
    - `lat`
    - `lon`

### 2) Current Weather

- Method: `GET`
- Path: `/data/2.5/weather`
- Required params: `lat`, `lon`, `units`, `appid`
- Sample:
  - `https://api.openweathermap.org/data/2.5/weather?lat=51.5073&lon=-0.1276&units=metric&appid={API_KEY}`
- Success shape (used fields):
  - `name`
  - `weather[0].main`
  - `weather[0].description`
  - `weather[0].icon`
  - `main.temp`
  - `main.humidity`
  - `wind.speed`

### 3) Forecast 5-Day (3-Hour)

- Method: `GET`
- Path: `/data/2.5/forecast`
- Required params: `lat`, `lon`, `units`, `appid`
- Sample:
  - `https://api.openweathermap.org/data/2.5/forecast?lat=51.5073&lon=-0.1276&units=metric&appid={API_KEY}`
- Success shape (used fields):
  - `city.timezone`
  - `list[].dt`
  - `list[].main.temp_min`
  - `list[].main.temp_max`
  - `list[].weather[0].icon`

## Aggregation Rules (Forecast -> Daily Cards)

- Group forecast entries by local date using `city.timezone`.
- For each day:
  - `minTempC` = minimum of `temp_min`
  - `maxTempC` = maximum of `temp_max`
  - icon = entry closest to 12:00 local time
- Keep first 5 date groups for UI.

## Error Mapping

- Geocode result empty -> `CityNotFoundException`
- Network failure (`SocketException`) -> `NoInternetException`
- Any non-200 response -> user-friendly error with status code/message

## Code Mapping

- Service: `lib/services/weather_service.dart`
- Models and parsing:
  - `WeatherData.fromCurrentApi(...)`
  - `DailyForecast.fromFiveDayForecastApi(...)`
- UI entry point: `lib/main.dart`

## Logging Contract

Each fetch prints API overview and request lifecycle under:

- Tag: `SWX_WEATHER_TRACE`

Logged sections include:

- API overview (base, endpoints, params, samples)
- Geocode/current/forecast request URLs
- Response status codes
- Response snippets (trimmed)

