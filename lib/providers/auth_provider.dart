import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/company_model.dart';
import '../services/database_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  CompanyModel? _currentCompany;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  CompanyModel? get currentCompany => _currentCompany;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String? get error => _error;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // For demo: simple email lookup (no real auth)
      final user = await DatabaseService.getUserByEmail(email);
      if (user == null) {
        _error = 'User not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _currentUser = user;

      if (user.companyId != null) {
        _currentCompany =
            await DatabaseService.getCompany(user.companyId!);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Login failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String companyName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final normalizedEmail = email.trim().toLowerCase();
      final existingUser = await DatabaseService.getUserByEmail(normalizedEmail);
      if (existingUser != null) {
        _error = 'This email is already registered. Please log in instead.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final companyId = const Uuid().v4();
      final userId = const Uuid().v4();

      final company = CompanyModel(
        id: companyId,
        name: companyName,
        phone: phone,
        email: normalizedEmail,
      );
      await DatabaseService.insertCompany(company);

      final user = UserModel(
        id: userId,
        email: normalizedEmail,
        name: name,
        phone: phone,
        role: UserRole.admin,
        companyId: companyId,
      );
      await DatabaseService.insertUser(user);

      _currentUser = user;
      _currentCompany = company;

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      final message = e.toString().toLowerCase();
      if (message.contains('unique') || message.contains('email')) {
        _error = 'This email is already registered. Please log in instead.';
      } else {
        _error = 'Registration failed. Please try again.';
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    _currentCompany = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}