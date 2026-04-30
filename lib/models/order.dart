class Order {
  final String id;
  final String? clubId;
  final String? userId;
  final String? bookingId;
  final int tableNumber;
  final String itemName;
  final int price;
  final String status;
  final String paymentStatus;
  final DateTime createdAt;

  Order({
    required this.id,
    this.clubId,
    this.userId,
    this.bookingId,
    required this.tableNumber,
    required this.itemName,
    required this.price,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
  });

  bool get isPaid => paymentStatus == 'paid';

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'],
        clubId: json['club_id'],
        userId: json['user_id'],
        bookingId: json['booking_id'],
        tableNumber: json['table_number'],
        itemName: json['item_name'],
        price: json['price'],
        status: json['status'] ?? 'pending',
        paymentStatus: json['payment_status'] ?? 'unpaid',
        createdAt: DateTime.parse(json['created_at']),
      );
}
