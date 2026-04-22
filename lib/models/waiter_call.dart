class WaiterCall {
  final String id;
  final String? clubId;
  final int tableNumber;
  final String status;
  final DateTime createdAt;

  WaiterCall({
    required this.id,
    this.clubId,
    required this.tableNumber,
    required this.status,
    required this.createdAt,
  });

  factory WaiterCall.fromJson(Map<String, dynamic> json) => WaiterCall(
        id: json['id'],
        clubId: json['club_id'],
        tableNumber: json['table_number'],
        status: json['status'] ?? 'pending',
        createdAt: DateTime.parse(json['created_at']),
      );
}
