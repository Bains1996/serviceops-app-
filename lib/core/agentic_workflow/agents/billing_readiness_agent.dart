/// Billing Readiness Agent - Ensures POD and documentation completeness for invoicing

import 'package:uuid/uuid.dart';
import '../../../models/load_model.dart';
import '../../../models/shipment_event_model.dart';
import '../../../models/activity_log_model.dart';
import '../../../services/database_service.dart';
import '../agent_types.dart';
import '../agent_registry.dart';

class BillingReadinessAgent extends BaseAgent {
  BillingReadinessAgent()
      : super(
          type: AgentType.billingReadiness,
          name: 'Billing Readiness Agent',
          description: 'Validates proof of delivery completeness and prepares billing packets',
          capabilities: {
            AgentCapability.readLoads,
            AgentCapability.readEvents,
            AgentCapability.extractPOD,
            AgentCapability.createEvent,
            AgentCapability.sendNotification,
            AgentCapability.requestApproval,
          },
          policyRules: [
            'require_approval_for_customer_impact',
          ],
        );

  @override
  Future<AgentResult> execute(AgentContext context) async {
    final actions = <AgentAction>[];
    final errors = <String>[];

    try {
      final loads = await DatabaseService.getLoads();
      final now = DateTime.now();

      // 1. Check recently delivered loads for POD completeness
      final deliveredLoads = loads.where((l) =>
          l.status == LoadStatus.delivered &&
          l.updatedAt.add(const Duration(hours: 24)).isAfter(now)
      ).toList();

      for (final load in deliveredLoads) {
        final events = await DatabaseService.getLoadEvents(load.id);
        final podEvents = events.where((e) => e.eventType == 'pod_received' || e.eventType == 'delivery_confirmed').toList();
        final hasSignedPOD = podEvents.any((e) => e.photoUrl != null && e.photoUrl!.isNotEmpty);
        final hasDriverSignature = podEvents.any((e) => e.description?.toLowerCase().contains('signed') ?? false);
        final hasReceiverSignature = podEvents.any((e) => e.description?.toLowerCase().contains('receiver') ?? false);

        final missingFields = <String>[];
        if (!hasSignedPOD) missingFields.add('Signed POD document');
        if (!hasDriverSignature) missingFields.add('Driver signature');
        if (!hasReceiverSignature) missingFields.add('Receiver signature');
        if (load.weight > 0 && load.weight < 10000) missingFields.add('Weight ticket'); // Example threshold

        if (missingFields.isNotEmpty) {
          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'incomplete_billing_packet',
            parameters: {
              'loadId': load.id,
              'loadNumber': load.loadNumber,
              'missingFields': missingFields,
              'daysSinceDelivery': now.difference(load.updatedAt).inDays,
              'rate': load.rate,
            },
            priority: missingFields.length > 2 ? AgentPriority.high : AgentPriority.medium,
            decisionType: AgentDecisionType.requireApproval,
            rationale: 'Delivered load missing ${missingFields.length} billing document(s) - will delay invoicing',
            affectedEntities: [load.id],
          ));
        }
      }

      // 2. Detect loads stuck in "delivered" without billing action > 48 hours
      final staleBilling = loads.where((l) =>
          l.status == LoadStatus.delivered &&
          l.updatedAt.add(const Duration(hours: 48)).isBefore(now)
      ).toList();

      for (final load in staleBilling) {
        actions.add(AgentAction(
          id: const Uuid().v4(),
          agentType: type,
          actionName: 'billing_follow_up_required',
          parameters: {
            'loadId': load.id,
            'loadNumber': load.loadNumber,
            'daysSinceDelivery': now.difference(load.updatedAt).inDays,
            'rate': load.rate,
          },
          priority: AgentPriority.medium,
          decisionType: AgentDecisionType.autoExecute,
          rationale: 'Load delivered >48hrs ago - billing team follow-up needed',
          affectedEntities: [load.id],
        ));
      }

      // 3. Check for rate confirmation discrepancies
      final assignedLoads = loads.where((l) => l.status == LoadStatus.assigned || l.status == LoadStatus.pickedUp).toList();
      for (final load in assignedLoads) {
        // Placeholder for rate con verification
        if (load.rate == 0) {
          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'missing_rate_confirmation',
            parameters: {
              'loadId': load.id,
              'loadNumber': load.loadNumber,
              'customerName': load.customerName,
            },
            priority: AgentPriority.high,
            decisionType: AgentDecisionType.escalateToHuman,
            rationale: 'Load assigned without rate confirmation - revenue at risk',
            affectedEntities: [load.id],
          ));
        }
      }

      // Execute auto actions
      final executedActions = <AgentAction>[];
      for (final action in actions.where((a) => a.decisionType == AgentDecisionType.autoExecute)) {
        if (validateAction(action, context)) {
          final result = await _executeAction(action);
          if (result.success) {
            executedActions.add(action);
          } else {
            errors.add('Failed: ${action.actionName} - ${result.message}');
          }
        }
      }

      return AgentResult.successResult(
        'Billing readiness check completed. ${executedActions.length} auto-actions executed.',
        data: {
          'loadsChecked': deliveredLoads.length + staleBilling.length,
          'incompletePackets': actions.where((a) => a.actionName == 'incomplete_billing_packet').length,
          'staleBilling': staleBilling.length,
          'missingRateCons': actions.where((a) => a.actionName == 'missing_rate_confirmation').length,
        },
        actions: executedActions,
      );
    } catch (e) {
      return AgentResult.errorResult('Billing readiness agent failed: $e', errors: [e.toString()]);
    }
  }

  Future<AgentResult> _executeAction(AgentAction action) async {
    try {
      switch (action.actionName) {
        case 'billing_follow_up_required':
          // Create activity log for billing team
          await DatabaseService.insertActivity(ActivityLogModel(
            id: const Uuid().v4(),
            type: ActivityType.systemEvent,
            title: 'Billing Follow-up Required',
            description: 'Load ${action.parameters['loadNumber']} delivered ${action.parameters['daysSinceDelivery']} days ago',
            loadId: action.parameters['loadId'],
            loadNumber: action.parameters['loadNumber'],
            createdAt: DateTime.now(),
          ));
          return AgentResult.successResult('Billing follow-up task created');

        default:
          return AgentResult.errorResult('Unknown action: ${action.actionName}');
      }
    } catch (e) {
      return AgentResult.errorResult('Action execution failed: $e');
    }
  }
}