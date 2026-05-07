import 'package:hive/hive.dart';

part 'itinerary_item_model.g.dart';

enum ItineraryCategory {
  sightseeing,
  food,
  transport,
  accommodation,
  activity,
  shopping,
  other,
}

@HiveType(typeId: 3)
class ItineraryItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String tripId;

  @HiveField(2)
  String title;

  @HiveField(3)
  String? description;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  String? time; // "HH:mm" format

  @HiveField(6)
  String? location;

  @HiveField(7)
  String category; // stores ItineraryCategory.name

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  bool isCompleted;

  @HiveField(10)
  int dayNumber;

  ItineraryItem({
    required this.id,
    required this.tripId,
    required this.title,
    this.description,
    required this.date,
    this.time,
    this.location,
    required this.category,
    required this.createdAt,
    this.isCompleted = false,
    required this.dayNumber,
  });

  ItineraryCategory get itineraryCategory {
    return ItineraryCategory.values.firstWhere(
      (e) => e.name == category,
      orElse: () => ItineraryCategory.other,
    );
  }

  ItineraryItem copyWith({
    String? id,
    String? tripId,
    String? title,
    String? description,
    DateTime? date,
    String? time,
    String? location,
    String? category,
    DateTime? createdAt,
    bool? isCompleted,
    int? dayNumber,
  }) {
    return ItineraryItem(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      location: location ?? this.location,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      dayNumber: dayNumber ?? this.dayNumber,
    );
  }
}
