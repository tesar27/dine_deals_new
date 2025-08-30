import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';

part 'restaurant_model.freezed.dart';
part 'restaurant_model.g.dart';

@freezed
class Restaurant with _$Restaurant {
  const factory Restaurant({
    required String id,
    required String name,
    required String description,
    required String imageUrl,
    required String category,
    required double rating,
    required int reviewCount,
    required String deliveryTime,
    required double deliveryFee,
    required double minimumOrder,
    required bool isOpen,
    required String address,
    required String city,
    required String country,
    required double latitude,
    required double longitude,
    required List<String> tags,
    @Default([]) List<MenuItem> menu,
    @Default(false) bool isFavorite,
    @Default(false) bool isPromoted,
    String? promoText,
    double? discountPercentage,
  }) = _Restaurant;

  factory Restaurant.fromJson(Map<String, dynamic> json) =>
      _$RestaurantFromJson(json);
}

extension RestaurantStatus on Restaurant {
  /// Get real-time open/closed status based on current time
  /// For now, simulate dynamic status based on time of day
  bool get isCurrentlyOpen {
    final now = DateTime.now();
    final hour = now.hour;
    
    // Simple logic: most restaurants are closed from 2 AM to 6 AM
    if (hour >= 2 && hour < 6) {
      return false;
    }
    
    // Different categories have different typical hours
    switch (category.toLowerCase()) {
      case 'cafe':
      case 'coffee':
        return hour >= 6 && hour < 22; // 6 AM - 10 PM
      case 'bar':
      case 'pub':
        return hour >= 16 && hour < 2; // 4 PM - 2 AM
      case 'breakfast':
        return hour >= 6 && hour < 15; // 6 AM - 3 PM
      default:
        return hour >= 8 && hour < 23; // 8 AM - 11 PM for most restaurants
    }
  }

  /// Get status text for UI display
  String get statusText {
    if (isCurrentlyOpen) {
      return 'Open';
    } else {
      final now = DateTime.now();
      final hour = now.hour;
      
      if (hour >= 2 && hour < 6) {
        return 'Closed';
      } else if (hour < 8) {
        return 'Opens at 8:00 AM';
      } else {
        return 'Closed';
      }
    }
  }

  /// Get status color for UI
  Color get statusColor {
    return isCurrentlyOpen ? Colors.green : Colors.red;
  }

  /// Get dynamic delivery time based on current conditions
  String get dynamicDeliveryTime {
    if (!isCurrentlyOpen) {
      return 'Closed';
    }

    // In a real app, this would use actual user location for distance calculation
    final now = DateTime.now();
    final hour = now.hour;
    
    // Base time varies by category
    int baseTime = _getCategoryBaseTime(category);
    
    // Peak hour adjustment
    double peakMultiplier = 1.0;
    if ((hour >= 11 && hour <= 14) || (hour >= 18 && hour <= 21)) {
      peakMultiplier = 1.3; // 30% longer during peak hours
    }
    
    // Rating-based adjustment (popular restaurants might be busier)
    double ratingMultiplier = rating >= 4.5 ? 1.2 : 1.0;
    
    // Calculate final time
    int finalTime = (baseTime * peakMultiplier * ratingMultiplier).round();
    
    // Create range
    int minTime = (finalTime * 0.9).round();
    int maxTime = (finalTime * 1.1).round();
    
    // Ensure minimums
    minTime = minTime < 15 ? 15 : minTime;
    maxTime = maxTime < 20 ? 20 : maxTime;
    
    return '$minTime-$maxTime min';
  }

  /// Get base delivery time by category
  int _getCategoryBaseTime(String category) {
    switch (category.toLowerCase()) {
      case 'fast food':
      case 'pizza':
        return 20;
      case 'asian':
      case 'chinese':
      case 'thai':
        return 30;
      case 'fine dining':
      case 'swiss':
        return 45;
      case 'coffee':
      case 'cafe':
        return 15;
      case 'burger':
      case 'sandwich':
        return 25;
      default:
        return 30;
    }
  }
}

@freezed
class MenuItem with _$MenuItem {
  const factory MenuItem({
    required String id,
    required String name,
    required String description,
    required double price,
    required String imageUrl,
    required String category,
    @Default([]) List<String> allergens,
    @Default([]) List<MenuItemOption> options,
    @Default(true) bool isAvailable,
    @Default(false) bool isPopular,
    @Default(false) bool isVegetarian,
    @Default(false) bool isVegan,
    @Default(false) bool isGlutenFree,
    String? preparationTime,
  }) = _MenuItem;

  factory MenuItem.fromJson(Map<String, dynamic> json) =>
      _$MenuItemFromJson(json);
}

@freezed
class MenuItemOption with _$MenuItemOption {
  const factory MenuItemOption({
    required String id,
    required String name,
    required String type, // 'size', 'extras', 'choices'
    required bool isRequired,
    @Default([]) List<MenuItemChoice> choices,
    int? maxChoices,
    int? minChoices,
  }) = _MenuItemOption;

  factory MenuItemOption.fromJson(Map<String, dynamic> json) =>
      _$MenuItemOptionFromJson(json);
}

@freezed
class MenuItemChoice with _$MenuItemChoice {
  const factory MenuItemChoice({
    required String id,
    required String name,
    required double price,
    @Default(true) bool isAvailable,
  }) = _MenuItemChoice;

  factory MenuItemChoice.fromJson(Map<String, dynamic> json) =>
      _$MenuItemChoiceFromJson(json);
}

enum RestaurantCategory {
  pizza,
  burger,
  sushi,
  indian,
  chinese,
  italian,
  mexican,
  thai,
  healthy,
  dessert,
  coffee,
  breakfast,
  lunch,
  dinner,
  fastFood,
  fineDining,
}
