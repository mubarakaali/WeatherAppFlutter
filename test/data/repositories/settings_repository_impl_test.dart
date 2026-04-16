import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weatherapp/data/datasources/settings_local_data_source.dart';
import 'package:weatherapp/data/repositories/settings_repository_impl.dart';

class _MockSettingsLocalDataSource extends Mock
    implements SettingsLocalDataSource {}

void main() {
  late _MockSettingsLocalDataSource local;
  late SettingsRepositoryImpl repository;

  setUp(() {
    local = _MockSettingsLocalDataSource();
    repository = SettingsRepositoryImpl(local);
  });

  test('loadSettings combines local values into AppSettings', () async {
    when(() => local.getUseCelsius()).thenAnswer((_) async => false);
    when(() => local.getThemeMode()).thenAnswer((_) async => ThemeMode.dark);
    when(
      () => local.getSavedCities(),
    ).thenAnswer((_) async => <String>['Paris', 'Tokyo']);

    final result = await repository.loadSettings();

    expect(result.useCelsius, false);
    expect(result.themeMode, ThemeMode.dark);
    expect(result.savedCities, <String>['Paris', 'Tokyo']);
  });

  test('toggleSavedCity delegates to local data source', () async {
    when(
      () => local.toggleSavedCity('London'),
    ).thenAnswer((_) async => <String>['London']);

    final result = await repository.toggleSavedCity('London');

    expect(result, <String>['London']);
    verify(() => local.toggleSavedCity('London')).called(1);
  });
}
