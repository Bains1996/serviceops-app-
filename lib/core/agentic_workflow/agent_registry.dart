/// Base agent class and agent registry for the agentic workflow system

import 'package:flutter/foundation.dart';
import 'agent_types.dart';

abstract class BaseAgent {
  final AgentType type;
  final String name;
  final String description;
  final Set<AgentCapability> capabilities;
  final List<String> policyRules;

  BaseAgent({
    required this.type,
    required this.name,
    required this.description,
    required this.capabilities,
    this.policyRules = const [],
  });

  /// Main execution method - each agent implements its logic here
  Future<AgentResult> execute(AgentContext context);

  /// Check if agent can perform an action based on capabilities
  bool canPerform(AgentCapability capability) => capabilities.contains(capability);

  /// Validate action against policy rules
  bool validateAction(AgentAction action, AgentContext context) {
    for (final rule in policyRules) {
      if (!_evaluateRule(rule, action, context)) {
        return false;
      }
    }
    return true;
  }

  bool _evaluateRule(String rule, AgentAction action, AgentContext context) {
    // Simple rule evaluation - can be extended with a proper rule engine
    switch (rule) {
      case 'require_approval_for_cost_impact':
        return action.decisionType != AgentDecisionType.autoExecute ||
            action.parameters['estimatedCost'] == null ||
            (action.parameters['estimatedCost'] as num) < 500;
      case 'require_approval_for_customer_impact':
        return action.decisionType != AgentDecisionType.autoExecute ||
            action.parameters['customerImpact'] != true;
      case 'max_actions_per_hour':
        // Would check rate limiting in real implementation
        return true;
      default:
        return true;
    }
  }

  /// Get current state snapshot for debugging/monitoring
  Map<String, dynamic> getStateSnapshot() => {
        'type': type.name,
        'name': name,
        'capabilities': capabilities.map((c) => c.name).toList(),
      };
}

class AgentRegistry {
  static final AgentRegistry _instance = AgentRegistry._internal();
  factory AgentRegistry() => _instance;
  AgentRegistry._internal();

  final Map<AgentType, BaseAgent> _agents = {};
  final List<AgentExecutionRecord> _executionHistory = [];

  void register(BaseAgent agent) {
    _agents[agent.type] = agent;
    debugPrint('Agent registered: ${agent.name} (${agent.type.name})');
  }

  BaseAgent? get(AgentType type) => _agents[type];

  List<BaseAgent> getAll() => _agents.values.toList();

  BaseAgent? getByName(String name) {
    try {
      return _agents.values.firstWhere((a) => a.name == name);
    } catch (_) {
      return null;
    }
  }

  Future<AgentResult> executeAgent(
    AgentType type,
    AgentContext context, {
    String? triggeredBy,
  }) async {
    final agent = _agents[type];
    if (agent == null) {
      return AgentResult.errorResult('Agent not found: ${type.name}');
    }

    final startTime = DateTime.now();
    AgentResult result;

    try {
      result = await agent.execute(context);
    } catch (e, stackTrace) {
      debugPrint('Agent execution error: $e\n$stackTrace');
      result = AgentResult.errorResult('Agent execution failed: $e');
    }

    final record = AgentExecutionRecord(
      id: _generateId(),
      agentType: type,
      agentName: agent.name,
      context: context.toMap(),
      result: result,
      triggeredBy: triggeredBy,
      startedAt: startTime,
      completedAt: DateTime.now(),
    );

    _executionHistory.add(record);
    if (_executionHistory.length > 1000) {
      _executionHistory.removeAt(0);
    }

    return result;
  }

  List<AgentExecutionRecord> getHistory({AgentType? type, int limit = 50}) {
    var history = _executionHistory;
    if (type != null) {
      history = history.where((r) => r.agentType == type).toList();
    }
    return history.reversed.take(limit).toList();
  }

  String _generateId() => DateTime.now().millisecondsSinceEpoch.toString();
}

class AgentExecutionRecord {
  final String id;
  final AgentType agentType;
  final String agentName;
  final Map<String, dynamic> context;
  final AgentResult result;
  final String? triggeredBy;
  final DateTime startedAt;
  final DateTime completedAt;

  AgentExecutionRecord({
    required this.id,
    required this.agentType,
    required this.agentName,
    required this.context,
    required this.result,
    this.triggeredBy,
    required this.startedAt,
    required this.completedAt,
  });

  Duration get duration => completedAt.difference(startedAt);

  Map<String, dynamic> toMap() => {
        'id': id,
        'agentType': agentType.name,
        'agentName': agentName,
        'context': context,
        'success': result.success,
        'message': result.message,
        'executedActions': result.executedActions.map((a) => a.toMap()).toList(),
        'errors': result.errors,
        'triggeredBy': triggeredBy,
        'startedAt': startedAt.toIso8601String(),
        'completedAt': completedAt.toIso8601String(),
        'durationMs': duration.inMilliseconds,
      };
}