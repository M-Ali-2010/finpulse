// lib/data/models/budget.dart
import 'package:hive/hive.dart';

part 'budget.g.dart';

@HiveType(typeId: 2)
class Budget extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String categoryId;

  @HiveField(2)
  final double limit;

  @HiveField(3)
  final DateTime month;

  Budget({
    required this.id,
    required this.categoryId,
    required this.limit,
    required this.month,
  });

  Budget copyWith({
    String? id,
    String? categoryId,
    double? limit,
    DateTime? month,
  }) {
    return Budget(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      limit: limit ?? this.limit,
      month: month ?? this.month,
    );
  }
}