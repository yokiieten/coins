import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/coin.dart';

class CoinCardCompact extends StatelessWidget {
  final Coin coin;

  const CoinCardCompact({
    super.key,
    required this.coin,
  });

  @override
  Widget build(BuildContext context) {
    final changeValue = double.tryParse(coin.change) ?? 0.0;
    final isPositive = changeValue >= 0;
    final changeColor = isPositive ? Colors.green : Colors.red;
    final price = double.tryParse(coin.price) ?? 0.0;
    final formattedPrice = price >= 1
        ? price.toStringAsFixed(2)
        : price.toStringAsFixed(6);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F5), // Light pink background
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon and Symbol
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _getColorFromHex(coin.color).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: coin.iconUrl.isNotEmpty
                    ? ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: coin.iconUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Center(
                            child: Text(
                              coin.symbol.substring(0, 1),
                              style: TextStyle(
                                color: _getColorFromHex(coin.color),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) {
                            return Center(
                              child: Text(
                                coin.symbol.substring(0, 1),
                                style: TextStyle(
                                  color: _getColorFromHex(coin.color),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    : Center(
                        child: Text(
                          coin.symbol.substring(0, 1),
                          style: TextStyle(
                            color: _getColorFromHex(coin.color),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coin.symbol,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      coin.name,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Price
          Text(
            '\$$formattedPrice',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          // Change
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                size: 12,
                color: changeColor,
              ),
              Text(
                changeValue.toStringAsFixed(2),
                style: TextStyle(
                  fontSize: 12,
                  color: changeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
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
}
