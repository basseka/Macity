import 'package:pulz_app/core/widgets/become_partner_card.dart';
import 'package:flutter/material.dart';
import 'package:pulz_app/core/l10n/locale_provider.dart';
import 'package:pulz_app/core/l10n/labels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pulz_app/core/state/date_range_filter_provider.dart';
import 'package:pulz_app/core/theme/editorial_tokens.dart';
import 'package:pulz_app/core/theme/mode_theme.dart';
import 'package:pulz_app/core/theme/mode_theme_provider.dart';
import 'package:pulz_app/core/widgets/editorial/editorial_event_tile.dart';
import 'package:pulz_app/core/widgets/editorial/editorial_masthead.dart';
import 'package:pulz_app/core/widgets/date_range_chip_bar.dart';
import 'package:pulz_app/core/widgets/empty_state_widget.dart';
import 'package:pulz_app/core/widgets/error_widget.dart';
import 'package:pulz_app/core/widgets/loading_indicator.dart';
import 'package:pulz_app/core/widgets/rubrique/rubrique_landing_view.dart';
import 'package:pulz_app/features/night/data/closing_hour.dart';
import 'package:pulz_app/features/sport/presentation/widgets/refine_map_section.dart';
import 'package:pulz_app/features/day/domain/models/event.dart';
import 'package:pulz_app/core/widgets/commerce_pager_view.dart';
import 'package:pulz_app/features/night/presentation/night_find_party.dart';
import 'package:pulz_app/features/night/presentation/night_bars_fullscreen_map.dart';
import 'package:pulz_app/features/night/presentation/night_clubs_fullscreen_map.dart';
import 'package:pulz_app/features/night/presentation/night_hub_grid.dart';
import 'package:pulz_app/features/night/presentation/night_spicy_fullscreen_map.dart';
import 'package:pulz_app/core/widgets/commerce_row_card.dart';
import 'package:pulz_app/features/day/presentation/widgets/day_subcategory_card.dart';
import 'package:pulz_app/core/state/categories_provider.dart';
import 'package:pulz_app/features/night/presentation/widgets/sos_apero_banner.dart';
import 'package:pulz_app/features/night/state/night_venues_provider.dart';
import 'package:pulz_app/features/mode/state/mode_subcategory_provider.dart';

class NightScreen extends ConsumerWidget {
  const NightScreen({super.key});

  /// Catégories qui sont des sub_grids (affichent leurs enfants au lieu de venues).
  static const _subGridTags = {'Spicy'};

  /// Categorie → map fullscreen associee. Les 4 types de bars partagent une
  /// carte combinee (Bars carte) ; les clubs ont leur propre carte dediee.
  static bool _categoryHasMap(String category) {
    if (category == 'Club Discotheque') return true;
    if (nightBarCategories.contains(category)) return true;
    if (category == 'Spicy' || nightSpicyCategories.contains(category)) return true;
    return false;
  }

  /// Libelle raccourci pour l'en-tete de la liste venues.
  static String _displayLabel(BuildContext context, String category) =>
      nightCategoryLabel(context, category);

  static void _openMapFor(WidgetRef ref, String category) {
    if (category == 'Club Discotheque') {
      ref
          .read(modeSubcategoriesProvider.notifier)
          .select('night', NightClubsFullscreenMap.mapTag);
      return;
    }
    if (nightBarCategories.contains(category)) {
      // Memorise la cat source pour que le bouton "Liste" de la carte y revienne.
      ref.read(nightBarsMapSourceProvider.notifier).state = category;
      ref
          .read(modeSubcategoriesProvider.notifier)
          .select('night', NightBarsFullscreenMap.mapTag);
      return;
    }
    if (category == 'Spicy' || nightSpicyCategories.contains(category)) {
      ref.read(nightSpicyMapSourceProvider.notifier).state = category;
      ref
          .read(modeSubcategoriesProvider.notifier)
          .select('night', NightSpicyFullscreenMap.mapTag);
    }
  }

