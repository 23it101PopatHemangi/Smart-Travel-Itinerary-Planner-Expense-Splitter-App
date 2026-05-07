import '../models/trip_model.dart';
import '../models/participant_model.dart';
import '../models/expense_model.dart';
import '../models/itinerary_item_model.dart';
import 'storage_service.dart';
import 'package:uuid/uuid.dart';

/// Seeder service that generates realistic demo data for first-time app launch.
class MockDataService {
  static const _uuid = Uuid();

  static Future<void> seedIfEmpty() async {
    final trips = StorageService.getAllTrips();
    if (trips.isNotEmpty) return; // Already seeded

    await _seedGoaTrip();
    await _seedMumbaiTrip();
  }

  static Future<void> _seedGoaTrip() async {
    final tripId = _uuid.v4();
    final now = DateTime.now();

    // Create trip
    final trip = Trip(
      id: tripId,
      name: 'Goa Beach Getaway 🏖️',
      destination: 'Goa, India',
      startDate: now.add(const Duration(days: 5)),
      endDate: now.add(const Duration(days: 10)),
      participantIds: [],
      currency: '₹',
      createdAt: now,
      description: 'Sun, sand, and sea! A fun beach trip with friends.',
    );

    // Create participants
    final alice = Participant(
      id: _uuid.v4(), name: 'Alice Sharma',
      tripId: tripId, createdAt: now, avatarColor: '0xFF6C63FF',
    );
    final bob = Participant(
      id: _uuid.v4(), name: 'Bob Kumar',
      tripId: tripId, createdAt: now, avatarColor: '0xFF3B82F6',
    );
    final carol = Participant(
      id: _uuid.v4(), name: 'Carol Singh',
      tripId: tripId, createdAt: now, avatarColor: '0xFF10B981',
    );
    final dave = Participant(
      id: _uuid.v4(), name: 'Dave Patel',
      tripId: tripId, createdAt: now, avatarColor: '0xFFFF6B6B',
    );

    trip.participantIds = [alice.id, bob.id, carol.id, dave.id];

    await StorageService.saveTrip(trip);
    await StorageService.saveParticipant(alice);
    await StorageService.saveParticipant(bob);
    await StorageService.saveParticipant(carol);
    await StorageService.saveParticipant(dave);

    // Create expenses
    final allIds = [alice.id, bob.id, carol.id, dave.id];
    await StorageService.saveExpense(Expense(
      id: _uuid.v4(), tripId: tripId,
      description: 'Hotel Booking', amount: 8000,
      paidByParticipantId: alice.id, splitAmongParticipantIds: allIds,
      category: ExpenseCategory.accommodation.name,
      date: now.add(const Duration(days: 5)), createdAt: now,
    ));
    await StorageService.saveExpense(Expense(
      id: _uuid.v4(), tripId: tripId,
      description: 'Taxi to Airport', amount: 1200,
      paidByParticipantId: bob.id, splitAmongParticipantIds: allIds,
      category: ExpenseCategory.transport.name,
      date: now.add(const Duration(days: 5)), createdAt: now,
    ));
    await StorageService.saveExpense(Expense(
      id: _uuid.v4(), tripId: tripId,
      description: 'Beach Shack Dinner', amount: 2400,
      paidByParticipantId: carol.id, splitAmongParticipantIds: allIds,
      category: ExpenseCategory.food.name,
      date: now.add(const Duration(days: 6)), createdAt: now,
    ));
    await StorageService.saveExpense(Expense(
      id: _uuid.v4(), tripId: tripId,
      description: 'Water Sports', amount: 3600,
      paidByParticipantId: alice.id, splitAmongParticipantIds: allIds,
      category: ExpenseCategory.activity.name,
      date: now.add(const Duration(days: 7)), createdAt: now,
    ));
    await StorageService.saveExpense(Expense(
      id: _uuid.v4(), tripId: tripId,
      description: 'Souvenir Shopping', amount: 1800,
      paidByParticipantId: dave.id, splitAmongParticipantIds: allIds,
      category: ExpenseCategory.shopping.name,
      date: now.add(const Duration(days: 8)), createdAt: now,
    ));

    // Create itinerary
    await _seedGoaItinerary(tripId, now);
  }

