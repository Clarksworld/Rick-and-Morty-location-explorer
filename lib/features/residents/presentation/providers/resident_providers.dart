import 'package:rick_and_morty_location_explorer/core/providers/api_providers.dart';
import 'package:rick_and_morty_location_explorer/features/residents/data/models/resident_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final residentsProvider = FutureProvider.family<List<ResidentModel>, List<String>>((ref, urls) async {
  final repository = ref.watch(residentRepositoryProvider);
  return repository.getResidents(urls);
});
