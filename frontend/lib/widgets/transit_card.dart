import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transit.dart';

class TransitCard extends StatelessWidget {
  final List<StopDepartures> stops;

  const TransitCard({super.key, required this.stops});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.directions_bus_outlined),
                const SizedBox(width: 8),
                Text('Departures', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            ...stops.map((stop) => _StopSection(stop: stop)),
          ],
        ),
      ),
    );
  }
}

class _StopSection extends StatelessWidget {
  final StopDepartures stop;
  const _StopSection({required this.stop});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          stop.stopName,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.secondary),
        ),
        const SizedBox(height: 4),
        ...stop.departures.take(4).map((d) => _DepartureRow(departure: d)),
        const Divider(),
      ],
    );
  }
}

class _DepartureRow extends StatelessWidget {
  final Departure departure;
  const _DepartureRow({required this.departure});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final minutes = departure.minutesUntil;
    final delay = departure.delayMinutes;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          // Line badge
          Container(
            width: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              departure.lineCode,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Destination
          Expanded(
            child: Text(
              departure.destination,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          // Time
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                minutes <= 0
                    ? 'now'
                    : minutes < 60
                        ? '${minutes}min'
                        : DateFormat('HH:mm').format(departure.expectedDeparture),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: minutes <= 1 ? colors.error : colors.onSurface,
                ),
              ),
              if (delay > 1)
                Text(
                  '+${delay}min',
                  style: TextStyle(fontSize: 10, color: colors.error),
                ),
              if (departure.isRealtime && delay <= 1)
                Text(
                  'live',
                  style: TextStyle(fontSize: 10, color: colors.secondary),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
