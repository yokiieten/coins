import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/coin_bloc.dart';
import '../bloc/coin_event.dart';
import '../bloc/coin_state.dart';
import '../widgets/top_3_coins_widget.dart';
import '../widgets/coin_card.dart';
import '../widgets/coin_card_compact.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/coin_image.dart';
import '../models/coin.dart';
import '../screens/coin_detail_screen.dart';

class CoinsScreen extends StatefulWidget {
  const CoinsScreen({super.key});

  @override
  State<CoinsScreen> createState() => _CoinsScreenState();
}

class _CoinsScreenState extends State<CoinsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (kDebugMode) {
      debugPrint('✅ ScrollController listener added');
    }
    context.read<CoinBloc>().add(const LoadCoins());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Re-check scroll position after returning from bottom sheet
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _onScroll();
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    
    final position = _scrollController.position;
    final maxScroll = position.maxScrollExtent;
    final currentScroll = position.pixels;
    
    // Load more when within 300 pixels of bottom (increased threshold)
    final distanceFromBottom = maxScroll - currentScroll;

    // Log scroll info when near bottom
    if (kDebugMode && distanceFromBottom < 500) {
      final state = context.read<CoinBloc>().state;
      final isLoadingMore = state is CoinLoaded ? state.isLoadingMore : false;
      debugPrint('📜 Scroll: distanceFromBottom=${distanceFromBottom.toStringAsFixed(1)}, '
          'maxScroll=${maxScroll.toStringAsFixed(1)}, '
          'currentScroll=${currentScroll.toStringAsFixed(1)}, '
          'isLoadingMore=$isLoadingMore');
    }

    // Trigger load more when within 300 pixels of bottom
    if (distanceFromBottom < 300 && maxScroll > 0) {
      final state = context.read<CoinBloc>().state;
      
      if (state is CoinLoaded && 
          state.hasMore && 
          !state.isSearching &&
          !state.isLoadingMore) { // Check isLoadingMore from state instead of local flag
        if (kDebugMode) {
          debugPrint('🚀 Triggering LoadMoreCoins: '
              'coins=${state.coins.length}, '
              'hasMore=${state.hasMore}, '
              'isLoadingMore=${state.isLoadingMore}, '
              'nextCursor=${state.nextCursor != null ? "exists" : "null"}');
        }
        context.read<CoinBloc>().add(const LoadMoreCoins());
      } else if (kDebugMode && distanceFromBottom < 350) {
        debugPrint('❌ Cannot load more: '
            'state=${state.runtimeType}, '
            'hasMore=${state is CoinLoaded ? state.hasMore : "N/A"}, '
            'isSearching=${state is CoinLoaded ? state.isSearching : "N/A"}, '
            'isLoadingMore=${state is CoinLoaded ? state.isLoadingMore : "N/A"}, '
            'coinsCount=${state is CoinLoaded ? state.coins.length : "N/A"}');
      }
    }
  }

  void _onSearchChanged(String query) {
    // ยิง search ตลอดเวลาที่มีการพิมพ์ (onChanged)
    if (query.isEmpty) {
      context.read<CoinBloc>().add(const ClearSearch());
    } else {
      context.read<CoinBloc>().add(SearchCoins(query));
    }
  }

  void _onSearchSubmitted(String query) {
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

  Widget _buildContent(CoinState state, bool isLandscape) {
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
            // Error state illustration
            SizedBox(
              width: 140,
              height: 140,
              child: Image.asset(
                'assets/images/ic_delete.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Text(
                state.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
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
      if (kDebugMode) {
        debugPrint('📋 Building list: coins=${state.coins.length}, hasMore=${state.hasMore}');
      }
      
      if (isLandscape) {
        // Landscape: Single scrollable view with all content
        return RefreshIndicator(
          onRefresh: _onRefresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification notification) {
              if (notification is ScrollUpdateNotification) {
                _onScroll();
              }
              return false;
            },
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.vertical,
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // Search Bar
                  SearchBarWidget(
                    controller: _searchController,
                  onChanged: _onSearchChanged,
                    onSubmitted: _onSearchSubmitted,
                    onClear: _onSearchClear,
                  ),
                  // Divider
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFEEEEEE),
                  ),
                  // Top 3 Coins (centered, only show when not searching)
                  if (!state.isSearching && state.top3Coins.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                              children: [
                                TextSpan(text: 'Top '),
                                TextSpan(
                                  text: '3',
                                  // Landscape: purple number 3
                                  style: TextStyle(color: Color(0xFFA415E4)),
                                ),
                                TextSpan(text: ' rank crypto'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: state.top3Coins.map((coin) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  child: _buildTop3Card(coin),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (state.isSearching && state.coins.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 64,
                      ),
                      child: _buildEmptySearchState(),
                    )
                  else ...[
                    // Section Title (landscape - centered)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Buy, sell and hold crypto',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    // Grid coins list (3 items per row, vertical scroll)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          // ทำให้สัดส่วนใกล้เคียงการ์ดเดิมที่เป็นแนวนอน
                          childAspectRatio: 2.6,
                        ),
                        itemCount: state.coins.length,
                        itemBuilder: (context, index) {
                          return CoinCard(coin: state.coins[index]);
                        },
                      ),
                    ),
                    // Loading indicator at the bottom
                    if (state.hasMore)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      } else {
        // Portrait: Single scrollable view with all content
        return RefreshIndicator(
          onRefresh: _onRefresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification notification) {
              if (notification is ScrollUpdateNotification) {
                _onScroll();
              }
              return false;
            },
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // Search Bar
                  SearchBarWidget(
                    controller: _searchController,
                  onChanged: _onSearchChanged,
                    onSubmitted: _onSearchSubmitted,
                    onClear: _onSearchClear,
                  ),
                  // Divider
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFEEEEEE),
                  ),
                  // Top 3 Coins (portrait - 3 cards with center padding)
                  if (!state.isSearching && state.top3Coins.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                              children: [
                                TextSpan(text: 'Top '),
                                TextSpan(
                                  text: '3',
                                  style: TextStyle(color: Color(0xFFF44336)),
                                ),
                                TextSpan(text: ' rank crypto'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              _buildTop3Card(state.top3Coins[0]),
                              const SizedBox(width: 12), // center padding between 1st & 2nd
                              _buildTop3Card(state.top3Coins[1]),
                              const SizedBox(width: 12), // center padding between 2nd & 3rd
                              _buildTop3Card(state.top3Coins[2]),
                            ],
                          ),
                        ],
                      ),
                    ),
                  if (state.isSearching && state.coins.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 64,
                      ),
                      child: _buildEmptySearchState(),
                    )
                  else ...[
                    // Section Title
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
                    // Coins List (vertical, equal left/right padding)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.coins.length,
                        itemBuilder: (context, index) {
                          return CoinCard(coin: state.coins[index]);
                        },
                      ),
                    ),
                    // Loading indicator at the bottom
                    if (state.hasMore)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      }
    }

    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildTop3Card(Coin coin) {
    final changeValue = double.tryParse(coin.change) ?? 0.0;
    final isPositive = changeValue >= 0;

    // Responsive width: fit 3 cards in portrait, fixed width in landscape.
    // Portrait uses explicit middle padding between cards.
    final screenWidth = MediaQuery.of(context).size.width;
    final orientation = MediaQuery.of(context).orientation;
    const double horizontalPadding = 16; // from parent padding
    const double middleGap = 12; // space between cards (as in design)
    final bool isLandscape = orientation == Orientation.landscape;

    // Available width for cards in portrait = total - side paddings - 2 gaps
    final double cardWidth = isLandscape
        ? 120
        : (screenWidth - (horizontalPadding * 2) - (middleGap * 2)) / 3;

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => CoinDetailBottomSheet(coinUuid: coin.uuid),
        ).then((_) {
          // Re-check scroll position after bottom sheet closes
          Future.delayed(const Duration(milliseconds: 100), () {
            // The scroll check will happen in didChangeDependencies
          });
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: cardWidth,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFDFCFFF),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              offset: const Offset(0, 2),
              blurRadius: 2,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Coin Image - Larger and more prominent
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: _getColorFromHex(coin.color).withOpacity(0.1),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _getColorFromHex(coin.color).withOpacity(0.2),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: coin.iconUrl.isNotEmpty
                  ? ClipOval(
                      child: CoinImage(
                        iconUrl: coin.iconUrl,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        placeholder: Center(
                          child: Text(
                            coin.symbol.substring(0, 1),
                            style: TextStyle(
                              color: _getColorFromHex(coin.color),
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                        ),
                        errorWidget: Center(
                          child: Text(
                            coin.symbol.substring(0, 1),
                            style: TextStyle(
                              color: _getColorFromHex(coin.color),
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        coin.symbol.substring(0, 1),
                        style: TextStyle(
                          color: _getColorFromHex(coin.color),
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            // Symbol
            Text(
              coin.symbol,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            // Name
            Text(
              coin.name,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            // Change percentage badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isPositive 
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFF44336),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${isPositive ? '+' : ''}${changeValue.toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorFromHex(String hexColor) {
    try {
      final hex = hexColor.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (e) {
      return Colors.grey;
    }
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
      backgroundColor: Colors.white, // White background
      appBar: AppBar(
        title: const Text('Coins'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: BlocListener<CoinBloc, CoinState>(
        listener: (context, state) {
          // State is managed in the bloc, no need to update local flag
        },
        child: BlocBuilder<CoinBloc, CoinState>(
          builder: (context, state) {
            return _buildContent(state, isLandscape);
          },
        ),
      ),
    );
  }
}

Widget _buildEmptySearchState() {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      SizedBox(
        width: 180,
        height: 180,
        child: Image.asset(
          'assets/images/ic_empty.png',
          fit: BoxFit.contain,
        ),
      ),
      const SizedBox(height: 24),
      const Text(
        'Sorry',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'No result match for this keyword',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey,
        ),
      ),
    ],
  );
}
