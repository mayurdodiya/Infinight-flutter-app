import 'package:get/get.dart';
import '../Models/notification_model.dart';

class NotificationController extends GetxController {
  final notifications = <NotificationModel>[].obs;
  final isLoading = false.obs;
  final hasError = false.obs;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  @override
  void onInit() {
    super.onInit();
    getNotifications();
  }

  Future<void> getNotifications() async {
    isLoading.value = true;
    hasError.value = false;

    try {
      // Simulating API call
      await Future.delayed(const Duration(seconds: 1));

      // Mock Data
      notifications.assignAll([
        NotificationModel(
          id: 1,
          title: "New Follower",
          message: "Aria Vex started following you.",
          isRead: false,
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
        NotificationModel(
          id: 2,
          title: "Booking Confirmed",
          message: "Your table at Nebulla Nights is confirmed for tonight.",
          isRead: false,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        NotificationModel(
          id: 3,
          title: "Event Update",
          message: "DJ Ayesha goes live at Sunburn Union in 30 minutes!",
          isRead: true,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ]);
    } catch (e) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(int notificationId) async {
    // Simulating API call
    // await Future.delayed(const Duration(milliseconds: 200));

    // Update locally
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !notifications[index].isRead) {
      notifications[index].isRead = true;
      notifications.refresh(); // Trigger GetX UI update
    }
  }

  Future<void> markAllAsRead() async {
    // Simulating API call
    // await Future.delayed(const Duration(milliseconds: 500));

    // Update locally
    for (var notification in notifications) {
      notification.isRead = true;
    }
    notifications.refresh();
  }
}
