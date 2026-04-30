import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/shadcn/card.dart';

class QrMenuPage extends StatelessWidget {
  final String clubId;
  const QrMenuPage({super.key, required this.clubId});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final club = app.clubs
        .firstWhere((c) => c.id == clubId, orElse: () => app.clubs.first);
    final menuItems = app.menus[clubId] ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(club.name),
              background: club.imageUrl != null
                  ? Image.network(club.imageUrl!, fit: BoxFit.cover)
                  : Container(color: AppColors.primary),
            ),
          ),
          if (menuItems.isEmpty)
            const SliverFillRemaining(
              child: Center(
                  child: Text("Меню пусто",
                      style: TextStyle(color: AppColors.mutedForeground))),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = menuItems[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ShadcnCard(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                Text(item.category,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.mutedForeground)),
                              ],
                            ),
                            Text("${item.price} ₸",
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: menuItems.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
