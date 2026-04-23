import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/app_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/shadcn/card.dart';
import '../widgets/shadcn/badge.dart';
import '../widgets/shadcn/button.dart';
import 'club_detail_page.dart';

class VisitorPage extends StatelessWidget {
  const VisitorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    print("DEBUG: VisitorPage build. Clubs count: ${app.clubs.length}");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Выбор клуба"),
      ),
      body: app.clubs.isEmpty 
        ? const Center(child: Text("Клубы не найдены", style: TextStyle(color: AppColors.mutedForeground)))
        : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: app.clubs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final club = app.clubs[index];
          final rating = app.getAverageRating(club.id);
          final isFavorite = app.currentUserProfile?.favoriteClubs.contains(club.id) ?? false;

          return ShadcnCard(
            onTap: () {
              print("DEBUG: Navigating to ClubDetailPage for ${club.name}");
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ClubDetailPage(club: club)),
              );
            },
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(club.name),
                ShadcnButton(
                  variant: ButtonVariant.ghost,
                  size: ButtonSize.icon,
                  onPressed: () {
                    print("DEBUG: Toggle favorite for ${club.name}");
                    app.toggleFavoriteClub(club.id);
                  },
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? AppColors.destructive : AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
            subtitle: Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: AppColors.mutedForeground),
                const SizedBox(width: 4),
                Text(club.address ?? "Адрес не указан"),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (club.imageUrl != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: club.imageUrl!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 150,
                        color: AppColors.surface,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 150,
                        color: AppColors.surface,
                        child: const Icon(Icons.error, color: AppColors.mutedForeground),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.orange, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      rating.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const Spacer(),
                    ShadcnBadge(
                      color: _getLoadColor(club.loadPercent),
                      child: Text("Загрузка: ${club.loadPercent}%"),
                    ),
                  ],
                ),
                if (club.dressCode != null) ...[
                  const SizedBox(height: 12),
                  ShadcnBadge(
                    outline: true,
                    child: Text(club.dressCode!),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getLoadColor(int load) {
    if (load < 50) return AppColors.success;
    if (load < 80) return Colors.orange;
    return AppColors.destructive;
  }
}
