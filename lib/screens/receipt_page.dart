import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/booking.dart';
import '../models/order.dart' as wm;
import '../providers/app_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/shadcn/button.dart';
import '../widgets/shadcn/card.dart';
import '../widgets/shadcn/input.dart';

class ReceiptPage extends StatelessWidget {
  final Booking booking;
  final String clubName;

  const ReceiptPage({super.key, required this.booking, required this.clubName});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final orders = (app.orders[booking.clubId] ?? [])
        .where((o) => o.bookingId == booking.id)
        .toList();
    final total = orders.fold<int>(0, (s, o) => s + o.price);
    final allPaid = orders.isNotEmpty && orders.every((o) => o.isPaid);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Чек")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(clubName: clubName, booking: booking, allPaid: allPaid),
            const SizedBox(height: 16),
            ShadcnCard(
              padding: const EdgeInsets.all(0),
              child: orders.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          "По этой брони ещё нет заказов",
                          style: TextStyle(color: AppColors.mutedForeground),
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        ...orders.map((o) => _OrderRow(order: o)),
                        const Divider(color: AppColors.border, height: 1),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              const Text(
                                "ИТОГО",
                                style: TextStyle(
                                  color: AppColors.mutedForeground,
                                  fontSize: 12,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                "$total ₸",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 24),
            if (orders.isNotEmpty && !allPaid)
              ShadcnButton(
                onPressed: () => _showPayDialog(context, app, total),
                child: Text("Оплатить $total ₸"),
              )
            else if (allPaid)
              const _PaidBanner(),
          ],
        ),
      ),
    );
  }

  void _showPayDialog(BuildContext context, AppProvider app, int total) {
    showDialog(
      context: context,
      builder: (_) => _PayDialog(
        total: total,
        onConfirm: () async {
          await app.payBooking(booking.clubId!, booking.id);
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String clubName;
  final Booking booking;
  final bool allPaid;
  const _Header({
    required this.clubName,
    required this.booking,
    required this.allPaid,
  });

  @override
  Widget build(BuildContext context) {
    final time =
        "${booking.startTime.day.toString().padLeft(2, '0')}.${booking.startTime.month.toString().padLeft(2, '0')}.${booking.startTime.year} "
        "${booking.startTime.hour.toString().padLeft(2, '0')}:${booking.startTime.minute.toString().padLeft(2, '0')}";
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3B0F73), Color(0xFF1E1B4B), AppColors.card],
          stops: [0.0, 0.45, 1.0],
        ),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            clubName.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Стол ${booking.tableNumber} · $time",
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: (allPaid ? AppColors.success : Colors.orange)
                  .withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: allPaid ? AppColors.success : Colors.orange,
                width: 1,
              ),
            ),
            child: Text(
              allPaid ? "ОПЛАЧЕНО" : "НЕ ОПЛАЧЕНО",
              style: TextStyle(
                color: allPaid ? AppColors.success : Colors.orange,
                fontWeight: FontWeight.w800,
                fontSize: 11,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final wm.Order order;
  const _OrderRow({required this.order});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.itemName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  order.status.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 10,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          if (order.isPaid)
            const Icon(Icons.check_circle, color: AppColors.success, size: 16),
          const SizedBox(width: 8),
          Text(
            "${order.price} ₸",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaidBanner extends StatelessWidget {
  const _PaidBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success, width: 1),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: AppColors.success),
          SizedBox(width: 8),
          Text(
            "Чек закрыт",
            style: TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PayDialog extends StatefulWidget {
  final int total;
  final Future<void> Function() onConfirm;

  const _PayDialog({required this.total, required this.onConfirm});

  @override
  State<_PayDialog> createState() => _PayDialogState();
}

class _PayDialogState extends State<_PayDialog> {
  final _cardController = TextEditingController();
  final _expController = TextEditingController();
  final _cvvController = TextEditingController();
  bool _processing = false;
  String? _error;

  @override
  void dispose() {
    _cardController.dispose();
    _expController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  String _digitsOnly(String s) => s.replaceAll(RegExp(r'\D'), '');

  Future<void> _submit() async {
    final cardDigits = _digitsOnly(_cardController.text);
    final expDigits = _digitsOnly(_expController.text);
    final cvvDigits = _digitsOnly(_cvvController.text);

    if (cardDigits.length != 16) {
      setState(() => _error = "Номер карты должен быть 16 цифр");
      return;
    }
    if (expDigits.length != 4) {
      setState(() => _error = "Срок в формате ММ/ГГ");
      return;
    }
    if (cvvDigits.length != 3) {
      setState(() => _error = "CVV — 3 цифры");
      return;
    }

    setState(() {
      _error = null;
      _processing = true;
    });
    await Future.delayed(const Duration(milliseconds: 800));
    try {
      await widget.onConfirm();
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Оплата прошла"),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      title: Text(
        "Оплата ${widget.total} ₸",
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShadcnInput(
              controller: _cardController,
              label: "Номер карты",
              hintText: "0000 0000 0000 0000",
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(16),
                _CardNumberFormatter(),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ShadcnInput(
                    controller: _expController,
                    label: "ММ/ГГ",
                    hintText: "12/28",
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                      _ExpFormatter(),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ShadcnInput(
                    controller: _cvvController,
                    label: "CVV",
                    hintText: "•••",
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.destructive,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _processing ? null : () => Navigator.pop(context),
          child: const Text(
            "Отмена",
            style: TextStyle(color: AppColors.mutedForeground),
          ),
        ),
        ShadcnButton(
          isLoading: _processing,
          onPressed: _submit,
          child: const Text("Оплатить"),
        ),
      ],
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _ExpFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    String formatted;
    if (digits.length <= 2) {
      formatted = digits;
    } else {
      formatted = "${digits.substring(0, 2)}/${digits.substring(2)}";
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
