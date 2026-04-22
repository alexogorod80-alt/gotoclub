import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/club.dart';
import '../models/menu_item.dart';

class ClubDetailPage extends StatelessWidget {
  final Club club;

  const ClubDetailPage({super.key, required this.club});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final menuItems = app.menus[club.id] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(club.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStat(Icons.people, "${club.loadPercent}%", "Загрузка"),
                  _buildStat(Icons.star, app.getAverageRating(club.id).toStringAsFixed(1), "Рейтинг"),
                  _buildStat(Icons.location_on, "Карта", "Проезд"),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purpleAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _showBookingDialog(context, app),
                    child: const Text("Забронировать стол"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.purpleAccent),
                      foregroundColor: Colors.purpleAccent,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _showCallWaiterDialog(context, app),
                    child: const Text("Позвать официанта"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text("Меню", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            if (menuItems.isEmpty)
              const Center(child: Text("Меню пока не заполнено", style: TextStyle(color: Colors.grey)))
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: menuItems.length,
                separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: IconButton(
                      icon: Icon(
                        app.currentUserProfile?.favoriteMenuItems.contains(item.id) ?? false
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => app.toggleFavoriteMenuItem(item.id),
                    ),
                    title: Text(item.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                    subtitle: Text(item.category, style: const TextStyle(color: Colors.grey)),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white10,
                        elevation: 0,
                      ),
                      onPressed: () => _showOrderDialog(context, app, item),
                      child: Text("${item.price} ₸", style: const TextStyle(color: Colors.greenAccent)),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.purpleAccent),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  void _showBookingDialog(BuildContext context, AppProvider app) {
    String table = "1";
    String name = "${app.currentUserProfile?.firstName ?? ""} ${app.currentUserProfile?.lastName ?? ""}".trim();
    final TextEditingController nameController = TextEditingController(text: name);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Забронировать стол", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: "Ваше имя", labelStyle: TextStyle(color: Colors.grey)),
              onChanged: (val) => name = val,
            ),
            const SizedBox(height: 12),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: "Номер стола (1-20)", labelStyle: TextStyle(color: Colors.grey)),
              keyboardType: TextInputType.number,
              onChanged: (val) => table = val,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Отмена")),
          TextButton(
            onPressed: () {
              app.createBooking(club.id, int.tryParse(table) ?? 1, name, DateTime.now());
              Navigator.pop(context);
            },
            child: const Text("Ок", style: TextStyle(color: Colors.purpleAccent)),
          ),
        ],
      ),
    );
  }

  void _showCallWaiterDialog(BuildContext context, AppProvider app) {
    String table = "1";
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Позвать официанта", style: TextStyle(color: Colors.white)),
        content: TextField(
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(labelText: "Ваш номер стола", labelStyle: TextStyle(color: Colors.grey)),
          keyboardType: TextInputType.number,
          onChanged: (val) => table = val,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Отмена")),
          TextButton(
            onPressed: () {
              app.callWaiter(club.id, int.tryParse(table) ?? 1);
              Navigator.pop(context);
            },
            child: const Text("Вызвать", style: TextStyle(color: Colors.purpleAccent)),
          ),
        ],
      ),
    );
  }

  void _showOrderDialog(BuildContext context, AppProvider app, MenuItem item) {
    String table = "1";
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text("Заказать ${item.name}", style: const TextStyle(color: Colors.white)),
        content: TextField(
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(labelText: "Ваш номер стола", labelStyle: TextStyle(color: Colors.grey)),
          keyboardType: TextInputType.number,
          onChanged: (val) => table = val,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Отмена")),
          TextButton(
            onPressed: () {
              app.createOrder(club.id, int.tryParse(table) ?? 1, item.name, item.price);
              Navigator.pop(context);
            },
            child: const Text("Заказать", style: TextStyle(color: Colors.purpleAccent)),
          ),
        ],
      ),
    );
  }
}
