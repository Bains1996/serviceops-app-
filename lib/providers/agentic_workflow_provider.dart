/// Provider for Agentic Workflow - Connects orchestrator to Flutter UI

import 'package:flutter/material.dart';
import '../core/agentic_workflow/agent_orchestrator.dart';
import '../core/agentic_workflow/agent_types.dart';
import '../core/agentic_workflow/agent_registry.dart';

class AgenticWorkflowProvider extends ChangeNotifier {
  final AgentOrchestrator _orchestrator = AgentOrchestrator();

  bool _isInitialized = false;
  bool _isSchedulerRunning = false;
  bool _isExecuting = false;
  String? _lastError;
  List<AgentExecutionRecord> _recentExecutions = [];
  Map<AgentType, AgentStatus> _agentStatuses = {};

  bool get isInitialized => _isInitialized;
  bool get isSchedulerRunning => _isSchedulerRunning;
  bool get isExecuting => _isExecuting;
  String? get lastError => _lastError;
  List<AgentExecutionRecord> get recentExecutions => _recentExecutions;
  Map<AgentType, AgentStatus> get agentStatuses => _agentStatuses;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _isExecuting = true;
    _lastError = null;
    notifyListeners();

    try {
      await _orchestrator.initialize();
      _isInitialized = true;
      _refreshAgentStatuses();
      _loadRecentExecutions();
    } catch (e) {
      _lastError = 'Initialization failed: $e';
    } finally {
      _isExecuting = false;
      notifyListeners();
    }
  }

  void startScheduler({Duration interval = const Duration(minutes: 5)}) {
    _orchestrator.startScheduler(interval: interval);
    _isSchedulerRunning = true;
    notifyListeners();
  }

  void stopScheduler() {
    _orchestrator.stopScheduler();
    _isSchedulerRunning = false;
    notifyListeners();
  }

  Future<AgentResult> executeAgent(AgentType type, {Map<String, dynamic>? metadata}) async {
    if (!_isInitialized) await initialize();

    _isExecuting = true;
    _lastError = null;
    notifyListeners();

    try {
      final result = await _orchestrator.executeAgent(type, metadata: metadata);
      _loadRecentExecutions();
      _refreshAgentStatuses();
      return result;
    } catch (e) {
      _lastError = 'Execution failed: $e';
      final errorResult = AgentResult.errorResult(_lastError!);
      notifyListeners();
      return errorResult;
    } finally {
      _isExecuting = false;
      notifyListeners();
    }
  }

  Future<List<AgentResult>> executeMultipleAgents(List<AgentType> types, {Map<String, dynamic>? metadata}) async {
    if (!_isInitialized) await initialize();

    _isExecuting = true;
    _lastError = null;
    notifyListeners();

    try {
      final results = await _orchestrator.executeAgents(types, metadata: metadata);
      _loadRecentExecutions();
      _refreshAgentStatuses();
      return results;
    } catch (e) {
      _lastError = 'Execution failed: $e';
      notifyListeners();
      return [AgentResult.errorResult(_lastError!)];
    } finally {
      _isExecuting = false;
      notifyListeners();
    }
  }

  Future<void> runFullCycleWithContext({
    required String companyId,
    required String userId,
    String? companyName,
    String? operatorPrompt,
  }) async {
    if (!_isInitialized) await initialize();

    _isExecuting = true;
    _lastError = null;
    notifyListeners();

    try {
      await _orchestrator.runFullCycleWithContext(
        companyId: companyId,
        userId: userId,
        companyName: companyName,
        operatorPrompt: operatorPrompt,
      );
      _loadRecentExecutions();
      _refreshAgentStatuses();
    } catch (e) {
      _lastError = 'Full cycle failed: $e';
    } finally {
      _isExecuting = false;
      notifyListeners();
    }
  }

  void _refreshAgentStatuses() {
    _agentStatuses = {};
    for (final agent in _orchestrator.getAllAgents()) {
      _agentStatuses[agent.type] = AgentStatus(
        type: agent.type,
        name: agent.name,
        isEnabled: true,
        lastRun: _getLastRunForAgent(agent.type),
        capabilities: agent.capabilities.toList(),
      );
    }
    notifyListeners();
  }

  void _loadRecentExecutions() {
    _recentExecutions = _orchestrator.getHistory(limit: 50);
    notifyListeners();
  }

  DateTime? _getLastRunForAgent(AgentType type) {
    final history = _orchestrator.getHistory(type: type, limit: 1);
    return history.isNotEmpty ? history.first.completedAt : null;
  }

  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  List<BaseAgent> getAllAgents() => _orchestrator.getAllAgents();
}

class AgentStatus {
  final AgentType type;
  final String name;
  final bool isEnabled;
  final DateTime? lastRun;
  final List<AgentCapability> capabilities;

  AgentStatus({
    required this.type,
    required this.name,
    required this.isEnabled,
    this.lastRun,
    required this.capabilities,
  });
}