import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pulz_app/core/l10n/locale_provider.dart';
import 'package:pulz_app/core/theme/mode_theme.dart';
import 'package:pulz_app/features/tourisme/state/city_activites_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ordre et libellés des catégories d'activités (colonne `categorie`).
const _order = [
  'bateau',
  'nautique',
  'visite',
  'excursion',
  'gastronomie',
  'spectacle',
  'aventure',
  'atelier',
];

String activiteCategoryLabel(BuildContext context, String cat) =>
    switch (cat) {
      'bateau' => context.l10n.tourismeActBateau,
      'nautique' => context.l10n.tourismeActNautique,
      'excursion' => context.l10n.tourismeActExcursion,
      'gastronomie' => context.l10n.tourismeActGastronomie,
      'spectacle' => context.l10n.tourismeActSpectacle,
      'aventure' => context.l10n.tourismeActAventure,
      'atelier' => context.l10n.tourismeActAtelier,
      _ => context.l10n.tourismeActVisite,
    };

/// Bloc « À réserver en ce moment » de Tourisme > Activités : une rangée
/// horizontale de cartes par catégorie.
class ActivitesSection extends StatelessWidget {
  final List<ActiviteItem> items;
  final ModeTheme theme;

  const ActivitesSection({super.key, required this.items, required this.theme});

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<ActiviteItem>>{};
    for (final a in items) {
      final cat = _order.contains(a.categorie) ? a.categorie : 'visite';
      grouped.putIfAbsent(cat, () => []).add(a);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          context.l10n.tourismeBookNow,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: theme.primaryDarkColor,
          ),
        ),
        for (final cat in _order)
          if (grouped.containsKey(cat)) ...[
            const SizedBox(height: 12),
            Text(
              activiteCategoryLabel(context, cat),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: theme.primaryDarkColor,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 262,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: grouped[cat]!.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) =>
                    ActiviteCard(item: grouped[cat]![i], theme: theme),
              ),
            ),
          ],
      ],
    );
  }
}

/// Carte d'une activité : photo, titre, prix et durée, bouton Réserver
/// (page de l'activité sur le site source).
class ActiviteCard extends StatelessWidget {
  final ActiviteItem item;
  final ModeTheme theme;
  final double width;

  const ActiviteCard({
    super.key,
    required this.item,
    required this.theme,
    this.width = 210,
  });

  Future<void> _open() async {
    final uri = Uri.tryParse(item.url);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final infos = [item.prix, item.duree].where((s) => s.isNotEmpty).join(' · ');
    return GestureDetector(
      onTap: _open,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CachedNetworkImage(
              imageUrl: item.photo,
              height: 120,
              width: width,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) =>
                  Container(height: 120, color: theme.primaryColor.withValues(alpha: 0.12)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.titre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: theme.primaryDarkColor,
                        height: 1.25,
                      ),
                    ),
                    if (infos.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        infos,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.primaryColor,
                        ),
                      ),
                    ],
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.tourismeActOn(item.source),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: Colors.black45),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: theme.primaryColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            context.l10n.tourismeBook,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
