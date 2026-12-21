import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_he.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('he'),
  ];

  /// No description provided for @appName.
  ///
  /// In he, this message translates to:
  /// **'הטיולים שלנו'**
  String get appName;

  /// No description provided for @signInPitch.
  ///
  /// In he, this message translates to:
  /// **'כל התוכניות, המקומות וההוצאות של הטיול, אצלכם בכיס. גם בלי קליטה.'**
  String get signInPitch;

  /// No description provided for @signInMissingConfig.
  ///
  /// In he, this message translates to:
  /// **'חסרות הגדרות בבנייה: {names}'**
  String signInMissingConfig(String names);

  /// No description provided for @signInApple.
  ///
  /// In he, this message translates to:
  /// **'המשך עם Apple'**
  String get signInApple;

  /// No description provided for @signInGoogle.
  ///
  /// In he, this message translates to:
  /// **'המשך עם Google'**
  String get signInGoogle;

  /// No description provided for @signInInvitedOnly.
  ///
  /// In he, this message translates to:
  /// **'רק מי שהוזמן לטיול רואה אותו'**
  String get signInInvitedOnly;

  /// No description provided for @signInFailed.
  ///
  /// In he, this message translates to:
  /// **'הכניסה נכשלה: {message}'**
  String signInFailed(String message);

  /// No description provided for @tripsComing.
  ///
  /// In he, this message translates to:
  /// **'קרוב'**
  String get tripsComing;

  /// No description provided for @tripsPast.
  ///
  /// In he, this message translates to:
  /// **'היו'**
  String get tripsPast;

  /// No description provided for @newTrip.
  ///
  /// In he, this message translates to:
  /// **'טיול חדש'**
  String get newTrip;

  /// No description provided for @myAccount.
  ///
  /// In he, this message translates to:
  /// **'החשבון שלי'**
  String get myAccount;

  /// No description provided for @signOut.
  ///
  /// In he, this message translates to:
  /// **'התנתקות'**
  String get signOut;

  /// No description provided for @photoCredit.
  ///
  /// In he, this message translates to:
  /// **'צילום'**
  String get photoCredit;

  /// No description provided for @anotherPhoto.
  ///
  /// In he, this message translates to:
  /// **'תמונה אחרת'**
  String get anotherPhoto;

  /// No description provided for @countdownNow.
  ///
  /// In he, this message translates to:
  /// **'עכשיו בטיול'**
  String get countdownNow;

  /// No description provided for @countdownDays.
  ///
  /// In he, this message translates to:
  /// **'{days, plural, =1{מחר יוצאים} other{עוד {days} ימים}}'**
  String countdownDays(int days);

  /// No description provided for @noTripsTitle.
  ///
  /// In he, this message translates to:
  /// **'עוד אין כאן טיולים'**
  String get noTripsTitle;

  /// No description provided for @noTripsBody.
  ///
  /// In he, this message translates to:
  /// **'מתכננים לצאת? צרו טיול חדש והזמינו את מי שמצטרף. הכול נשמר אצל כולם בזמן אמת.'**
  String get noTripsBody;

  /// No description provided for @waitingInviteTitle.
  ///
  /// In he, this message translates to:
  /// **'מחכים להזמנה?'**
  String get waitingInviteTitle;

  /// No description provided for @waitingInviteBody.
  ///
  /// In he, this message translates to:
  /// **'כשמישהו יזמין את המייל שאיתו נכנסתם, הטיול יופיע כאן. משכו למטה כדי לרענן.'**
  String get waitingInviteBody;

  /// No description provided for @tabToday.
  ///
  /// In he, this message translates to:
  /// **'לו״ז'**
  String get tabToday;

  /// No description provided for @tabPool.
  ///
  /// In he, this message translates to:
  /// **'מאגר'**
  String get tabPool;

  /// No description provided for @tabMap.
  ///
  /// In he, this message translates to:
  /// **'מפה'**
  String get tabMap;

  /// No description provided for @tabMore.
  ///
  /// In he, this message translates to:
  /// **'עוד'**
  String get tabMore;

  /// No description provided for @addButton.
  ///
  /// In he, this message translates to:
  /// **'הוספה'**
  String get addButton;

  /// No description provided for @addSheetTitle.
  ///
  /// In he, this message translates to:
  /// **'מה מוסיפים?'**
  String get addSheetTitle;

  /// No description provided for @addLink.
  ///
  /// In he, this message translates to:
  /// **'לינק מטיקטוק, אינסטגרם או כתבה'**
  String get addLink;

  /// No description provided for @addPlace.
  ///
  /// In he, this message translates to:
  /// **'מקום למאגר'**
  String get addPlace;

  /// No description provided for @addExpense.
  ///
  /// In he, this message translates to:
  /// **'הוצאה'**
  String get addExpense;

  /// No description provided for @addDocument.
  ///
  /// In he, this message translates to:
  /// **'מסמך'**
  String get addDocument;

  /// No description provided for @offlineBanner.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור. מוצג המידע השמור בטלפון, והוצאות חדשות יישמרו כשהחיבור יחזור.'**
  String get offlineBanner;

  /// No description provided for @moreChecklist.
  ///
  /// In he, this message translates to:
  /// **'לפני הטיול'**
  String get moreChecklist;

  /// No description provided for @moreImports.
  ///
  /// In he, this message translates to:
  /// **'ייבוא'**
  String get moreImports;

  /// No description provided for @moreStays.
  ///
  /// In he, this message translates to:
  /// **'לינה'**
  String get moreStays;

  /// No description provided for @moreTimeline.
  ///
  /// In he, this message translates to:
  /// **'ציר זמן'**
  String get moreTimeline;

  /// No description provided for @moreExpenses.
  ///
  /// In he, this message translates to:
  /// **'הוצאות'**
  String get moreExpenses;

  /// No description provided for @moreDocuments.
  ///
  /// In he, this message translates to:
  /// **'מסמכים'**
  String get moreDocuments;

  /// No description provided for @moreNotifications.
  ///
  /// In he, this message translates to:
  /// **'התראות'**
  String get moreNotifications;

  /// No description provided for @moreSwitchTrip.
  ///
  /// In he, this message translates to:
  /// **'החלפת טיול'**
  String get moreSwitchTrip;

  /// No description provided for @settings.
  ///
  /// In he, this message translates to:
  /// **'הגדרות'**
  String get settings;

  /// No description provided for @settingsLanguage.
  ///
  /// In he, this message translates to:
  /// **'שפה'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageHint.
  ///
  /// In he, this message translates to:
  /// **'חל על האפליקציה ועל האתר בכל המכשירים שלך.'**
  String get settingsLanguageHint;

  /// No description provided for @settingsLanguageAuto.
  ///
  /// In he, this message translates to:
  /// **'כמו במכשיר'**
  String get settingsLanguageAuto;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In he, this message translates to:
  /// **'לא נשמר בחשבון. ננסה שוב כשיהיה חיבור.'**
  String get settingsSaveFailed;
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
      <String>['en', 'he'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'he':
      return AppLocalizationsHe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
