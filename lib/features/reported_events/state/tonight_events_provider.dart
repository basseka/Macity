import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pulz_app/core/data/scraped_events_supabase_service.dart';
import 'package:pulz_app/features/city/domain/city_aliases.dart';
import 'package:pulz_app/features/city/state/city_provider.dart';
import 'package:pulz_app/features/day/data/user_event_supabase_service.dart';
import 'package:pulz_app/features/day/domain/models/event.dart';

/// Dernier resultat reussi par ville, garde en memoire process. Sert de
/// repli quand les 3 tentatives de [tonightEventsProvider] echouent : mieux
/// vaut un compteur perime que de faire croire qu'il n'y a "rien aujourd'hui".
final _lastKnownTodayEvents = <String, List<Event>>{};

/// true quand la derniere tentative de fetch a echoue apres 3 essais. Le
/// bandeau s'en sert pour ne jamais afficher le message "Rien aujourd'hui"
/// (qui affirme a tort qu'il n'y a aucun evenement) : sur erreur reseau, on
/// garde le titre normal et un compteur potentiellement perime plutot que
/// de mentir sur l'etat reel.
final tonightEventsFetchFailedProvider =
    StateProvider.autoDispose<bool>((ref) => false);

/// Événements d'AUJOURD'HUI (journée + soirée, toutes rubriques/catégories)
/// de la ville sélectionnée. Alimente le bandeau/page « Les bons plans »
/// (TOUS les events du jour, sans filtre horaire) et sert de base à
/// [nightEventsProvider] (le sous-ensemble « Quoi faire ce soir »).
///
/// Limit volontairement large (500) : sur une seule ville et une seule
/// journee, on ne s'attend jamais a en approcher le compte, mais un plafond
/// bas (l'ancien 60) tronquait silencieusement la liste et faisait mentir le
/// compteur.
///
/// Retry 3 fois (avec un court delai croissant) avant d'abandonner : un
/// echec ponctuel de Supabase ne doit pas vider le bandeau pour autant.
final tonightEventsProvider =
    FutureProvider.autoDispose<List<Event>>((ref) async {
  final city = ref.watch(selectedCityProvider);
  final now = DateTime.now();
  String pad(int v) => v.toString().padLeft(2, '0');
  final todayStr = '${now.year}-${pad(now.month)}-${pad(now.day)}';

  List<Event>? result;
  for (var attempt = 1; attempt <= 3; attempt++) {
    try {
      final (events, _) = await ScrapedEventsSupabaseService().fetchAllEvents(
        dateGte: todayStr,
        ville: city,
        limit: 500,
      );
      // Uniquement les events qui commencent aujourd'hui.
      result = events.where((e) {
        final d = DateTime.tryParse(e.dateDebut);
        if (d == null) return false;
        return '${d.year}-${pad(d.month)}-${pad(d.day)}' == todayStr;
      }).toList();
      // + les events publiés par les pros et particuliers (user_events) :
      // sans eux, un event « À la une » du soir n'apparaissait pas ici.
      result = [...await _todayUserEvents(city, todayStr), ...result];
      break;
    } catch (_) {
      if (attempt < 3) {
        await Future.delayed(Duration(milliseconds: 400 * attempt));
      }
    }
  }

  if (result != null) {
    _lastKnownTodayEvents[city] = result;
    ref.read(tonightEventsFetchFailedProvider.notifier).state = false;
    return result;
  }

  ref.read(tonightEventsFetchFailedProvider.notifier).state = true;
  return _lastKnownTodayEvents[city] ?? const <Event>[];
});

/// Events `user_events` du jour de la ville (et de sa métropole). Exclut les
/// copies `autofeat_%` (doublons d'events scrapés déjà présents). Best-effort :
/// liste vide sur erreur, pour ne pas faire échouer toute la page.
Future<List<Event>> _todayUserEvents(String city, String todayStr) async {
  try {
    final aliases = cityAliasesFor(city).map((c) => c.toLowerCase()).toSet()
      ..add(city.toLowerCase());
    final rows = await UserEventSupabaseService().fetchEventsByDateRange(
      startIso: todayStr,
      endIso: todayStr,
    );
    return rows
        .where(
          (u) =>
              !u.id.startsWith('autofeat_') &&
              aliases.contains(u.ville.trim().toLowerCase()),
        )
        .map((u) => u.toEvent())
        .toList();
  } catch (_) {
    return const <Event>[];
  }
}

/// Nombre d'evenements d'aujourd'hui (tous, sans filtre horaire) — alimente
/// la pastille compteur du bandeau "Les bons plans". Toujours egal a la
/// longueur de la liste affichee dans [TonightBonsPlansPage] en mode normal.
final tonightEventsCountProvider = Provider.autoDispose<int>((ref) {
  final async = ref.watch(tonightEventsProvider);
  return async.maybeWhen(
    data: (events) => events.length,
    orElse: () => 0,
  );
});

/// Seuil (heure) a partir duquel un event compte comme "soiree spectacle".
/// Exclut les events de journee (famille, brunch, expo diurne...) : seuls
/// les events ayant une seance a 17h ou plus tard sont gardes.
const _eveningShowHour = 17;

/// "14h30, 17h00, 22h30" -> true (au moins une seance a >= 17h).
/// Volontairement strict : un horaire absent/non parsable EXCLUT l'event,
/// pour ne jamais laisser passer un event de journee par defaut.
bool _hasEveningShow(String raw) {
  if (raw.isEmpty) return false;
  // « 20h30 » (events scrapés) ou « 18:30 » (events publiés dans l'app).
  final matches = RegExp(r'(\d{1,2})\s*[h:](\d{0,2})').allMatches(raw);
  // 0h à 5h = la nuit qui suit (« 0h00 - 6h00 ») : c'est bien une soirée.
  return matches.any((m) {
    final h = int.tryParse(m.group(1)!) ?? -1;
    return h >= _eveningShowHour || (h >= 0 && h < 6);
  });
}

/// Event sans heure exploitable : on le garde quand même s'il est par nature
/// une sortie du soir (rubrique Night, soirée, club, concert). Sans ça, une
/// soirée saisie sans horaire (ex. « Kalash » à L'Étoile) disparaissait de
/// « Ce soir ».
final _eveningKind = RegExp(r'soir|club|concert|disco', caseSensitive: false);

bool _isEvening(Event e) {
  if (_hasEveningShow(e.horaires)) return true;
  final hasHour = RegExp(r'\d{1,2}\s*[h:]').hasMatch(e.horaires);
  if (hasHour) return false;
  return e.rubrique.toLowerCase() == 'night' ||
      _eveningKind.hasMatch('${e.type} ${e.categorie}');
}

/// Sous-ensemble « Quoi faire ce soir » de [tonightEventsProvider] : les
/// events du jour ayant au moins une seance a 17h ou plus tard. Distinct de
/// « Les bons plans » (tous les events du jour) : les deux boutons doivent
/// remonter des resultats differents.
final nightEventsProvider =
    Provider.autoDispose<AsyncValue<List<Event>>>((ref) {
  final async = ref.watch(tonightEventsProvider);
  return async.whenData(
    (events) => events.where(_isEvening).toList(),
  );
});

/// Nombre d'evenements « soiree » (>= 17h) — alimente la pastille compteur
/// de [TonightNeonDisc] "Quoi faire ce soir".
final nightEventsCountProvider = Provider.autoDispose<int>((ref) {
  final async = ref.watch(nightEventsProvider);
  return async.maybeWhen(
    data: (events) => events.length,
    orElse: () => 0,
  );
});
