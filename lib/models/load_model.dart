enum LoadStatus { pending, assigned, pickedUp, inTransit, delivered, cancelled }

class LoadModel {
  final String id;
  final String loadNumber;
  final String? customerId;
  final String? customerName;
  final String pickupAddress;
  final String deliveryAddress;
  final double pickupLat;
  final double pickupLng;
  final double deliveryLat;
  final double deliveryLng;
  final DateTime pickupWindowStart;
  final DateTime pickupWindowEnd;
  final DateTime deliveryWindowStart;
  final DateTime deliveryWindowEnd;
  final double weight;
  final String? commodity;
  final String? equipmentType;
  final double rate;
  final double? fuelSurcharge;
  final String? notes;
  final LoadStatus status;
  final String? assignedDriverId;
  final String? assignedDriverName;
  final String? dispatchedById;
  final DateTime createdAt;
  final DateTime updatedAt;

  LoadModel({
    required this.id,
    required this.loadNumber,
    this.customerId,
    this.customerName,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.deliveryLat,
    required this.deliveryLng,
    required this.pickupWindowStart,
    required this.pickupWindowEnd,
    required this.deliveryWindowStart,
    required this.deliveryWindowEnd,
    required this.weight,
    this.commodity,
    this.equipmentType,
    required this.rate,
    this.fuelSurcharge,
    this.notes,
    this.status = LoadStatus.pending,
    this.assignedDriverId,
    this.assignedDriverName,
    this.dispatchedById,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String get statusLabel {
    switch (status) {
      case LoadStatus.pending:
        return 'Pending';
      case LoadStatus.assigned:
        return 'Assigned';
      case LoadStatus.pickedUp:
        return 'Picked Up';
      case LoadStatus.inTransit:
        return 'In Transit';
      case LoadStatus.delivered:
        return 'Delivered';
      case LoadStatus.cancelled:
        return 'Cancelled';
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'loadNumber': loadNumber,
        'customerId': customerId,
        'customerName': customerName,
        'pickupAddress': pickupAddress,
        'deliveryAddress': deliveryAddress,
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        'deliveryLat': deliveryLat,
        'deliveryLng': deliveryLng,
        'pickupWindowStart': pickupWindowStart.toIso8601String(),
        'pickupWindowEnd': pickupWindowEnd.toIso8601String(),
        'deliveryWindowStart': deliveryWindowStart.toIso8601String(),
        'deliveryWindowEnd': deliveryWindowEnd.toIso8601String(),
        'weight': weight,
        'commodity': commodity,
        'equipmentType': equipmentType,
        'rate': rate,
        'fuelSurcharge': fuelSurcharge,
        'notes': notes,
        'status': status.name,
        'assignedDriverId': assignedDriverId,
        'assignedDriverName': assignedDriverName,
        'dispatchedById': dispatchedById,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory LoadModel.fromMap(Map<String, dynamic> map) => LoadModel(
        id: map['id'] as String,
        loadNumber: map['loadNumber'] as String,
        customerId: map['customerId'] as String?,
        customerName: map['customerName'] as String?,
        pickupAddress: map['pickupAddress'] as String,
        deliveryAddress: map['deliveryAddress'] as String,
        pickupLat: (map['pickupLat'] as num).toDouble(),
        pickupLng: (map['pickupLng'] as num).toDouble(),
        deliveryLat: (map['deliveryLat'] as num).toDouble(),
        deliveryLng: (map['deliveryLng'] as num).toDouble(),
        pickupWindowStart: DateTime.parse(map['pickupWindowStart'] as String),
        pickupWindowEnd: DateTime.parse(map['pickupWindowEnd'] as String),
        deliveryWindowStart:
            DateTime.parse(map['deliveryWindowStart'] as String),
        deliveryWindowEnd: DateTime.parse(map['deliveryWindowEnd'] as String),
        weight: (map['weight'] as num).toDouble(),
        commodity: map['commodity'] as String?,
        equipmentType: map['equipmentType'] as String?,
        rate: (map['rate'] as num).toDouble(),
        fuelSurcharge: (map['fuelSurcharge'] as num?)?.toDouble(),
        notes: map['notes'] as String?,
        status: LoadStatus.values.firstWhere((s) => s.name == map['status']),
        assignedDriverId: map['assignedDriverId'] as String?,
        assignedDriverName: map['assignedDriverName'] as String?,
        dispatchedById: map['dispatchedById'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );

  LoadModel copyWith({
    String? id,
    String? loadNumber,
    String? customerId,
    String? customerName,
    String? pickupAddress,
    String? deliveryAddress,
    double? pickupLat,
    double? pickupLng,
    double? deliveryLat,
    double? deliveryLng,
    DateTime? pickupWindowStart,
    DateTime? pickupWindowEnd,
    DateTime? deliveryWindowStart,
    DateTime? deliveryWindowEnd,
    double? weight,
    String? commodity,
    String? equipmentType,
    double? rate,
    double? fuelSurcharge,
    String? notes,
    LoadStatus? status,
    String? assignedDriverId,
    String? assignedDriverName,
    String? dispatchedById,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      LoadModel(
        id: id ?? this.id,
        loadNumber: loadNumber ?? this.loadNumber,
        customerId: customerId ?? this.customerId,
        customerName: customerName ?? this.customerName,
        pickupAddress: pickupAddress ?? this.pickupAddress,
        deliveryAddress: deliveryAddress ?? this.deliveryAddress,
        pickupLat: pickupLat ?? this.pickupLat,
        pickupLng: pickupLng ?? this.pickupLng,
        deliveryLat: deliveryLat ?? this.deliveryLat,
        deliveryLng: deliveryLng ?? this.deliveryLng,
        pickupWindowStart: pickupWindowStart ?? this.pickupWindowStart,
        pickupWindowEnd: pickupWindowEnd ?? this.pickupWindowEnd,
        deliveryWindowStart: deliveryWindowStart ?? this.deliveryWindowStart,
        deliveryWindowEnd: deliveryWindowEnd ?? this.deliveryWindowEnd,
        weight: weight ?? this.weight,
        commodity: commodity ?? this.commodity,
        equipmentType: equipmentType ?? this.equipmentType,
        rate: rate ?? this.rate,
        fuelSurcharge: fuelSurcharge ?? this.fuelSurcharge,
        notes: notes ?? this.notes,
        status: status ?? this.status,
        assignedDriverId: assignedDriverId ?? this.assignedDriverId,
        assignedDriverName: assignedDriverName ?? this.assignedDriverName,
        dispatchedById: dispatchedById ?? this.dispatchedById,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}