import 'package:rick_and_morty_location_explorer/core/providers/api_providers.dart';
import 'package:rick_and_morty_location_explorer/core/api/api_client.dart';
import 'package:rick_and_morty_location_explorer/features/locations/data/models/location_response.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocationSearchState {
  final String name;
  final String type;
  final int page;

  LocationSearchState({
    this.name = '',
    this.type = '',
    this.page = 1,
  });

  LocationSearchState copyWith({
    String? name,
    String? type,
    int? page,
  }) {
    return LocationSearchState(
      name: name ?? this.name,
      type: type ?? this.type,
      page: page ?? this.page,
    );
  }
}

final locationSearchProvider = StateProvider<LocationSearchState>((ref) => LocationSearchState());

final isOfflineProvider = StateProvider<bool>((ref) => false);

final locationsProvider = FutureProvider.autoDispose<LocationResponse>((ref) async {
  final searchState = ref.watch(locationSearchProvider);
  final repository = ref.watch(locationRepositoryProvider);
  
  try {
    final response = await repository.getLocations(
      page: searchState.page,
      name: searchState.name,
      type: searchState.type,
    );
    // If we successfully get data, we are effectively 'online' or using fresh cache.
    // However, the repo returns cached data on network error.
    // We'll update the offline status based on whether the last update worked.
    ref.read(isOfflineProvider.notifier).state = false;
    return response;
  } catch (e) {
    if (e is NoInternetException) {
      ref.read(isOfflineProvider.notifier).state = true;
    }
    rethrow;
  }
});

final lastUpdatedProvider = FutureProvider<String?>((ref) {
  return ref.watch(locationRepositoryProvider).getLastUpdated();
});
