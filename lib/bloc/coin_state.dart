import 'package:equatable/equatable.dart';
import '../models/coin.dart';

abstract class CoinState extends Equatable {
  const CoinState();

  @override
  List<Object?> get props => [];
}

class CoinInitial extends CoinState {}

class CoinLoading extends CoinState {}

class CoinLoaded extends CoinState {
  final List<Coin> coins;
  final List<Coin> top3Coins;
  final bool hasMore;
  final String? nextCursor;
  final String? searchQuery;
  final bool isSearching;
  final int currentOffset;
  final bool isLoadingMore;

  const CoinLoaded({
    required this.coins,
    required this.top3Coins,
    this.hasMore = false,
    this.nextCursor,
    this.searchQuery,
    this.isSearching = false,
    this.currentOffset = 0,
    this.isLoadingMore = false,
  });

  CoinLoaded copyWith({
    List<Coin>? coins,
    List<Coin>? top3Coins,
    bool? hasMore,
    String? nextCursor,
    String? searchQuery,
    bool? isSearching,
    int? currentOffset,
    bool? isLoadingMore,
  }) {
    return CoinLoaded(
      coins: coins ?? this.coins,
      top3Coins: top3Coins ?? this.top3Coins,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: nextCursor ?? this.nextCursor,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearching: isSearching ?? this.isSearching,
      currentOffset: currentOffset ?? this.currentOffset,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
        coins,
        top3Coins,
        hasMore,
        nextCursor,
        searchQuery,
        isSearching,
        currentOffset,
        isLoadingMore,
      ];
}

class CoinError extends CoinState {
  final String message;

  const CoinError(this.message);

  @override
  List<Object?> get props => [message];
}
