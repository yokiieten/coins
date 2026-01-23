import 'package:equatable/equatable.dart';
import 'coin.dart';

class CoinsResponse extends Equatable {
  final String status;
  final CoinsData data;

  const CoinsResponse({
    required this.status,
    required this.data,
  });

  factory CoinsResponse.fromJson(Map<String, dynamic> json) {
    return CoinsResponse(
      status: json['status'] ?? '',
      data: CoinsData.fromJson(json['data'] ?? {}),
    );
  }

  @override
  List<Object?> get props => [status, data];
}

class CoinsData extends Equatable {
  final Stats stats;
  final List<Coin> coins;
  final Pagination? pagination;

  const CoinsData({
    required this.stats,
    required this.coins,
    this.pagination,
  });

  factory CoinsData.fromJson(Map<String, dynamic> json) {
    final statsJson = json['stats'];
    final coinsJson = json['coins'];
    final paginationJson = json['pagination'];

    return CoinsData(
      stats: statsJson != null && statsJson is Map<String, dynamic>
          ? Stats.fromJson(statsJson)
          : Stats.fromJson({}),
      coins: coinsJson is List
          ? (coinsJson)
              .map((coin) {
                if (coin is Map<String, dynamic>) {
                  return Coin.fromJson(coin);
                }
                return null;
              })
              .whereType<Coin>()
              .toList()
          : [],
      pagination: paginationJson != null &&
              paginationJson is Map<String, dynamic>
          ? Pagination.fromJson(paginationJson)
          : null,
    );
  }

  @override
  List<Object?> get props => [stats, coins, pagination];
}

class Stats extends Equatable {
  final int total;
  final int totalCoins;
  final int totalMarkets;
  final int totalExchanges;
  final String totalMarketCap;
  final String total24hVolume;

  const Stats({
    required this.total,
    required this.totalCoins,
    required this.totalMarkets,
    required this.totalExchanges,
    required this.totalMarketCap,
    required this.total24hVolume,
  });

  factory Stats.fromJson(Map<String, dynamic> json) {
    String _toString(dynamic value) {
      if (value == null) return '0';
      if (value is String) return value;
      return value.toString();
    }

    int _toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    return Stats(
      total: _toInt(json['total']),
      totalCoins: _toInt(json['totalCoins']),
      totalMarkets: _toInt(json['totalMarkets']),
      totalExchanges: _toInt(json['totalExchanges']),
      totalMarketCap: _toString(json['totalMarketCap']),
      total24hVolume: _toString(json['total24hVolume']),
    );
  }

  @override
  List<Object?> get props => [
        total,
        totalCoins,
        totalMarkets,
        totalExchanges,
        totalMarketCap,
        total24hVolume,
      ];
}

class Pagination extends Equatable {
  final int limit;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final String? nextCursor;
  final String? previousCursor;

  const Pagination({
    required this.limit,
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.nextCursor,
    this.previousCursor,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    int _toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    bool _toBool(dynamic value) {
      if (value == null) return false;
      if (value is bool) return value;
      return value.toString().toLowerCase() == 'true';
    }

    return Pagination(
      limit: _toInt(json['limit']),
      hasNextPage: _toBool(json['hasNextPage']),
      hasPreviousPage: _toBool(json['hasPreviousPage']),
      nextCursor: json['nextCursor']?.toString(),
      previousCursor: json['previousCursor']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        limit,
        hasNextPage,
        hasPreviousPage,
        nextCursor,
        previousCursor,
      ];
}
