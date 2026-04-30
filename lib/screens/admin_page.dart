import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/club.dart';
import '../theme/app_colors.dart';
import '../widgets/shadcn/card.dart';
import '../widgets/shadcn/badge.dart';
import '../widgets/shadcn/button.dart';
import '../widgets/qr_generator_dialog.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  Club? selectedClub;
  double _currentLoad = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    if (app.clubs.isEmpty)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    if (selectedClub == null) {
      selectedClub = app.clubs.first;
      _currentLoad = selectedClub!.loadPercent.toDouble();
    } else {
      // Keep selectedClub in sync with provider data
      selectedClub = app.clubs.firstWhere((c) => c.id == selectedClub!.id);
    }

    final clubOrders = app.orders[selectedClub!.id] ?? [];
    final clubBookings = app.bookings[selectedClub!.id] ?? [];
    final totalIncome = clubOrders.fold<int>(0, (sum, o) => sum + o.price);
    final avgRating = app.getAverageRating(selectedClub!.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Панель администратора"),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_2, color: AppColors.primary),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => QrGeneratorDialog(
                  clubId: selectedClub!.id,
                  clubName: selectedClub!.name,
                  tailscaleIp: "100.94.29.70",
                ),
              );
            },
          ),
          const SizedBox(width: 8),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildKpiCard("Доход", "${totalIncome} ₸", AppColors.success,
                    Icons.payments),
                const SizedBox(width: 12),
                _buildKpiCard("Рейтинг", avgRating.toStringAsFixed(1),
                    Colors.orange, Icons.star),
              ],
            ),
            const SizedBox(height: 24),
            ShadcnCard(
              title: const Text("Загрузка клуба"),
              subtitle: const Text("Регулировка текущей заполненности"),
              child: Column(
                children: [
                  Slider(
                    value: _currentLoad,
                    max: 100,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() {
                        _currentLoad = val;
                      });
                    },
                    onChangeEnd: (val) {
                      app.updateClubLoad(selectedClub!.id, val.toInt());
                    },
                  ),
                  Text("${_currentLoad.toInt()}%",
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildListSection(
                "Последние заказы",
                clubOrders.reversed
                    .take(5)
                    .map((o) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(o.itemName,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500)),
                          subtitle: Text("Стол ${o.tableNumber}",
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mutedForeground)),
                          trailing: Text("${o.price} ₸",
                              style: const TextStyle(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold)),
                        ))
                    .toList()),
            const SizedBox(height: 24),
            _buildListSection(
                "Бронирования",
                clubBookings
                    .map((b) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(b.visitorName ?? "Аноним",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500)),
                          subtitle: Text("Стол ${b.tableNumber}",
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mutedForeground)),
                          trailing: ShadcnBadge(
                              outline: true,
                              child: Text(
                                  "${b.startTime.hour}:${b.startTime.minute}")),
                        ))
                    .toList()),
            const SizedBox(height: 24),
            _buildListSection(
                "Персонал",
                app.allProfiles
                    .where((p) => p.role != 'visitor')
                    .map((p) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: p.role == 'admin'
                                ? Colors.orangeAccent.withOpacity(0.2)
                                : Colors.tealAccent.withOpacity(0.2),
                            child: Icon(
                                p.role == 'admin'
                                    ? Icons.admin_panel_settings
                                    : Icons.person,
                                color: p.role == 'admin'
                                    ? Colors.orangeAccent
                                    : Colors.tealAccent,
                                size: 20),
                          ),
                          title: Text(
                              "${p.firstName ?? ""} ${p.lastName ?? ""}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500)),
                          subtitle: Text(p.role.toUpperCase(),
                              style: const TextStyle(
                                  fontSize: 10,
                                  letterSpacing: 1,
                                  color: AppColors.mutedForeground)),
                        ))
                    .toList()),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: ShadcnCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(
                    color: AppColors.mutedForeground, fontSize: 12)),
            Text(value,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildListSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        const SizedBox(height: 12),
        ShadcnCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: items.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                      child: Text("Нет данных",
                          style: TextStyle(color: AppColors.mutedForeground))))
              : Column(children: items),
        ),
      ],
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
                  onTap: () {
                    setState(() {
                      selectedClub = c;
                      _currentLoad = c.loadPercent.toDouble();
                    });
                    Navigator.pop(context);
                  },
                ))
            .toList(),
      ),
    );
  }
}
