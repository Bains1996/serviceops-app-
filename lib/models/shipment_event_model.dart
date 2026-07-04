class ShipmentEvent {
  final String id;
  final String loadId;
  final String eventType;
  final String? description;
  final double? lat;
  final double? lng;
  final String? photoUrl;
  final String? createdBy;
  final DateTime createdAt;

  ShipmentEvent({
    required this.id,
    required this.loadId,
    required this.eventType,
    this.description,
    this.lat,
    this.lng,
    this.photoUrl,
    this.createdBy,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'loadId': loadId,
        'eventType': eventType,
        'description': description,
        'lat': lat,
        'lng': lng,
        'photoUrl': photoUrl,
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ShipmentEvent.fromMap(Map<String, dynamic> map) => ShipmentEvent(
        id: map['id'] as String,
        loadId: map['loadId'] as String,
        eventType: map['eventType'] as String,
        description: map['description'] as String?,
        lat: (map['lat'] as num?)?.toDouble(),
        lng: (map['lng'] as num?)?.toDouble(),
        photoUrl: map['photoUrl'] as String?,
        createdBy: map['createdBy'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}