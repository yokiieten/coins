import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class CoinImage extends StatelessWidget {
  final String iconUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final Color? backgroundColor;

  const CoinImage({
    super.key,
    required this.iconUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.backgroundColor,
  });

  bool _isSvg(String url) {
    return url.toLowerCase().endsWith('.svg');
  }

  @override
  Widget build(BuildContext context) {
    if (iconUrl.isEmpty) {
      return SizedBox(
        width: width,
        height: height,
        child: errorWidget ?? const SizedBox.shrink(),
      );
    }

    if (_isSvg(iconUrl)) {
      // Handle SVG images with caching using flutter_cache_manager
      return FutureBuilder<File>(
        future: DefaultCacheManager().getSingleFile(iconUrl),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return SizedBox(
              width: width,
              height: height,
              child: placeholder ?? const Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return SizedBox(
              width: width,
              height: height,
              child: errorWidget ?? const SizedBox.shrink(),
            );
          }

          return SizedBox(
            width: width,
            height: height,
            child: SvgPicture.file(
              snapshot.data!,
              fit: fit,
              placeholderBuilder: (context) => SizedBox(
                width: width,
                height: height,
                child: placeholder ?? const Center(child: CircularProgressIndicator()),
              ),
            ),
          );
        },
      );
    } else {
      // Handle regular images (PNG, JPG, etc.) using CachedNetworkImage
      return CachedNetworkImage(
        imageUrl: iconUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => SizedBox(
          width: width,
          height: height,
          child: placeholder ?? const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => SizedBox(
          width: width,
          height: height,
          child: errorWidget ?? const SizedBox.shrink(),
        ),
        cacheManager: DefaultCacheManager(),
      );
    }
  }
}
