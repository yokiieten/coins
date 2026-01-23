import 'dart:async';
import 'package:flutter/foundation.dart';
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
    on<AutoRefreshCoins>(_onAutoRefreshCoins);

    // Start auto-update timer (every 10 seconds)
    _startAutoUpdate();
  }

  /// Auto-update timer: refresh visible coins every 10 seconds
  /// without touching pagination or scroll state.
  void _startAutoUpdate() {
    _autoUpdateTimer?.cancel();
    _autoUpdateTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (state is CoinLoaded) {
        add(const AutoRefreshCoins());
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

      // Load initial coins - get 13 for top 3 + 10 in list
      final response = await repository.getCoins(limit: 13, offset: 0);

      final allCoins = response.data.coins;
      final top3Coins = allCoins.take(3).toList();
      final remainingCoins = allCoins.skip(3).toList(); // Take remaining after top 3

      final pagination = response.data.pagination;
      final nextCursor = pagination?.nextCursor;
      final stats = response.data.stats;
      
      // Determine hasMore:
      // 1. Use hasNextPage from pagination if available
      // 2. If pagination is null but we got full limit (13 coins), assume there's more
      // 3. Also check stats.total to see if there are more coins available
      bool hasMore = false;
      if (pagination != null) {
        hasMore = pagination.hasNextPage;
      } else {
        // No pagination object - check if we got full limit and if stats indicate more coins
        final totalCoins = stats.totalCoins;
        final loadedCoins = allCoins.length;
        // If we got exactly the limit we requested, there's likely more
        // Also check if totalCoins is greater than what we've loaded
        hasMore = (loadedCoins >= 13) || (totalCoins > loadedCoins);
      }
      
      if (kDebugMode) {
        debugPrint('✅ Initial load complete: '
            'allCoins=${allCoins.length}, '
            'remainingCoins=${remainingCoins.length}, '
            'pagination=${pagination != null ? "exists" : "null"}, '
            'hasNextPage=${pagination?.hasNextPage ?? "N/A"}, '
            'nextCursor=${nextCursor != null ? "exists" : "null"}, '
            'stats.totalCoins=${stats.totalCoins}, '
            'calculated hasMore=$hasMore');
      }
      
      emit(CoinLoaded(
        coins: remainingCoins,
        top3Coins: top3Coins,
        hasMore: hasMore,
        nextCursor: nextCursor,
        currentOffset: 13, // Total coins loaded from API
        isLoadingMore: false,
      ));
    } catch (e) {
      emit(CoinError(e.toString()));
    }
  }

  Future<void> _onLoadMoreCoins(
      LoadMoreCoins event, Emitter<CoinState> emit) async {
    if (kDebugMode) {
      debugPrint('🔄 LoadMoreCoins event triggered');
    }
    
    if (state is CoinLoaded) {
      final currentState = state as CoinLoaded;
      
      if (kDebugMode) {
        debugPrint('📊 Current state: hasMore=${currentState.hasMore}, '
            'isSearching=${currentState.isSearching}, '
            'isLoadingMore=${currentState.isLoadingMore}, '
            'coinsCount=${currentState.coins.length}, '
            'nextCursor=${currentState.nextCursor != null ? "exists" : "null"}, '
            'currentOffset=${currentState.currentOffset}');
      }
      
      // Prevent duplicate API calls - check if already loading
      if (currentState.isLoadingMore) {
        if (kDebugMode) {
          debugPrint('⏸️ Already loading more coins, ignoring duplicate request');
        }
        return;
      }
      
      if (!currentState.hasMore || 
          currentState.isSearching ||
          currentState.coins.isEmpty) {
        if (kDebugMode) {
          debugPrint('❌ Cannot load more: hasMore=${currentState.hasMore}, '
              'isSearching=${currentState.isSearching}, '
              'coinsEmpty=${currentState.coins.isEmpty}');
        }
        return;
      }

      try {
        // Set loading flag to prevent duplicate requests
        emit(currentState.copyWith(isLoadingMore: true));
        
        // Always prefer cursor-based pagination (recommended by API)
        // If cursor is not available, use offset-based pagination
        if (kDebugMode) {
          debugPrint('🚀 Loading more coins...');
        }
        
        final response = currentState.nextCursor != null && currentState.nextCursor!.isNotEmpty
            ? await repository.getCoins(
                limit: 10,
                cursor: currentState.nextCursor,
              )
            : await repository.getCoins(
                limit: 10,
                offset: currentState.currentOffset,
              );

        final newCoins = response.data.coins;
        if (kDebugMode) {
          debugPrint('✅ Loaded ${newCoins.length} new coins');
        }
        
        if (newCoins.isEmpty) {
          // No more coins to load
          if (kDebugMode) {
            debugPrint('⚠️ No more coins to load');
          }
          emit(currentState.copyWith(
            hasMore: false,
            isLoadingMore: false, // Reset loading flag
          ));
          return;
        }

        final updatedCoins = [...currentState.coins, ...newCoins];
        final pagination = response.data.pagination;
        final stats = response.data.stats;
        
        // Determine hasMore using same logic as initial load
        bool hasMore = false;
        if (pagination != null) {
          hasMore = pagination.hasNextPage;
        } else {
          // No pagination - check if we got full limit and if stats indicate more
          final totalCoins = stats.totalCoins;
          final loadedInThisBatch = newCoins.length;
          hasMore = (loadedInThisBatch >= 10) || (totalCoins > updatedCoins.length);
        }

        // Update offset: add the number of new coins loaded
        final newOffset = currentState.currentOffset + newCoins.length;

        if (kDebugMode) {
          debugPrint('✅ Updated: totalCoins=${updatedCoins.length}, '
              'newOffset=$newOffset, '
              'pagination=${pagination != null ? "exists" : "null"}, '
              'hasNextPage=${pagination?.hasNextPage ?? "N/A"}, '
              'calculated hasMore=$hasMore');
        }

        emit(currentState.copyWith(
          coins: updatedCoins,
          hasMore: hasMore,
          nextCursor: pagination?.nextCursor,
          currentOffset: newOffset,
          isLoadingMore: false, // Reset loading flag after success
        ));
      } catch (e) {
        // Reset loading flag on error
        if (state is CoinLoaded) {
          emit((state as CoinLoaded).copyWith(isLoadingMore: false));
        }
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
      // Use API search parameter
      final response = await repository.searchCoins(event.query);

      emit(CoinLoaded(
        coins: response.data.coins,
        top3Coins: const [],
        hasMore: false, // Disable pagination for search results
        nextCursor: null,
        searchQuery: event.query,
        isSearching: true,
        currentOffset: 0,
        isLoadingMore: false,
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
        return;
      }

      // Pull-to-refresh main list: update all visible coins by UUIDs
      await _refreshVisibleCoins(currentState, emit, source: 'pull-to-refresh');
    }
  }

  /// Auto refresh: same behavior as pull-to-refresh but triggered
  /// by periodic timer. Skips when in searching state.
  Future<void> _onAutoRefreshCoins(
      AutoRefreshCoins event, Emitter<CoinState> emit) async {
    if (state is! CoinLoaded) return;

    final currentState = state as CoinLoaded;
    if (currentState.isSearching) {
      // Do not auto-refresh while user is searching
      return;
    }

    await _refreshVisibleCoins(currentState, emit, source: 'auto-refresh');
  }

  /// Shared logic to refresh currently visible coins (top3 + list)
  /// using the Coinranking `uuids[]` filter, while preserving
  /// pagination state (`hasMore`, `nextCursor`, `currentOffset`).
  Future<void> _refreshVisibleCoins(
    CoinLoaded currentState,
    Emitter<CoinState> emit, {
    required String source,
  }) async {
    try {
      final allCoins = [...currentState.top3Coins, ...currentState.coins];
      if (allCoins.isEmpty) return;

      final uuids = allCoins.map((c) => c.uuid).toSet().toList();

      if (kDebugMode) {
        debugPrint('🔄 $source: refreshing ${uuids.length} coins by UUIDs');
      }

      final response = await repository.getCoinsByUuids(uuids);
      final refreshedCoins = response.data.coins;

      // Update prices/details while preserving pagination-related fields
      final updatedTop3 = _updateCoinPrices(
        currentState.top3Coins,
        refreshedCoins,
      );
      final updatedCoins = _updateCoinPrices(
        currentState.coins,
        refreshedCoins,
      );

      emit(currentState.copyWith(
        coins: updatedCoins,
        top3Coins: updatedTop3,
        // Keep hasMore, nextCursor, currentOffset, isLoadingMore as-is
      ));
    } catch (e) {
      // Fail silently to avoid disrupting user experience
      if (kDebugMode) {
        debugPrint('⚠️ $source failed: $e');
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
