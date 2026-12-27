import 'package:flutter/material.dart';

import 'app_image.dart';

/// Round profile picture used everywhere in the app.
///
/// - Shows the user's photo (backend URL or bundled asset) when there is one.
/// - When the user has not uploaded a photo (empty URL), or the photo fails to
///   load, shows the first letter of their name on a coloured circle
///   ("Rahul" -> "R") instead of a stock/dummy image.
///
/// Size it with either [radius] (drop-in for `CircleAvatar`) or [size].
class UserAvatar extends StatelessWidget {
  final String? src;

  /// Name used for the initial. Pass the full name or the username.
  final String? name;
  final double size;

  const UserAvatar({
    super.key,
    this.src,
    this.name,
    double? radius,
    double? size,
  }) : size = size ?? (radius != null ? radius * 2 : 40);

  static const List<List<Color>> _palette = [
    [Color(0xFFB38728), Color(0xFF6E4F12)], // gold
    [Color(0xFF8E2DE2), Color(0xFF4A00E0)], // violet
    [Color(0xFFEE2A7B), Color(0xFF8E1450)], // pink
    [Color(0xFF0095F6), Color(0xFF0A4F8F)], // blue
    [Color(0xFF11998E), Color(0xFF0B5E57)], // teal
    [Color(0xFFF2994A), Color(0xFFB4561A)], // orange
    [Color(0xFF6A82FB), Color(0xFF3A47A8)], // indigo
    [Color(0xFFD91A46), Color(0xFF7D0F28)], // crimson
  ];

  /// First letter (upper-case) of the first usable character in [name].
  static String initialOf(String? name) {
    final cleaned = (name ?? '').trim().replaceFirst(RegExp(r'^[^A-Za-z0-9\u00C0-\uFFFF]+'), '');
    if (cleaned.isEmpty) return '?';
    return String.fromCharCode(cleaned.runes.first).toUpperCase();
  }

  List<Color> get _colors {
    final key = (name ?? '').trim().toLowerCase();
    var hash = 0;
    for (final c in key.codeUnits) {
      hash = (hash * 31 + c) & 0x7fffffff;
    }
    return _palette[hash % _palette.length];
  }

  Widget _initials() {
    final colors = _colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Text(
        initialOf(name),
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.44,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = (src ?? '').trim();
    if (s.isEmpty) return _initials();

    final Widget image = isRemoteMedia(s)
        ? Image.network(
            fixMediaUrl(s),
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => _initials(),
            // Keep the initial visible until the photo has arrived.
            frameBuilder: (context, child, frame, sync) =>
                (sync || frame != null) ? child : _initials(),
          )
        : Image.asset(
            s,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _initials(),
          );

    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(child: image),
    );
  }
}
