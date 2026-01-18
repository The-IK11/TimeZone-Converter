import 'package:intl/intl.dart';

class FlightTimezone {
  final String departureAirport;
  final String arrivalAirport;
  final String flightCode;
  final DateTime departureTime;
  final DateTime arrivalTime;

  FlightTimezone({
    required this.departureAirport,
    required this.arrivalAirport,
    required this.flightCode,
    required this.departureTime,
    required this.arrivalTime,
  });

  /// Get departure time formatted for display
  String getDepartureTimeFormatted(bool isLocalTime) {
    final format = DateFormat('HH:mm');
    if (isLocalTime) {
      return format.format(departureTime);
    } else {
      // Convert to UTC
      return format.format(departureTime.toUtc());
    }
  }

  /// Get arrival time formatted for display
  String getArrivalTimeFormatted(bool isLocalTime) {
    final format = DateFormat('HH:mm');
    if (isLocalTime) {
      return format.format(arrivalTime);
    } else {
      // Convert to UTC
      return format.format(arrivalTime.toUtc());
    }
  }

  /// Get the full time range for display
  String getTimeRange(bool isLocalTime) {
    final departure = getDepartureTimeFormatted(isLocalTime);
    final arrival = getArrivalTimeFormatted(isLocalTime);
    return '$departure - $arrival';
  }
}
