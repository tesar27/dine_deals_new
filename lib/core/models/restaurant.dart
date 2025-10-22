import 'package:json_annotation/json_annotation.dart';
import 'opening_hours.dart';

part 'restaurant.g.dart';

@JsonSerializable()
class Restaurant {
  final String id;
  final String name;
  final String address;
  final String? description;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  final double? rating;
  final double? latitude;
  final double? longitude;
  @JsonKey(name: 'is_active')
  final bool? isActive;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'city_id')
  final int? cityId;
  final List<String>? tags;
  @JsonKey(name: 'opening_hours')
  final List<OpeningHours>? openingHours;

  const Restaurant({
    required this.id,
    required this.name,
    required this.address,
    this.description,
    this.imageUrl,
    this.rating,
    this.latitude,
    this.longitude,
    this.isActive,
    this.createdAt,
    this.cityId,
    this.tags,
    this.openingHours,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) =>
      _$RestaurantFromJson(json);
  Map<String, dynamic> toJson() => _$RestaurantToJson(this);

  Restaurant copyWith({
    String? id,
    String? name,
    String? address,
    String? description,
    String? imageUrl,
    double? rating,
    double? latitude,
    double? longitude,
    bool? isActive,
    DateTime? createdAt,
    int? cityId,
    List<String>? tags,
    List<OpeningHours>? openingHours,
  }) {
    return Restaurant(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      cityId: cityId ?? this.cityId,
      tags: tags ?? this.tags,
      openingHours: openingHours ?? this.openingHours,
    );
  }

  bool get hasValidLocation => latitude != null && longitude != null;

  /// Check if restaurant is currently open
  bool get isCurrentlyOpen {
    if (openingHours == null || openingHours!.isEmpty) {
      return true; // Assume open if no hours specified
    }

    final now = DateTime.now();
    final dayOfWeek = _getDayOfWeek(now.weekday);

    final todayHours = openingHours!.firstWhere(
      (hours) => hours.dayOfWeek.toLowerCase() == dayOfWeek,
      orElse: () => const OpeningHours(dayOfWeek: '', isClosed: true),
    );

    return todayHours.isOpenAt(now);
  }

  String _getDayOfWeek(int weekday) {
    switch (weekday) {
      case 1:
        return 'monday';
      case 2:
        return 'tuesday';
      case 3:
        return 'wednesday';
      case 4:
        return 'thursday';
      case 5:
        return 'friday';
      case 6:
        return 'saturday';
      case 7:
        return 'sunday';
      default:
        return 'monday';
    }
  }
}
