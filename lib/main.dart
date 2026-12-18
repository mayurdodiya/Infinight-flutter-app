import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:login/HomeScreens/bottom_screen.dart';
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
