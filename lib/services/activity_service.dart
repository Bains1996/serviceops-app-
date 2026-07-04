import 'package:uuid/uuid.dart';
import 'database_service.dart';
import '../models/activity_log_model.dart';

class ActivityService {
  static Future<void> log({
    required ActivityType type,
    required String title,
    String? description,
    String? driverId,
    String? driverName,
    String? loadId,
    String? loadNumber,
    Map<String, dynamic>? metadata,
  }) async {
    final event = ActivityLogModel(
      id: const Uuid().v4(),
      type: type,
      title: title,
      description: description,
      driverId: driverId,
      driverName: driverName,
      loadId: loadId,
      loadNumber: loadNumber,
      metadata: metadata,
    );
    await DatabaseService.insertActivity(event);
  }

  static Future<List<ActivityLogModel>> getRecent({int limit = 50}) async {
    return DatabaseService.getRecentActivities(limit: limit);
  }

  static Future<List<ActivityLogModel>> getByDriver(String driverId,
      {int limit = 20}) async {
    return DatabaseService.getActivitiesByDriver(driverId, limit: limit);
  }

  static Future<List<ActivityLogModel>> getByLoad(String loadId,
      {int limit = 20}) async {
    return DatabaseService.getActivitiesByLoad(loadId, limit: limit);
  }

  static Future<List<ActivityLogModel>> getByType(ActivityType type,
      {int limit = 20}) async {
    return DatabaseService.getActivitiesByType(type, limit: limit);
  }
}