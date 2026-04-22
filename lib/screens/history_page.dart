import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final userId = app.supabase.auth.currentUser?.id;

    // Filter all bookings and orders for this user
    final userBookings = app.bookings.values.expand((x) => x).where((b) => b.userId == userId).toList();
    final userOrders = app.orders.values.expand((x) => x).where((o) => o.userId == userId).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("История")),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              indicatorColor: Colors.purpleAccent,
              tabs: [
                Tab(text: "Брони"),
                Tab(text: "Заказы"),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildBookingsList(userBookings, app),
                  _buildOrdersList(userOrders),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingsList(List<dynamic> bookings, AppProvider app) {
    if (bookings.isEmpty) return const Center(child: Text("Нет истории броней"));
    return ListView.builder(
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final b = bookings[index];
        final club = app.clubs.firstWhere((c) => c.id == b.clubId, orElse: () => app.clubs.first);
        return ListTile(
          title: Text(club.name),
          subtitle: Text("Стол ${b.tableNumber} • ${b.startTime.toString().split('.')[0]}"),
          trailing: Text(b.status, style: TextStyle(color: b.status == 'active' ? Colors.green : Colors.grey)),
        );
      },
    );
  }

  Widget _buildOrdersList(List<dynamic> orders) {
    if (orders.isEmpty) return const Center(child: Text("Нет истории заказов"));
    return ListView.builder(
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final o = orders[index];
        return ListTile(
          title: Text(o.itemName),
          subtitle: Text("Стол ${o.tableNumber} • ${o.createdAt.toString().split('.')[0]}"),
          trailing: Text("${o.price} ₸", style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
        );
      },
    );
  }
}
