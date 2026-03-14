class Departure {
  final String lineCode;
  final String transportMode;
  final String destination;
  final DateTime expectedDeparture;
  final DateTime aimedDeparture;
  final bool isRealtime;

  const Departure({
    required this.lineCode,
    required this.transportMode,
    required this.destination,
    required this.expectedDeparture,
    required this.aimedDeparture,
    required this.isRealtime,
  });

  factory Departure.fromJson(Map<String, dynamic> j) => Departure(
        lineCode: j['line_code'],
        transportMode: j['transport_mode'],
        destination: j['destination'],
        expectedDeparture: DateTime.parse(j['expected_departure']).toLocal(),
        aimedDeparture: DateTime.parse(j['aimed_departure']).toLocal(),
        isRealtime: j['is_realtime'],
      );

  /// Delay in minutes (positive = late, negative = early)
  int get delayMinutes =>
      expectedDeparture.difference(aimedDeparture).inMinutes;

  /// Minutes until departure from now
  int get minutesUntil =>
      expectedDeparture.difference(DateTime.now()).inMinutes;

  String get modeEmoji {
    switch (transportMode) {
      case 'bus':   return '🚌';
      case 'tram':  return '🚋';
      case 'metro': return '🚇';
      case 'rail':  return '🚆';
      case 'ferry': return '⛴️';
      default:      return '🚌';
    }
  }
}


class StopDepartures {
  final String stopId;
  final String stopName;
  final List<Departure> departures;

  const StopDepartures({
    required this.stopId,
    required this.stopName,
    required this.departures,
  });

  factory StopDepartures.fromJson(Map<String, dynamic> j) => StopDepartures(
        stopId: j['stop_id'],
        stopName: j['stop_name'],
        departures: (j['departures'] as List)
            .map((d) => Departure.fromJson(d))
            .toList(),
      );
}
