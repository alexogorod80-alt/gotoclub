import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/club.dart';
import '../models/user_profile.dart';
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
            _StaffSection(allProfiles: app.allProfiles, clubs: app.clubs),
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

class _StaffSection extends StatelessWidget {
  final List<UserProfile> allProfiles;
  final List<Club> clubs;

  const _StaffSection({required this.allProfiles, required this.clubs});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppProvider>();

    final staff = allProfiles
        .where((p) => p.role == 'waiter' || p.role == 'admin')
        .toList();
    final candidates = allProfiles.where((p) => p.role == 'visitor').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Персонал",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            ShadcnButton(
              variant: ButtonVariant.outline,
              size: ButtonSize.sm,
              onPressed: candidates.isEmpty
                  ? null
                  : () => _showPromoteSheet(context, app, candidates),
              child: const Text("Назначить"),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ShadcnCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: staff.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      "Нет персонала",
                      style: TextStyle(color: AppColors.mutedForeground),
                    ),
                  ),
                )
              : Column(
                  children: staff
                      .map((p) => _StaffRow(profile: p, clubs: clubs, app: app))
                      .toList(),
                ),
        ),
      ],
    );
  }

  void _showPromoteSheet(
      BuildContext context, AppProvider app, List<UserProfile> candidates) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: candidates.map((p) {
            final name =
                "${p.firstName ?? ''} ${p.lastName ?? ''}".trim().isEmpty
                    ? (p.email ?? p.id.substring(0, 8))
                    : "${p.firstName ?? ''} ${p.lastName ?? ''}".trim();
            return ListTile(
              title: Text(name, style: const TextStyle(color: Colors.white)),
              subtitle: Text(
                p.email ?? '',
                style: const TextStyle(
                    color: AppColors.mutedForeground, fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right,
                  color: AppColors.mutedForeground),
              onTap: () async {
                Navigator.pop(sheetContext);
                await app.updateProfileRole(p.id, 'waiter');
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _StaffRow extends StatelessWidget {
  final UserProfile profile;
  final List<Club> clubs;
  final AppProvider app;

  const _StaffRow({
    required this.profile,
    required this.clubs,
    required this.app,
  });

  @override
  Widget build(BuildContext context) {
    final name = "${profile.firstName ?? ''} ${profile.lastName ?? ''}".trim();
    final assigned = profile.clubId == null
        ? null
        : clubs.where((c) => c.id == profile.clubId).cast<Club?>().firstOrNull;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: profile.role == 'admin'
                ? Colors.orangeAccent.withValues(alpha: 0.2)
                : AppColors.primary.withValues(alpha: 0.2),
            child: Icon(
              profile.role == 'admin'
                  ? Icons.admin_panel_settings
                  : Icons.person,
              size: 18,
              color: profile.role == 'admin'
                  ? Colors.orangeAccent
                  : AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty
                      ? (profile.email ?? profile.id.substring(0, 8))
                      : name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    _DropPill<String>(
                      label: profile.role.toUpperCase(),
                      values: const {
                        'waiter': 'Официант',
                        'admin': 'Админ',
                        'visitor': 'Снять',
                      },
                      current: profile.role,
                      onChanged: (v) => app.updateProfileRole(profile.id, v),
                    ),
                    const SizedBox(width: 8),
                    _DropPill<String?>(
                      label: assigned?.name ?? "Клуб не задан",
                      values: {
                        for (final c in clubs) c.id: c.name,
                        null: "—",
                      },
                      current: profile.clubId,
                      onChanged: (v) => app.updateProfileClub(profile.id, v),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DropPill<T> extends StatelessWidget {
  final String label;
  final Map<T, String> values;
  final T current;
  final ValueChanged<T> onChanged;

  const _DropPill({
    required this.label,
    required this.values,
    required this.current,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      color: AppColors.card,
      initialValue: current,
      onSelected: onChanged,
      itemBuilder: (_) => values.entries
          .map((e) => PopupMenuItem<T>(
                value: e.key,
                child:
                    Text(e.value, style: const TextStyle(color: Colors.white)),
              ))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more,
                size: 14, color: AppColors.mutedForeground),
          ],
        ),
      ),
    );
  }
}
