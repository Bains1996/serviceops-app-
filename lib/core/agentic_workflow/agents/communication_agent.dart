/// Communication Agent - Handles automated notifications and stakeholder communication

import 'package:uuid/uuid.dart';
import 'package:collection/collection.dart';
import '../../../models/load_model.dart';
import '../../../models/driver_model.dart';
import '../../../models/shipment_event_model.dart';
import '../../../models/activity_log_model.dart';
import '../../../services/database_service.dart';
import '../agent_types.dart';
import '../agent_registry.dart';

class CommunicationAgent extends BaseAgent {
  CommunicationAgent()
      : super(
          type: AgentType.communicationAgent,
          name: 'Communication Agent',
          description: 'Automates stakeholder notifications, check-ins, and status updates',
          capabilities: {
            AgentCapability.readLoads,
            AgentCapability.readDrivers,
            AgentCapability.readEvents,
            AgentCapability.sendNotification,
            AgentCapability.createEvent,
          },
          policyRules: [
            'respect_communication_preferences',
            'no_after_hours_non_critical',
          ],
        );

  @override
  Future<AgentResult> execute(AgentContext context) async {
    final actions = <AgentAction>[];
    final errors = <String>[];
    final now = DateTime.now();

    try {
      final loads = await DatabaseService.getLoads();
      final drivers = await DatabaseService.getDrivers(activeOnly: true);

      // 1. Automated check-ins for in-transit loads (every 4 hours)
      final inTransitLoads = loads.where((l) => l.status == LoadStatus.inTransit).toList();
      for (final load in inTransitLoads) {
        final events = await DatabaseService.getLoadEvents(load.id);
        final lastCheckIn = events
            .where((e) => e.eventType == 'check_in')
            .map((e) => e.createdAt)
            .fold<DateTime?>(null, (prev, curr) => prev == null || curr.isAfter(prev) ? curr : prev);

        if (lastCheckIn == null || now.difference(lastCheckIn).inHours >= 4) {
          final driver = load.assignedDriverId != null
              ? drivers.firstWhereOrNull((d) => d.id == load.assignedDriverId)
              : null;

          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'automated_check_in',
            parameters: {
              'loadId': load.id,
              'loadNumber': load.loadNumber,
              'driverId': driver?.id,
              'driverName': driver?.name,
              'driverPhone': driver?.phone,
              'checkInType': 'scheduled',
              'message': 'Automated check-in: Please confirm current status and ETA for ${load.loadNumber}',
            },
            priority: AgentPriority.low,
            decisionType: AgentDecisionType.autoExecute,
            rationale: 'Scheduled 4-hour check-in for in-transit load',
            affectedEntities: [load.id, if (driver != null) driver.id].whereType<String>().toList(),
          ));
        }
      }

