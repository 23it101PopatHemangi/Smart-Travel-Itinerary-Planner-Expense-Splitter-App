import '../models/expense_model.dart';
import '../models/settlement_model.dart';

/// Core expense splitting and settlement calculation service.
class ExpenseSplitterService {
  /// Calculate the net balance for each participant.
  /// Positive balance = participant is owed money.
  /// Negative balance = participant owes money.
  static Map<String, ParticipantBalance> calculateBalances({
    required List<Expense> expenses,
    required Map<String, String> participantNames, // id -> name
  }) {
    final Map<String, double> paid = {}; // total each person paid
    final Map<String, double> owed = {}; // total each person owes

    for (final id in participantNames.keys) {
      paid[id] = 0.0;
      owed[id] = 0.0;
    }

    for (final expense in expenses) {
      // Add to what the payer paid
      if (paid.containsKey(expense.paidByParticipantId)) {
        paid[expense.paidByParticipantId] =
            (paid[expense.paidByParticipantId] ?? 0) + expense.amount;
      }

      // Calculate equal split
      if (expense.splitAmongParticipantIds.isNotEmpty) {
        final share = expense.amount / expense.splitAmongParticipantIds.length;
        for (final participantId in expense.splitAmongParticipantIds) {
          if (owed.containsKey(participantId)) {
            owed[participantId] = (owed[participantId] ?? 0) + share;
          }
        }
      }
    }

    final Map<String, ParticipantBalance> balances = {};
    for (final id in participantNames.keys) {
      final totalPaid = paid[id] ?? 0;
      final totalOwed = owed[id] ?? 0;
      balances[id] = ParticipantBalance(
        participantId: id,
        participantName: participantNames[id] ?? 'Unknown',
        totalPaid: totalPaid,
        totalOwed: totalOwed,
        netBalance: totalPaid - totalOwed,
      );
    }
    return balances;
  }

  /// Simplified debt algorithm: minimize the number of transactions.
  /// Uses a greedy approach with two priority queues (creditors and debtors).
  static List<Settlement> calculateSettlements({
    required Map<String, ParticipantBalance> balances,
  }) {
    final List<Settlement> settlements = [];

    // Split into creditors (positive) and debtors (negative)
    final List<MapEntry<String, double>> creditors = balances.entries
        .where((e) => e.value.netBalance > 0.01)
        .map((e) => MapEntry(e.key, e.value.netBalance))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final List<MapEntry<String, double>> debtors = balances.entries
        .where((e) => e.value.netBalance < -0.01)
        .map((e) => MapEntry(e.key, -e.value.netBalance)) // make positive
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    int ci = 0, di = 0;
    final creditorAmounts = creditors.map((e) => e.value).toList();
    final debtorAmounts = debtors.map((e) => e.value).toList();

    while (ci < creditors.length && di < debtors.length) {
      final creditorId = creditors[ci].key;
      final debtorId = debtors[di].key;

      final settleAmount = creditorAmounts[ci] < debtorAmounts[di]
          ? creditorAmounts[ci]
          : debtorAmounts[di];

      settlements.add(Settlement(
        fromParticipantId: debtorId,
        toParticipantId: creditorId,
        amount: double.parse(settleAmount.toStringAsFixed(2)),
      ));

      creditorAmounts[ci] -= settleAmount;
      debtorAmounts[di] -= settleAmount;

      if (creditorAmounts[ci] < 0.01) ci++;
      if (debtorAmounts[di] < 0.01) di++;
    }

    return settlements;
  }

  /// Get total expenses for a trip
  static double getTotalExpenses(List<Expense> expenses) {
    return expenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Get expenses grouped by category
  static Map<String, double> getExpensesByCategory(List<Expense> expenses) {
    final Map<String, double> result = {};
    for (final expense in expenses) {
      result[expense.category] =
          (result[expense.category] ?? 0) + expense.amount;
    }
    return result;
  }

  /// Get expenses grouped by participant (who paid how much)
  static Map<String, double> getExpensesByParticipant(List<Expense> expenses) {
    final Map<String, double> result = {};
    for (final expense in expenses) {
      result[expense.paidByParticipantId] =
          (result[expense.paidByParticipantId] ?? 0) + expense.amount;
    }
    return result;
  }
}
