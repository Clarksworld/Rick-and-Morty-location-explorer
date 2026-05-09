import 'package:rick_and_morty_location_explorer/core/providers/api_providers.dart';
import 'package:rick_and_morty_location_explorer/features/locations/data/models/location_model.dart';
import 'package:rick_and_morty_location_explorer/features/locations/data/models/location_response.dart';
import 'package:rick_and_morty_location_explorer/features/locations/data/repositories/location_repository.dart';
import 'package:rick_and_morty_location_explorer/features/locations/presentation/providers/location_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLocationRepository extends Mock implements LocationRepository {}

void main() {
  late MockLocationRepository mockRepository;

  setUp(() {
    mockRepository = MockLocationRepository();
  });

  test('locationsProvider should return data from repository', () async {
    final mockResponse = LocationResponse(
      info: Info(count: 1, pages: 1),
      results: [
        LocationModel(
          id: 1,
          name: 'Earth',
          type: 'Planet',
          dimension: 'C-137',
          residents: [],
          url: '',
          created: '',
        )
      ],
    );

    when(() => mockRepository.getLocations(page: 1, name: '', type: ''))
        .thenAnswer((_) async => mockResponse);

    final container = ProviderContainer(
      overrides: [
        locationRepositoryProvider.overrideWithValue(mockRepository),
      ],
    );

    final result = await container.read(locationsProvider.future);

    expect(result, mockResponse);
    verify(() => mockRepository.getLocations(page: 1, name: '', type: '')).called(1);
  });
}
