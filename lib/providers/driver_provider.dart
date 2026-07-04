import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/driver_model.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class DriverProvider extends ChangeNotifier {
  List<DriverModel> _drivers = [];
  bool _isLoading = false;
  String? _error;

  List<DriverModel> get drivers => _drivers;
  List<DriverModel> get availableDrivers =>
      _drivers.where((d) => d.status == DriverStatus.available && d.isActive).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDrivers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _drivers = await DatabaseService.getDrivers();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load drivers: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addDriver({
    required String name,
    required String phone,
    required String email,
    required String licenseNumber,
    String? licenseState,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userId = const Uuid().v4();
      final driverId = const Uuid().v4();

      final user = UserModel(
        id: userId,
        email: email,
        name: name,
        phone: phone,
        role: UserRole.driver,
        driverId: driverId,
      );
      await DatabaseService.insertUser(user);

      final driver = DriverModel(
        id: driverId,
        userId: userId,
        name: name,
        phone: phone,
        email: email,
        licenseNumber: licenseNumber,
        licenseState: licenseState,
      );
      await DatabaseService.insertDriver(driver);

      _drivers.add(driver);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to add driver: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateDriverStatus(String driverId, DriverStatus status) async {
    try {
      await DatabaseService.updateDriverStatus(driverId, status);
      final index = _drivers.indexWhere((d) => d.id == driverId);
      if (index != -1) {
        _drivers[index] = DriverModel.fromMap({
          ...(_drivers[index].toMap()),
          'status': status.name,
        });
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update status: $e';
      notifyListeners();
    }
  }

  Future<void> updateDriverLocation(
      String driverId, double lat, double lng,
      {double? heading, double? speed}) async {
    try {
      await DatabaseService.updateDriverLocation(
          driverId, lat, lng, heading, speed);
      final index = _drivers.indexWhere((d) => d.id == driverId);
      if (index != -1) {
        _drivers[index] = DriverModel.fromMap({
          ...(_drivers[index].toMap()),
          'currentLat': lat,
          'currentLng': lng,
          'heading': heading,
          'speed': speed,
          'lastLocationUpdate': DateTime.now().toIso8601String(),
        });
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update location: $e';
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}