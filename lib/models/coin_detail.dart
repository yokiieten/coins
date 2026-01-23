import 'package:equatable/equatable.dart';
import 'coin.dart';
import 'coin_link.dart';

class CoinDetail extends Equatable {
  final String uuid;
  final String symbol;
  final String name;
  final String description;
  final String color;
  final String iconUrl;
  final String? websiteUrl;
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
  final List<CoinLink> links;

  const CoinDetail({
    required this.uuid,
    required this.symbol,
    required this.name,
    required this.description,
    required this.color,
    required this.iconUrl,
    this.websiteUrl,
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
    required this.links,
  });

  factory CoinDetail.fromJson(Map<String, dynamic> json) {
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

    return CoinDetail(
      uuid: json['uuid']?.toString() ?? '',
      symbol: json['symbol']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      color: json['color']?.toString() ?? '#000000',
      iconUrl: json['iconUrl']?.toString() ?? '',
      websiteUrl: json['websiteUrl']?.toString(),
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
      links: json['links'] != null && json['links'] is List
          ? (json['links'] as List)
              .map((e) => e is Map<String, dynamic> 
                  ? CoinLink.fromJson(e) 
                  : null)
              .whereType<CoinLink>()
              .toList()
          : [],
    );
  }

  @override
  List<Object?> get props => [
        uuid,
        symbol,
        name,
        description,
        color,
        iconUrl,
        websiteUrl,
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
        links,
      ];
}