  static const _night = RubriqueTheme(
    accent: Color(0xFF060B2D), // bleu nuit (= tuile home Night)
    accent2: Color(0xFF1B2456),
  );

  RubriqueConfig _config(BuildContext context, WidgetRef ref) {
    return RubriqueConfig(
      theme: _night,
      eyebrowLeft: context.l10n.rubriqueEyebrow,
      eyebrowRight: 'AFTER',
      title: context.l10n.nightTitle,
      subtitle: context.l10n.nightSubtitle,
      sectionTitle: context.l10n.nightSectionTitle,
      activeChipAsTitle: true,
      proximitySort: true,
      chips: [
        RubriqueChip(context.l10n.nightChipClub, Icons.celebration_rounded,
            'Club Discotheque'),
        RubriqueChip(context.l10n.nightChipNightBar, Icons.nightlife_rounded,
            'Bar de nuit'),
        RubriqueChip(context.l10n.nightChipCocktails, Icons.local_bar_rounded,
            'Bar a cocktails'),
        RubriqueChip(context.l10n.nightChipShisha, Icons.air_rounded,
            'Bar a chicha'),
        RubriqueChip('Pub', Icons.sports_bar_rounded, 'Pub'),
        RubriqueChip('Spicy', Icons.local_fire_department_rounded, 'Spicy'),
      ],
      rubriqueKey: 'night',
      bannerTitle: context.l10n.nightBannerTitle,
      bannerSubtitle: context.l10n.nightBannerSubtitle,
      bannerCta: context.l10n.commonDiscover,
      onBack: () => context.go('/home'),
      // Section « Affinez votre recherche » : tous les lieux night de la ville
      // (indépendant du chip du haut) + carte, filtrés sur l'heure de
      // fermeture — la question qu'on se pose la nuit.
      refineItemsBuilder: (ref) => ref.watch(nightAllVenuesProvider).whenData(
            (venues) => venues
                .map((c) => RubriqueItem(
                      title: c.nom,
                      subtitle: [
                        if (c.categorie.isNotEmpty) c.categorie,
                        if (c.horaires.isNotEmpty) c.horaires,
                      ].join(' · '),
                      photoUrl: c.photo,
                      isVerified: c.isVerified,
                      isPartner: c.isPartner,
                      commerce: c,
                      onTap: (ctx) => CommerceRowCard.showDetailSheet(ctx, c),
                    ))
                .toList(),
          ),
      // Filtre par heure de fermeture, du plus tôt au plus tard. Le 1er chip
      // est celui sélectionné à l'ouverture de la section.
      // Un lieu dont les horaires sont vides ou illisibles n'apparaît dans
      // AUCUN chip — il n'y a pas de vue « tout » ici.
      refineChipsBuilder: (_) => [
        RefineChip(
          context.l10n.nightUntil2,
          (it) => closesUpTo(it.commerce?.horaires ?? '', 2),
          icon: Icons.local_bar_rounded,
        ),
        RefineChip(
          context.l10n.nightAfter2,
          (it) => closesAfter(it.commerce?.horaires ?? '', 3),
          icon: Icons.nightlife_rounded,
        ),
        RefineChip(
          context.l10n.nightAfter6,
          (it) => closesAfter(it.commerce?.horaires ?? '', 7),
          icon: Icons.dark_mode_rounded,
        ),
        RefineChip(
          context.l10n.nightAllNight,
          (it) => closingHour(it.commerce?.horaires ?? '') == 24,
          icon: Icons.all_inclusive_rounded,
        ),
      ],
      refineMapBuilder: (ctx, all, visible) => RefineMapSection(
        all: all,
        visible: visible,
        accentColor: '#060B2D', // accent Night (bleu nuit)
        title: context.l10n.nightMapTitle,
      ),
      // Juste sous la carte : raccourci vers les livreurs d'apéro.
      extraSections: (ctx) => const [SosAperoBanner()],
      partnersBuilder: (ref) => ref.watch(nightPartnersProvider).whenData(
            (list) => list
                .asMap()
                .entries
                .map((e) => RubriqueItem(
                      title: e.value.nom,
                      subtitle: [
                        if (e.value.categorie.isNotEmpty) e.value.categorie,
                        if (e.value.ville.isNotEmpty) e.value.ville,
                      ].join(' · '),
                      photoUrl: e.value.photo,
                      isVerified: e.value.isVerified,
                      isPartner: true,
                      commerce: e.value,
                      onTap: (ctx) => CommercePagerView.open(
                        ctx,
                        commerces: list,
                        initialIndex: e.key,
                      ),
                    ))
                .toList(),
          ),
      itemsBuilder: (ref, chipKey) {
        return ref.watch(nightVenuesByTagProvider(chipKey)).whenData(
              (list) => list
                  .asMap()
                  .entries
                  .map((e) => RubriqueItem(
                        title: e.value.nom,
                        subtitle: [
                          if (e.value.categorie.isNotEmpty) e.value.categorie,
                          if (e.value.ville.isNotEmpty) e.value.ville,
                        ].join(' · '),
                        photoUrl: e.value.photo,
                        isVerified: e.value.isVerified,
                        isPartner: e.value.isPartner,
                        // Coordonnées du lieu : sans elles, « Plus proche de
                        // moi » n'a aucune distance et ne trie rien. Le tap
                        // ouvre alors le pager dans l'ordre affiché (trié).
                        commerce: e.value,
                        // Ouvre le pager swipable avec la fiche detail riche
                        // (teaser, 6 photos, avis, likes, commentaires) —
                        // meme detail que l'ancienne liste Night.
                        onTap: (ctx) => CommercePagerView.open(
                          ctx,
                          commerces: list,
                          initialIndex: e.key,
                        ),
                      ))
                  .toList(),
            );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(nightCategoryProvider);

    // Cartes plein ecran (sans chrome editorial)
    if (selectedCategory != null &&
        (NightClubsFullscreenMap.isMapTag(selectedCategory) ||
            NightBarsFullscreenMap.isMapTag(selectedCategory) ||
            NightSpicyFullscreenMap.isMapTag(selectedCategory))) {
      return _resolveContent(context, ref, selectedCategory);
    }

    // Landing uniforme style Food (remplace NightHubGrid).
    if (selectedCategory == null) {
      // « Trouver ma soirée » flotte en bas de l'écran : visible dès
      // l'arrivée, sans scroller (la landing garde 120 px de marge en bas).
      return Stack(
        children: [
          Positioned.fill(
            child: RubriqueLandingView(config: _config(context, ref)),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 14,
            child: Center(child: NightPartyButton()),
          ),
        ],
      );
    }

    return Container(
      color: EditorialColors.ink,
      child: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverToBoxAdapter(
            child: EditorialMasthead(
              kicker: '${context.l10n.rubriqueNight} · ${_displayLabel(context, selectedCategory)}',
              title: _displayLabel(context, selectedCategory),
              accent: RubricColors.night,
              onBack: () => ref
                  .read(modeSubcategoriesProvider.notifier)
                  .select('night', null),
            ),
          ),
        ],
        body: _resolveContent(context, ref, selectedCategory),
      ),
    );
  }

