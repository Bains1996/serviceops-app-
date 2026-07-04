import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_dispatch_plan_model.dart';
import '../models/driver_model.dart';
import '../models/load_model.dart';

class AiGenerationResult {
  final AiDispatchPlan plan;
  final bool usedFallback;
  final String statusMessage;

  AiGenerationResult({
    required this.plan,
    required this.usedFallback,
    required this.statusMessage,
  });
}

class DispatchAiService {
  static const String _openRouterUrl = String.fromEnvironment(
    'OPENROUTER_BASE_URL',
    defaultValue: 'https://openrouter.ai/api/v1/chat/completions',
  );
  static const String _model = String.fromEnvironment(
    'OPENROUTER_MODEL',
    defaultValue: 'openai/gpt-4o-mini',
  );
  static const String _apiKey = String.fromEnvironment('OPENROUTER_API_KEY');

  Future<AiGenerationResult> generatePlan({
    required List<LoadModel> loads,
    required List<DriverModel> drivers,
    required String companyName,
    required String operatorPrompt,
    String? runtimeApiKey,
    String? runtimeModel,
    String? runtimeBaseUrl,
  }) async {
    final effectiveApiKey = (runtimeApiKey ?? '').trim().isNotEmpty
        ? runtimeApiKey!.trim()
        : _apiKey;
    final effectiveModel = (runtimeModel ?? '').trim().isNotEmpty
        ? runtimeModel!.trim()
        : _model;
    final effectiveBaseUrl = (runtimeBaseUrl ?? '').trim().isNotEmpty
        ? runtimeBaseUrl!.trim()
        : _openRouterUrl;

    if (effectiveApiKey.isNotEmpty) {
      try {
        final ai = await _generateWithOpenRouter(
          loads: loads,
          drivers: drivers,
          companyName: companyName,
          operatorPrompt: operatorPrompt,
          apiKey: effectiveApiKey,
          model: effectiveModel,
          baseUrl: effectiveBaseUrl,
        );
        if (ai.recommendations.isNotEmpty) {
          return AiGenerationResult(
            plan: ai,
            usedFallback: false,
            statusMessage: 'OpenRouter response received successfully.',
          );
        }
      } catch (error) {
        return AiGenerationResult(
          plan: _generateFallback(
            loads: loads,
            drivers: drivers,
            operatorPrompt: operatorPrompt,
          ),
          usedFallback: true,
          statusMessage: 'Fell back to local planner because OpenRouter failed: $error',
        );
      }
    }

    return AiGenerationResult(
      plan: _generateFallback(
        loads: loads,
        drivers: drivers,
        operatorPrompt: operatorPrompt,
      ),
      usedFallback: true,
      statusMessage: 'No OpenRouter API key configured. Using local planner.',
    );
  }

