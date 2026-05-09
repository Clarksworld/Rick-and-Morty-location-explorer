import 'package:rick_and_morty_location_explorer/core/api/api_client.dart';
import 'package:rick_and_morty_location_explorer/features/residents/data/models/resident_model.dart';

class ResidentRepository {
  final ApiClient _apiClient;

  ResidentRepository(this._apiClient);

  Future<List<ResidentModel>> getResidents(List<String> urls) async {
    // Note: The API supports multiple IDs in one request like /character/1,183
    // but here we are just fetching them individually for simplicity or following existing logic
    final futures = urls.map((url) => _apiClient.getDirect(url));
    final responses = await Future.wait(futures);
    return responses.map((data) => ResidentModel.fromJson(data)).toList();
  }
}