  Widget _resolveContent(
    BuildContext context,
    WidgetRef ref,
    String? selectedCategory,
  ) {
    if (selectedCategory == null) return const NightHubGrid();
    if (NightClubsFullscreenMap.isMapTag(selectedCategory)) {
      return const NightClubsFullscreenMap();
    }
    if (NightBarsFullscreenMap.isMapTag(selectedCategory)) {
      return const NightBarsFullscreenMap();
    }
    if (NightSpicyFullscreenMap.isMapTag(selectedCategory)) {
      return const NightSpicyFullscreenMap();
    }
    if (_subGridTags.contains(selectedCategory)) {
      return _buildSubGrid(context, ref, selectedCategory);
    }
    return _buildVenueList(context, ref, selectedCategory);
  }

  Widget _buildSubGrid(BuildContext context, WidgetRef ref, String parentTag) {
    final modeTheme = ref.watch(modeThemeProvider);
    final childrenAsync = ref.watch(
      groupChildrenProvider((mode: 'night', groupe: parentTag)),
    );

    return Column(
      children: [
        // Back button row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              if (_categoryHasMap(parentTag)) ...[
                InkWell(
                  onTap: () => _openMapFor(ref, parentTag),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [modeTheme.primaryColor, modeTheme.primaryDarkColor],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: modeTheme.primaryColor.withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.near_me, size: 14, color: Colors.white),
                        SizedBox(width: 5),
                        Text(
                          context.l10n.commonMap,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  _displayLabel(context, parentTag),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: modeTheme.primaryDarkColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: () {
                  ref.read(modeSubcategoriesProvider.notifier).select('night', null);
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back_ios, size: 14, color: modeTheme.primaryColor),
                      const SizedBox(width: 4),
                      Text(
                        context.l10n.commonCategories,
                        style: TextStyle(
                          color: modeTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: childrenAsync.when(
            data: (children) {
              if (children.isEmpty) {
                return EmptyStateWidget(
                  message: context.l10n.commonNoSubcategory,
                  icon: Icons.nightlife,
                );
              }
              final gradient = LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [modeTheme.primaryColor, modeTheme.primaryDarkColor],
              );
              return GridView.count(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  for (final cat in children)
                    Builder(builder: (context) {
                      final count = ref.watch(nightCategoryCountProvider(cat.searchTag)).valueOrNull;
                      return DaySubcategoryCard(
                        emoji: '',
                        label: cat.label,
                        image: cat.imageUrl.isNotEmpty ? cat.imageUrl : null,
                        count: count,
                        gradient: gradient,
                        onTap: () => ref.read(modeSubcategoriesProvider.notifier).select('night', cat.searchTag),
                      );
                    }),
                ],
              );
            },
            loading: () => LoadingIndicator(color: modeTheme.primaryColor),
            error: (_, __) =>
                AppErrorWidget(message: context.l10n.commonLoadError),
          ),
        ),
      ],
    );
  }

