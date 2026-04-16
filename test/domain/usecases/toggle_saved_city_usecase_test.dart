import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weatherapp/domain/repositories/settings_repository.dart';
import 'package:weatherapp/domain/usecases/toggle_saved_city_usecase.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late _MockSettingsRepository repository;
  late ToggleSavedCityUseCase useCase;

  setUp(() {
    repository = _MockSettingsRepository();
    useCase = ToggleSavedCityUseCase(repository);
  });

  test('returns updated saved cities from repository', () async {
    when(
      () => repository.toggleSavedCity('London'),
    ).thenAnswer((_) async => <String>['London']);

    final List<String> result = await useCase('London');

    expect(result, <String>['London']);
    verify(() => repository.toggleSavedCity('London')).called(1);
  });
}
