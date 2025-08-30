class OpeningHours {
  final String dayOfWeek; // 'monday', 'tuesday', etc.
  final String? openTime; // '09:00'
  final String? closeTime; // '22:00'
  final bool isClosed; // true if closed all day

  const OpeningHours({
    required this.dayOfWeek,
    this.openTime,
    this.closeTime,
    this.isClosed = false,
  });

  factory OpeningHours.fromJson(Map<String, dynamic> json) {
    return OpeningHours(
      dayOfWeek: json['dayOfWeek'] as String,
      openTime: json['openTime'] as String?,
      closeTime: json['closeTime'] as String?,
      isClosed: json['isClosed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'dayOfWeek': dayOfWeek,
    'openTime': openTime,
    'closeTime': closeTime,
    'isClosed': isClosed,
  };

  /// Check if restaurant is open at specific time
  bool isOpenAt(DateTime dateTime) {
    if (isClosed) return false;
    if (openTime == null || closeTime == null) return false;

    final now = SimpleTime.fromDateTime(dateTime);
    final open = SimpleTime.parse(openTime!);
    final close = SimpleTime.parse(closeTime!);

    if (open == null || close == null) return false;

    // Handle cases where closing time is after midnight
    if (close.totalMinutes < open.totalMinutes) {
      // Restaurant closes after midnight
      return now.totalMinutes >= open.totalMinutes || 
             now.totalMinutes < close.totalMinutes;
    } else {
      // Normal hours within same day
      return now.totalMinutes >= open.totalMinutes && 
             now.totalMinutes < close.totalMinutes;
    }
  }
}

class SimpleTime {
  final int hour;
  final int minute;

  const SimpleTime({required this.hour, required this.minute});

  factory SimpleTime.fromDateTime(DateTime dateTime) {
    return SimpleTime(hour: dateTime.hour, minute: dateTime.minute);
  }

  static SimpleTime? parse(String time) {
    try {
      final parts = time.split(':');
      if (parts.length != 2) return null;
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
      return SimpleTime(hour: hour, minute: minute);
    } catch (e) {
      return null;
    }
  }

  int get totalMinutes => hour * 60 + minute;

  @override
  String toString() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
