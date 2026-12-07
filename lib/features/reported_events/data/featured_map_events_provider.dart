import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pulz_app/core/constants/api_constants.dart';
import 'package:pulz_app/core/network/dio_client.dart';
import 'package:pulz_app/core/network/supabase_interceptor.dart';
import 'package:pulz_app/features/day/domain/models/user_event.dart';
import 'package:pulz_app/features/reported_events/data/city_centers.dart';

/// Event « À la une » posé sur la Map Live : l'event et sa position.
class FeaturedMapEvent {
  final UserEvent event;
  final double lat;
  final double lng;
  const FeaturedMapEvent(this.event, this.lat, this.lng);
}

/// Badge « À la une » de la Map Live : affiche ou masque les pins.
/// Allumé par défaut : les events à la une sont visibles dès l'ouverture.
final mapFeaturedVisibleProvider = StateProvider<bool>((_) => true);

String _today() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}

/// Tous les events « À la une » (priorité P1) à venir et géolocalisés, partout
/// (pas de filtre ville ni de rayon : la carte se déplace). Mêmes règles que
/// la RPC `boosted_events_near` : date >= aujourd'hui, boost non expiré,
/// position calculée en base (`user_events.latitude/longitude`).
/// S'y ajoutent les events épinglés « À la une » depuis l'admin
/// (`admin_pins`, voir [_fetchAdminPinned]).
final featuredMapEventsProvider =
    FutureProvider<List<FeaturedMapEvent>>((ref) async {
  final dio = DioClient.withBaseUrl(ApiConstants.supabaseRestUrl)
    ..interceptors.add(SupabaseInterceptor());
  final results = await Future.wait([
    _fetchP1(dio),
    _fetchAdminPinned(dio),
  ]);
  // Épinglés d'abord (comme le carrousel), sans doublon.
  final seen = <String>{};
  return [
    for (final list in results.reversed)
      for (final f in list)
        if (seen.add(f.event.id)) f,
  ];
});

