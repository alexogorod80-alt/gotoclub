import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/club.dart';
import '../models/table_info.dart';
import '../providers/app_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/shadcn/button.dart';
import '../widgets/shadcn/card.dart';

class TableSelectionPage extends StatefulWidget {
  final Club club;
  final DateTime selectedTime;

  const TableSelectionPage({
    super.key,
    required this.club,
    required this.selectedTime,
  });

  @override
  State<TableSelectionPage> createState() => _TableSelectionPageState();
}

class _TableSelectionPageState extends State<TableSelectionPage> {
  TableInfo? _selectedTable;

  List<TableInfo> get _displayTables {
    if (widget.club.tables.isNotEmpty) return widget.club.tables;
    // Fallback: Generate 10 default tables for clubs without config
    return List.generate(
      10,
      (index) => TableInfo(
        id: index + 1,
        number: (index + 1).toString(),
        type: index < 2 ? 'vip' : 'standard',
        price: index < 2 ? 10000 : 5000,
      ),
    );
  }

  bool _isTableOccupied(AppProvider app, int tableId) {
    final clubBookings = app.bookings[widget.club.id] ?? [];
    return clubBookings.any((booking) {
      if (booking.status != 'active') return false;
      if (booking.tableNumber != tableId) return false;

      // Same date comparison
      return booking.startTime.year == widget.selectedTime.year &&
          booking.startTime.month == widget.selectedTime.month &&
          booking.startTime.day == widget.selectedTime.day;
    });
  }

  void _confirmBooking(AppProvider app) async {
    if (_selectedTable == null) return;

    final visitorName =
        "${app.currentUserProfile?.firstName ?? ""} ${app.currentUserProfile?.lastName ?? ""}"
            .trim();
    final nameToUse = visitorName.isNotEmpty ? visitorName : "Guest";

    await app.createBooking(
      widget.club.id,
      _selectedTable!.id,
      nameToUse,
      widget.selectedTime,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Table ${_selectedTable!.number} booked successfully!"),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context);
    }
  }

  String _formatDateTime(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final month = months[dt.month - 1];
    final day = dt.day;
    final year = dt.year;
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return "$month $day, $year $hour:$minute";
  }

  @override
  Widget build(BuildContext context) {
    final app = Provider.of<AppProvider>(context);
    final tables = _displayTables;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.club.name,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            Text(
              _formatDateTime(widget.selectedTime),
              style: const TextStyle(
                  fontSize: 12, color: AppColors.mutedForeground),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildLegend(),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: tables.length,
              itemBuilder: (context, index) {
                final table = tables[index];
                final isOccupied = _isTableOccupied(app, table.id);
                final isSelected = _selectedTable?.id == table.id;

                return _buildTableItem(table, isOccupied, isSelected);
              },
            ),
          ),
          _buildFooter(app),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildLegendItem("Standard", AppColors.card),
          _buildLegendItem("VIP", AppColors.primary.withOpacity(0.3)),
          _buildLegendItem("Occupied", AppColors.destructive.withOpacity(0.5)),
          _buildLegendItem("Selected", AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: AppColors.border),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style:
              const TextStyle(color: AppColors.mutedForeground, fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildTableItem(TableInfo table, bool isOccupied, bool isSelected) {
    Color bgColor = AppColors.card;
    if (isOccupied) {
      bgColor = AppColors.destructive.withOpacity(0.5);
    } else if (isSelected) {
      bgColor = AppColors.primary;
    } else if (table.type == 'vip') {
      bgColor = AppColors.primary.withOpacity(0.3);
    }

    return GestureDetector(
      onTap: isOccupied
          ? null
          : () {
              setState(() {
                _selectedTable = table;
              });
            },
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.white : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              table.number,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (table.type == 'vip')
              const Text(
                "VIP",
                style: TextStyle(
                    color: Colors.amber,
                    fontSize: 8,
                    fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(AppProvider app) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_selectedTable != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Table ${_selectedTable!.number} (${_selectedTable!.type.toUpperCase()})",
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                      Text(
                        "Deposit: ${_selectedTable!.price} ₸",
                        style:
                            const TextStyle(color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                  ShadcnButton(
                    onPressed: () => _confirmBooking(app),
                    child: const Text("Confirm"),
                  ),
                ],
              ),
            ] else
              const Text(
                "Select a table to continue",
                style: TextStyle(color: AppColors.mutedForeground),
              ),
          ],
        ),
      ),
    );
  }
}
