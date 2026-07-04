import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_dispatch_plan_model.dart';
import '../services/database_service.dart';
import '../services/dispatch_ai_service.dart';

class AiDispatchProvider extends ChangeNotifier {
  static const String _keyApi = 'ai_openrouter_api_key';
  static const String _keyModel = 'ai_openrouter_model';
  static const String _keyBaseUrl = 'ai_openrouter_base_url';

  final DispatchAiService _aiService = DispatchAiService();

  AiDispatchPlan? _plan;
  bool _isLoading = false;
  String? _error;
  DateTime? _lastRunAt;
  String _apiKey = '';
  String _model = 'openai/gpt-4o-mini';
  String _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';
  bool _settingsLoaded = false;
  String? _lastStatusMessage;

  AiDispatchPlan? get plan => _plan;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime? get lastRunAt => _lastRunAt;
  String get apiKey => _apiKey;
  String get model => _model;
  String get baseUrl => _baseUrl;
  bool get settingsLoaded => _settingsLoaded;
  bool get hasApiKey => _apiKey.trim().isNotEmpty;
  String? get lastStatusMessage => _lastStatusMessage;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = prefs.getString(_keyApi) ?? '';
    _model = prefs.getString(_keyModel) ?? _model;
    _baseUrl = prefs.getString(_keyBaseUrl) ?? _baseUrl;
    _settingsLoaded = true;
    notifyListeners();
  }

  Future<void> saveSettings({
    required String apiKey,
    required String model,
    required String baseUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = apiKey.trim();
    _model = model.trim().isEmpty ? _model : model.trim();
    _baseUrl = baseUrl.trim().isEmpty ? _baseUrl : baseUrl.trim();

    await prefs.setString(_keyApi, _apiKey);
    await prefs.setString(_keyModel, _model);
    await prefs.setString(_keyBaseUrl, _baseUrl);
    notifyListeners();
  }

  Future<void> generatePlan({
    required String companyName,
    required String operatorPrompt,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final loads = await DatabaseService.getLoads();
      final drivers = await DatabaseService.getDrivers();

      final result = await _aiService.generatePlan(
        loads: loads,
        drivers: drivers,
        companyName: companyName,
        operatorPrompt: operatorPrompt,
        runtimeApiKey: _apiKey,
        runtimeModel: _model,
        runtimeBaseUrl: _baseUrl,
      );
      _plan = result.plan;
      _lastStatusMessage = result.statusMessage;

      _lastRunAt = DateTime.now();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'AI planning failed: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
