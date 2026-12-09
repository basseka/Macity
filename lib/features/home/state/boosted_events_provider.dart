import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pulz_app/core/constants/api_constants.dart';
import 'package:pulz_app/core/network/dio_client.dart';
import 'package:pulz_app/core/network/supabase_interceptor.dart';
import 'package:pulz_app/features/city/domain/city_aliases.dart';
import 'package:pulz_app/features/city/state/city_provider.dart';
import 'package:pulz_app/features/city/state/search_area_provider.dart';
import 'package:pulz_app/features/day/domain/models/user_event.dart';

String _today() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}

Future<int> _getConfigInt(String key, int defaultValue) async {
  try {
    final dio = DioClient.withBaseUrl(ApiConstants.supabaseRestUrl);
    dio.interceptors.add(SupabaseInterceptor());
    final response = await dio.get('app_config', queryParameters: {
      'select': 'value',
      'key': 'eq.$key',
      'limit': '1',
    });
    final data = response.data as List;
    if (data.isNotEmpty) {
      return int.tryParse(data.first['value'] as String) ?? defaultValue;
    }
  } catch (_) {}
  return defaultValue;
}

Future<List<UserEvent>> _fetchByPriority(String city, String priority, int limit) async {
  try {
    final dio = DioClient.withBaseUrl(ApiConstants.supabaseRestUrl);
    dio.interceptors.add(SupabaseInterceptor());

    // Filtre par metropole entiere (events Blagnac visibles depuis Toulouse).
    // Si la ville n'est pas dans la map d'aliases, retombe sur la ville seule.
    final aliases = cityAliasesFor(city);
    final orClause = aliases.map((c) => 'ville.ilike.$c').join(',');

    // Desambiguisation Saint-Denis 93 vs 974 (et autres homonymes futurs) :
    // si le dept canonique de la ville est connu, on filtre ville+dept en
    // tolerant les events legacy sans dept renseigne (`dept.is.null`).
    final dept = deptForCity(city);
    // Les boosts particuliers ont une fenetre `boost_until` : on exclut ceux
    // expires. Les events pro/legacy ont boost_until=null → toujours visibles.
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final boostClause = 'or(boost_until.is.null,boost_until.gte.$nowIso)';
    final params = <String, dynamic>{
      'select': '*',
      'priority': 'eq.$priority',
      'date': 'gte.${_today()}',
      'order': 'date.asc',
      // limit <= 0 = illimite (convention partagee avec app_config) : on
      // n'envoie alors aucun `limit`, PostgREST renvoie tout.
      if (limit > 0) 'limit': '$limit',
    };
    if (dept != null) {
      params['and'] = '(or($orClause),or(dept.eq.$dept,dept.is.null),$boostClause)';
    } else {
      params['and'] = '(or($orClause),$boostClause)';
    }

    final response = await dio.get('user_events', queryParameters: params);

    final data = response.data as List;
    return data.map((e) => UserEvent.fromSupabaseJson(e as Map<String, dynamic>)).toList();
  } catch (e) {
    debugPrint('[BoostedEvents] error fetching $priority: $e');
    return [];
  }
}

