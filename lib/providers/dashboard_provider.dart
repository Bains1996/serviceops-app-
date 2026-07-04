import 'package:flutter/material.dart';
import '../services/database_service.dart';

class DashboardProvider extends ChangeNotifier {
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _stats = await DatabaseService.getDashboardStats();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load stats: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}