  static Future<void> _seedGoaItinerary(String tripId, DateTime now) async {
    final items = [
      ItineraryItem(
        id: _uuid.v4(), tripId: tripId,
        title: 'Arrival & Hotel Check-in',
        description: 'Arrive at Goa airport, check in to hotel, freshen up',
        date: now.add(const Duration(days: 5)),
        time: '14:00', location: 'Panaji, Goa',
        category: ItineraryCategory.accommodation.name,
        createdAt: now, dayNumber: 1,
      ),
      ItineraryItem(
        id: _uuid.v4(), tripId: tripId,
        title: 'Sunset at Calangute Beach',
        description: 'Watch the beautiful sunset at one of Goa\'s most popular beaches',
        date: now.add(const Duration(days: 5)),
        time: '17:30', location: 'Calangute Beach',
        category: ItineraryCategory.sightseeing.name,
        createdAt: now, dayNumber: 1,
      ),
      ItineraryItem(
        id: _uuid.v4(), tripId: tripId,
        title: 'Morning Yoga on Beach',
        date: now.add(const Duration(days: 6)),
        time: '07:00', location: 'Baga Beach',
        category: ItineraryCategory.activity.name,
        createdAt: now, dayNumber: 2,
      ),
      ItineraryItem(
        id: _uuid.v4(), tripId: tripId,
        title: 'Water Sports Adventure',
        description: 'Jet skiing, banana boat, parasailing',
        date: now.add(const Duration(days: 6)),
        time: '10:00', location: 'Baga Beach Water Sports',
        category: ItineraryCategory.activity.name,
        createdAt: now, dayNumber: 2,
      ),
      ItineraryItem(
        id: _uuid.v4(), tripId: tripId,
        title: 'Visit Old Goa Churches',
        description: 'Explore the historic Portuguese architecture and UNESCO sites',
        date: now.add(const Duration(days: 7)),
        time: '09:30', location: 'Old Goa',
        category: ItineraryCategory.sightseeing.name,
        createdAt: now, dayNumber: 3,
      ),
    ];

    for (final item in items) {
      await StorageService.saveItineraryItem(item);
    }
  }

  static Future<void> _seedMumbaiTrip() async {
    final tripId = _uuid.v4();
    final now = DateTime.now();

    final trip = Trip(
      id: tripId,
      name: 'Mumbai City Tour 🌆',
      destination: 'Mumbai, India',
      startDate: now.subtract(const Duration(days: 10)),
      endDate: now.subtract(const Duration(days: 6)),
      participantIds: [],
      currency: '₹',
      createdAt: now.subtract(const Duration(days: 15)),
      description: 'Exploring the city of dreams - street food, landmarks, and more!',
    );

    final emma = Participant(
      id: _uuid.v4(), name: 'Emma Joshi',
      tripId: tripId, createdAt: now, avatarColor: '0xFF8B5CF6',
    );
    final raj = Participant(
      id: _uuid.v4(), name: 'Raj Mehta',
      tripId: tripId, createdAt: now, avatarColor: '0xFFF59E0B',
    );

    trip.participantIds = [emma.id, raj.id];
    await StorageService.saveTrip(trip);
    await StorageService.saveParticipant(emma);
    await StorageService.saveParticipant(raj);

    final allIds = [emma.id, raj.id];
    await StorageService.saveExpense(Expense(
      id: _uuid.v4(), tripId: tripId,
      description: 'Taj Hotel Stay', amount: 12000,
      paidByParticipantId: raj.id, splitAmongParticipantIds: allIds,
      category: ExpenseCategory.accommodation.name,
      date: now.subtract(const Duration(days: 10)), createdAt: now,
    ));
    await StorageService.saveExpense(Expense(
      id: _uuid.v4(), tripId: tripId,
      description: 'Street Food Tour', amount: 800,
      paidByParticipantId: emma.id, splitAmongParticipantIds: allIds,
      category: ExpenseCategory.food.name,
      date: now.subtract(const Duration(days: 9)), createdAt: now,
    ));
  }
}
