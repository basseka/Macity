import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pulz_app/core/constants/api_constants.dart';
import 'package:pulz_app/core/data/scraped_events_supabase_service.dart';
import 'package:pulz_app/core/services/activity_service.dart';
import 'package:pulz_app/core/network/dio_client.dart';
import 'package:pulz_app/core/network/supabase_interceptor.dart';
import 'package:pulz_app/features/day/data/user_event_supabase_service.dart';
import 'package:pulz_app/features/day/domain/models/event.dart';
import 'package:pulz_app/features/day/domain/models/user_event.dart';
import 'package:pulz_app/features/search/domain/search_result.dart';
import 'package:pulz_app/features/sport/data/supabase_api_service.dart';
import 'package:pulz_app/features/sport/domain/models/supabase_match.dart';

/// Orchestrates parallel search across scraped_events, matchs, user_events and etablissements.
class UnifiedSearchService {
  final ScrapedEventsSupabaseService _scrapedService;
  final SupabaseApiService _matchService;
  final UserEventSupabaseService _userEventService;
  final Dio _dio;

  UnifiedSearchService({
    ScrapedEventsSupabaseService? scrapedService,
    SupabaseApiService? matchService,
    UserEventSupabaseService? userEventService,
    Dio? dio,
  })  : _scrapedService = scrapedService ?? ScrapedEventsSupabaseService(),
        _matchService = matchService ?? SupabaseApiService(),
        _userEventService = userEventService ?? UserEventSupabaseService(),
        _dio = dio ?? _createDio();

  static Dio _createDio() {
    final dio = DioClient.withBaseUrl(ApiConstants.supabaseRestUrl);
    dio.interceptors.add(SupabaseInterceptor());
    return dio;
  }

  /// Retire les accents d'une chaine pour la recherche.
  static String _removeAccents(String input) {
    const accents = 'àâäáãåèéêëìíîïòóôöõùúûüýÿñçœæ';
    const plain  = 'aaaaaaeeeeiiiioooooouuuuyyncoea';
    var result = input;
    for (var i = 0; i < accents.length; i++) {
      result = result.replaceAll(accents[i], plain[i]);
    }
    return result;
  }

  /// Motif tolerant aux accents pour les `ilike` : chaque voyelle devient `_`
  /// (un caractere quelconque), donc « shoko » trouve « Shôko » et « cafe »
  /// trouve « Café ». Les requetes courtes restent strictes (trop de bruit).
  static String _accentTolerant(String normalized) =>
      normalized.length < 4 ? normalized : normalized.replaceAll(RegExp('[aeiouy]'), '_');

  /// Une source en erreur (timeout base, reseau) ne doit pas vider toute la
  /// recherche : elle compte simplement pour zero resultat.
  static Future<List<T>> _safe<T>(String source, Future<List<T>> f) => f.catchError((Object e) {
        debugPrint('[UnifiedSearch] $source failed: $e');
        return <T>[];
      });

