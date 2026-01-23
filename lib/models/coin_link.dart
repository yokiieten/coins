import 'package:equatable/equatable.dart';

class CoinLink extends Equatable {
  final String name;
  final String url;
  final String type;

  const CoinLink({
    required this.name,
    required this.url,
    required this.type,
  });

  factory CoinLink.fromJson(Map<String, dynamic> json) {
    return CoinLink(
      name: json['name']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
    );
  }

  @override
  List<Object?> get props => [name, url, type];
}
