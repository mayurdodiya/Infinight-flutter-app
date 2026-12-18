import 'package:get/get.dart';
import 'package:login/Controller/video_controller.dart';

class BottomNavController extends GetxController {
  static BottomNavController get to => Get.find<BottomNavController>();

  final RxInt selectedIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    // Reactively pause or play the home page video whenever the active tab changes
    ever(selectedIndex, (int index) {
      if (Get.isRegistered<VideoController>()) {
        final videoCtrl = Get.find<VideoController>();
        if (index == 0) {
          videoCtrl.playVideo();
        } else {
          videoCtrl.pauseVideo();
        }
      }
    });
  }

  void changeTab(int index) {
    selectedIndex.value = index;
  }
}