  /// Search all sources in parallel and return deduplicated, sorted results.
  Future<List<SearchResult>> search(String query, {String? ville}) async {
    ActivityService.instance.search(query: query);
    final normalized = _removeAccents(query.toLowerCase());
    final queryLower = normalized;

    // Chercher avec et sans accents pour couvrir les deux cas — toutes les
    // sources sont filtrees par la ville selectionnee pour eviter de retourner
    // des resultats d'autres villes (ex: Strasbourg quand on est sur Toulouse).
    final pattern = _accentTolerant(normalized);
    final futureScraped = _safe('scraped', _scrapedService.searchEvents(pattern, limit: 30, ville: ville));
    final futureMatches = _safe('matchs', _matchService.searchMatches(pattern, limit: 15, ville: ville));
    final futureUserEvents = _safe('user_events', _userEventService.searchEvents(pattern, limit: 15, ville: ville));
    final futureVenues = _safe('etablissements', _searchVenues(pattern, ville: ville, limit: 20));
    final futureSportVenues = _safe('sport_venues', _searchSportVenues(pattern, ville: ville, limit: 20));
    final futureFamilyVenues = _safe('family_venues', _searchFamilyVenues(pattern, ville: ville, limit: 20));
    final futureNightVenues = _safe('venues', _searchNightVenues(pattern, ville: ville, limit: 20));
    final futureActivites = _safe('activites', _searchActivites(pattern, ville: ville, limit: 20));

    final results = await Future.wait([
      futureScraped,
      futureMatches,
      futureUserEvents,
      futureVenues,
      futureSportVenues,
      futureFamilyVenues,
      futureNightVenues,
      futureActivites,
    ]);

    final scrapedEvents = results[0] as List<Event>;
    final matches = results[1] as List<SupabaseMatch>;
    final userEvents = results[2] as List<UserEvent>;
    final venues = results[3] as List<VenueResult>;
    final sportVenues = results[4] as List<VenueResult>;
    final familyVenues = results[5] as List<VenueResult>;
    final nightVenues = results[6] as List<VenueResult>;
    final activites = results[7] as List<VenueResult>;

    final searchResults = <SearchResult>[];

    // Wrap scraped events
    for (final event in scrapedEvents) {
      searchResults.add(EventResult(
        event: event,
        relevance: _eventRelevance(event, queryLower),
        date: event.dateDebut,
      ));
    }

    // Wrap matches
    for (final match in matches) {
      searchResults.add(MatchResult(
        match: match,
        relevance: _matchRelevance(match, queryLower),
        date: match.date,
      ));
    }

    // Wrap user events (converted to Event via toEvent())
    for (final userEvent in userEvents) {
      final event = userEvent.toEvent();
      searchResults.add(EventResult(
        event: event,
        relevance: _userEventRelevance(userEvent, queryLower),
        date: userEvent.date,
      ));
    }

    // Add venue results (etablissements + salles de sport + lieux famille).
    searchResults.addAll(nightVenues);
    searchResults.addAll(venues);
    searchResults.addAll(sportVenues);
    searchResults.addAll(familyVenues);
    searchResults.addAll(activites);

    // Deduplicate by deduplicationKey
    final seen = <String>{};
    final deduplicated = <SearchResult>[];
    for (final r in searchResults) {
      if (seen.add(r.deduplicationKey)) {
        deduplicated.add(r);
      }
    }

    // Ordre : quand on tape le nom d'un lieu (« shoko », « razzmatazz »),
    // sa fiche d'abord, puis tous les events qui s'y passent (par date), puis
    // le reste par pertinence puis date.
    final hitLieu = <SearchResult, bool>{
      for (final r in deduplicated)
        r: switch (r) {
          EventResult(:final event) => _has(event.lieuNom, pattern),
          MatchResult(:final match) => _has(match.lieu, pattern),
          VenueResult() => false,
        },
    };
    int tier(SearchResult r) => switch (r) {
          VenueResult(:final relevance) when relevance == 0 => 0,
          _ when hitLieu[r] == true => 1,
          _ => 2 + r.relevance,
        };
    deduplicated.sort((a, b) {
      final cmp = tier(a).compareTo(tier(b));
      if (cmp != 0) return cmp;
      return a.date.compareTo(b.date);
    });

    return deduplicated;
  }

