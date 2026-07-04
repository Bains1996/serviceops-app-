/// Main Orchestrator - Coordinates all agents in the agentic workflow

import 'dart:async';

import '../../models/load_model.dart';
import '../../models/driver_model.dart';
import '../../models/user_model.dart';
import '../../models/company_model.dart';
import '../../services/database_service.dart';
import 'agent_types.dart';
import 'agent_registry.dart';
import 'agents/dispatch_orchestrator_agent.dart';
import 'agents/exception_handler_agent.dart';
import 'agents/capacity_optimizer_agent.dart';
import 'agents/billing_readiness_agent.dart';
import 'agents/compliance_monitor_agent.dart';
import 'agents/communication_agent.dart';

class AgentOrchestrator {
  static final AgentOrchestrator _instance = AgentOrchestrator._internal();
  factory AgentOrchestrator() => _instance;
  AgentOrchestrator._internal();

  final AgentRegistry _registry = AgentRegistry();
  bool _initialized = false;
  Timer? _schedulerTimer;
  bool _isRunning = false;

  /// Initialize all agents
  Future<void> initialize() async {
    if (_initialized) return;

    // Register all agents
    _registry.register(DispatchOrchestratorAgent());
    _registry.register(ExceptionHandlerAgent());
    _registry.register(CapacityOptimizerAgent());
    _registry.register(BillingReadinessAgent());
    _registry.register(ComplianceMonitorAgent());
    _registry.register(CommunicationAgent());

    _initialized = true;
    print('AgentOrchestrator initialized with ${_registry.getAll().length} agents');
  }

  /// Start the automated scheduler
  void startScheduler({
    Duration interval = const Duration(minutes: 5),
    List<AgentType>? enabledAgents,
  }) {
    if (_isRunning) return;
    _isRunning = true;

    _schedulerTimer = Timer.periodic(interval, (_) => _runCycle(enabledAgents));
    print('AgentOrchestrator scheduler started (interval: ${interval.inMinutes}min)');

    // Run immediately
    _runCycle(enabledAgents);
  }

  /// Stop the scheduler
  void stopScheduler() {
    _schedulerTimer?.cancel();
    _schedulerTimer = null;
    _isRunning = false;
    print('AgentOrchestrator scheduler stopped');
  }

  /// Run a single orchestration cycle
  Future<void> _runCycle(List<AgentType>? enabledAgents) async {
    if (!_initialized) await initialize();

    final agentsToRun = enabledAgents ?? AgentType.values;
    final context = AgentContext(
      companyId: 'default', // Would come from auth context
      metadata: {
        'companyName': 'Dispatch Company',
        'operatorPrompt': 'Optimize dispatch for on-time performance and revenue',
      },
    );

    print('Starting agentic workflow cycle...');

    for (final agentType in agentsToRun) {
      final agent = _registry.get(agentType);
      if (agent != null) {
        try {
          final result = await _registry.executeAgent(agentType, context, triggeredBy: 'scheduler');
          if (!result.success) {
            print('Agent ${agentType.name} reported error: ${result.message}');
          }
        } catch (e) {
          print('Agent ${agentType.name} threw exception: $e');
        }
      }
    }

    print('Agentic workflow cycle completed');
  }

  /// Execute a specific agent on demand
  Future<AgentResult> executeAgent(AgentType type, {Map<String, dynamic>? metadata}) async {
    if (!_initialized) await initialize();

    final context = AgentContext(
      companyId: 'default',
      metadata: metadata ?? {},
    );

    return _registry.executeAgent(type, context, triggeredBy: 'manual');
  }

  /// Execute multiple agents in sequence
  Future<List<AgentResult>> executeAgents(List<AgentType> types, {Map<String, dynamic>? metadata}) async {
    final results = <AgentResult>[];
    for (final type in types) {
      results.add(await executeAgent(type, metadata: metadata));
    }
    return results;
  }

  /// Get execution history
  List<AgentExecutionRecord> getHistory({AgentType? type, int limit = 50}) {
    return _registry.getHistory(type: type, limit: limit);
  }

  /// Get all registered agents
  List<BaseAgent> getAllAgents() => _registry.getAll();

  bool get isRunning => _isRunning;
  bool get isInitialized => _initialized;
}

/// Extension to run agents with current auth context
extension AgentOrchestratorAuth on AgentOrchestrator {
  Future<void> runFullCycleWithContext({
    required String companyId,
    required String userId,
    String? companyName,
    String? operatorPrompt,
  }) async {
    if (!_initialized) await initialize();

    final context = AgentContext(
      companyId: companyId,
      userId: userId,
      metadata: {
        if (companyName != null) 'companyName': companyName,
        if (operatorPrompt != null) 'operatorPrompt': operatorPrompt,
      },
    );

    for (final agentType in AgentType.values) {
      final agent = _registry.get(agentType);
      if (agent != null) {
        try {
          await _registry.executeAgent(agentType, context, triggeredBy: 'manual');
        } catch (e) {
          print('Agent ${agentType.name} error: $e');
        }
      }
    }
  }
}