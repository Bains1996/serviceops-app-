/// Agent types and base definitions for the agentic workflow system

enum AgentType {
  dispatchOrchestrator,
  exceptionHandler,
  capacityOptimizer,
  billingReadiness,
  complianceMonitor,
  communicationAgent,
}

enum AgentCapability {
  readLoads,
  readDrivers,
  readEvents,
  writeLoadStatus,
  writeDriverStatus,
  assignDriver,
  createEvent,
  sendNotification,
  requestApproval,
  generatePlan,
  analyzeRisk,
  extractPOD,
}

enum AgentPriority { low, medium, high, critical }

enum AgentDecisionType {
  autoExecute,
  requireApproval,
  escalateToHuman,
  defer,
}

class AgentContext {
  final String companyId;
  final String? userId;
  final Map<String, dynamic> metadata;
  final DateTime timestamp;

  AgentContext({
    required this.companyId,
    this.userId,
    this.metadata = const {},
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'companyId': companyId,
        'userId': userId,
        'metadata': metadata,
        'timestamp': timestamp.toIso8601String(),
      };
}

class AgentAction {
  final String id;
  final AgentType agentType;
  final String actionName;
  final Map<String, dynamic> parameters;
  final AgentPriority priority;
  final AgentDecisionType decisionType;
  final String rationale;
  final List<String> affectedEntities;
  final DateTime createdAt;
  final String? approvalId;

  AgentAction({
    required this.id,
    required this.agentType,
    required this.actionName,
    required this.parameters,
    required this.priority,
    required this.decisionType,
    required this.rationale,
    required this.affectedEntities,
    DateTime? createdAt,
    this.approvalId,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'agentType': agentType.name,
        'actionName': actionName,
        'parameters': parameters,
        'priority': priority.name,
        'decisionType': decisionType.name,
        'rationale': rationale,
        'affectedEntities': affectedEntities,
        'createdAt': createdAt.toIso8601String(),
        'approvalId': approvalId,
      };
}

class AgentResult {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;
  final List<AgentAction> executedActions;
  final List<String> errors;

  AgentResult({
    required this.success,
    required this.message,
    this.data,
    this.executedActions = const [],
    this.errors = const [],
  });

  static AgentResult successResult(String message, {Map<String, dynamic>? data, List<AgentAction> actions = const []}) {
    return AgentResult(success: true, message: message, data: data, executedActions: actions);
  }

  static AgentResult errorResult(String message, {List<String> errors = const [], List<AgentAction> actions = const []}) {
    return AgentResult(success: false, message: message, errors: errors, executedActions: actions);
  }
}