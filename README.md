# Smart Weather (Flutter)

Smart Weather is a Flutter app that shows:
- current weather by city
- 5-day forecast cards
- weekly temperature trend chart
- saved cities
- settings for unit and theme

## Setup

1. Install Flutter (stable channel).
2. Add your OpenWeather API key in:
   - `lib/core/constants/api_constants.dart`
   - `ApiConstants.apiKey`
3. Install packages:
   - `flutter pub get`
4. Run app:
   - `flutter run`

## Architecture

The project uses **Clean Architecture + MVVM + SOLID**.

High-level layers:
- `lib/core` - shared constants and DI setup
- `lib/data` - data sources, mappers, repository implementations
- `lib/domain` - entities, repository contracts, use cases
- `lib/presentation` - feature-based screens, view models, widgets

Feature-first presentation structure:
- `lib/presentation/screen/home/`
- `lib/presentation/screen/saved_cities/`
- `lib/presentation/screen/settings/`
- `lib/presentation/screen/about/`

Each feature has:
- `<feature>_screen.dart`
- `<feature>_view_model.dart`
- `widgets/` for UI components

## Dependency Injection

DI uses `get_it`.

- Service locator file: `lib/core/di/service_locator.dart`
- Entry flow:
  - `lib/main.dart` -> `bootstrapApp()`
  - `lib/presentation/main.dart` initializes app using registered dependencies

## Testing

Run all tests:
- `flutter test`

Current coverage includes:
- use-case unit tests
- repository unit tests
- basic widget test

Relevant test folders:
- `test/domain/usecases/`
- `test/data/repositories/`

## CI Quality Gates

GitHub Actions workflow:
- `.github/workflows/ci.yml`

Checks on push/PR:
- `dart format --set-exit-if-changed .`
- `flutter analyze`
- `flutter test`

## Useful Commands

- Format: `dart format lib test`
- Analyze: `flutter analyze`
- Test: `flutter test`