/// Events boostés à moins de [radiusKm] du point (RPC `boosted_events_near`,
/// positions calculées en base depuis l'adresse ou la ville de l'event).
/// Liste vide si la RPC n'existe pas encore ou échoue : le filtre par ville
/// prend alors le relais seul.
Future<List<UserEvent>> _fetchNear(
  double lat,
  double lng,
  int radiusKm,
  String priority,
  int limit,
) async {
  try {
    final dio = DioClient.withBaseUrl(ApiConstants.supabaseRestUrl);
    dio.interceptors.add(SupabaseInterceptor());
    final response = await dio.post('rpc/boosted_events_near', data: {
      'p_lat': lat,
      'p_lng': lng,
      'p_radius_km': radiusKm,
      'p_priority': priority,
      'p_today': _today(),
      'p_limit': limit,
    },);
    final data = response.data as List;
    return data
        .map((e) => UserEvent.fromSupabaseJson(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    debugPrint('[BoostedEvents] near $priority failed: $e');
    return [];
  }
}

/// Centre des recherches par distance : position GPS ou commune choisie,
/// arrondie à ~5 km pour ne pas recharger les carrousels à chaque pas.
final _boostCenterProvider = Provider<({double lat, double lng})?>((ref) {
  final area = ref.watch(searchAreaProvider);
  if (area == null) return null;
  double r(double v) => (v * 20).roundToDouble() / 20;
  return (lat: r(area.lat), lng: r(area.lng));
});

/// Rayon (km) des carrousels À la une / Top, `app_config.boosted_radius_km`.
/// 80 km si la clé manque ; 0 désactive la recherche par distance.
final _boostRadiusProvider = FutureProvider<int>(
  (ref) => _getConfigInt('boosted_radius_km', 80),
);

/// Events d'une priorité : ceux de la ville (et de sa métropole) + ceux à
/// moins de `app_config.boosted_radius_km` (80 km par défaut) de
/// l'utilisateur, sans doublon, triés par date.
Future<List<UserEvent>> _fetchBoosted(
  Ref ref,
  String city,
  String priority,
  int max,
) async {
  final center = ref.watch(_boostCenterProvider);
  final radius = await ref.watch(_boostRadiusProvider.future);
  final results = await Future.wait([
    _fetchByPriority(city, priority, 0),
    if (center != null && radius > 0)
      _fetchNear(center.lat, center.lng, radius, priority, 0),
  ]);
  final seen = <String>{};
  final merged = [
    for (final list in results)
      for (final e in list)
        if (seen.add(e.id)) e,
  ]..sort((a, b) => a.date.compareTo(b.date));
  return max > 0 && merged.length > max ? merged.sublist(0, max) : merged;
}

// ── Admin-pinned events merge ─────────────────────────────────────────
//
// Les pins admin (table admin_pins) peuvent referencer :
// - user_events (id) → on recupere la row telle quelle
// - scraped_events (identifiant) → on convertit en UserEvent synthetique
// Les pins s'ajoutent AU DESSUS des events P1/P2 (dedup par id) sans
// consommer le quota boosted_p1_max / boosted_p2_max.

Future<UserEvent?> _fetchUserEventById(String id) async {
  try {
    final dio = DioClient.withBaseUrl(ApiConstants.supabaseRestUrl);
    dio.interceptors.add(SupabaseInterceptor());
    final response = await dio.get('user_events', queryParameters: {
      'select': '*',
      'id': 'eq.$id',
      'limit': '1',
    });
    final data = response.data as List;
    if (data.isEmpty) return null;
    return UserEvent.fromSupabaseJson(data.first as Map<String, dynamic>);
  } catch (e) {
    debugPrint('[BoostedEvents] fetchUserEvent $id failed: $e');
    return null;
  }
}

/// Convertit une row `scraped_events` en `UserEvent` synthetique pour
/// l'affichage uniforme dans les carousels P1/P2.
UserEvent _scrapedRowToUserEvent(Map<String, dynamic> r) {
  final rubrique = r['rubrique'] as String? ?? 'day';
  final photoUrl = r['photo_url'] as String?;
  return UserEvent(
    id: r['identifiant'] as String,
    titre: r['nom_de_la_manifestation'] as String? ?? '',
    description: r['descriptif_court'] as String? ?? '',
    descriptionCourte: r['descriptif_court'] as String? ?? '',
    descriptionLongue: r['descriptif_long'] as String? ?? '',
    categorie: rubrique.toUpperCase(),
    rubrique: rubrique,
    date: r['date_debut'] as String? ?? '',
    heure: r['horaires'] as String? ?? '',
    lieuNom: r['lieu_nom'] as String? ?? '',
    lieuAdresse: r['lieu_adresse_2'] as String? ?? '',
    ville: r['commune'] as String? ?? '',
    photoUrl: photoUrl != null && photoUrl.isNotEmpty ? photoUrl : null,
    videoUrl: r['video_url'] as String? ?? '',
    lienBilletterie: r['reservation_site_internet'] as String? ?? '',
    createdAt: DateTime.now(),
    dateFin: r['date_fin'] as String? ?? '',
    priority: 'ADMIN', // marqueur pour distinguer les pins admin
  );
}

Future<UserEvent?> _fetchScrapedAsUserEvent(String identifiant) async {
  try {
    final dio = DioClient.withBaseUrl(ApiConstants.supabaseRestUrl);
    dio.interceptors.add(SupabaseInterceptor());
    final response = await dio.get('scraped_events', queryParameters: {
      'select':
          'identifiant,nom_de_la_manifestation,date_debut,date_fin,horaires,lieu_nom,lieu_adresse_2,commune,photo_url,video_url,descriptif_court,descriptif_long,reservation_site_internet,source,rubrique',
      'identifiant': 'eq.$identifiant',
      'limit': '1',
    });
    final data = response.data as List;
    if (data.isEmpty) return null;
    return _scrapedRowToUserEvent(data.first as Map<String, dynamic>);
  } catch (e) {
    debugPrint('[BoostedEvents] fetchScraped $identifiant failed: $e');
    return null;
  }
}

Future<List<UserEvent>> _fetchAdminPinnedEvents(String pinType, String city) async {
  try {
    final dio = DioClient.withBaseUrl(ApiConstants.supabaseRestUrl);
    dio.interceptors.add(SupabaseInterceptor());
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final response = await dio.get('admin_pins', queryParameters: {
      'select': 'event_source,event_identifiant,display_city',
      'pin_type': 'eq.$pinType',
      'pinned_until': 'gte.$nowIso',
      'order': 'created_at.desc',
    });
    final pins = response.data as List;
    if (pins.isEmpty) return const [];
    // Pre-filtre par display_city quand il est renseigne (override admin) :
    // le pin n'est visible que pour les users connectes a cette ville,
    // independamment de la ville reelle de l'event. Pour les anciens pins
    // sans display_city, on retombe sur le filtre `e.ville` plus bas.
    // display_city = strict equality (override admin intentionnel,
    // pas elargi a la metropole).
    final cityLc = city.toLowerCase();
    final aliasesLc = cityAliasesLcFor(city);
    final filteredPins = pins.where((p) {
      final m = p as Map<String, dynamic>;
      final dc = m['display_city'] as String?;
      if (dc == null || dc.isEmpty) return true;
      return dc.toLowerCase() == cityLc;
    }).toList();
    if (filteredPins.isEmpty) return const [];
    // Le `event_source` enregistre est utilise comme HINT (ordre de lookup),
    // pas comme verite absolue : le feed peut historiquement avoir insere des
    // pins avec le mauvais source (cf bug feed_screen.dart hardcode
    // `scrapedEvents` pour tous les pins). Si la 1ere table est miss, on
    // retombe sur l'autre — ca rattrape les rows orphelines deja en DB.
    final futures = filteredPins.map<Future<(UserEvent?, String?)>>((p) async {
      final m = p as Map<String, dynamic>;
      final src = m['event_source'] as String;
      final id = m['event_identifiant'] as String;
      final dc = m['display_city'] as String?;
      final UserEvent? evt;
      if (src == 'user_events') {
        evt = await _fetchUserEventById(id) ?? await _fetchScrapedAsUserEvent(id);
      } else {
        evt = await _fetchScrapedAsUserEvent(id) ?? await _fetchUserEventById(id);
      }
      return (evt, dc);
    });
    final results = await Future.wait(futures);
    // Pour les pins avec display_city : deja pre-filtres ci-dessus, on garde.
    // Pour les pins sans display_city (legacy) : filtre par metropole entiere
    // via les aliases (events Blagnac visibles depuis Toulouse).
    return results
        .where((r) => r.$1 != null)
        .where((r) {
          final hasOverride = r.$2 != null && r.$2!.isNotEmpty;
          if (hasOverride) return true;
          final ville = r.$1!.ville;
          if (ville.isEmpty) return true;
          return aliasesLc.contains(ville.toLowerCase());
        })
        .map((r) => r.$1!)
        .toList();
  } catch (e) {
    debugPrint('[BoostedEvents] fetchAdminPinned $pinType failed: $e');
    return const [];
  }
}

/// Plafond d'affichage d'une priorite, lu dans `app_config`. **0 = illimite.**
///
/// Relu en base et non code en dur : les deux valeurs avaient divergé (base 10
/// / client 6 pour P2), donc des pros payaient un « Au top » que l'app
/// n'affichait pas. Une seule source de verite, et les plafonds redeviennent
/// modifiables depuis l'admin sans release.
///
/// Pas `autoDispose` : un `FutureProvider.family` garde son resultat pour la
/// session, donc la requete part une seule fois par cle et non a chaque
/// ouverture du home — c'est ce cout (~300ms) qui avait motive le passage en
/// dur a l'origine.
final boostCapProvider = FutureProvider.family<int, String>((ref, key) async {
  // Defaut 0 : en cas de reseau coupe ou de cle absente, mieux vaut tout
  // afficher que masquer des emplacements payes.
  return _getConfigInt(key, 0);
});

/// Ordre des carrousels : events payés (boost acheté) d'abord, puis pins
/// admin, puis les mises en avant automatiques (`autofeat_*`). Un client
/// qui a payé « À la une » ne doit pas passer derrière 15 pins gratuits.
List<UserEvent> _paidFirst(List<UserEvent> boosted, List<UserEvent> pinned) {
  final pinnedIds = pinned.map((e) => e.id).toSet();
  final rest = boosted.where((e) => !pinnedIds.contains(e.id));
  final paid = [for (final e in rest) if (!e.id.startsWith('autofeat_')) e];
  final auto = [for (final e in rest) if (e.id.startsWith('autofeat_')) e];
  return [...paid, ...pinned, ...auto];
}

/// Events boostés P1 "A la une" + pins admin (featured).
/// Ordre : P1 payés, puis pins admin, puis P1 automatiques (`_paidFirst`).
final boostedEventsProvider = FutureProvider<List<UserEvent>>((ref) async {
  final city = ref.watch(selectedCityProvider);
  final max = await ref.watch(boostCapProvider('boosted_p1_max').future);
  final results = await Future.wait([
    _fetchBoosted(ref, city, 'P1', max),
    _fetchAdminPinnedEvents('featured', city),
  ]);
  return _paidFirst(results[0], results[1]);
});

/// Events boostés P2 "Au top" + pins admin (top).
final boostedP2EventsProvider = FutureProvider<List<UserEvent>>((ref) async {
  final city = ref.watch(selectedCityProvider);
  final max = await ref.watch(boostCapProvider('boosted_p2_max').future);
  final results = await Future.wait([
    _fetchBoosted(ref, city, 'P2', max),
    _fetchAdminPinnedEvents('top', city),
  ]);
  return _paidFirst(results[0], results[1]);
});