  Future<AiDispatchPlan> _generateWithOpenRouter({
    required List<LoadModel> loads,
    required List<DriverModel> drivers,
    required String companyName,
    required String operatorPrompt,
    required String apiKey,
    required String model,
    required String baseUrl,
  }) async {
    final payload = {
      'model': model,
      'temperature': 0.2,
      'response_format': {'type': 'json_object'},
      'messages': [
        {
          'role': 'system',
          'content':
              'You are a trucking dispatch AI copilot. Return strict JSON with keys summary, recommendations, riskNotes, source. '
                  'recommendations is an array of objects with title, rationale, priority, action. Keep recommendations concise and operationally useful.'
        },
        {
          'role': 'user',
          'content': _buildPrompt(
            loads: loads,
            drivers: drivers,
            companyName: companyName,
            operatorPrompt: operatorPrompt,
          )
        }
      ],
    };

    final response = await http
        .post(
          Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('AI provider request failed: ${response.statusCode} ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) {
      throw Exception('Invalid AI response payload');
    }

    final first = choices.first as Map<String, dynamic>;
    final message = first['message'] as Map<String, dynamic>?;
    final content = (message?['content'] ?? '').toString();
    final parsed = _parseJsonFromText(content);
    parsed['source'] = 'openrouter';
    return AiDispatchPlan.fromMap(parsed);
  }

  String _buildPrompt({
    required List<LoadModel> loads,
    required List<DriverModel> drivers,
    required String companyName,
    required String operatorPrompt,
  }) {
    final activeLoads = loads
        .where((load) => load.status != LoadStatus.delivered && load.status != LoadStatus.cancelled)
        .toList();
    final availableDrivers = drivers
        .where((driver) => driver.isActive && driver.status == DriverStatus.available)
        .toList();

    final loadLines = activeLoads.take(12).map((load) {
      return '- ${load.loadNumber}: ${load.pickupAddress} -> ${load.deliveryAddress}; '
          'status=${load.status.name}; rate=${load.rate.toStringAsFixed(0)}; '
          'weight=${load.weight.toStringAsFixed(0)}';
    }).join('\n');

    final driverLines = availableDrivers.take(12).map((driver) {
      return '- ${driver.name}: status=${driver.status.name}; phone=${driver.phone}; '
          'hoursRemaining=${driver.drivingHoursRemaining?.toStringAsFixed(1) ?? 'n/a'}';
    }).join('\n');

    return '''
Company: $companyName
Operator objective: $operatorPrompt

Active loads (${activeLoads.length}):
$loadLines

Available drivers (${availableDrivers.length}):
$driverLines

Output JSON only with:
- summary: short paragraph
- recommendations: 3-6 items with title, rationale, priority (HIGH|MEDIUM|LOW), action
- riskNotes: 2-4 short items
- source: "openrouter"
''';
  }

  Map<String, dynamic> _parseJsonFromText(String content) {
    try {
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (_) {
      final start = content.indexOf('{');
      final end = content.lastIndexOf('}');
      if (start >= 0 && end > start) {
        final extracted = content.substring(start, end + 1);
        return jsonDecode(extracted) as Map<String, dynamic>;
      }
      throw Exception('Could not parse JSON from AI response');
    }
  }

  AiDispatchPlan _generateFallback({
    required List<LoadModel> loads,
    required List<DriverModel> drivers,
    required String operatorPrompt,
  }) {
    final pendingLoads = loads.where((load) => load.status == LoadStatus.pending).toList();
    final inTransit = loads.where((load) => load.status == LoadStatus.inTransit).toList();
    final availableDrivers = drivers.where((driver) => driver.isActive && driver.status == DriverStatus.available).toList();

    final recommendations = <AiRecommendation>[];

    if (pendingLoads.isNotEmpty && availableDrivers.isNotEmpty) {
      final firstLoad = pendingLoads.first;
      final firstDriver = availableDrivers.first;
      recommendations.add(AiRecommendation(
        title: 'Dispatch next pending load now',
        rationale: 'You have pending freight and idle driver capacity, reducing dwell time and missed pickup risk.',
        priority: 'HIGH',
        action: 'Assign ${firstDriver.name} to ${firstLoad.loadNumber} and confirm pickup ETA.',
      ));
    }

    if (inTransit.isNotEmpty) {
      recommendations.add(AiRecommendation(
        title: 'Proactive delivery check calls',
        rationale: 'In-transit loads need milestone confirmations to reduce exception surprises.',
        priority: 'MEDIUM',
        action: 'Send check-in prompts for ${inTransit.take(3).map((item) => item.loadNumber).join(', ')}.',
      ));
    }

    final highValuePending = pendingLoads.where((load) => load.rate >= 2500).toList();
    if (highValuePending.isNotEmpty) {
      recommendations.add(AiRecommendation(
        title: 'Prioritize high-yield loads',
        rationale: 'High-rate loads increase daily revenue when capacity is constrained.',
        priority: 'MEDIUM',
        action: 'Sequence high-rate freight first: ${highValuePending.take(2).map((item) => item.loadNumber).join(', ')}.',
      ));
    }

    if (recommendations.isEmpty) {
      recommendations.add(AiRecommendation(
        title: 'Stabilize fleet readiness',
        rationale: 'No urgent optimization opportunities detected from current data.',
        priority: 'LOW',
        action: 'Review upcoming loads and keep driver availability current.',
      ));
    }

    return AiDispatchPlan(
      generatedAt: DateTime.now(),
      summary:
          'Generated local AI plan from current dispatch data. Objective: $operatorPrompt',
      recommendations: recommendations,
      riskNotes: [
        if (availableDrivers.isEmpty) 'No available drivers detected. Capacity risk is elevated.',
        if (pendingLoads.length > availableDrivers.length)
          'Pending loads exceed available drivers. Expect assignment delays without reallocation.',
        if (inTransit.length > 5)
          'High in-transit count may hide ETA exceptions. Increase checkpoint cadence.',
      ],
      source: 'rule-engine',
    );
  }
}
