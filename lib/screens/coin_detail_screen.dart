import 'package:flutter/material.dart';
import '../models/coin_detail.dart';
import '../models/coin_link.dart';
import '../repository/coin_repository.dart';
import '../widgets/coin_image.dart';
import 'webview_screen.dart';

class CoinDetailBottomSheet extends StatefulWidget {
  final String coinUuid;

  const CoinDetailBottomSheet({
    super.key,
    required this.coinUuid,
  });

  @override
  State<CoinDetailBottomSheet> createState() => _CoinDetailBottomSheetState();
}

class _CoinDetailBottomSheetState extends State<CoinDetailBottomSheet> {
  final CoinRepository _repository = CoinRepository();
  CoinDetail? _coinDetail;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCoinDetail();
  }

  Future<void> _loadCoinDetail() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final coinDetail = await _repository.getCoinDetail(widget.coinUuid);
      
      setState(() {
        _coinDetail = coinDetail;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String? _getWebsiteUrl() {
    final coin = _coinDetail;
    if (coin == null) return null;
    
    // First try websiteUrl
    if (coin.websiteUrl != null && coin.websiteUrl!.isNotEmpty) {
      return coin.websiteUrl;
    }
    
    // Then try to find website link from links array
    final websiteLink = coin.links.firstWhere(
      (link) => link.type == 'website',
      orElse: () => const CoinLink(name: '', url: '', type: ''),
    );
    
    if (websiteLink.url.isNotEmpty) {
      return websiteLink.url;
    }
    
    return null;
  }

  void _openWebsite() {
    final websiteUrl = _getWebsiteUrl();
    
    if (websiteUrl == null || websiteUrl.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Website URL not available')),
        );
      }
      return;
    }

    // Navigate to webview screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WebViewScreen(
          url: websiteUrl,
          title: _coinDetail?.name,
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

  String _formatMarketCap(String marketCap) {
    try {
      final value = double.parse(marketCap);
      if (value >= 1000000000000) {
        return '\$${(value / 1000000000000).toStringAsFixed(2)} trillion';
      } else if (value >= 1000000000) {
        return '\$${(value / 1000000000).toStringAsFixed(2)} billion';
      } else if (value >= 1000000) {
        return '\$${(value / 1000000).toStringAsFixed(2)} million';
      } else {
        return '\$${value.toStringAsFixed(2)}';
      }
    } catch (e) {
      return '\$$marketCap';
    }
  }

  String _formatPrice(String price) {
    try {
      final value = double.parse(price);
      return value >= 1
          ? value.toStringAsFixed(2)
          : value.toStringAsFixed(6);
    } catch (e) {
      return price;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadCoinDetail,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _coinDetail == null
                  ? const Center(child: Text('No data available'))
                  : _buildDetailContent(),
    );
  }

  Widget _buildDetailContent() {
    final coin = _coinDetail!;
    final coinColor = _getColorFromHex(coin.color);

    return Column(
      children: [
        // Drag handle
        Container(
          margin: const EdgeInsets.only(top: 12, bottom: 8),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        // Scrollable content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section: Logo, Name, Price, Market Cap
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Coin Logo
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: coinColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: coin.iconUrl.isNotEmpty
                          ? ClipOval(
                              child: CoinImage(
                                iconUrl: coin.iconUrl,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                                placeholder: Center(
                                  child: Text(
                                    coin.symbol.substring(0, 1),
                                    style: TextStyle(
                                      color: coinColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 24,
                                    ),
                                  ),
                                ),
                                errorWidget: Center(
                                  child: Text(
                                    coin.symbol.substring(0, 1),
                                    style: TextStyle(
                                      color: coinColor,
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
                                  color: coinColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 24,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: 16),
                    // Name, Symbol, Price, Market Cap
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name and Symbol - Name should be in coin color
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              children: [
                                TextSpan(
                                  text: coin.name,
                                  style: TextStyle(
                                    color: coinColor,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text: ' (${coin.symbol})',
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Price
                          Text(
                            'PRICE \$${_formatPrice(coin.price)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Market Cap
                          Text(
                            'MARKET CAP ${_formatMarketCap(coin.marketCap)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Description Section
                if (coin.description.isNotEmpty) ...[
                  Text(
                    coin.description,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          ),
        ),
        // GO TO WEBSITE Button
        if (_getWebsiteUrl() != null && _getWebsiteUrl()!.isNotEmpty)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Separator line
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: Colors.grey[300],
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _openWebsite,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF9C27B0), // Purple color
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'GO TO WEBSITE',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
