import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/booking.dart';
import '../providers/app_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/shadcn/card.dart';
import '../widgets/shadcn/badge.dart';
import '../widgets/shadcn/tabs.dart';
import 'receipt_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int _activeTab = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final userId = app.supabase.auth.currentUser?.id;

    final userBookings = app.bookings.values
        .expand((x) => x)
        .where((b) => b.userId == userId)
        .toList();
    final userOrders = app.orders.values
        .expand((x) => x)
        .where((o) => o.userId == userId)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text("История")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ShadcnTabs(
              tabs: const ["Бронирования", "Заказы"],
              selectedIndex: _activeTab,
              onTabChanged: (i) => setState(() => _activeTab = i),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _activeTab == 0
                  ? _buildBookingsList(userBookings, app)
                  : _buildOrdersList(userOrders, app),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingsList(List<dynamic> bookings, AppProvider app) {
    if (bookings.isEmpty) {
      return const Center(
        child: Text(
          "Нет истории броней",
          style: TextStyle(color: AppColors.mutedForeground),
        ),
      );
    }
    return ListView.separated(
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final b = bookings[index] as Booking;
        final club = app.clubs.firstWhere(
          (c) => c.id == b.clubId,
          orElse: () => app.clubs.first,
        );
        final orders = (app.orders[b.clubId] ?? [])
            .where((o) => o.bookingId == b.id)
            .toList();
        final hasOrders = orders.isNotEmpty;
        final allPaid = hasOrders && orders.every((o) => o.isPaid);

        return ShadcnCard(
          padding: const EdgeInsets.all(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReceiptPage(booking: b, clubName: club.name),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.event_seat, color: AppColors.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      club.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "Стол ${b.tableNumber} • ${b.startTime.toString().split(' ')[0]}",
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                    if (hasOrders) ...[
                      const SizedBox(height: 4),
                      Text(
                        allPaid ? "Чек оплачен" : "Чек открыт",
                        style: TextStyle(
                          fontSize: 11,
                          color: allPaid ? AppColors.success : Colors.orange,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ShadcnBadge(
                outline: b.status != 'active',
                color: b.status == 'active'
                    ? AppColors.success
                    : AppColors.mutedForeground,
                child: Text(b.status.toUpperCase()),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right,
                color: AppColors.mutedForeground,
                size: 20,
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
          child: Text("Нет истории заказов",
              style: TextStyle(color: AppColors.mutedForeground)));
    return ListView.separated(
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final o = orders[index];
        final club = app.clubs
            .firstWhere((c) => c.id == o.clubId, orElse: () => app.clubs.first);
        return ShadcnCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.receipt_long, color: AppColors.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.itemName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white)),
                    Text("${club.name} • Стол ${o.tableNumber}",
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              Text("${o.price} ₸",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: AppColors.success)),
            ],
          ),
        );
      },
    );
  }
}
