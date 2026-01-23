import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/coin.dart';
import '../repository/coin_repository.dart';
import 'coin_event.dart';
import 'coin_state.dart';

class CoinBloc extends Bloc<CoinEvent, CoinState> {
  final CoinRepository repository;
  Timer? _autoUpdateTimer;

  CoinBloc({required this.repository}) : super(CoinInitial()) {
    on<LoadCoins>(_onLoadCoins);
    on<LoadMoreCoins>(_onLoadMoreCoins);
    on<SearchCoins>(_onSearchCoins);
    on<ClearSearch>(_onClearSearch);
    on<RefreshCoins>(_onRefreshCoins);

    // Start auto-update timer
    _startAutoUpdate();
  }

  void _startAutoUpdate() {
    _autoUpdateTimer?.cancel();
    _autoUpdateTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (state is CoinLoaded) {
        add(const RefreshCoins());
      }
    });
  }

  Future<void> _onLoadCoins(LoadCoins event, Emitter<CoinState> emit) async {
    try {
      if (event.refresh) {
        emit(CoinLoading());
      } else if (state is! CoinLoaded) {
        emit(CoinLoading());
      }

      final response = await repository.getCoins(limit: 13, offset: 0);

      final allCoins = response.data.coins;
      final top3Coins = allCoins.take(3).toList();
      final remainingCoins = allCoins.skip(3).toList(); // Take remaining after top 3

      emit(CoinLoaded(
        coins: remainingCoins,
        top3Coins: top3Coins,
        hasMore: response.data.pagination?.hasNextPage ?? false,
        nextCursor: response.data.pagination?.nextCursor,
        currentOffset: allCoins.length, // Total coins loaded
      ));
    } catch (e) {
      emit(CoinError(e.toString()));
    }
  }

  Future<void> _onLoadMoreCoins(
      LoadMoreCoins event, Emitter<CoinState> emit) async {
    if (state is CoinLoaded) {
      final currentState = state as CoinLoaded;
      if (!currentState.hasMore || 
          currentState.isSearching ||
          currentState.coins.isEmpty) {
        return;
      }

      try {
        final response = currentState.nextCursor != null
            ? // Use cursor-based pagination (recommended by API)
              await repository.getCoins(
                limit: 10,
                cursor: currentState.nextCursor,
              )
            : // Fallback to offset-based pagination
              await repository.getCoins(
                limit: 10,
                offset: 3 + currentState.coins.length,
              );

        final newCoins = response.data.coins;
        if (newCoins.isEmpty) {
          // No more coins to load
          emit(currentState.copyWith(hasMore: false));
          return;
        }

        final updatedCoins = [...currentState.coins, ...newCoins];

        emit(currentState.copyWith(
          coins: updatedCoins,
          hasMore: response.data.pagination?.hasNextPage ?? false,
          nextCursor: response.data.pagination?.nextCursor,
          currentOffset: 3 + updatedCoins.length,
        ));
      } catch (e) {
        emit(CoinError(e.toString()));
      }
    }
  }

  Future<void> _onSearchCoins(
      SearchCoins event, Emitter<CoinState> emit) async {
    if (event.query.isEmpty) {
      add(const ClearSearch());
      return;
    }

    try {
      emit(CoinLoading());

      final response = await repository.getCoins(
        limit: 10,
        search: event.query,
      );

      emit(CoinLoaded(
        coins: response.data.coins,
        top3Coins: const [],
        hasMore: response.data.pagination?.hasNextPage ?? false,
        nextCursor: response.data.pagination?.nextCursor,
        searchQuery: event.query,
        isSearching: true,
      ));
    } catch (e) {
      emit(CoinError(e.toString()));
    }
  }

  Future<void> _onClearSearch(
      ClearSearch event, Emitter<CoinState> emit) async {
    add(const LoadCoins(refresh: true));
  }

  Future<void> _onRefreshCoins(
      RefreshCoins event, Emitter<CoinState> emit) async {
    if (state is CoinLoaded) {
      final currentState = state as CoinLoaded;
      if (currentState.isSearching) {
        // Refresh search results
        if (currentState.searchQuery != null) {
          add(SearchCoins(currentState.searchQuery!));
        }
      } else {
        // Refresh main list
        try {
          final response = await repository.getCoins(limit: 10, offset: 0);

          final allCoins = response.data.coins;
          final top3Coins = allCoins.take(3).toList();
          final remainingCoins = allCoins.skip(3).toList();

          // Update existing coins with new prices
          final updatedCoins = _updateCoinPrices(
            currentState.coins,
            remainingCoins,
          );
          final updatedTop3 = _updateCoinPrices(
            currentState.top3Coins,
            top3Coins,
          );

          emit(CoinLoaded(
            coins: updatedCoins,
            top3Coins: updatedTop3,
            hasMore: response.data.pagination?.hasNextPage ?? false,
            nextCursor: response.data.pagination?.nextCursor,
            currentOffset: 3 + updatedCoins.length,
          ));
        } catch (e) {
          // Silently fail on auto-refresh to avoid disrupting user experience
        }
      }
    }
  }

  List<Coin> _updateCoinPrices(List<Coin> existing, List<Coin> updated) {
    final updatedMap = {
      for (var coin in updated) coin.uuid: coin
    };

    return existing.map((coin) {
      final updatedCoin = updatedMap[coin.uuid];
      if (updatedCoin != null) {
        return updatedCoin;
      }
      return coin;
    }).toList();
  }

  @override
  Future<void> close() {
    _autoUpdateTimer?.cancel();
    return super.close();
  }
}
