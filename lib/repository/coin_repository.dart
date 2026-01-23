import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/coins_response.dart';

class CoinRepository {
  static const String baseUrl = 'https://api.coinranking.com/v2';
  static const String apiKey = ''; // Add your API key here if needed

  Future<CoinsResponse> getCoins({
    int limit = 10,
    int offset = 0,
    String? search,
    String? cursor,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
      };

      // Use cursor-based pagination if cursor is provided (recommended)
      // Otherwise use offset-based pagination
      if (cursor != null && cursor.isNotEmpty) {
        queryParams['cursor'] = cursor;
      } else if (offset > 0) {
        queryParams['offset'] = offset.toString();
      }

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final uri = Uri.parse('$baseUrl/coins').replace(
        queryParameters: queryParams,
      );

      final headers = <String, String>{
        'Content-Type': 'application/json',
      };

      if (apiKey.isNotEmpty) {
        headers['x-access-token'] = apiKey;
      }

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        try {
          final jsonData = json.decode(response.body);
          if (jsonData is Map<String, dynamic>) {
            return CoinsResponse.fromJson(jsonData);
          } else {
            throw Exception('Invalid response format');
          }
        } catch (e) {
          throw Exception('Error parsing response: $e');
        }
      } else {
        throw Exception('Failed to load coins: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching coins: $e');
    }
  }

  Future<CoinsResponse> getCoinDetail(String uuid) async {
    try {
      final uri = Uri.parse('$baseUrl/coin/$uuid');

      final headers = <String, String>{
        'Content-Type': 'application/json',
      };

      if (apiKey.isNotEmpty) {
        headers['x-access-token'] = apiKey;
      }

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as Map<String, dynamic>;
        return CoinsResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load coin detail: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching coin detail: $e');
    }
  }
}
