class Device {
  final String id;
  final String name;
  final String type;
  final String? location;
  final Map<String, dynamic> config;
  final DateTime? lastSeen;
  final DateTime createdAt;

  const Device({
    required this.id,
    required this.name,
    required this.type,
    this.location,
    required this.config,
    this.lastSeen,
    required this.createdAt,
  });

  factory Device.fromJson(Map<String, dynamic> j) => Device(
        id: j['id'],
        name: j['name'],
        type: j['type'],
        location: j['location'],
        config: Map<String, dynamic>.from(j['config'] ?? {}),
        lastSeen: j['last_seen'] != null ? DateTime.parse(j['last_seen']) : null,
        createdAt: DateTime.parse(j['created_at']),
      );

  /// Returns true if the device sent data in the last [minutes] minutes.
  bool isOnline({int minutes = 30}) =>
      lastSeen != null &&
      DateTime.now().difference(lastSeen!).inMinutes < minutes;
}
