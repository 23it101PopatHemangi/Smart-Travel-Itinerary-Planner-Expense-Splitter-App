import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/trip_model.dart';
import '../models/participant_model.dart';
import '../models/expense_model.dart';
import '../models/itinerary_item_model.dart';
import '../services/storage_service.dart';
import '../services/expense_splitter_service.dart';
import '../models/settlement_model.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─── THEME PROVIDER ──────────────────────────────────────────────────────────

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, bool>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<bool> {
  ThemeModeNotifier()
      : super(StorageService.getSetting<bool>('darkMode') ?? false);

  void toggle() {
    state = !state;
    StorageService.setSetting('darkMode', state);
  }
}

// ─── TRIPS PROVIDER ───────────────────────────────────────────────────────────

final tripsProvider = StateNotifierProvider<TripsNotifier, List<Trip>>((ref) {
  return TripsNotifier();
});

class TripsNotifier extends StateNotifier<List<Trip>> {
  TripsNotifier() : super([]) {
    _loadTrips();
  }

  void _loadTrips() {
    final trips = StorageService.getAllTrips();
    trips.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    state = trips;
  }

  Future<void> addTrip(Trip trip) async {
    await StorageService.saveTrip(trip);
    _loadTrips();
  }

  Future<void> updateTrip(Trip trip) async {
    await StorageService.saveTrip(trip);
    _loadTrips();
  }

  Future<void> deleteTrip(String id) async {
    await StorageService.deleteTrip(id);
    _loadTrips();
  }

  void refresh() => _loadTrips();

