class MenuItem {
  final String id;
  final String? clubId;
  final String name;
  final String category;
  final int price;
  final String? description;

  MenuItem({
    required this.id,
    this.clubId,
    required this.name,
    required this.category,
    required this.price,
    this.description,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'],
        clubId: json['club_id'],
        name: json['name'],
        category: json['category'],
        price: json['price'],
        description: json['description'],
      );
}