  /// Recherche dans la table etablissements (restaurants, bars, commerces).
  Future<List<VenueResult>> _searchVenues(String query, {String? ville, int limit = 20}) async {
    try {
      final params = <String, String>{
        'select': 'id,nom,categorie,adresse,ville,horaires,telephone,site_web,lien_maps,photo,photos,video_url,latitude,longitude',
        'is_active': 'eq.true',
        // Doublons orphelins : l'app sert Night depuis `venues`, Famille depuis
        // `family_venues` et Culture depuis sa propre table. Les lignes
        // correspondantes d'`etablissements` ne sont affichees NULLE PART, sauf
        // ici. Elles portent des photos generiques (les cinq bowlings pointaient
        // tous sur default_famille.jpg, une photo d'enfant) et masquaient les
        // vraies fiches. Meme liste que ETAB_ORPHAN_RUBRIQUES dans admin.html :
        // garder les deux synchronises.
        'rubrique': 'not.in.(nuit,night,culture,famille,family)',
        // `theme` = classement Food (Salon de the, Guinguette, Brunch, cuisines…) :
        // sans lui, taper "salon de the" ne trouvait que les noms contenant le texte.
        'or': '(nom.ilike.*$query*,categorie.ilike.*$query*,theme.ilike.*$query*,adresse.ilike.*$query*)',
        'order': 'nom.asc',
        'limit': '$limit',
      };
      if (ville != null && ville.isNotEmpty) {
        params['ville'] = 'ilike.$ville';
      }
      final response = await _dio.get(
        'etablissements',
        queryParameters: params,
      );
      final data = response.data as List;
      final q = query.toLowerCase();
      return data.map((json) {
        final j = json as Map<String, dynamic>;
        final name = j['nom'] as String? ?? '';
        final cat = j['categorie'] as String? ?? '';
        final relevance = _has(name, q) ? 0
            : _has(cat, q) ? 1
            : 2;
        final photosRaw = j['photos'];
        final photos = photosRaw is List
            ? photosRaw.whereType<String>().where((s) => s.isNotEmpty).toList()
            : <String>[];
        return VenueResult(
          id: '${j['id'] ?? name}',
          name: name,
          categorie: cat,
          adresse: j['adresse'] as String? ?? '',
          ville: j['ville'] as String? ?? '',
          horaires: j['horaires'] as String? ?? '',
          telephone: j['telephone'] as String? ?? '',
          siteWeb: j['site_web'] as String? ?? '',
          lienMaps: j['lien_maps'] as String? ?? '',
          photo: j['photo'] as String? ?? '',
          photos: photos,
          videoUrl: j['video_url'] as String? ?? '',
          sourceTable: 'etablissement',
          latitude: (j['latitude'] as num?)?.toDouble() ?? 0,
          longitude: (j['longitude'] as num?)?.toDouble() ?? 0,
          relevance: relevance,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Recherche dans la table venues : boites, bars, salles de concert (Night)
  /// et lieux Culture. Sans elle, taper le nom d'un club ne sortait jamais
  /// sa fiche, seulement ses events.
  Future<List<VenueResult>> _searchNightVenues(String query, {String? ville, int limit = 20}) async {
    try {
      final params = <String, String>{
        'select': 'id,name,category,adresse,ville,horaires,telephone,website_url,lien_maps,photo,photos,video_url,latitude,longitude',
        'is_active': 'eq.true',
        'or': '(name.ilike.*$query*,category.ilike.*$query*)',
        'order': 'name.asc',
        'limit': '$limit',
      };
      if (ville != null && ville.isNotEmpty) {
        params['ville'] = 'ilike.$ville';
      }
      final response = await _dio.get('venues', queryParameters: params);
      final data = response.data as List;
      return data.map((json) {
        final j = json as Map<String, dynamic>;
        final name = j['name'] as String? ?? '';
        final cat = j['category'] as String? ?? '';
        final photosRaw = j['photos'];
        return VenueResult(
          id: '${j['id'] ?? name}',
          name: name,
          categorie: cat,
          adresse: j['adresse'] as String? ?? '',
          ville: j['ville'] as String? ?? '',
          horaires: j['horaires'] as String? ?? '',
          telephone: j['telephone'] as String? ?? '',
          siteWeb: j['website_url'] as String? ?? '',
          lienMaps: j['lien_maps'] as String? ?? '',
          photo: j['photo'] as String? ?? '',
          photos: photosRaw is List
              ? photosRaw.whereType<String>().where((s) => s.isNotEmpty).toList()
              : const <String>[],
          videoUrl: j['video_url'] as String? ?? '',
          sourceTable: 'venue',
          latitude: (j['latitude'] as num?)?.toDouble() ?? 0,
          longitude: (j['longitude'] as num?)?.toDouble() ?? 0,
          relevance: _has(name, query) ? 0 : _has(cat, query) ? 1 : 2,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Activités à réserver (table `activites` : visites, bateau, jet ski...).
  /// Taper « activité » les propose toutes ; sinon recherche dans le titre,
  /// la catégorie et la description. Seulement celles de la saison.
  Future<List<VenueResult>> _searchActivites(String query, {String? ville, int limit = 20}) async {
    try {
      // « activité(s) », « activity » : le motif arrive voyelles remplacées par _.
      final all = RegExp(r'^[a_]ct[i_]v').hasMatch(query);
      final params = <String, String>{
        'select': 'id,titre,categorie,description,prix,duree,lieu,ville,photo,url,mois',
        'is_active': 'eq.true',
        'order': 'nb_avis.desc.nullslast,titre.asc',
        'limit': '${all ? 40 : limit}',
      };
      if (!all) {
        params['or'] = '(titre.ilike.*$query*,categorie.ilike.*$query*,description.ilike.*$query*)';
      }
      if (ville != null && ville.isNotEmpty) {
        params['ville'] = 'ilike.$ville';
      }
      final response = await _dio.get('activites', queryParameters: params);
      final month = DateTime.now().month;
      final q = query.toLowerCase();
      const labels = {
        'bateau': 'Activité en bateau',
        'nautique': 'Sport nautique',
        'excursion': 'Excursion',
        'gastronomie': 'Activité gastronomie',
        'spectacle': 'Spectacle',
        'aventure': 'Activité sensations',
        'atelier': 'Atelier',
      };
      return (response.data as List).map((json) => json as Map<String, dynamic>).where((j) {
        final mois = (j['mois'] as List?) ?? const [];
        return mois.isEmpty || mois.contains(month);
      }).map((j) {
        final titre = j['titre'] as String? ?? '';
        final photo = j['photo'] as String? ?? '';
        final infos = [j['prix'], j['duree']].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
        return VenueResult(
          id: 'act_${j['id']}',
          name: titre,
          categorie: labels[j['categorie']] ?? 'Visite',
          adresse: j['lieu'] as String? ?? '',
          ville: j['ville'] as String? ?? '',
          horaires: infos,
          telephone: '',
          siteWeb: j['url'] as String? ?? '',
          lienMaps: '',
          photo: photo,
          photos: photo.isEmpty ? const [] : [photo],
          videoUrl: '',
          sourceTable: 'activite',
          latitude: 0,
          longitude: 0,
          relevance: _has(titre, q) ? 0 : 1,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Recherche dans la table family_venues (cinemas, parcs, zoos, bowlings,
  /// patinoires, aquariums…). Sans ça, taper "cinema" ne renvoyait que des
  /// events film, pas les salles de cinema (qui sont des lieux famille).
  Future<List<VenueResult>> _searchFamilyVenues(String query, {String? ville, int limit = 20}) async {
    try {
      final params = <String, String>{
        'select': 'id,name,category,adresse,ville,horaires,telephone,website_url,lien_maps,photo,photos,video_url,latitude,longitude',
        'is_active': 'eq.true',
        'or': '(name.ilike.*$query*,category.ilike.*$query*)',
        'order': 'name.asc',
        'limit': '$limit',
      };
      if (ville != null && ville.isNotEmpty) {
        params['ville'] = 'ilike.$ville';
      }
      final response = await _dio.get('family_venues', queryParameters: params);
      final data = response.data as List;
      final q = query.toLowerCase();
      return data.map((json) {
        final j = json as Map<String, dynamic>;
        final name = j['name'] as String? ?? '';
        final cat = j['category'] as String? ?? '';
        final relevance = _has(name, q) ? 0
            : _has(cat, q) ? 1
            : 2;
        final photosRaw = j['photos'];
        final photos = photosRaw is List
            ? photosRaw.whereType<String>().where((s) => s.isNotEmpty).toList()
            : <String>[];
        return VenueResult(
          id: '${j['id'] ?? name}',
          name: name,
          categorie: cat,
          adresse: j['adresse'] as String? ?? '',
          ville: j['ville'] as String? ?? '',
          horaires: j['horaires'] as String? ?? '',
          telephone: j['telephone'] as String? ?? '',
          siteWeb: j['website_url'] as String? ?? '',
          lienMaps: j['lien_maps'] as String? ?? '',
          photo: j['photo'] as String? ?? '',
          photos: photos,
          videoUrl: j['video_url'] as String? ?? '',
          sourceTable: 'family_venue',
          latitude: (j['latitude'] as num?)?.toDouble() ?? 0,
          longitude: (j['longitude'] as num?)?.toDouble() ?? 0,
          relevance: relevance,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Recherche dans la table sport_venues (salles de sport : fitness, crossfit,
  /// boxe, piscines…). Distincte de `etablissements` qui ne contient pas le sport.
  Future<List<VenueResult>> _searchSportVenues(String query, {String? ville, int limit = 20}) async {
    try {
      final params = <String, String>{
        // `photos` + `video_url` : sans eux la fiche ouverte depuis la recherche
        // retombait sur les medias par defaut, alors que la table les porte.
        'select': 'id,nom,categorie,sport_type,adresse,ville,horaires,telephone,site_web,lien_maps,photo,photos,video_url,latitude,longitude',
        'is_active': 'eq.true',
        'or': '(nom.ilike.*$query*,categorie.ilike.*$query*,sport_type.ilike.*$query*,adresse.ilike.*$query*)',
        'order': 'nom.asc',
        'limit': '$limit',
      };
      if (ville != null && ville.isNotEmpty) {
        params['ville'] = 'ilike.$ville';
      }
      final response = await _dio.get('sport_venues', queryParameters: params);
      final data = response.data as List;
      final q = query.toLowerCase();
      return data.map((json) {
        final j = json as Map<String, dynamic>;
        final name = j['nom'] as String? ?? '';
        final cat = j['categorie'] as String? ?? '';
        final sportType = j['sport_type'] as String? ?? '';
        final relevance = _has(name, q) ? 0
            : (_has(cat, q) || _has(sportType, q)) ? 1
            : 2;
        final photosRaw = j['photos'];
        final photos = photosRaw is List
            ? photosRaw.whereType<String>().where((s) => s.isNotEmpty).toList()
            : <String>[];
        return VenueResult(
          id: '${j['id'] ?? name}',
          name: name,
          categorie: cat.isNotEmpty ? cat : sportType,
          adresse: j['adresse'] as String? ?? '',
          ville: j['ville'] as String? ?? '',
          horaires: j['horaires'] as String? ?? '',
          telephone: j['telephone'] as String? ?? '',
          siteWeb: j['site_web'] as String? ?? '',
          lienMaps: j['lien_maps'] as String? ?? '',
          photo: j['photo'] as String? ?? '',
          photos: photos,
          videoUrl: j['video_url'] as String? ?? '',
          latitude: (j['latitude'] as num?)?.toDouble() ?? 0,
          longitude: (j['longitude'] as num?)?.toDouble() ?? 0,
          sourceTable: 'sport_venues',
          relevance: relevance,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  // ── Relevance scoring ──

  /// `text` contient-il la requete, accents ignores ? `q` peut etre le motif
  /// tolerant (voyelles remplacees par `_`, cf. [_accentTolerant]).
  static bool _has(String text, String q) {
    final t = _removeAccents(text.toLowerCase());
    if (!q.contains('_')) return t.contains(q);
    return RegExp(RegExp.escape(q).replaceAll('_', '.')).hasMatch(t);
  }

  int _eventRelevance(Event event, String q) {
    if (_has(event.titre, q)) return 0;
    if (_has(event.lieuNom, q) ||
        _has(event.descriptifCourt, q)) return 1;
    return 2;
  }

  int _matchRelevance(SupabaseMatch match, String q) {
    if (_has(match.equipe1, q) ||
        _has(match.equipe2, q)) return 0;
    if (_has(match.lieu, q) ||
        _has(match.competition, q)) return 1;
    return 2;
  }

  int _userEventRelevance(UserEvent userEvent, String q) {
    if (_has(userEvent.titre, q)) return 0;
    if (_has(userEvent.lieuNom, q) ||
        _has(userEvent.description, q)) {
      return 1;
    }
    return 2;
  }
}
