import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:login/SplashScreens/intro_video_page.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final VideoPlayerController _controller;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _controller = VideoPlayerController.asset('assets/splash_video.mp4')
      ..initialize().then((_) async {
        await _controller.setVolume(0.0);
        await _controller.setLooping(false);
        await _controller.play();

        if (mounted) setState(() {});
      });

    // Move on as soon as the logo animation finishes.
    _controller.addListener(() {
      final v = _controller.value;
      if (v.isInitialized && v.duration > Duration.zero && v.position >= v.duration) {
        _goNext();
      }
    });

    // Fallback in case the video fails to initialize / complete.
    Future.delayed(const Duration(seconds: 6), _goNext);
  }

  void _goNext() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Get.offAll(
      () => const IntroVideoPage(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _goNext,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_controller.value.isInitialized)
              FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              )
            else
              const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
