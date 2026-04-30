import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/club.dart';
import '../models/order.dart' as wm;
import '../theme/app_colors.dart';
import '../widgets/shadcn/card.dart';
import '../widgets/shadcn/badge.dart';
import '../widgets/shadcn/button.dart';
import '../widgets/shadcn/tabs.dart';

class WaiterPage extends StatefulWidget {
  const WaiterPage({super.key});

  @override
  State<WaiterPage> createState() => _WaiterPageState();
}

class _WaiterPageState extends State<WaiterPage> {
  int _activeTab = 0; // 0: Вызовы, 1: Активные заказы

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    if (app.clubs.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final assignedClubId = app.currentUserProfile?.clubId;
    Club? club;
    if (assignedClubId != null) {
      try {
        club = app.clubs.firstWhere((c) => c.id == assignedClubId);
      } catch (_) {
        club = null;
      }
    }

    if (club == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Панель официанта")),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              "Вы не привязаны к заведению. Обратитесь к администратору.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mutedForeground, fontSize: 14),
            ),
          ),
        ),
      );
    }

    final clubCalls = app.waiterCalls[club.id] ?? [];
    final activeOrders = (app.orders[club.id] ?? [])
        .where((o) => o.status != 'served' && o.status != 'cancelled')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Панель официанта"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                club.name,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ShadcnTabs(
              tabs: [
                "Вызовы (${clubCalls.length})",
                "Активные заказы (${activeOrders.length})",
              ],
              selectedIndex: _activeTab,
              onTabChanged: (i) => setState(() => _activeTab = i),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _activeTab == 0
                  ? _buildCallsList(clubCalls, club.id)
                  : _buildActiveOrdersList(activeOrders, club.id, app),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallsList(List<dynamic> calls, String clubId) {
    if (calls.isEmpty) {
      return const Center(
        child: Text(
          "Вызовов нет",
          style: TextStyle(color: AppColors.mutedForeground),
        ),
      );
    }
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
                  color: AppColors.destructive.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_active,
                  color: AppColors.destructive,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Стол ${call.tableNumber}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "Вызван в ${call.createdAt.hour.toString().padLeft(2, '0')}:${call.createdAt.minute.toString().padLeft(2, '0')}",
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              ShadcnButton(
                size: ButtonSize.sm,
                onPressed: () {
                  context
                      .read<AppProvider>()
                      .resolveWaiterCall(clubId, call.id);
                },
                child: const Text("Принято"),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActiveOrdersList(
      List<wm.Order> orders, String clubId, AppProvider app) {
    if (orders.isEmpty) {
      return const Center(
        child: Text(
          "Активных заказов нет",
          style: TextStyle(color: AppColors.mutedForeground),
        ),
      );
    }
    return ListView.separated(
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orders[index];
        return ShadcnCard(
          key: ValueKey(order.id),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.itemName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Стол ${order.tableNumber} • ${order.price} ₸",
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (order.status == 'pending')
                    Expanded(
                      child: ShadcnButton(
                        size: ButtonSize.sm,
                        onPressed: () => app.updateOrderStatus(
                            clubId, order.id, 'preparing'),
                        child: const Text("Готовится"),
                      ),
                    ),
                  if (order.status == 'preparing') ...[
                    Expanded(
                      child: ShadcnButton(
                        size: ButtonSize.sm,
                        onPressed: () =>
                            app.updateOrderStatus(clubId, order.id, 'served'),
                        child: const Text("Подано"),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'pending' => ('НОВЫЙ', Colors.orange),
      'preparing' => ('ГОТОВИТСЯ', AppColors.primary),
      'served' => ('ПОДАНО', AppColors.success),
      _ => (status.toUpperCase(), AppColors.mutedForeground),
    };
    return ShadcnBadge(color: color, child: Text(label));
  }
}