  List<Trip> searchTrips(String query) {
    if (query.isEmpty) return state;
    return state
        .where((t) =>
            t.name.toLowerCase().contains(query.toLowerCase()) ||
            t.destination.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}

// ─── SELECTED TRIP PROVIDER ───────────────────────────────────────────────────

final selectedTripIdProvider = StateProvider<String?>((ref) => null);

final selectedTripProvider = Provider<Trip?>((ref) {
  final id = ref.watch(selectedTripIdProvider);
  if (id == null) return null;
  return StorageService.getTrip(id);
});

// ─── PARTICIPANTS PROVIDER ────────────────────────────────────────────────────

final participantsProvider =
    StateNotifierProvider.family<ParticipantsNotifier, List<Participant>, String>(
  (ref, tripId) => ParticipantsNotifier(tripId),
);

class ParticipantsNotifier extends StateNotifier<List<Participant>> {
  final String tripId;

  ParticipantsNotifier(this.tripId) : super([]) {
    _load();
  }

  void _load() {
    state = StorageService.getParticipantsForTrip(tripId);
  }

  Future<void> addParticipant({
    required String name,
    String? email,
    String? avatarColor,
  }) async {
    final participant = Participant(
      id: _uuid.v4(),
      name: name,
      email: email,
      avatarColor: avatarColor,
      tripId: tripId,
      createdAt: DateTime.now(),
    );
    await StorageService.saveParticipant(participant);

    // Update trip participant list
    final trip = StorageService.getTrip(tripId);
    if (trip != null) {
      trip.participantIds = [...trip.participantIds, participant.id];
      await StorageService.saveTrip(trip);
    }
    _load();
  }

  Future<void> deleteParticipant(String id) async {
    await StorageService.deleteParticipant(id);
    final trip = StorageService.getTrip(tripId);
    if (trip != null) {
      trip.participantIds = trip.participantIds.where((p) => p != id).toList();
      await StorageService.saveTrip(trip);
    }
    _load();
  }

  void refresh() => _load();
}

// ─── EXPENSES PROVIDER ────────────────────────────────────────────────────────

final expensesProvider =
    StateNotifierProvider.family<ExpensesNotifier, List<Expense>, String>(
  (ref, tripId) => ExpensesNotifier(tripId),
);

class ExpensesNotifier extends StateNotifier<List<Expense>> {
  final String tripId;

  ExpensesNotifier(this.tripId) : super([]) {
    _load();
  }

  void _load() {
    final expenses = StorageService.getExpensesForTrip(tripId);
    expenses.sort((a, b) => b.date.compareTo(a.date));
    state = expenses;
  }

  Future<void> addExpense(Expense expense) async {
    await StorageService.saveExpense(expense);
    _load();
  }

  Future<void> updateExpense(Expense expense) async {
    await StorageService.saveExpense(expense);
    _load();
  }

  Future<void> deleteExpense(String id) async {
    await StorageService.deleteExpense(id);
    _load();
  }

  void refresh() => _load();

  double get totalAmount => state.fold(0.0, (sum, e) => sum + e.amount);

  List<Expense> filterByCategory(String? category) {
    if (category == null) return state;
    return state.where((e) => e.category == category).toList();
  }

  List<Expense> filterByParticipant(String? participantId) {
    if (participantId == null) return state;
    return state
        .where((e) => e.paidByParticipantId == participantId)
        .toList();
  }
}

// ─── SETTLEMENTS PROVIDER ─────────────────────────────────────────────────────

final settlementsProvider = Provider.family<List<Settlement>, String>((ref, tripId) {
  final expenses = ref.watch(expensesProvider(tripId));
  final participants = ref.watch(participantsProvider(tripId));

  if (participants.isEmpty) return [];

  final participantNames = {for (final p in participants) p.id: p.name};
  final balances = ExpenseSplitterService.calculateBalances(
    expenses: expenses,
    participantNames: participantNames,
  );
  return ExpenseSplitterService.calculateSettlements(balances: balances);
});

final participantBalancesProvider =
    Provider.family<Map<String, ParticipantBalance>, String>((ref, tripId) {
  final expenses = ref.watch(expensesProvider(tripId));
  final participants = ref.watch(participantsProvider(tripId));

  if (participants.isEmpty) return {};

  final participantNames = {for (final p in participants) p.id: p.name};
  return ExpenseSplitterService.calculateBalances(
    expenses: expenses,
    participantNames: participantNames,
  );
});

// ─── ITINERARY PROVIDER ───────────────────────────────────────────────────────

final itineraryProvider =
    StateNotifierProvider.family<ItineraryNotifier, List<ItineraryItem>, String>(
  (ref, tripId) => ItineraryNotifier(tripId),
);

class ItineraryNotifier extends StateNotifier<List<ItineraryItem>> {
  final String tripId;

  ItineraryNotifier(this.tripId) : super([]) {
    _load();
  }

  void _load() {
    final items = StorageService.getItineraryForTrip(tripId);
    items.sort((a, b) {
      final dayCompare = a.dayNumber.compareTo(b.dayNumber);
      if (dayCompare != 0) return dayCompare;
      return (a.time ?? '').compareTo(b.time ?? '');
    });
    state = items;
  }

  Future<void> addItem(ItineraryItem item) async {
    await StorageService.saveItineraryItem(item);
    _load();
  }

  Future<void> updateItem(ItineraryItem item) async {
    await StorageService.saveItineraryItem(item);
    _load();
  }

  Future<void> deleteItem(String id) async {
    await StorageService.deleteItineraryItem(id);
    _load();
  }

  Future<void> toggleComplete(String id) async {
    final item = state.firstWhere((i) => i.id == id);
    final updated = item.copyWith(isCompleted: !item.isCompleted);
    await StorageService.saveItineraryItem(updated);
    _load();
  }

  Map<int, List<ItineraryItem>> get groupedByDay {
    final Map<int, List<ItineraryItem>> grouped = {};
    for (final item in state) {
      grouped.putIfAbsent(item.dayNumber, () => []).add(item);
    }
    return grouped;
  }

  void refresh() => _load();
}

// ─── SEARCH PROVIDERS ─────────────────────────────────────────────────────────

final searchQueryProvider = StateProvider<String>((ref) => '');

final expenseFilterCategoryProvider = StateProvider<String?>((ref) => null);

final expenseFilterParticipantProvider = StateProvider<String?>((ref) => null);

// ─── SYNC STATE PROVIDER ──────────────────────────────────────────────────────

final isSyncingProvider = StateProvider<bool>((ref) => false);

final isOnlineProvider = StateProvider<bool>((ref) => true);
