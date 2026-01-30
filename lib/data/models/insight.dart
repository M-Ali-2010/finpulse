// lib/data/models/insight.dart
enum InsightType { warning, success, info }

class Insight {
  final String id;
  final String title;
  final String message;
  final InsightType type;
  final String? categoryId;
  final DateTime createdAt;

  const Insight({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.categoryId,
    required this.createdAt,
  });
}