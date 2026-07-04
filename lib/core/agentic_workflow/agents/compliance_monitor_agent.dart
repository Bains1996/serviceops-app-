/// Compliance Monitor Agent - HOS, licensing, insurance, and regulatory compliance

import 'package:uuid/uuid.dart';
import 'package:collection/collection.dart';
import '../../../models/driver_model.dart';
import '../../../models/load_model.dart';
import '../../../models/activity_log_model.dart';
import '../../../services/database_service.dart';
import '../agent_types.dart';
import '../agent_registry.dart';

class ComplianceMonitorAgent extends BaseAgent {
  ComplianceMonitorAgent()
      : super(
          type: AgentType.complianceMonitor,
          name: 'Compliance Monitor Agent',
          description: 'Monitors HOS, licensing, insurance, and regulatory compliance',
          capabilities: {
            AgentCapability.readDrivers,
            AgentCapability.readLoads,
            AgentCapability.sendNotification,
            AgentCapability.requestApproval,
          },
          policyRules: [
            'require_approval_for_customer_impact',
            'escalate_safety_violations',
          ],
        );

  @override
  Future<AgentResult> execute(AgentContext context) async {
    final actions = <AgentAction>[];
    final errors = <String>[];
    final now = DateTime.now();

    try {
      final drivers = await DatabaseService.getDrivers(activeOnly: true);
      final loads = await DatabaseService.getLoads();

      // 1. HOS Violations - driving hours exceeding limits
      for (final driver in drivers) {
        if (driver.drivingHoursToday != null && driver.drivingHoursToday! > 11) {
          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'hos_violation_driving_limit',
            parameters: {
              'driverId': driver.id,
              'driverName': driver.name,
              'hoursDriven': driver.drivingHoursToday,
              'limit': 11,
              'violationType': 'DAILY_LIMIT_EXCEEDED',
            },
            priority: AgentPriority.critical,
            decisionType: AgentDecisionType.escalateToHuman,
            rationale: 'Driver exceeded 11-hour driving limit - immediate safety concern',
            affectedEntities: [driver.id],
          ));
        }

        // 14-hour on-duty limit
        if (driver.drivingHoursRemaining != null && driver.drivingHoursRemaining! < 0) {
          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'hos_violation_on_duty_limit',
            parameters: {
              'driverId': driver.id,
              'driverName': driver.name,
              'hoursRemaining': driver.drivingHoursRemaining,
              'violationType': 'ON_DUTY_LIMIT_EXCEEDED',
            },
            priority: AgentPriority.high,
            decisionType: AgentDecisionType.escalateToHuman,
            rationale: 'Driver exceeded 14-hour on-duty window',
            affectedEntities: [driver.id],
          ));
        }

        // 60/70 hour weekly limit (simplified)
        if (driver.totalMilesThisWeek != null && driver.totalMilesThisWeek! > 3000) {
          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'hos_weekly_limit_warning',
            parameters: {
              'driverId': driver.id,
              'driverName': driver.name,
              'weeklyMiles': driver.totalMilesThisWeek,
            },
            priority: AgentPriority.medium,
            decisionType: AgentDecisionType.autoExecute,
            rationale: 'High weekly mileage - monitor for 60/70 hour limit',
            affectedEntities: [driver.id],
          ));
        }
      }

      // 2. License Expirations
      for (final driver in drivers) {
        if (driver.licenseExpiry != null) {
          final daysUntilExpiry = driver.licenseExpiry!.difference(now).inDays;
          if (daysUntilExpiry < 0) {
            actions.add(AgentAction(
              id: const Uuid().v4(),
              agentType: type,
              actionName: 'license_expired',
              parameters: {
                'driverId': driver.id,
                'driverName': driver.name,
                'licenseNumber': driver.licenseNumber,
                'expiryDate': driver.licenseExpiry!.toIso8601String(),
                'daysOverdue': -daysUntilExpiry,
              },
              priority: AgentPriority.critical,
              decisionType: AgentDecisionType.escalateToHuman,
              rationale: 'Driver license EXPIRED - cannot legally operate',
              affectedEntities: [driver.id],
            ));
          } else if (daysUntilExpiry <= 30) {
            actions.add(AgentAction(
              id: const Uuid().v4(),
              agentType: type,
              actionName: 'license_expiring_soon',
              parameters: {
                'driverId': driver.id,
                'driverName': driver.name,
                'daysUntilExpiry': daysUntilExpiry,
              },
              priority: daysUntilExpiry <= 7 ? AgentPriority.high : AgentPriority.medium,
              decisionType: AgentDecisionType.autoExecute,
              rationale: 'License expires in $daysUntilExpiry days',
              affectedEntities: [driver.id],
            ));
          }
        }
      }

      // 3. Insurance Expirations (company level)
      // Would check company model for insurance expiry

      // 4. ELD Compliance - drivers without ELD data for active loads
      final activeLoads = loads.where((l) =>
          l.status == LoadStatus.assigned ||
          l.status == LoadStatus.pickedUp ||
          l.status == LoadStatus.inTransit
      ).toList();

      for (final load in activeLoads) {
        if (load.assignedDriverId != null) {
          final driver = drivers.firstWhereOrNull((d) => d.id == load.assignedDriverId);
          if (driver != null) {
            if (driver.eldProvider == null || driver.eldId == null) {
              actions.add(AgentAction(
                id: const Uuid().v4(),
                agentType: type,
                actionName: 'eld_not_configured',
                parameters: {
                  'driverId': driver.id,
                  'driverName': driver.name,
                  'loadId': load.id,
                  'loadNumber': load.loadNumber,
                },
                priority: AgentPriority.high,
                decisionType: AgentDecisionType.requireApproval,
                rationale: 'Active load driver missing ELD configuration - compliance risk',
                affectedEntities: [driver.id, load.id],
              ));
            }

            // Check for stale location (no ELD ping > 4 hours)
            if (driver.lastLocationUpdate != null) {
              final hoursSinceUpdate = now.difference(driver.lastLocationUpdate!).inHours;
              if (hoursSinceUpdate > 4) {
                actions.add(AgentAction(
                  id: const Uuid().v4(),
                  agentType: type,
                  actionName: 'eld_stale_location',
                  parameters: {
                    'driverId': driver.id,
                    'driverName': driver.name,
                    'hoursSinceUpdate': hoursSinceUpdate,
                    'loadId': load.id,
                    'loadNumber': load.loadNumber,
                  },
                  priority: AgentPriority.medium,
                  decisionType: AgentDecisionType.autoExecute,
                  rationale: 'No ELD location update for $hoursSinceUpdate hours',
                  affectedEntities: [driver.id, load.id],
                ));
              }
            }
          }
        }
      }

      // 5. Vehicle Inspection (DVIR) - placeholder
      // Would check for recent DVIR submissions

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
        'Compliance check completed. ${executedActions.length} auto-actions executed.',
        data: {
          'driversChecked': drivers.length,
          'loadsChecked': activeLoads.length,
          'criticalViolations': actions.where((a) => a.priority == AgentPriority.critical).length,
          'warnings': actions.where((a) => a.priority == AgentPriority.medium).length,
        },
        actions: executedActions,
      );
    } catch (e) {
      return AgentResult.errorResult('Compliance monitor failed: $e', errors: [e.toString()]);
    }
  }

  Future<AgentResult> _executeAction(AgentAction action) async {
    try {
      switch (action.actionName) {
        case 'hos_weekly_limit_warning':
        case 'license_expiring_soon':
        case 'eld_stale_location':
          // Log compliance notification
          await DatabaseService.insertActivity(ActivityLogModel(
            id: const Uuid().v4(),
            type: ActivityType.systemEvent,
            title: 'Compliance Alert: ${action.actionName}',
            description: action.rationale,
            driverId: action.parameters['driverId'],
            driverName: action.parameters['driverName'],
            loadId: action.parameters['loadId'],
            loadNumber: action.parameters['loadNumber'],
            metadata: action.parameters,
            createdAt: DateTime.now(),
          ));
          return AgentResult.successResult('Compliance notification logged');

        default:
          return AgentResult.errorResult('Unknown action: ${action.actionName}');
      }
    } catch (e) {
      return AgentResult.errorResult('Action execution failed: $e');
    }
  }
}