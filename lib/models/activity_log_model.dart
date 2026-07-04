enum ActivityType {
  loadCreated,
  loadAssigned,
  loadPickedUp,
  loadInTransit,
  loadDelivered,
  loadCancelled,
  driverStatusChanged,
  driverLocationUpdated,
  driverAdded,
  expenseAdded,
  unloadedWorkflowComplete,
  workflowError,
  systemEvent,
}

class ActivityLogModel {
  final String id;
  final ActivityType type;
  final String title;
  final String? description;
  final String? driverId;
  final String? driverName;
  final String? loadId;
  final String? loadNumber;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  ActivityLogModel({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    this.driverId,
    this.driverName,
    this.loadId,
    this.loadNumber,
    this.metadata,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get typeLabel {
    switch (type) {
      case ActivityType.loadCreated:
        return 'Load Created';
      case ActivityType.loadAssigned:
        return 'Load Assigned';
      case ActivityType.loadPickedUp:
        return 'Picked Up';
      case ActivityType.loadInTransit:
        return 'In Transit';
      case ActivityType.loadDelivered:
        return 'Delivered';
      case ActivityType.loadCancelled:
        return 'Cancelled';
      case ActivityType.driverStatusChanged:
        return 'Driver Status Changed';
      case ActivityType.driverLocationUpdated:
        return 'Location Updated';
      case ActivityType.driverAdded:
        return 'Driver Added';
      case ActivityType.expenseAdded:
        return 'Expense Added';
      case ActivityType.unloadedWorkflowComplete:
        return 'Unloaded Workflow';
      case ActivityType.workflowError:
        return 'Workflow Error';
      case ActivityType.systemEvent:
        return 'System Event';
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.name,
        'title': title,
        'description': description,
        'driverId': driverId,
        'driverName': driverName,
        'loadId': loadId,
        'loadNumber': loadNumber,
        'metadata': metadata?.toString(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory ActivityLogModel.fromMap(Map<String, dynamic> map) => ActivityLogModel(
        id: map['id'] as String,
        type: ActivityType.values.firstWhere((t) => t.name == map['type']),
        title: map['title'] as String,
        description: map['description'] as String?,
        driverId: map['driverId'] as String?,
        driverName: map['driverName'] as String?,
        loadId: map['loadId'] as String?,
        loadNumber: map['loadNumber'] as String?,
        metadata: map['metadata'] != null
            ? {'raw': map['metadata'] as String}
            : null,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}