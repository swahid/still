import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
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
/// import 'gen_l10n/app_localizations.dart';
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
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Still'**
  String get appTitle;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'good morning.'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'good afternoon.'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'good evening.'**
  String get goodEvening;

  /// No description provided for @goodNight.
  ///
  /// In en, this message translates to:
  /// **'good night.'**
  String get goodNight;

  /// No description provided for @stillMorning.
  ///
  /// In en, this message translates to:
  /// **'the world wakes up.'**
  String get stillMorning;

  /// No description provided for @stillAfternoon.
  ///
  /// In en, this message translates to:
  /// **'find your center.'**
  String get stillAfternoon;

  /// No description provided for @stillEvening.
  ///
  /// In en, this message translates to:
  /// **'the light fades.'**
  String get stillEvening;

  /// No description provided for @stillNight.
  ///
  /// In en, this message translates to:
  /// **'rest is a habit.'**
  String get stillNight;

  /// No description provided for @newStack.
  ///
  /// In en, this message translates to:
  /// **'new stack.'**
  String get newStack;

  /// No description provided for @editStack.
  ///
  /// In en, this message translates to:
  /// **'edit stack.'**
  String get editStack;

  /// No description provided for @afterI.
  ///
  /// In en, this message translates to:
  /// **'After I...'**
  String get afterI;

  /// No description provided for @iWill.
  ///
  /// In en, this message translates to:
  /// **'I will...'**
  String get iWill;

  /// No description provided for @triggerHint.
  ///
  /// In en, this message translates to:
  /// **'pour my tea'**
  String get triggerHint;

  /// No description provided for @actionHint.
  ///
  /// In en, this message translates to:
  /// **'meditate for 2 minutes'**
  String get actionHint;

  /// No description provided for @saveStack.
  ///
  /// In en, this message translates to:
  /// **'Save Stack'**
  String get saveStack;

  /// No description provided for @updateStack.
  ///
  /// In en, this message translates to:
  /// **'Update Stack'**
  String get updateStack;

  /// No description provided for @stackRemoved.
  ///
  /// In en, this message translates to:
  /// **'stack removed.'**
  String get stackRemoved;

  /// No description provided for @stackCompleted.
  ///
  /// In en, this message translates to:
  /// **'stack completed.'**
  String get stackCompleted;

  /// Template for displaying the trigger in habit card
  ///
  /// In en, this message translates to:
  /// **'After I {trigger}...'**
  String afterITemplate(String trigger);

  /// Template for displaying the action in habit card
  ///
  /// In en, this message translates to:
  /// **'I will {action}'**
  String iWillTemplate(String action);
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
      <String>['en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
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
