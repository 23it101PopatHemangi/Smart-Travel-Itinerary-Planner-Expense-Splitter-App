/// Settlement model represents a single "who owes whom" resolution.
/// This is a computed model (not stored in Hive directly).
class Settlement {
  final String fromParticipantId;
  final String toParticipantId;
  final double amount;

  const Settlement({
    required this.fromParticipantId,
    required this.toParticipantId,
    required this.amount,
  });
}

/// Balance summary per participant
class ParticipantBalance {
  final String participantId;
  final String participantName;
  final double totalPaid;
  final double totalOwed;
  double netBalance; // positive = is owed money, negative = owes money

  ParticipantBalance({
    required this.participantId,
    required this.participantName,
    required this.totalPaid,
    required this.totalOwed,
    required this.netBalance,
  });
}
