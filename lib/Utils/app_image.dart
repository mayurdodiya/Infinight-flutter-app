import 'package:flutter/material.dart';

import '../Services/api_config.dart';

/// True for backend/remote media (http/https); false for bundled `assets/...` paths.
bool isRemoteMedia(String? src) => src != null && (src.startsWith('http://') || src.startsWith('https://'));

final RegExp _unreachableHost = RegExp(
  r'^https?://(localhost|127\.0\.0\.1|0\.0\.0\.0|10\.\d+\.\d+\.\d+|192\.168\.\d+\.\d+|172\.(1[6-9]|2\d|3[01])\.\d+\.\d+)(:\d+)?(/(?:uploads|media)/.*)$',
  caseSensitive: false,
);

/// Repairs media links that were saved with a host no phone can reach
/// (e.g. `https://localhost:3005/media/x.jpg` stored while the API was used through a
/// tunnel). The file path is the same on every server, so re-point it at the API
/// this app is actually talking to.
String fixMediaUrl(String src) {
  final m = _unreachableHost.firstMatch(src);
  if (m == null) return src;
  final base = ApiConfig.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
  return '$base${m.group(5)}';
}

/// Works for both bundled assets and backend URLs, so existing screens keep their
/// look: `DecorationImage(image: appImageProvider(src))`.
ImageProvider appImageProvider(String? src) {
  if (src == null || src.isEmpty) return const AssetImage('assets/bg2.jpeg');
  return isRemoteMedia(src) ? NetworkImage(fixMediaUrl(src)) as ImageProvider : AssetImage(src);
}

/// Drop-in replacement for `Image.asset(...)` that also accepts network URLs.
class AppImage extends StatelessWidget {
  final String? src;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;

  const AppImage(this.src, {super.key, this.fit = BoxFit.cover, this.width, this.height, this.alignment = Alignment.center});

  @override
  Widget build(BuildContext context) {
    final s = src;
    final fallback = Container(
      width: width,
      height: height,
      color: Colors.white.withOpacity(0.06),
      alignment: Alignment.center,
      child: const Icon(Icons.image_not_supported_outlined, color: Colors.white24),
    );
    if (s == null || s.isEmpty) return fallback;
    if (isRemoteMedia(s)) {
      return Image.network(
        fixMediaUrl(s),
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => fallback,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Container(width: width, height: height, color: Colors.white.withOpacity(0.05)),
      );
    }
    return Image.asset(s, fit: fit, width: width, height: height, alignment: alignment, errorBuilder: (_, __, ___) => fallback);
  }
}
