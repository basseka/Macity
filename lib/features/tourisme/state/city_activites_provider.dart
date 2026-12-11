import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pulz_app/core/constants/api_constants.dart';
import 'package:pulz_app/core/network/dio_client.dart';
import 'package:pulz_app/core/network/supabase_interceptor.dart';
import 'package:pulz_app/features/city/state/city_provider.dart';

/// Activité à réserver (table `activites`, remplie par l'edge function
/// scrape-activites-ville depuis les sites d'activités de la ville).
class ActiviteItem {
  final String titre;
  final String categorie;
  final String description;
  final String prix;
  final String duree;
  final String lieu;
  final String photo;
  final String url;
  final String source;
  final List<int> mois;
  final double? note;
  final int? nbAvis;

  const ActiviteItem({
    required this.titre,
    required this.categorie,
    required this.description,
    required this.prix,
    required this.duree,
    required this.lieu,
    required this.photo,
    required this.url,
    required this.source,
    required this.mois,
    this.note,
    this.nbAvis,
  });

  /// Proposée ce mois-ci (liste de mois vide = toute l'année).
  bool inSeason(DateTime now) => mois.isEmpty || mois.contains(now.month);

  factory ActiviteItem.fromJson(Map<String, dynamic> j) => ActiviteItem(
        titre: j['titre'] as String? ?? '',
        categorie: j['categorie'] as String? ?? '',
        description: j['description'] as String? ?? '',
        prix: j['prix'] as String? ?? '',
        duree: j['duree'] as String? ?? '',
        lieu: j['lieu'] as String? ?? '',
        photo: j['photo'] as String? ?? '',
        url: j['url'] as String? ?? '',
        source: j['source'] as String? ?? '',
        mois: ((j['mois'] as List?) ?? const [])
            .map((m) => (m as num).toInt())
            .toList(),
        note: (j['note'] as num?)?.toDouble(),
        nbAvis: (j['nb_avis'] as num?)?.toInt(),
      );
}

const activiteColumns =
    'titre,categorie,description,prix,duree,lieu,photo,url,source,mois,note,nb_avis';

/// Activités de la ville proposées ce mois-ci, avec photo.
final cityActivitesProvider =
    FutureProvider<List<ActiviteItem>>((ref) async {
  final city = ref.watch(selectedCityProvider);
  final dio = DioClient.withBaseUrl(ApiConstants.supabaseRestUrl);
  dio.interceptors.add(SupabaseInterceptor());
  try {
    final res = await dio.get('activites', queryParameters: {
      'select': activiteColumns,
      'ville': 'eq.$city',
      'is_active': 'eq.true',
      'order': 'display_priority.desc,nb_avis.desc.nullslast,titre.asc',
    });
    final now = DateTime.now();
    return (res.data as List)
        .map((e) => ActiviteItem.fromJson(e as Map<String, dynamic>))
        .where((a) => a.photo.startsWith('http') && a.inSeason(now))
        .toList();
  } catch (_) {
    return [];
  }
});
