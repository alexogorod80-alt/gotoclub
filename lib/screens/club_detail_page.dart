import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/app_provider.dart';
import '../models/club.dart';
import './table_selection_page.dart';
import '../theme/app_colors.dart';
import '../widgets/shadcn/card.dart';
import '../widgets/shadcn/button.dart';
import '../widgets/shadcn/badge.dart';
import '../widgets/shadcn/tabs.dart';
import '../widgets/shadcn/input.dart';

class ClubDetailPage extends StatefulWidget {
  final Club club;
  const ClubDetailPage({super.key, required this.club});

  @override
  State<ClubDetailPage> createState() => _ClubDetailPageState();
}

class _ClubDetailPageState extends State<ClubDetailPage> {
  int _activeTab = 0; // 0: Меню, 1: Инфо

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final menuItems = app.menus[widget.club.id] ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.club.name,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Prominent Header Card
            ShadcnCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.nightlife,
                        size: 48, color: AppColors.primary),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.club.name,
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 14, color: AppColors.mutedForeground),
                      const SizedBox(width: 4),
                      Text(widget.club.address ?? "Адрес не указан",
                          style: const TextStyle(
                              color: AppColors.mutedForeground)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem("5.0", "РЕЙТИНГ", Colors.orange),
                      Container(width: 1, height: 30, color: AppColors.border),
                      _buildStatItem("${widget.club.loadPercent}%", "ЗАГРУЗКА",
                          AppColors.success),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ShadcnButton(
                    onPressed: () => _showBookingDialog(context, app),
                    child: const Text("БРОНИРОВАТЬ"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ShadcnButton(
                    variant: ButtonVariant.outline,
                    onPressed: () => _showCallWaiterDialog(context, app),
                    child: const Text("ОФИЦИАНТ"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ShadcnTabs(
              tabs: const ["Меню", "Информация"],
              selectedIndex: _activeTab,
              onTabChanged: (i) => setState(() => _activeTab = i),
            ),
            const SizedBox(height: 24),
            if (_activeTab == 0) _buildMenu(app, menuItems) else _buildInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, Color color) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.white)),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.mutedForeground,
                letterSpacing: 1)),
      ],
    );
  }

  Widget _buildMenu(AppProvider app, List menuItems) {
    if (menuItems.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text("Меню пока не заполнено",
              style: TextStyle(color: AppColors.mutedForeground)),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: menuItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = menuItems[index];
        final isFavorite =
            app.currentUserProfile?.favoriteMenuItems.contains(item.id) ??
                false;

        return ShadcnCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: Colors.white)),
                    Text(item.category,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("${item.price} ₸",
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          fontSize: 16)),
                  const SizedBox(height: 8),
                  ShadcnButton(
                    size: ButtonSize.sm,
                    onPressed: () => _showOrderDialog(context, app, item),
                    child: const Text("ЗАКАЗАТЬ"),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfo() {
    return ShadcnCard(
      title: const Text("О заведении"),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow(Icons.schedule_rounded, "Часы работы", "20:00 - 06:00"),
          const SizedBox(height: 16),
          _infoRow(Icons.check_circle_outline_rounded, "Дресс-код",
              widget.club.dressCode ?? "Casual"),
          const SizedBox(height: 16),
          _infoRow(Icons.info_outline_rounded, "Описание",
              "Лучшее место для вашего отдыха с качественной музыкой и атмосферой."),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.mutedForeground,
                      letterSpacing: 0.5)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(fontSize: 15, color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }

  void _showBookingDialog(BuildContext context, AppProvider app) async {
    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.card,
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: AppColors.background,
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      if (!context.mounted) return;
      final TimeOfDay? selectedTime = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 22, minute: 0),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppColors.primary,
                onPrimary: Colors.white,
                surface: AppColors.card,
                onSurface: Colors.white,
              ),
              dialogBackgroundColor: AppColors.background,
            ),
            child: child!,
          );
        },
      );

      if (selectedTime != null) {
        final combinedDateTime = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          selectedTime.hour,
          selectedTime.minute,
        );

        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TableSelectionPage(
                club: widget.club,
                selectedTime: combinedDateTime,
              ),
            ),
          );
        }
      }
    }
  }

  void _showCallWaiterDialog(BuildContext context, AppProvider app) {
    String table = "1";
    final tableController = TextEditingController(text: table);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border)),
        title: const Text("ПОЗВАТЬ ОФИЦИАНТА",
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900)),
        content: ShadcnInput(
          controller: tableController,
          label: "ВАШ НОМЕР СТОЛА",
          keyboardType: TextInputType.number,
          onChanged: (val) => table = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ОТМЕНА",
                style: TextStyle(color: AppColors.mutedForeground)),
          ),
          ShadcnButton(
            size: ButtonSize.sm,
            onPressed: () {
              app.callWaiter(widget.club.id, int.tryParse(table) ?? 1);
              Navigator.pop(context);
            },
            child: const Text("ВЫЗВАТЬ"),
          ),
        ],
      ),
    );
  }

  void _showOrderDialog(BuildContext context, AppProvider app, dynamic item) {
    String table = "1";
    final tableController = TextEditingController(text: table);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border)),
        title: Text("ЗАКАЗАТЬ: ${item.name.toUpperCase()}",
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900)),
        content: ShadcnInput(
          controller: tableController,
          label: "ВАШ НОМЕР СТОЛА",
          keyboardType: TextInputType.number,
          onChanged: (val) => table = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ОТМЕНА",
                style: TextStyle(color: AppColors.mutedForeground)),
          ),
          ShadcnButton(
            size: ButtonSize.sm,
            onPressed: () {
              app.createOrder(widget.club.id, int.tryParse(table) ?? 1,
                  item.name, item.price);
              Navigator.pop(context);
            },
            child: const Text("ЗАКАЗАТЬ"),
          ),
        ],
      ),
    );
  }
}
