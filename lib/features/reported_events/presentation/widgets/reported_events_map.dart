import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:pulz_app/core/constants/api_constants.dart';
import 'package:pulz_app/core/l10n/locale_provider.dart';
import 'package:pulz_app/core/services/lieu_deeplink_service.dart';
import 'package:pulz_app/core/widgets/commerce_row_card.dart';
import 'package:pulz_app/core/widgets/event_fullscreen_popup.dart';
import 'package:pulz_app/core/theme/design_tokens.dart';
import 'package:pulz_app/core/utils/haversine.dart';
import 'package:pulz_app/features/city/state/city_provider.dart';
import 'package:pulz_app/features/reported_events/data/city_centers.dart';
import 'package:pulz_app/features/reported_events/data/featured_map_events_provider.dart';
import 'package:pulz_app/features/reported_events/data/partner_locations_provider.dart';
import 'package:pulz_app/features/reported_events/domain/models/reported_event.dart';
import 'package:pulz_app/features/reported_events/presentation/widgets/reported_events_paged_sheet.dart';
import 'package:pulz_app/features/reported_events/state/reported_events_provider.dart';
import 'package:pulz_app/features/reported_events/state/reported_events_realtime_provider.dart';

/// Mini-carte Leaflet (WebView) qui affiche les signalements actifs sous forme
/// de points rouges pulsants. Pattern adapte de `VenuesMapView`.
///
/// Tap sur un point -> ouvre le bottom sheet detail du signalement.
class ReportedEventsMap extends ConsumerStatefulWidget {
  final double height;

  /// Si true, n'écoute pas le provider real-time et injecte des markers
  /// fictifs autour du centre ville pour la presentation home.
  final bool usePresentationMarkers;

  /// Page MapLive plein écran : affiche le bouton « Me localiser » et
  /// démarre cadré sur la ville (tous les points) plutôt que sur le GPS.
  final bool fullscreen;

  /// Plein ecran : distance du bouton « Me localiser » au bas de l'ecran
  /// (au-dessus de la bande des stories posee sur la carte).
  final double locateBottom;

  const ReportedEventsMap({
    super.key,
    this.height = 180,
    this.usePresentationMarkers = false,
    this.fullscreen = false,
    this.locateBottom = 12,
  });

  /// Centre la carte (deja chargee) sur un point : recherche de ville sur la
  /// Map Live. Sans effet tant que la carte n'est pas prete.
  static Future<void> flyTo(double lat, double lng, {int zoom = 12}) async {
    final c = _MapWebViewCache.controller;
    if (c == null || !_MapWebViewCache.pageReady) return;
    await c.runJavaScript('map.flyTo([$lat, $lng], $zoom, {duration: 1.2}); void 0;');
  }

  @override
  ConsumerState<ReportedEventsMap> createState() => _ReportedEventsMapState();
}

/// Cache global du WebView de la map. La premiere instance cree + charge le
/// controller ; les suivantes (re-mount apres push/pop) reutilisent le meme
/// controller deja "page ready" -> plus de spinner pendant le re-chargement
/// Leaflet/tiles.
class _MapWebViewCache {
  static WebViewController? controller;
  static bool pageReady = false;
  // Notifier qui re-route les taps marker vers l'instance actuelle.
  static void Function(String id)? onMarkerTap;
}

