enum DriverStatus { available, onDuty, driving, rest, offline }

class DriverModel {
  final String id;
  final String userId;
  final String name;
  final String phone;
  final String? email;
  final String licenseNumber;
  final String? licenseState;
  final DateTime? licenseExpiry;
  final String? eldProvider;
  final String? eldId;
  final DriverStatus status;
  final double? currentLat;
  final double? currentLng;
  final double? heading;
  final double? speed;
  final DateTime? lastLocationUpdate;
  final double? totalMilesThisWeek;
  final double? drivingHoursToday;
  final double? drivingHoursRemaining;
  final bool isActive;
  final DateTime createdAt;

  DriverModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    this.email,
    required this.licenseNumber,
    this.licenseState,
    this.licenseExpiry,
    this.eldProvider,
    this.eldId,
    this.status = DriverStatus.available,
    this.currentLat,
    this.currentLng,
    this.heading,
    this.speed,
    this.lastLocationUpdate,
    this.totalMilesThisWeek,
    this.drivingHoursToday,
    this.drivingHoursRemaining,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get statusLabel {
    switch (status) {
      case DriverStatus.available:
        return 'Available';
      case DriverStatus.onDuty:
        return 'On Duty';
      case DriverStatus.driving:
        return 'Driving';
      case DriverStatus.rest:
        return 'Rest';
      case DriverStatus.offline:
        return 'Offline';
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'name': name,
        'phone': phone,
        'email': email,
        'licenseNumber': licenseNumber,
        'licenseState': licenseState,
        'licenseExpiry': licenseExpiry?.toIso8601String(),
        'eldProvider': eldProvider,
        'eldId': eldId,
        'status': status.name,
        'currentLat': currentLat,
        'currentLng': currentLng,
        'heading': heading,
        'speed': speed,
        'lastLocationUpdate': lastLocationUpdate?.toIso8601String(),
        'totalMilesThisWeek': totalMilesThisWeek,
        'drivingHoursToday': drivingHoursToday,
        'drivingHoursRemaining': drivingHoursRemaining,
        'isActive': isActive ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
      };

  factory DriverModel.fromMap(Map<String, dynamic> map) => DriverModel(
        id: map['id'] as String,
        userId: map['userId'] as String,
        name: map['name'] as String,
        phone: map['phone'] as String,
        email: map['email'] as String?,
        licenseNumber: map['licenseNumber'] as String,
        licenseState: map['licenseState'] as String?,
        licenseExpiry: map['licenseExpiry'] != null
            ? DateTime.parse(map['licenseExpiry'] as String)
            : null,
        eldProvider: map['eldProvider'] as String?,
        eldId: map['eldId'] as String?,
        status: DriverStatus.values.firstWhere((s) => s.name == map['status']),
        currentLat: (map['currentLat'] as num?)?.toDouble(),
        currentLng: (map['currentLng'] as num?)?.toDouble(),
        heading: (map['heading'] as num?)?.toDouble(),
        speed: (map['speed'] as num?)?.toDouble(),
        lastLocationUpdate: map['lastLocationUpdate'] != null
            ? DateTime.parse(map['lastLocationUpdate'] as String)
            : null,
        totalMilesThisWeek: (map['totalMilesThisWeek'] as num?)?.toDouble(),
        drivingHoursToday: (map['drivingHoursToday'] as num?)?.toDouble(),
        drivingHoursRemaining:
            (map['drivingHoursRemaining'] as num?)?.toDouble(),
        isActive: (map['isActive'] as int?) == 1,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}