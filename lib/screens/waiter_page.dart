import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/club.dart';

class WaiterPage extends StatefulWidget {
  const WaiterPage({super.key});

  @override
  State<WaiterPage> createState() => _WaiterPageState();
}

class _WaiterPageState extends State<WaiterPage> {
  Club? selectedClub;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    if (app.clubs.isEmpty) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    
    selectedClub ??= app.clubs.first;

    final clubCalls = app.waiterCalls[selectedClub!.id] ?? [];
    final clubOrders = app.orders[selectedClub!.id] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Waiter Panel"),
        actions: [
          TextButton(
            onPressed: () => _showClubPicker(context, app),
            child: Text(selectedClub!.name, style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              indicatorColor: Colors.purpleAccent,
              labelColor: Colors.purpleAccent,
              unselectedLabelColor: Colors.grey,
              tabs: [
                Tab(text: "Вызовы", icon: Icon(Icons.notifications_active)),
                Tab(text: "Заказы", icon: Icon(Icons.receipt_long)),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildCallsList(clubCalls),
                  _buildOrdersList(clubOrders),
                ],
              ),
            ),
          ],
        ),
      ),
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

  Widget _buildCallsList(List<dynamic> calls) {
    if (calls.isEmpty) return const Center(child: Text("Вызовов нет", style: TextStyle(color: Colors.grey)));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: calls.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final call = calls[index];
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.withOpacity(0.3)),
          ),
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Colors.red, child: Icon(Icons.priority_high, color: Colors.white)),
            title: Text("Стол ${call.tableNumber}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text("Вызван в ${call.createdAt.hour}:${call.createdAt.minute}", style: const TextStyle(color: Colors.grey)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white10),
              onPressed: () {
                context.read<AppProvider>().resolveWaiterCall(selectedClub!.id, call.id);
              },
              child: const Text("Ок", style: TextStyle(color: Colors.greenAccent)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrdersList(List<dynamic> orders) {
    if (orders.isEmpty) return const Center(child: Text("Заказов нет", style: TextStyle(color: Colors.grey)));
    final app = context.read<AppProvider>();
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orders[index];
        final isReady = order.status == 'ready';

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            title: Text(order.itemName, style: const TextStyle(color: Colors.white)),
            subtitle: Text("Стол ${order.tableNumber} • ${order.status}", style: TextStyle(color: isReady ? Colors.greenAccent : Colors.orangeAccent)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("${order.price} ₸", style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Switch(
                  value: isReady,
                  activeColor: Colors.greenAccent,
                  onChanged: (val) {
                    app.updateOrderStatus(selectedClub!.id, order.id, val ? 'ready' : 'pending');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
