/// Exception Handler Agent - Detects and resolves operational exceptions

import 'package:uuid/uuid.dart';
import '../../../models/load_model.dart';
import '../../../models/driver_model.dart';
import '../../../models/shipment_event_model.dart';
import '../../../services/database_service.dart';
import '../agent_types.dart';
import '../agent_registry.dart';

class ExceptionHandlerAgent extends BaseAgent {
  ExceptionHandlerAgent()
      : super(
          type: AgentType.exceptionHandler,
          name: 'Exception Handler',
          description: 'Detects operational exceptions (delays, missed windows, capacity gaps) and proposes resolutions',
          capabilities: {
            AgentCapability.readLoads,
            AgentCapability.readDrivers,
            AgentCapability.readEvents,
            AgentCapability.writeLoadStatus,
            AgentCapability.createEvent,
            AgentCapability.sendNotification,
            AgentCapability.requestApproval,
            AgentCapability.analyzeRisk,
          },
          policyRules: [
            'require_approval_for_customer_impact',
            'max_actions_per_hour',
          ],
        );

  @override
  Future<AgentResult> execute(AgentContext context) async {
    final actions = <AgentAction>[];
    final errors = <String>[];

    try {
      final loads = await DatabaseService.getLoads();
      final drivers = await DatabaseService.getDrivers(activeOnly: true);
      final now = DateTime.now();

      // 1. Detect delayed pickups (assigned but past pickup window start)
      final delayedPickups = loads.where((l) =>
          l.status == LoadStatus.assigned &&
          now.isAfter(l.pickupWindowStart) &&
          now.isBefore(l.pickupWindowEnd.add(const Duration(hours: 2)))
      ).toList();

      for (final load in delayedPickups) {
        final driver = drivers.firstWhereOrNull((d) => d.id == load.assignedDriverId);
        actions.add(AgentAction(
          id: const Uuid().v4(),
          agentType: type,
          actionName: 'delayed_pickup_alert',
          parameters: {
            'loadId': load.id,
            'loadNumber': load.loadNumber,
            'driverId': driver?.id,
            'driverName': driver?.name,
            'minutesDelayed': now.difference(load.pickupWindowStart).inMinutes,
            'pickupAddress': load.pickupAddress,
          },
          priority: AgentPriority.high,
          decisionType: AgentDecisionType.autoExecute,
          rationale: 'Driver delayed at pickup - automated check-in sent',
          affectedEntities: [load.id, if (driver != null) driver.id].whereType<String>().toList(),
        ));
      }

      // 2. Detect capacity gaps (pending loads > available drivers)
      final pendingCount = loads.where((l) => l.status == LoadStatus.pending).length;
      final availableCount = drivers.where((d) => d.status == DriverStatus.available).length;

      if (pendingCount > availableCount) {
        actions.add(AgentAction(
          id: const Uuid().v4(),
          agentType: type,
          actionName: 'capacity_gap_alert',
          parameters: {
            'pendingLoads': pendingCount,
            'availableDrivers': availableCount,
            'gap': pendingCount - availableCount,
          },
          priority: AgentPriority.high,
          decisionType: AgentDecisionType.escalateToHuman,
          rationale: 'More pending loads than available drivers - capacity shortfall',
          affectedEntities: [],
        ));
      }

      // 3. Detect driver hours violations
      for (final driver in drivers) {
        if (driver.drivingHoursRemaining != null && driver.drivingHoursRemaining! <= 1) {
          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'hours_of_service_warning',
            parameters: {
              'driverId': driver.id,
              'driverName': driver.name,
              'hoursRemaining': driver.drivingHoursRemaining,
            },
            priority: AgentPriority.high,
            decisionType: AgentDecisionType.autoExecute,
            rationale: 'Driver approaching HOS limit - requires rest or reassignment',
            affectedEntities: [driver.id],
          ));
        }
      }

      // 4. Detect stale in-transit loads (no update > 4 hours)
      final staleLoads = loads.where((l) =>
          l.status == LoadStatus.inTransit &&
          l.updatedAt.add(const Duration(hours: 4)).isBefore(now)
      ).toList();

      for (final load in staleLoads) {
        actions.add(AgentAction(
          id: const Uuid().v4(),
          agentType: type,
          actionName: 'stale_in_transit_check',
          parameters: {
            'loadId': load.id,
            'loadNumber': load.loadNumber,
            'hoursSinceUpdate': now.difference(load.updatedAt).inHours,
          },
          priority: AgentPriority.medium,
          decisionType: AgentDecisionType.requireApproval,
          rationale: 'Load in transit with no updates - verify driver status',
          affectedEntities: [load.id],
        ));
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
        'Exception scan completed. ${executedActions.length} auto-actions executed, ${actions.length - executedActions.length} require review.',
        data: {
          'exceptionsFound': actions.length,
          'autoResolved': executedActions.length,
          'requiresApproval': actions.where((a) => a.decisionType == AgentDecisionType.requireApproval).length,
          'escalated': actions.where((a) => a.decisionType == AgentDecisionType.escalateToHuman).length,
        },
        actions: executedActions,
      );
    } catch (e) {
      return AgentResult.errorResult('Exception handler failed: $e', errors: [e.toString()]);
    }
  }

  Future<AgentResult> _executeAction(AgentAction action) async {
    try {
      switch (action.actionName) {
        case 'delayed_pickup_alert':
          // Create shipment event for the delay
          await DatabaseService.insertEvent(ShipmentEvent(
            id: const Uuid().v4(),
            loadId: action.parameters['loadId'],
            eventType: 'delayed_pickup',
            description: 'Automated delay detection: ${action.parameters['minutesDelayed']} min late',
            createdAt: DateTime.now(),
          ));
          return AgentResult.successResult('Delay event logged');

        case 'hours_of_service_warning':
          await DatabaseService.insertEvent(ShipmentEvent(
            id: const Uuid().v4(),
            loadId: '', // No specific load
            eventType: 'hos_warning',
            description: 'Driver ${action.parameters['driverName']} has ${action.parameters['hoursRemaining']} hours remaining',
            createdAt: DateTime.now(),
          ));
          return AgentResult.successResult('HOS warning logged');

        default:
          return AgentResult.errorResult('Unknown action: ${action.actionName}');
      }
    } catch (e) {
      return AgentResult.errorResult('Action execution failed: $e');
    }
  }
}

/// Extension for firstWhereOrNull
extension IterableExtension<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}