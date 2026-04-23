class TableInfo {
  final int id;
  final String number;
  final String type; // 'standard', 'vip'
  final int price;

  TableInfo({
    required this.id,
    required this.number,
    required this.type,
    required this.price,
  });

  factory TableInfo.fromJson(Map<String, dynamic> json) => TableInfo(
        id: json['id'],
        number: json['number'],
        type: json['type'] ?? 'standard',
        price: json['price'] ?? 0,
      );
}
