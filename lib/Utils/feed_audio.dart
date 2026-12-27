import 'package:flutter/material.dart';

/// One shared mute switch for all feed videos (like Instagram): unmute once and the next videos
/// play with sound too. Starts muted so opening the app never blasts sound.
class FeedAudio {
  FeedAudio._();
  static final ValueNotifier<bool> muted = ValueNotifier<bool>(true);

  /// > 0 while something that plays its own audio (the story viewer) is on top of the feed.
  /// Feed videos stay silent until it is back to 0, whatever the user's mute choice is.
  static final ValueNotifier<int> suppress = ValueNotifier<int>(0);

  /// Rebuild feed videos when either the user's choice or the suppression changes.
  static final Listenable changes = Listenable.merge([muted, suppress]);

  /// What a feed video should actually do right now.
  static bool get effectiveMuted => muted.value || suppress.value > 0;
}

/// The small round speaker button shown in the corner of a video post.
class MuteButton extends StatelessWidget {
  const MuteButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: FeedAudio.muted,
      builder: (context, muted, _) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FeedAudio.muted.value = !muted,
        child: Padding(
          padding: const EdgeInsets.all(6), // bigger tap area than the 30px circle
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: Colors.black.withOpacity(0.55), shape: BoxShape.circle),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                key: ValueKey(muted),
                color: Colors.white,
                size: 17,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
