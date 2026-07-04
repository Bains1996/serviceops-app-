import 'package:uuid/uuid.dart';
import '../models/activity_log_model.dart';
import '../models/load_model.dart';
import '../models/driver_model.dart';
import '../services/database_service.dart';

class WorkflowEngine {
  static Future<WorkflowResult> executeUnloadedWorkflow({
    required String driverId,
    required String loadId,
  }) async {
    try {
      // 1. Identify driver
      final driver = await DatabaseService.getDriver(driverId);
      if (driver == null) {
        return WorkflowResult.error('Driver not found');
      }

      // 2. Find active load
      final load = await DatabaseService.getLoad(loadId);
      if (load == null) {
        return WorkflowResult.error('Load not found');
      }

      if (load.status != LoadStatus.assigned && 
          load.status != LoadStatus.pickedUp && 
          load.status != LoadStatus.inTransit) {
        return WorkflowResult.error('Load not in progress');
      }

      // 3. Mark load as delivered
      await DatabaseService.updateLoadStatus(loadId, LoadStatus.delivered);

      // 4. Set driver available
      await DatabaseService.updateDriverStatus(driverId, DriverStatus.available);

      // 5. Log events
      await DatabaseService.insertActivity(ActivityLogModel(
        id: const Uuid().v4(),
        type: ActivityType.loadDelivered,
        title: 'Load Delivered',
        description: 'Load marked as delivered',
        loadId: loadId,
        loadNumber: load.loadNumber,
        driverId: driverId,
        driverName: driver.name,
        createdAt: DateTime.now(),
      ));

      await DatabaseService.insertActivity(ActivityLogModel(
        id: const Uuid().v4(),
        type: ActivityType.driverStatusChanged,
        title: 'Driver Available',
        description: 'Driver set to available',
        driverId: driverId,
        driverName: driver.name,
        createdAt: DateTime.now(),
      ));

      return WorkflowResult.success('Workflow completed successfully');
    } catch (e) {
      return WorkflowResult.error('Workflow failed: $e');
    }
  }
}

class WorkflowResult {
  final bool success;
  final String message;
  
  const WorkflowResult.success(this.message) : success = true;
  const WorkflowResult.error(this.message) : success = false;
}