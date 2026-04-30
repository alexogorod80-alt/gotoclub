import 'table_info.dart';

class Club {
  final String id;
  final String name;
  final String? address;
  final String? dressCode;
  final int loadPercent;
  final String? imageUrl;
  final List<TableInfo> tables;

  Club({
    required this.id,
    required this.name,
    this.address,
    this.dressCode,
    this.loadPercent = 0,
    this.imageUrl,
    required this.tables,
  });

  factory Club.fromJson(Map<String, dynamic> json) {
    final tableConfig = json['table_config'] as Map<String, dynamic>?;
    final tablesData =
        tableConfig != null ? tableConfig['tables'] as List? : null;
    final List<TableInfo> tablesList = tablesData != null
        ? tablesData
            .map((e) => TableInfo.fromJson(e as Map<String, dynamic>))
            .toList()
        : [];

    return Club(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      dressCode: json['dress_code'],
      loadPercent: json['load_percent'] ?? 0,
      imageUrl: json['image_url'],
      tables: tablesList,
    );
  }
}
