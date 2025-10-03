import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // تسجيل مستخدم جديد
  Future<bool> signup(String name, String phone, String email, String password, String dob) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = {
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
        'dob': dob,
      };

      final response = await ApiService.post('/signup', data);
      _currentUser = User.fromJson(response['user']);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // تسجيل الدخول
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = {
        'email': email,
        'password': password,
      };

      final response = await ApiService.post('/login', data);
      _currentUser = User.fromJson(response['user']);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // تحديث الملف الشخصي
  Future<bool> updateProfile(String name, String phone, String email, String password, String dob) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final data = {
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
        'dob': dob,
      };

      final response = await ApiService.put('/users/${_currentUser!.id}', data);
      _currentUser = User.fromJson(response['user']);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // تسجيل الخروج
  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}