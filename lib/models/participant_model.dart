import 'package:hive/hive.dart';

part 'participant_model.g.dart';

@HiveType(typeId: 1)
class Participant extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? email;

  @HiveField(3)
  String? avatarColor;

  @HiveField(4)
  String tripId;

  @HiveField(5)
  DateTime createdAt;

  Participant({
    required this.id,
    required this.name,
    this.email,
    this.avatarColor,
    required this.tripId,
    required this.createdAt,
  });

  Participant copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarColor,
    String? tripId,
    DateTime? createdAt,
  }) {
    return Participant(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarColor: avatarColor ?? this.avatarColor,
      tripId: tripId ?? this.tripId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }
}
