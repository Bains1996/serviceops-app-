class AiRecommendation {
  final String title;
  final String rationale;
  final String priority;
  final String action;

  AiRecommendation({
    required this.title,
    required this.rationale,
    required this.priority,
    required this.action,
  });

  factory AiRecommendation.fromMap(Map<String, dynamic> map) {
    return AiRecommendation(
      title: (map['title'] ?? '').toString(),
      rationale: (map['rationale'] ?? '').toString(),
      priority: (map['priority'] ?? 'MEDIUM').toString().toUpperCase(),
      action: (map['action'] ?? '').toString(),
    );
  }
}

class AiDispatchPlan {
  final DateTime generatedAt;
  final String summary;
  final List<AiRecommendation> recommendations;
  final List<String> riskNotes;
  final String source;

  AiDispatchPlan({
    required this.generatedAt,
    required this.summary,
    required this.recommendations,
    required this.riskNotes,
    required this.source,
  });

  factory AiDispatchPlan.fromMap(Map<String, dynamic> map) {
    final recsRaw = map['recommendations'];
    final risksRaw = map['riskNotes'];

    return AiDispatchPlan(
      generatedAt: DateTime.now(),
      summary: (map['summary'] ?? '').toString(),
      recommendations: recsRaw is List
          ? recsRaw
              .whereType<Map>()
              .map((item) => AiRecommendation.fromMap(
                  item.map((key, value) => MapEntry(key.toString(), value))))
              .toList()
          : <AiRecommendation>[],
      riskNotes: risksRaw is List
          ? risksRaw.map((item) => item.toString()).where((item) => item.isNotEmpty).toList()
          : <String>[],
      source: (map['source'] ?? 'rule-engine').toString(),
    );
  }
}
