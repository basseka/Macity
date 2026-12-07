import 'dart:async';
import 'package:pulz_app/core/l10n/locale_provider.dart';
import 'dart:math' as math;
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:pulz_app/core/widgets/become_partner_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import 'package:pulz_app/core/utils/image_url.dart';
import 'package:pulz_app/core/constants/video_constants.dart';
import 'package:pulz_app/core/data/inspiration_service.dart';
import 'package:pulz_app/core/data/premium_banner_service.dart';
import 'package:pulz_app/core/widgets/commerce_row_card.dart';
import 'package:pulz_app/features/city/state/city_provider.dart';
import 'package:pulz_app/features/city/state/search_area_provider.dart';
import 'package:pulz_app/features/commerce/domain/models/commerce.dart';
import 'package:pulz_app/features/food/data/restaurant_venues_data.dart';
import 'package:pulz_app/features/food/presentation/food_design_tokens.dart';
import 'package:pulz_app/features/food/presentation/food_restaurants_fullscreen_map.dart';
import 'package:pulz_app/features/food/presentation/restaurant_detail_sheet.dart';
import 'package:pulz_app/features/food/state/food_venues_provider.dart';
import 'package:pulz_app/features/mode/state/mode_subcategory_provider.dart';
import 'package:pulz_app/features/reported_events/data/city_centers.dart';
import 'package:pulz_app/features/sport/presentation/widgets/venues_map_view.dart';

/// Écran "Rubrique Food" — refonte hi-fi (handoff mai 2026).
/// Hero vidéo + chips de filtre + carrousel restaurants + inspirations
/// + bannière réservation. Fond papier crème, accents vert sapin / teal.
class FoodRubriqueView extends ConsumerStatefulWidget {
  const FoodRubriqueView({super.key});

  @override
  ConsumerState<FoodRubriqueView> createState() => _FoodRubriqueViewState();
}

class _FoodRubriqueViewState extends ConsumerState<FoodRubriqueView> {
  static const _chips = <_Chip>[
    _Chip('Restaurants', Icons.restaurant_rounded, null),
    // Filtrent le champ `style` (et non le theme) : un resto gastro reste
    // aussi classe dans sa cuisine (Francais...).
    _Chip('Gastronomique', Icons.restaurant_menu_rounded, 'Gastronomique',
        hideWhenEmpty: true, byStyle: true,),
    _Chip('Semi-gastro', Icons.wine_bar_rounded, 'Bistronomique',
        hideWhenEmpty: true, byStyle: true,),
    _Chip('Guinguette', Icons.deck_rounded, 'Guinguette'),
    _Chip('Buffets', Icons.room_service_rounded, 'Buffet'),
    _Chip('Salon de Thé', Icons.local_cafe_rounded, 'Salon de the'),
    _Chip('Brunch', Icons.egg_alt_rounded, 'Brunch'),
    // Chips optionnels : masques dans les villes qui n'ont aucun
    // etablissement de ce theme, pour ne pas afficher un filtre vide.
    _Chip('Tapas', Icons.tapas_rounded, 'Tapas', hideWhenEmpty: true),
    _Chip('Pintxos', Icons.kebab_dining_rounded, 'Pintxos', hideWhenEmpty: true),
    _Chip('Poisson', Icons.set_meal_rounded, 'Poisson', hideWhenEmpty: true),
    _Chip('Viande', Icons.outdoor_grill_rounded, 'Viande', hideWhenEmpty: true),
  ];

  /// Themes de `_chips` : ce sont des formats de sortie, pas des cuisines.
  /// Exclus du filtre "Affinez votre recherche".
  static const _nonCuisineThemes = {
    'guinguette', 'buffet', 'salon de the', 'tapas', 'pintxos', 'poisson',
    'viande',
  };

  String _activeChip = 'Restaurants';

  /// Cuisine selectionnee dans "Affinez votre recherche" (null = toutes).
  String? _activeCuisine;
  final Set<String> _saved = {};
  Position? _userPosition;

  /// Tri par proximité (toggle du bouton "Plus proche de moi"). Se combine
  /// avec le filtre thème du chip actif (ex : guinguettes les plus proches).
  bool _sortByProximity = false;

  VideoPlayerController? _video;
  String? _videoUrl;
  bool _videoError = false;

  void _initVideo(String url) {
    _videoUrl = url;
    _videoError = false;
    final c = VideoPlayerController.networkUrl(Uri.parse(url));
    _video = c;
    c.setLooping(true);
    c.setVolume(0);
    c.initialize().then((_) {
      if (mounted) {
        c.play();
        setState(() {});
      }
    }).catchError((_) {
      if (mounted) setState(() => _videoError = true);
    });
  }

  void _disposeVideo() {
    _video?.dispose();
    _video = null;
    _videoUrl = null;
  }

