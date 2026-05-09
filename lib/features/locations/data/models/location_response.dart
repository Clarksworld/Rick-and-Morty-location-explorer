import 'package:rick_and_morty_location_explorer/features/locations/data/models/location_model.dart';

class LocationResponse {
  final Info info;
  final List<LocationModel> results;
  final bool isCache;

  LocationResponse({
    required this.info,
    required this.results,
    this.isCache = false,
  });

  factory LocationResponse.fromJson(Map<String, dynamic> json, {bool isCache = false}) {
    return LocationResponse(
      info: Info.fromJson(json['info']),
      results: (json['results'] as List)
          .map((e) => LocationModel.fromJson(e))
          .toList(),
      isCache: isCache,
    );
  }
}

class Info {
  final int count;
  final int pages;
  final String? next;
  final String? prev;

  Info({required this.count, required this.pages, this.next, this.prev});

  factory Info.fromJson(Map<String, dynamic> json) {
    return Info(
      count: json['count'],
      pages: json['pages'] ?? 1,
      next: json['next'],
      prev: json['prev'],
    );
  }
}
