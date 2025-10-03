import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../services/api_service.dart';

class AppointmentProvider with ChangeNotifier {
  List<Appointment> _appointments = [];
  bool _isLoading = false;

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;

  // حجز موعد جديد
  Future<bool> bookAppointment(Appointment appointment) async {
    _isLoading = true;
    notifyListeners();

    try {
      await ApiService.post('/appointments', appointment.toJson());
      await fetchAppointments(appointment.userId!);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('خطأ في حجز الموعد: $e');
      return false;
    }
  }

  // جلب المواعيد
  Future<void> fetchAppointments(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/appointments/$userId');
      _appointments = (response['appointments'] as List)
          .map((json) => Appointment.fromJson(json))
          .toList();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('خطأ في جلب المواعيد: $e');
    }
  }
}