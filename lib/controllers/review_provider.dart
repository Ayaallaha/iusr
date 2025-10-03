import 'package:flutter/material.dart';
import '../models/review.dart';
import '../services/api_service.dart';

class ReviewProvider with ChangeNotifier {
  List<Review> _reviews = [];
  bool _isLoading = false;

  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;

  // إضافة مراجعة
  Future<void> addReview(Review review) async {
    try {
     
      await ApiService.post('/reviews', review.toJson());
      await fetchReviews(review.userId!);
    } catch (e) {
      print('خطأ في إضافة المراجعة: $e');
    }
  }

  // جلب المراجعات
  Future<void> fetchReviews(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/reviews/$userId');
      _reviews = (response['reviews'] as List)
          .map((json) => Review.fromJson(json))
          .toList();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('خطأ في جلب المراجعات: $e');
    }
  }
}