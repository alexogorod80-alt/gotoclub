class Club {
  final String id;
  final String name;
  final String? address;
  final String? dressCode;
  final int loadPercent;

  Club({
    required this.id,
    required this.name,
    this.address,
    this.dressCode,
    this.loadPercent = 0,
  });

  factory Club.fromJson(Map<String, dynamic> json) => Club(
        id: json['id'],
        name: json['name'],
        address: json['address'],
        dressCode: json['dress_code'],
        loadPercent: json['load_percent'] ?? 0,
      );
}
