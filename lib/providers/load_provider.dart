import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/load_model.dart';
import '../services/database_service.dart';
import '../utils/helpers.dart';

class LoadProvider extends ChangeNotifier {
  List<LoadModel> _loads = [];
  LoadModel? _selectedLoad;
  bool _isLoading = false;
  String? _error;
  String _statusFilter = '';

  List<LoadModel> get loads => _loads;
  LoadModel? get selectedLoad => _selectedLoad;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;

  List<LoadModel> get activeLoads =>
      _loads.where((l) => l.status != LoadStatus.delivered && l.status != LoadStatus.cancelled).toList();

  Future<void> loadLoads({String? statusFilter}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _loads = await DatabaseService.getLoads(statusFilter: statusFilter);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load loads: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createLoad({
    required String pickupAddress,
    required double pickupLat,
    required double pickupLng,
    required String deliveryAddress,
    required double deliveryLat,
    required double deliveryLng,
    required DateTime pickupWindowStart,
    required DateTime pickupWindowEnd,
    required DateTime deliveryWindowStart,
    required DateTime deliveryWindowEnd,
    required double weight,
    String? commodity,
    String? equipmentType,
    required double rate,
    double? fuelSurcharge,
    String? notes,
    String? customerName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final load = LoadModel(
        id: const Uuid().v4(),
        loadNumber: Helpers.generateLoadNumber(),
        pickupAddress: pickupAddress,
        pickupLat: pickupLat,
        pickupLng: pickupLng,
        deliveryAddress: deliveryAddress,
        deliveryLat: deliveryLat,
        deliveryLng: deliveryLng,
        pickupWindowStart: pickupWindowStart,
        pickupWindowEnd: pickupWindowEnd,
        deliveryWindowStart: deliveryWindowStart,
        deliveryWindowEnd: deliveryWindowEnd,
        weight: weight,
        commodity: commodity,
        equipmentType: equipmentType,
        rate: rate,
        fuelSurcharge: fuelSurcharge,
        notes: notes,
        customerName: customerName,
      );

      await DatabaseService.insertLoad(load);
      _loads.insert(0, load);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to create load: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> assignDriver(String loadId, String driverId, String driverName) async {
    try {
      await DatabaseService.assignDriverToLoad(loadId, driverId, driverName);
      await loadLoads(statusFilter: _statusFilter.isEmpty ? null : _statusFilter);
    } catch (e) {
      _error = 'Failed to assign driver: $e';
      notifyListeners();
    }
  }

  Future<void> updateStatus(String loadId, LoadStatus status) async {
    try {
      await DatabaseService.updateLoadStatus(loadId, status);
      await loadLoads(statusFilter: _statusFilter.isEmpty ? null : _statusFilter);
    } catch (e) {
      _error = 'Failed to update status: $e';
      notifyListeners();
    }
  }

  void setStatusFilter(String filter) {
    _statusFilter = filter;
    loadLoads(statusFilter: filter.isEmpty ? null : filter);
  }

  void selectLoad(LoadModel load) {
    _selectedLoad = load;
    notifyListeners();
  }

  void clearSelection() {
    _selectedLoad = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}