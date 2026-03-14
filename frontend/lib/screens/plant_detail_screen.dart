import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/device.dart';
import '../models/sensor_reading.dart';
import '../providers/app_provider.dart';
import '../widgets/sensor_chart.dart';
import '../config/app_config.dart';

class PlantDetailScreen extends StatefulWidget {
  final Device device;
  const PlantDetailScreen({super.key, required this.device});

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  int _days = AppConfig.defaultChartDays;
  String _activeSensor = 'moisture';
  SensorChart? _chart;
  bool _chartLoading = false;

  @override
  void initState() {
    super.initState();
    _loadChart();
  }

  Future<void> _loadChart() async {
    setState(() => _chartLoading = true);
    final chart = await context
        .read<AppProvider>()
        .getChart(widget.device.id, _activeSensor, days: _days);
    if (mounted) setState(() {
      _chart = chart;
      _chartLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final readings = provider.latestReadings[widget.device.id] ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(widget.device.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status row
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: readings
                        .map((r) => _StatTile(reading: r))
                        .toList(),
                  ),
                  if (readings.isEmpty)
                    const Text('No sensor data received yet'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sensor selector
                  Row(
                    children: [
                      Text('History', style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      _SensorChip(
                        label: 'Moisture',
                        icon: Icons.water_drop,
                        selected: _activeSensor == 'moisture',
                        onTap: () => _switchSensor('moisture'),
                      ),
                      const SizedBox(width: 6),
                      _SensorChip(
                        label: 'Temp',
                        icon: Icons.thermostat,
                        selected: _activeSensor == 'temperature',
                        onTap: () => _switchSensor('temperature'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Days selector
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [1, 7, 14, 31]
                          .map((d) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text('${d}d'),
                                  selected: _days == d,
                                  onSelected: (_) {
                                    setState(() => _days = d);
                                    _loadChart();
                                  },
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Chart
                  if (_chartLoading)
                    const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_chart != null)
                    SensorChartWidget(chart: _chart!)
                  else
                    const SizedBox(
                      height: 200,
                      child: Center(child: Text('No data for this period')),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Device info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Device Info', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  _InfoRow(label: 'ID', value: widget.device.id),
                  _InfoRow(label: 'Type', value: widget.device.type),
                  if (widget.device.location != null)
                    _InfoRow(label: 'Location', value: widget.device.location!),
                  _InfoRow(
                    label: 'Last seen',
                    value: widget.device.lastSeen != null
                        ? _formatRelative(widget.device.lastSeen!)
                        : 'Never',
                  ),
                  _InfoRow(
                    label: 'Status',
                    value: widget.device.isOnline() ? 'Online' : 'Offline',
                    valueColor: widget.device.isOnline() ? Colors.green : Colors.grey,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _switchSensor(String type) {
    setState(() => _activeSensor = type);
    _loadChart();
  }

  String _formatRelative(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}


class _StatTile extends StatelessWidget {
  final SensorReading reading;
  const _StatTile({required this.reading});

  @override
  Widget build(BuildContext context) {
    final icons = {
      'moisture':    Icons.water_drop,
      'temperature': Icons.thermostat,
      'light':       Icons.light_mode,
    };

    return Column(
      children: [
        Icon(icons[reading.sensorType] ?? Icons.sensors, size: 28),
        const SizedBox(height: 4),
        Text(
          '${reading.value.toStringAsFixed(1)}${reading.unit ?? ''}',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          reading.sensorType,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}


class _SensorChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SensorChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}


class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.secondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
