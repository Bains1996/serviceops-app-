/// Capacity Optimizer Agent - Optimizes driver-load matching and route efficiency

import 'package:uuid/uuid.dart';
import 'package:collection/collection.dart';
import '../../../models/load_model.dart';
import '../../../models/driver_model.dart';
import '../../../services/database_service.dart';
import '../agent_types.dart';
import '../agent_registry.dart';

class CapacityOptimizerAgent extends BaseAgent {
  CapacityOptimizerAgent()
      : super(
          type: AgentType.capacityOptimizer,
          name: 'Capacity Optimizer',
          description: 'Optimizes fleet utilization through intelligent load-driver matching and route planning',
          capabilities: {
            AgentCapability.readLoads,
            AgentCapability.readDrivers,
            AgentCapability.readEvents,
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
      final loads = await DatabaseService.getLoads();
      final drivers = await DatabaseService.getDrivers(activeOnly: true);

      // 1. Find optimal matches for pending loads
      final pendingLoads = loads.where((l) => l.status == LoadStatus.pending).toList();
      final availableDrivers = drivers.where((d) => d.status == DriverStatus.available).toList();

      for (final load in pendingLoads) {
        final bestDriver = _findBestDriver(load, availableDrivers);
        if (bestDriver != null) {
          actions.add(AgentAction(
            id: const Uuid().v4(),
            agentType: type,
            actionName: 'propose_optimal_assignment',
            parameters: {
              'loadId': load.id,
              'loadNumber': load.loadNumber,
              'driverId': bestDriver.id,
              'driverName': bestDriver.name,
              'matchScore': _calculateMatchScore(load, bestDriver),
              'estimatedRevenue': load.rate,
              'emptyMiles': _estimateEmptyMiles(bestDriver, load),
            },
            priority: AgentPriority.medium,
            decisionType: AgentDecisionType.requireApproval,
            rationale: 'Optimal match based on location, hours, and equipment',
            affectedEntities: [load.id, bestDriver.id],
          ));
        }
      }

      // 2. Identify rebalancing opportunities (drivers far from next pickup)
      final assignedDrivers = drivers.where((d) => d.status == DriverStatus.onDuty || d.status == DriverStatus.driving).toList();
      for (final driver in assignedDrivers) {
        final currentLoad = loads.firstWhereOrNull((l) => l.assignedDriverId == driver.id);
        if (currentLoad != null && currentLoad.status == LoadStatus.inTransit) {
          // Check if driver will be far from home/base after delivery
          final distanceFromBase = _estimateDistanceFromBase(driver, currentLoad);
          if (distanceFromBase > 150) { // miles
            actions.add(AgentAction(
              id: const Uuid().v4(),
              agentType: type,
              actionName: 'rebalancing_recommendation',
              parameters: {
                'driverId': driver.id,
                'driverName': driver.name,
                'currentLoadId': currentLoad.id,
                'estimatedDeadheadMiles': distanceFromBase,
                'suggestion': 'Consider return load or reposition',
              },
              priority: AgentPriority.low,
              decisionType: AgentDecisionType.autoExecute,
              rationale: 'Driver will be far from base - proactive repositioning saves empty miles',
              affectedEntities: [driver.id, currentLoad.id],
            ));
          }
        }
      }

      // 3. Detect underutilized assets
      final offlineDrivers = drivers.where((d) => d.status == DriverStatus.offline && d.isActive).toList();
      if (offlineDrivers.isNotEmpty && pendingLoads.isNotEmpty) {
        actions.add(AgentAction(
          id: const Uuid().v4(),
          agentType: type,
          actionName: 'underutilized_capacity_alert',
          parameters: {
            'offlineDrivers': offlineDrivers.map((d) => d.name).join(', '),
            'pendingLoads': pendingLoads.length,
            'action': 'Contact offline drivers or reassign loads',
          },
          priority: AgentPriority.medium,
          decisionType: AgentDecisionType.escalateToHuman,
          rationale: 'Active drivers offline while loads pending',
          affectedEntities: [],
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
        'Capacity optimization completed. ${actions.length} recommendations generated.',
        data: {
          'assignmentsProposed': actions.where((a) => a.actionName == 'propose_optimal_assignment').length,
          'rebalancingOpportunities': actions.where((a) => a.actionName == 'rebalancing_recommendation').length,
        },
        actions: executedActions,
      );
    } catch (e) {
      return AgentResult.errorResult('Capacity optimizer failed: $e', errors: [e.toString()]);
    }
  }

  DriverModel? _findBestDriver(LoadModel load, List<DriverModel> drivers) {
    if (drivers.isEmpty) return null;

    // Score each driver
    var bestDriver = drivers.first;
    var bestScore = -1.0;

    for (final driver in drivers) {
      final score = _calculateMatchScore(load, driver);
      if (score > bestScore) {
        bestScore = score;
        bestDriver = driver;
      }
    }

    return bestScore > 0.3 ? bestDriver : null;
  }

  double _calculateMatchScore(LoadModel load, DriverModel driver) {
    double score = 0;

    // Hours availability (30% weight)
    if (driver.drivingHoursRemaining != null) {
      score += (driver.drivingHoursRemaining! / 11) * 0.3; // 11 hrs max
    }

    // Location proximity would go here (20% weight) - placeholder
    score += 0.15;

    // Equipment match (20% weight)
    if (load.equipmentType != null && driver.eldProvider != null) {
      score += 0.1;
    }

    // Historical performance (20% weight) - placeholder
    score += 0.1;

    // Load priority (10% weight)
    if (load.rate > 2500) score += 0.1;

    return score;
  }

  int _estimateEmptyMiles(DriverModel driver, LoadModel load) {
    // Simplified - would use actual location data
    if (driver.currentLat != null && driver.currentLng != null) {
      // Rough calculation
      return 50; // placeholder
    }
    return 100;
  }

  int _estimateDistanceFromBase(DriverModel driver, LoadModel load) {
    // Would calculate actual distance from driver's home base to delivery
    return 200; // placeholder
  }

  Future<AgentResult> _executeAction(AgentAction action) async {
    // Most capacity optimizer actions are recommendations requiring approval
    return AgentResult.successResult('Recommendation logged for review');
  }
}