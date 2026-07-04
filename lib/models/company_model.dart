class CompanyModel {
  final String id;
  final String name;
  final String? address;
  final String? phone;
  final String? email;
  final String? dotNumber;
  final String? mcNumber;
  final String? taxId;
  final String? insuranceProvider;
  final String? insurancePolicyNumber;
  final DateTime? insuranceExpiry;
  final bool isActive;
  final DateTime createdAt;

  CompanyModel({
    required this.id,
    required this.name,
    this.address,
    this.phone,
    this.email,
    this.dotNumber,
    this.mcNumber,
    this.taxId,
    this.insuranceProvider,
    this.insurancePolicyNumber,
    this.insuranceExpiry,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'address': address,
        'phone': phone,
        'email': email,
        'dotNumber': dotNumber,
        'mcNumber': mcNumber,
        'taxId': taxId,
        'insuranceProvider': insuranceProvider,
        'insurancePolicyNumber': insurancePolicyNumber,
        'insuranceExpiry': insuranceExpiry?.toIso8601String(),
        'isActive': isActive ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CompanyModel.fromMap(Map<String, dynamic> map) => CompanyModel(
        id: map['id'] as String,
        name: map['name'] as String,
        address: map['address'] as String?,
        phone: map['phone'] as String?,
        email: map['email'] as String?,
        dotNumber: map['dotNumber'] as String?,
        mcNumber: map['mcNumber'] as String?,
        taxId: map['taxId'] as String?,
        insuranceProvider: map['insuranceProvider'] as String?,
        insurancePolicyNumber: map['insurancePolicyNumber'] as String?,
        insuranceExpiry: map['insuranceExpiry'] != null
            ? DateTime.parse(map['insuranceExpiry'] as String)
            : null,
        isActive: (map['isActive'] as int?) == 1,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}