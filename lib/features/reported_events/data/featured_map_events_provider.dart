import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pulz_app/core/constants/api_constants.dart';
import 'package:pulz_app/core/network/dio_client.dart';
import 'package:pulz_app/core/network/supabase_interceptor.dart';
import 'package:pulz_app/features/day/domain/models/user_event.dart';

/// Event « À la une » posé sur la Map Live : l'event et sa position.
class FeaturedMapEvent {
  final UserEvent event;
  final double lat;
  final double lng;
  const FeaturedMapEvent(this.event, this.lat, this.lng);
}

/// Badge « À la une » de la Map Live : affiche ou masque les pins.
/// Éteint à l'ouverture, la carte reste centrée sur les stories.
final mapFeaturedVisibleProvider = StateProvider<bool>((_) => false);

String _today() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}

/// Tous les events « À la une » (priorité P1) à venir et géolocalisés, partout
/// (pas de filtre ville ni de rayon : la carte se déplace). Mêmes règles que
/// la RPC `boosted_events_near` : date >= aujourd'hui, boost non expiré,
/// position calculée en base (`user_events.latitude/longitude`).
/// Les pins admin vers `scraped_events` n'ont pas de position : absents.
final featuredMapEventsProvider =
    FutureProvider<List<FeaturedMapEvent>>((ref) async {
  try {
    final dio = DioClient.withBaseUrl(ApiConstants.supabaseRestUrl)
      ..interceptors.add(SupabaseInterceptor());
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
});
