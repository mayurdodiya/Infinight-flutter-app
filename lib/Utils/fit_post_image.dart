import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'app_image.dart';

/// Shows a user's post photo WITHOUT cropping it.
///
/// The feed shows every photo in the same box. `BoxFit.cover` chops the top and
/// bottom off portrait photos (and the sides off wide ones), so the post looks
/// "broken". Here the whole photo is shown (`BoxFit.contain`) and the leftover
/// space is filled with a blurred, darkened copy of the same photo.
///
/// Fills whatever space its parent gives it.
class FitPostImage extends StatelessWidget {
  final String? src;

  const FitPostImage(this.src, {super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: AppImage(src, fit: BoxFit.cover),
        ),
        Container(color: Colors.black.withOpacity(0.35)),
        AppImage(src, fit: BoxFit.contain),
      ],
    );
  }
}
