import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:login/HomeScreens/bottom_screen.dart';
import 'package:login/Services/api_client.dart';
import 'package:login/Services/session.dart';
import 'package:login/SplashScreens/get_started_screen.dart';
import 'package:login/SplashScreens/splash_screen.dart';

// Global RouteObserver to monitor route pushes and pops for video lifecycle
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

// A custom ScrollBehavior to globally apply BouncingScrollPhysics
// This prevents the Android "stretch" overscroll effect which breaks BackdropFilter rendering.
class BouncingScrollBehavior extends ScrollBehavior {
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock the app to vertical orientations only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Restore the saved login (token + profile) before the first frame.
  await Session.load();

  // The backend rejected our token (expired / account blocked): back to the start screen.
  ApiClient.onUnauthorized = () {
    Get.offAll(() => const GetStartedScreen(), transition: Transition.fadeIn);
  };

  runApp(
    GetMaterialApp(
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.transparent,
      ),
      builder: (context, child) {
        return Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/bg2.jpeg'),
              fit: BoxFit.cover,
            ),
          ),
          child: child,
        );
      },
      debugShowCheckedModeBanner: false,
      scrollBehavior: BouncingScrollBehavior(), // Apply globally
      navigatorObservers: [routeObserver],
      initialRoute: "splash",
      routes: {
        "splash": (p0) => const SplashScreen(),
      },
    ),
  );
}

/// Where the intro flow lands after the splash videos: straight to the app when
/// a saved session exists, otherwise the Get Started (login / register) screen.
Widget postIntroDestination() =>
    Session.isLoggedIn ? BottomScreen() : const GetStartedScreen();
