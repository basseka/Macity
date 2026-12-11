// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navFeed => 'Events';

  @override
  String get navPublish => 'Publier';

  @override
  String get navFavorites => 'Favoris';

  @override
  String get navMyCity => 'Ma Ville';

  @override
  String get publishWhatTitle => 'Que veux-tu publier ?';

  @override
  String get publishStoryTitle => 'Story Map Live';

  @override
  String get publishStorySubtitle =>
      'Photo / vidéo d\'un évent en cours autour de toi';

  @override
  String get publishEventTitle => 'Publier un event';

  @override
  String get publishEventSubtitle => 'Concert, soirée, expo, atelier…';

  @override
  String get eventTypeTitle => 'Quel type d\'event ?';

  @override
  String get eventPrivateTitle => 'Event privé';

  @override
  String get eventPrivateSubtitle =>
      'Entre amis, code d\'accès, pas dans le feed public';

  @override
  String get eventPublicTitle => 'Event public';

  @override
  String get eventPublicSubtitle =>
      'Visible par tous, formules à partir de 1,99 €';

  @override
  String get proAccessTitle => 'Accès pro';

  @override
  String get proAccessSubtitle =>
      'Compte pro : publication gratuite et illimitée';

  @override
  String get proMenuTitle => 'Que souhaitez-vous faire ?';

  @override
  String get proAddEvent => 'Ajouter un événement';

  @override
  String get proAddEventSubtitle => 'Publier un nouvel event';

  @override
  String get proScanFlyer => 'Scanner un flyer (IA)';

  @override
  String get proScanFlyerSubtitle =>
      'Pré-remplit l\'event à partir d\'une photo';

  @override
  String get proCreatePromoOffer => 'Créer une offre promotionnelle';

  @override
  String get myPreferences => 'Mes préférences';

  @override
  String get accountTitle => 'Mon compte';

  @override
  String accountHello(String name) {
    return 'Bonjour, $name';
  }

  @override
  String get accountProSpace => 'Espace pro';

  @override
  String get accountCreate => 'Créer mon compte';

  @override
  String get accountCreateSubtitle =>
      'Débloque stories, favoris et récompenses';

  @override
  String get accountPublishSubtitle => 'Privé, public ou pro';

  @override
  String get accountMyPosts => 'Mes publications';

  @override
  String get accountMyPostsSubtitle => 'Mes événements créés';

  @override
  String get accountFavorites => 'Mes favoris';

  @override
  String get accountFavoritesSubtitle => 'Lieux et events aimés';

  @override
  String get accountPrivateEvents => 'Mes events privés';

  @override
  String get accountPrivateEventsSubtitle => 'Coffres secrets sur invitation';

  @override
  String get accountOpenVault => 'Ouvrir un coffre';

  @override
  String get accountOpenVaultSubtitle => 'J\'ai reçu un lien + code';

  @override
  String get accountInvitations => 'Mes invitations';

  @override
  String get accountInvitationsSubtitle => 'Soirées où j\'ai dit \"Je viens\"';

  @override
  String get accountMemories => 'Mes souvenirs';

  @override
  String get accountMemoriesSubtitle => 'Albums photo de mes soirées passées';

  @override
  String get accountProfile => 'Mon profil';

  @override
  String get accountProfileSubtitle => 'Ville, centres d\'intérêt';

  @override
  String get accountLanguage => 'Langue';

  @override
  String get accountProApproved => 'Compte validé';

  @override
  String get accountProPending => 'En attente de validation';

  @override
  String get accountProEditListing => 'Modifier ma fiche (photos, vidéo)';

  @override
  String get accountCreateOffer => 'Créer une offre';

  @override
  String get accountCreateOfferSubtitle => 'Publier une offre promotionnelle';

  @override
  String get accountMyOffers => 'Mes offres';

  @override
  String get accountMyOffersSubtitle => 'Voir, modifier ou supprimer';

  @override
  String get accountLogout => 'Déconnexion';

  @override
  String get accountLogoutSubtitle => 'Se déconnecter du compte pro';

  @override
  String get accountProAccessSubtitle => 'Espace professionnel';

  @override
  String get accountDelete => 'Supprimer mon compte';

  @override
  String get accountDeleteSubtitle => 'Action définitive et irréversible';

  @override
  String get accountDeleteDialogTitle => 'Supprimer votre compte ?';

  @override
  String get accountDeleteProDialogBody =>
      'Cette action est définitive. Vos données pro seront supprimées et vous ne pourrez plus vous connecter avec cet email. Vous pourrez créer un nouveau compte plus tard si besoin.';

  @override
  String get accountDeleteUserDialogBody =>
      'Cette action est définitive. Ton profil, tes publications, tes stories et tes City-Miles seront supprimés. Tu pourras créer un nouveau compte plus tard si besoin.';

  @override
  String get accountDeleted => 'Compte supprimé';

  @override
  String get accountDeleteFailed => 'Échec de la suppression, réessayez';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get languageSheetTitle => 'Langue de l\'application';

  @override
  String get languageSystem => 'Automatique (langue du téléphone)';

  @override
  String get languageContentNote =>
      'Les fiches et les événements restent pour l\'instant dans leur langue d\'origine.';

  @override
  String get rubriqueFood => 'Food';

  @override
  String get rubriqueCulture => 'Culture';

  @override
  String get rubriqueFamily => 'Famille';

  @override
  String get rubriqueNight => 'Night';

  @override
  String get rubriqueSport => 'Sport';

  @override
  String get rubriqueEvasion => 'Évasion';

  @override
  String get onboardingWelcome => 'Bienvenue sur MaCity';

  @override
  String get onboardingWelcomeBack => 'Content de te revoir !';

  @override
  String get onboardingSignUpSubtitle => 'Crée ton compte en quelques secondes';

  @override
  String get onboardingLoginSubtitle => 'Connecte-toi avec tes identifiants';

  @override
  String get onboardingExploreWithoutAccount => 'Explorer sans compte';

  @override
  String get onboardingTabSignUp => 'Inscription';

  @override
  String get onboardingTabLogin => 'Connexion';

  @override
  String get onboardingSubmitSignUp => 'C\'est parti !';

  @override
  String get onboardingSubmitLogin => 'Se connecter';

  @override
  String get onboardingAlreadyRegistered => 'Déjà inscrit ? ';

  @override
  String get onboardingNoAccountYet => 'Pas encore de compte ? ';

  @override
  String get onboardingSwitchToSignUp => 'S\'inscrire';

  @override
  String get onboardingFieldName => 'Prénom ou pseudo';

  @override
  String get onboardingFieldNameError => 'Entrez votre prénom ou pseudo';

  @override
  String get onboardingFieldEmail => 'Email';

  @override
  String get onboardingFieldEmailEmpty => 'Entrez votre email';

  @override
  String get onboardingFieldEmailInvalid => 'Email invalide';

  @override
  String get onboardingFieldPhone => 'Téléphone';

  @override
  String get onboardingFieldPhoneEmpty => 'Entrez votre numéro';

  @override
  String get onboardingFieldPhoneTooShort => 'Numéro trop court';

  @override
  String get onboardingFieldCity => 'Ville ou village';

  @override
  String get onboardingFieldCityError => 'Sélectionnez votre ville';

  @override
  String get onboardingInterestsTitle => 'Quelles activités t\'intéressent ?';

  @override
  String get onboardingInterestsSubtitle =>
      'Sélectionne tes rubriques pour des notifications pertinentes.';

  @override
  String get onboardingLoginHint =>
      'Entre ton email et ton numéro de téléphone\npour retrouver ton compte';

  @override
  String get onboardingLoginNotFound =>
      'Aucun compte trouvé avec ces identifiants';

  @override
  String get onboardingLoginError => 'Erreur de connexion, réessayez';

  @override
  String get onboardingTakePhoto => 'Prendre une photo';

  @override
  String get onboardingChooseFromGallery => 'Choisir dans la galerie';

  @override
  String get onboardingRemovePhoto => 'Retirer la photo';

  @override
  String get onboardingImageError => 'Impossible de sélectionner cette image';

  @override
  String get emailVerifyTitle => 'Confirmez votre email';

  @override
  String emailVerifySent(String email) {
    return 'Un code à 6 chiffres a été envoyé à\n$email';
  }

  @override
  String get emailVerifySpamHint =>
      'Pas reçu ? Pensez à vérifier vos spams / courriers indésirables.';

  @override
  String get emailVerifyEnterCode => 'Entrez le code à 6 chiffres';

  @override
  String get emailVerifyWrongCode => 'Code incorrect ou expiré';

  @override
  String get emailVerifyError => 'Erreur de vérification, réessayez';

  @override
  String get emailVerifyCodeResent => 'Nouveau code envoyé';

  @override
  String get emailVerifyResendFailed => 'Impossible de renvoyer le code';

  @override
  String get emailVerifyConfirm => 'Confirmer';

  @override
  String get emailVerifySending => 'Envoi…';

  @override
  String get emailVerifyResend => 'Renvoyer le code';

  @override
  String get commonToday => 'Aujourd\'hui';

  @override
  String get commonTomorrow => 'Demain';

  @override
  String get commonFree => 'GRATUIT';

  @override
  String get commonValidate => 'Valider';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get catAll => 'Tout';

  @override
  String get catConcerts => 'Concerts';

  @override
  String get catParty => 'Soirée';

  @override
  String get catShow => 'Spectacle';

  @override
  String get catDance => 'Danse';

  @override
  String get catCinema => 'Cinéma';

  @override
  String get modeDay => 'Concerts & Spectacles';

  @override
  String get modeSport => 'Sport & événements sportifs';

  @override
  String get modeCulture => 'Culture & Arts';

  @override
  String get modeFamily => 'En Famille';

  @override
  String get modeFood => 'Food & lifestyle';

  @override
  String get modeGaming => 'Gaming & pop culture';

  @override
  String get modeNight => 'Nuit & sorties';

  @override
  String get modeTourisme => 'Tourisme & découvertes';

  @override
  String get feedEvents => 'Évènements';

  @override
  String feedDateRange(String start, String end) {
    return 'Du $start au $end';
  }

  @override
  String feedEventsInPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count évènements sur la période',
      one: '1 évènement sur la période',
    );
    return '$_temp0';
  }

  @override
  String get feedNoEventsInPeriod => 'Aucun évènement sur cette période';

  @override
  String feedNoEventsInPeriodForCategory(String category) {
    return 'Aucun évènement « $category » sur cette période';
  }

  @override
  String get feedSearchPlaceholder => 'Rechercher un lieu, un event...';

  @override
  String get feedSearchPlaceholderAlt => 'Rechercher un événement, un lieu...';

  @override
  String get feedSearchHint => 'Nom, lieu, artiste...';

  @override
  String get feedPickPeriod => 'Choisir une période';

  @override
  String get feedMenuOffers => 'Offres';

  @override
  String get feedMenuTownHalls => 'Mairies';

  @override
  String get feedMenuPreferences => 'Préférences';

  @override
  String get feedAllVenues => 'Toutes les salles';

  @override
  String get feedSearching => 'Recherche en cours...';

  @override
  String get feedForYou => 'POUR TOI';

  @override
  String get feedOtherResults => 'AUTRES RÉSULTATS';

  @override
  String get feedTypeAtLeast2 => 'Tape au moins 2 lettres';

  @override
  String get feedNoResults => 'Aucun résultat';

  @override
  String feedNoUpcomingEventsFor(String label) {
    return 'Aucun événement $label à venir';
  }

  @override
  String get feedNoUpcomingEvents => 'Aucun événement à venir';

  @override
  String get feedOpenOnMap => 'Ouvrir sur la carte';

  @override
  String get commonSeeAll => 'Voir tout';

  @override
  String get commonLearnMore => 'En savoir plus';

  @override
  String get homeFeaturedPrefix => 'À la';

  @override
  String get homeFeaturedAccent => 'une';

  @override
  String get homeTopPrefix => 'Au';

  @override
  String get homeTopAccent => 'top';

  @override
  String get homeBadgeFeatured => 'À la une';

  @override
  String get homeBadgeTop => 'Au top';

  @override
  String get homeBadgeYourSelection => 'Ta sélection';

  @override
  String get homeBadgePinned => 'ÉPINGLÉ';

  @override
  String get homePillTop => 'Top';

  @override
  String get homePillTonight => 'Ce soir';

  @override
  String get offersLoadError => 'Impossible de charger les offres';

  @override
  String get offersNone => 'Aucune offre disponible';

  @override
  String get offerClaim => 'J\'en profite';

  @override
  String get offersSwipeHint => 'Glisse pour découvrir';

  @override
  String get offerSoldOut => 'Complet';

  @override
  String offerSpotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get tonightTitle => 'Les bons plans';

  @override
  String get tonightWhatToDo => 'Quoi faire ce soir';

  @override
  String get tonightNothingToday => 'Rien aujourd\'hui ? Regarde demain';

  @override
  String tonightOutingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count SORTIES',
      one: '1 SORTIE',
    );
    return '$_temp0';
  }

  @override
  String get tonightOutingsMany => '99+ SORTIES';

  @override
  String tonightA11yEmpty(String city) {
    return 'Rien aujourd\'hui à $city, regarde demain, bouton';
  }

  @override
  String tonightA11yCount(int count, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les bons plans à $city, $count sorties, bouton',
      one: 'Les bons plans à $city, 1 sortie, bouton',
    );
    return '$_temp0';
  }

  @override
  String tonightA11y(String city) {
    return 'Les bons plans à $city, bouton';
  }

  @override
  String get tonightLoadError => 'Impossible de charger les bons plans.';

  @override
  String get tonightNothingTonight => 'Rien ce soir dans cette ville.';

  @override
  String get tonightNothingTodayCity =>
      'Aucun bon plan aujourd\'hui dans cette ville.';

  @override
  String get tonightSectionConcerts => 'Concerts';

  @override
  String get tonightSectionParties => 'Soirées';

  @override
  String get tonightSectionShows => 'Spectacles';

  @override
  String get tonightSectionOther => 'Autres sorties';

  @override
  String get priceFree => 'Gratuit';

  @override
  String get priceUnknown => 'Tarif non communiqué';

  @override
  String get priceFreeEntry => 'entrée libre';

  @override
  String todayAt(String time) {
    return 'Aujourd\'hui à $time';
  }

  @override
  String get feedMoreSearch => 'Plus de recherche ? Regarde les events';

  @override
  String get commonPartner => 'PARTENAIRE';

  @override
  String get favoritesRemove => 'Retirer des favoris';

  @override
  String get favoritesAdd => 'Ajouter aux favoris';

  @override
  String get modeShortDay => 'Concert';

  @override
  String get modeShortGaming => 'Gaming';

  @override
  String get modeShortNight => 'Nuit';

  @override
  String get modeShortTourisme => 'Tourisme';

  @override
  String get rubriqueEyebrow => 'RUBRIQUE';

  @override
  String get commonToDiscover => 'À découvrir';

  @override
  String get commonDiscover => 'Découvrir';

  @override
  String get commonClear => 'Effacer';

  @override
  String get commonLoading => 'Chargement...';

  @override
  String get commonOpen => 'Ouvert';

  @override
  String get commonCall => 'Appeler';

  @override
  String get commonShare => 'Partager';

  @override
  String get commonTickets => 'BILLETS';

  @override
  String get commonTicketOffice => 'BILLETTERIE';

  @override
  String get shareFooter => 'Découvre sur MaCity';

  @override
  String get filterByVenue => 'Filtrer par salle';

  @override
  String get refineAll => 'Tous';

  @override
  String get landingPartners => 'Nos partenaires';

  @override
  String get landingRefine => 'Affinez votre recherche';

  @override
  String get landingNoPlaceForSelection =>
      'Aucune adresse pour cette sélection.';

  @override
  String landingNearbyExtended(String city, int km) {
    return 'Peu de lieux à $city : on ajoute les plus proches, jusqu\'à $km km.';
  }

  @override
  String get landingUnavailable => 'Contenu indisponible.';

  @override
  String get landingNoPlaceForFilter => 'Aucun lieu pour ce filtre.';

  @override
  String get landingInspirations => 'Inspirations du moment';

  @override
  String get cultureEyebrowRight => 'CITÉ';

  @override
  String get cultureTitle => 'Culture.';

  @override
  String get cultureSubtitle =>
      'Musées, monuments, expos : l\'agenda culturel.';

  @override
  String get cultureChipMuseums => 'Musées';

  @override
  String get cultureChipMonuments => 'Monuments';

  @override
  String get cultureChipLibraries => 'Bibliothèques';

  @override
  String get cultureChipGalleries => 'Galeries';

  @override
  String get cultureBannerTitle => 'La ville se raconte.';

  @override
  String get cultureBannerSubtitle =>
      'Musées, expos et patrimoine vous attendent.';

  @override
  String get cultureMapTitle => 'Lieux culturels';

  @override
  String get cultureKickerHome => 'Rubrique · Cité';

  @override
  String get cultureBlurb =>
      'Cinéma, théâtre, expositions, danse : l\'agenda culturel.';

  @override
  String get cultureCatMuseum => 'Musée';

  @override
  String get cultureCatTheatre => 'Théâtre';

  @override
  String get cultureCatGallery => 'Galerie d\'art';

  @override
  String get cultureCatMonument => 'Monument historique';

  @override
  String get cultureCatLibrary => 'Bibliothèque';

  @override
  String get cultureCatGuidedTours => 'Visites guidées';

  @override
  String get cultureCatExhibition => 'Exposition';

  @override
  String get cultureCatUpcoming => 'À venir';

  @override
  String get cultureNoMuseum => 'Aucun musée trouvé';

  @override
  String get cultureMuseumError => 'Erreur lors du chargement des musées';

  @override
  String get cultureNoTheatreEvent => 'Aucun événement théâtre à venir';

  @override
  String get cultureNoEventForFilter => 'Aucun événement pour ce filtre';

  @override
  String get cultureNoScreening => 'Aucune séance de cinéma à venir';

  @override
  String get cultureNoScreeningForFilter => 'Aucune séance pour ce filtre';

  @override
  String get cultureNoDance => 'Aucune salle de danse trouvée';

  @override
  String get cultureDanceError =>
      'Erreur lors du chargement des salles de danse';

  @override
  String get cultureNoGallery => 'Aucune galerie trouvée';

  @override
  String get cultureGalleryError => 'Erreur lors du chargement des galeries';

  @override
  String get cultureNoLibrary => 'Aucune bibliothèque trouvée';

  @override
  String get cultureLibraryError =>
      'Erreur lors du chargement des bibliothèques';

  @override
  String get cultureNoMonument => 'Aucun monument trouvé';

  @override
  String get cultureMonumentError => 'Erreur lors du chargement des monuments';

  @override
  String get cultureNoGuidedTour => 'Aucune visite guidée à venir';

  @override
  String get cultureGuidedTourError =>
      'Erreur lors du chargement des visites guidées';

  @override
  String get cultureNoExhibition => 'Aucune exposition à venir';

  @override
  String get cultureExhibitionError =>
      'Erreur lors du chargement des expositions';

  @override
  String get cultureNoEvent => 'Aucun événement culturel à venir';

  @override
  String get cultureEventError =>
      'Erreur lors du chargement des événements culturels';

  @override
  String get cultureNoVenueForCategory =>
      'Aucun lieu culturel trouvé pour cette catégorie';

  @override
  String get cultureVenueError =>
      'Erreur lors du chargement des lieux culturels';

  @override
  String get museumCatArt => 'Art';

  @override
  String get museumCatHistory => 'Histoire';

  @override
  String get museumCatScience => 'Science';

  @override
  String get danceGroupGeneral => 'École générale';

  @override
  String get danceGroupSpecialisation => 'Spécialisation & style';

  @override
  String get danceGroupPro => 'Formation professionnelle';

  @override
  String get danceGroupOther => 'École de danse';

  @override
  String theatreUpcomingShows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spectacles à venir',
      one: '1 spectacle à venir',
      zero: 'Aucun spectacle à venir',
    );
    return '$_temp0';
  }

  @override
  String get commonClosed => 'Fermé';

  @override
  String get commonLoadError => 'Erreur de chargement';

  @override
  String get commonMap => 'Carte';

  @override
  String get commonList => 'Liste';

  @override
  String get commonCategories => 'Catégories';

  @override
  String get commonView => 'Voir';

  @override
  String get commonNoSubcategory => 'Aucune sous-catégorie';

  @override
  String get commonNoPlaceForCategory =>
      'Aucun commerce trouvé pour cette catégorie';

  @override
  String get commonPlacesLoadError => 'Erreur lors du chargement des commerces';

  @override
  String get commonNoEventYetAdd =>
      'Aucun événement pour le moment.\nAjoute un événement avec le bouton +';

  @override
  String get mapNearestBar => 'Bar le plus proche';

  @override
  String get mapNearestClub => 'Club le plus proche';

  @override
  String get mapNearestPlace => 'Lieu le plus proche';

  @override
  String get nightTitle => 'Nuit.';

  @override
  String get nightSubtitle =>
      'Clubs, bars, soirées : la ville change de visage.';

  @override
  String get nightSectionTitle => 'Où sortir';

  @override
  String get nightChipClub => 'Discothèque';

  @override
  String get nightChipNightBar => 'Bar de nuit';

  @override
  String get nightChipCocktails => 'Cocktails';

  @override
  String get nightChipShisha => 'Chicha';

  @override
  String get nightBannerTitle => 'La nuit t\'appartient.';

  @override
  String get nightBannerSubtitle =>
      'Les meilleurs spots nocturnes vous attendent.';

  @override
  String get nightUntil2 => 'Jusqu\'à 2h';

  @override
  String get nightAfter2 => 'Après 2h';

  @override
  String get nightAfter6 => 'Après 6h';

  @override
  String get nightAllNight => '24h/24';

  @override
  String get nightMapTitle => 'Sortir ce soir';

  @override
  String get nightCatClub => 'Club disco';

  @override
  String get nightCatNightBar => 'Bar de nuit';

  @override
  String get nightCatCocktails => 'Cocktails';

  @override
  String get nightCatShisha => 'Chicha';

  @override
  String get nightCatPub => 'Pub';

  @override
  String get sosAperoOne => 'Une enseigne livre quand tout est fermé';

  @override
  String sosAperoMany(int count) {
    return '$count enseignes livrent quand tout est fermé';
  }

  @override
  String get nightPlanTitle => 'Compose ta soirée';

  @override
  String get nightPlanSubtitle => 'Dîner · concert · bar · boîte';

  @override
  String get nightPlanDinner => 'Dîner';

  @override
  String get nightPlanDinnerHint => 'Avant le show';

  @override
  String get nightPlanDrink => 'Un verre';

  @override
  String get nightPlanDrinkHint => 'Pour prolonger la soirée';

  @override
  String get nightPlanClub => 'En boîte';

  @override
  String get nightPlanClubHint => 'Pour finir la nuit';

  @override
  String get nightPlanYourEvent => 'TON ÉVÉNEMENT';

  @override
  String get nightPlanGoFurther => 'Aller encore plus loin : une boîte de nuit';

  @override
  String get nightPlanGo => 'Y aller';

  @override
  String get nightPlanPartner => '⭐ Partenaire';

  @override
  String get nightPlanEmptyTitle => 'Pas encore de suggestions';

  @override
  String nightPlanEmptyBody(String city) {
    return 'On n\'a pas trouvé de lieux à $city pour composer ta soirée. Reviens quand la ville sera plus fournie !';
  }

  @override
  String get ticketsLabel => 'Billetterie';

  @override
  String get ticketsShort => 'Billets';

  @override
  String get websiteLabel => 'Site web';

  @override
  String shareDate(String date) {
    return 'Date : $date';
  }

  @override
  String shareVenue(String venue) {
    return 'Lieu : $venue';
  }

  @override
  String get countdownToday => 'AUJOURD\'HUI';

  @override
  String get countdownTomorrow => 'DEMAIN';

  @override
  String countdownDays(int count) {
    return 'J-$count';
  }

  @override
  String get commonNoEventFound => 'Aucun événement trouvé';

  @override
  String get mapNearest => 'Le plus proche';

  @override
  String get mapDirections => 'Itinéraire';

  @override
  String get mapMyLocation => 'Ma position';

  @override
  String mapDistanceAway(String distance) {
    return 'à $distance de vous';
  }

  @override
  String get mapLocationDisabled =>
      'Active la localisation dans les paramètres';

  @override
  String get mapLocationNotAllowed =>
      'Autorise la localisation dans les paramètres de l\'appli';

  @override
  String get mapPermissionDenied => 'Permission refusée';

  @override
  String mapLocationError(String error) {
    return 'Impossible d\'obtenir la position : $error';
  }

  @override
  String get sportTitle => 'Sport.';

  @override
  String get sportSubtitle =>
      'Salles, terrains, piscines : bouger près de chez toi.';

  @override
  String get sportSectionTitle => 'Où pratiquer';

  @override
  String get sportChipGroupClasses => 'Cours Co';

  @override
  String get sportChipWeights => 'Muscu';

  @override
  String get sportChipGentle => 'Gym Douce';

  @override
  String get sportChipBasket => 'Basket';

  @override
  String get sportChipPool => 'Piscine';

  @override
  String get sportBannerTitle => 'Passe à l\'action.';

  @override
  String get sportBannerSubtitle =>
      'Les meilleurs spots sportifs vous attendent.';

  @override
  String get sportMapTitle => 'Lieux de sport';

  @override
  String sportGymCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count salles',
      one: '1 salle',
    );
    return '$_temp0';
  }

  @override
  String get sportKickerHome => 'Rubrique · Active';

  @override
  String get sportBlurb =>
      'Matchs, courses, entraînement : l\'agenda sportif de la ville.';

  @override
  String get sportNoMatch => 'Aucun match trouvé pour cette catégorie';

  @override
  String get sportMatchError => 'Erreur lors du chargement des matchs';

  @override
  String get sportNews => 'Actu sport';

  @override
  String get sportReadArticle => 'Lire l\'article';

  @override
  String sportReadOn(String source) {
    return 'Lire sur $source';
  }

  @override
  String get sportCatMatches => 'Matchs';

  @override
  String get sportCatEvents => 'Events';

  @override
  String get sportCatComplex => 'Complexe sportif';

  @override
  String get sportCatMarathon => 'Marathon';

  @override
  String get sportCatRacket => 'Raquette';

  @override
  String get sportCatBoxing => 'Boxe';

  @override
  String get sportCatSwimming => 'Natation';

  @override
  String get sportCatRunning => 'Courses à pied';

  @override
  String get sportCatCompetition => 'Compétition';

  @override
  String get sportCatDanceWorkshop => 'Stage de danse';

  @override
  String get sportCatGym => 'Salle de fitness';

  @override
  String get sportCatBoxingGym => 'Salles de boxe';

  @override
  String get sportCatFootballPitch => 'Terrain de football';

  @override
  String get sportCatBasketCourt => 'Terrain de basketball';

  @override
  String get sportCatPool => 'Piscine';

  @override
  String get sportCatPadel => 'Padel';

  @override
  String get sportCatTableTennis => 'Ping-pong';

  @override
  String get sportCatBadminton => 'Badminton';

  @override
  String get sportCatFootball => 'Football';

  @override
  String get sportCatBasketball => 'Basketball';

  @override
  String get sportCatHandball => 'Handball';

  @override
  String get sportCatGala => 'Gala / Matchs';

  @override
  String get sportCatOlympics => 'JO 2028';

  @override
  String get familyEyebrowRight => 'EN TRIBU';

  @override
  String get familyTitle => 'Famille.';

  @override
  String get familySubtitle =>
      'Cinéma, parcs, ateliers : sortir avec les enfants.';

  @override
  String get familySectionTitle => 'À faire en famille';

  @override
  String get familyBannerTitle => 'Des souvenirs à créer en tribu.';

  @override
  String get familyBannerSubtitle =>
      'Les meilleures sorties enfants vous attendent.';

  @override
  String get familyMapTitle => 'Lieux famille';

  @override
  String get familyAllAges => 'Pour tous';

  @override
  String get familyAge0to3 => '0-3 ans';

  @override
  String familyUpToAge(int max) {
    return 'Jusqu\'à $max ans';
  }

  @override
  String get familyKickerHome => 'Rubrique · En tribu';

  @override
  String get familyNoEvent => 'Aucun événement famille pour le moment';

  @override
  String get familySessions => 'SÉANCES';

  @override
  String priceLabel(String price) {
    return 'Tarif : $price';
  }

  @override
  String get shareFooterPointing => 'Découvre sur MaCity 👉';

  @override
  String get familyGroupEntertainment => 'Divertissements';

  @override
  String get familyGroupKidsPlay => 'Jeux d\'enfants';

  @override
  String get familyGroupAnimals => 'Animaux et Nature';

  @override
  String get familyGroupWater => 'Activité aquatique';

  @override
  String get familyGroupOutdoor => 'Sortie en plein air';

  @override
  String get familyGroupDiscover => 'Découvrir';

  @override
  String get familyCatCalendar => 'Calendrier';

  @override
  String get familyCatThemePark => 'Parc d\'attractions';

  @override
  String get familyCatLaserGame => 'Laser game';

  @override
  String get familyCatEscapeGame => 'Escape game';

  @override
  String get familyCatBowling => 'Bowling';

  @override
  String get familyCatIceRink => 'Patinoire';

  @override
  String get familyCatPlayground => 'Aire de jeux';

  @override
  String get familyCatLeisurePark => 'Parc de loisirs';

  @override
  String get familyCatWildlifePark => 'Parc animalier';

  @override
  String get familyCatFarm => 'Ferme pédagogique';

  @override
  String get familyCatAquarium => 'Aquarium';

  @override
  String get familyCatZoo => 'Zoo';

  @override
  String get familyCatBotanicGarden => 'Jardin botanique';

  @override
  String get familyCatWaterPark => 'Centre aquatique';

  @override
  String get familyCatParks => 'Parcs';

  @override
  String get familyCatWalks => 'Balades familiales';

  @override
  String get familyCatTreetop => 'Accrobranche';

  @override
  String get familyCatMiniGolf => 'Mini golf';

  @override
  String get familyCatLeisureBase => 'Base de loisirs';

  @override
  String get familyCatKidsMuseum => 'Musée pour enfants';

  @override
  String get familyCatPlanetarium => 'Planétarium';

  @override
  String get familyCatWorkshop => 'Atelier créatif';

  @override
  String get familyCatRestaurant => 'Restaurant familial';

  @override
  String get evasionTitle => 'Évasion.';

  @override
  String get evasionSubtitle => 'Escapades et week-ends autour de chez vous.';

  @override
  String evasionWithinHours(int hours) {
    return 'À ${hours}h';
  }

  @override
  String get evasionNoPlaceForFilter => 'Aucune adresse pour ce filtre.';

  @override
  String get tourismeKickerHome => 'Rubrique · Visite';

  @override
  String get tourismeTitle => 'Tourisme';

  @override
  String get tourismeBlurb =>
      'Monuments, transports, incontournables : la ville pour les visiteurs.';

  @override
  String get tourismeTopMustSee => 'Top incontournables';

  @override
  String get tourismeVisit => 'Visiter';

  @override
  String get tourismeGetAround => 'Se déplacer';

  @override
  String get tourismeNoPlace => 'Aucun lieu à visiter';

  @override
  String get commonError => 'Erreur';

  @override
  String get tourismeCatMonument => 'Monuments';

  @override
  String get tourismeCatMuseum => 'Musées';

  @override
  String get tourismeCatAttraction => 'Attractions';

  @override
  String get tourismeCatNature => 'Sites naturels';

  @override
  String get tourismeCatSquare => 'Places';

  @override
  String get tourismeCatCultural => 'Lieux culturels';

  @override
  String get tourismeCatTouristOffice => 'Office de tourisme';

  @override
  String get tourismeCatDistrict => 'Quartiers';

  @override
  String get tourismeTipTodo => 'À faire';

  @override
  String get tourismeBookNow => 'À réserver en ce moment';

  @override
  String get tourismeBook => 'Réserver';

  @override
  String get tourismeActVisite => 'Visites';

  @override
  String get tourismeActBateau => 'En bateau';

  @override
  String get tourismeActNautique => 'Sports nautiques';

  @override
  String get tourismeActExcursion => 'Excursions';

  @override
  String get tourismeActGastronomie => 'Gastronomie';

  @override
  String get tourismeActSpectacle => 'Spectacles';

  @override
  String get tourismeActAventure => 'Sensations';

  @override
  String get tourismeActAtelier => 'Ateliers';

  @override
  String tourismeActOn(String site) {
    return 'sur $site';
  }

  @override
  String get tourismeTipFood => 'Gastronomie';

  @override
  String get tourismeTipExcursion => 'Excursions';

  @override
  String get tourismeTipDeals => 'Bons plans';

  @override
  String transportComingSoon(String city) {
    return 'Infos transport pour $city\nbientôt disponibles';
  }

  @override
  String get transportMetro => 'Métro';

  @override
  String get transportTram => 'Tramway';

  @override
  String get transportBike => 'Vélo en libre-service';

  @override
  String get transportBikeShort => 'Vélo';

  @override
  String transportStations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stations',
      one: '1 station',
    );
    return '$_temp0';
  }

  @override
  String transportStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arrêts',
      one: '1 arrêt',
    );
    return '$_temp0';
  }

  @override
  String get detailPartner => 'Partenaire';

  @override
  String get detailPartnerEstate => 'Domaine partenaire';

  @override
  String get detailClaim => 'Revendiquer';

  @override
  String get detailLiked => 'Aimé';

  @override
  String get detailLike => 'Aimer';

  @override
  String detailOpeningHours(String hours) {
    return 'Horaires : $hours';
  }

  @override
  String get reviewsTitle => 'Avis';

  @override
  String get reviewsGive => 'Donner mon avis';

  @override
  String get reviewsEdit => 'Modifier mon avis';

  @override
  String get reviewsNone => 'Aucun avis pour le moment. Sois le premier !';

  @override
  String get reviewsLoadError => 'Impossible de charger les avis';

  @override
  String get reviewsNotRated => 'Pas encore noté';

  @override
  String get reviewsYou => 'Toi';

  @override
  String get reviewsPickRating => 'Choisis une note avant de publier';

  @override
  String get reviewsPostFailed => 'Échec : réessaie dans un instant';

  @override
  String get reviewsDeleteFailed => 'Échec de la suppression';

  @override
  String get reviewsHint => 'Ton ressenti, en quelques mots...';

  @override
  String get commonPublish => 'Publier';

  @override
  String get eventMyNight => 'Ma soirée';

  @override
  String get eventInfo => 'Infos';

  @override
  String eventBy(String name) {
    return 'Par $name';
  }

  @override
  String eventSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: 'Séance',
    );
    return '$_temp0';
  }

  @override
  String get eventPreviousStory => 'Story précédente';

  @override
  String get eventSwipeNext => 'Swipe pour la suivante';

  @override
  String get eventMore => 'plus';

  @override
  String get eventAbout => 'À propos';

  @override
  String get eventNoDescription =>
      'Aucune description fournie pour cet évènement.';

  @override
  String get eventShareCaption => 'Découvre cet évènement sur MaCity 👇';

  @override
  String get updateRequiredDefault =>
      'Une nouvelle version est requise pour continuer à utiliser l\'application.';

  @override
  String get updateTitlePrefix => 'Mise à ';

  @override
  String get updateTitleAccent => 'jour';

  @override
  String updateVersionAvailable(String version) {
    return 'v$version disponible';
  }

  @override
  String get updateNow => 'Mettre à jour';

  @override
  String get updateOpenAppStore => 'Ouvrir l\'App Store';

  @override
  String get updateLatestFeatures =>
      'Pour profiter des dernières fonctionnalités';

  @override
  String get updateAvailable => 'Nouvelle version disponible';

  @override
  String get commonLater => 'Plus tard';

  @override
  String gateTitle(String action) {
    return 'Crée ton compte pour $action';
  }

  @override
  String get gateBody =>
      'Ça prend 30 secondes. Tu débloques aussi tes favoris et tes récompenses.';

  @override
  String get gateActionPublishEvent => 'publier un event';

  @override
  String get gateActionPostStory => 'poster une story';

  @override
  String get gateActionChat => 'participer à la discussion';

  @override
  String get gateActionConfirm => 'confirmer ta venue';

  @override
  String get gateActionAddPhotos => 'ajouter des photos';

  @override
  String get verifiedLabel => 'Vérifié';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get dateFilter7Days => '7 jours';

  @override
  String get dateFilter30Days => '30 jours';

  @override
  String get dateFilterDate => 'Date';

  @override
  String get liveTitle => 'En direct';

  @override
  String get liveAroundYou => 'autour de vous';

  @override
  String get liveStoryFallback => 'Story Map Live';

  @override
  String get timeJustNow => 'à l\'instant';

  @override
  String timeMinutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'il y a ${count}h';
  }

  @override
  String timeDaysAgo(int count) {
    return 'il y a ${count}j';
  }

  @override
  String get ofDayFood => 'Le restaurant du jour';

  @override
  String get ofDayFamily => 'L\'activité du jour';

  @override
  String get ofDayCulture => 'Le point culture';

  @override
  String get ofDaySport => 'Le moment Sport';

  @override
  String get ofDayNight => 'Le club du jour';

  @override
  String get ofDayEvasion => 'Le moment évasion';

  @override
  String get cityPickerTitle => 'Choisir une ville';

  @override
  String get cityPickerHint => 'Rechercher une ville...';

  @override
  String get cityPickerNone => 'Aucune ville trouvée';

  @override
  String get cityPickerError => 'Erreur de recherche';

  @override
  String get cityPickerUseMyLocation => 'Utiliser ma position';

  @override
  String get cityPickerUseMyLocationSub =>
      'La ville se met à jour quand tu te déplaces';

  @override
  String cityPickerFollowing(String city) {
    return 'Suit ta position : $city';
  }

  @override
  String get cityPickerOtherCommunes => 'Autres communes';

  @override
  String get cityPickerLocationDenied =>
      'Localisation indisponible : active-la dans les réglages du téléphone.';

  @override
  String get storyCatConcert => 'Concert';

  @override
  String get storyCatParty => 'Soirée';

  @override
  String get storyCatCelebration => 'Fête';

  @override
  String get storyCatFestival => 'Festival';

  @override
  String get storyCatMarket => 'Marché';

  @override
  String get storyCatExpo => 'Expo';

  @override
  String get storyCatFair => 'Salon';

  @override
  String get storyCatOther => 'Autre';

  @override
  String get cameraHint => 'Appuie = photo  ·  Maintiens = vidéo';

  @override
  String get storyPreparing => 'Signalé ! L\'affiche se prépare...';

  @override
  String get storySendingBackground =>
      '🚀 Ta story s\'envoie, tu peux continuer !';

  @override
  String get storyQueuedOffline =>
      '📥 Pas de réseau : ta story partira dès qu\'il revient';

  @override
  String get storySent => '✅ Ta story est publiée !';

  @override
  String storiesSent(int count) {
    return '✅ $count stories publiées !';
  }

  @override
  String get storyLocating => 'Localisation...';

  @override
  String get storyPlace => 'Lieu';

  @override
  String get storyPlaceHint => 'Bar, rue, place...';

  @override
  String get storyTestOnlyMe => 'Story de test (visible que par moi)';

  @override
  String get storyTest => 'Story de test';

  @override
  String get bpTitle => 'Ton établissement ici ?';

  @override
  String bpBody(String ville) {
    return 'Pas encore d\'adresse à $ville dans cette rubrique. Deviens partenaire MaCity et sois le premier à apparaître.';
  }

  @override
  String get bpCta => 'Devenir partenaire';

  @override
  String get bpSheetTitle => 'Deviens partenaire MaCity';

  @override
  String get bpSheetBody =>
      'Laisse-nous le nom de ton établissement et ton email : on te recontacte très vite.';

  @override
  String get bpName => 'Nom de l\'établissement';

  @override
  String get bpEmail => 'Email';

  @override
  String get bpSend => 'Envoyer';

  @override
  String get bpSent => 'Merci ! On te recontacte très vite.';

  @override
  String get bpError =>
      'Envoi impossible. Réessaie, ou écris à contact@macity.app';

  @override
  String get bpInvalid =>
      'Indique le nom de l\'établissement et un email valide.';

  @override
  String get mapLegendPartner => 'Partenaire';

  @override
  String get mapLegendLive => 'En direct';

  @override
  String get mapFeaturedEmpty =>
      'Aucun événement à la une à venir pour le moment';

  @override
  String mapCityNotFound(String query) {
    return 'Impossible de trouver « $query »';
  }

  @override
  String get storyCommunity => 'La commu';

  @override
  String get storyChatShort => 'discu';

  @override
  String get storyVideo => 'vidéo';

  @override
  String get storyAnonymous => 'Anonyme';

  @override
  String get storyPostedBy => 'Signalé par ';

  @override
  String get storyDiscuss => 'Discuter';

  @override
  String get storyAiGenerating => 'Génération IA...';

  @override
  String get storyNobodyYet =>
      'Personne n\'a encore signalé par ici. Sois le premier !';

  @override
  String get memberNoBio => 'Ce membre n\'a pas encore de bio.';

  @override
  String get chatRejected => 'Message refusé : langage inapproprié';

  @override
  String get chatReportInfo =>
      'Si plusieurs personnes signalent ce message, il sera masqué automatiquement.';

  @override
  String get chatTitle => 'Discussion';

  @override
  String get chatLoadError => 'Impossible de charger la discussion';

  @override
  String get chatBeFirst => 'Sois le premier à poser une question !';

  @override
  String get chatFinishSignup =>
      'Termine ton inscription pour participer à la discussion.';

  @override
  String get chatHint => 'Pose une question...';

  @override
  String get chatReport => 'Signaler';

  @override
  String get optVenueIndoor => 'Salle';

  @override
  String get optVenueOutdoor => 'Extérieur';

  @override
  String get optVenueStudio => 'Studio';

  @override
  String get optVenueOnline => 'En ligne';

  @override
  String get optKids => 'Enfants';

  @override
  String get optTeens => 'Ados';

  @override
  String get optAdults => 'Adultes';

  @override
  String get optSeniors => 'Seniors';

  @override
  String get optAllAudiences => 'Tous publics';

  @override
  String get optBeginner => 'Débutant';

  @override
  String get optIntermediate => 'Intermédiaire';

  @override
  String get optAdvanced => 'Avancé';

  @override
  String get optAllLevels => 'Tous niveaux';

  @override
  String get optIndividual => 'Particulier';

  @override
  String get optNonProfit => 'Association';

  @override
  String get optCompany => 'Entreprise';

  @override
  String get optOpenEntry => 'Libre';

  @override
  String get optApproval => 'Sur validation';

  @override
  String get optWaitingList => 'Liste d\'attente';

  @override
  String get optDaily => 'Quotidien';

  @override
  String get optWeekly => 'Hebdomadaire';

  @override
  String get optMonthly => 'Mensuel';

  @override
  String get errPickCategory => 'Choisis une catégorie';

  @override
  String get errTitleRequired => 'Le titre est requis';

  @override
  String get errMediaRequired => 'Une photo ou vidéo est requise';

  @override
  String get errStartDateRequired => 'La date de début est requise';

  @override
  String get errStartTimeRequired => 'L\'heure de début est requise';

  @override
  String get errAddressRequired => 'Adresse du lieu requise';

  @override
  String get errLinkFormat => 'Le lien doit commencer par http:// ou https://';

  @override
  String get errDateTimeBeforePublish =>
      'Renseigne la date et l\'heure avant de publier.';

  @override
  String get errInvalidData => 'Données invalides (400). Vérifie les champs.';

  @override
  String errAuthRequired(String code) {
    return 'Authentification requise ($code).';
  }

  @override
  String get errConflict => 'Conflit (409). Évènement déjà existant ?';

  @override
  String get errFileTooLarge => 'Fichier trop volumineux.';

  @override
  String errServer(String code) {
    return 'Erreur serveur ($code). Réessaye dans un instant.';
  }

  @override
  String errNetworkCode(String code) {
    return 'Erreur réseau ($code).';
  }

  @override
  String get errSlowConnection => 'Connexion trop lente. Vérifie ton réseau.';

  @override
  String get errNetwork => 'Erreur réseau. Vérifie ta connexion.';

  @override
  String get errNoInternet => 'Pas de connexion internet.';

  @override
  String get errCheckFields => 'Vérifie les champs';

  @override
  String get errPublishFailed => 'Publication échouée';

  @override
  String get ceEditTitle => 'Modifier l\'évènement';

  @override
  String get ceCreateTitle => 'Créer un évènement';

  @override
  String get commonPrevious => 'Précédent';

  @override
  String get commonSkip => 'Passer';

  @override
  String get commonNext => 'Suivant';

  @override
  String get commonClose => 'Fermer';

  @override
  String get ceUploadingVideo => 'Publication de la vidéo...';

  @override
  String get ceUploading => 'Publication en cours...';

  @override
  String get ceAlmostDone => 'Presque terminé';

  @override
  String get ceBoostPending =>
      'Event créé ! Le boost sera actif après validation du paiement.';

  @override
  String get ceEdited => 'Évènement modifié\navec succès !';

  @override
  String get ceAdded => 'Évènement ajouté\navec succès !';

  @override
  String get ceVisibleInRubrique =>
      'Il sera visible dans la rubrique correspondante.';

  @override
  String get ceCreated => 'Évènement créé !';

  @override
  String get ceBoostActiveAfterPayment =>
      'Le boost sera actif dès que le paiement sera confirmé.';

  @override
  String get ceQuitTitle => 'Quitter ?';

  @override
  String get ceQuitBody => 'Les informations saisies seront perdues.';

  @override
  String get ceQuit => 'Quitter';

  @override
  String get ceCompressing => 'Compression de la vidéo...';

  @override
  String get ceUploadInProgress => 'Upload en cours...';

  @override
  String get ceFinalizing => 'Finalisation...';

  @override
  String get ceEssentials => 'L\'essentiel';

  @override
  String get ceEssentialsSubtitle => 'Le minimum pour publier ton event.';

  @override
  String get ceScanFlyerSubtitle => 'Remplit tout automatiquement';

  @override
  String get ceCategory => 'Catégorie *';

  @override
  String get ceEventTitle => 'Titre de l\'évènement *';

  @override
  String get ceDescriptionOptional => 'Description (optionnel)';

  @override
  String get ceTicketLinkOptional => 'Lien billetterie ou site web (optionnel)';

  @override
  String get ceTeaserVideo => 'Vidéo teaser (recommandée, 30s max)';

  @override
  String get cePhoto => 'Photo *';

  @override
  String get ceDate => 'Date *';

  @override
  String get ceTime => 'Heure *';

  @override
  String get ceAddress => 'Adresse *';

  @override
  String get ceFreeEvent => 'Évènement gratuit';

  @override
  String get cePrice => 'Prix (€)';

  @override
  String get ceTapToAddPhoto => 'Appuie pour ajouter une photo';

  @override
  String get commonCamera => 'Caméra';

  @override
  String get commonGallery => 'Galerie';

  @override
  String get commonVideo => 'Vidéo';

  @override
  String get ceAddVideo => 'Ajouter\n(30 sec max)';

  @override
  String get commonDate => 'Date';

  @override
  String get commonTime => 'Heure';

  @override
  String get ceMoreInfo => 'Plus d\'infos';

  @override
  String get ceOptional => 'Optionnel';

  @override
  String get ceDetailsHint =>
      'Affine ton event ou clique \"Publier\" maintenant.';

  @override
  String get ceDescription => 'Description';

  @override
  String get ceShortDescription => 'Description courte (1-2 lignes)';

  @override
  String get ceLongDescription => 'Description longue';

  @override
  String get ceDatesRecurrence => 'Dates et récurrence';

  @override
  String get ceEndDate => 'Date fin';

  @override
  String get ceEndTime => 'Heure fin';

  @override
  String get ceVenueDetails => 'Lieu détaillé';

  @override
  String get ceVenueName => 'Nom du lieu (ex. salle des fêtes)';

  @override
  String get cePricingTickets => 'Tarification & billetterie';

  @override
  String get ceReducedPrice => 'Tarif réduit';

  @override
  String get ceGroupPrice => 'Tarif groupe';

  @override
  String get ceEarlyBird => 'Early bird';

  @override
  String get ceOrganizer => 'Organisateur';

  @override
  String get ceName => 'Nom';

  @override
  String get ceAudience => 'Public & participants';

  @override
  String get ceTargetAudience => 'Public cible';

  @override
  String get ceLevel => 'Niveau';

  @override
  String get ceRegistration => 'Inscription';

  @override
  String get ceTags => 'Tags';

  @override
  String get ceAddTag => 'Ajouter un tag';

  @override
  String get ceBoostTitle => 'Booster ton event';

  @override
  String get ceBoostOptional => 'OPTIONNEL';

  @override
  String get ceBoostSubtitle => 'Augmente la visibilité de ton event';

  @override
  String get cePriceLoadError => 'Erreur chargement prix';

  @override
  String get ceTapDays => 'Touche les jours souhaités';

  @override
  String get publishChooseType => 'Choisis le type de publication';

  @override
  String get publishPrivateSubtitle => 'Coffre secret sur invitation, gratuit';

  @override
  String get publishAsPro => 'Publier en tant que pro';

  @override
  String get publishProUnlimited => 'Publication illimitée (compte pro validé)';

  @override
  String get publishProSpace =>
      'Espace professionnel (inscription / connexion)';

  @override
  String get tierPremium => '💎 Abonnement Premium';

  @override
  String get tierPremiumEffect => 'Tous vos events passent à la une du feed.';

  @override
  String get tierGold => '🥇 Abonnement Gold';

  @override
  String get tierGoldEffect => 'Tous vos events sont mis au top du feed.';

  @override
  String get tierNormal => 'Abonnement Normal';

  @override
  String get tierNormalEffect =>
      'Vos events apparaissent dans le feed standard.';

  @override
  String get commonBack => 'Retour';

  @override
  String get pubMyEvents => 'Mes événements';

  @override
  String get pubMyStories => 'Mes stories';

  @override
  String get pubStoriesKept =>
      'Conservées un temps limité. Supprimables à tout moment.';

  @override
  String get pubNone => 'Aucune publication';

  @override
  String get pubNoneHint => 'Tes événements créés apparaîtront ici';

  @override
  String pubStoriesPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories en attente de réseau',
      one: '1 story en attente de réseau',
    );
    return '$_temp0';
  }

  @override
  String get commonSend => 'Envoyer';

  @override
  String pubDeleteConfirm(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get pubDeleted => 'Publication supprimée';

  @override
  String get pubDeleteFailed => 'Suppression impossible, réessaie';

  @override
  String get pubThisStory => 'cette story';

  @override
  String get pubDeleteStory => 'Supprimer la story';

  @override
  String pubDeleteStoryConfirm(String title) {
    return 'Supprimer « $title » ? Cette action est définitive.';
  }

  @override
  String get pubStoryDeleted => 'Story supprimée';

  @override
  String get pubStatusGenerating => 'En cours';

  @override
  String get pubStatusExpired => 'Expirée';

  @override
  String get pubStatusOnline => 'En ligne';

  @override
  String dateAtTime(String date, String time) {
    return '$date à $time';
  }

  @override
  String get commonFailedRetry => 'Échec, réessaie';

  @override
  String get commonDeleteFailed => 'Échec de la suppression';

  @override
  String get commonActivate => 'Activer';

  @override
  String get commonRemove => 'Retirer';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCopy => 'Copier';

  @override
  String get commonCopied => 'Copié dans le presse-papiers';

  @override
  String get commonWithoutAccount => 'Sans compte';

  @override
  String get commonPast => 'Passé';

  @override
  String get pvConfirmOn =>
      'Confirmation activée : tes participants peuvent confirmer';

  @override
  String get pvConfirmOff => 'Confirmation désactivée';

  @override
  String get pvDeleteVault => 'Supprimer ce coffre ?';

  @override
  String pvDeleteVaultBody(String title) {
    return 'L\'event « $title » ne sera plus accessible aux invités.';
  }

  @override
  String get pvNewEvent => 'Nouvel event';

  @override
  String get pvNone => 'Tu n\'as pas encore créé d\'event privé';

  @override
  String get pvNoneHint =>
      'Crée un coffre secret et invite tes amis avec un lien + code.';

  @override
  String get pvChat => 'Discussion';

  @override
  String get pvThisPerson => 'cette personne';

  @override
  String pvRemoveGuest(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get pvRemoveGuestBody =>
      'Elle sera supprimée de la liste des participants (et des confirmés), ne pourra plus se réinscrire et n\'aura plus accès à la discussion de la soirée.';

  @override
  String get pvRemoveFailed => 'Échec du retrait, réessaie';

  @override
  String get pvEnableConfirmTitle => 'Activer la confirmation ?';

  @override
  String get pvEnableConfirmBody =>
      'Le PDF liste les participants qui ont confirmé leur venue avec leur nom et prénom. Active la confirmation : tes participants pourront remplir le formulaire depuis « Mes invitations ».';

  @override
  String get pvConfirmOnPdf =>
      'Confirmation activée : le PDF sera prêt dès la 1re confirmation';

  @override
  String get pvNoConfirmYet =>
      'Personne n\'a encore confirmé : le PDF liste les confirmés avec leur nom et prénom';

  @override
  String get pvNoOpeners =>
      'Personne n\'a ouvert le coffre sans s\'inscrire.\nLes ouvertures sont visibles avec la dernière version de l\'app.';

  @override
  String get pvNoConfirmations =>
      'Aucune confirmation pour l\'instant.\nLes participants confirment depuis « Mes invitations ».';

  @override
  String pvSignedUpMax(int count, int max) {
    return 'Inscrits $count / $max';
  }

  @override
  String pvSignedUp(int count) {
    return 'Inscrits ($count)';
  }

  @override
  String get pvTabGuests => 'Participants';

  @override
  String get pvTabSeen => '👀 Vus';

  @override
  String get pvTabConfirmed => '✅ Confirmés';

  @override
  String get pvNobodyYet => 'Personne pour l\'instant';

  @override
  String get pvScrollMore => 'Fais défiler pour voir la suite';

  @override
  String pvOpens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ouvertures',
      one: '1 ouverture',
    );
    return '$_temp0';
  }

  @override
  String pvLastOn(String when) {
    return 'dernière le $when';
  }

  @override
  String pvConfirmedOn(String when) {
    return 'confirmé le $when';
  }

  @override
  String get pvFull => 'complet';

  @override
  String pvSignedUpCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inscrits',
      one: '1 inscrit',
    );
    return '$_temp0';
  }

  @override
  String get pvGuestConfirmation => 'Confirmation des participants';

  @override
  String get pvGuestConfirmationOn => 'Activée : nom, âge, téléphone demandés';

  @override
  String get pvOff => 'Désactivée';

  @override
  String get pvPhotoUploadFailed => 'Échec de l\'envoi de la photo';

  @override
  String get pvErrTitle => 'Donne un titre à ton event';

  @override
  String get pvErrDate => 'Choisis une date';

  @override
  String get pvErrCode => 'Le code doit faire 4 chiffres';

  @override
  String get pvErrSeats => 'Nombre de places : entre 1 et 1000 (ou vide)';

  @override
  String get pvErrInvalidField => 'Champ invalide';

  @override
  String get pvErrEditFailed => 'Échec de la modification, réessaie';

  @override
  String get pvErrCreateFailed => 'Échec de la création, réessaie';

  @override
  String get pvEditTitle => 'Modifier l\'event privé';

  @override
  String get pvCreateTitle => 'Créer un event privé';

  @override
  String get pvEditSubtitle =>
      'Le lien et le code déjà envoyés restent valables';

  @override
  String get pvCreateSubtitle => 'Coffre secret partagé par lien + code';

  @override
  String get pvAddPoster => 'Ajouter une affiche (optionnel)';

  @override
  String get pvTitle => 'Titre';

  @override
  String get pvTitleHint => 'Anniv de ...';

  @override
  String get pvPlaceHint => 'Chez moi, club...';

  @override
  String get pvAddress => 'Adresse';

  @override
  String get pvAddressHint => '5 rue X, Toulouse';

  @override
  String get pvDescriptionHint => 'BYOB, dress code...';

  @override
  String get pvSecretCode => 'Code secret à partager (4 chiffres)';

  @override
  String get pvSeats => 'Nombre de places';

  @override
  String pvSeatsAlready(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déjà inscrits. Vide = illimité.',
      one: '1 déjà inscrit. Vide = illimité.',
    );
    return '$_temp0';
  }

  @override
  String get pvSeatsHint => 'Vide = illimité. « Complet » une fois atteint.';

  @override
  String get pvEnableConfirmation => 'Activer la confirmation';

  @override
  String get pvEnableConfirmationHint =>
      'Chaque participant confirme sa venue avec nom, prénom, e-mail, âge et téléphone. Toi seul vois ces infos.';

  @override
  String get pvCreateMine => 'Créer mon event';

  @override
  String get pvPickDate => 'Choisir une date';

  @override
  String get pvShareOnList => '🤫 Tu es sur la liste.';

  @override
  String get pvShareTeaser =>
      'Un événement privé t\'attend… Ouvre le coffre pour découvrir où, quand et tous les détails 👀';

  @override
  String pvShareCode(String code) {
    return '🔑 Code : $code';
  }

  @override
  String get pvSharePreparing => 'Préparation du partage…';

  @override
  String get pvShareFailed => 'Partage impossible, réessaie';

  @override
  String get pvVaultCreated => 'Coffre créé !';

  @override
  String get pvShareSeparately =>
      'Partage le lien et le code séparément, par message ou WhatsApp.';

  @override
  String get vaultErrLink => 'Lien invalide (format UUID attendu)';

  @override
  String get vaultErrNotFound => 'Aucun coffre trouvé avec ce lien';

  @override
  String get vaultErrWrongCode => 'Code incorrect';

  @override
  String get vaultErrPast => 'Cet event est passé';

  @override
  String get vaultErrOpenLimit => 'Ce coffre a atteint sa limite d\'ouvertures';

  @override
  String get vaultErrInvalidData => 'Donnée invalide';

  @override
  String get vaultErrProfile => 'Complète ton profil MaCity pour continuer';

  @override
  String get vaultErrDenied => 'Accès refusé';

  @override
  String get vaultErrFull => 'C\'est complet, plus de place';

  @override
  String get vaultErrEnded => 'Soirée terminée : consultation seule';

  @override
  String get vaultErrComeFirst => 'Indique d\'abord que tu viens à la soirée';

  @override
  String get vaultErrNetwork => 'Erreur réseau, réessaie';

  @override
  String get vaultOpened => 'Coffre ouvert';

  @override
  String get vaultTypeLinkCode => 'Tape le lien et le code reçus';

  @override
  String get vaultHostShared =>
      'L\'organisateur t\'a partagé un token + un code à 4 chiffres.';

  @override
  String get vaultLinkToken => 'Lien (token)';

  @override
  String get vaultPaste => 'Coller';

  @override
  String get vaultCode => 'Code';

  @override
  String get vaultOpening => 'Ouverture...';

  @override
  String get vaultOpen => 'Ouvrir le coffre';

  @override
  String get vaultAttendanceConfirmed =>
      'Venue confirmée, l\'organisateur est prévenu';

  @override
  String get vaultFullShort => 'Complet';

  @override
  String vaultSpotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places restantes',
      one: '1 place restante',
    );
    return '$_temp0';
  }

  @override
  String get vaultOpenedBadge => 'COFFRE OUVERT';

  @override
  String vaultPeopleComing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes viennent',
      one: '1 personne vient',
    );
    return '$_temp0';
  }

  @override
  String get vaultCancelMine => 'Annuler ma venue';

  @override
  String get vaultImComing => 'Je viens';

  @override
  String get vaultConfirmedEdit => 'Venue confirmée · modifier';

  @override
  String get vaultConfirmMine => 'Confirmer ma venue';

  @override
  String get vaultHostAsksConfirm =>
      'L\'organisateur demande de confirmer ta venue (nom, âge, téléphone…).';

  @override
  String get invNone => 'Tu n\'as pas encore d\'invitation';

  @override
  String get homePrivateEvents => 'Events privés';

  @override
  String get homeInvitations => 'Invitations';

  @override
  String get invNoneHint =>
      'Quand tu cliqueras « Je viens » sur un coffre, l\'event apparaîtra ici.';

  @override
  String get invImComingBadge => 'JE VIENS';

  @override
  String get invCancelTitle => 'Annuler ta venue ?';

  @override
  String get invCancelBody =>
      'Tu pourras toujours revenir en cliquant « Je viens » depuis le coffre.';

  @override
  String get invKeep => 'Garder';

  @override
  String get invCancelFailed => 'Échec de l\'annulation';

  @override
  String get invAlbum => 'Album';

  @override
  String invSeeGuests(int count) {
    return 'Glisse vers le haut pour voir les participants ($count)';
  }

  @override
  String get invWriteHost => 'Écrire à l\'organisateur';

  @override
  String get invCancelled => 'Venue annulée';

  @override
  String get invNobodyElse => 'Personne d\'autre n\'a encore confirmé.';

  @override
  String invPresentMax(int count, int max) {
    return 'Présents ($count / $max)';
  }

  @override
  String invPresent(int count) {
    return 'Présents ($count)';
  }

  @override
  String get invConfirmed => 'Confirmé';

  @override
  String get invConfirm => 'Confirmer';

  @override
  String invMe(String name) {
    return '$name (moi)';
  }

  @override
  String get cfErrName => 'Nom et prénom obligatoires';

  @override
  String get cfErrEmail => 'Adresse e-mail invalide';

  @override
  String get cfErrAge => 'Âge invalide';

  @override
  String get cfErrPhone => 'Numéro de téléphone invalide';

  @override
  String get cfSendFailed => 'Échec de l\'envoi, réessaie';

  @override
  String get cfEditMine => 'Modifier ma confirmation';

  @override
  String cfPrivacy(String title) {
    return 'Pour « $title ». Ces infos sont envoyées uniquement à l\'organisateur et supprimées après la soirée.';
  }

  @override
  String get cfFirstName => 'Prénom';

  @override
  String get cfLastName => 'Nom';

  @override
  String get cfEmail => 'E-mail';

  @override
  String get cfAge => 'Âge';

  @override
  String get pcErrGuestLeft =>
      'Cette personne n\'est plus inscrite à l\'event : la conversation privée n\'est plus possible.';

  @override
  String get pcErrYouAreHost =>
      'Tu es l\'organisateur de cet event : écris à tes participants depuis « Mes events privés », bouton 💬 à côté de chacun.';

  @override
  String get pcErrNotGoing =>
      'Tu n\'es plus inscrit à cet event : fais « Je viens » pour écrire à l\'organisateur.';

  @override
  String get pcErrGone =>
      'Cet event n\'existe plus (supprimé ou passé depuis plus de 7 jours).';

  @override
  String get pcErrNoAccess => 'Cette discussion n\'est plus accessible.';

  @override
  String get pcErrLoad =>
      'Impossible de charger la discussion. Vérifie ta connexion et réessaie.';

  @override
  String get pcPhotoSendFailed => 'Échec de l\'envoi de la photo';

  @override
  String get pcDeleteMessage => 'Supprimer ce message ?';

  @override
  String get pcCannotDelete => 'Tu ne peux pas supprimer ce message';

  @override
  String get pcAlbumTooltip => 'Album photos';

  @override
  String get pcGuest => 'Participant';

  @override
  String get pcHost => 'Organisateur';

  @override
  String pcPrivateMessage(String title) {
    return 'Message privé · $title';
  }

  @override
  String get pcPrivateChat => 'Discussion privée';

  @override
  String get pcEmptyDmToGuest =>
      'Écris en privé à ce participant : lui seul verra tes messages.';

  @override
  String get pcEmptyDmToHost =>
      'Écris en privé à l\'organisateur : lui seul verra tes messages.';

  @override
  String get pcEmptyGroup =>
      'Pose une question à l\'organisateur ou dis bonjour aux autres invités !';

  @override
  String get pcNewMessages => 'Nouveaux messages';

  @override
  String get pcPhoto => 'Photo';

  @override
  String get pcCaptionHint => 'Ajoute une légende...';

  @override
  String get pcMessageHint => 'Écris un message...';

  @override
  String get pcMe => 'Moi';

  @override
  String get alRemovePhoto => 'Retirer cette photo ?';

  @override
  String get alRemoveAll =>
      'Elle sera retirée de l\'album et de la discussion pour tout le monde.';

  @override
  String get alRemoveMine =>
      'Elle sera retirée de l\'album et de la discussion.';

  @override
  String get alCannotRemove => 'Tu ne peux pas retirer cette photo';

  @override
  String get alRemoved => 'Photo retirée de l\'album';

  @override
  String get alLoadError =>
      'Impossible de charger l\'album. Vérifie ta connexion.';

  @override
  String get alNoAccess => 'Cet album n\'est pas accessible.';

  @override
  String get alPickMany => 'Choisir dans la galerie (plusieurs)';

  @override
  String get alProfileRequired => 'Complète ton profil pour ajouter des photos';

  @override
  String get alAddRefused => 'Ajout refusé';

  @override
  String alAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos ajoutées à l\'album',
      one: '1 photo ajoutée à l\'album',
    );
    return '$_temp0';
  }

  @override
  String alAddedPartial(int ok, int total) {
    return '$ok / $total photos ajoutées, réessaie pour les autres';
  }

  @override
  String alFirstProposed(int max) {
    return 'Les $max premières photos ont été proposées. Enregistre les autres une par une depuis le diaporama.';
  }

  @override
  String get alSaveFailed => 'Impossible d\'enregistrer les photos';

  @override
  String get alTitle => '📸 Album';

  @override
  String get alSaveAll => 'Tout enregistrer';

  @override
  String alSending(int done, int total) {
    return 'Envoi $done / $total';
  }

  @override
  String get alAdd => 'Ajouter';

  @override
  String get alNoPhoto => 'Pas encore de photo';

  @override
  String get alNoPhotoArchived =>
      'Personne n\'a partagé de photo pendant cette soirée.';

  @override
  String get alNoPhotoHint =>
      'Ajoute tes photos ici, ou partage-les dans la discussion : elles apparaissent automatiquement dans l\'album.';

  @override
  String get alAddPhotos => 'Ajouter des photos';

  @override
  String get alOpenChat => 'Ouvrir la discussion';

  @override
  String alPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get alFrozen => 'album figé';

  @override
  String get alLongPressHint => 'appui long sur une photo pour la retirer';

  @override
  String get memNone => 'Pas encore de souvenirs';

  @override
  String get memNoneHint =>
      'Tes soirées privées passées (organisées ou où tu étais inscrit) apparaîtront ici avec leurs photos.';

  @override
  String get memGuestRole => 'Invité';

  @override
  String memParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0';
  }

  @override
  String memAddUntil(String date) {
    return 'ajout de photos jusqu\'au $date';
  }

  @override
  String get memSlideshow => 'Diaporama';

  @override
  String get ssSaveFailed => 'Impossible d\'enregistrer cette photo';

  @override
  String get ssPause => 'Pause';

  @override
  String get ssPlay => 'Lecture';

  @override
  String get ssRemove => 'Retirer de l\'album';

  @override
  String get ssSaveShare => 'Enregistrer / partager';

  @override
  String get abAlbum => 'Album photo';

  @override
  String get abSeeAlbum => 'Voir l\'album';

  @override
  String get abFirstPhotos => 'Ajoute les premières photos de la soirée';

  @override
  String abSlideshowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos · diaporama',
      one: '1 photo · diaporama',
    );
    return '$_temp0';
  }

  @override
  String get hostOrganizedBy => 'ORGANISÉ PAR';

  @override
  String get pdfGuestList => 'Liste des invités';

  @override
  String pdfSummaryMax(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count confirmés / $max places',
      one: '1 confirmé / $max places',
    );
    return '$_temp0';
  }

  @override
  String pdfSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count confirmés',
      one: '1 confirmé',
    );
    return '$_temp0';
  }

  @override
  String pdfGenerated(String date) {
    return 'Généré le $date avec MaCity';
  }

  @override
  String get pdfConfidential =>
      'Document confidentiel : données personnelles, à ne pas diffuser au-delà de l\'organisation de la soirée.';

  @override
  String pdfConfirmedSection(int count) {
    return 'Confirmés ($count)  ·  ordre de confirmation';
  }

  @override
  String get pdfNoConfirm => 'Aucune confirmation pour le moment.';

  @override
  String get pdfColNumber => 'N°';

  @override
  String get pdfColConfirmedOn => 'Confirmé le';

  @override
  String pdfShareText(String title) {
    return 'Liste des invités : $title';
  }

  @override
  String get pdfExportFailed => 'Export PDF impossible, réessaie';

  @override
  String get interestConcert => 'Concerts';

  @override
  String get interestFestival => 'Festivals';

  @override
  String get interestSpectacle => 'Spectacles vivants';

  @override
  String get interestStandup => 'Stand-up / Humour';

  @override
  String get interestOpera => 'Opéra / Classique';

  @override
  String get interestDj => 'DJ set / Électro';

  @override
  String get interestConference => 'Conférences / Talks';

  @override
  String get interestAtelier => 'Ateliers / Workshops';

  @override
  String get interestFootball => 'Football';

  @override
  String get interestRugby => 'Rugby';

  @override
  String get interestBasketball => 'Basketball';

  @override
  String get interestTennis => 'Tennis';

  @override
  String get interestHandball => 'Handball';

  @override
  String get interestCourse => 'Course / Running';

  @override
  String get interestFitness => 'Fitness / Musculation';

  @override
  String get interestYoga => 'Yoga / Pilates';

  @override
  String get interestNatation => 'Natation';

  @override
  String get interestCyclisme => 'Cyclisme';

  @override
  String get interestArtsMartiaux => 'Arts martiaux / Combat';

  @override
  String get interestExpo => 'Expositions';

  @override
  String get interestTheatre => 'Théâtre';

  @override
  String get interestMusee => 'Musées';

  @override
  String get interestCinema => 'Cinéma';

  @override
  String get interestDanse => 'Danse';

  @override
  String get interestVisite => 'Visites guidées';

  @override
  String get interestLecture => 'Lecture / Littérature';

  @override
  String get interestPhoto => 'Photographie';

  @override
  String get interestSpectacleEnfant => 'Spectacles enfants';

  @override
  String get interestParc => 'Parcs / Jardins';

  @override
  String get interestCinemaFamille => 'Cinéma';

  @override
  String get interestBowling => 'Bowling / Laser game';

  @override
  String get interestAtelierEnfant => 'Ateliers créatifs';

  @override
  String get interestFeteForaine => 'Fêtes foraines';

  @override
  String get interestZoo => 'Zoo / Aquarium';

  @override
  String get interestRestaurant => 'Restaurants';

  @override
  String get interestBrunch => 'Brunchs';

  @override
  String get interestCafe => 'Cafés / Salons de thé';

  @override
  String get interestMarche => 'Marchés / Food markets';

  @override
  String get interestDegustation => 'Dégustations / Vin';

  @override
  String get interestFoodTruck => 'Food trucks';

  @override
  String get interestCoursCuisine => 'Cours de cuisine';

  @override
  String get interestBienetre => 'Bien-être / Spa';

  @override
  String get interestEsport => 'E-sport / Tournois';

  @override
  String get interestConvention => 'Conventions / Salons';

  @override
  String get interestBarJeux => 'Bar à jeux';

  @override
  String get interestLan => 'LAN party';

  @override
  String get interestManga => 'Manga / Anime';

  @override
  String get interestVr => 'Réalité virtuelle';

  @override
  String get interestEscapeGame => 'Escape games';

  @override
  String get interestBar => 'Bars / Pubs';

  @override
  String get interestClub => 'Clubs / Discothèques';

  @override
  String get interestSoiree => 'Soirées thématiques';

  @override
  String get interestConcertLive => 'Concerts live / Showcase';

  @override
  String get interestKaraoke => 'Karaoké';

  @override
  String get interestAfterwork => 'Afterwork';

  @override
  String get interestVisiteGuidee => 'Visites guidées';

  @override
  String get interestBalade => 'Balades / Randonnées';

  @override
  String get interestPatrimoine => 'Patrimoine / Monuments';

  @override
  String get interestNature => 'Nature / Plein air';

  @override
  String get interestCroisiere => 'Croisières fluviales';

  @override
  String get interestOenotourisme => 'Œnotourisme';

  @override
  String get prefsUpdated => 'Préférences mises à jour';

  @override
  String get commonErrorRetry => 'Erreur, réessayez';

  @override
  String get prefsProfileSubtitle => 'Modifie ton prénom/pseudo et ta photo';

  @override
  String get prefsMyTownHalls => 'Mes mairies';

  @override
  String get prefsMyTownHallsSubtitle =>
      'Recevez les notifications de plusieurs mairies';

  @override
  String get prefsMyHub => 'Mon Hub';

  @override
  String get prefsMyHubSubtitle =>
      'Choisissez votre ville principale pour les événements';

  @override
  String get prefsInterests => 'Centres d\'intérêt';

  @override
  String get prefsInterestsSubtitle =>
      'Sélectionnez vos activités pour des notifications pertinentes. Appuyez sur une catégorie pour affiner vos choix.';

  @override
  String get prefsNameHint => 'Ex : Carlos';

  @override
  String get prefsBio => 'Bio';

  @override
  String get prefsBioHint => 'Quelques mots sur toi (visible sur tes stories)';

  @override
  String get prefsAddCity => 'Ajouter une ville...';

  @override
  String get mairieLoading => 'Chargement des actus...';

  @override
  String get mairieOffline => 'Oups, pas de connexion';

  @override
  String get mairieLoadError => 'Impossible de charger les notifications';

  @override
  String get mairieMyCities => 'Mes Villes';

  @override
  String get mairieNoCity => 'Aucune ville';

  @override
  String mairieNewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'actus',
      one: 'actu',
    );
    return '$_temp0';
  }

  @override
  String get mairieAll => 'Toutes';

  @override
  String get mairieNoNewsForCity => 'Aucune actu pour cette mairie';

  @override
  String get mairieNothingNew => 'Rien de neuf !';

  @override
  String mairieCityNoNews(String city) {
    return '$city n\'a pas encore publié d\'actualité';
  }

  @override
  String get mairieNoNews => 'Aucune actualité pour le moment';

  @override
  String get mairieWillNotify => 'Tu seras notifié des nouveautés';

  @override
  String get mairieNew => 'NOUVEAU';

  @override
  String get timeYesterday => 'Hier';

  @override
  String get mairieUpdated => 'Mairies mises à jour';

  @override
  String get mairieManage => 'Gérer mes mairies';

  @override
  String get mairieManageSubtitle => 'Ajoutez ou retirez les villes suivies';

  @override
  String get mairieNoneFollowed => 'Aucune mairie suivie pour le moment';

  @override
  String get offerAt => 'Chez';

  @override
  String get offerValid => 'Valable';

  @override
  String get offerNoExpiry => 'Sans date limite';

  @override
  String offerUntil(String date) {
    return 'jusqu\'au $date';
  }

  @override
  String get offerAvailability => 'Disponibilité';

  @override
  String get offerUnlimited => 'Illimitées';

  @override
  String get offerUnlimitedShort => '∞ Illimité';

  @override
  String get offerValidateFailed => 'Impossible de valider l\'offre';

  @override
  String get offerGeneratingCode => 'Génération du code...';

  @override
  String get offerAlreadyUsed => 'DÉJÀ UTILISÉ';

  @override
  String get offerShowMerchant => 'À PRÉSENTER AU COMMERÇANT';

  @override
  String get offerCodeCopied => 'Code copié !';

  @override
  String get offerTapToCopy => 'Appuyez pour copier';

  @override
  String get offerShowCodeHint =>
      'Présentez ce code au commerçant pour bénéficier de l\'offre';

  @override
  String get premiumRestos => 'Restos';

  @override
  String get premiumBars => 'Bars';

  @override
  String get premiumWellness => 'Bien-être';

  @override
  String get premiumTitle => 'Offres premium';

  @override
  String get premiumPitch =>
      '3 offres exclusives de plus chaque mois, dans tes catégories préférées.';

  @override
  String get premiumUnlock => 'Débloquer · 5,90 €/mois';

  @override
  String get proTypeAssociation => 'Association';

  @override
  String get proTypePrivate => 'Établissement privé';

  @override
  String get proTypeLegalEntity => 'Personne morale approuvée';

  @override
  String get pwdRequired => 'Le mot de passe est requis';

  @override
  String get pwdMin10 => 'Au moins 10 caractères';

  @override
  String get pwdUppercase => 'Au moins 1 majuscule';

  @override
  String get pwdDigit => 'Au moins 1 chiffre';

  @override
  String get pwdHint10 => '10+ caractères';

  @override
  String get pwdHintUpper => '1 majuscule';

  @override
  String get pwdHintDigit => '1 chiffre';

  @override
  String get proSpaceTitle => 'Espace Professionnel';

  @override
  String get proLoginSubtitle => 'Connectez-vous à votre compte';

  @override
  String get proSignupSubtitle => 'Inscrivez-vous pour publier des événements';

  @override
  String get proEmailRequired => 'L\'email est requis';

  @override
  String get proPassword => 'Mot de passe';

  @override
  String get proSendingInProgress => 'Envoi en cours...';

  @override
  String get proForgotPassword => 'Mot de passe oublié ?';

  @override
  String get proStructureName => 'Nom de la structure';

  @override
  String get proNameRequired => 'Le nom est requis';

  @override
  String get proStructureType => 'Type de structure';

  @override
  String get proPhoneRequired => 'Le téléphone est requis';

  @override
  String get proSubmitSignup => 'Valider l\'inscription';

  @override
  String get proEnterEmailFirst => 'Entrez votre email d\'abord';

  @override
  String get proResetSent => 'Email de réinitialisation envoyé !';

  @override
  String get proResetFailed => 'Erreur lors de l\'envoi. Vérifiez votre email.';

  @override
  String get proLoginSuccess => 'Connexion réussie !';

  @override
  String get proEnter6Digits => 'Entrez les 6 chiffres du code';

  @override
  String get proNewCodeSent => 'Nouveau code envoyé par mail';

  @override
  String get proResendFailed => 'Erreur lors du renvoi du code';

  @override
  String get proApproved => 'Compte approuvé ! Bienvenue sur MaCity';

  @override
  String get proEmailVerification => 'Vérification par email';

  @override
  String get proCodeSentTo => 'Un code à 6 chiffres a été envoyé à\n';

  @override
  String get proLogout => 'Se déconnecter';

  @override
  String get proEmailVerified => 'Email vérifié !';

  @override
  String get proPendingTitle => 'Compte en cours de validation';

  @override
  String get proPendingBody =>
      'Notre équipe va t\'appeler très bientôt au numéro que tu as renseigné pour finaliser la validation de ton compte.\n\nUne fois ton compte approuvé, tu pourras publier des offres et accéder à toutes les fonctionnalités pro.';

  @override
  String get proWaitCall => 'OK, j\'attends l\'appel';

  @override
  String get pveNoListing =>
      'Aucune fiche associée à votre compte pro.\nRéclamez votre établissement depuis sa fiche pour pouvoir l\'éditer.';

  @override
  String pveLoadError(String error) {
    return 'Erreur de chargement : $error';
  }

  @override
  String pveUploadFailed(String error) {
    return 'Échec de l\'envoi : $error';
  }

  @override
  String pveDeleteFailed(String error) {
    return 'Échec de la suppression : $error';
  }

  @override
  String get pveFilmNow => 'Filmer maintenant';

  @override
  String get pvePickVideo => 'Choisir une vidéo dans la galerie';

  @override
  String get pveCoverUpdated => 'Pochette mise à jour';

  @override
  String pveCoverUploadFailed(String error) {
    return 'Échec de l\'envoi de la pochette : $error';
  }

  @override
  String get pveCompressing => 'Compression...';

  @override
  String pveCompressed(String size) {
    return 'Compressée : $size MB';
  }

  @override
  String pveUploadPct(int pct) {
    return 'Envoi $pct %';
  }

  @override
  String get pveVideoUploaded => 'Vidéo envoyée avec succès';

  @override
  String get pveDeleteVideo => 'Supprimer la vidéo ?';

  @override
  String get pveUnknownError => 'Erreur inconnue';

  @override
  String get pveAutoSaved =>
      'Vos modifications sont enregistrées automatiquement.';

  @override
  String get pveCoverSection => 'Pochette (visible dans la liste)';

  @override
  String get pveCoverHint =>
      'Image principale affichée sur la carte de votre établissement dans les listes.';

  @override
  String get pvePhotosSection => 'Photos de la fiche détail';

  @override
  String get pvePhotosHint =>
      'Jusqu\'à 6 photos. Apparaissent dans l\'ordre sur la fiche détail.';

  @override
  String get pveVideoSection => 'Vidéo teaser';

  @override
  String get pveVideoHint =>
      'Filmez avec le téléphone ou choisissez dans la galerie. Max 30 s, 50 MB après compression automatique.';

  @override
  String get pveDone => 'Terminé';

  @override
  String get pveCover => 'Pochette';

  @override
  String get pvePhotoGridHint =>
      'Appui long pour supprimer · Tap pour remplacer';

  @override
  String get pveAddVideo => 'Ajouter une vidéo';

  @override
  String get pvePreparing => 'Préparation...';

  @override
  String get pveDeletePhoto => 'Supprimer cette photo ?';

  @override
  String get aoEditTitle => 'Modifier l\'offre';

  @override
  String get aoBusinessName => 'Nom de l\'établissement';

  @override
  String get aoBusinessNameRequired => 'Le nom de l\'établissement est requis';

  @override
  String get aoTitle => 'Titre de l\'offre (ex : massage offert)';

  @override
  String get aoDescription =>
      'Description (ex : 30 min offertes pour toute réservation)';

  @override
  String get aoEmoji => 'Emoji (1 seul)';

  @override
  String get aoAddPhoto => 'Ajouter une photo';

  @override
  String get aoSpotsRequired => 'Le nombre de places est requis';

  @override
  String get aoValidNumber => 'Entrez un nombre valide';

  @override
  String get aoUnlimitedSpots => 'Places illimitées';

  @override
  String get aoExpiryDate => 'Date d\'expiration';

  @override
  String get aoExpiryRequired => 'La date d\'expiration est requise';

  @override
  String get aoNoExpiry => 'Sans date d\'expiration';

  @override
  String get aoEditing => 'Modification en cours...';

  @override
  String get aoFixFields => 'Vérifie les champs en rouge avant de publier';

  @override
  String get aoEdited => 'Offre modifiée avec succès !';

  @override
  String get aoPublished => 'Offre publiée avec succès !';

  @override
  String commonErrorWith(String error) {
    return 'Erreur : $error';
  }

  @override
  String get aoProRequired => 'Connexion pro requise';

  @override
  String get aoPendingBody =>
      'Ton compte pro est bien créé. Notre équipe va t\'appeler très bientôt au numéro renseigné pour valider ton inscription. Tu pourras publier des offres dès que ton compte sera approuvé.';

  @override
  String get aoProRequiredBody =>
      'Tu dois être connecté avec un compte pro approuvé pour publier une offre.';

  @override
  String get commonOk => 'OK';

  @override
  String get moDeleteOffer => 'Supprimer cette offre ?';

  @override
  String get moDeleted => 'Offre supprimée';

  @override
  String get moNoExpiry => 'Sans expiration';

  @override
  String get moExpired => 'Expirée';

  @override
  String get moFull => 'Complète';

  @override
  String get moLive => 'En cours';

  @override
  String get moInactive => 'Inactive';

  @override
  String get moNone => 'Aucune offre encore';

  @override
  String get moNoneHint =>
      'Crée ta première offre promotionnelle pour attirer plus de clients.';

  @override
  String get subAllPremium => 'Toutes les offres premium débloquées';

  @override
  String get subAllPremiumSub =>
      'Café offert, réductions, places de concert, expériences...';

  @override
  String get subWeekly => 'Nouvelles offres chaque semaine';

  @override
  String get subWeeklySub => 'Sélectionnées chez les meilleurs commerces.';

  @override
  String get subCancel => 'Annulable à tout moment';

  @override
  String get subCancelSub => 'Sans engagement. Tu arrêtes quand tu veux.';

  @override
  String get subHeadline => 'Profite des meilleures\noffres de ta ville.';

  @override
  String get subPitch =>
      'Un abonnement, des centaines d\'offres premium\nsélectionnées chez les commerces partenaires.';

  @override
  String get subPerMonth => 'par mois';

  @override
  String get subAutoRenew =>
      'Renouvellement automatique. Annulable à tout moment depuis les réglages.';

  @override
  String get subPaymentSoon => 'Paiement bientôt disponible';

  @override
  String get subSubscribe => 'S\'abonner pour 5,90 €/mois';

  @override
  String get foodChipRestaurants => 'Restaurants';

  @override
  String get foodChipGuinguette => 'Guinguette';

  @override
  String get foodChipBuffets => 'Buffets';

  @override
  String get foodChipTeaRoom => 'Salon de Thé';

  @override
  String get foodChipBrunch => 'Brunch';

  @override
  String get foodChipGastro => 'Gastronomique';

  @override
  String get foodChipSemiGastro => 'Semi-gastro';

  @override
  String get foodChipTapas => 'Tapas';

  @override
  String get foodChipPintxos => 'Pintxos';

  @override
  String get foodChipFish => 'Poisson';

  @override
  String get foodChipMeat => 'Viande';

  @override
  String get foodLocateToSort =>
      'Active la localisation pour trier par proximité.';

  @override
  String get foodNearestToMe => 'Plus proche de moi';

  @override
  String foodNearbyExtended(String city, int km) {
    return 'Peu d\'adresses à $city : on ajoute les plus proches, jusqu\'à $km km.';
  }

  @override
  String get foodPartners => 'Nos restaurants partenaires';

  @override
  String get foodBannerTitle => 'Réservez, découvrez, régalez-vous.';

  @override
  String get foodBannerSubtitle => 'Les meilleures tables vous attendent.';

  @override
  String get foodTitle => 'Food.';

  @override
  String get foodSubtitle => 'Des restaurants, des saveurs à partager.';

  @override
  String get foodAroundMe => 'Autour de moi';

  @override
  String get foodFavourite => 'COUP DE CŒUR';

  @override
  String get foodKickerHome => 'Rubrique · Plaisirs';

  @override
  String get foodBlurb =>
      'Restaurants, brunchs, marchés : la carte gourmande de la ville.';

  @override
  String get foodNoRestaurant => 'Aucun restaurant';

  @override
  String get mapNearestRestaurant => 'Restaurant le plus proche';

  @override
  String get resErrDate => 'Choisis une date';

  @override
  String get resErrTime => 'Choisis une heure';

  @override
  String get resErrSignup => 'Termine ton inscription (prénom requis)';

  @override
  String get resSent => 'Demande envoyée. Tu seras notifié dès la réponse.';

  @override
  String get resBook => 'Réserver';

  @override
  String get resPeople => 'Nombre de personnes';

  @override
  String get resPhoneOptional => 'Téléphone (facultatif)';

  @override
  String get resComment => 'Commentaire (allergies, occasion...)';

  @override
  String get resSendRequest => 'Envoyer la demande';

  @override
  String get tripPlanTitle => 'Organiser mon trip';

  @override
  String get tripPlanSubtitle =>
      'Repas et activités, jour par jour, selon votre groupe.';

  @override
  String pvNameAge(String name, int age) {
    return '$name · $age ans';
  }

  @override
  String get tripNoAlternative =>
      'Pas d\'autre lieu disponible pour cette étape';

  @override
  String get tripQWho => 'Vous partez avec qui ?';

  @override
  String get tripQWhoSub => 'On adapte les adresses à votre groupe.';

  @override
  String get tripCouple => 'En couple';

  @override
  String get tripCoupleSub => 'Tables romantiques, sorties à deux';

  @override
  String get tripFamilyKids => 'En famille avec enfants';

  @override
  String get tripFamilyKidsSub => 'Adresses et activités adaptées aux enfants';

  @override
  String get tripFamily => 'En famille';

  @override
  String get tripFriends => 'Entre amis';

  @override
  String get tripFriendsSub =>
      'Tables à partager, activités fun, un verre le soir';

  @override
  String get tripQHowMany => 'Combien êtes-vous ?';

  @override
  String get tripKidsIncluded => 'Enfants compris.';

  @override
  String get tripYouIncluded => 'Vous compris.';

  @override
  String tripPeople(int count) {
    return '$count personnes';
  }

  @override
  String get tripQDuration => 'Vous restez combien de temps ?';

  @override
  String get tripQDurationSub => 'Une feuille de route par jour.';

  @override
  String get tripOneDay => '1 journée';

  @override
  String get tripOneWeek => '1 semaine';

  @override
  String tripDays(int count) {
    return '$count jours';
  }

  @override
  String get tripWeekend => 'Le week-end';

  @override
  String get tripQMeals => 'Vous mangez dehors quand ?';

  @override
  String get tripQMealsSub => 'Touchez pour cocher ou décocher.';

  @override
  String get tripMorning => 'Le matin';

  @override
  String get tripMorningSub => 'Brunch, salon de thé';

  @override
  String get tripNoon => 'Le midi';

  @override
  String get tripNoonSub => 'Déjeuner';

  @override
  String get tripEvening => 'Le soir';

  @override
  String get tripEveningSub => 'Dîner';

  @override
  String get tripQActivities => 'Voulez-vous des activités ?';

  @override
  String get tripQActivitiesSubKids =>
      'Sorties pour petits et grands entre les repas.';

  @override
  String get tripQActivitiesSub => 'Sorties et visites entre les repas.';

  @override
  String get tripYesActivities => 'Oui, des activités';

  @override
  String get tripYesActivitiesSub => 'Une le matin, une l\'après-midi';

  @override
  String get tripNoActivities => 'Non, juste les repas';

  @override
  String get tripQNight => 'Et la soirée ?';

  @override
  String get tripQNightSub => 'Après le dîner, dans le même quartier.';

  @override
  String get tripNightBar => 'Un verre en bar';

  @override
  String get tripNightBarSub => 'Bar à cocktails, pub, bar de nuit';

  @override
  String get tripNightClub => 'Bar puis discothèque';

  @override
  String get tripNightClubSub => 'Pour finir la nuit en club';

  @override
  String get tripNightNone => 'Pas de sortie';

  @override
  String get tripQMusic => 'Quelle musique en discothèque ?';

  @override
  String get tripQMusicSub =>
      'Plusieurs choix possibles. On choisit le club selon vos goûts.';

  @override
  String get tripMusicElectro => 'Électro / Techno';

  @override
  String get tripMusicElectroSub => 'House, techno, électro';

  @override
  String get tripMusicHiphop => 'Hip-hop / R&B / Afro';

  @override
  String get tripMusicHiphopSub => 'Rap, R&B, afrobeats, dancehall';

  @override
  String get tripMusicLatino => 'Latino / Reggaeton';

  @override
  String get tripMusicLatinoSub => 'Reggaeton, salsa, bachata';

  @override
  String get tripMusicGeneral => 'Généraliste / Hits';

  @override
  String get tripMusicGeneralSub => 'Tubes du moment, années 80 à 2000';

  @override
  String get tripMusicRock => 'Rock / Indie';

  @override
  String get tripMusicRockSub => 'Rock, indie, pop-rock';

  @override
  String get tripPickOne =>
      'Choisissez au moins un repas, une activité ou une sortie.';

  @override
  String get tripSeePlan => 'Voir ma feuille de route';

  @override
  String tripNotEnough(String ville) {
    return 'Pas encore assez d\'adresses à $ville pour composer un trip. Revenez bientôt !';
  }

  @override
  String tripYourTrip(String ville) {
    return 'Votre trip à $ville';
  }

  @override
  String tripSummary(String group, int people, String duration) {
    return '$group · $people pers. · $duration';
  }

  @override
  String get tripTapHint =>
      'Touchez « Infos » pour voir ce qu\'il y a à voir et à faire.';

  @override
  String get tripOtherProposal => 'Autre proposition';

  @override
  String get tripYourDay => 'Votre journée';

  @override
  String tripDay(int n) {
    return 'Jour $n';
  }

  @override
  String get tripDayRoute => 'Itinéraire du jour';

  @override
  String get tripNoMoreForDay => 'Plus d\'adresses disponibles pour ce jour.';

  @override
  String tripWalkMinutes(int min) {
    return 'à $min min à pied de l\'étape précédente';
  }

  @override
  String tripKmFrom(String km) {
    return 'à $km km de l\'étape précédente';
  }

  @override
  String get tripPartner => '⭐ Partenaire';

  @override
  String tripBookingAdvised(int count) {
    return 'Réservation conseillée pour $count';
  }

  @override
  String get tripInfos => 'Infos';

  @override
  String get tripChange => 'Changer';

  @override
  String get tripSlotBreakfast => 'Petit-déjeuner';

  @override
  String get tripSlotMorning => 'Activité du matin';

  @override
  String get tripSlotLunch => 'Déjeuner';

  @override
  String get tripSlotAfternoon => 'Activité de l\'après-midi';

  @override
  String get tripSlotDinner => 'Dîner';

  @override
  String get tripSlotDrink => 'Un verre en bar';

  @override
  String get tripSlotClub => 'Fin de soirée en discothèque';

  @override
  String get tripMusicAny => 'Peu importe';

  @override
  String get tqQWho => 'Tu sors avec qui ?';

  @override
  String get tqQWhoSub => 'On adapte les idées à ta soirée.';

  @override
  String get tqSolo => 'Solo';

  @override
  String get tqSoloSub => 'Juste moi';

  @override
  String get tqCouple => 'En couple';

  @override
  String get tqCoupleSub => 'Une soirée à deux';

  @override
  String get tqFriends => 'Entre amis';

  @override
  String get tqFriendsSub => 'En bande';

  @override
  String get tqFamily => 'En famille';

  @override
  String get tqFamilySub => 'Avec les enfants';

  @override
  String get tqQWhat => 'Envie de quoi ?';

  @override
  String get tqQWhatSub => 'Plusieurs choix possibles.';

  @override
  String get tqConcert => 'Un concert';

  @override
  String get tqConcertSub => 'Du live ce soir';

  @override
  String get tqParty => 'Une soirée';

  @override
  String get tqPartySub => 'Club, DJ, danser';

  @override
  String get tqCocktail => 'Boire un cocktail';

  @override
  String get tqCocktailSub => 'Bars à cocktails et bars de nuit';

  @override
  String get tqWalk => 'Se promener';

  @override
  String get tqWalkSub => 'Balades du soir dans la ville';

  @override
  String get tqActivity => 'Une activité nocturne';

  @override
  String get tqActivitySub => 'Escape game, bowling, cinéma…';

  @override
  String get tqShow => 'Un spectacle';

  @override
  String get tqShowSub => 'Théâtre, humour, danse';

  @override
  String get tqQWhen => 'Quand ?';

  @override
  String get tqQWhenSub => 'On cherche ce qui colle à ton horaire.';

  @override
  String get tqNow => 'Maintenant';

  @override
  String get tqNowSub => 'Dans les 2 prochaines heures';

  @override
  String get tqAfterDinner => 'Après dîner';

  @override
  String get tqAfterDinnerSub => 'Entre 20 h et 22 h 30';

  @override
  String get tqLate => 'Tard dans la nuit';

  @override
  String get tqLateSub => 'À partir de 22 h';

  @override
  String get tqSeeIdeas => 'Voir mes idées';

  @override
  String tqYourEvening(String ville) {
    return 'Ta soirée à $ville';
  }

  @override
  String get tqEventsTonight => 'Ce soir';

  @override
  String get tqEventsOtherTime => 'Rien à cette heure-là, mais ce soir :';

  @override
  String get tqPlaces => 'Où aller';

  @override
  String tqNothing(String ville) {
    return 'Rien trouvé pour ça ce soir à $ville.';
  }

  @override
  String get tqSeeAllEvents => 'Voir tous les events de ce soir';

  @override
  String tqStartAt(String lieu) {
    return 'Départ : $lieu';
  }

  @override
  String get tqGoThere => 'Y aller';

  @override
  String tqMinutes(int n) {
    return '$n min';
  }

  @override
  String get mapPartnerLoadError =>
      'Impossible d\'ouvrir la fiche du partenaire';

  @override
  String cityArrivalTitle(String city) {
    return 'Bienvenue à $city !';
  }

  @override
  String get cityArrivalBody => 'Regarde les bons plans autour de toi';

  @override
  String get cePostalCode => 'Code postal du lieu';

  @override
  String get familyQuizButton => 'Trouver mon activité';

  @override
  String get familyQuizButtonSub =>
      '4 questions et on vous propose des sorties en famille';

  @override
  String get fqQAge => 'Quel âge ont les enfants ?';

  @override
  String get fqQAgeSub => 'Plusieurs choix possibles.';

  @override
  String get fqAgeBaby => '0 à 3 ans';

  @override
  String get fqAgeBabySub => 'Les tout-petits';

  @override
  String get fqAgeSmall => '3 à 6 ans';

  @override
  String get fqAgeSmallSub => 'L\'âge de la maternelle';

  @override
  String get fqAgeKids => '6 à 10 ans';

  @override
  String get fqAgeKidsSub => 'L\'âge du primaire';

  @override
  String get fqAgeTeens => '10 ans et plus';

  @override
  String get fqAgeTeensSub => 'Préados et ados';

  @override
  String get fqQWhat => 'Vous avez envie de quoi ?';

  @override
  String get fqMove => 'Se défouler';

  @override
  String get fqMoveSub => 'Jeux, laser game, accrobranche, bowling';

  @override
  String get fqAnimals => 'Animaux et nature';

  @override
  String get fqAnimalsSub => 'Zoo, ferme, parcs, balades';

  @override
  String get fqDiscover => 'Découvrir';

  @override
  String get fqDiscoverSub => 'Musées, planétarium, expos';

  @override
  String get fqShow => 'Spectacle et ciné';

  @override
  String get fqShowSub => 'Théâtre, contes, cirque, cinéma';

  @override
  String get fqWater => 'Activité aquatique';

  @override
  String get fqWaterSub => 'Piscine, centre aquatique, aquarium';

  @override
  String get fqCreative => 'Atelier créatif';

  @override
  String get fqCreativeSub => 'Bricolage, cuisine, arts plastiques';

  @override
  String get fqQWhere => 'Dedans ou dehors ?';

  @override
  String get fqQWhereSub => 'Selon la météo et l\'énergie du jour.';

  @override
  String get fqIndoor => 'À l\'intérieur';

  @override
  String get fqIndoorSub => 'Au chaud ou à l\'abri';

  @override
  String get fqOutdoor => 'En plein air';

  @override
  String get fqOutdoorSub => 'Prendre l\'air';

  @override
  String get fqAnywhere => 'Peu importe';

  @override
  String get fqAnywhereSub => 'On vous propose tout';

  @override
  String get fqQWhen => 'C\'est pour quand ?';

  @override
  String get fqQWhenSub => 'On cherche aussi les events du moment.';

  @override
  String get fqToday => 'Aujourd\'hui';

  @override
  String get fqTodaySub => 'Pour une sortie tout de suite';

  @override
  String get fqWeekend => 'Ce week-end';

  @override
  String get fqWeekendSub => 'Samedi et dimanche';

  @override
  String get fqWeek => 'Cette semaine';

  @override
  String get fqWeekSub => 'Les 7 prochains jours';

  @override
  String get fqEvents => 'Events du moment';

  @override
  String get fqPlaces => 'Lieux à essayer';

  @override
  String get fqSeeCalendar => 'Voir tout l\'agenda famille';

  @override
  String fqResultsTitle(String ville) {
    return 'Vos idées en famille à $ville';
  }

  @override
  String fqNothing(String ville) {
    return 'Rien pour cette envie à $ville pour l\'instant.';
  }

  @override
  String get nightFindParty => 'Trouver ma soirée';

  @override
  String get nightPartySoirees => 'Soirées';

  @override
  String get nightPartyConcerts => 'Concerts';

  @override
  String nightPartyEmpty(String ville) {
    return 'Aucune soirée ni aucun concert à venir à $ville pour l\'instant.';
  }

  @override
  String get npqQWho => 'Tu sors avec qui ?';

  @override
  String get npqQWhoSub => 'On adapte les lieux à ta soirée.';

  @override
  String get npqSolo => 'Solo';

  @override
  String get npqSoloSub => 'Envie de faire des rencontres';

  @override
  String get npqCouple => 'En couple';

  @override
  String get npqCoupleSub => 'Un date, un verre à deux';

  @override
  String get npqFriends => 'Entre amis';

  @override
  String get npqFriendsSub => 'Une soirée entre potes';

  @override
  String get npqGang => 'En grosse bande';

  @override
  String get npqGangSub => 'Anniversaire, EVJF, EVG…';

  @override
  String get npqQAge => 'Tu as quel âge ?';

  @override
  String get npqQAgeSub => 'Certains lieux visent une tranche d\'âge.';

  @override
  String get npqUnder25 => 'Moins de 25 ans';

  @override
  String get npqUnder25Sub => '18 à 24 ans';

  @override
  String get npqOver25 => '25 ans et plus';

  @override
  String get npqOver25Sub => 'Des lieux pour les plus de 25 ans';

  @override
  String get npqQVibe => 'Quelle ambiance ?';

  @override
  String get npqQVibeSub => 'Plusieurs choix possibles.';

  @override
  String get npqVerre => 'Un verre au calme';

  @override
  String get npqVerreSub => 'Bars à cocktails, pubs, bars à vin';

  @override
  String get npqBar => 'Un bar qui bouge';

  @override
  String get npqBarSub => 'Bars de nuit, ambiance festive';

  @override
  String get npqDance => 'Danser';

  @override
  String get npqDanceSub => 'Clubs et discothèques';

  @override
  String get npqConcert => 'Un concert';

  @override
  String get npqConcertSub => 'Live et salles de concert';

  @override
  String get npqTheme => 'Une soirée à thème';

  @override
  String get npqThemeSub => 'Afterworks, soirées spéciales, karaokés';

  @override
  String get npqQMusic => 'Quelle musique ?';

  @override
  String get npqQMusicSub =>
      'Plusieurs choix possibles. Sans choix, on te propose de tout.';

  @override
  String get npqAnyMusic => 'Peu importe';

  @override
  String get npqQWhen => 'C\'est pour quand ?';

  @override
  String get npqQWhenSub => 'On te montre les soirées de la période.';

  @override
  String get npqTonight => 'Ce soir';

  @override
  String get npqTomorrow => 'Demain soir';

  @override
  String get npqWeekend => 'Ce week-end';

  @override
  String get npqWeekendSub => 'Vendredi, samedi et dimanche';

  @override
  String get npqQLate => 'Jusqu\'à quelle heure ?';

  @override
  String get npqQLateSub =>
      'On privilégie les lieux qui ferment à cette heure-là.';

  @override
  String get npqEarly => 'Pas trop tard';

  @override
  String get npqEarlySub => 'Rentrer vers minuit, 1 h';

  @override
  String get npqTwo => 'Jusqu\'à 2 h';

  @override
  String get npqTwoSub => 'La soirée classique';

  @override
  String get npqAllNight => 'Toute la nuit';

  @override
  String get npqAllNightSub => 'Jusqu\'au petit matin';

  @override
  String npqResults(String ville) {
    return 'Ta soirée à $ville';
  }

  @override
  String get npqPlaces => 'Les établissements';

  @override
  String get npqEvents => 'Les soirées de la période';

  @override
  String npqNothing(String ville) {
    return 'Rien pour cette ambiance à $ville pour le moment.';
  }

  @override
  String get npqSeeAll => 'Voir toutes les soirées et concerts';

  @override
  String get npqAllTonight => 'Toutes les soirées de ce soir';

  @override
  String get npqAllTomorrow => 'Toutes les soirées de demain soir';

  @override
  String get npqAllWeekend => 'Toutes les soirées du week-end';

  @override
  String npqAllNone(String ville) {
    return 'Aucune soirée annoncée pour cette période à $ville.';
  }
}
