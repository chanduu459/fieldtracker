class EmployeeLocation {
  const EmployeeLocation({
    required this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    this.address,
    required this.timestamp,
  });

  final String id;
  final String userId;
  final double latitude;
  final double longitude;
  final String? address;
  final DateTime timestamp;

  factory EmployeeLocation.fromMap(Map<String, dynamic> map) {
    return EmployeeLocation(
      id: map['id'].toString(),
      userId: map['user_id'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      address: map['address'] as String?,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}
