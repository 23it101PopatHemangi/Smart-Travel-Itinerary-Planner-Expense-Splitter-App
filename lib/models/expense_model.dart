import 'package:hive/hive.dart';

part 'expense_model.g.dart';

enum ExpenseCategory {
  food,
  transport,
  accommodation,
  activity,
  shopping,
  other,
}

@HiveType(typeId: 2)
class Expense extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String tripId;

  @HiveField(2)
  String description;

  @HiveField(3)
  double amount;

  @HiveField(4)
  String paidByParticipantId;

  @HiveField(5)
  List<String> splitAmongParticipantIds;

  @HiveField(6)
  String category; // stores ExpenseCategory.name

  @HiveField(7)
  DateTime date;

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  bool isSynced;

  @HiveField(10)
  String? notes;

  Expense({
    required this.id,
    required this.tripId,
    required this.description,
    required this.amount,
    required this.paidByParticipantId,
    required this.splitAmongParticipantIds,
    required this.category,
    required this.date,
    required this.createdAt,
    this.isSynced = false,
    this.notes,
  });

  ExpenseCategory get expenseCategory {
    return ExpenseCategory.values.firstWhere(
      (e) => e.name == category,
      orElse: () => ExpenseCategory.other,
    );
  }

  double get splitAmount => splitAmongParticipantIds.isEmpty
      ? amount
      : amount / splitAmongParticipantIds.length;

  Expense copyWith({
    String? id,
    String? tripId,
    String? description,
    double? amount,
    String? paidByParticipantId,
    List<String>? splitAmongParticipantIds,
    String? category,
    DateTime? date,
    DateTime? createdAt,
    bool? isSynced,
    String? notes,
  }) {
    return Expense(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      paidByParticipantId: paidByParticipantId ?? this.paidByParticipantId,
      splitAmongParticipantIds:
          splitAmongParticipantIds ?? this.splitAmongParticipantIds,
      category: category ?? this.category,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
      notes: notes ?? this.notes,
    );
  }
}
