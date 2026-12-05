import 'prayers.dart';

/// Represents a user-imported custom prayer timetable for a specific place.
class CustomPrayerPlace {
  final String id;
  final String name;
  final bool includesDst;
  final List<Map<String, dynamic>> prayers;

  const CustomPrayerPlace({
    required this.id,
    required this.name,
    required this.includesDst,
    required this.prayers,
  });

  /// Number of days in the 366-day table that have empty prayer times.
  int get missingDaysCount =>
      prayers.where((entry) => PrayersModel.fromJson(entry).isEmpty).length;

  CustomPrayerPlace copyWith({
    String? id,
    String? name,
    bool? includesDst,
    List<Map<String, dynamic>>? prayers,
  }) {
    return CustomPrayerPlace(
      id: id ?? this.id,
      name: name ?? this.name,
      includesDst: includesDst ?? this.includesDst,
      prayers: prayers ?? this.prayers,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'includesDst': includesDst,
        'prayers': prayers,
      };

  factory CustomPrayerPlace.fromJson(Map<String, dynamic> json) {
    final rawPrayers = json['prayers'] as List<dynamic>? ?? const [];
    return CustomPrayerPlace(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      includesDst: json['includesDst'] as bool? ?? true,
      prayers: rawPrayers
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(growable: false),
    );
  }
}
