import 'package:flutter/material.dart';
import '../services/activity_service.dart';
import '../models/activity_log_model.dart';

class ActivityProvider extends ChangeNotifier {
  List<ActivityLogModel> _recent = [];
  bool _isLoading = false;
  String? _error;

  List<ActivityLogModel> get recent => _recent;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadRecent() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recent = await ActivityService.getRecent(limit: 20);
    } catch (e) {
      _error = 'Failed to load activities: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRecentByDriver(String driverId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recent = await ActivityService.getByDriver(driverId, limit: 20);
    } catch (e) {
      _error = 'Failed to load driver activities: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRecentByLoad(String loadId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recent = await ActivityService.getByLoad(loadId, limit: 20);
    } catch (e) {
      _error = 'Failed to load load activities: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}