enum ExpenseCategory { fuel, tolls, maintenance, repairs, food, lodging, other }

class ExpenseModel {
  final String id;
  final String? loadId;
  final String driverId;
  final double amount;
  final ExpenseCategory category;
  final String? description;
  final String? receiptUrl;
  final DateTime expenseDate;
  final DateTime createdAt;

  ExpenseModel({
    required this.id,
    this.loadId,
    required this.driverId,
    required this.amount,
    required this.category,
    this.description,
    this.receiptUrl,
    DateTime? expenseDate,
    DateTime? createdAt,
  })  : expenseDate = expenseDate ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  String get categoryLabel {
    switch (category) {
      case ExpenseCategory.fuel:
        return 'Fuel';
      case ExpenseCategory.tolls:
        return 'Tolls';
      case ExpenseCategory.maintenance:
        return 'Maintenance';
      case ExpenseCategory.repairs:
        return 'Repairs';
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.lodging:
        return 'Lodging';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'loadId': loadId,
        'driverId': driverId,
        'amount': amount,
        'category': category.name,
        'description': description,
        'receiptUrl': receiptUrl,
        'expenseDate': expenseDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory ExpenseModel.fromMap(Map<String, dynamic> map) => ExpenseModel(
        id: map['id'] as String,
        loadId: map['loadId'] as String?,
        driverId: map['driverId'] as String,
        amount: (map['amount'] as num).toDouble(),
        category: ExpenseCategory.values
            .firstWhere((c) => c.name == map['category']),
        description: map['description'] as String?,
        receiptUrl: map['receiptUrl'] as String?,
        expenseDate: DateTime.parse(map['expenseDate'] as String),
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}