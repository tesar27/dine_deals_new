import 'package:json_annotation/json_annotation.dart';

part 'city.g.dart';

@JsonSerializable()
class City {
  final int id;
  final String name;
  final double? latitude;
  final double? longitude;
  final String? country;

  const City({
    required this.id,
    required this.name,
    this.latitude,
    this.longitude,
    this.country,
  });

  // Added: safe Map -> City constructor to handle strings/locale commas and missing fields
  factory City.fromMap(Map<String, dynamic> map) {
    int parseId(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      final s = v.toString();
      return int.tryParse(s) ?? double.tryParse(s)?.toInt() ?? 0;
    }

    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      final s = v.toString().trim().replaceAll(',', '.');
      return double.tryParse(s);
    }

    return City(
      id: parseId(map['id']),
      name: (map['name'] ?? '').toString(),
      latitude: parseDouble(map['latitude']),
      longitude: parseDouble(map['longitude']),
      country: map['country']?.toString(),
    );
  }

  factory City.fromJson(Map<String, dynamic> json) => _$CityFromJson(json);
  Map<String, dynamic> toJson() => _$CityToJson(this);

  City copyWith({
    int? id,
    String? name,
    double? latitude,
    double? longitude,
    String? country,
  }) {
    return City(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      country: country ?? this.country,
    );
  }
}
