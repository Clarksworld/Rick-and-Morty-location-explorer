import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class NoInternetException extends ApiException {
  NoInternetException() : super('No internet connection detected.');
}

class EmptyResponseException extends ApiException {
  EmptyResponseException() : super('No results found for this query.');
}

class ApiClient {
  static const String baseUrl = 'https://rickandmortyapi.com/api';

  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  /// Returns dynamic to support both Map (paginated results) and List (multiple characters) responses.
  Future<dynamic> get(String path, {Map<String, String>? queryParameters}) async {
    try {
      final uri = Uri.parse('$baseUrl$path').replace(queryParameters: queryParameters);
      return await _fetch(uri);
    } on SocketException {
      throw NoInternetException();
    } on http.ClientException {
      throw NoInternetException();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: $e');
    }
  }

  /// Fetches data directly from a URL.
  Future<dynamic> getDirect(String url) async {
    try {
      final uri = Uri.parse(url);
      return await _fetch(uri);
    } on SocketException {
      throw NoInternetException();
    } on http.ClientException {
      throw NoInternetException();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: $e');
    }
  }

  Future<dynamic> _fetch(Uri uri) async {
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 404) {
      throw EmptyResponseException();
    } else {
      throw ApiException('Server error: ${response.statusCode}');
    }
  }
}
