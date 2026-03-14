import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../config/app_config.dart';
import '../widgets/weather_card.dart';
import '../widgets/transit_card.dart';
import '../widgets/plant_card.dart';
import '../widgets/smart_home_card.dart';
import 'plant_detail_screen.dart';
import 'smart_home_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(
      Duration(seconds: AppConfig.dashboardRefreshSeconds),
      (_) => context.read<AppProvider>().refreshDashboard(),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: provider.refreshDashboard,
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'logout') provider.logout();
              if (v == 'smart_home') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SmartHomeScreen()),
                );
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'smart_home', child: Text('Smart Home')),
              const PopupMenuItem(value: 'logout', child: Text('Log out')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: provider.refreshDashboard,
        child: _buildBody(provider),
      ),
    );
  }

  Widget _buildBody(AppProvider provider) {
    if (provider.dashboardState == LoadState.loading && provider.devices.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.dashboardState == LoadState.error && provider.devices.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 8),
            Text(provider.dashboardError ?? 'Unknown error'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: provider.refreshDashboard,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Weather
        if (provider.weather != null)
          WeatherCard(weather: provider.weather!),

        const SizedBox(height: 12),

        // Transit
        if (provider.transit.isNotEmpty)
          TransitCard(stops: provider.transit),

        const SizedBox(height: 12),

        // Plant monitors
        if (provider.devices.any((d) => d.type == 'plant_monitor')) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Plants',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
            ),
          ),
          ...provider.devices
              .where((d) => d.type == 'plant_monitor')
              .map((device) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: PlantCard(
                      device: device,
                      readings: provider.latestReadings[device.id] ?? [],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlantDetailScreen(device: device),
                        ),
                      ),
                    ),
                  )),
        ],

        const SizedBox(height: 4),

        // Smart home
        SmartHomeCard(
          entities: provider.haEntities,
          onViewAll: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SmartHomeScreen()),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }
}
