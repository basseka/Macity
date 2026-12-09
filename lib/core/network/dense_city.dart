import 'package:dio/dio.dart';
import 'package:pulz_app/core/utils/haversine.dart';
import 'package:pulz_app/features/city/data/city_coordinates.dart';

/// Villes trop fournies pour être chargées en entier : PostgREST coupe les
/// réponses à 1 000 lignes, et Paris compte plusieurs milliers de lieux.
/// Les listes de lieux y sont limitées à un rayon autour de la zone courante
/// (position GPS, sinon centre de la ville choisie).
class DenseCity {
  DenseCity._();

  static const _cities = {'paris', 'lyon', 'bordeaux', 'marseille', 'nice'};

  /// Rayon (km) par table : la Food est la plus dense.
  static const _radiusKm = {
    'etablissements': 1.5,
    'venues': 2.5,
    'family_venues': 3.0,
    'sport_venues': 2.5,
  };

  static final _villeRe = RegExp(r'^(?:ilike|eq)\.([^*]+)\*?$');

  /// Food : rayon propre à chaque ville, mesuré le 2026-12-09 pour rester
  /// sous 1 000 restos autour du centre depuis l'import OSM France (Toulouse
  /// en compte 1 600, Paris 12 000). Les autres villes sont chargées en entier.
  static const _foodRadiusKm = {
    'paris': 0.8,
    'lyon': 1.1,
    'marseille': 1.1,
    'nice': 1.5,
    'bordeaux': 1.5,
    'toulouse': 2.5,
    'montpellier': 2.5,
    'lille': 2.5,
    'strasbourg': 3.0,
  };

  static bool isDense(String ville) {
    final v = ville.toLowerCase();
    return _cities.contains(v) || _foodRadiusKm.containsKey(v);
  }

  static double? _radiusFor(String table, String ville, Object? rubrique) {
    final v = ville.toLowerCase();
    if (table == 'etablissements' && rubrique == 'eq.food') {
      final food = _foodRadiusKm[v];
      if (food != null) return food;
    }
    return _cities.contains(v) ? _radiusKm[table] : null;
  }

  /// Ajoute le filtre de rayon aux requêtes de liste (ou de compte) d'une
  /// ville dense. Les recherches par nom (`or`), les requêtes déjà bornées
  /// (`and`) et les fiches par id ne sont pas touchées.
  static void apply(RequestOptions o) {
    if (o.method != 'GET') return;
    final segs = Uri.parse(o.path).pathSegments;
    if (segs.isEmpty) return;
    if (!_radiusKm.containsKey(segs.last)) return;
    final qp = o.queryParameters;
    final ville = qp['ville'];
    if (ville is! String) return;
    if (qp.containsKey('and') || qp.containsKey('or') || qp.containsKey('id')) {
      return;
    }
    final m = _villeRe.firstMatch(ville);
    if (m == null) return;
    final radius = _radiusFor(segs.last, m.group(1)!, qp['rubrique']);
    if (radius == null) return;
    final c = CityCoordinates.maybeOf(m.group(1)!);
    if (c == null) return;
    o.queryParameters = {
      ...qp,
      'and': Haversine.bboxFilter(c.lat, c.lng, radius),
    };
  }
}
