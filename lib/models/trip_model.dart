import 'package:hive/hive.dart';

part 'trip_model.g.dart';

@HiveType(typeId: 0)
class Trip extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String destination;

  @HiveField(3)
  DateTime startDate;

  @HiveField(4)
  DateTime endDate;

  @HiveField(5)
  String? coverImagePath;

  @HiveField(6)
  List<String> participantIds;

  @HiveField(7)
  String currency;

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  bool isSynced;

  @HiveField(10)
  String? description;

  Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.coverImagePath,
    required this.participantIds,
    this.currency = '₹',
    required this.createdAt,
    this.isSynced = false,
    this.description,
  });

  Trip copyWith({
    String? id,
    String? name,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    String? coverImagePath,
    List<String>? participantIds,
    String? currency,
    DateTime? createdAt,
    bool? isSynced,
    String? description,
  }) {
    return Trip(
      id: id ?? this.id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      participantIds: participantIds ?? this.participantIds,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
      description: description ?? this.description,
    );
  }

  int get durationDays => endDate.difference(startDate).inDays + 1;

  bool get isUpcoming => startDate.isAfter(DateTime.now());
  bool get isOngoing => DateTime.now().isAfter(startDate) && DateTime.now().isBefore(endDate);
  bool get isCompleted => endDate.isBefore(DateTime.now());

  String get status {
    if (isUpcoming) return 'Upcoming';
    if (isOngoing) return 'Ongoing';
    return 'Completed';
  }
}
