class HAEntity {
  final String entityId;
  final String? friendlyName;
  final String state;
  final Map<String, dynamic> attributes;
  final DateTime lastUpdated;

  const HAEntity({
    required this.entityId,
    this.friendlyName,
    required this.state,
    required this.attributes,
    required this.lastUpdated,
  });

  factory HAEntity.fromJson(Map<String, dynamic> j) => HAEntity(
        entityId: j['entity_id'],
        friendlyName: j['friendly_name'],
        state: j['state'],
        attributes: Map<String, dynamic>.from(j['attributes'] ?? {}),
        lastUpdated: DateTime.parse(j['last_updated']),
      );

  String get domain => entityId.split('.').first;
  String get displayName => friendlyName ?? entityId;

  bool get isOn => state == 'on';
  bool get isOff => state == 'off';
  bool get isUnavailable => state == 'unavailable' || state == 'unknown';

  /// Brightness as a percentage (0–100), only valid for light entities.
  double? get brightnessPercent {
    final b = attributes['brightness'];
    if (b == null) return null;
    return (b as num).toDouble() / 255.0 * 100.0;
  }

  String get stateEmoji {
    if (isUnavailable) return '❓';
    switch (domain) {
      case 'light':  return isOn ? '💡' : '🔵';
      case 'switch': return isOn ? '✅' : '⭕';
      case 'sensor': return '📡';
      default:       return isOn ? '✅' : '⭕';
    }
  }
}
