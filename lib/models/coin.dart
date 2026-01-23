import 'package:equatable/equatable.dart';

class Coin extends Equatable {
  final String uuid;
  final String symbol;
  final String name;
  final String color;
  final String iconUrl;
  final String marketCap;
  final String price;
  final int? listedAt;
  final int? tier;
  final String change;
  final int rank;
  final List<String> sparkline;
  final AllTimeHigh? allTimeHigh;
  final String coinrankingUrl;
  final String volume24h;
  final String btcPrice;
  final List<String> contractAddresses;
  final bool isWrappedTrustless;
  final String? wrappedTo;

  const Coin({
    required this.uuid,
    required this.symbol,
    required this.name,
    required this.color,
    required this.iconUrl,
    required this.marketCap,
    required this.price,
    this.listedAt,
    this.tier,
    required this.change,
    required this.rank,
    required this.sparkline,
    this.allTimeHigh,
    required this.coinrankingUrl,
    required this.volume24h,
    required this.btcPrice,
    required this.contractAddresses,
    required this.isWrappedTrustless,
    this.wrappedTo,
  });

  factory Coin.fromJson(Map<String, dynamic> json) {
    // Helper function to safely convert to String
    String _toString(dynamic value) {
      if (value == null) return '0';
      if (value is String) return value;
      return value.toString();
    }

    // Helper function to safely convert sparkline
    List<String> _parseSparkline(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value.map((e) => _toString(e)).toList();
      }
      return [];
    }

    return Coin(
      uuid: json['uuid']?.toString() ?? '',
      symbol: json['symbol']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      color: json['color']?.toString() ?? '#000000',
      iconUrl: json['iconUrl']?.toString() ?? '',
      marketCap: _toString(json['marketCap']),
      price: _toString(json['price']),
      listedAt: json['listedAt'] is int ? json['listedAt'] : null,
      tier: json['tier'] is int ? json['tier'] : null,
      change: _toString(json['change']),
      rank: json['rank'] is int ? json['rank'] as int : 0,
      sparkline: _parseSparkline(json['sparkline']),
      allTimeHigh: json['allTimeHigh'] != null
          ? AllTimeHigh.fromJson(json['allTimeHigh'] as Map<String, dynamic>)
          : null,
      coinrankingUrl: json['coinrankingUrl']?.toString() ?? '',
      volume24h: _toString(json['24hVolume']),
      btcPrice: _toString(json['btcPrice']),
      contractAddresses: json['contractAddresses'] != null
          ? (json['contractAddresses'] as List)
              .map((e) => e?.toString() ?? '')
              .toList()
          : [],
      isWrappedTrustless: json['isWrappedTrustless'] == true,
      wrappedTo: json['wrappedTo']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        uuid,
        symbol,
        name,
        color,
        iconUrl,
        marketCap,
        price,
        listedAt,
        tier,
        change,
        rank,
        sparkline,
        allTimeHigh,
        coinrankingUrl,
        volume24h,
        btcPrice,
        contractAddresses,
        isWrappedTrustless,
        wrappedTo,
      ];
}

class AllTimeHigh extends Equatable {
  final String? price;
  final int? timestamp;

  const AllTimeHigh({
    this.price,
    this.timestamp,
  });

  factory AllTimeHigh.fromJson(Map<String, dynamic> json) {
    return AllTimeHigh(
      price: json['price'],
      timestamp: json['timestamp'],
    );
  }

  @override
  List<Object?> get props => [price, timestamp];
}