class _ReportedEventsMapState extends ConsumerState<ReportedEventsMap> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _pageReady = false;
  bool _locating = false;
  List<ReportedEvent> _lastEvents = const [];
  List<PartnerLocation> _partners = const [];
  String? _lastCity;

  /// Events « À la une » (badge de la Map Live) et état du badge.
  List<FeaturedMapEvent> _featured = const [];
  bool _featuredOn = false;
  bool _focusFeaturedPending = false;
  // Premier passage du build : l'allumage par défaut ne déplace pas la carte
  // (seul un tap sur le badge la fait filer vers un event).
  bool _featuredInitDone = false;

  /// Rayon de tolérance (m) pour considérer qu'une story est faite CHEZ un
  /// partenaire (dérive GPS + centroïde du POI).
  static const double _partnerMatchMeters = 80;

  /// Le plus proche partenaire à moins de [_partnerMatchMeters], sinon null.
  String? _partnerNameAt(double lat, double lng) {
    var best = _partnerMatchMeters;
    String? name;
    for (final p in _partners) {
      final d = Haversine.distanceInMeters(lat, lng, p.lat, p.lng);
      if (d <= best) {
        best = d;
        name = p.name;
      }
    }
    return name;
  }

  @override
  void initState() {
    super.initState();
    // Bind le callback de tap marker a CETTE instance (re-route via cache).
    _MapWebViewCache.onMarkerTap = _handleMarkerTap;

    if (_MapWebViewCache.controller != null) {
      // Reuse : on a deja un controller charge en memoire.
      _controller = _MapWebViewCache.controller!;
      _pageReady = _MapWebViewCache.pageReady;
      _isLoading = !_pageReady;
      // Re-injecter les markers/centre avec les donnees fraiches.
      if (_pageReady) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_lastCity != null) _centerOnCity(_lastCity!);
          if (widget.usePresentationMarkers) {
            _injectPresentationMarkersForCurrentCity();
          } else {
            // Meme sans story : pose les pins partenaires.
            _injectMarkers(_lastEvents);
          }
        });
      }
      return;
    }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.bg)
      ..setUserAgent('PulzApp/1.0 (https://pulzapp.fr)')
      ..addJavaScriptChannel(
        'FlutterReportTap',
        // Channel statique : route vers l'instance courante via le cache.
        // Empeche le callback de capturer un `this` mort apres pop/push.
        onMessageReceived: (msg) {
          _MapWebViewCache.onMarkerTap?.call(msg.message);
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            _MapWebViewCache.pageReady = true;
            if (mounted) setState(() => _isLoading = false);
            _pageReady = true;
            if (_lastCity != null) _centerOnCity(_lastCity!);
            if (widget.usePresentationMarkers) {
              _injectPresentationMarkersForCurrentCity();
            } else {
              // Meme sans story : pose les pins partenaires.
              _injectMarkers(_lastEvents);
            }
          },
        ),
      );
    _MapWebViewCache.controller = _controller;
    _loadHtml();
  }

  @override
  void dispose() {
    // Important : on ne dispose PAS le controller, il reste vivant dans le
    // cache pour le prochain mount. On detache juste le callback de tap.
    if (_MapWebViewCache.onMarkerTap == _handleMarkerTap) {
      _MapWebViewCache.onMarkerTap = null;
    }
    super.dispose();
  }

  /// Recentre la map sur le centre de la ville (zoom 12, ~niveau métropole).
  Future<void> _centerOnCity(String city) async {
    if (!_pageReady) return;
    final center = CityCenters.center(city);
    if (center == null) return;
    debugPrint('[ReportedEventsMap] center on city $city');
    await _controller.runJavaScript(
      'centerOnCity(${center.lat}, ${center.lng}); void 0;',
    );
  }

  /// Géolocalisation À LA DEMANDE (bouton « Me localiser ») : affiche le pin
  /// « Ma position » puis recentre la map sur l'utilisateur au zoom rapproché.
  /// N'est jamais appelée au chargement — la carte démarre cadrée sur la ville.
  Future<void> _centerOnUser() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('[Map] location service disabled');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        debugPrint('[Map] location permission denied: $permission');
        return;
      }

      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 12),
        );
      } catch (e) {
        debugPrint('[Map] getCurrentPosition failed: $e');
        final last = await Geolocator.getLastKnownPosition();
        if (last != null &&
            DateTime.now().difference(last.timestamp).inMinutes < 5) {
          pos = last;
        }
      }

      if (pos != null && _pageReady) {
        debugPrint('[Map] user pos: ${pos.latitude}, ${pos.longitude}');
        await _controller.runJavaScript(
          'showUserPin(${pos.latitude}, ${pos.longitude}); '
          'map.setView([${pos.latitude}, ${pos.longitude}], 15); void 0;',
        );
      } else {
        debugPrint('[Map] no GPS position available');
      }
    } catch (e) {
      debugPrint('[Map] _centerOnUser error: $e');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// Injecte 14 markers fictifs autour du centre de la ville courante.
  /// Utilise pour la presentation home (la map dynamique reelle est sur
  /// la page MapLive avec usePresentationMarkers=false).
  Future<void> _injectPresentationMarkersForCurrentCity() async {
    if (!_pageReady) {
      debugPrint('[PresentationMap] not ready yet');
      return;
    }
    final city = _lastCity ?? ref.read(selectedCityProvider);
    if (city == null) {
      debugPrint('[PresentationMap] no city');
      return;
    }
    final center = CityCenters.center(city);
    if (center == null) {
      debugPrint('[PresentationMap] no center for $city — fallback Toulouse');
    }
    const fallback = (lat: 43.6047, lng: 1.4442);
    final cc = center ?? fallback;
    // Mix : fakes (presentation) + reals (signalements actifs si disponibles)
    final realEvents = ref.read(reportedEventsFeedProvider).valueOrNull ?? const [];
    const categories = ['nightlife', 'food', 'culture', 'sport', 'general'];
    const titles = [
      'Bar à cocktails',
      'Resto branché',
      "Galerie d'art",
      'Cours de fitness',
      'Concert acoustique',
      'Food truck',
      'Expo photo',
      'Yoga matinal',
      'DJ set',
      'Marché bio',
      'Atelier peinture',
      'Match local',
      'Soirée latino',
      'Brunch dominical',
    ];
    final rand = Random(cc.lat.hashCode ^ cc.lng.hashCode);
    final fakes = <Map<String, dynamic>>[];
    for (var i = 0; i < 14; i++) {
      final dLat = (rand.nextDouble() - 0.5) * 0.05;
      final dLng = (rand.nextDouble() - 0.5) * 0.05;
      fakes.add({
        'id': 'fake_$i',
        'lat': cc.lat + dLat,
        'lng': cc.lng + dLng,
        'title': titles[i % titles.length],
        'category': categories[i % categories.length],
      });
    }
    // Ajoute les vrais signalements pour qu'ils apparaissent en + des fakes.
    // is_real=true pour les distinguer côté CSS si besoin futur.
    final all = <Map<String, dynamic>>[
      ...fakes,
      for (final e in realEvents)
        {
          'id': e.id,
          'lat': e.lat,
          'lng': e.lng,
          'title': e.rawTitle,
          'category': e.category,
          'is_real': true,
        },
    ];
    final json = jsonEncode(all);
    // Petit delai pour s'assurer que la couche L.layerGroup est prête côté JS.
    await Future.delayed(const Duration(milliseconds: 250));
    debugPrint(
        '[PresentationMap] injecting ${fakes.length} fake + ${realEvents.length} real markers around $city',);
    await _controller.runJavaScript('setPresentationReports($json); void 0;');
    await _injectPartners();
    await _injectFeatured();
  }

  void _handleMarkerTap(String id) {
    // Pin partenaire : « partner:<table>:<id> », ouvre la fiche du lieu.
    if (id.startsWith('partner:')) {
      _openPartner(id);
      return;
    }
    // Pin « À la une » : « featured:<id> », popup de l'event (swipe entre
    // tous les events à la une de la carte).
    if (id.startsWith('featured:')) {
      _openFeatured(id.substring('featured:'.length));
      return;
    }
    final idx = _lastEvents.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    ReportedEventsPagedSheet.open(
      context,
      events: _lastEvents,
      initialIndex: idx,
    );
  }

  Future<void> _openPartner(String key) async {
    final parts = key.split(':');
    final id = parts.length == 3 ? int.tryParse(parts[2]) : null;
    if (id == null) return;
    final commerce = await LieuDeeplinkService().fetchById(parts[1], id);
    if (!mounted) return;
    if (commerce == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.mapPartnerLoadError)),
      );
      return;
    }
    CommerceRowCard.openDetail(context, commerce,
        isRestaurant: parts[1] == 'etablissements',);
  }

  void _openFeatured(String id) {
    final idx = _featured.indexWhere((f) => f.event.id == id);
    if (idx < 0) return;
    EventFullscreenPopup.showPaged(
      context,
      events: _featured.map((f) => f.event.toEvent()).toList(),
      initialIndex: idx,
      fallbackAssetBuilder: (_) => 'assets/images/pochette_default.jpg',
      badge: context.l10n.homeBadgeFeatured,
    );
  }

  /// Pins « À la une » : seulement sur la Map Live plein écran et badge
  /// allumé. Le WebView est partagé avec la mini-carte du home : on vide
  /// donc la couche dans tous les autres cas. [focus] : à l'allumage, si
  /// aucun event n'est dans le cadre, la carte file vers le plus proche.
  Future<void> _injectFeatured({bool focus = false}) async {
    if (!_pageReady) return;
    final show = widget.fullscreen && _featuredOn;
    final list = <Map<String, Object>>[
      if (show)
        for (final f in _featured)
          {
            'key': 'featured:${f.event.id}',
            'lat': f.lat,
            'lng': f.lng,
            'title': f.event.titre,
            'when': _featuredWhen(f.event.date, f.event.heure),
            'photo': (f.event.photoUrl ?? '').startsWith('http')
                ? f.event.photoUrl!
                : '',
          },
    ];
    await _controller.runJavaScript(
        'setFeatured(${jsonEncode(list)}, ${focus && show}); void 0;',);
  }

  /// « 20/12 · 21h » à partir de la date ISO et de l'heure libre de l'event.
  static String _featuredWhen(String date, String heure) {
    final d = DateTime.tryParse(date);
    final day = d == null
        ? date
        : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
    final h = heure.trim();
    return h.isEmpty ? day : '$day · $h';
  }

  Future<void> _injectMarkers(List<ReportedEvent> events) async {
    if (!_pageReady) return;
    final js = events.map((e) {
      final emoji = (e.generated?.emoji ?? '📍').replaceAll("'", "\\'");
      final title = (e.generated?.title ?? e.rawTitle).replaceAll("'", "\\'");
      final photoCount = e.photos.length;
      final reportCount = e.reportCount;
      final category = e.category.replaceAll("'", "\\'");
      // Story faite chez un partenaire ? → pin rose foncé + nom sous la bulle.
      final partnerName = _partnerNameAt(e.lat, e.lng);
      final partnerJs = partnerName != null
          ? ",is_partner:true,partner_name:'${partnerName.replaceAll("'", "\\'")}'"
          : '';
      // Pochette du live (miniature de la vidéo ou 1re photo) : bulle ronde.
      final cover = e.coverPhoto ?? '';
      final coverJs = cover.startsWith('http') ? ',cover:${jsonEncode(cover)}' : '';
      return "{id:'${e.id}',lat:${e.lat},lng:${e.lng},emoji:'$emoji',title:'$title',photos:$photoCount,reports:$reportCount,category:'$category'$partnerJs$coverJs}";
    }).join(',');
    await _controller.runJavaScript('setReports([$js]); void 0;');
    await _injectPartners();
    await _injectFeatured();
  }

  /// Pins partenaires : vert (Premium / Gold) ou orange (Classique ou sans
  /// formule). Un partenaire qui a une story active chez lui (< 80 m) n'a
  /// pas de pin vert / orange : c'est la story, avec ses couleurs, qui le
  /// represente.
  Future<void> _injectPartners() async {
    if (!_pageReady) return;
    final list = <Map<String, Object>>[];
    for (final p in _partners) {
      final hasStory = _lastEvents.any((e) =>
          Haversine.distanceInMeters(e.lat, e.lng, p.lat, p.lng) <=
          _partnerMatchMeters,);
      if (hasStory) continue;
      list.add({
        'name': p.name,
        'lat': p.lat,
        'lng': p.lng,
        'top': p.isTopTier,
        'key': 'partner:${p.table}:${p.id}',
      });
    }
    await _controller.runJavaScript('setPartners(${jsonEncode(list)}); void 0;');
  }

  String _buildHtml() {
    return '''
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
  <link rel="stylesheet" href="https://unpkg.com/leaflet.markercluster@1.5.3/dist/MarkerCluster.css" />
  <link rel="stylesheet" href="https://unpkg.com/leaflet.markercluster@1.5.3/dist/MarkerCluster.Default.css" />
  <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
  <script src="https://unpkg.com/leaflet.markercluster@1.5.3/dist/leaflet.markercluster.js"></script>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body { height: 100%; overflow: hidden; background: #F1EEE9; }
    #map { width: 100vw; height: 100vh; background: #F1EEE9; }
    .leaflet-control-attribution {
      font-size: 8px;
      background: rgba(255, 255, 255, 0.6) !important;
      color: rgba(26, 15, 46, 0.55) !important;
    }
    .leaflet-control-attribution a { color: rgba(168, 85, 247, 0.85) !important; }

    /* Pins style "goutte SVG" 24x26 + halo radial pulsant 40px (spec neon).
       Optim 2026-05-12 :
        - halo "pulse" actif UNIQUEMENT sur les pins .real (signalements
          actifs). Sur les fakes le halo reste statique = pas de repaint
          continu de N gradients radiaux.
        - drop-shadow CSS retire (couteux non-GPU). On garde un box-shadow
          discret sur le halo lui-meme = GPU compose. */
    .neon-pin {
      position: relative;
      width: 24px; height: 26px;
      cursor: pointer;
    }
    .neon-pin .halo {
      position: absolute;
      left: -8px; top: -7px;
      width: 40px; height: 40px;
      border-radius: 50%;
      pointer-events: none;
      background: radial-gradient(
        circle,
        var(--pin-color, rgba(168,85,247,0.75)) 0%,
        transparent 70%
      );
      opacity: 0.55;
      will-change: transform, opacity;
    }
    @keyframes halopulse {
      0%   { transform: scale(0.8); opacity: 0.75; }
      70%  { transform: scale(1.15); opacity: 0; }
      100% { transform: scale(0.8); opacity: 0.75; }
    }
    .neon-pin svg {
      position: relative;
      display: block;
      z-index: 1;
    }
    /* Pin "réel" (signalement actif) : seul lui pulse + ring blanc statique */
    .neon-pin.real svg {
      filter: drop-shadow(0 0 1px #fff);
    }
    .neon-pin.real .halo {
      animation: halopulse 1.6s ease-out infinite;
      opacity: 1;
    }

    /* Live avec photo : bulle ronde (comme « À la une ») cerclée de la
       couleur de la story, onde qui pulse et pastille rouge LIVE dessous. */
    .live-pin {
      position: relative;
      width: 44px; height: 44px;
      cursor: pointer;
    }
    .live-pin .live-wave {
      position: absolute; inset: -6px;
      border-radius: 50%;
      border: 3px solid var(--live-color, #A855F7);
      animation: livewave 1.6s ease-out infinite;
      pointer-events: none;
    }
    @keyframes livewave {
      0%   { transform: scale(0.85); opacity: 0.9; }
      100% { transform: scale(1.35); opacity: 0; }
    }
    .live-pin .live-ph {
      position: absolute; inset: 0;
      border-radius: 50%;
      border: 3px solid var(--live-color, #A855F7);
      background: #1A0F2E center / cover no-repeat;
      box-shadow: 0 0 0 2px #fff, 0 3px 10px rgba(0,0,0,0.35);
    }
    .live-pin .live-tag {
      position: absolute;
      left: 50%; bottom: -8px;
      transform: translateX(-50%);
      background: #EF4444; color: #fff;
      font-size: 8.5px; font-weight: 800; letter-spacing: 0.6px;
      padding: 1px 5px 1px 4px; border-radius: 6px;
      border: 1.5px solid #fff;
      display: flex; align-items: center; gap: 3px;
      white-space: nowrap;
    }
    .live-pin .live-tag i {
      width: 5px; height: 5px; border-radius: 50%; background: #fff;
      animation: liveblink 1s steps(2, start) infinite;
    }
    @keyframes liveblink { to { visibility: hidden; } }
    .live-pin .pin-label.live-label {
      position: absolute;
      top: 52px; left: 50%;
      transform: translateX(-50%);
      white-space: nowrap;
      font-size: 10px; font-weight: 700;
      color: #fff; background: #C2185B;
      padding: 1px 6px; border-radius: 7px;
      box-shadow: 0 1px 4px rgba(0,0,0,0.35);
      pointer-events: none;
    }

    /* Story faite chez un partenaire : nom sous la bulle (pastille rose foncé) */
    .neon-pin .pin-label {
      position: absolute;
      top: 27px; left: 50%;
      transform: translateX(-50%);
      white-space: nowrap;
      font-size: 10px; font-weight: 700;
      color: #fff; background: #C2185B;
      padding: 1px 6px; border-radius: 7px;
      box-shadow: 0 1px 4px rgba(0,0,0,0.35);
      pointer-events: none;
      z-index: 2;
    }

    /* Lieu partenaire sans story : pastille ronde verte (Premium / Gold) ou
       orange (Classique), etoile blanche, nom dessous des le zoom 14. */
    .partner-pin {
      position: relative;
      width: 26px; height: 26px;
      border-radius: 50%;
      border: 2.5px solid #fff;
      box-shadow: 0 2px 6px rgba(0,0,0,0.35);
      display: flex; align-items: center; justify-content: center;
      color: #fff; font-size: 13px; line-height: 1;
    }
    .partner-pin.top { background: #16A34A; }
    .partner-pin.std { background: #F97316; }
    .partner-pin .partner-name {
      position: absolute;
      top: 27px; left: 50%;
      transform: translateX(-50%);
      white-space: nowrap;
      font-size: 10px; font-weight: 700;
      color: #1A0F2E; background: rgba(255,255,255,0.92);
      padding: 1px 6px; border-radius: 7px;
      box-shadow: 0 1px 3px rgba(0,0,0,0.25);
      pointer-events: none;
      display: none;
    }
    .partner-pin.top .partner-name { color: #15803D; }
    .partner-pin.std .partner-name { color: #C2410C; }
    #map.show-partner-names .partner-pin .partner-name { display: block; }

    /* Event « À la une » (badge de la Map Live) : vignette ronde cerclée de
       rose, étoile en coin, titre + date dessous dès le zoom 11. */
    .feat-pin {
      position: relative;
      width: 42px; height: 42px;
      border-radius: 50%;
      border: 3px solid #FF1E8E;
      background: #1A0F2E;
      box-shadow: 0 0 0 2px #fff, 0 3px 10px rgba(255,30,142,0.55);
      display: flex; align-items: center; justify-content: center;
      color: #FF1E8E; font-size: 18px; line-height: 1;
      transition: width .15s, height .15s;
    }
    /* Vignette posée sur l'étoile : si l'image ne charge pas, l'étoile reste. */
    .feat-pin .feat-img {
      position: absolute; inset: 0;
      border-radius: 50%;
      background: center / cover no-repeat;
    }
    /* Vue large (zoom < 9) : petites pastilles roses, sans vignette. */
    #map.feat-small .feat-pin { width: 18px; height: 18px; border-width: 2px; background: #FF1E8E; color: #fff; font-size: 9px; }
    #map.feat-small .feat-pin .feat-img,
    #map.feat-small .feat-pin .feat-star { display: none; }
    .feat-pin .feat-star {
      position: absolute;
      top: -6px; right: -6px;
      width: 18px; height: 18px;
      border-radius: 50%;
      background: #FF1E8E; color: #fff;
      border: 2px solid #fff;
      font-size: 10px; line-height: 14px; text-align: center;
    }
    .feat-pin .feat-label {
      position: absolute;
      top: 46px; left: 50%;
      transform: translateX(-50%);
      max-width: 150px;
      background: #1A0F2E; color: #fff;
      padding: 3px 8px 4px; border-radius: 9px;
      box-shadow: 0 2px 6px rgba(0,0,0,0.35);
      text-align: center;
      pointer-events: none;
      display: none;
    }
    .feat-pin .feat-label b {
      display: block;
      font-size: 10.5px; font-weight: 700;
      white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
    }
    .feat-pin .feat-label span {
      display: block;
      font-size: 9.5px; font-weight: 700; color: #FF7AB8;
      white-space: nowrap;
    }
    #map.show-feat-labels .feat-pin .feat-label { display: block; }

    .user-dot {
      width: 14px; height: 14px;
      background: #C77DFF;
      border: 3px solid #F5F0FF;
      border-radius: 50%;
      box-shadow:
        0 0 0 2px rgba(168,85,247,0.4),
        0 0 12px rgba(199,125,255,0.8);
    }

    /* Clusters : neon halo rose */
    .marker-cluster-small {
      background-color: rgba(244, 114, 182, 0.22);
    }
    .marker-cluster-small div {
      background-color: #F472B6;
      color: #0A0414;
      font-weight: 700;
      border: 2px solid #F5F0FF;
      box-shadow: 0 0 12px rgba(244,114,182,0.7);
    }
    .marker-cluster-medium,
    .marker-cluster-large {
      background-color: rgba(168, 85, 247, 0.22);
    }
    .marker-cluster-medium div,
    .marker-cluster-large div {
      background-color: #A855F7;
      color: #F5F0FF;
      font-weight: 700;
      font-size: 11px;
      border: 2px solid #F5F0FF;
      box-shadow: 0 0 14px rgba(168,85,247,0.85);
    }
  </style>
</head>
<body>
  <div id="map"></div>
  <script>
    // Defaut : centre France (sera ajuste par centerOnUser ou setReports)
    const map = L.map('map', {
      zoomControl: false,
      attributionControl: true,
    }).setView([46.6, 2.4], 6);

    // Tile layer claire (CartoDB Voyager) — AVEC labels (quartiers, rues,
    // villes) pour situer les événements. Pas de filter CSS ni hue-rotate :
    // tuiles natives claires qui s'alignent avec le light theme de l'app.
    L.tileLayer('https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png?key=${ApiConstants.cartoApiKey}', {
      maxZoom: 19,
      attribution: '&copy; CartoDB &copy; OSM',
      subdomains: 'abcd',
      referrerPolicy: 'origin',
    }).addTo(map);

    // Cluster group : groupe les pins proches en cercles avec compteur.
    // maxClusterRadius=40 = pins a < 40px sont groupes.
    // spiderfyOnMaxZoom=true = au max zoom, eclate les pins en spirale.
    const clusterGroup = L.markerClusterGroup({
      maxClusterRadius: 40,
      spiderfyOnMaxZoom: true,
      showCoverageOnHover: false,
      zoomToBoundsOnClick: true,
    });
    map.addLayer(clusterGroup);

    let userMarker = null;

    let centeredOnCity = false;

    // Mapping categorie -> famille visuelle. 5 familles max pour rester lisible.
    const FAMILY_BY_CATEGORY = {
      concert: 'nightlife', soiree: 'nightlife', festival: 'nightlife',
      food: 'food', marche: 'food',
      salon: 'culture', exposition: 'culture',
      sport: 'sport',
      fete: 'general',
    };

    // Layer dédié aux markers fictifs de la home (pas de clustering).
    let presentationLayer = L.layerGroup().addTo(map);

    function setPresentationReports(reports) {
      console.log('[map] setPresentationReports', reports.length);
      presentationLayer.clearLayers();
      reports.forEach(r => {
        const family = FAMILY_BY_CATEGORY[r.category] || 'general';
        const fill = FAMILY_COLOR_PRES[family] || '#A855F7';
        const realCls = r.is_real ? ' real' : '';
        const html = '<div class="neon-pin' + realCls + '" title="' + r.title + '" style="--pin-color:' + fill + '99">'
          + '<div class="halo"></div>'
          + '<svg width="24" height="26" viewBox="0 0 24 26" xmlns="http://www.w3.org/2000/svg">'
          + '<path d="M12 0 C18.6 0 24 5.4 24 12 C24 18.6 12 26 12 26 C12 26 0 18.6 0 12 C0 5.4 5.4 0 12 0 Z" fill="' + fill + '"/>'
          + '<circle cx="12" cy="10" r="3" fill="#0A0414"/>'
          + '</svg>'
          + '</div>';
        const marker = L.marker([r.lat, r.lng], {
          icon: L.divIcon({
            className: '',
            html: html,
            iconSize: [24, 26],
            iconAnchor: [12, 26],
          }),
        });
        marker.addTo(presentationLayer);
      });
    }

    const FAMILY_COLOR_PRES = {
      nightlife: '#F472B6',
      food:      '#FBBF24',
      culture:   '#C77DFF',
      sport:     '#22D3EE',
      general:   '#A855F7',
    };

    function setReports(reports) {
      clusterGroup.clearLayers();
      const FAMILY_COLOR = {
        nightlife: '#F472B6',
        food:      '#FBBF24',
        culture:   '#C77DFF',
        sport:     '#22D3EE',
        general:   '#A855F7',
      };
      reports.forEach(r => {
        const family = FAMILY_BY_CATEGORY[r.category] || 'general';
        // Story chez un partenaire → rose foncé (au lieu de la couleur famille)
        // + libellé du nom sous la bulle.
        const isPartner = !!r.is_partner;
        const PARTNER_COLOR = '#C2185B';
        const fill = isPartner ? PARTNER_COLOR : (FAMILY_COLOR[family] || '#A855F7');
        const label = (isPartner && r.partner_name)
          ? '<div class="pin-label">' + r.partner_name + '</div>' : '';
        // Live avec pochette : bulle ronde avec la photo du live, cerclée de
        // la couleur de la story, pastille LIVE et onde qui pulse.
        if (r.cover) {
          const liveHtml = '<div class="live-pin" title="' + escapeHtml(r.title) + '" style="--live-color:' + fill + '">'
            + '<div class="live-wave"></div>'
            + '<div class="live-ph" style="background-image:url(&quot;' + encodeURI(r.cover) + '&quot;)"></div>'
            + '<div class="live-tag"><i></i>LIVE</div>'
            + label.replace('pin-label', 'pin-label live-label')
            + '</div>';
          const lm = L.marker([r.lat, r.lng], {
            icon: L.divIcon({
              className: '',
              html: liveHtml,
              iconSize: [44, 44],
              iconAnchor: [22, 22],
            }),
          });
          lm.on('click', function() { FlutterReportTap.postMessage(r.id); });
          clusterGroup.addLayer(lm);
          return;
        }
        // Goutte SVG 24x26 + cœur sombre + halo radial pulsant.
        const html = '<div class="neon-pin' + (isPartner ? ' partner' : '') + '" title="' + r.title + '" style="--pin-color:' + fill + '99">'
          + '<div class="halo"></div>'
          + '<svg width="24" height="26" viewBox="0 0 24 26" xmlns="http://www.w3.org/2000/svg">'
          + '<path d="M12 0 C18.6 0 24 5.4 24 12 C24 18.6 12 26 12 26 C12 26 0 18.6 0 12 C0 5.4 5.4 0 12 0 Z" fill="' + fill + '"/>'
          + '<circle cx="12" cy="10" r="3" fill="#0A0414"/>'
          + '</svg>'
          + label
          + '</div>';
        const marker = L.marker([r.lat, r.lng], {
          icon: L.divIcon({
            className: '',
            html: html,
            iconSize: [24, 26],
            iconAnchor: [12, 26],
          }),
        });
        marker.on('click', function() {
          FlutterReportTap.postMessage(r.id);
        });
        clusterGroup.addLayer(marker);
      });
    }

    // Lieux partenaires (hors clustering : toujours visibles), sous les
    // stories.
    map.createPane('partners');
    map.getPane('partners').style.zIndex = 590;
    const partnerLayer = L.layerGroup().addTo(map);

    function escapeHtml(t) {
      return String(t).replace(/[&<>"']/g, c => ({
        '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
      })[c]);
    }

    function setPartners(partners) {
      partnerLayer.clearLayers();
      partners.forEach(p => {
        const name = escapeHtml(p.name);
        const html = '<div class="partner-pin ' + (p.top ? 'top' : 'std') + '" title="' + name + '">'
          + '&#9733;<div class="partner-name">' + name + '</div></div>';
        L.marker([p.lat, p.lng], {
          pane: 'partners',
          icon: L.divIcon({
            className: '',
            html: html,
            iconSize: [26, 26],
            iconAnchor: [13, 13],
          }),
        })
          // Tap : ouvre la fiche du partenaire cote Flutter (2026-10-21).
          .on('click', () => FlutterReportTap.postMessage(p.key))
          .addTo(partnerLayer);
      });
    }

    // Noms des partenaires affiches seulement de pres (sinon illisible).
    function majNomsPartenaires() {
      document.getElementById('map')
        .classList.toggle('show-partner-names', map.getZoom() >= 14);
    }
    map.on('zoomend', majNomsPartenaires);
    majNomsPartenaires();

    // Events « À la une » (badge de la Map Live), au-dessus des stories.
    map.createPane('featured');
    map.getPane('featured').style.zIndex = 640;
    const featuredLayer = L.layerGroup().addTo(map);

    function setFeatured(events, focus) {
      featuredLayer.clearLayers();
      events.forEach(e => {
        const photo = e.photo
          ? '<div class="feat-img" style="background-image:url(&quot;' + encodeURI(e.photo) + '&quot;)"></div>'
          : '';
        const html = '<div class="feat-pin">&#9733;' + photo
          + '<div class="feat-star">&#9733;</div>'
          + '<div class="feat-label"><b>' + escapeHtml(e.title) + '</b><span>'
          + escapeHtml(e.when) + '</span></div></div>';
        L.marker([e.lat, e.lng], {
          pane: 'featured',
          icon: L.divIcon({
            className: '',
            html: html,
            iconSize: [42, 42],
            iconAnchor: [21, 21],
          }),
        })
          .on('click', () => FlutterReportTap.postMessage(e.key))
          .addTo(featuredLayer);
      });
      if (!focus || !events.length) return;
      // Aucun event dans le cadre : on file vers le plus proche du centre.
      const b = map.getBounds();
      if (events.some(e => b.contains([e.lat, e.lng]))) return;
      const c = map.getCenter();
      let best = events[0], bestD = Infinity;
      events.forEach(e => {
        const d = c.distanceTo([e.lat, e.lng]);
        if (d < bestD) { bestD = d; best = e; }
      });
      map.flyTo([best.lat, best.lng], 11, {duration: 1.2});
    }

    function majLabelsUne() {
      const el = document.getElementById('map');
      el.classList.toggle('show-feat-labels', map.getZoom() >= 11);
      el.classList.toggle('feat-small', map.getZoom() < 9);
    }
    map.on('zoomend', majLabelsUne);
    majLabelsUne();

    /// Recentre la map sur le centre d'une ville.
    /// Appelle au load et a chaque changement de ville selectionnee.
    function centerOnCity(lat, lng) {
      centeredOnCity = true;
      // Zoom 12 = ~niveau metropole, ideal pour voir Toulouse + banlieue
      map.setView([lat, lng], 12);
    }

    /// Affiche le pin "Ma position" sans recentrer la map.
    function showUserPin(lat, lng) {
      if (userMarker) {
        userMarker.setLatLng([lat, lng]);
      } else {
        userMarker = L.marker([lat, lng], {
          icon: L.divIcon({
            className: '',
            html: '<div class="user-dot"></div>',
            iconSize: [14, 14],
            iconAnchor: [7, 7],
          }),
          zIndexOffset: 1000,
        }).addTo(map);
      }
      // Si la map n'a pas encore ete recentree par une ville (cas edge),
      // on centre sur le user
      if (!centeredOnCity) {
        map.setView([lat, lng], 12);
      }
    }
  </script>
</body>
</html>
''';
  }

  Future<void> _loadHtml() async {
    await _controller.loadHtmlString(_buildHtml());
  }

  @override
  Widget build(BuildContext context) {
    final city = ref.watch(selectedCityProvider);

    // Recentre la map a chaque changement de ville
    if (_lastCity != city) {
      _lastCity = city;
      if (_pageReady) {
        _centerOnCity(city);
        if (widget.usePresentationMarkers) {
          _injectPresentationMarkersForCurrentCity();
        }
      }
    }

    // Lieux partenaires : dès qu'ils sont chargés (ou changent), on ré-injecte
    // pour colorer en rose foncé + libeller les pins des stories chez eux.
    ref.watch(partnerLocationsProvider).whenData((partners) {
      if (partners.length != _partners.length) {
        _partners = partners;
        if (_pageReady) {
          if (widget.usePresentationMarkers) {
            _injectPartners();
          } else {
            _injectMarkers(_lastEvents);
          }
        }
      }
    });

    // Badge « À la une » (Map Live) : charge les events à l'allumage
    // seulement, puis les pose ou les retire.
    final featuredOn = widget.fullscreen && ref.watch(mapFeaturedVisibleProvider);
    if (featuredOn) {
      ref.watch(featuredMapEventsProvider).whenData((list) {
        if (!listEquals(
          _featured.map((f) => f.event.id).toList(),
          list.map((f) => f.event.id).toList(),
        )) {
          _featured = list;
          if (_featuredOn) {
            _injectFeatured(focus: _focusFeaturedPending);
            _focusFeaturedPending = false;
          }
        }
      });
    }
    if (featuredOn != _featuredOn) {
      final byUser = _featuredInitDone;
      _featuredOn = featuredOn;
      // Liste pas encore chargée : on filera vers un event à son arrivée.
      _focusFeaturedPending = byUser && featuredOn && _featured.isEmpty;
      _injectFeatured(focus: byUser && featuredOn);
    }
    _featuredInitDone = true;

    // Abonnement realtime : actif aussi en mode présentation pour que les
    // vrais signalements apparaissent dynamiquement par-dessus les fakes.
    ref.watch(reportedEventsRealtimeProvider);
    final eventsAsync = ref.watch(reportedEventsFeedProvider);
    eventsAsync.whenData((events) {
      if (!listEquals(
        _lastEvents.map((e) => e.id).toList(),
        events.map((e) => e.id).toList(),
      )) {
        _lastEvents = events;
        if (widget.usePresentationMarkers) {
          _injectPresentationMarkersForCurrentCity();
        } else {
          _injectMarkers(events);
        }
      }
    });

    // Plein ecran (MapLive) : carte bord a bord, sans cadre ni arrondi.
    final radius = widget.fullscreen ? 0.0 : 22.0;
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: const Color(0xFFF1EEE9),
        borderRadius: BorderRadius.circular(radius),
        border: widget.fullscreen
            ? null
            : Border.all(
                color: const Color(0x33A855F7),
                width: 1,
              ),
        boxShadow: widget.fullscreen
            ? null
            : const [
                BoxShadow(
                  color: Color(0x22A855F7),
                  blurRadius: 12,
                  spreadRadius: -4,
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            WebViewWidget(
              controller: _controller,
              gestureRecognizers: {
                Factory<OneSequenceGestureRecognizer>(
                  () => EagerGestureRecognizer(),
                ),
              },
            ),
            if (_isLoading)
              const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFC77DFF),
                  ),
                ),
              ),
            // Bouton « Me localiser » (géoloc à la demande) : MapLive seulement.
            if (widget.fullscreen)
              Positioned(
                right: 12,
                bottom: widget.locateBottom,
                child: Material(
                  color: Colors.white,
                  elevation: 4,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _locating ? null : _centerOnUser,
                    child: SizedBox(
                      width: 46,
                      height: 46,
                      child: _locating
                          ? const Padding(
                              padding: EdgeInsets.all(13),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFC77DFF),
                              ),
                            )
                          : const Icon(Icons.my_location,
                              color: Color(0xFF7B2D8E), size: 24),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
