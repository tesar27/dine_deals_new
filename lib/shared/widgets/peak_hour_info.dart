import 'package:flutter/material.dart';

class PeakHourInfo extends StatelessWidget {
  const PeakHourInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final peakInfo = _getPeakHourInfo();

    if (!peakInfo.showWarning) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            peakInfo.isCurrentlyPeak
                ? Colors.orange.withValues(alpha: 0.1)
                : Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color:
              peakInfo.isCurrentlyPeak
                  ? Colors.orange.withValues(alpha: 0.3)
                  : Colors.blue.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            peakInfo.isCurrentlyPeak
                ? Icons.schedule_outlined
                : Icons.info_outline,
            color:
                peakInfo.isCurrentlyPeak
                    ? Colors.orange[700]
                    : Colors.blue[700],
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              peakInfo.message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color:
                    peakInfo.isCurrentlyPeak
                        ? Colors.orange[700]
                        : Colors.blue[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _PeakHourData _getPeakHourInfo() {
    final now = DateTime.now();
    final hour = now.hour;
    final minute = now.minute;

    // Lunch rush: 11:00-14:00
    if (hour >= 11 && hour <= 14) {
      return _PeakHourData(
        isCurrentlyPeak: true,
        showWarning: true,
        message:
            'Currently lunch rush - expect longer delivery times (${_getTimeUntilOffPeak(14, 0)})',
      );
    }

    // Dinner rush: 18:00-21:00
    if (hour >= 18 && hour <= 21) {
      return _PeakHourData(
        isCurrentlyPeak: true,
        showWarning: true,
        message:
            'Currently dinner rush - expect longer delivery times (${_getTimeUntilOffPeak(21, 0)})',
      );
    }

    // Warning before lunch rush (10:30-11:00)
    if (hour == 10 && minute >= 30) {
      return _PeakHourData(
        isCurrentlyPeak: false,
        showWarning: true,
        message: 'Lunch rush starting soon - order now for faster delivery!',
      );
    }

    // Warning before dinner rush (17:30-18:00)
    if (hour == 17 && minute >= 30) {
      return _PeakHourData(
        isCurrentlyPeak: false,
        showWarning: true,
        message: 'Dinner rush starting soon - order now for faster delivery!',
      );
    }

    // Off-peak hours message (morning 6-10)
    if (hour >= 6 && hour < 10) {
      return _PeakHourData(
        isCurrentlyPeak: false,
        showWarning: true,
        message:
            '🌅 Perfect time to order - off-peak hours mean faster delivery!',
      );
    }

    // Off-peak hours message (afternoon 14-17)
    if (hour >= 14 && hour < 17) {
      return _PeakHourData(
        isCurrentlyPeak: false,
        showWarning: true,
        message: '☕ Great time to order - restaurants are less busy right now!',
      );
    }

    return _PeakHourData(
      isCurrentlyPeak: false,
      showWarning: false,
      message: '',
    );
  }

  String _getTimeUntilOffPeak(int endHour, int endMinute) {
    final now = DateTime.now();
    final endTime = DateTime(now.year, now.month, now.day, endHour, endMinute);
    final difference = endTime.difference(now);

    if (difference.inMinutes <= 60) {
      return '${difference.inMinutes} min left';
    } else {
      final hours = difference.inHours;
      final minutes = difference.inMinutes % 60;
      return '${hours}h ${minutes}m left';
    }
  }
}

class _PeakHourData {
  final bool isCurrentlyPeak;
  final bool showWarning;
  final String message;

  _PeakHourData({
    required this.isCurrentlyPeak,
    required this.showWarning,
    required this.message,
  });
}
