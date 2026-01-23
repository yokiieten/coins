import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/coin_bloc.dart';
import '../bloc/coin_event.dart';
import '../bloc/coin_state.dart';
import '../widgets/top_3_coins_widget.dart';
import '../widgets/coin_card.dart';
import '../widgets/coin_card_compact.dart';
import '../widgets/search_bar_widget.dart';

class CoinsScreen extends StatefulWidget {
  const CoinsScreen({super.key});

  @override
  State<CoinsScreen> createState() => _CoinsScreenState();
}

class _CoinsScreenState extends State<CoinsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<CoinBloc>().add(const LoadCoins());
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    
    final position = _scrollController.position;
    final maxScroll = position.maxScrollExtent;
    final currentScroll = position.pixels;
    
    // Load more when within 200 pixels of bottom
    final distanceFromBottom = maxScroll - currentScroll;

    if (distanceFromBottom < 200 && 
        !_isLoadingMore && 
        maxScroll > 0) {
      final state = context.read<CoinBloc>().state;
      if (state is CoinLoaded && 
          state.hasMore && 
          !state.isSearching) {
        setState(() {
          _isLoadingMore = true;
        });
        context.read<CoinBloc>().add(const LoadMoreCoins());
      }
    }
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      context.read<CoinBloc>().add(const ClearSearch());
    } else {
      context.read<CoinBloc>().add(SearchCoins(query));
    }
  }

  void _onSearchClear() {
    context.read<CoinBloc>().add(const ClearSearch());
  }

  Future<void> _onRefresh() async {
    context.read<CoinBloc>().add(const RefreshCoins());
  }

  Widget _buildCoinsList(CoinState state, bool isLandscape) {
    if (state is CoinLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (state is CoinError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Error: ${state.message}',
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<CoinBloc>().add(const LoadCoins());
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state is CoinLoaded) {
      return RefreshIndicator(
        onRefresh: _onRefresh,
        child: isLandscape
            ? NotificationListener<ScrollNotification>(
                onNotification: (ScrollNotification scrollInfo) {
                  if (scrollInfo is ScrollUpdateNotification) {
                    _onScroll();
                  }
                  return false;
                },
                child: GridView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 2.5,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: state.coins.length + (state.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    // Trigger load more when building near the last item
                    if (index >= state.coins.length - 3 && 
                        index < state.coins.length &&
                        state.hasMore && 
                        !_isLoadingMore &&
                        !state.isSearching) {
                      // Use Future.microtask to avoid calling during build
                      Future.microtask(() {
                        if (mounted && !_isLoadingMore) {
                          final currentState = context.read<CoinBloc>().state;
                          if (currentState is CoinLoaded && 
                              currentState.hasMore) {
                            setState(() {
                              _isLoadingMore = true;
                            });
                            context.read<CoinBloc>().add(const LoadMoreCoins());
                          }
                        }
                      });
                    }
                    
                    if (index >= state.coins.length) {
                      return state.hasMore
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : const SizedBox.shrink();
                    }
                    return CoinCardCompact(coin: state.coins[index]);
                  },
                ),
              )
            : NotificationListener<ScrollNotification>(
                onNotification: (ScrollNotification scrollInfo) {
                  if (scrollInfo is ScrollUpdateNotification) {
                    _onScroll();
                  }
                  return false;
                },
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: state.coins.length + (state.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    // Trigger load more when building near the last item
                    if (index >= state.coins.length - 2 && 
                        index < state.coins.length &&
                        state.hasMore && 
                        !_isLoadingMore &&
                        !state.isSearching) {
                      // Use Future.microtask to avoid calling during build
                      Future.microtask(() {
                        if (mounted && !_isLoadingMore) {
                          final currentState = context.read<CoinBloc>().state;
                          if (currentState is CoinLoaded && 
                              currentState.hasMore) {
                            setState(() {
                              _isLoadingMore = true;
                            });
                            context.read<CoinBloc>().add(const LoadMoreCoins());
                          }
                        }
                      });
                    }
                    
                    if (index >= state.coins.length) {
                      return state.hasMore
                          ? const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : const SizedBox.shrink();
                    }
                    return CoinCard(coin: state.coins[index]);
                  },
                ),
              ),
      );
    }

    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Coins'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocListener<CoinBloc, CoinState>(
        listener: (context, state) {
          if (state is CoinLoaded) {
            setState(() {
              _isLoadingMore = false;
            });
          }
        },
        child: BlocBuilder<CoinBloc, CoinState>(
          builder: (context, state) {
            return Column(
              children: [
                // Search Bar (fixed at top)
                SearchBarWidget(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  onClear: _onSearchClear,
                ),
                // Top 3 Coins (fixed, only show when not searching)
                if (state is CoinLoaded &&
                    !state.isSearching &&
                    state.top3Coins.isNotEmpty)
                  Top3CoinsWidget(coins: state.top3Coins),
                // Section Title (fixed)
                if (state is CoinLoaded && !state.isSearching)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Buy, sell and hold crypto',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                // Coins List (scrollable)
                Expanded(
                  child: _buildCoinsList(state, isLandscape),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
