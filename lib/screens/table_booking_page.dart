import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/club.dart';
import '../providers/app_provider.dart';

class TableBookingPage extends StatefulWidget {
  final Club club;
  final bool isWaiter;

  const TableBookingPage({
    super.key,
    required this.club,
    this.isWaiter = false,
  });

  @override
  State<TableBookingPage> createState() => _TableBookingPageState();
}

class _TableBookingPageState extends State<TableBookingPage> {
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final clubData = app.getClubData(widget.club.name);

    final bookings = clubData['bookingsList'] as List<Map<String, dynamic>>;
    final orders = clubData['ordersList'] as List<Map<String, dynamic>>;

    final bookedTables = bookings.map<int>((b) => b['table'] as int).toSet();
    final busyTables = orders.map<int>((o) => o['table'] as int? ?? -1).toSet();

    const totalTables = 12;
    final freeTables = totalTables - bookedTables.length;

    final loadPercent = clubData['loadPercent'] as int;

    return Scaffold(
      appBar: AppBar(
        title: Text(
            "${widget.club.name} - ${widget.isWaiter ? "Официант" : "Посетитель"}"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Загрузка клуба: $loadPercent%",
                        style: const TextStyle(
                            fontSize: 14, color: Colors.white70)),
                    Text("Свободно: $freeTables / $totalTables",
                        style: const TextStyle(
                            fontSize: 14, color: Colors.white70)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: loadPercent / 100,
                    backgroundColor: Colors.grey[800],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.purpleAccent),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          itemCount: totalTables,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final tableNumber = index + 1;
            final isBooked = bookedTables.contains(tableNumber);
            final hasOrder = busyTables.contains(tableNumber);

            Color tableColor;
            if (widget.isWaiter) {
              tableColor = hasOrder
                  ? Colors.red
                  : isBooked
                      ? Colors.orange
                      : Colors.green;
            } else {
              tableColor = isBooked ? Colors.orange : Colors.green;
            }

            return Material(
              color: tableColor,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  if (widget.isWaiter) {
                    _showTableOrders(context, tableNumber);
                  } else {
                    if (!isBooked) {
                      app.bookTable(widget.club.name, tableNumber);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text("Стол $tableNumber забронирован")),
                      );
                    } else {
                      _showCancelBookingDialog(context, tableNumber);
                    }
                  }
                },
                child: Center(
                  child: Text(
                    "Стол $tableNumber",
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showCancelBookingDialog(BuildContext context, int tableNumber) {
    final app = context.read<AppProvider>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Отмена брони"),
        content: Text("Хотите снять бронь со стола $tableNumber?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Отмена")),
          TextButton(
            onPressed: () {
              app.cancelBooking(widget.club.name, tableNumber);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Бронь со стола $tableNumber снята")),
              );
            },
            child: const Text("Подтвердить"),
          ),
        ],
      ),
    );
  }

  void _showTableOrders(BuildContext context, int tableNumber) {
    final app = context.read<AppProvider>();
    final orders = app.getOrdersByTable(widget.club.name, tableNumber);
    final bookedTable = app
        .getClubData(widget.club.name)['bookingsList']
        .firstWhere((b) => b['table'] == tableNumber, orElse: () => null);

    DateTime? bookedAt =
        bookedTable != null ? DateTime.parse(bookedTable['time']) : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[200],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Стол $tableNumber",
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              if (bookedAt != null)
                BookingTimer(
                    bookedAt: bookedAt, duration: const Duration(hours: 1)),
              const SizedBox(height: 12),
              ...orders.map((o) => Card(
                    color: Colors.white,
                    elevation: 3,
                    child: ListTile(
                      leading:
                          const Icon(Icons.local_bar, color: Colors.purple),
                      title: Text("${o['drink']}"),
                      trailing: Text("${o['price']} ₸"),
                    ),
                  )),
              const SizedBox(height: 12),
              if (orders.isNotEmpty)
                Text(
                  "Итого: ${app.getTableTotal(widget.club.name, tableNumber)} ₸",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

/// Виджет динамического таймера брони
class BookingTimer extends StatefulWidget {
  final DateTime bookedAt;
  final Duration duration;

  const BookingTimer(
      {super.key, required this.bookedAt, required this.duration});

  @override
  State<BookingTimer> createState() => _BookingTimerState();
}

class _BookingTimerState extends State<BookingTimer> {
  late Duration timeLeft;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timeLeft = widget.duration - DateTime.now().difference(widget.bookedAt);

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final newTimeLeft =
          widget.duration - DateTime.now().difference(widget.bookedAt);
      if (newTimeLeft.isNegative) timer?.cancel();
      setState(() =>
          timeLeft = newTimeLeft.isNegative ? Duration.zero : newTimeLeft);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = timeLeft.inMinutes;
    final seconds = timeLeft.inSeconds % 60;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.timer, color: Colors.purple),
        const SizedBox(width: 8),
        Text("$minutes:${seconds.toString().padLeft(2, '0')} мин",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
