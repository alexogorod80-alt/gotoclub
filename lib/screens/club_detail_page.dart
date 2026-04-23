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
      appBar: AppBar(
        title: Text(widget.club.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.club.imageUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: widget.club.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),
            ],
            ShadcnCard(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStat(Icons.people, "${widget.club.loadPercent}%", "Загрузка"),
                  _buildStat(Icons.star, app.getAverageRating(widget.club.id).toStringAsFixed(1), "Рейтинг"),
                  _buildStat(Icons.location_on, "Карта", "Проезд"),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ShadcnButton(
                    onPressed: () => _showBookingDialog(context, app),
                    child: const Text("Забронировать стол"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ShadcnButton(
                    variant: ButtonVariant.outline,
                    onPressed: () => _showCallWaiterDialog(context, app),
                    child: const Text("Позвать официанта"),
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

  Widget _buildStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
      ],
    );
  }

  Widget _buildMenu(AppProvider app, List menuItems) {
    if (menuItems.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text("Меню пока не заполнено", style: TextStyle(color: AppColors.mutedForeground)),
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
        final isFavorite = app.currentUserProfile?.favoriteMenuItems.contains(item.id) ?? false;

        return ShadcnCard(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? AppColors.destructive : AppColors.mutedForeground,
                ),
                onPressed: () => app.toggleFavoriteMenuItem(item.id),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
                    Text(item.category, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              Text("${item.price} ₸", style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              const SizedBox(width: 12),
              ShadcnButton(
                size: ButtonSize.sm,
                onPressed: () => _showOrderDialog(context, app, item),
                child: const Text("Заказать"),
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
          _infoRow(Icons.schedule, "Часы работы", "20:00 - 06:00"),
          const SizedBox(height: 16),
          _infoRow(Icons.check_circle_outline, "Дресс-код", widget.club.dressCode ?? "Casual"),
          const SizedBox(height: 16),
          _infoRow(Icons.info_outline, "Описание", "Лучшее место для вашего отдыха с качественной музыкой и атмосферой."),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
              Text(value, style: const TextStyle(fontSize: 14, color: Colors.white)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
        title: const Text("Позвать официанта", style: TextStyle(color: Colors.white)),
        content: ShadcnInput(
          controller: tableController,
          label: "Ваш номер стола",
          keyboardType: TextInputType.number,
          onChanged: (val) => table = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Отмена", style: TextStyle(color: AppColors.mutedForeground)),
          ),
          ShadcnButton(
            size: ButtonSize.sm,
            onPressed: () {
              app.callWaiter(widget.club.id, int.tryParse(table) ?? 1);
              Navigator.pop(context);
            },
            child: const Text("Вызвать"),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
        title: Text("Заказать ${item.name}", style: const TextStyle(color: Colors.white)),
        content: ShadcnInput(
          controller: tableController,
          label: "Ваш номер стола",
          keyboardType: TextInputType.number,
          onChanged: (val) => table = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Отмена", style: TextStyle(color: AppColors.mutedForeground)),
          ),
          ShadcnButton(
            size: ButtonSize.sm,
            onPressed: () {
              app.createOrder(widget.club.id, int.tryParse(table) ?? 1, item.name, item.price);
              Navigator.pop(context);
            },
            child: const Text("Заказать"),
          ),
        ],
      ),
    );
  }
}
