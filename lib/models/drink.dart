class Drink {
  final String name;
  final int price;
  final String? imagePath; // путь к локальному изображению

  Drink({
    required this.name,
    required this.price,
    this.imagePath,
  });
}
