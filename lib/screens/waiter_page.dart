import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/club.dart';
import '../theme/app_colors.dart';
import '../widgets/shadcn/card.dart';
import '../widgets/shadcn/badge.dart';
import '../widgets/shadcn/tabs.dart';
import '../widgets/shadcn/button.dart';

class WaiterPage extends StatefulWidget {
  const WaiterPage({super.key});

  @override
  State<WaiterPage> createState() => _WaiterPageState();
}

class _WaiterPageState extends State<WaiterPage> {
  Club? selectedClub;
  int _activeTab = 0; // 0: Вызовы, 1: Заказы

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    if (app.clubs.isEmpty)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    selectedClub ??= app.clubs.first;

    final clubCalls = app.waiterCalls[selectedClub!.id] ?? [];
    final clubOrders = app.orders[selectedClub!.id] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Панель официанта"),
        actions: [
          ShadcnButton(
            variant: ButtonVariant.ghost,
            onPressed: () => _showClubPicker(context, app),
            child: Row(
              children: [
                Text(selectedClub!.name,
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.bold)),
                const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ShadcnTabs(
              tabs: const ["Вызовы", "Заказы"],
              selectedIndex: _activeTab,
              onTabChanged: (i) => setState(() => _activeTab = i),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _activeTab == 0
                  ? _buildCallsList(clubCalls)
                  : _buildOrdersList(clubOrders, app),
            ),
          ],
        ),
      ),
    );
  }

  void _showClubPicker(BuildContext context, AppProvider app) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: app.clubs
            .map((c) => ListTile(
                  title:
                      Text(c.name, style: const TextStyle(color: Colors.white)),
                  selected: selectedClub?.id == c.id,
                  onTap: () {
                    setState(() => selectedClub = c);
                    Navigator.pop(context);
                  },
                ))
            .toList(),
      ),
    );
  }

  Widget _buildCallsList(List<dynamic> calls) {
    if (calls.isEmpty)
      return const Center(
          child: Text("Вызовов нет",
              style: TextStyle(color: AppColors.mutedForeground)));
    return ListView.separated(
      itemCount: calls.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final call = calls[index];
        return ShadcnCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: AppColors.destructive.withOpacity(0.1),
                    shape: BoxShape.circle),
                child: const Icon(Icons.notifications_active,
                    color: AppColors.destructive, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Стол ${call.tableNumber}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.white)),
                    Text(
                        "Вызван в ${call.createdAt.hour}:${call.createdAt.minute}",
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              ShadcnButton(
                size: ButtonSize.sm,
                onPressed: () {
                  context
                      .read<AppProvider>()
                      .resolveWaiterCall(selectedClub!.id, call.id);
                },
                child: const Text("Принято"),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrdersList(List<dynamic> orders, AppProvider app) {
    if (orders.isEmpty)
      return const Center(
          child: Text("Заказов нет",
              style: TextStyle(color: AppColors.mutedForeground)));
    return ListView.separated(
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orders[index];
        final isReady = order.status == 'ready';

        return ShadcnCard(
          key: ValueKey(order.id), // Added unique key
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.itemName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white)),
                    Text("Стол ${order.tableNumber}",
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ShadcnBadge(
                    color: isReady ? AppColors.success : Colors.orange,
                    child: Text(isReady ? "ГОТОВО" : "ГОТОВИТСЯ"),
                  ),
                  const SizedBox(height: 8),
                  Switch(
                    value: isReady,
                    activeColor: AppColors.success,
                    onChanged: (val) {
                      app.updateOrderStatus(selectedClub!.id, order.id,
                          val ? 'ready' : 'pending');
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
