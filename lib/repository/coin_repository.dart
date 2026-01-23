import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/coins_response.dart';
import '../models/coin_detail.dart';

class CoinRepository {
  static const String baseUrl = 'https://api.coinranking.com/v2';
  static const String apiKey = 'coinranking83cae6eea1f55d915b0fa3a8b0ac5c157dc4b6d286368dc3';

  Future<CoinsResponse> getCoins({
    int limit = 10,
    int offset = 0,
    String? cursor,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
      };

      // Use cursor-based pagination if cursor is provided (recommended by API)
      // According to API docs: "Use only one pagination method per request"
      if (cursor != null && cursor.isNotEmpty) {
        queryParams['cursor'] = cursor;
        if (kDebugMode) {
          debugPrint('📌 Using CURSOR pagination: ${cursor.substring(0, cursor.length > 20 ? 20 : cursor.length)}...');
        }
      } else if (offset > 0) {
        queryParams['offset'] = offset.toString();
        if (kDebugMode) {
          debugPrint('📌 Using OFFSET pagination: offset=$offset, limit=$limit');
        }
      } else {
        if (kDebugMode) {
          debugPrint('📌 Initial load: limit=$limit');
        }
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

      // Log curl command for debugging
      _logCurlCommand(uri, headers);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        try {
          final jsonData = json.decode(response.body);
          if (jsonData is Map<String, dynamic>) {
            final coinsResponse = CoinsResponse.fromJson(jsonData);
            
            // Log pagination info for debugging
            if (kDebugMode) {
              final pagination = coinsResponse.data.pagination;
              debugPrint('📊 API Response: '
                  'coins=${coinsResponse.data.coins.length}, '
                  'pagination=${pagination != null ? "exists" : "null"}, '
                  'hasNextPage=${pagination?.hasNextPage ?? false}, '
                  'nextCursor=${pagination?.nextCursor != null ? "exists" : "null"}, '
                  'limit=${pagination?.limit ?? 0}');
              
              // Log raw pagination data if exists
              if (jsonData['data'] != null && 
                  jsonData['data'] is Map && 
                  (jsonData['data'] as Map)['pagination'] != null) {
                final rawPagination = (jsonData['data'] as Map)['pagination'];
                debugPrint('📋 Raw pagination: $rawPagination');
              }
            }
            
            return coinsResponse;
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

  /// Get latest data for a specific list of coin UUIDs.
  /// This uses the `uuids[]` filter from the Coinranking API:
  /// https://coinranking.com/api/documentation/coins/coins
  Future<CoinsResponse> getCoinsByUuids(List<String> uuids) async {
    if (uuids.isEmpty) {
      throw Exception('UUID list cannot be empty');
    }

    try {
      // Build query string manually to support repeated `uuids[]` keys
      final encodedUuids = uuids.map(Uri.encodeQueryComponent).toList();
      final query = encodedUuids.map((u) => 'uuids[]=$u').join('&');
      final uri = Uri.parse('$baseUrl/coins?$query');

      final headers = <String, String>{
        'Content-Type': 'application/json',
      };

      if (apiKey.isNotEmpty) {
        headers['x-access-token'] = apiKey;
      }

      _logCurlCommand(uri, headers);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        try {
          final jsonData = json.decode(response.body);
          if (jsonData is Map<String, dynamic>) {
            final coinsResponse = CoinsResponse.fromJson(jsonData);

            if (kDebugMode) {
              debugPrint('🔄 UUID refresh API Response: '
                  'requested=${uuids.length}, '
                  'returned=${coinsResponse.data.coins.length}');
            }

            return coinsResponse;
          } else {
            throw Exception('Invalid response format');
          }
        } catch (e) {
          throw Exception('Error parsing response: $e');
        }
      } else {
        throw Exception('Failed to refresh coins by UUIDs: '
            '${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching coins by UUIDs: $e');
    }
  }

  Future<CoinsResponse> searchCoins(String keyword) async {
    try {
      final queryParams = <String, String>{
        'search': keyword,
        'limit': '50', // Get more results for search
      };

      final uri = Uri.parse('$baseUrl/coins').replace(
        queryParameters: queryParams,
      );

      final headers = <String, String>{
        'Content-Type': 'application/json',
      };

      if (apiKey.isNotEmpty) {
        headers['x-access-token'] = apiKey;
      }

      // Log curl command for debugging
      _logCurlCommand(uri, headers);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        try {
          final jsonData = json.decode(response.body);
          if (jsonData is Map<String, dynamic>) {
            final coinsResponse = CoinsResponse.fromJson(jsonData);
            
            if (kDebugMode) {
              debugPrint('🔍 Search API Response: '
                  'keyword="$keyword", '
                  'coins=${coinsResponse.data.coins.length}');
            }
            
            return coinsResponse;
          } else {
            throw Exception('Invalid response format');
          }
        } catch (e) {
          throw Exception('Error parsing response: $e');
        }
      } else {
        throw Exception('Failed to search coins: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error searching coins: $e');
    }
  }

  Future<CoinDetail> getCoinDetail(String uuid) async {
    try {
      final uri = Uri.parse('$baseUrl/coin/$uuid');

      final headers = <String, String>{
        'Content-Type': 'application/json',
      };

      if (apiKey.isNotEmpty) {
        headers['x-access-token'] = apiKey;
      }

      // Log curl command for debugging
      _logCurlCommand(uri, headers);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as Map<String, dynamic>;
        if (jsonData['status'] == 'success' && 
            jsonData['data'] != null && 
            jsonData['data']['coin'] != null) {
          return CoinDetail.fromJson(jsonData['data']['coin'] as Map<String, dynamic>);
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        throw Exception('Failed to load coin detail: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching coin detail: $e');
    }
  }

  void _logCurlCommand(Uri uri, Map<String, String> headers) {
    final buffer = StringBuffer();
    buffer.writeln('\n╔═══════════════════════════════════════════════════════════╗');
    buffer.writeln('║                    CURL COMMAND                          ║');
    buffer.writeln('╚═══════════════════════════════════════════════════════════╝');
    buffer.write('curl ');
    buffer.write("'$uri'");
    
    // Add headers
    for (final entry in headers.entries) {
      // Escape single quotes in header values
      final escapedValue = entry.value.replaceAll("'", "'\\''");
      buffer.write(' \\\n  -H \'${entry.key}: $escapedValue\'');
    }
    
    buffer.writeln('\n');
    
    if (kDebugMode) {
      debugPrint(buffer.toString());
    } else {
      print(buffer.toString());
    }
  }
}
