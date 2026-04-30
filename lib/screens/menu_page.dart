import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/menu_item.dart';

class MenuPage extends StatefulWidget {
  final String clubName;

  const MenuPage({super.key, required this.clubName});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    _tab = TabController(length: 3, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text("Меню ${widget.clubName}"),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: "🍸 Напитки"),
            Tab(text: "🍔 Еда"),
            Tab(text: "💨 Кальян"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _buildList(app.getMenu(widget.clubName, "drink")),
          _buildList(app.getMenu(widget.clubName, "food")),
          _buildList(app.getMenu(widget.clubName, "hookah")),
        ],
      ),
    );
  }

  Widget _buildList(List<MenuItem> items) {
    final app = context.read<AppProvider>();

    if (items.isEmpty) {
      return const Center(child: Text("Пока нет элементов меню"));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
      ),
      itemBuilder: (_, i) {
        final item = items[i];

        return Card(
          elevation: 4,
          child: Column(
            children: [
              Expanded(
                child: item.imagePath.isNotEmpty
                    ? Image.asset(item.imagePath, fit: BoxFit.cover)
                    : const Icon(Icons.fastfood, size: 80),
              ),
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: Column(
                  children: [
                    Text(item.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text("${item.price} ₸"),
                    ElevatedButton(
                      onPressed: () => _selectTable(context, app, item),
                      child: const Text("Заказать"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 🔥 Выбор стола для заказа
  void _selectTable(BuildContext context, AppProvider app, MenuItem item) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          shrinkWrap: true,
          itemCount: 12,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
          ),
          itemBuilder: (_, i) {
            final table = i + 1;

            return GestureDetector(
              onTap: () async {
                await app.addOrder(
                  widget.clubName,
                  table,
                  item.name,
                  item.price,
                );

                if (!context.mounted) return;

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Стол $table заказал ${item.name}")),
                );
              },
              child: Card(
                color: Colors.green,
                child: Center(
                  child: Text(
                    "Стол $table",
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
