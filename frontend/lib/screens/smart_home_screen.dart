import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/home_assistant.dart';

class SmartHomeScreen extends StatefulWidget {
  const SmartHomeScreen({super.key});

  @override
  State<SmartHomeScreen> createState() => _SmartHomeScreenState();
}

class _SmartHomeScreenState extends State<SmartHomeScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final entities = _filtered(provider.haEntities);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: provider.refreshDashboard,
          ),
        ],
      ),
      body: Column(
        children: [
          // Domain filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['all', 'light', 'switch', 'sensor', 'climate']
                  .map((d) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(d == 'all' ? 'All' : d),
                          selected: _filter == d,
                          onSelected: (_) => setState(() => _filter = d),
                        ),
                      ))
                  .toList(),
            ),
          ),

          Expanded(
            child: entities.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.home_outlined, size: 64),
                        const SizedBox(height: 8),
                        const Text('No entities found'),
                        const SizedBox(height: 4),
                        Text(
                          'Check your Home Assistant configuration',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.secondary),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: entities.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) => _EntityListTile(entity: entities[i]),
                  ),
          ),
        ],
      ),
    );
  }

  List<HAEntity> _filtered(List<HAEntity> all) {
    if (_filter == 'all') return all;
    return all.where((e) => e.domain == _filter).toList();
  }
}


class _EntityListTile extends StatelessWidget {
  final HAEntity entity;
  const _EntityListTile({required this.entity});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0),
      leading: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: entity.isOn
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(entity.stateEmoji, style: const TextStyle(fontSize: 22)),
      ),
      title: Text(entity.displayName),
      subtitle: Text(
        entity.entityId,
        style: TextStyle(fontSize: 11, color: colors.secondary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            entity.state,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: entity.isUnavailable
                  ? colors.error
                  : entity.isOn
                      ? colors.primary
                      : colors.onSurfaceVariant,
            ),
          ),
          if (entity.brightnessPercent != null)
            Text(
              '${entity.brightnessPercent!.toStringAsFixed(0)}%',
              style: TextStyle(fontSize: 11, color: colors.secondary),
            ),
        ],
      ),
    );
  }
}
