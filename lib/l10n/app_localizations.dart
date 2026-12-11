import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Da Vinci Sense'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Observe. Think. Discover.'**
  String get tagline;

  /// No description provided for @hubQuickPlay.
  ///
  /// In en, this message translates to:
  /// **'Quick Play'**
  String get hubQuickPlay;

  /// No description provided for @hubChronicle.
  ///
  /// In en, this message translates to:
  /// **'Chronicle'**
  String get hubChronicle;

  /// No description provided for @hubInfinitum.
  ///
  /// In en, this message translates to:
  /// **'Infinitum & Trials'**
  String get hubInfinitum;

  /// No description provided for @hubMyMind.
  ///
  /// In en, this message translates to:
  /// **'My Mind & Archive'**
  String get hubMyMind;

  /// No description provided for @currencyInsight.
  ///
  /// In en, this message translates to:
  /// **'Insight'**
  String get currencyInsight;

  /// No description provided for @codexLabel.
  ///
  /// In en, this message translates to:
  /// **'Codex'**
  String get codexLabel;

  /// No description provided for @sealLabel.
  ///
  /// In en, this message translates to:
  /// **'Seal'**
  String get sealLabel;

  /// No description provided for @lostManuscript.
  ///
  /// In en, this message translates to:
  /// **'The Lost Manuscript'**
  String get lostManuscript;

  /// No description provided for @finalEnigma.
  ///
  /// In en, this message translates to:
  /// **'Final Enigma'**
  String get finalEnigma;

  /// No description provided for @geometriaMentis.
  ///
  /// In en, this message translates to:
  /// **'Geometria Mentis'**
  String get geometriaMentis;

  /// No description provided for @theAtelier.
  ///
  /// In en, this message translates to:
  /// **'The Atelier'**
  String get theAtelier;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @freeHint.
  ///
  /// In en, this message translates to:
  /// **'Free Hint'**
  String get freeHint;

  /// No description provided for @emergencySkip.
  ///
  /// In en, this message translates to:
  /// **'Skip Experiment'**
  String get emergencySkip;

  /// No description provided for @todaysStudy.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Study'**
  String get todaysStudy;

  /// No description provided for @mixedDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Mixed\nDiscovery'**
  String get mixedDiscovery;

  /// No description provided for @nineVisualLaws.
  ///
  /// In en, this message translates to:
  /// **'Nine visual laws, waiting in quiet sequence.'**
  String get nineVisualLaws;

  /// No description provided for @actionBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get actionBegin;

  /// No description provided for @tapToEnterStudy.
  ///
  /// In en, this message translates to:
  /// **'Tap to enter\nthe study'**
  String get tapToEnterStudy;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @musicLabel.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get musicLabel;

  /// No description provided for @sfxLabel.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get sfxLabel;

  /// No description provided for @hapticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get hapticsLabel;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get actionLeave;

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @discoveryComplete.
  ///
  /// In en, this message translates to:
  /// **'Discovery Complete'**
  String get discoveryComplete;

  /// No description provided for @solutionRevealed.
  ///
  /// In en, this message translates to:
  /// **'Solution Revealed'**
  String get solutionRevealed;

  /// No description provided for @nextExperiment.
  ///
  /// In en, this message translates to:
  /// **'Next Experiment'**
  String get nextExperiment;

  /// No description provided for @doneAndReturn.
  ///
  /// In en, this message translates to:
  /// **'Done & Return'**
  String get doneAndReturn;

  /// No description provided for @backToHub.
  ///
  /// In en, this message translates to:
  /// **'Back to Hub'**
  String get backToHub;

  /// No description provided for @almanacTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily & Weekly'**
  String get almanacTitle;

  /// No description provided for @sealsAndFolios.
  ///
  /// In en, this message translates to:
  /// **'Seals & Folios'**
  String get sealsAndFolios;

  /// No description provided for @ascendPath.
  ///
  /// In en, this message translates to:
  /// **'Ascend I -> XXI'**
  String get ascendPath;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'pt',
    'ru',
    'tr',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
