import 'package:flutter/material.dart';

/// True for backend/remote media (http/https); false for bundled `assets/...` paths.
bool isRemoteMedia(String? src) => src != null && (src.startsWith('http://') || src.startsWith('https://'));

/// Works for both bundled assets and backend URLs, so existing screens keep their
/// look: `DecorationImage(image: appImageProvider(src))`.
ImageProvider appImageProvider(String? src) {
  if (src == null || src.isEmpty) return const AssetImage('assets/bg2.jpeg');
  return isRemoteMedia(src) ? NetworkImage(src) as ImageProvider : AssetImage(src);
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
        s,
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
