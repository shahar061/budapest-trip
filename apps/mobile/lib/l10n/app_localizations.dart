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

  /// No description provided for @deleteTrip.
  ///
  /// In he, this message translates to:
  /// **'מחיקת הטיול'**
  String get deleteTrip;

  /// No description provided for @deleteTripHint.
  ///
  /// In he, this message translates to:
  /// **'אפשר לשחזר תוך 30 יום'**
  String get deleteTripHint;

  /// No description provided for @deleteTripTitle.
  ///
  /// In he, this message translates to:
  /// **'למחוק את {name}?'**
  String deleteTripTitle(String name);

  /// No description provided for @deleteTripBody.
  ///
  /// In he, this message translates to:
  /// **'הטיול ייעלם לך ולכל מי שמוזמן אליו. אפשר לשחזר אותו מ״נמחקו לאחרונה״ במשך 30 יום, ואחרי זה הוא נמחק לגמרי, כולל המסמכים והסרטונים.'**
  String get deleteTripBody;

  /// No description provided for @leaveTrip.
  ///
  /// In he, this message translates to:
  /// **'עזיבת הטיול'**
  String get leaveTrip;

  /// No description provided for @leaveTripHint.
  ///
  /// In he, this message translates to:
  /// **'הטיול יישאר לשאר המשתתפים'**
  String get leaveTripHint;

  /// No description provided for @leaveTripTitle.
  ///
  /// In he, this message translates to:
  /// **'לעזוב את {name}?'**
  String leaveTripTitle(String name);

  /// No description provided for @leaveTripBody.
  ///
  /// In he, this message translates to:
  /// **'הטיול יישאר כמו שהוא לכל השאר. כדי לחזור אליו, מישהו מהטיול יצטרך להזמין אותך שוב.'**
  String get leaveTripBody;

  /// No description provided for @cancel.
  ///
  /// In he, this message translates to:
  /// **'ביטול'**
  String get cancel;

  /// No description provided for @undo.
  ///
  /// In he, this message translates to:
  /// **'ביטול'**
  String get undo;

  /// No description provided for @tripDeleted.
  ///
  /// In he, this message translates to:
  /// **'הטיול ״{name}״ נמחק'**
  String tripDeleted(String name);

  /// No description provided for @tripLeft.
  ///
  /// In he, this message translates to:
  /// **'עזבת את ״{name}״'**
  String tripLeft(String name);

  /// No description provided for @tripRemoveFailed.
  ///
  /// In he, this message translates to:
  /// **'זה לא הצליח. בדקו את החיבור ונסו שוב.'**
  String get tripRemoveFailed;

  /// No description provided for @recentlyDeleted.
  ///
  /// In he, this message translates to:
  /// **'נמחקו לאחרונה'**
  String get recentlyDeleted;

  /// No description provided for @recentlyDeletedCount.
  ///
  /// In he, this message translates to:
  /// **'נמחקו לאחרונה ({count})'**
  String recentlyDeletedCount(int count);

  /// No description provided for @recentlyDeletedIntro.
  ///
  /// In he, this message translates to:
  /// **'טיולים שמחקת נשמרים כאן 30 יום. שחזור מחזיר את הטיול לכל מי שהיה בו, עם כל מה שהיה בו.'**
  String get recentlyDeletedIntro;

  /// No description provided for @recentlyDeletedEmpty.
  ///
  /// In he, this message translates to:
  /// **'אין כאן כלום. טיולים שנמחקו מופיעים כאן במשך 30 יום.'**
  String get recentlyDeletedEmpty;

  /// No description provided for @recentlyDeletedCreatorOnly.
  ///
  /// In he, this message translates to:
  /// **'רק מי שיצר את הטיול רואה אותו כאן ויכול לשחזר אותו.'**
  String get recentlyDeletedCreatorOnly;

  /// No description provided for @restore.
  ///
  /// In he, this message translates to:
  /// **'שחזור'**
  String get restore;

  /// No description provided for @deletedAgo.
  ///
  /// In he, this message translates to:
  /// **'{days, plural, =0{נמחק היום} =1{נמחק אתמול} other{נמחק לפני {days} ימים}}'**
  String deletedAgo(int days);

  /// No description provided for @daysLeft.
  ///
  /// In he, this message translates to:
  /// **'{days, plural, =1{נשאר יום אחד} other{נשארו {days} ימים}}'**
  String daysLeft(int days);

  /// No description provided for @noteNew.
  ///
  /// In he, this message translates to:
  /// **'הערה חדשה'**
  String get noteNew;

  /// No description provided for @noteEdit.
  ///
  /// In he, this message translates to:
  /// **'עריכת הערה'**
  String get noteEdit;

  /// No description provided for @noteText.
  ///
  /// In he, this message translates to:
  /// **'מה התוכנית?'**
  String get noteText;

  /// No description provided for @noteHint.
  ///
  /// In he, this message translates to:
  /// **'למשל: שופינג במרכז'**
  String get noteHint;

  /// No description provided for @noteDay.
  ///
  /// In he, this message translates to:
  /// **'באיזה יום?'**
  String get noteDay;

  /// No description provided for @noteWhen.
  ///
  /// In he, this message translates to:
  /// **'מתי?'**
  String get noteWhen;

  /// No description provided for @noteNoTime.
  ///
  /// In he, this message translates to:
  /// **'בלי שעה'**
  String get noteNoTime;

  /// No description provided for @noteFrom.
  ///
  /// In he, this message translates to:
  /// **'משעה'**
  String get noteFrom;

  /// No description provided for @noteTo.
  ///
  /// In he, this message translates to:
  /// **'עד שעה (לא חובה)'**
  String get noteTo;

  /// No description provided for @noteDetails.
  ///
  /// In he, this message translates to:
  /// **'פרטים (לא חובה)'**
  String get noteDetails;

  /// No description provided for @noteAdd.
  ///
  /// In he, this message translates to:
  /// **'הוספה ליום {day}'**
  String noteAdd(int day);

  /// No description provided for @noteSave.
  ///
  /// In he, this message translates to:
  /// **'שמירה'**
  String get noteSave;

  /// No description provided for @noteSaving.
  ///
  /// In he, this message translates to:
  /// **'שומרים…'**
  String get noteSaving;

  /// No description provided for @noteDelete.
  ///
  /// In he, this message translates to:
  /// **'מחיקה'**
  String get noteDelete;

  /// No description provided for @noteNeedsText.
  ///
  /// In he, this message translates to:
  /// **'צריך לכתוב משהו.'**
  String get noteNeedsText;

  /// No description provided for @noteBadEnd.
  ///
  /// In he, this message translates to:
  /// **'שעת הסיום צריכה להיות אחרי ההתחלה.'**
  String get noteBadEnd;

  /// No description provided for @noteFailed.
  ///
  /// In he, this message translates to:
  /// **'ההערה לא נשמרה. בדקו את החיבור ונסו שוב.'**
  String get noteFailed;

  /// No description provided for @noteDeleteFailed.
  ///
  /// In he, this message translates to:
  /// **'ההערה לא נמחקה. בדקו את החיבור ונסו שוב.'**
  String get noteDeleteFailed;

  /// No description provided for @noteDayChip.
  ///
  /// In he, this message translates to:
  /// **'יום {day} · {date}'**
  String noteDayChip(int day, String date);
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
