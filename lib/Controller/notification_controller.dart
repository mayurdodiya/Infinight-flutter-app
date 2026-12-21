import 'package:get/get.dart';
import '../Models/notification_model.dart';
import '../Services/api.dart';
import '../Services/session.dart';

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
    if (!Session.isLoggedIn) {
      notifications.clear();
      return;
    }
    isLoading.value = true;
    hasError.value = false;

    try {
      final res = await Api.notifications();
      final data = res['data'];
      final list = <NotificationModel>[];
      if (data is List) {
        for (final e in data) {
          if (e is Map) list.add(NotificationModel.fromJson(Map<String, dynamic>.from(e)));
        }
      }
      notifications.assignAll(list);
    } catch (e) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(String notificationId) async {
    // Update locally first (optimistic)
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !notifications[index].isRead) {
      notifications[index].isRead = true;
      notifications.refresh(); // Trigger GetX UI update
      try {
        await Api.markNotificationRead(notificationId);
      } catch (_) {
        // keep optimistic state; server will resync on next refresh
      }
    }
  }

  Future<void> markAllAsRead() async {
    for (var notification in notifications) {
      notification.isRead = true;
    }
    notifications.refresh();
    try {
      await Api.markAllNotificationsRead();
    } catch (_) {}
  }
}
