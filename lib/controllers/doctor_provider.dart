import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../services/api_service.dart';

class DoctorProvider with ChangeNotifier {
  List<Doctor> _doctors = [];
  bool _isLoading = false;

  List<Doctor> get doctors => _doctors;
  bool get isLoading => _isLoading;

  // جلب كل الأطباء
  Future<void> fetchDoctors() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/doctors');
      _doctors = (response['doctors'] as List)
          .map((json) => Doctor.fromJson(json))
          .toList();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('خطأ في جلب الأطباء: $e');
    }
  }

  // جلب الأطباء حسب التخصص
  Future<List<Doctor>> fetchDoctorsBySpecialty(String specialty) async {
    try {
      final response = await ApiService.get('/doctors/$specialty');
      return (response['doctors'] as List)
          .map((json) => Doctor.fromJson(json))
          .toList();
    } catch (e) {
      print('خطأ في جلب الأطباء: $e');
      return [];
    }
  }
}