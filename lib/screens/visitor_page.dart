import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Watch The Party",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        letterSpacing: 1.2,
                        textBaseline: TextBaseline.alphabetic,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Выберите заведение",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (app.clubs.isEmpty)
              const SliverFillRemaining(
                child: Center(
                    child: Text("Клубы не найдены",
                        style: TextStyle(color: AppColors.mutedForeground))),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final club = app.clubs[index];
                      final isFavorite = app.currentUserProfile?.favoriteClubs
                              .contains(club.id) ??
                          false;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: ShadcnCard(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => ClubDetailPage(club: club)),
                            );
                          },
                          padding: EdgeInsets.zero,
                          child: Stack(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: const Icon(Icons.nightlife,
                                              size: 32,
                                              color: AppColors.primary),
                                        ),
                                        ShadcnButton(
                                          variant: ButtonVariant.ghost,
                                          size: ButtonSize.icon,
                                          onPressed: () =>
                                              app.toggleFavoriteClub(club.id),
                                          child: Icon(
                                            isFavorite
                                                ? Icons.favorite_rounded
                                                : Icons.favorite_border_rounded,
                                            color: isFavorite
                                                ? AppColors.destructive
                                                : AppColors.mutedForeground,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      club.name,
                                      style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on_rounded,
                                            size: 14,
                                            color: AppColors.mutedForeground),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            club.address ?? "Адрес не указан",
                                            style: const TextStyle(
                                                fontSize: 13,
                                                color:
                                                    AppColors.mutedForeground),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    Row(
                                      children: [
                                        _buildMiniStat(Icons.star_rounded,
                                            "5.0", Colors.orange),
                                        const SizedBox(width: 16),
                                        _buildMiniStat(
                                            Icons.people_rounded,
                                            "${club.loadPercent}%",
                                            AppColors.success),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: app.clubs.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String value, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ],
    );
  }

  Color _getLoadColor(int load) {
    if (load < 50) return AppColors.success;
    if (load < 80) return Colors.orange;
    return AppColors.destructive;
  }
}
