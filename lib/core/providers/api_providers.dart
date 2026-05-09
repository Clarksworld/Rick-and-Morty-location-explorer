import 'package:rick_and_morty_location_explorer/core/api/api_client.dart';
import 'package:rick_and_morty_location_explorer/features/locations/data/repositories/location_repository.dart';
import 'package:rick_and_morty_location_explorer/features/residents/data/repositories/resident_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final locationRepositoryProvider = Provider<LocationRepository>((ref) => LocationRepository(ref.watch(apiClientProvider)));

final residentRepositoryProvider = Provider<ResidentRepository>((ref) => ResidentRepository(ref.watch(apiClientProvider)));
