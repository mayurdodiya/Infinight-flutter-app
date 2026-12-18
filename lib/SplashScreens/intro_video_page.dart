import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import 'get_started_screen.dart';

class IntroVideoPage extends StatefulWidget {
  const IntroVideoPage({super.key});

  @override
  State<IntroVideoPage> createState() => _IntroVideoPageState();
}

class _IntroVideoPageState extends State<IntroVideoPage> {
  late VideoPlayerController controller;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.asset('assets/intro.mp4');
    controller.initialize().then((_) async {
      await controller.setVolume(0.0);
      await controller.setLooping(true);
      await controller.play();

      if (mounted) {
        setState(() {});
      }
    }).catchError((Object error) {
      // If the video cannot be decoded on this device, don't hang on the
      // spinner forever - continue to the next screen.
      debugPrint('Intro video failed to initialize: $error');
      _skipVideo();
    });

    // Safety net: if the video never initializes, move on after a few seconds.
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted && !controller.value.isInitialized) {
        _skipVideo();
      }
    });
  }

  void _skipVideo() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Get.offAll(
      () => const GetStartedScreen(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: controller.value.isInitialized
          ? Stack(
              fit: StackFit.expand,
              children: [
                // =========================================================
                // BACKGROUND VIDEO
                // =========================================================
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: controller.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                ),

                // =========================================================
                // DARK GRADIENT OVERLAY
                // =========================================================
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.fromRGBO(0, 0, 0, 0.55),
                        Colors.transparent,
                        Color.fromRGBO(0, 0, 0, 0.20),
                        Color.fromRGBO(0, 0, 0, 0.85),
                      ],
                      stops: [0.0, 0.35, 0.60, 1.0],
                    ),
                  ),
                ),

                // =========================================================
                // TOP SECTION
                // =========================================================
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Skip Button
                          GestureDetector(
                            onTap: _skipVideo,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 17,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.30),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.20),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Skip",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: Colors.white,
                                    size: 13,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // =========================================================
                // BOTTOM CONTENT
                // =========================================================
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 35,
                  child: SafeArea(
                    top: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Small Label
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.20),
                            ),
                          ),
                          child: const Text(
                            "WELCOME",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Main Heading
                        const Text(
                          "Discover something\nextraordinary.",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            height: 1.08,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.8,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Description
                        Text(
                          "Welcome to the inner circle, here's the\nluxury money can buy.",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 15,
                            height: 1.5,
                            fontWeight: FontWeight.w400,
                          ),
                        ),

                        // Swipe / Continue Hint
                      ],
                    ),
                  ),
                ),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
    );
  }
}
