import 'package:flutter/material.dart';
import '../models/notification.dart';
import '../services/api_service.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;

  // إضافة إشعار
  Future<void> addNotification(String title, String body, int userId) async {
    try {
      final data = {
        'title': title,
        'body': body,
        'user_id': userId,
      };
      
      await ApiService.post('/notifications', data);
      await fetchNotifications(userId);
    } catch (e) {
      print('خطأ في إضافة الإشعار: $e');
    }
  }

  // جلب الإشعارات
  Future<void> fetchNotifications(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/notifications/$userId');
      _notifications = (response['notifications'] as List)
          .map((json) => NotificationModel.fromJson(json))
          .toList();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('خطأ في جلب الإشعارات: $e');
    }
  }
}