// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Bubble Level';

  @override
  String get statusFrozen => 'FROZEN';

  @override
  String get statusLevel => 'LEVEL';

  @override
  String get statusPlumb => 'PLUMB';

  @override
  String get statusAdjust => 'ADJUST';

  @override
  String get modeFlat => 'Flat';

  @override
  String get toggleLevel => 'Level';

  @override
  String get togglePlumb => 'Plumb';

  @override
  String get subInclination => 'inclination';

  @override
  String get subOffLevel => 'off level';

  @override
  String get subPlumb => 'plumb';

  @override
  String get subOnEdge => 'on edge';

  @override
  String get tileLeftRight => 'Left · Right';

  @override
  String get tileFrontBack => 'Front · Back';

  @override
  String get hintLevel => 'Level';

  @override
  String get hintPlumb => 'Plumb';

  @override
  String get hintCenterBubble => 'Adjust to center the bubble';

  @override
  String get hintLowerRight => 'Lower the right side';

  @override
  String get hintLowerLeft => 'Lower the left side';

  @override
  String get saveMeasurement => 'Save measurement';

  @override
  String get measurementSaved => 'Measurement saved';

  @override
  String get rate => 'Rate';

  @override
  String get calibrate => 'Calibrate';

  @override
  String get freeze => 'Freeze';

  @override
  String get resume => 'Resume';

  @override
  String get reset => 'Reset';

  @override
  String get myMeasurements => 'My measurements';

  @override
  String get emptyTitle => 'No measurement saved';

  @override
  String get emptyHint => 'Tap “Save” on the level screen.';

  @override
  String get dialogName => 'Measurement name';

  @override
  String get dialogHintExample => 'e.g. Living room shelf';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get measurementDeleted => 'Measurement deleted';

  @override
  String get nameIt => 'Name it';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get about => 'About';

  @override
  String get tagline => 'Precision level in your pocket';

  @override
  String get guideTitle => 'How it works';

  @override
  String get guideFlatTitle => 'Flat';

  @override
  String get guideFlatBody =>
      'Lay the phone on a surface — the bubble centers in the bullseye when it\'s level.';

  @override
  String get guideEdgeTitle => 'On edge';

  @override
  String get guideEdgeBody =>
      'Stand the phone on its side: the horizon line shows the tilt. Tap Plumb to check a wall.';

  @override
  String get guideActionsTitle => 'Actions';

  @override
  String get guideActionsBody =>
      'Calibrate to zero on a reference surface, Freeze to hold a reading, Save to your rated history.';

  @override
  String get tipTitle => 'Tip';

  @override
  String get tipBody =>
      'On a reference you trust, tap Calibrate to zero it, then measure relative to it.';

  @override
  String get version => 'Version';

  @override
  String get madeWith => 'Made with Flutter';

  @override
  String get madeBy => 'Made by Alexandre Dickie';

  @override
  String get sourceCode => 'Source code';

  @override
  String get buyMeCoffee => 'Buy me a coffee';

  @override
  String get openSourceLicenses => 'Open-source licenses';

  @override
  String get kindFlat => 'Flat';

  @override
  String get kindPlumb => 'Plumb';

  @override
  String get kindLevel => 'Level (edge)';

  @override
  String cardFlatValues(String roll, String pitch) {
    return 'L·R $roll   F·B $pitch';
  }

  @override
  String get cardPlumb => 'Plumb deviation';

  @override
  String get cardLevel => 'Off level';
}
