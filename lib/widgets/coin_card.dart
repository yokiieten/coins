import 'package:flutter/material.dart';
import '../models/coin.dart';
import '../screens/coin_detail_screen.dart';
import 'coin_image.dart';

class CoinCard extends StatelessWidget {
  final Coin coin;

  const CoinCard({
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

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => CoinDetailBottomSheet(coinUuid: coin.uuid),
        ).then((_) {
          // Re-check scroll position after bottom sheet closes
          // This helps trigger load more if user was near bottom
          Future.delayed(const Duration(milliseconds: 100), () {
            // The scroll check will happen in didChangeDependencies
          });
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        // Vertical spacing only; horizontal spacing handled by parent padding
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // Item background color from design
          color: const Color(0xFFFBDAF7),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              // Drop shadow: black @ 10%, X:0, Y:2, Blur:2, Spread:0
              color: Colors.black.withOpacity(0.1),
              offset: const Offset(0, 2),
              blurRadius: 2,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getColorFromHex(coin.color).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: coin.iconUrl.isNotEmpty
                ? ClipOval(
                    child: CoinImage(
                      iconUrl: coin.iconUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      placeholder: Center(
                        child: Text(
                          coin.symbol.substring(0, 1),
                          style: TextStyle(
                            color: _getColorFromHex(coin.color),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      errorWidget: Center(
                        child: Text(
                          coin.symbol.substring(0, 1),
                          style: TextStyle(
                            color: _getColorFromHex(coin.color),
                            fontWeight: FontWeight.bold,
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
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          // Name and Symbol
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coin.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  coin.symbol,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          // Price and Change
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$$formattedPrice',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 14,
                    color: changeColor,
                  ),
                  Text(
                    changeValue.toStringAsFixed(2),
                    style: TextStyle(
                      fontSize: 14,
                      color: changeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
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
}
