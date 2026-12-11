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

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get actionStart;

  /// No description provided for @actionPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get actionPlay;

  /// No description provided for @actionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;

  /// No description provided for @actionRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get actionRead;

  /// No description provided for @actionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get actionOpen;

  /// No description provided for @labelOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get labelOn;

  /// No description provided for @labelOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get labelOff;

  /// No description provided for @navAtelier.
  ///
  /// In en, this message translates to:
  /// **'Atelier'**
  String get navAtelier;

  /// No description provided for @navArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get navArchive;

  /// No description provided for @navSanctuary.
  ///
  /// In en, this message translates to:
  /// **'Sanctuary'**
  String get navSanctuary;

  /// No description provided for @navCompendium.
  ///
  /// In en, this message translates to:
  /// **'Compendium'**
  String get navCompendium;

  /// No description provided for @navStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get navStudio;

  /// No description provided for @navPatronage.
  ///
  /// In en, this message translates to:
  /// **'Patronage'**
  String get navPatronage;

  /// No description provided for @settingsAmbient.
  ///
  /// In en, this message translates to:
  /// **'Ambient Chamber'**
  String get settingsAmbient;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Paper & Ink Theme'**
  String get settingsTheme;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTerms;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support & FAQ'**
  String get settingsSupport;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About & Credits'**
  String get settingsAbout;

  /// No description provided for @settingsConsent.
  ///
  /// In en, this message translates to:
  /// **'Ad & Privacy Consent'**
  String get settingsConsent;

  /// No description provided for @settingsResetProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset Progress'**
  String get settingsResetProgress;

  /// No description provided for @mindUndiscovered.
  ///
  /// In en, this message translates to:
  /// **'Undiscovered Mind'**
  String get mindUndiscovered;

  /// No description provided for @mindAwakening.
  ///
  /// In en, this message translates to:
  /// **'Awakening Mind'**
  String get mindAwakening;

  /// No description provided for @mindHarmonized.
  ///
  /// In en, this message translates to:
  /// **'Harmonized Mind'**
  String get mindHarmonized;

  /// No description provided for @mindAwakeningSilence.
  ///
  /// In en, this message translates to:
  /// **'Awakening in Silence'**
  String get mindAwakeningSilence;

  /// No description provided for @mindPortraitLink.
  ///
  /// In en, this message translates to:
  /// **'Personal Mind Portrait'**
  String get mindPortraitLink;

  /// No description provided for @mindTwentyFour.
  ///
  /// In en, this message translates to:
  /// **'24 Minds'**
  String get mindTwentyFour;

  /// No description provided for @atelierTwentyFourThemes.
  ///
  /// In en, this message translates to:
  /// **'24 Themes'**
  String get atelierTwentyFourThemes;

  /// No description provided for @chronicleAct1.
  ///
  /// In en, this message translates to:
  /// **'Act I · The Awakening'**
  String get chronicleAct1;

  /// No description provided for @chronicleAct2.
  ///
  /// In en, this message translates to:
  /// **'Act II · The Enlightenment'**
  String get chronicleAct2;

  /// No description provided for @chronicleAct3.
  ///
  /// In en, this message translates to:
  /// **'Act III · The Transcendence'**
  String get chronicleAct3;

  /// No description provided for @chronicleLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get chronicleLocked;

  /// No description provided for @chronicleUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get chronicleUnlocked;

  /// No description provided for @infinitumZen.
  ///
  /// In en, this message translates to:
  /// **'Zen Mode'**
  String get infinitumZen;

  /// No description provided for @infinitumEndless.
  ///
  /// In en, this message translates to:
  /// **'Endless Mode'**
  String get infinitumEndless;

  /// No description provided for @infinitumMadness.
  ///
  /// In en, this message translates to:
  /// **'Brain Madness'**
  String get infinitumMadness;

  /// No description provided for @infinitumTrials.
  ///
  /// In en, this message translates to:
  /// **'Mastery Trials'**
  String get infinitumTrials;

  /// No description provided for @infinitumChallengeCode.
  ///
  /// In en, this message translates to:
  /// **'Challenge Code'**
  String get infinitumChallengeCode;

  /// No description provided for @infinitumDuel.
  ///
  /// In en, this message translates to:
  /// **'Pass & Play Duel'**
  String get infinitumDuel;

  /// No description provided for @playerHint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get playerHint;

  /// No description provided for @playerSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get playerSkip;

  /// No description provided for @playerTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Observe again, quietly.'**
  String get playerTryAgain;

  /// No description provided for @playerTapConfirm.
  ///
  /// In en, this message translates to:
  /// **'Tap once more to seal your answer.'**
  String get playerTapConfirm;

  /// No description provided for @playerSelectPair.
  ///
  /// In en, this message translates to:
  /// **'Select two matching tiles.'**
  String get playerSelectPair;

  /// No description provided for @almanacDailySun.
  ///
  /// In en, this message translates to:
  /// **'Daily Sun'**
  String get almanacDailySun;

  /// No description provided for @almanacWeeklyStudy.
  ///
  /// In en, this message translates to:
  /// **'Weekly Grand Study'**
  String get almanacWeeklyStudy;

  /// No description provided for @almanacStreakShield.
  ///
  /// In en, this message translates to:
  /// **'Streak Shield'**
  String get almanacStreakShield;

  /// No description provided for @ftueEnterAtelier.
  ///
  /// In en, this message translates to:
  /// **'Enter the Atelier'**
  String get ftueEnterAtelier;

  /// No description provided for @ftueWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the Atelier'**
  String get ftueWelcome;

  /// No description provided for @duelTitle.
  ///
  /// In en, this message translates to:
  /// **'Pass & Play Duel'**
  String get duelTitle;

  /// No description provided for @duelPlayer1.
  ///
  /// In en, this message translates to:
  /// **'Scholar I'**
  String get duelPlayer1;

  /// No description provided for @duelPlayer2.
  ///
  /// In en, this message translates to:
  /// **'Scholar II'**
  String get duelPlayer2;

  /// No description provided for @duelDraw.
  ///
  /// In en, this message translates to:
  /// **'An Equal Mind Draw'**
  String get duelDraw;

  /// No description provided for @challengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Challenge Code'**
  String get challengeTitle;

  /// No description provided for @challengeGenerate.
  ///
  /// In en, this message translates to:
  /// **'Forge Code'**
  String get challengeGenerate;

  /// No description provided for @challengePlay.
  ///
  /// In en, this message translates to:
  /// **'Enter Study'**
  String get challengePlay;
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
