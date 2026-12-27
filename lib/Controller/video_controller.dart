import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class VideoController extends GetxController {
  VideoPlayerController? videoController;

  final isInitialized = false.obs;
  final isPlaying = false.obs;
  final isMuted = true.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;

  Timer? _watchdogTimer;

  // Home re-starts the player from several places (first load, coming back from a venue, tab
  // changes). Overlapping runs used to dispose each other's controller, which threw "used after
  // being disposed" and made the catch-block load the fallback clip into the Club Pass card.
  Future<void>? _initFuture;
  bool _closed = false;

  @override
  void onInit() {
    super.onInit();
    initializePlayer();
    _startWatchdog();
  }

  void _startWatchdog() {
    _watchdogTimer?.cancel();
    _watchdogTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (videoController != null && videoController!.value.isInitialized) {
        if (isPlaying.value && !videoController!.value.isPlaying && !videoController!.value.hasError) {
          debugPrint("Watchdog forced video to play");
          final duration = videoController!.value.duration;
          final position = videoController!.value.position;
          if (duration > Duration.zero && (duration - position) <= const Duration(milliseconds: 500)) {
            videoController!.seekTo(Duration.zero);
          }
          videoController!.play();
        }
      }
    });
  }

  /// Safe to call from anywhere: if a start-up is already running, callers share it instead of
  /// starting a second one that would dispose the first one's controller.
  Future<void> initializePlayer() {
    if (_closed) return Future.value();
    return _initFuture ??= _initializePlayerImpl().whenComplete(() => _initFuture = null);
  }

  Future<void> _initializePlayerImpl() async {
    try {
      isInitialized.value = false;
      hasError.value = false;
      errorMessage.value = '';

      if (videoController != null) {
        videoController!.removeListener(_videoListener);
        await videoController!.dispose();
        videoController = null;
      }

      videoController = VideoPlayerController.asset(
        'assets/home/video1.mp4',
      );

      await videoController!.initialize();
      await videoController!.setLooping(true);
      await videoController!.setVolume(isMuted.value ? 0.0 : 1.0);
      await videoController!.play();

      videoController!.addListener(_videoListener);
      isInitialized.value = true;
      isPlaying.value = true;
    } catch (e) {
      // The page went away while we were starting: nothing to recover, and no fallback clip.
      if (_closed) return;
      debugPrint("Error initializing home video (assets/home/video1.mp4): $e");
      // Attempt fallback to another video asset if available
      try {
        if (videoController != null) {
          videoController!.removeListener(_videoListener);
          await videoController!.dispose();
          videoController = null;
        }

        videoController = VideoPlayerController.asset(
          'assets/feed/vidio1.mp4',
        );

        await videoController!.initialize();
        await videoController!.setLooping(true);
        await videoController!.setVolume(isMuted.value ? 0.0 : 1.0);
        await videoController!.play();

        videoController!.addListener(_videoListener);
        isInitialized.value = true;
        isPlaying.value = true;
      } catch (fallbackError) {
        debugPrint("Error initializing fallback home video: $fallbackError");
        hasError.value = true;
        errorMessage.value = e.toString();
        isInitialized.value = false;
      }
    }
  }

  void _videoListener() {
    if (videoController != null) {
      if (videoController!.value.hasError) {
        if (!hasError.value) {
          hasError.value = true;
          debugPrint("Video error detected in listener. Reinitializing...");
          initializePlayer();
        }
      } else if (videoController!.value.isInitialized) {
        // We DO NOT sync isPlaying.value with videoController!.value.isPlaying here.
        // isPlaying.value represents our INTENDED state. If we sync it to the actual state,
        // it will become false when the video unexpectedly stops (e.g. buffering), 
        // which defeats the watchdog timer's purpose of restarting it.
        
        // Manual loop fallback in case hardware looping fails
        final duration = videoController!.value.duration;
        final position = videoController!.value.position;
        // Adding a small buffer (e.g., 500ms) as position might not perfectly reach duration
        if (duration > Duration.zero && (duration - position) <= const Duration(milliseconds: 500)) {
          videoController!.seekTo(Duration.zero);
          if (isPlaying.value) {
            videoController!.play();
          }
        }
      }
    }
  }

  Future<void> playVideo() async {
    if (videoController != null &&
        videoController!.value.isInitialized &&
        !videoController!.value.hasError) {
      try {
        await videoController!.setLooping(true);
        await videoController!.setVolume(isMuted.value ? 0.0 : 1.0);
        if (!videoController!.value.isPlaying) {
          await videoController!.play();
        }
        isPlaying.value = true;
      } catch (e) {
        debugPrint("Error resuming home video: $e");
        await initializePlayer();
      }
    } else {
      await initializePlayer();
    }
  }

  void pauseVideo() {
    if (videoController != null && videoController!.value.isInitialized) {
      try {
        if (videoController!.value.isPlaying) {
          videoController!.pause();
        }
        isPlaying.value = false;
      } catch (e) {
        debugPrint("Error pausing home video: $e");
      }
    }
  }

  void togglePlayPause() {
    if (videoController != null && videoController!.value.isInitialized) {
      if (videoController!.value.isPlaying) {
        videoController!.pause();
        isPlaying.value = false;
      } else {
        videoController!.play();
        isPlaying.value = true;
      }
    }
  }

  void toggleMute() {
    if (videoController != null && videoController!.value.isInitialized) {
      if (isMuted.value) {
        videoController!.setVolume(1.0);
        isMuted.value = false;
      } else {
        videoController!.setVolume(0.0);
        isMuted.value = true;
      }
    }
  }

  @override
  void onClose() {
    _closed = true;
    _watchdogTimer?.cancel();
    videoController?.removeListener(_videoListener);
    videoController?.dispose();
    videoController = null;
    super.onClose();
  }
}