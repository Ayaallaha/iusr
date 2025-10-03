class NotificationModel {
  final int? id;
  final String title;
  final String body;
  final String timestamp;
  final int? userId;

  NotificationModel({
    this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.userId,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      timestamp: json['timestamp'],
      userId: json['user_id'],
    );
  }
}