Future<List<FeaturedMapEvent>> _fetchP1(Dio dio) async {
  try {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final res = await dio.get<dynamic>('user_events', queryParameters: {
      'select': '*',
      'priority': 'eq.P1',
      'date': 'gte.${_today()}',
      'latitude': 'not.is.null',
      'longitude': 'not.is.null',
      'or': '(boost_until.is.null,boost_until.gte.$nowIso)',
      'order': 'date.asc',
      'limit': '500',
    },);
    final data = res.data;
    if (data is! List) return const [];
    final out = <FeaturedMapEvent>[];
    for (final row in data) {
      if (row is! Map<String, dynamic>) continue;
      final lat = (row['latitude'] as num?)?.toDouble();
      final lng = (row['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null || (lat == 0 && lng == 0)) continue;
      try {
        out.add(FeaturedMapEvent(UserEvent.fromSupabaseJson(row), lat, lng));
      } catch (e) {
        debugPrint('[FeaturedMap] ligne ignorée : $e');
      }
    }
    return out;
  } catch (e) {
    debugPrint('[FeaturedMap] chargement impossible : $e');
    return const [];
  }
}

/// Events épinglés « À la une » depuis l'admin (`admin_pins`,
/// pin_type = featured, encore actifs), toutes villes. Un pin vers
/// `user_events` garde la position calculée en base ; un pin vers
/// `scraped_events` (sans coordonnées) est placé par géocodage de son
/// adresse + code postal (Géoplateforme IGN), sinon au centre de sa ville.
Future<List<FeaturedMapEvent>> _fetchAdminPinned(Dio dio) async {
  try {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final res = await dio.get<dynamic>('admin_pins', queryParameters: {
      'select': 'event_source,event_identifiant,display_city',
      'pin_type': 'eq.featured',
      'pinned_until': 'gte.$nowIso',
    },);
    final pins = res.data;
    if (pins is! List || pins.isEmpty) return const [];
    final out = await Future.wait(pins.whereType<Map<String, dynamic>>().map(
      (p) async {
        final id = p['event_identifiant'] as String? ?? '';
        if (id.isEmpty) return null;
        final city = p['display_city'] as String? ?? '';
        // La source enregistrée n'est qu'un indice (pins historiques mal
        // typés) : on essaie les deux tables, comme le carrousel.
        if (p['event_source'] == 'user_events') {
          return await _pinnedUserEvent(dio, id) ??
              await _pinnedScraped(dio, id, city);
        }
        return await _pinnedScraped(dio, id, city) ??
            await _pinnedUserEvent(dio, id);
      },
    ),);
    return [for (final f in out) if (f != null) f];
  } catch (e) {
    debugPrint('[FeaturedMap] pins admin impossibles : $e');
    return const [];
  }
}

Future<FeaturedMapEvent?> _pinnedUserEvent(Dio dio, String id) async {
  try {
    final res = await dio.get<dynamic>('user_events', queryParameters: {
      'select': '*',
      'id': 'eq.$id',
      'limit': '1',
    },);
    final data = res.data;
    if (data is! List || data.isEmpty) return null;
    final row = data.first as Map<String, dynamic>;
    final lat = (row['latitude'] as num?)?.toDouble();
    final lng = (row['longitude'] as num?)?.toDouble();
    final e = UserEvent.fromSupabaseJson(row);
    if (lat != null && lng != null && !(lat == 0 && lng == 0)) {
      return FeaturedMapEvent(e, lat, lng);
    }
    final c = CityCenters.center(e.ville);
    return c == null ? null : FeaturedMapEvent(e, c.lat, c.lng);
  } catch (_) {
    return null;
  }
}

Future<FeaturedMapEvent?> _pinnedScraped(
  Dio dio,
  String id,
  String displayCity,
) async {
  try {
    final res = await dio.get<dynamic>('scraped_events', queryParameters: {
      'select':
          'identifiant,nom_de_la_manifestation,date_debut,date_fin,horaires,lieu_nom,lieu_adresse_2,code_postal,commune,photo_url,video_url,descriptif_court,descriptif_long,reservation_site_internet,rubrique',
      'identifiant': 'eq.$id',
      'limit': '1',
    },);
    final data = res.data;
    if (data is! List || data.isEmpty) return null;
    final r = data.first as Map<String, dynamic>;
    // Terminé : plus rien à montrer sur la carte.
    final fin = (r['date_fin'] as String?) ?? (r['date_debut'] as String?) ?? '';
    if (fin.isNotEmpty && fin.compareTo(_today()) < 0) return null;
    final rubrique = r['rubrique'] as String? ?? 'day';
    final photo = r['photo_url'] as String?;
    final commune = (r['commune'] as String?)?.trim() ?? '';
    final event = UserEvent(
      id: r['identifiant'] as String,
      titre: r['nom_de_la_manifestation'] as String? ?? '',
      description: r['descriptif_court'] as String? ?? '',
      descriptionCourte: r['descriptif_court'] as String? ?? '',
      descriptionLongue: r['descriptif_long'] as String? ?? '',
      categorie: rubrique.toUpperCase(),
      rubrique: rubrique,
      // Event sur plusieurs jours (cours hebdo) : on affiche aujourd'hui.
      date: _laterOf(r['date_debut'] as String? ?? '', _today()),
      heure: r['horaires'] as String? ?? '',
      lieuNom: r['lieu_nom'] as String? ?? '',
      lieuAdresse: r['lieu_adresse_2'] as String? ?? '',
      ville: commune.isNotEmpty ? commune : displayCity,
      photoUrl: photo != null && photo.isNotEmpty ? photo : null,
      videoUrl: r['video_url'] as String? ?? '',
      lienBilletterie: r['reservation_site_internet'] as String? ?? '',
      createdAt: DateTime.now(),
      dateFin: r['date_fin'] as String? ?? '',
      priority: 'ADMIN',
    );
    // Adresse française : géocodage précis (Géoplateforme IGN).
    final adresse = (r['lieu_adresse_2'] as String?)?.trim() ?? '';
    final pos = await _geocode(adresse, event.ville);
    if (pos != null) return FeaturedMapEvent(event, pos.lat, pos.lng);
    final c = CityCenters.center(event.ville) ?? CityCenters.center(displayCity);
    return c == null ? null : FeaturedMapEvent(event, c.lat, c.lng);
  } catch (e) {
    debugPrint('[FeaturedMap] pin $id ignoré : $e');
    return null;
  }
}

final _ign = Dio(BaseOptions(
  baseUrl: 'https://data.geopf.fr/geocodage/',
  connectTimeout: const Duration(seconds: 4),
  receiveTimeout: const Duration(seconds: 4),
),);

/// « 18 Chemin de la Loge » + « Toulouse » : position du numéro de rue.
/// Recherche par adresse + commune, sans filtre de code postal (celui des
/// events récupérés est parfois faux : 31100 au lieu de 31400 pour le
/// Casino Barrière, ce qui envoyait sur une autre rue). Résultat gardé
/// seulement si la commune trouvée est la bonne et le score correct.
Future<({double lat, double lng})?> _geocode(String adresse, String ville) async {
  if (adresse.length < 3 || ville.isEmpty) return null;
  try {
    final r = await _ign.get<Map<String, dynamic>>('search', queryParameters: {
      'q': '$adresse $ville',
      'limit': '1',
    },);
    final features = r.data?['features'] as List?;
    if (features == null || features.isEmpty) return null;
    final f = features.first as Map<String, dynamic>;
    final props = f['properties'] as Map<String, dynamic>;
    final score = (props['score'] as num?)?.toDouble() ?? 0;
    final city = _fold(props['city'] as String? ?? '');
    if (score < 0.6 || city != _fold(ville)) return null;
    final coords = (f['geometry'] as Map<String, dynamic>)['coordinates'] as List;
    return (lat: (coords[1] as num).toDouble(), lng: (coords[0] as num).toDouble());
  } catch (_) {
    return null;
  }
}

String _fold(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll(RegExp('[àâä]'), 'a')
    .replaceAll(RegExp('[îï]'), 'i')
    .replaceAll(RegExp('[ôö]'), 'o')
    .replaceAll(RegExp('[ùûü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll(RegExp('[^a-z]'), '');

String _laterOf(String a, String b) => a.compareTo(b) >= 0 ? a : b;
