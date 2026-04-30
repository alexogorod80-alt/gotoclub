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

  String get imagePath {
    switch (name.toLowerCase()) {
      case 'vodka':
        return 'assets/images/vodka.jpeg';
      case 'whiskey':
        return 'assets/images/whiskey.jpeg';
      case 'mojito':
        return 'assets/images/mojito.jpeg';
      case 'martini':
        return 'assets/images/martini.jpeg';
      case 'zima':
        return 'assets/images/zima.jpeg';
      case 'bhb':
        return 'assets/images/bhb.jpeg';
      case 'myata':
        return 'assets/images/myata.jpeg';
      default:
        return '';
    }
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'],
        clubId: json['club_id'],
        name: json['name'],
        category: json['category'],
        price: json['price'],
        description: json['description'],
      );
}
