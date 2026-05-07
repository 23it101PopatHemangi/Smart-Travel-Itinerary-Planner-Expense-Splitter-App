import 'package:hive_flutter/hive_flutter.dart';
import '../models/trip_model.dart';
import '../models/participant_model.dart';
import '../models/expense_model.dart';
import '../models/itinerary_item_model.dart';

/// Central Hive offline storage service.
/// All CRUD operations for local data go through this class.
class StorageService {
  static const String tripsBoxName = 'trips';
  static const String participantsBoxName = 'participants';
  static const String expensesBoxName = 'expenses';
  static const String itineraryBoxName = 'itinerary';
  static const String settingsBoxName = 'settings';

  static late Box<Trip> _tripsBox;
  static late Box<Participant> _participantsBox;
  static late Box<Expense> _expensesBox;
  static late Box<ItineraryItem> _itineraryBox;
  static late Box _settingsBox;

  /// Initialize Hive and register all adapters
  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TripAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ParticipantAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(ItineraryItemAdapter());

    // Open boxes
    _tripsBox = await Hive.openBox<Trip>(tripsBoxName);
    _participantsBox = await Hive.openBox<Participant>(participantsBoxName);
    _expensesBox = await Hive.openBox<Expense>(expensesBoxName);
    _itineraryBox = await Hive.openBox<ItineraryItem>(itineraryBoxName);
    _settingsBox = await Hive.openBox(settingsBoxName);
  }

  // ─── TRIPS ───────────────────────────────────────────────────────────────

  static List<Trip> getAllTrips() => _tripsBox.values.toList();

  static Trip? getTrip(String id) {
    try {
      return _tripsBox.values.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveTrip(Trip trip) async {
    await _tripsBox.put(trip.id, trip);
  }

  static Future<void> deleteTrip(String id) async {
    await _tripsBox.delete(id);
    // Cascade delete participants, expenses, itinerary
    final participantKeys = _participantsBox.values
        .where((p) => p.tripId == id)
        .map((p) => p.id)
        .toList();
    for (final k in participantKeys) {
      await _participantsBox.delete(k);
    }
    final expenseKeys = _expensesBox.values
        .where((e) => e.tripId == id)
        .map((e) => e.id)
        .toList();
    for (final k in expenseKeys) {
      await _expensesBox.delete(k);
    }
    final itineraryKeys = _itineraryBox.values
        .where((i) => i.tripId == id)
        .map((i) => i.id)
        .toList();
    for (final k in itineraryKeys) {
      await _itineraryBox.delete(k);
    }
  }

  // ─── PARTICIPANTS ─────────────────────────────────────────────────────────

  static List<Participant> getParticipantsForTrip(String tripId) =>
      _participantsBox.values.where((p) => p.tripId == tripId).toList();

  static Participant? getParticipant(String id) {
    try {
      return _participantsBox.values.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveParticipant(Participant participant) async {
    await _participantsBox.put(participant.id, participant);
  }

  static Future<void> deleteParticipant(String id) async {
    await _participantsBox.delete(id);
  }

  // ─── EXPENSES ─────────────────────────────────────────────────────────────

  static List<Expense> getExpensesForTrip(String tripId) =>
      _expensesBox.values.where((e) => e.tripId == tripId).toList();

  static Future<void> saveExpense(Expense expense) async {
    await _expensesBox.put(expense.id, expense);
  }

  static Future<void> deleteExpense(String id) async {
    await _expensesBox.delete(id);
  }

  // ─── ITINERARY ────────────────────────────────────────────────────────────

  static List<ItineraryItem> getItineraryForTrip(String tripId) =>
      _itineraryBox.values.where((i) => i.tripId == tripId).toList();

  static Future<void> saveItineraryItem(ItineraryItem item) async {
    await _itineraryBox.put(item.id, item);
  }

  static Future<void> deleteItineraryItem(String id) async {
    await _itineraryBox.delete(id);
  }

  // ─── SETTINGS ─────────────────────────────────────────────────────────────

  static T? getSetting<T>(String key) => _settingsBox.get(key) as T?;

  static Future<void> setSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  // ─── SYNC QUEUE ───────────────────────────────────────────────────────────

  static List<Trip> getUnsyncedTrips() =>
      _tripsBox.values.where((t) => !t.isSynced).toList();

  static List<Expense> getUnsyncedExpenses() =>
      _expensesBox.values.where((e) => !e.isSynced).toList();

  static Future<void> markTripSynced(String id) async {
    final trip = getTrip(id);
    if (trip != null) {
      trip.isSynced = true;
      await trip.save();
    }
  }
}
