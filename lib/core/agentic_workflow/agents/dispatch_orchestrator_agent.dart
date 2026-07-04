/// Dispatch Orchestrator Agent - Main coordinator for dispatch operations

import 'package:uuid/uuid.dart';
import '../../../models/load_model.dart';
import '../../../models/driver_model.dart';
import '../../../models/ai_dispatch_plan_model.dart';
import '../../../services/database_service.dart';
import '../../../services/dispatch_ai_service.dart';
import '../agent_types.dart';
import '../agent_registry.dart';

class DispatchOrchestratorAgent extends BaseAgent {
  final DispatchAiService _aiService = DispatchAiService();

  DispatchOrchestratorAgent()
      : super(
          type: AgentType.dispatchOrchestrator,
          name: 'Dispatch Orchestrator',
          description: 'Coordinates load-to-driver assignments, monitors SLA windows, and optimizes fleet utilization',
          capabilities: {
            AgentCapability.readLoads,
            AgentCapability.readDrivers,
            AgentCapability.readEvents,
            AgentCapability.writeLoadStatus,
            AgentCapability.writeDriverStatus,
            AgentCapability.assignDriver,
            AgentCapability.generatePlan,
            AgentCapability.analyzeRisk,
          },
          policyRules: [
            'require_approval_for_cost_impact',
            'require_approval_for_customer_impact',
          ],
        );

  @override
  Future<AgentResult> execute(AgentContext context) async {
    final actions = <AgentAction>[];
    final errors = <String>[];

    try {
      // 1. Get current operational state
      final loads = await DatabaseService.getLoads();
      final drivers = await DatabaseService.getDrivers(activeOnly: true);

      // 2. Identify pending loads needing assignment
      final pendingLoads = loads.where((l) => l.status == LoadStatus.pending).toList();
      final availableDrivers = drivers.where((d) => d.status == DriverStatus.available).toList();

      // 3. Generate AI dispatch plan
      final aiResult = await _aiService.generatePlan(
        loads: loads,
        drivers: drivers,
        companyName: context.metadata['companyName'] ?? 'Dispatch Company',
        operatorPrompt: context.metadata['operatorPrompt'] ?? 'Optimize dispatch for on-time performance and revenue',
      );

      // 4. Process AI recommendations into actions
      for (final rec in aiResult.plan.recommendations) {
        if (rec.priority == 'HIGH' && rec.action.contains('Assign')) {
          final action = await _createAssignmentAction(rec, pendingLoads, availableDrivers);
          if (action != null) {
            actions.add(action);
          }
        }
      }

      // 5. Check for SLA risks on in-transit loads
      final slaActions = await _checkSlaRisks(loads, drivers);
      actions.addAll(slaActions);

      // 6. Execute auto-approved actions
      final executedActions = <AgentAction>[];
      for (final action in actions) {
        if (action.decisionType == AgentDecisionType.autoExecute && validateAction(action, context)) {
          final result = await _executeAction(action);
          if (result.success) {
            executedActions.add(action);
          } else {
            errors.add('Failed to execute ${action.actionName}: ${result.message}');
          }
        }
      }

      return AgentResult.successResult(
        'Dispatch orchestration completed. ${executedActions.length} actions executed, ${actions.length - executedActions.length} pending approval.',
        data: {
          'totalRecommendations': aiResult.plan.recommendations.length,
          'actionsProposed': actions.length,
          'actionsExecuted': executedActions.length,
          'pendingApproval': actions.where((a) => a.decisionType == AgentDecisionType.requireApproval).length,
        },
        actions: executedActions,
      );
    } catch (e) {
      return AgentResult.errorResult('Dispatch orchestration failed: $e', errors: [e.toString()]);
    }
  }

