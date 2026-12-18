import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:login/Controller/bottom_nav_controller.dart';
import 'package:login/HomeScreens/explore_page.dart';
import 'package:login/HomeScreens/home_page.dart';
import 'package:login/HomeScreens/profile_page.dart';
import 'package:login/HomeScreens/social_page.dart';
import 'package:login/HomeScreens/subscription_page.dart';

import '../Utils/motion.dart';

class BottomScreen extends StatefulWidget {
  const BottomScreen({super.key});

  @override
  State<BottomScreen> createState() => _BottomScreenState();
}

class _BottomScreenState extends State<BottomScreen> {

  final BottomNavController navController = Get.put(BottomNavController());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage("assets/bg2.jpeg"), context);
  }
  @override
  Widget build(BuildContext context) {
    const double barHeight = 70.0;
    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            // Referencing the file exactly as requested
            image: AssetImage('assets/bg2.jpeg'),
            fit: BoxFit.cover,
            opacity: 0.9,
          ),
        ),
        child: Obx(() => AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
          child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(animation),
          child: child,
        ),
          ),
          child: KeyedSubtree(
            key: ValueKey<int>(navController.selectedIndex.value),
            child: navController.selectedIndex.value == 0
                ? const HomePage()
                : navController.selectedIndex.value == 1
                    ? const ExplorePage()
                    : navController.selectedIndex.value == 2
                        ? const SubscriptionPage()
                        : navController.selectedIndex.value == 3
                            ? const SocialPage()
                            : const ProfilePage(),
          ),
        ),),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(top: 35),
        child: TapScale(
          scaleTo: 0.9,
          onTap: () {
            navController.changeTab(2);
          },
child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xff4E4E4E),
                    Color(0xff4E4E4E),
                    Color(0xffCCCCCC),
                  ]),

              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.15),
                  blurRadius: 20,
                  spreadRadius: 8,
                ),
              ],

              border: Border.all(
                color: Colors.white.withOpacity(0.35),
                width: 1,
              ),
            ),
            child: Center(
              child: FractionallySizedBox(
                widthFactor: 0.78,
                child: Image.asset(
                  "assets/home/logo.png",
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.miniCenterDocked,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12,right: 8,left: 8),
          child: Container(
            height: barHeight,
            decoration: BoxDecoration(
              color: const Color(0xff1F1F1F).withOpacity(0.6),
              // color: Colors.transparent,
              borderRadius: BorderRadius.circular(30)
            ),
            child: ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Obx(
                  () =>  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: TapScale(
                          onTap: () {
                            navController.changeTab(0);
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: navController.selectedIndex.value == 0 ? 1.15 : 1.0,
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOut,
                                child: SvgPicture.asset(
                                  navController.selectedIndex.value == 0?"assets/home/selecthome.svg":"assets/home/unselecthome.svg",
                                  height: 20,
                                  width: 20,
                                  fit: BoxFit.cover,
                                ),
                              ),

                              const SizedBox(height: 5),

                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: navController.selectedIndex.value == 0
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.65),
                                ),
                                child: const Text("Home"),
                              ),
                            ],
                          ),
                        ),
                      ),

                      Expanded(
                        child: TapScale(
                          onTap: () {
                            navController.changeTab(1);
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: navController.selectedIndex.value == 1 ? 1.15 : 1.0,
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOut,
                                child: SvgPicture.asset(
                                  navController.selectedIndex.value == 1?"assets/home/selectexplor.svg":"assets/home/unselectexplor.svg",
                                  height: 20,
                                  width: 20,
                                  fit: BoxFit.cover,
                                ),
                              ),

                              const SizedBox(height: 5),

                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: navController.selectedIndex.value == 1
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.65),
                                ),
                                child: const Text("Venue"),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Space for center button
                      const SizedBox(width: 70),

                      Expanded(
                        child: TapScale(
                          onTap: () {
                            navController.changeTab(3);
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: navController.selectedIndex.value == 3 ? 1.15 : 1.0,
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOut,
                                child: SvgPicture.asset(
                                  navController.selectedIndex.value == 3?"assets/home/selectsocial.svg":"assets/home/unselectsocial.svg",
                                  height: 20,
                                  width: 20,
                                  fit: BoxFit.cover,
                                ),
                              ),

                              const SizedBox(height: 5),

                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: navController.selectedIndex.value == 3
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.65),
                                ),
                                child: const Text("Social"),
                              ),
                            ],
                          ),
                        ),
                      ),

                      Expanded(
                        child: TapScale(
                          onTap: () {
                            navController.changeTab(4);
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: navController.selectedIndex.value == 4 ? 1.15 : 1.0,
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOut,
                                child: SvgPicture.asset(
                                  navController.selectedIndex.value == 4?"assets/home/selectprofile.svg":"assets/home/unselectprofile.svg",
                                  height: 20,
                                  width: 20,
                                  fit: BoxFit.cover,
                                ),
                              ),

                              const SizedBox(height: 5),

                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: navController.selectedIndex.value == 4
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.65),
                                ),
                                child: const Text("Profile"),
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
          ),
        ),
      ),
      ),
    );
  }
}

class BottomBarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = const Color(0xFF1E1E1E).withOpacity(0.95) // Dark bar color
      ..style = PaintingStyle.fill;

    Path path = Path();

    // Start slightly below the top to leave room for the curve
    path.moveTo(0, 30);

    // Draw straight line to the left edge of the curve
    path.lineTo(size.width * 0.35, 30);

    // Create the smooth upward wave using Bezier curves
    path.quadraticBezierTo(
      size.width * 0.40, 30, // Control point
      size.width * 0.43, 15, // End point
    );
    path.quadraticBezierTo(
      size.width * 0.50, -5, // Control point (peak of the curve)
      size.width * 0.57, 15, // End point
    );
    path.quadraticBezierTo(
      size.width * 0.60, 30, // Control point
      size.width * 0.65, 30, // End point
    );

    // Draw straight line to the right edge
    path.lineTo(size.width, 30);

    // Draw the rest of the rectangle down to the bottom
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    // Close the path back to the starting point
    path.close();

    // Add a very subtle inner shadow/glow at the top edge
    canvas.drawShadow(path, Colors.black, 10, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