  /// Rotation de la bannière Premium. Le curseur est partagé (provider
  /// non-autoDispose) : il survit à la navigation, donc revenir sur Food
  /// montre un AUTRE restaurant.
  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(bannerCursorProvider.notifier).advance();
    });
    _bannerTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) ref.read(bannerCursorProvider.notifier).advance();
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _disposeVideo();
    super.dispose();
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  List<RestaurantVenue> _filtered(List<RestaurantVenue> all) {
    final chip = _chips.firstWhere((c) => c.label == _activeChip);
    // 1) Filtre thème du chip actif (null = tous les restaurants).
    final base = chip.theme == null
        ? all
        : sortRestaurantsForCategory(
            all.where(chip.matches).toList(),
            chip.theme!,
          );
    // 2) Tri par proximité si le toggle est actif ET la position connue.
    //    Se combine avec le filtre ci-dessus (ex : guinguettes les + proches).
    if (_sortByProximity) {
      final pos = _userPosition;
      if (pos != null) {
        final withDist = base
            .map((r) => MapEntry(r, _haversineKm(pos.latitude, pos.longitude,
                r.latitude, r.longitude)))
            .toList()
          ..sort((a, b) => a.value.compareTo(b.value));
        return withDist.map((e) => e.key).toList();
      }
    }
    return base;
  }

  /// Distance Haversine en km entre 2 points (lat, lon en degres).
  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0; // rayon terre km
    final dLat = (lat2 - lat1) * math.pi / 180;
    final dLon = (lon2 - lon1) * math.pi / 180;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180) *
            math.cos(lat2 * math.pi / 180) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// Recupere la position user (rapide via lastKnown, fallback current).
  /// Pas de prompt agressif : si la permission n'est pas accordee, on
  /// laisse le mode "Plus proche" sans tri.
  Future<void> _ensureUserPosition() async {
    if (_userPosition != null) return;
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return;
      }
      // 1) lastKnown si recent : ultra-rapide, pas de prompt
      final last = await Geolocator.getLastKnownPosition();
      if (last != null && mounted) {
        setState(() => _userPosition = last);
      }
      // 2) fix courante pour affiner
      final current = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (mounted) {
        setState(() => _userPosition = current);
      }
    } catch (_) {
      // GPS off / permission refusee -> tri par proximité reste sans effet
    }
  }

  /// Toggle du bouton "Plus proche de moi" : active/desactive le tri par
  /// distance (combine au filtre thème courant). Si la localisation n'est
  /// pas disponible, on annule le toggle et on invite a l'activer.
  Future<void> _toggleProximitySort() async {
    final turningOn = !_sortByProximity;
    setState(() => _sortByProximity = turningOn);
    if (!turningOn) return;
    await _ensureUserPosition();
    if (!mounted) return;
    if (_userPosition == null) {
      setState(() => _sortByProximity = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.foodLocateToSort),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final restaurantsAsync = ref.watch(restaurantsSupabaseProvider);

    return Container(
      color: FoodTokens.bg,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Hero(
              video: _video,
              videoError: _videoError,
              onInitVideo: _initVideo,
              onDisposeVideo: _disposeVideo,
              currentVideoUrl: _videoUrl,
              onBack: () => context.go('/home'),
              onMapLive: () => ref
                  .read(modeSubcategoriesProvider.notifier)
                  .select('food', FoodRestaurantsFullscreenMap.mapTag),
              onOpenLink: _openLink,
            ),
            const SizedBox(height: 18),
            _chipsRow(restaurantsAsync.valueOrNull ?? const []),
            ..._partnerSection(restaurantsAsync.valueOrNull ?? const []),
            _sectionHeader(context.l10n.foodChipRestaurants,
                titleWidget: _activeFilterTitle(
                    restaurantsAsync.valueOrNull ?? const [],),
                actionLabel: context.l10n.foodNearestToMe,
                actionIcon: Icons.near_me_rounded,
                actionPill: true,
                actionActive: _sortByProximity,
                onSeeAll: _toggleProximitySort),
            _nearbyExtendedNote(restaurantsAsync.valueOrNull ?? const []),
            restaurantsAsync.when(
              data: (all) {
                final list = _filtered(all);
                if (list.isEmpty) return _emptyCarousel();
                return SizedBox(
                  height: 212,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      // Distance affichee uniquement quand le tri proximité
                      // est actif et qu'on a la position user.
                      double? distKm;
                      if (_sortByProximity && _userPosition != null) {
                        distKm = _haversineKm(
                          _userPosition!.latitude,
                          _userPosition!.longitude,
                          list[i].latitude,
                          list[i].longitude,
                        );
                      }
                      return _RestaurantCard(
                        venue: list[i],
                        coupDeCoeur: i == 0,
                        saved: _saved.contains(list[i].id),
                        distanceKm: distKm,
                        onToggleSaved: () => setState(() {
                          final id = list[i].id;
                          _saved.contains(id)
                              ? _saved.remove(id)
                              : _saved.add(id);
                        }),
                        onTap: () => RestaurantDetailSheet.show(
                          context,
                          list[i],
                          siblings: list,
                          index: i,
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => _loadingCarousel(),
              error: (_, __) => _emptyCarousel(),
            ),
            ..._inspirationsSection(),
            ..._cuisineSection(restaurantsAsync.valueOrNull ?? const []),
            _reservationBanner(),
          ],
        ),
      ),
    );
  }

  /// Ligne sous le titre quand la ville a peu de restos et que la liste est
  /// completee par les adresses les plus proches (rayon elargi).
  Widget _nearbyExtendedNote(List<RestaurantVenue> all) {
    final far = all
        .map((r) => r.distanceFromCenterKm)
        .whereType<double>()
        .fold<double>(0, math.max);
    if (far == 0) return const SizedBox.shrink();
    final city = ref.watch(areaVilleProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      child: Row(
        children: [
          const Icon(Icons.near_me_rounded, size: 13, color: FoodTokens.teal),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              context.l10n.foodNearbyExtended(city, far.ceil()),
              style: FoodTokens.chip(color: FoodTokens.forest),
            ),
          ),
        ],
      ),
    );
  }

  /// Titre du carrousel quand un filtre est actif : pastille teal (comme le
  /// chip actif) avec icône, nom du filtre, nombre de résultats et croix pour
  /// revenir à tous les restaurants. Null sans filtre (titre texte normal).
  Widget? _activeFilterTitle(List<RestaurantVenue> all) {
    if (_activeChip == 'Restaurants') return null;
    final chip = _chips.firstWhere((c) => c.label == _activeChip);
    final count = _filtered(all).length;
    return GestureDetector(
      onTap: () => setState(() => _activeChip = 'Restaurants'),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
        decoration: BoxDecoration(
          color: FoodTokens.teal,
          borderRadius: BorderRadius.circular(FoodTokens.rPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(chip.icon, size: 14, color: Colors.white),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                count > 0
                    ? '${_chipLabel(context, chip.label)} · $count'
                    : _chipLabel(context, chip.label),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FoodTokens.chip(color: Colors.white, w: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.close_rounded, size: 15, color: Colors.white),
          ],
        ),
      ),
    );
  }

  // ─── Chips ───────────────────────────────────────────────────────────
  Widget _chipsRow(List<RestaurantVenue> all) {
    final chips = _chips
        .where((c) =>
            !c.hideWhenEmpty ||
            c.label == _activeChip ||
            all.any(c.matches),)
        .toList();
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final c = chips[i];
          final active = c.label == _activeChip;
          return GestureDetector(
            onTap: () => setState(() => _activeChip = c.label),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              padding: EdgeInsets.symmetric(
                horizontal: active ? 9 : 8,
                vertical: active ? 5 : 4,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? FoodTokens.teal : FoodTokens.surface,
                borderRadius: BorderRadius.circular(FoodTokens.rPill),
                border: active
                    ? null
                    : Border.all(color: FoodTokens.stroke, width: 1),
                boxShadow: active
                    ? const [
                        BoxShadow(
                          color: Color(0x802BAB9A),
                          blurRadius: 14,
                          spreadRadius: -6,
                          offset: Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(c.icon,
                      size: 11,
                      color: active ? Colors.white : FoodTokens.ink),
                  const SizedBox(width: 5),
                  Text(
                    _chipLabel(context, c.label),
                    style: FoodTokens.chip(
                      color: active ? Colors.white : FoodTokens.ink,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── Section header ──────────────────────────────────────────────────
  Widget _sectionHeader(String title,
      {required VoidCallback onSeeAll,
      double? fontSize,
      String? actionLabel,
      IconData actionIcon = Icons.chevron_right,
      bool actionPill = false,
      bool actionActive = false,
      bool showAction = true,
      Widget? titleWidget}) {
    // actionPill : toggle pastille (plein = actif, contour = inactif).
    // sinon : lien texte discret + chevron.
    final Widget action;
    if (actionPill) {
      final Color fg = actionActive ? Colors.white : FoodTokens.forest;
      action = AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: actionActive ? FoodTokens.forest : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: FoodTokens.forest, width: 1.4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(actionIcon, size: 15, color: fg),
            const SizedBox(width: 5),
            Text(
              actionLabel ?? context.l10n.commonSeeAll,
              style: FoodTokens.chip(color: fg, w: FontWeight.w600),
            ),
          ],
        ),
      );
    } else {
      action = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            actionLabel ?? context.l10n.commonSeeAll,
            style: FoodTokens.chip(color: FoodTokens.forest),
          ),
          const SizedBox(width: 2),
          Icon(actionIcon, size: 16, color: FoodTokens.forest),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Filtre actif : la pastille prend toute la largeur libre (un
          // Flexible + Spacer la coupait en deux, le texte disparaissait).
          if (titleWidget != null) ...[
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: titleWidget,
              ),
            ),
            const SizedBox(width: 10),
          ] else ...[
            Text(
              title,
              style: FoodTokens.sectionHeader(fontSize: fontSize ?? 14),
            ),
            const Spacer(),
          ],
          if (showAction)
            GestureDetector(
              onTap: onSeeAll,
              behavior: HitTestBehavior.opaque,
              child: action,
            ),
        ],
      ),
    );
  }

  Widget _loadingCarousel() => const SizedBox(
        height: 212,
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(FoodTokens.forest),
            ),
          ),
        ),
      );

  Widget _emptyCarousel() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              context.l10n.landingNoPlaceForSelection,
              style: FoodTokens.body(),
            ),
          ),
          // Rien ici : on invite les établissements du coin.
          const BecomePartnerCard(rubrique: 'food'),
        ],
      );

  // ─── Partenaires ─────────────────────────────────────────────────────
  /// Carrousel "Nos restaurants partenaires" (Piste C : cartes natives +
  /// badge doré). Rotation quotidienne pour que chaque partenaire passe en
  /// tête à tour de rôle. Section masquée s'il n'y a aucun partenaire.
  List<Widget> _partnerSection(List<RestaurantVenue> all) {
    final partners = all.where((r) => r.isPartner).toList();
    if (partners.isEmpty) return const [];
    // Mélange HORAIRE (et non quotidien) : la graine est l'heure écoulée depuis
    // epoch. Stable pendant l'heure — donc pas de re-tri à chaque rebuild — et
    // identique sur tous les appareils.
    //
    // Plus de `take(10)` : le rail défile, donc plafonner excluait 22 des 32
    // partenaires pendant une journée entière. Tout le monde est présent ;
    // c'est l'ordre qui tourne, et donc qui occupe les 2 premières places
    // réellement visibles.
    final seed = DateTime.now().millisecondsSinceEpoch ~/ 3600000;
    partners.shuffle(math.Random(seed));
    final list = partners;
    return [
      _sectionHeader(context.l10n.foodPartners,
          showAction: false, onSeeAll: () {}),
      SizedBox(
        height: 212,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) => _RestaurantCard(
            venue: list[i],
            coupDeCoeur: false,
            saved: _saved.contains(list[i].id),
            onToggleSaved: () => setState(() {
              final id = list[i].id;
              _saved.contains(id) ? _saved.remove(id) : _saved.add(id);
            }),
            onTap: () => RestaurantDetailSheet.show(
              context,
              list[i],
              siblings: list,
              index: i,
            ),
          ),
        ),
      ),
    ];
  }

  // ─── Inspirations ────────────────────────────────────────────────────
  /// Carrousel dynamique alimente par la table `inspirations` (rubrique='food')
  /// (editee depuis /admin.html). Masque entierement la section — titre
  /// inclus — tant qu'il n'y a aucune carte active pour la ville.
  List<Widget> _inspirationsSection() {
    final items =
        ref.watch(inspirationsWithPartnersProvider('food')).valueOrNull ??
            const [];
    if (items.isEmpty) return const [];
    return [
      _sectionHeader(context.l10n.landingInspirations,
          onSeeAll: () {}, fontSize: 11.5),
      SizedBox(
        height: 178,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => _InspirationCard(
            data: items[i],
            onTap: () => _onInspirationTap(items[i]),
            onOpenSite: () => _openSite(items[i].siteUrl),
          ),
        ),
      ),
    ];
  }

  /// Tap carte : si le thème correspond à un chip Food on bascule le
  /// filtre dessus ; sinon, à défaut, on ouvre le site s'il y en a un.
  void _onInspirationTap(Inspiration insp) {
    // Carte partenaire (Gold) : le tap ouvre SA fiche, pas un filtre.
    if (insp.isPartnerCard) {
      _openInspirationFiche(insp);
      return;
    }
    final theme = insp.theme.trim();
    if (theme.isNotEmpty) {
      final match = _chips.where((c) =>
          c.theme != null &&
          c.theme!.toLowerCase() == theme.toLowerCase());
      if (match.isNotEmpty) {
        setState(() => _activeChip = match.first.label);
        return;
      }
    }
    _openSite(insp.siteUrl);
  }

  /// Ouvre la fiche rattachée à une carte Inspirations vendue à un partenaire.
  Future<void> _openInspirationFiche(Inspiration insp) async {
    final commerce =
        await fetchCommerceBySource(insp.sourceTable!, insp.sourceId!);
    if (!mounted) return;
    if (commerce != null) {
      CommerceRowCard.showDetailSheet(context, commerce,
          isRestaurant: true,);
    } else if (insp.siteUrl.trim().isNotEmpty) {
      _openSite(insp.siteUrl);
    }
  }

  Future<void> _openSite(String url) async {
    final u = url.trim();
    if (u.isEmpty) return;
    final uri = Uri.tryParse(u);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  // ─── Affinez votre recherche ─────────────────────────────────────────
  /// Chips de cuisine (Africain, Japonais, Italien...) + carrousel qui
  /// reagit au chip actif. Les cuisines proposees sont deduites des donnees
  /// (on n'affiche pas un filtre qui ne renverrait rien) et ordonnees selon
  /// [RestaurantVenuesData.themes].
  List<Widget> _cuisineSection(List<RestaurantVenue> all) {
    final present = <String>{
      for (final r in all)
        if (r.theme.trim().isNotEmpty) r.theme.trim().toLowerCase(),
    };
    final cuisines = RestaurantVenuesData.themes
        .where((t) =>
            t != 'Tous' &&
            !_nonCuisineThemes.contains(t.toLowerCase()) &&
            present.contains(t.toLowerCase()))
        .toList();
    // Villes sans cuisine renseignee (fiches importees hors Toulouse) : pas de
    // chips, mais on garde la carte des restaurants, sans filtre.
    if (cuisines.isEmpty) {
      return [
        _sectionHeader(context.l10n.commonMap,
            showAction: false, onSeeAll: () {}),
        _cuisineMap(all, filterByCuisine: false),
      ];
    }

    final selected = _activeCuisine;
    // Chip actif = clé de `priorities` cote admin (panneau 🎯 Cat) : 'Tous'
    // retombe sur l'override 'Restaurant', sinon la cuisine selectionnee.
    final list = selected == null
        ? sortRestaurantsForCategory(all, 'Restaurant')
        : sortRestaurantsForCategory(
            all.where((r) => r.matchesTheme(selected)).toList(),
            selected,
          );

    return [
      _sectionHeader(context.l10n.landingRefine,
          showAction: false, onSeeAll: () {}),
      SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
          itemCount: cuisines.length + 1,
          separatorBuilder: (_, __) => const SizedBox(width: 6),
          itemBuilder: (_, i) {
            if (i == 0) {
              return _cuisineChip(context.l10n.refineAll, selected == null,
                  () => setState(() => _activeCuisine = null));
            }
            final c = cuisines[i - 1];
            return _cuisineChip(c, selected == c,
                () => setState(() => _activeCuisine = c));
          },
        ),
      ),
      const SizedBox(height: 14),
      if (list.isEmpty)
        _emptyCarousel()
      else
        SizedBox(
          height: 212,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => _RestaurantCard(
              venue: list[i],
              coupDeCoeur: false,
              saved: _saved.contains(list[i].id),
              onToggleSaved: () => setState(() {
                final id = list[i].id;
                _saved.contains(id) ? _saved.remove(id) : _saved.add(id);
              }),
              onTap: () => RestaurantDetailSheet.show(
                context,
                list[i],
                siblings: list,
                index: i,
              ),
            ),
          ),
        ),
      _cuisineMap(all),
    ];
  }

  /// Carte des restaurants sous "Affinez votre recherche". Points vert sapin,
  /// masques/reaffiches selon le chip cuisine actif. Cadrage fixe sur le centre
  /// de la ville selectionnee (jamais sur la position user) pour que la vue ne
  /// saute pas d'un filtre a l'autre.
  Widget _cuisineMap(List<RestaurantVenue> all,
      {bool filterByCuisine = true}) {
    final city = ref.watch(selectedCityProvider);
    final center = CityCenters.center(city) ?? (lat: 43.6047, lng: 1.4442);
    // `categorie` porte la cuisine : elle s'affiche dans le popup du point.
    final located =
        all.where((r) => r.latitude != 0 && r.longitude != 0).toList();
    if (located.isEmpty) return const SizedBox.shrink();
    final cuisine = filterByCuisine ? _activeCuisine : null;
    final visible = cuisine == null
        ? null
        : [
            for (var i = 0; i < located.length; i++)
              if (located[i].matchesTheme(cuisine)) i,
          ];
    final points = [
      for (final r in located)
        CommerceModel(
          nom: r.name,
          adresse: r.adresse,
          latitude: r.latitude,
          longitude: r.longitude,
          horaires: r.horaires,
          categorie: r.theme.trim(),
          lienMaps: r.lienMaps,
          telephone: r.telephone,
          photo: r.photo,
          siteWeb: r.websiteUrl,
          isVerified: r.isVerified,
        ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(FoodTokens.rCard),
        child: SizedBox(
          height: 390,
          child: VenuesMapView(
            venues: points,
            title: context.l10n.foodChipRestaurants,
            accentColor: '#0F3D2E', // FoodTokens.forest
            autoLocate: false,
            showClosestPanel: false,
            showLegend: false,
            initialZoom: 13,
            centerLat: center.lat,
            centerLng: center.lng,
            visibleIndices: visible,
            onVenueTap: (c) {
              final i = points.indexOf(c);
              if (i < 0) return;
              RestaurantDetailSheet.show(context, located[i],
                  siblings: located, index: i);
            },
          ),
        ),
      ),
    );
  }

  Widget _cuisineChip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? FoodTokens.forest : FoodTokens.surface,
          borderRadius: BorderRadius.circular(FoodTokens.rPill),
          border: active ? null : Border.all(color: FoodTokens.stroke, width: 1),
        ),
        child: Text(
          label,
          style: FoodTokens.chip(
            color: active ? Colors.white : FoodTokens.ink,
            w: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ─── Bannière réservation ────────────────────────────────────────────
  Widget _reservationBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        decoration: BoxDecoration(
          color: FoodTokens.surface,
          borderRadius: BorderRadius.circular(FoodTokens.rCard),
          border: Border.all(color: FoodTokens.hairline, width: 1),
          boxShadow: FoodTokens.banner,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0x1F2BAB9A),
                borderRadius: BorderRadius.circular(FoodTokens.rIconTile),
              ),
              child: const Icon(Icons.calendar_today_rounded,
                  size: 20, color: FoodTokens.forest),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.foodBannerTitle,
                      style: FoodTokens.bannerTitle()),
                  const SizedBox(height: 2),
                  Text(context.l10n.foodBannerSubtitle,
                      style: FoodTokens.meta(color: FoodTokens.muted)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final list =
                    _filtered(ref.read(restaurantsSupabaseProvider).value ?? []);
                if (list.isNotEmpty) {
                  RestaurantDetailSheet.show(context, list.first);
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: FoodTokens.forest,
                  borderRadius: BorderRadius.circular(FoodTokens.rPill),
                  boxShadow: FoodTokens.ctaPill(),
                ),
                child: Text(
                  context.l10n.commonDiscover,
                  style: FoodTokens.chip(
                      color: Colors.white, w: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip {
  final String label;
  final IconData icon;
  final String? theme; // null = "Restaurants" (tout)
  final bool hideWhenEmpty;

  /// Filtre sur `style` (Gastronomique, Bistronomique) au lieu du theme.
  final bool byStyle;
  const _Chip(this.label, this.icon, this.theme,
      {this.hideWhenEmpty = false, this.byStyle = false,});

  bool matches(RestaurantVenue r) => byStyle
      ? r.style.toLowerCase() == theme!.toLowerCase()
      : r.matchesTheme(theme!);
}


// ─── Hero ──────────────────────────────────────────────────────────────
class _Hero extends StatelessWidget {
  final VideoPlayerController? video;
  final bool videoError;
  final String? currentVideoUrl;
  final void Function(String url) onInitVideo;
  final VoidCallback onDisposeVideo;
  final VoidCallback onBack;
  final VoidCallback onMapLive;
  final Future<void> Function(String url) onOpenLink;

  const _Hero({
    required this.video,
    required this.videoError,
    required this.currentVideoUrl,
    required this.onInitVideo,
    required this.onDisposeVideo,
    required this.onBack,
    required this.onMapLive,
    required this.onOpenLink,
  });

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Consumer(
      builder: (context, ref, _) {
        // Priorité aux restaurants Premium : leur vidéo, ou leur photo à
        // défaut (ils ont payé la place, ils l'occupent). `mode_banners` n'est
        // plus que le repli quand aucun Premium n'a de média dans cette ville.
        final pool = ref.watch(premiumBannerPoolProvider('food')).asData?.value
            ?? const <PremiumBannerSlot>[];
        final slot = slotAt(pool, ref.watch(bannerCursorProvider));

        final bannerAsync = ref.watch(modeBannerVideoProvider);
        final banner = bannerAsync.asData?.value;

        final wantedVideo = slot?.videoUrl.isNotEmpty == true
            ? slot!.videoUrl
            : (slot == null ? banner?.videoUrl : null);
        if (wantedVideo != null && currentVideoUrl != wantedVideo) {
          onDisposeVideo();
          onInitVideo(wantedVideo);
        }
        // NE PAS détruire le contrôleur ici quand le slot n'a pas de vidéo :
        // `video` est un paramètre capturé au build, il garderait une référence
        // vers un contrôleur détruit et lire `c.value` donnait un écran gris.
        // On se contente de ne pas l'afficher ; il sera libéré au prochain
        // chargement ou au dispose du parent.
        final c = video;
        final ready = c != null &&
            wantedVideo != null &&
            currentVideoUrl == wantedVideo &&
            c.value.isInitialized &&
            !videoError &&
            c.value.size.width > 0;
        final slotPhoto = (slot != null && !slot.hasVideo) ? slot.photoUrl : '';

        return SizedBox(
          height: 260,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Vidéo / poster fallback
              if (ready)
                // ClipRect indispensable : FittedBox ne découpe pas
                // (clipBehavior = Clip.none). Une vidéo portrait mise en
                // BoxFit.cover sur une bannière large déborde sinon en hauteur.
                ClipRect(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: c.value.size.width,
                      height: c.value.size.height,
                      child: VideoPlayer(c),
                    ),
                  ),
                )
              else if (slotPhoto.isNotEmpty)
                // Premium sans vidéo : sa photo occupe la place payée.
                Image.network(
                  // PNG de 400-500 ko à l'origine : servi en webp redimensionné.
                  optimizedImageUrl(slotPhoto, width: 900),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF3A1F14), Color(0xFF7A3B22)],
                      ),
                    ),
                  ),
                )
              else
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF3A1F14), Color(0xFF7A3B22)],
                    ),
                  ),
                ),

              // Gradient haut (lisibilité status bar)
              const Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x66000000), Color(0x00000000)],
                      ),
                    ),
                  ),
                ),
              ),

              // Gradient bas (fond → crème)
              const Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x00000000),
                          Color(0x73000000),
                          Color(0xD90B1410),
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ),

              // Identification du partenaire : relie la vidéo au restaurant.
              // Placée sous la barre du haut pour ne pas gêner Map Live.
              if (slot != null)
                Positioned(
                  top: topPad + 52,
                  right: 18,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        CommerceRowCard.showDetailSheet(context, slot.commerce,
                            isRestaurant: true,),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 6),
                          constraints: const BoxConstraints(maxWidth: 230),
                          decoration: BoxDecoration(
                            color: const Color(0xC70B1410),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                                color: const Color(0xFFC79A3E)
                                    .withValues(alpha: 0.55),
                                width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded,
                                  size: 13, color: Color(0xFFC79A3E)),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  slot.nom,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              // Top row : back + Map Live
              Positioned(
                top: topPad + 8,
                left: 18,
                right: 18,
                child: Row(
                  children: [
                    _glassCircle(
                      onTap: onBack,
                      child: const Icon(Icons.chevron_left,
                          size: 17, color: FoodTokens.ink),
                    ),
                    const Spacer(),
                    _mapLivePill(context, onMapLive),
                  ],
                ),
              ),

              // Bloc bas : eyebrow + titre + sous-titre + "En savoir plus"
              Positioned(
                left: 20,
                right: 20,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(context.l10n.foodTitle, style: FoodTokens.heroTitle()),
                              const SizedBox(height: 8),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 230),
                                child: Text(
                                  context.l10n.foodSubtitle,
                                  style: FoodTokens.body(
                                      color: Colors.white
                                          .withValues(alpha: 0.78)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              // Priorité au site du Premium affiché : c'est SON
                              // emplacement, pas celui de la ville.
                              final target = (slot?.siteUrl.isNotEmpty == true)
                                  ? slot!.siteUrl
                                  : banner?.linkUrl;
                              if (target != null && target.isNotEmpty) {
                                onOpenLink(target);
                              }
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                  FoodTokens.rPill),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                    sigmaX: 14, sigmaY: 14),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xC70B1410),
                                    borderRadius: BorderRadius.circular(
                                        FoodTokens.rPill),
                                    border: Border.all(
                                      color: Colors.white
                                          .withValues(alpha: 0.14),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        context.l10n.commonLearnMore,
                                        style: FoodTokens.chip(
                                            color: Colors.white,
                                            w: FontWeight.w600),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.arrow_outward_rounded,
                                          size: 10, color: Colors.white),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _glassCircle({required Widget child, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.96),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.6), width: 1),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x59000000),
                  blurRadius: 12,
                  spreadRadius: -4,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }


  Widget _mapLivePill(BuildContext context, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 34,
        padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
        decoration: BoxDecoration(
          // Fond teal sature pour ressortir nettement sur le hero photo.
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [FoodTokens.teal, Color(0xFF0EA5A4)],
          ),
          borderRadius: BorderRadius.circular(FoodTokens.rPill),
          border: Border.all(
              color: Colors.white.withValues(alpha: 0.4), width: 1),
          boxShadow: [
            BoxShadow(
              color: FoodTokens.teal.withValues(alpha: 0.5),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.near_me_rounded,
                size: 13, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              context.l10n.foodAroundMe,
              style: FoodTokens.chip(color: Colors.white).copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Carte restaurant ──────────────────────────────────────────────────
class _RestaurantCard extends StatelessWidget {
  final RestaurantVenue venue;
  final bool coupDeCoeur;
  final bool saved;
  final VoidCallback onToggleSaved;
  final VoidCallback onTap;
  /// Distance en km a l'utilisateur. Null = pas affichee (mode autre que
  /// "Plus proche" ou position user inconnue).
  final double? distanceKm;

  const _RestaurantCard({
    required this.venue,
    required this.coupDeCoeur,
    required this.saved,
    required this.onToggleSaved,
    required this.onTap,
    this.distanceKm,
  });

  /// Affiche "350 m" si < 1 km, sinon "1.2 km" ou "12 km" (entier si >= 10).
  static String _formatDistance(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    if (km < 10) return '${km.toStringAsFixed(1)} km';
    return '${km.round()} km';
  }

  @override
  Widget build(BuildContext context) {
    // Distance a l'utilisateur (mode "Plus proche"), sinon distance au
    // centre-ville pour une adresse ajoutee par le rayon elargi.
    final dist = distanceKm ?? venue.distanceFromCenterKm;
    final hasPhoto =
        venue.photo.isNotEmpty && venue.photo.startsWith('http');
    final cuisine = [
      if (venue.theme.isNotEmpty) venue.theme,
      if (venue.quartier.isNotEmpty) venue.quartier,
    ].join(' · ');

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(FoodTokens.rCard),
          border: Border.all(color: FoodTokens.hairline, width: 1),
          boxShadow: FoodTokens.card,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasPhoto)
              CachedNetworkImage(
                imageUrl: venue.photo,
                fit: BoxFit.cover,
                placeholder: (_, __) => const ColoredBox(
                    color: Color(0xFF2A332D)),
                errorWidget: (_, __, ___) => const _CardGradient(),
              )
            else
              const _CardGradient(),

            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x59000000),
                    Color(0x00000000),
                    Color(0x00000000),
                    Color(0xD9000000),
                  ],
                  stops: [0.0, 0.28, 0.45, 1.0],
                ),
              ),
            ),

            if (venue.isPartner)
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(4, 2, 4, 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC79A3E),
                    borderRadius: BorderRadius.circular(FoodTokens.rPill),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x80C79A3E),
                        blurRadius: 6,
                        spreadRadius: -2,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star,
                          size: 6, color: Color(0xFF2A1E06)),
                      const SizedBox(width: 2),
                      Text(context.l10n.commonPartner,
                          style: FoodTokens.tinyTag(
                            color: const Color(0xFF2A1E06),
                            size: 5,
                            spacing: 0.5,
                            w: FontWeight.w800,
                          )),
                    ],
                  ),
                ),
              )
            else if (coupDeCoeur)
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding:
                      const EdgeInsets.fromLTRB(4, 2, 4, 2),
                  decoration: BoxDecoration(
                    color: FoodTokens.teal,
                    borderRadius: BorderRadius.circular(FoodTokens.rPill),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x802BAB9A),
                        blurRadius: 6,
                        spreadRadius: -2,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.favorite,
                          size: 5, color: Color(0xFF08221C)),
                      const SizedBox(width: 2),
                      Text(context.l10n.foodFavourite,
                          style: FoodTokens.tinyTag(
                            color: const Color(0xFF08221C),
                            size: 5,
                            spacing: 0.5,
                            w: FontWeight.w800,
                          )),
                    ],
                  ),
                ),
              ),

            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: onToggleSaved,
                behavior: HitTestBehavior.opaque,
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.18),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                            width: 1),
                      ),
                      child: Icon(
                        saved ? Icons.favorite : Icons.favorite_border,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Pill distance : mode "Plus proche" ou adresse hors ville.
                  if (dist != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: FoodTokens.teal,
                        borderRadius:
                            BorderRadius.circular(FoodTokens.rPill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.near_me_rounded,
                              size: 10, color: Colors.white),
                          const SizedBox(width: 3),
                          Text(
                            _formatDistance(dist),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    venue.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: FoodTokens.cardName(),
                  ),
                  if (cuisine.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      cuisine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FoodTokens.meta(
                          color: Colors.white.withValues(alpha: 0.75)),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Color(0x33FFFFFF), width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (venue.style.isNotEmpty) ...[
                          const Icon(Icons.local_dining_rounded,
                              size: 12, color: FoodTokens.amber),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              venue.style,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FoodTokens.meta(
                                  color: Colors.white, w: FontWeight.w600),
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (venue.quartier.isNotEmpty) ...[
                          Icon(Icons.location_on_rounded,
                              size: 12,
                              color: Colors.white.withValues(alpha: 0.85)),
                          const SizedBox(width: 4),
                          Text(
                            venue.quartier,
                            style: FoodTokens.meta(
                                color:
                                    Colors.white.withValues(alpha: 0.85)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardGradient extends StatelessWidget {
  const _CardGradient();
  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A332D), Color(0xFF142019)],
          ),
        ),
      );
}

// ─── Carte inspiration ─────────────────────────────────────────────────
class _InspirationCard extends StatelessWidget {
  final Inspiration data;
  final VoidCallback onTap;
  final VoidCallback onOpenSite;
  const _InspirationCard({
    required this.data,
    required this.onTap,
    required this.onOpenSite,
  });

  static const _imgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A1F14), Color(0xFF7A3B22)],
  );

  @override
  Widget build(BuildContext context) {
    final hasSite = data.siteUrl.trim().isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 124,
        decoration: BoxDecoration(
          color: FoodTokens.dark,
          borderRadius: BorderRadius.circular(FoodTokens.rInspiration),
          boxShadow: FoodTokens.mini,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 62,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  data.photoUrl.trim().isEmpty
                      ? const DecoratedBox(
                          decoration: BoxDecoration(gradient: _imgGradient),
                        )
                      : CachedNetworkImage(
                          // Vignette de 124x62 : 300 px suffit, en webp.
                          imageUrl: optimizedImageUrl(data.photoUrl, width: 300),
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const DecoratedBox(
                            decoration: BoxDecoration(gradient: _imgGradient),
                          ),
                          errorWidget: (_, __, ___) => const DecoratedBox(
                            decoration: BoxDecoration(gradient: _imgGradient),
                          ),
                        ),
                  // Carte vendue à un partenaire : marqueur doré discret.
                  if (data.isPartnerCard)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: const Color(0xC70B1410),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFFC79A3E)
                                  .withValues(alpha: 0.7),
                              width: 0.8),
                        ),
                        child: const Icon(Icons.star_rounded,
                            size: 10, color: Color(0xFFC79A3E)),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: FoodTokens.meta(
                          color: Colors.white, w: FontWeight.w600),
                    ),
                    if (data.description.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        data.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: FoodTokens.tinyTag(
                          color: Colors.white.withValues(alpha: 0.62),
                          size: 9.5,
                          spacing: 0,
                          w: FontWeight.w400,
                        ),
                      ),
                    ],
                    const Spacer(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: hasSite ? onOpenSite : onTap,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: FoodTokens.teal,
                          ),
                          child: const Icon(Icons.arrow_outward_rounded,
                              size: 11, color: Color(0xFF08221C)),
                        ),
                      ),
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

/// Libelle affiche d'un chip Food (c.label sert aussi de cle d'etat).
String _chipLabel(BuildContext context, String label) => switch (label) {
      'Restaurants' => context.l10n.foodChipRestaurants,
      'Guinguette' => context.l10n.foodChipGuinguette,
      'Buffets' => context.l10n.foodChipBuffets,
      'Salon de Thé' => context.l10n.foodChipTeaRoom,
      'Brunch' => context.l10n.foodChipBrunch,
      'Gastronomique' => context.l10n.foodChipGastro,
      'Semi-gastro' => context.l10n.foodChipSemiGastro,
      'Tapas' => context.l10n.foodChipTapas,
      'Pintxos' => context.l10n.foodChipPintxos,
      'Poisson' => context.l10n.foodChipFish,
      'Viande' => context.l10n.foodChipMeat,
      _ => label,
    };
