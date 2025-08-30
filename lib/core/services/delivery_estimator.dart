import 'dart:math' as math;

class DeliveryEstimator {
  static const double _averageSpeedKmh = 25.0; // Average delivery speed in km/h
  static const int _preparationTimeMin = 15; // Base preparation time
  static const int _bufferTimeMin = 5; // Additional buffer time

  /// Calculate estimated delivery time based on distance and restaurant factors
  static String calculateDeliveryTime({
    required double distanceKm,
    required String restaurantCategory,
    required bool isCurrentlyOpen,
    required double restaurantRating,
  }) {
    if (!isCurrentlyOpen) {
      return 'Closed';
    }

    // Base travel time in minutes
    double travelTime = (distanceKm / _averageSpeedKmh) * 60;
    
    // Category-based preparation time adjustments
    int preparationTime = _getPreparationTime(restaurantCategory);
    
    // Rating-based adjustment (better restaurants might be busier)
    double ratingMultiplier = restaurantRating >= 4.5 ? 1.2 : 1.0;
    
    // Peak hour adjustment (lunch: 11-14, dinner: 18-21)
    double peakMultiplier = _getPeakHourMultiplier();
    
    // Calculate total time
    double totalTime = (travelTime + preparationTime + _bufferTimeMin) * 
                      ratingMultiplier * peakMultiplier;
    
    // Round to nearest 5-minute interval
    int roundedTime = (totalTime / 5).round() * 5;
    
    // Ensure minimum delivery time
    int finalTime = math.max(roundedTime, 15);
    
    // Format as range (e.g., "25-35 min")
    int minTime = finalTime - 5;
    int maxTime = finalTime + 5;
    
    return '$minTime-$maxTime min';
  }

  static int _getPreparationTime(String category) {
    switch (category.toLowerCase()) {
      case 'fast food':
      case 'pizza':
        return 10;
      case 'asian':
      case 'chinese':
      case 'thai':
        return 20;
      case 'fine dining':
      case 'swiss':
        return 30;
      case 'coffee':
      case 'cafe':
        return 5;
      case 'burger':
      case 'sandwich':
        return 12;
      default:
        return _preparationTimeMin;
    }
  }

  static double _getPeakHourMultiplier() {
    final now = DateTime.now();
    final hour = now.hour;
    
    // Lunch peak: 11:00-14:00
    if (hour >= 11 && hour <= 14) {
      return 1.3;
    }
    
    // Dinner peak: 18:00-21:00
    if (hour >= 18 && hour <= 21) {
      return 1.4;
    }
    
    // Late night: 22:00-02:00
    if (hour >= 22 || hour <= 2) {
      return 1.1;
    }
    
    return 1.0; // Normal hours
  }

  /// Calculate delivery fee based on distance and other factors
  static double calculateDeliveryFee({
    required double distanceKm,
    required double orderValue,
    bool isPeakHour = false,
  }) {
    double baseFee = 2.50;
    double distanceFee = distanceKm * 0.80; // 80 cents per km
    
    // Free delivery for orders over 30 CHF
    if (orderValue >= 30.0) {
      return 0.0;
    }
    
    // Peak hour surcharge
    if (isPeakHour) {
      baseFee += 1.0;
    }
    
    // Cap maximum delivery fee
    double totalFee = baseFee + distanceFee;
    return math.min(totalFee, 8.50);
  }

  /// Check if current time is peak hour
  static bool get isPeakHour {
    final hour = DateTime.now().hour;
    return (hour >= 11 && hour <= 14) || (hour >= 18 && hour <= 21);
  }

  /// Get next peak/off-peak time info
  static String getNextTimeSlotInfo() {
    final now = DateTime.now();
    final hour = now.hour;
    
    if (hour < 11) {
      return 'Lunch rush starts at 11:00 AM';
    } else if (hour >= 11 && hour <= 14) {
      return 'Currently lunch rush - longer wait times';
    } else if (hour > 14 && hour < 18) {
      return 'Dinner rush starts at 6:00 PM';
    } else if (hour >= 18 && hour <= 21) {
      return 'Currently dinner rush - longer wait times';
    } else {
      return 'Off-peak hours - faster delivery';
    }
  }
}
