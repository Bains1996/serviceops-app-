import '../core/workflow_engine.dart';

class WorkflowRegistry {
  static Future<WorkflowResult> executeUnloadedWorkflow({
    required String driverId,
    required String loadId,
  }) {
    return WorkflowEngine.executeUnloadedWorkflow(
      driverId: driverId,
      loadId: loadId,
    );
  }
}