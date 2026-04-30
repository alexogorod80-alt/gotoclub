class Booking {
  final String id;
  final String? clubId;
  final String? userId;
  final int tableNumber;
  final String? visitorName;
  final DateTime startTime;
  final DateTime? endTime;
  final String status;

  Booking({
    required this.id,
    this.clubId,
    this.userId,
    required this.tableNumber,
    this.visitorName,
    required this.startTime,
    this.endTime,
    required this.status,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'],
        clubId: json['club_id'],
        userId: json['user_id'],
        tableNumber: json['table_number'],
        visitorName: json['visitor_name'],
        startTime: DateTime.parse(json['start_time']),
        endTime:
            json['end_time'] != null ? DateTime.parse(json['end_time']) : null,
        status: json['status'] ?? 'active',
      );
}
