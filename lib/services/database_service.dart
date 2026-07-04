import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/activity_log_model.dart';
import '../models/company_model.dart';
import '../models/driver_model.dart';
import '../models/expense_model.dart';
import '../models/load_model.dart';
import '../models/shipment_event_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final dbFilePath = join(dbPath, AppConstants.dbName);

    return openDatabase(
      dbFilePath,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE companies (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        address TEXT,
        phone TEXT,
        email TEXT,
        dotNumber TEXT,
        mcNumber TEXT,
        taxId TEXT,
        insuranceProvider TEXT,
        insurancePolicyNumber TEXT,
        insuranceExpiry TEXT,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        phone TEXT,
        role TEXT NOT NULL,
        companyId TEXT,
        driverId TEXT,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (companyId) REFERENCES companies(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE drivers (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        licenseNumber TEXT NOT NULL,
        licenseState TEXT,
        licenseExpiry TEXT,
        eldProvider TEXT,
        eldId TEXT,
        status TEXT DEFAULT 'available',
        currentLat REAL,
        currentLng REAL,
        heading REAL,
        speed REAL,
        lastLocationUpdate TEXT,
        totalMilesThisWeek REAL,
        drivingHoursToday REAL,
        drivingHoursRemaining REAL,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE loads (
        id TEXT PRIMARY KEY,
        loadNumber TEXT NOT NULL,
        customerId TEXT,
        customerName TEXT,
        pickupAddress TEXT NOT NULL,
        deliveryAddress TEXT NOT NULL,
        pickupLat REAL NOT NULL,
        pickupLng REAL NOT NULL,
        deliveryLat REAL NOT NULL,
        deliveryLng REAL NOT NULL,
        pickupWindowStart TEXT NOT NULL,
        pickupWindowEnd TEXT NOT NULL,
        deliveryWindowStart TEXT NOT NULL,
        deliveryWindowEnd TEXT NOT NULL,
        weight REAL NOT NULL,
        commodity TEXT,
        equipmentType TEXT,
        rate REAL NOT NULL,
        fuelSurcharge REAL,
        notes TEXT,
        status TEXT DEFAULT 'pending',
        assignedDriverId TEXT,
        assignedDriverName TEXT,
        dispatchedById TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (assignedDriverId) REFERENCES drivers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE shipment_events (
        id TEXT PRIMARY KEY,
        loadId TEXT NOT NULL,
        eventType TEXT NOT NULL,
        description TEXT,
        lat REAL,
        lng REAL,
        photoUrl TEXT,
        createdBy TEXT,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (loadId) REFERENCES loads(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        loadId TEXT,
        driverId TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        description TEXT,
        receiptUrl TEXT,
        expenseDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (loadId) REFERENCES loads(id),
        FOREIGN KEY (driverId) REFERENCES drivers(id)
      )
    ''');

    await _createActivityLogsTable(db);
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createActivityLogsTable(db);
    }
  }

  static Future<void> _createActivityLogsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS activity_logs (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        driverId TEXT,
        driverName TEXT,
        loadId TEXT,
        loadNumber TEXT,
        metadata TEXT,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  static Future<void> insertCompany(CompanyModel company) async {
    final db = await database;
    await db.insert(
      'companies',
      company.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<CompanyModel>> getCompanies() async {
    final db = await database;
    final maps = await db.query('companies', orderBy: 'name ASC');
    return maps.map((m) => CompanyModel.fromMap(m)).toList();
  }

  static Future<CompanyModel?> getCompany(String id) async {
    final db = await database;
    final maps = await db.query('companies', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return CompanyModel.fromMap(maps.first);
  }

  static Future<void> insertUser(UserModel user) async {
    final db = await database;
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<UserModel?> getUser(String id) async {
    final db = await database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  static Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  static Future<void> insertDriver(DriverModel driver) async {
    final db = await database;
    await db.insert(
      'drivers',
      driver.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<DriverModel>> getDrivers({bool? activeOnly}) async {
    final db = await database;
    final where = activeOnly == true ? 'isActive = 1' : null;
    final maps = await db.query('drivers', where: where, orderBy: 'name ASC');
    return maps.map((m) => DriverModel.fromMap(m)).toList();
  }

  static Future<DriverModel?> getDriver(String id) async {
    final db = await database;
    final maps = await db.query('drivers', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return DriverModel.fromMap(maps.first);
  }

  static Future<void> updateDriverStatus(String id, DriverStatus status) async {
    final db = await database;
    await db.update('drivers', {'status': status.name}, where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> updateDriverLocation(
    String id,
    double lat,
    double lng,
    double? heading,
    double? speed,
  ) async {
    final db = await database;
    await db.update(
      'drivers',
      {
        'currentLat': lat,
        'currentLng': lng,
        'heading': heading,
        'speed': speed,
        'lastLocationUpdate': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> insertLoad(LoadModel load) async {
    final db = await database;
    await db.insert(
      'loads',
      load.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<LoadModel>> getLoads({String? statusFilter}) async {
    final db = await database;
    final where = statusFilter != null ? 'status = ?' : null;
    final whereArgs = statusFilter != null ? [statusFilter] : null;
    final maps = await db.query(
      'loads',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => LoadModel.fromMap(m)).toList();
  }

  static Future<LoadModel?> getLoad(String id) async {
    final db = await database;
    final maps = await db.query('loads', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return LoadModel.fromMap(maps.first);
  }

  static Future<void> updateLoadStatus(String id, LoadStatus status) async {
    final db = await database;
    await db.update(
      'loads',
      {
        'status': status.name,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> assignDriverToLoad(
    String loadId,
    String driverId,
    String driverName,
  ) async {
    final db = await database;
    await db.update(
      'loads',
      {
        'assignedDriverId': driverId,
        'assignedDriverName': driverName,
        'status': 'assigned',
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [loadId],
    );
  }

  static Future<void> insertEvent(ShipmentEvent event) async {
    final db = await database;
    await db.insert(
      'shipment_events',
      event.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<ShipmentEvent>> getLoadEvents(String loadId) async {
    final db = await database;
    final maps = await db.query(
      'shipment_events',
      where: 'loadId = ?',
      whereArgs: [loadId],
      orderBy: 'createdAt ASC',
    );
    return maps.map((m) => ShipmentEvent.fromMap(m)).toList();
  }

  static Future<void> insertExpense(ExpenseModel expense) async {
    final db = await database;
    await db.insert(
      'expenses',
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<ExpenseModel>> getExpenses({String? driverId}) async {
    final db = await database;
    final where = driverId != null ? 'driverId = ?' : null;
    final whereArgs = driverId != null ? [driverId] : null;
    final maps = await db.query(
      'expenses',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'expenseDate DESC',
    );
    return maps.map((m) => ExpenseModel.fromMap(m)).toList();
  }

  static Future<double> getTotalExpenses({String? driverId}) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM expenses ${driverId != null ? 'WHERE driverId = ?' : ''}',
      driverId != null ? [driverId] : null,
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  static Future<Map<String, dynamic>> getDashboardStats() async {
    final db = await database;
    final activeLoads = await db.rawQuery(
      "SELECT COUNT(*) as count FROM loads WHERE status NOT IN ('delivered', 'cancelled')",
    );
    final deliveredToday = await db.rawQuery(
      "SELECT COUNT(*) as count FROM loads WHERE status = 'delivered' AND date(updatedAt) = date('now')",
    );
    final activeDrivers = await db.rawQuery(
      "SELECT COUNT(*) as count FROM drivers WHERE status IN ('available', 'onDuty', 'driving')",
    );
    final totalRevenue = await db.rawQuery(
      "SELECT SUM(rate) as total FROM loads WHERE status = 'delivered'",
    );

    return {
      'activeLoads': (activeLoads.first['count'] as int?) ?? 0,
      'deliveredToday': (deliveredToday.first['count'] as int?) ?? 0,
      'activeDrivers': (activeDrivers.first['count'] as int?) ?? 0,
      'totalRevenue': (totalRevenue.first['total'] as num?)?.toDouble() ?? 0.0,
    };
  }

  static Future<void> insertActivity(ActivityLogModel activity) async {
    final db = await database;
    await db.insert(
      'activity_logs',
      activity.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<ActivityLogModel>> getRecentActivities({int limit = 50}) async {
    final db = await database;
    final maps = await db.query('activity_logs', orderBy: 'createdAt DESC', limit: limit);
    return maps.map((m) => ActivityLogModel.fromMap(m)).toList();
  }

  static Future<List<ActivityLogModel>> getActivitiesByDriver(
    String driverId, {
    int limit = 20,
  }) async {
    final db = await database;
    final maps = await db.query(
      'activity_logs',
      where: 'driverId = ?',
      whereArgs: [driverId],
      orderBy: 'createdAt DESC',
      limit: limit,
    );
    return maps.map((m) => ActivityLogModel.fromMap(m)).toList();
  }

  static Future<List<ActivityLogModel>> getActivitiesByLoad(
    String loadId, {
    int limit = 20,
  }) async {
    final db = await database;
    final maps = await db.query(
      'activity_logs',
      where: 'loadId = ?',
      whereArgs: [loadId],
      orderBy: 'createdAt DESC',
      limit: limit,
    );
    return maps.map((m) => ActivityLogModel.fromMap(m)).toList();
  }

  static Future<List<ActivityLogModel>> getActivitiesByType(
    ActivityType type, {
    int limit = 20,
  }) async {
    final db = await database;
    final maps = await db.query(
      'activity_logs',
      where: 'type = ?',
      whereArgs: [type.name],
      orderBy: 'createdAt DESC',
      limit: limit,
    );
    return maps.map((m) => ActivityLogModel.fromMap(m)).toList();
  }
}
