import 'package:flutter/material.dart';
import '../models/device.dart';
import '../models/sensor_reading.dart';
import '../config/app_config.dart';

class PlantCard extends StatelessWidget {
  final Device device;
  final List<SensorReading> readings;
  final VoidCallback? onTap;

  const PlantCard({
    super.key,
    required this.device,
    required this.readings,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final moisture = _reading('moisture');
    final temperature = _reading('temperature');
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('🌿', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(device.name,
                            style: Theme.of(context).textTheme.titleMedium),
                        if (device.location != null)
                          Text(
                            device.location!,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: colors.secondary),
                          ),
                      ],
                    ),
                  ),
                  // Online indicator
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: device.isOnline() ? Colors.green : Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (moisture != null) _MoistureBar(value: moisture.value),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                children: [
                  if (moisture != null)
                    _ReadingChip(
                      icon: Icons.water_drop,
                      label: '${moisture.value.toStringAsFixed(0)}%',
                      color: _moistureColor(moisture.value, colors),
                    ),
                  if (temperature != null)
                    _ReadingChip(
                      icon: Icons.thermostat,
                      label: '${temperature.value.toStringAsFixed(1)}°C',
                    ),
                  if (readings.isEmpty)
                    Text(
                      'No data yet',
                      style: TextStyle(color: colors.secondary, fontSize: 13),
                    ),
                ],
              ),
              if (moisture != null && moisture.value < AppConfig.moistureDangerThreshold)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber, size: 16, color: colors.error),
                      const SizedBox(width: 4),
                      Text(
                        'Needs watering!',
                        style: TextStyle(color: colors.error, fontSize: 12),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  SensorReading? _reading(String type) {
    try {
      return readings.firstWhere((r) => r.sensorType == type);
    } catch (_) {
      return null;
    }
  }

  Color _moistureColor(double value, ColorScheme colors) {
    if (value < AppConfig.moistureDangerThreshold) return colors.error;
    if (value < AppConfig.moistureWarningThreshold) return Colors.orange;
    return Colors.green;
  }
}


class _MoistureBar extends StatelessWidget {
  final double value; // 0–100
  const _MoistureBar({required this.value});

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 100.0) / 100.0;
    final color = value < AppConfig.moistureDangerThreshold
        ? Colors.red
        : value < AppConfig.moistureWarningThreshold
            ? Colors.orange
            : Colors.green;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Moisture', style: Theme.of(context).textTheme.bodySmall),
            Text(
              '${value.toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: clamped,
            minHeight: 8,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}


class _ReadingChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _ReadingChip({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color ?? Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 13, color: color)),
      ],
    );
  }
}