  Future<AgentAction?> _createAssignmentAction(
    AiRecommendation rec,
    List<LoadModel> pendingLoads,
    List<DriverModel> availableDrivers,
  ) async {
    if (pendingLoads.isEmpty || availableDrivers.isEmpty) return null;

    final load = pendingLoads.first;
    final driver = availableDrivers.first;

    return AgentAction(
      id: const Uuid().v4(),
      agentType: type,
      actionName: 'assign_driver_to_load',
      parameters: {
        'loadId': load.id,
        'loadNumber': load.loadNumber,
        'driverId': driver.id,
        'driverName': driver.name,
        'estimatedCost': 0, // No direct cost for assignment
        'customerImpact': true,
      },
      priority: AgentPriority.high,
      decisionType: AgentDecisionType.requireApproval,
      rationale: rec.rationale,
      affectedEntities: [load.id, driver.id],
    );
  }

  Future<List<AgentAction>> _checkSlaRisks(
    List<LoadModel> loads,
    List<DriverModel> drivers,
  ) async {
    final actions = <AgentAction>[];
    final now = DateTime.now();

    for (final load in loads.where((l) => l.status == LoadStatus.inTransit || l.status == LoadStatus.pickedUp)) {
      final pickupWindowEnd = load.pickupWindowEnd;
      final deliveryWindowEnd = load.deliveryWindowEnd;

      // Check pickup window
      if (load.status == LoadStatus.assigned && now.isAfter(pickupWindowEnd)) {
        actions.add(AgentAction(
          id: const Uuid().v4(),
          agentType: type,
          actionName: 'pickup_window_breach',
          parameters: {
            'loadId': load.id,
            'loadNumber': load.loadNumber,
            'breachType': 'pickup',
            'minutesLate': now.difference(pickupWindowEnd).inMinutes,
          },
          priority: AgentPriority.critical,
          decisionType: AgentDecisionType.escalateToHuman,
          rationale: 'Pickup window missed - customer SLA breach imminent',
          affectedEntities: [load.id],
        ));
      }

      // Check delivery window
      if (load.status == LoadStatus.inTransit && now.isAfter(deliveryWindowEnd)) {
        actions.add(AgentAction(
          id: const Uuid().v4(),
          agentType: type,
          actionName: 'delivery_window_breach',
          parameters: {
            'loadId': load.id,
            'loadNumber': load.loadNumber,
            'breachType': 'delivery',
            'minutesLate': now.difference(deliveryWindowEnd).inMinutes,
          },
          priority: AgentPriority.critical,
          decisionType: AgentDecisionType.escalateToHuman,
          rationale: 'Delivery window missed - customer SLA breach',
          affectedEntities: [load.id],
        ));
      }

      // Proactive risk - window closing in 60 minutes
      if (load.status == LoadStatus.inTransit &&
          now.add(const Duration(minutes: 60)).isAfter(deliveryWindowEnd)) {
        actions.add(AgentAction(
          id: const Uuid().v4(),
          agentType: type,
          actionName: 'delivery_risk_escalation',
          parameters: {
            'loadId': load.id,
            'loadNumber': load.loadNumber,
            'minutesRemaining': deliveryWindowEnd.difference(now).inMinutes,
          },
          priority: AgentPriority.high,
          decisionType: AgentDecisionType.requireApproval,
          rationale: 'Delivery window closing - proactive check-in recommended',
          affectedEntities: [load.id],
        ));
      }
    }

    return actions;
  }

  Future<AgentResult> _executeAction(AgentAction action) async {
    try {
      switch (action.actionName) {
        case 'assign_driver_to_load':
          await DatabaseService.assignDriverToLoad(
            action.parameters['loadId'],
            action.parameters['driverId'],
            action.parameters['driverName'],
          );
          await DatabaseService.updateDriverStatus(
            action.parameters['driverId'],
            DriverStatus.onDuty,
          );
          return AgentResult.successResult('Driver assigned to load');

        default:
          return AgentResult.errorResult('Unknown action: ${action.actionName}');
      }
    } catch (e) {
      return AgentResult.errorResult('Action execution failed: $e');
    }
  }
}