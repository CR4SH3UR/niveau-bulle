import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Bubble Level'**
  String get appTitle;

  /// No description provided for @statusFrozen.
  ///
  /// In en, this message translates to:
  /// **'FROZEN'**
  String get statusFrozen;

  /// No description provided for @statusLevel.
  ///
  /// In en, this message translates to:
  /// **'LEVEL'**
  String get statusLevel;

  /// No description provided for @statusPlumb.
  ///
  /// In en, this message translates to:
  /// **'PLUMB'**
  String get statusPlumb;

  /// No description provided for @statusAdjust.
  ///
  /// In en, this message translates to:
  /// **'ADJUST'**
  String get statusAdjust;

  /// No description provided for @modeFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get modeFlat;

  /// No description provided for @toggleLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get toggleLevel;

  /// No description provided for @togglePlumb.
  ///
  /// In en, this message translates to:
  /// **'Plumb'**
  String get togglePlumb;

  /// No description provided for @subInclination.
  ///
  /// In en, this message translates to:
  /// **'inclination'**
  String get subInclination;

  /// No description provided for @subOffLevel.
  ///
  /// In en, this message translates to:
  /// **'off level'**
  String get subOffLevel;

  /// No description provided for @subPlumb.
  ///
  /// In en, this message translates to:
  /// **'plumb'**
  String get subPlumb;

  /// No description provided for @subOnEdge.
  ///
  /// In en, this message translates to:
  /// **'on edge'**
  String get subOnEdge;

  /// No description provided for @tileLeftRight.
  ///
  /// In en, this message translates to:
  /// **'Left · Right'**
  String get tileLeftRight;

  /// No description provided for @tileFrontBack.
  ///
  /// In en, this message translates to:
  /// **'Front · Back'**
  String get tileFrontBack;

  /// No description provided for @hintLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get hintLevel;

  /// No description provided for @hintPlumb.
  ///
  /// In en, this message translates to:
  /// **'Plumb'**
  String get hintPlumb;

  /// No description provided for @hintCenterBubble.
  ///
  /// In en, this message translates to:
  /// **'Adjust to center the bubble'**
  String get hintCenterBubble;

  /// No description provided for @hintLowerRight.
  ///
  /// In en, this message translates to:
  /// **'Lower the right side'**
  String get hintLowerRight;

  /// No description provided for @hintLowerLeft.
  ///
  /// In en, this message translates to:
  /// **'Lower the left side'**
  String get hintLowerLeft;

  /// No description provided for @saveMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Save measurement'**
  String get saveMeasurement;

  /// No description provided for @measurementSaved.
  ///
  /// In en, this message translates to:
  /// **'Measurement saved'**
  String get measurementSaved;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @calibrate.
  ///
  /// In en, this message translates to:
  /// **'Calibrate'**
  String get calibrate;

  /// No description provided for @freeze.
  ///
  /// In en, this message translates to:
  /// **'Freeze'**
  String get freeze;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @myMeasurements.
  ///
  /// In en, this message translates to:
  /// **'My measurements'**
  String get myMeasurements;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No measurement saved'**
  String get emptyTitle;

  /// No description provided for @emptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap “Save” on the level screen.'**
  String get emptyHint;

  /// No description provided for @dialogName.
  ///
  /// In en, this message translates to:
  /// **'Measurement name'**
  String get dialogName;

  /// No description provided for @dialogHintExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Living room shelf'**
  String get dialogHintExample;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @measurementDeleted.
  ///
  /// In en, this message translates to:
  /// **'Measurement deleted'**
  String get measurementDeleted;

  /// No description provided for @nameIt.
  ///
  /// In en, this message translates to:
  /// **'Name it'**
  String get nameIt;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Precision level in your pocket'**
  String get tagline;

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get guideTitle;

  /// No description provided for @guideFlatTitle.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get guideFlatTitle;

  /// No description provided for @guideFlatBody.
  ///
  /// In en, this message translates to:
  /// **'Lay the phone on a surface — the bubble centers in the bullseye when it\'s level.'**
  String get guideFlatBody;

  /// No description provided for @guideEdgeTitle.
  ///
  /// In en, this message translates to:
  /// **'On edge'**
  String get guideEdgeTitle;

  /// No description provided for @guideEdgeBody.
  ///
  /// In en, this message translates to:
  /// **'Stand the phone on its side: the horizon line shows the tilt. Tap Plumb to check a wall.'**
  String get guideEdgeBody;

  /// No description provided for @guideActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get guideActionsTitle;

  /// No description provided for @guideActionsBody.
  ///
  /// In en, this message translates to:
  /// **'Calibrate to zero on a reference surface, Freeze to hold a reading, Save to your rated history.'**
  String get guideActionsBody;

  /// No description provided for @tipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get tipTitle;

  /// No description provided for @tipBody.
  ///
  /// In en, this message translates to:
  /// **'On a reference you trust, tap Calibrate to zero it, then measure relative to it.'**
  String get tipBody;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @madeWith.
  ///
  /// In en, this message translates to:
  /// **'Made with Flutter'**
  String get madeWith;

  /// No description provided for @madeBy.
  ///
  /// In en, this message translates to:
  /// **'Made by Alexandre Dickie'**
  String get madeBy;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @buyMeCoffee.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get buyMeCoffee;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get openSourceLicenses;

  /// No description provided for @kindFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get kindFlat;

  /// No description provided for @kindPlumb.
  ///
  /// In en, this message translates to:
  /// **'Plumb'**
  String get kindPlumb;

  /// No description provided for @kindLevel.
  ///
  /// In en, this message translates to:
  /// **'Level (edge)'**
  String get kindLevel;

  /// No description provided for @cardFlatValues.
  ///
  /// In en, this message translates to:
  /// **'L·R {roll}   F·B {pitch}'**
  String cardFlatValues(String roll, String pitch);

  /// No description provided for @cardPlumb.
  ///
  /// In en, this message translates to:
  /// **'Plumb deviation'**
  String get cardPlumb;

  /// No description provided for @cardLevel.
  ///
  /// In en, this message translates to:
  /// **'Off level'**
  String get cardLevel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
