import 'package:flutter/material.dart';
import '../models/home_assistant.dart';

class SmartHomeCard extends StatelessWidget {
  final List<HAEntity> entities;
  final VoidCallback? onViewAll;

  const SmartHomeCard({super.key, required this.entities, this.onViewAll});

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
                const Icon(Icons.home_outlined),
                const SizedBox(width: 8),
                Text('Smart Home', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                if (onViewAll != null)
                  TextButton(onPressed: onViewAll, child: const Text('View all')),
              ],
            ),
            const SizedBox(height: 8),
            if (entities.isEmpty)
              Text(
                'No devices found. Check Home Assistant connection.',
                style: TextStyle(color: Theme.of(context).colorScheme.secondary),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: entities.take(6).map((e) => _EntityTile(entity: e)).toList(),
              ),
          ],
        ),
      ),
    );
  }
}


class _EntityTile extends StatelessWidget {
  final HAEntity entity;
  const _EntityTile({required this.entity});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isOn = entity.isOn;
    final unavailable = entity.isUnavailable;

    return Container(
      width: 100,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isOn
            ? colors.primaryContainer
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: unavailable
            ? Border.all(color: colors.error.withOpacity(0.5))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entity.stateEmoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(
            entity.displayName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: isOn
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            entity.state,
            style: TextStyle(
              fontSize: 10,
              color: unavailable ? colors.error : colors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