  Widget _buildVenueList(
    BuildContext context,
    WidgetRef ref,
    String category,
  ) {
    final modeTheme = ref.watch(modeThemeProvider);
    final venuesAsync = ref.watch(nightVenuesProvider);

    final isAvenir = category == 'A venir';

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(nightVenuesProvider);
        ref.invalidate(nightVenuesByTagProvider);
        await Future<void>.delayed(const Duration(milliseconds: 500));
      },
      color: modeTheme.primaryColor,
      child: Column(
      children: [
        // Back button row (masquee sur A venir : la masthead a deja un back)
        if (!isAvenir) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                if (_categoryHasMap(category)) ...[
                  InkWell(
                    onTap: () => _openMapFor(ref, category),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [modeTheme.primaryColor, modeTheme.primaryDarkColor],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: modeTheme.primaryColor.withValues(alpha: 0.4),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.near_me, size: 14, color: Colors.white),
                          SizedBox(width: 5),
                          Text(
                            context.l10n.commonMap,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    _displayLabel(context, category),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: modeTheme.primaryDarkColor,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () {
                    ref.read(modeSubcategoriesProvider.notifier).select('night', null);
                    ref.read(dateRangeFilterProvider.notifier).state =
                        const DateRangeFilter();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back_ios,
                          size: 14,
                          color: modeTheme.primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          context.l10n.commonCategories,
                          style: TextStyle(
                            color: modeTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),
        ],

        Expanded(
          child: isAvenir
              ? _buildUserEventsList(context, ref)
              : venuesAsync.when(
                  data: (venues) {
                    // Les soirees / events de cette categorie sont visibles
                    // uniquement dans l'onglet "A venir" — ici on liste juste
                    // les etablissements (clubs, bars, etc.).
                    if (venues.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: 320),
                          EmptyStateWidget(
                            message: context.l10n.commonNoPlaceForCategory,
                            icon: Icons.nightlife,
                          ),
                          const BecomePartnerCard(rubrique: 'night'),
                        ],
                      );
                    }
                    // Tap ouvre le pager qui permet de swiper de droite vers la
                    // gauche pour voir le venue suivant — pour toutes les
                    // categories Night (clubs, bars, pubs, chicha, etc.).
                    return ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: venues.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CommerceRowCard(
                          commerce: venues[index],
                          onTap: () => CommercePagerView.open(
                            context,
                            commerces: venues,
                            initialIndex: index,
                          ),
                        ),
                      ),
                    );
                  },
                  loading: () =>
                      LoadingIndicator(color: modeTheme.primaryColor),
                  error: (error, _) => AppErrorWidget(
                    message: context.l10n.commonPlacesLoadError,
                    onRetry: () => ref.invalidate(nightVenuesProvider),
                  ),
                ),
        ),
      ],
      ),
    );
  }

  Widget _buildUserEventsList(BuildContext context, WidgetRef ref) {
    final userEvents = ref.watch(nightUserEventsProvider);
    final scrapedAsync = ref.watch(nightScrapedEventsProvider);
    final modeTheme = ref.watch(modeThemeProvider);
    final filter = ref.watch(dateRangeFilterProvider);

    // Filtre : uniquement les events a venir (>= aujourd'hui) + filtre temporel.
    bool isInRange(Event e) {
      final d = DateTime.tryParse(e.dateDebut);
      return d != null && filter.isInRange(d);
    }

    final scrapedEvents = (scrapedAsync.valueOrNull ?? []).where(isInRange).toList();
    final allEvents = <Event>[
      ...userEvents.where(isInRange),
      ...scrapedEvents,
    ];
    // Trier par date.
    allEvents.sort((a, b) => a.dateDebut.compareTo(b.dateDebut));

    // Afficher un loader seulement si pas encore d'events du tout.
    if (allEvents.isEmpty && scrapedAsync.isLoading) {
      return LoadingIndicator(color: modeTheme.primaryColor);
    }

    if (allEvents.isEmpty) {
      return Column(
        children: [
          DateRangeChipBar(),
          Expanded(
            child: EmptyStateWidget(
              message: context.l10n.commonNoEventYetAdd,
              icon: Icons.nightlife,
            ),
          ),
        ],
      );
    }
    return _buildDateGroupedEventsList(allEvents, modeTheme, context);
  }

  Widget _buildDateGroupedEventsList(List<Event> events, ModeTheme modeTheme, BuildContext context) {
    final grouped = <DateTime, List<Event>>{};
    for (final e in events) {
      final d = DateTime.tryParse(e.dateDebut);
      if (d == null) continue;
      final dateOnly = DateTime(d.year, d.month, d.day);
      grouped.putIfAbsent(dateOnly, () => []).add(e);
    }
    final sortedDays = grouped.keys.toList()..sort();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: DateRangeChipBar(),
        ),
        const SizedBox(height: 4),
        for (final day in sortedDays) ...[
          editorialDateHeader(
            editorialDayLabel(context, day),
            RubricColors.night,
            count: grouped[day]!.length,
          ),
          for (final event in grouped[day]!)
            editorialEventTileFromEvent(
              context,
              event,
              RubricColors.night,
              fallbackImage: 'assets/images/pochette_default.jpg',
            ),
        ],
      ],
    );
  }

}
