import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:pulz_app/core/l10n/locale_provider.dart';
import 'package:pulz_app/core/network/network_info.dart';
import 'package:pulz_app/l10n/app_localizations.dart';
import 'package:pulz_app/core/router/app_router.dart';
import 'package:pulz_app/features/reported_events/data/story_outbox_service.dart';
import 'package:pulz_app/features/reported_events/state/reported_events_provider.dart';
import 'package:pulz_app/features/rewards/data/story_rewards_service.dart';
import 'package:pulz_app/features/rewards/state/rewards_provider.dart';

final storyOutboxServiceProvider = Provider<StoryOutboxService>(
  (ref) => StoryOutboxService(ref.read(reportedEventsServiceProvider)),
);

/// Controleur de la file d'envoi des stories. TOUTE story publiee passe par
/// cette file : l'ecran de publication se ferme aussitot et l'envoi (upload
/// des medias + RPC) se fait en tache de fond. Expose la liste des stories en
/// attente et declenche l'envoi automatiquement :
///  - juste apres la publication (`flushNow` non attendu),
///  - au retour du reseau (connectivity_plus),
///  - a la reprise de l'app (lifecycle resumed),
///  - au demarrage (construction du provider),
///  - en reessai espace (30 s, 1, 2 puis 5 min) tant que la file n'est pas
///    vide alors que le tel se dit connecte (wifi sans internet, serveur KO).
class StoryOutboxController extends StateNotifier<List<PendingStory>>
    with WidgetsBindingObserver {
  StoryOutboxController(this._ref) : super(const []) {
    WidgetsBinding.instance.addObserver(this);
    _connSub = Connectivity().onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none) flushNow();
    });
    // Chargement initial + tentative d'envoi au demarrage.
    refresh();
    flushNow();
  }

  final Ref _ref;
  StreamSubscription<ConnectivityResult>? _connSub;
  Timer? _retryTimer;
  int _retryIndex = 0;
  static const _retryDelays = [30, 60, 120, 300];

  StoryOutboxService get _svc => _ref.read(storyOutboxServiceProvider);

  /// Recharge la liste persistee dans l'etat (pour l'UI).
  Future<void> refresh() async {
    state = await _svc.list();
  }

  /// Met une story en file d'attente (appelee quand l'envoi direct est
  /// impossible faute de reseau).
  Future<PendingStory> enqueue({
    required String category,
    required String rawTitle,
    required double lat,
    required double lng,
    required List<String> localPhotoPaths,
    required String? localVideoPath,
    required String locationName,
    required String? osmId,
    required bool isPrivate,
  }) async {
    final pending = await _svc.enqueue(
      category: category,
      rawTitle: rawTitle,
      lat: lat,
      lng: lng,
      localPhotoPaths: localPhotoPaths,
      localVideoPath: localVideoPath,
      locationName: locationName,
      osmId: osmId,
      isPrivate: isPrivate,
    );
    await refresh();
    return pending;
  }

  /// Tente d'envoyer toute la file. Rafraichit l'etat et le feed si au moins
  /// une story est partie.
  Future<void> flushNow() async {
    _retryTimer?.cancel();
    if (!await NetworkInfo().isConnected) {
      // Hors ligne : rien a tenter, le retour du reseau relancera l'envoi.
      await refresh();
      return;
    }
    final sent = await _svc.flush();
    if (!mounted) return;
    await refresh();
    if (sent > 0) _onSent(sent);
    if (state.isEmpty) {
      _retryIndex = 0;
    } else {
      final delay =
          _retryDelays[_retryIndex.clamp(0, _retryDelays.length - 1)];
      _retryIndex++;
      _retryTimer = Timer(Duration(seconds: delay), flushNow);
    }
  }

  /// Story(s) partie(s) : confirmation discrete, puis rafraichissement du
  /// feed (shimmer « affiche en preparation » puis affiche finale, le temps
  /// que l'edge function termine) et des City-Miles.
  void _onSent(int sent) {
    _showSnack((l10n) => sent == 1 ? l10n.storySent : l10n.storiesSent(sent));
    _ref.invalidate(reportedEventsFeedProvider);
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) _ref.invalidate(reportedEventsFeedProvider);
    });
    Future.delayed(const Duration(seconds: 8), () {
      if (!mounted) return;
      _ref.invalidate(reportedEventsFeedProvider);
      // City-Miles : cree le coupon si un palier est franchi (declenche aussi
      // la notif), puis rafraichit la carte.
      StoryRewardsService().check().then((_) {
        if (mounted) _ref.invalidate(cityMilesProvider);
      }).catchError((_) {});
    });
  }

  void _showSnack(String Function(AppLocalizations l10n) text) {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null) return;
    ScaffoldMessenger.maybeOf(ctx)?.showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF7B2D8E),
        content: Text(
          text(ctx.l10n),
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) flushNow();
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _connSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// Provider NON autoDispose : la file doit vivre toute la session pour ecouter
/// la connexion et le lifecycle.
final storyOutboxProvider =
    StateNotifierProvider<StoryOutboxController, List<PendingStory>>(
  (ref) => StoryOutboxController(ref),
);