      // 2. Pickup appointment reminders (1 hour before window)
      final assignedLoads = loads.where((l) => l.status == LoadStatus.assigned).toList();
      for (final load in assignedLoads) {
        final timeToPickup = load.pickupWindowStart.difference(now);
        if (timeToPickup.inMinutes > 0 && timeToPickup.inMinutes <= 60) {
          final driver = load.assignedDriverId != null
              ? drivers.firstWhereOrNull((d) => d.id == load.assignedDriverId)
              : null;

          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'pickup_reminder',
            parameters: {
              'loadId': load.id,
              'loadNumber': load.loadNumber,
              'driverId': driver?.id,
              'driverName': driver?.name,
              'driverPhone': driver?.phone,
              'pickupAddress': load.pickupAddress,
              'windowStart': load.pickupWindowStart.toIso8601String(),
              'minutesUntilWindow': timeToPickup.inMinutes,
              'message': 'Reminder: Pickup for ${load.loadNumber} in ${timeToPickup.inMinutes} min at ${load.pickupAddress}',
            },
            priority: AgentPriority.high,
            decisionType: AgentDecisionType.autoExecute,
            rationale: 'Pickup window starting within 1 hour',
            affectedEntities: [load.id, if (driver != null) driver.id].whereType<String>().toList(),
          ));
        }
      }

      // 3. Delivery appointment reminders (2 hours before window)
      final pickedUpLoads = loads.where((l) => l.status == LoadStatus.pickedUp).toList();
      for (final load in pickedUpLoads) {
        final timeToDelivery = load.deliveryWindowStart.difference(now);
        if (timeToDelivery.inMinutes > 0 && timeToDelivery.inMinutes <= 120) {
          final driver = load.assignedDriverId != null
              ? drivers.firstWhereOrNull((d) => d.id == load.assignedDriverId)
              : null;

          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'delivery_reminder',
            parameters: {
              'loadId': load.id,
              'loadNumber': load.loadNumber,
              'driverId': driver?.id,
              'driverName': driver?.name,
              'driverPhone': driver?.phone,
              'deliveryAddress': load.deliveryAddress,
              'windowStart': load.deliveryWindowStart.toIso8601String(),
              'minutesUntilWindow': timeToDelivery.inMinutes,
              'message': 'Reminder: Delivery for ${load.loadNumber} in ${timeToDelivery.inMinutes} min at ${load.deliveryAddress}',
            },
            priority: AgentPriority.high,
            decisionType: AgentDecisionType.autoExecute,
            rationale: 'Delivery window starting within 2 hours',
            affectedEntities: [load.id, if (driver != null) driver.id].whereType<String>().toList(),
          ));
        }
      }

      // 4. Customer status updates (configurable - e.g., at pickup and delivery)
      // Placeholder for customer notifications

      // 5. After-hours escalation handling
      final isAfterHours = now.hour < 6 || now.hour > 22;
      if (isAfterHours) {
        final criticalLoads = loads.where((l) =>
            (l.status == LoadStatus.inTransit || l.status == LoadStatus.pickedUp) &&
            l.deliveryWindowEnd.isBefore(now.add(const Duration(hours: 2)))
        ).toList();

        for (final load in criticalLoads) {
          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'after_hours_escalation',
            parameters: {
              'loadId': load.id,
              'loadNumber': load.loadNumber,
              'reason': 'Critical load near delivery window during after-hours',
              'escalateTo': 'on_call_manager',
            },
            priority: AgentPriority.critical,
            decisionType: AgentDecisionType.escalateToHuman,
            rationale: 'After-hours critical load requires human attention',
            affectedEntities: [load.id],
          ));
        }
      }

      // Execute auto actions
      final executedActions = <AgentAction>[];
      for (final action in actions.where((a) => a.decisionType == AgentDecisionType.autoExecute)) {
        // Check after-hours policy
        if (isAfterHours && action.priority != AgentPriority.high && action.priority != AgentPriority.critical) {
          continue; // Skip non-critical after hours
        }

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
        'Communication cycle completed. ${executedActions.length} notifications sent.',
        data: {
          'checkInsSent': actions.where((a) => a.actionName == 'automated_check_in').length,
          'pickupReminders': actions.where((a) => a.actionName == 'pickup_reminder').length,
          'deliveryReminders': actions.where((a) => a.actionName == 'delivery_reminder').length,
          'escalations': actions.where((a) => a.actionName == 'after_hours_escalation').length,
        },
        actions: executedActions,
      );
    } catch (e) {
      return AgentResult.errorResult('Communication agent failed: $e', errors: [e.toString()]);
    }
  }

  Future<AgentResult> _executeAction(AgentAction action) async {
    try {
      switch (action.actionName) {
        case 'automated_check_in':
        case 'pickup_reminder':
        case 'delivery_reminder':
          // Log communication event
          await DatabaseService.insertEvent(ShipmentEvent(
            id: const Uuid().v4(),
            loadId: action.parameters['loadId'],
            eventType: 'communication_sent',
            description: '${action.actionName}: ${action.parameters['message']}',
            createdAt: DateTime.now(),
          ));

          // Also log activity
          await DatabaseService.insertActivity(ActivityLogModel(
            id: const Uuid().v4(),
            type: ActivityType.systemEvent,
            title: 'Automated Notification Sent',
            description: action.parameters['message'],
            loadId: action.parameters['loadId'],
            loadNumber: action.parameters['loadNumber'],
            driverId: action.parameters['driverId'],
            driverName: action.parameters['driverName'],
            metadata: action.parameters,
            createdAt: DateTime.now(),
          ));

          return AgentResult.successResult('Notification logged and queued for delivery');

        case 'after_hours_escalation':
          await DatabaseService.insertActivity(ActivityLogModel(
            id: const Uuid().v4(),
            type: ActivityType.systemEvent,
            title: 'After-Hours Escalation',
            description: action.parameters['reason'],
            loadId: action.parameters['loadId'],
            loadNumber: action.parameters['loadNumber'],
            metadata: action.parameters,
            createdAt: DateTime.now(),
          ));
          return AgentResult.successResult('Escalation logged');

        default:
          return AgentResult.errorResult('Unknown action: ${action.actionName}');
      }
    } catch (e) {
      return AgentResult.errorResult('Action execution failed: $e');
    }
  }
}