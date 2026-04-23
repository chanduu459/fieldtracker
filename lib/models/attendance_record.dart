class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.userId,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
    this.workHours,
  });

  final String id;
  final String userId;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final String status;
  final double? workHours;

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map['id'].toString(),
      userId: map['user_id'] as String,
      date: DateTime.parse(map['date'] as String),
      checkIn: DateTime.tryParse((map['check_in'] ?? '').toString()),
      checkOut: DateTime.tryParse((map['check_out'] ?? '').toString()),
      status: map['status'] as String? ?? 'present',
      workHours: (map['work_hours'] as num?)?.toDouble(),
    );
  }
}
