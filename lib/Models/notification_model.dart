class NotificationModel {
  final int id;
  final String title;
  final String message;
  final String? image;
  bool isRead; // Make it mutable to allow changing state
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.image,
    required this.isRead,
    required this.createdAt,
  });
}
