import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/club.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  Club? selectedClub;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    if (app.clubs.isEmpty) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    
    selectedClub ??= app.clubs.first;

    final clubOrders = app.orders[selectedClub!.id] ?? [];
    final clubBookings = app.bookings[selectedClub!.id] ?? [];
    final totalIncome = clubOrders.fold<int>(0, (sum, o) => sum + o.price);
    final avgRating = app.getAverageRating(selectedClub!.id);

    return Scaffold(
      appBar: AppBar(
        title: Text("Admin: ${selectedClub!.name}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            onPressed: () => _showClubPicker(context, app),
            tooltip: "Сменить клуб",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                _buildKpiCard("Доход", "${totalIncome} ₸", Colors.green),
                const SizedBox(width: 16),
                _buildKpiCard("Рейтинг", avgRating.toStringAsFixed(1), Colors.orange, icon: Icons.star),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              color: const Color(0xFF1E293B),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Загрузка клуба", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 10),
                    Slider(
                      value: selectedClub!.loadPercent.toDouble(),
                      max: 100,
                      activeColor: Colors.purpleAccent,
                      onChanged: (val) {
                        app.updateClubLoad(selectedClub!.id, val.toInt());
                      },
                    ),
                    Center(child: Text("${selectedClub!.loadPercent}%", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.purpleAccent))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: "Последние заказы",
              children: clubOrders.reversed.take(5).map((o) => ListTile(
                title: Text(o.itemName, style: const TextStyle(color: Colors.white)),
                subtitle: Text("Стол ${o.tableNumber} • ${o.createdAt.hour}:${o.createdAt.minute}", style: const TextStyle(color: Colors.grey)),
                trailing: Text("${o.price} ₸", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              )).toList(),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: "Бронирования",
              children: clubBookings.map((b) => ListTile(
                title: Text(b.visitorName ?? "Аноним", style: const TextStyle(color: Colors.white)),
                subtitle: Text("Стол ${b.tableNumber}", style: const TextStyle(color: Colors.grey)),
                trailing: Text("${b.startTime.hour}:${b.startTime.minute}", style: const TextStyle(color: Colors.purpleAccent)),
              )).toList(),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: "Персонал",
              children: app.allProfiles.where((p) => p.role != 'visitor').map((p) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: p.role == 'admin' ? Colors.orangeAccent : Colors.tealAccent,
                  child: Icon(p.role == 'admin' ? Icons.admin_panel_settings : Icons.person),
                ),
                title: Text("${p.firstName ?? ""} ${p.lastName ?? ""}", style: const TextStyle(color: Colors.white)),
                subtitle: Text(p.role, style: const TextStyle(color: Colors.grey)),
                trailing: Text(p.email ?? "", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, Color color, {IconData? icon}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: color, fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                if (icon != null) ...[const SizedBox(width: 4), Icon(icon, color: color, size: 24)],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
          ),
          child: children.isEmpty 
            ? const Padding(padding: EdgeInsets.all(20), child: Center(child: Text("Данных нет", style: TextStyle(color: Colors.grey))))
            : Column(children: children),
        ),
      ],
    );
  }

  void _showClubPicker(BuildContext context, AppProvider app) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F172A),
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: app.clubs.map((c) => ListTile(
          title: Text(c.name, style: const TextStyle(color: Colors.white)),
          onTap: () {
            setState(() => selectedClub = c);
            Navigator.pop(context);
          },
        )).toList(),
      ),
    );
  }
}
