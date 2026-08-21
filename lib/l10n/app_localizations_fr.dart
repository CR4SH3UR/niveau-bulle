// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Niveau à bulle';

  @override
  String get statusFrozen => 'FIGÉ';

  @override
  String get statusLevel => 'DE NIVEAU';

  @override
  String get statusPlumb => 'D\'APLOMB';

  @override
  String get statusAdjust => 'AJUSTEZ';

  @override
  String get modeFlat => 'À plat';

  @override
  String get toggleLevel => 'Niveau';

  @override
  String get togglePlumb => 'Aplomb';

  @override
  String get subInclination => 'inclinaison';

  @override
  String get subOffLevel => 'écart au niveau';

  @override
  String get subPlumb => 'aplomb';

  @override
  String get subOnEdge => 'sur la tranche';

  @override
  String get tileLeftRight => 'Gauche · Droite';

  @override
  String get tileFrontBack => 'Avant · Arrière';

  @override
  String get hintLevel => 'De niveau';

  @override
  String get hintPlumb => 'D\'aplomb';

  @override
  String get hintCenterBubble => 'Ajustez pour centrer la bulle';

  @override
  String get hintLowerRight => 'Abaisser la droite';

  @override
  String get hintLowerLeft => 'Abaisser la gauche';

  @override
  String get saveMeasurement => 'Enregistrer la mesure';

  @override
  String get measurementSaved => 'Mesure enregistrée';

  @override
  String get rate => 'Noter';

  @override
  String get calibrate => 'Calibrer';

  @override
  String get freeze => 'Figer';

  @override
  String get resume => 'Reprendre';

  @override
  String get reset => 'Réinit.';

  @override
  String get myMeasurements => 'Mes mesures';

  @override
  String get emptyTitle => 'Aucune mesure enregistrée';

  @override
  String get emptyHint => 'Touchez « Enregistrer » sur l\'écran du niveau.';

  @override
  String get dialogName => 'Nom de la mesure';

  @override
  String get dialogHintExample => 'Ex. Étagère salon';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get measurementDeleted => 'Mesure supprimée';

  @override
  String get nameIt => 'Nommer';

  @override
  String get language => 'Langue';

  @override
  String get systemDefault => 'Langue du système';

  @override
  String get about => 'À propos';

  @override
  String get tagline => 'Le niveau de précision dans ta poche';

  @override
  String get guideTitle => 'Comment ça marche';

  @override
  String get guideFlatTitle => 'À plat';

  @override
  String get guideFlatBody =>
      'Pose le téléphone sur une surface — la bulle se centre dans l\'œil-de-bœuf quand c\'est de niveau.';

  @override
  String get guideEdgeTitle => 'Sur la tranche';

  @override
  String get guideEdgeBody =>
      'Mets le téléphone sur la tranche : la ligne d\'horizon montre l\'inclinaison. Touche Aplomb pour un mur.';

  @override
  String get guideActionsTitle => 'Actions';

  @override
  String get guideActionsBody =>
      'Calibre pour mettre à zéro sur une surface de référence, Fige pour retenir une mesure, Enregistre dans ton historique noté.';

  @override
  String get tipTitle => 'Astuce';

  @override
  String get tipBody =>
      'Sur une référence sûre, touche Calibrer pour la mettre à zéro, puis mesure par rapport à elle.';

  @override
  String get version => 'Version';

  @override
  String get madeWith => 'Réalisé avec Flutter';

  @override
  String get madeBy => 'Fait par Alexandre Dickie';

  @override
  String get sourceCode => 'Code source';

  @override
  String get buyMeCoffee => 'Buy me a coffee';

  @override
  String get openSourceLicenses => 'Licences open source';

  @override
  String get kindFlat => 'À plat';

  @override
  String get kindPlumb => 'Aplomb';

  @override
  String get kindLevel => 'Niveau (tranche)';

  @override
  String cardFlatValues(String roll, String pitch) {
    return 'G·D $roll   A·A $pitch';
  }

  @override
  String get cardPlumb => 'Écart d\'aplomb';

  @override
  String get cardLevel => 'Écart au niveau';
}
