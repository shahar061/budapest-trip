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

  /// No description provided for @addToPool.
  ///
  /// In he, this message translates to:
  /// **'הוספה למאגר'**
  String get addToPool;

  /// No description provided for @addLink.
  ///
  /// In he, this message translates to:
  /// **'לינק מטיקטוק, אינסטגרם או כתבה'**
  String get addLink;

  /// No description provided for @addPlace.
  ///
  /// In he, this message translates to:
  /// **'מקום חדש'**
  String get addPlace;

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

  /// No description provided for @tabHome.
  ///
  /// In he, this message translates to:
  /// **'הטיול'**
  String get tabHome;

  /// No description provided for @homeMorning.
  ///
  /// In he, this message translates to:
  /// **'בוקר טוב!'**
  String get homeMorning;

  /// No description provided for @homeEvening.
  ///
  /// In he, this message translates to:
  /// **'ערב טוב'**
  String get homeEvening;

  /// No description provided for @homeSetOff.
  ///
  /// In he, this message translates to:
  /// **'יוצאים לדרך!'**
  String get homeSetOff;

  /// No description provided for @homeDayIn.
  ///
  /// In he, this message translates to:
  /// **'{day} ב{city}'**
  String homeDayIn(String day, String city);

  /// No description provided for @homeDayOf.
  ///
  /// In he, this message translates to:
  /// **'יום {n} מתוך {total}'**
  String homeDayOf(int n, int total);

  /// No description provided for @homeNowUntil.
  ///
  /// In he, this message translates to:
  /// **'עכשיו · עד {time}'**
  String homeNowUntil(String time);

  /// No description provided for @homeNow.
  ///
  /// In he, this message translates to:
  /// **'עכשיו'**
  String get homeNow;

  /// No description provided for @homeNextAt.
  ///
  /// In he, this message translates to:
  /// **'הבא בתור · {time}'**
  String homeNextAt(String time);

  /// No description provided for @homeFirstAt.
  ///
  /// In he, this message translates to:
  /// **'התחנה הראשונה · {time}'**
  String homeFirstAt(String time);

  /// No description provided for @homeNextAnytime.
  ///
  /// In he, this message translates to:
  /// **'הבא ברשימה'**
  String get homeNextAnytime;

  /// No description provided for @homeAnytime.
  ///
  /// In he, this message translates to:
  /// **'מתי שנוח'**
  String get homeAnytime;

  /// No description provided for @homeMinutes.
  ///
  /// In he, this message translates to:
  /// **'{n} דק׳'**
  String homeMinutes(int n);

  /// No description provided for @homeHours.
  ///
  /// In he, this message translates to:
  /// **'{time} שע׳'**
  String homeHours(String time);

  /// No description provided for @homeLeft.
  ///
  /// In he, this message translates to:
  /// **'עוד {time}'**
  String homeLeft(String time);

  /// No description provided for @homeIn.
  ///
  /// In he, this message translates to:
  /// **'בעוד {time}'**
  String homeIn(String time);

  /// No description provided for @homeWalk.
  ///
  /// In he, this message translates to:
  /// **'כ־{n} דק׳ הליכה'**
  String homeWalk(int n);

  /// No description provided for @homeRide.
  ///
  /// In he, this message translates to:
  /// **'כ־{n} דק׳ בתחב״צ'**
  String homeRide(int n);

  /// No description provided for @homeNavigate.
  ///
  /// In he, this message translates to:
  /// **'ניווט'**
  String get homeNavigate;

  /// No description provided for @homeNavigateTo.
  ///
  /// In he, this message translates to:
  /// **'ניווט אל {place}'**
  String homeNavigateTo(String place);

  /// No description provided for @homeDone.
  ///
  /// In he, this message translates to:
  /// **'סיימנו'**
  String get homeDone;

  /// No description provided for @homeMarkedDone.
  ///
  /// In he, this message translates to:
  /// **'״{stop}״ סומן כהושלם'**
  String homeMarkedDone(String stop);

  /// No description provided for @homeDetails.
  ///
  /// In he, this message translates to:
  /// **'פרטים'**
  String get homeDetails;

  /// No description provided for @homeLater.
  ///
  /// In he, this message translates to:
  /// **'אחר כך היום'**
  String get homeLater;

  /// No description provided for @homeFullPlan.
  ///
  /// In he, this message translates to:
  /// **'כל הלו״ז'**
  String get homeFullPlan;

  /// No description provided for @homeMoreStops.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{ועוד תחנה אחת} other{ועוד {n} תחנות}}'**
  String homeMoreStops(int n);

  /// No description provided for @homeDocsToday.
  ///
  /// In he, this message translates to:
  /// **'מסמכים להיום'**
  String get homeDocsToday;

  /// No description provided for @homeAllDocs.
  ///
  /// In he, this message translates to:
  /// **'כל המסמכים'**
  String get homeAllDocs;

  /// No description provided for @homeSpentToday.
  ///
  /// In he, this message translates to:
  /// **'הוצאות היום'**
  String get homeSpentToday;

  /// No description provided for @homeAddExpense.
  ///
  /// In he, this message translates to:
  /// **'הוספת הוצאה'**
  String get homeAddExpense;

  /// No description provided for @homeAbout.
  ///
  /// In he, this message translates to:
  /// **'בערך {amount}'**
  String homeAbout(String amount);

  /// No description provided for @homeTonight.
  ///
  /// In he, this message translates to:
  /// **'הלילה'**
  String get homeTonight;

  /// No description provided for @homeNoHotel.
  ///
  /// In he, this message translates to:
  /// **'אין לינה'**
  String get homeNoHotel;

  /// No description provided for @homeAddHotel.
  ///
  /// In he, this message translates to:
  /// **'הוספת מלון'**
  String get homeAddHotel;

  /// No description provided for @homeBackToHotel.
  ///
  /// In he, this message translates to:
  /// **'חזרה למלון'**
  String get homeBackToHotel;

  /// No description provided for @homeCall.
  ///
  /// In he, this message translates to:
  /// **'התקשרות'**
  String get homeCall;

  /// No description provided for @homeDayDone.
  ///
  /// In he, this message translates to:
  /// **'סיימתם את היום'**
  String get homeDayDone;

  /// No description provided for @homeDayDoneHint.
  ///
  /// In he, this message translates to:
  /// **'כל התחנות של היום מאחוריכם'**
  String get homeDayDoneHint;

  /// No description provided for @homeFreeDay.
  ///
  /// In he, this message translates to:
  /// **'היום פנוי'**
  String get homeFreeDay;

  /// No description provided for @homeFreeDayHint.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =0{אפשר להוסיף מקומות ללו״ז} =1{מקום אחד מחכה במאגר} other{{n} מקומות מחכים במאגר}}'**
  String homeFreeDayHint(int n);

  /// No description provided for @homeOpenPool.
  ///
  /// In he, this message translates to:
  /// **'למאגר'**
  String get homeOpenPool;

  /// No description provided for @homeTomorrow.
  ///
  /// In he, this message translates to:
  /// **'מחר, {day}'**
  String homeTomorrow(String day);

  /// No description provided for @homeTomorrowFree.
  ///
  /// In he, this message translates to:
  /// **'מחר עוד פנוי'**
  String get homeTomorrowFree;

  /// No description provided for @homeBefore.
  ///
  /// In he, this message translates to:
  /// **'לפני הטיול'**
  String get homeBefore;

  /// No description provided for @homeMissing.
  ///
  /// In he, this message translates to:
  /// **'מה עוד חסר'**
  String get homeMissing;

  /// No description provided for @homeNoBed.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{לילה אחד בלי לינה} other{{n} לילות בלי לינה}}'**
  String homeNoBed(int n);

  /// No description provided for @homeEmptyDays.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{יום אחד עוד ריק} other{{n} ימים עוד ריקים}}'**
  String homeEmptyDays(int n);

  /// No description provided for @homeAdd.
  ///
  /// In he, this message translates to:
  /// **'הוספה'**
  String get homeAdd;

  /// No description provided for @homePlan.
  ///
  /// In he, this message translates to:
  /// **'לתכנון'**
  String get homePlan;

  /// No description provided for @homePlannedDays.
  ///
  /// In he, this message translates to:
  /// **'ימים מתוכננים'**
  String get homePlannedDays;

  /// No description provided for @homeOf.
  ///
  /// In he, this message translates to:
  /// **'{n} מתוך {total}'**
  String homeOf(int n, int total);

  /// No description provided for @homeToPlan.
  ///
  /// In he, this message translates to:
  /// **'ללו״ז'**
  String get homeToPlan;

  /// No description provided for @homeDocs.
  ///
  /// In he, this message translates to:
  /// **'מסמכים'**
  String get homeDocs;

  /// No description provided for @homeDocsSaved.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =0{אין עדיין} =1{אחד שמור} other{{n} שמורים}}'**
  String homeDocsSaved(int n);

  /// No description provided for @homeOffline.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =0{לא זמינים בלי אינטרנט} other{{n} זמינים בלי אינטרנט}}'**
  String homeOffline(int n);

  /// No description provided for @homeAfterTitle.
  ///
  /// In he, this message translates to:
  /// **'איזה טיול!'**
  String get homeAfterTitle;

  /// No description provided for @homeDaysCount.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{יום אחד} =2{יומיים} other{{n} ימים}}'**
  String homeDaysCount(int n);

  /// No description provided for @homeStops.
  ///
  /// In he, this message translates to:
  /// **'תחנות'**
  String get homeStops;

  /// No description provided for @homeDays.
  ///
  /// In he, this message translates to:
  /// **'ימים'**
  String get homeDays;

  /// No description provided for @homeExpenses.
  ///
  /// In he, this message translates to:
  /// **'הוצאות'**
  String get homeExpenses;

  /// No description provided for @homeSettle.
  ///
  /// In he, this message translates to:
  /// **'לסגור חשבון'**
  String get homeSettle;

  /// No description provided for @homeOwes.
  ///
  /// In he, this message translates to:
  /// **'{from} מעביר/ה ל־{to}'**
  String homeOwes(String from, String to);

  /// No description provided for @homeEven.
  ///
  /// In he, this message translates to:
  /// **'אתם מאוזנים, אף אחד לא חייב'**
  String get homeEven;

  /// No description provided for @homeSpentTotal.
  ///
  /// In he, this message translates to:
  /// **'סך הכול הוצאתם'**
  String get homeSpentTotal;

  /// No description provided for @homeAllExpenses.
  ///
  /// In he, this message translates to:
  /// **'לכל ההוצאות'**
  String get homeAllExpenses;

  /// No description provided for @homeMissed.
  ///
  /// In he, this message translates to:
  /// **'לא הספקתם'**
  String get homeMissed;

  /// No description provided for @homeMissedHint.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{מקום אחד נשאר במאגר, לפעם הבאה} other{{n} מקומות נשארו במאגר, לפעם הבאה}}'**
  String homeMissedHint(int n);

  /// No description provided for @homeWhereNext.
  ///
  /// In he, this message translates to:
  /// **'לאן נוסעים עכשיו?'**
  String get homeWhereNext;

  /// No description provided for @homeStartList.
  ///
  /// In he, this message translates to:
  /// **'להכין רשימה לפני הטיול'**
  String get homeStartList;

  /// No description provided for @homeAllTasksDone.
  ///
  /// In he, this message translates to:
  /// **'כל המשימות בוצעו'**
  String get homeAllTasksDone;

  /// No description provided for @homeNextTask.
  ///
  /// In he, this message translates to:
  /// **'המשימה הבאה'**
  String get homeNextTask;

  /// No description provided for @homeDue.
  ///
  /// In he, this message translates to:
  /// **'עד {date}'**
  String homeDue(String date);

  /// No description provided for @homeTaskDone.
  ///
  /// In he, this message translates to:
  /// **'בוצע'**
  String get homeTaskDone;

  /// No description provided for @homeStart.
  ///
  /// In he, this message translates to:
  /// **'להתחיל'**
  String get homeStart;

  /// No description provided for @homeWholeList.
  ///
  /// In he, this message translates to:
  /// **'כל הרשימה'**
  String get homeWholeList;

  /// No description provided for @homeSaveFailed.
  ///
  /// In he, this message translates to:
  /// **'זה לא נשמר. בדקו את החיבור ונסו שוב.'**
  String get homeSaveFailed;

  /// No description provided for @noteFree.
  ///
  /// In he, this message translates to:
  /// **'הערה חופשית'**
  String get noteFree;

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

  /// No description provided for @travelers.
  ///
  /// In he, this message translates to:
  /// **'נוסעים'**
  String get travelers;

  /// No description provided for @travelersOnTrip.
  ///
  /// In he, this message translates to:
  /// **'בטיול ({n})'**
  String travelersOnTrip(int n);

  /// No description provided for @travelersInvited.
  ///
  /// In he, this message translates to:
  /// **'מחכים להצטרפות'**
  String get travelersInvited;

  /// No description provided for @travelersFormer.
  ///
  /// In he, this message translates to:
  /// **'היו בטיול'**
  String get travelersFormer;

  /// No description provided for @travelerMe.
  ///
  /// In he, this message translates to:
  /// **'{name} (אני)'**
  String travelerMe(String name);

  /// No description provided for @travelerNoName.
  ///
  /// In he, this message translates to:
  /// **'בלי שם'**
  String get travelerNoName;

  /// No description provided for @travelerOrganizer.
  ///
  /// In he, this message translates to:
  /// **'ניהול הטיול'**
  String get travelerOrganizer;

  /// No description provided for @travelerCompanion.
  ///
  /// In he, this message translates to:
  /// **'עריכה והזמנת נוסעים'**
  String get travelerCompanion;

  /// No description provided for @travelerInvitedByMail.
  ///
  /// In he, this message translates to:
  /// **'הזמנה במייל'**
  String get travelerInvitedByMail;

  /// No description provided for @travelerSince.
  ///
  /// In he, this message translates to:
  /// **'בטיול מאז'**
  String get travelerSince;

  /// No description provided for @travelerPaid.
  ///
  /// In he, this message translates to:
  /// **'הוצאות'**
  String get travelerPaid;

  /// No description provided for @travelerTasks.
  ///
  /// In he, this message translates to:
  /// **'משימות'**
  String get travelerTasks;

  /// No description provided for @travelerRename.
  ///
  /// In he, this message translates to:
  /// **'שינוי השם בטיול'**
  String get travelerRename;

  /// No description provided for @travelerRenameTitle.
  ///
  /// In he, this message translates to:
  /// **'איזה שם להציג?'**
  String get travelerRenameTitle;

  /// No description provided for @travelerSave.
  ///
  /// In he, this message translates to:
  /// **'שמירה'**
  String get travelerSave;

  /// No description provided for @travelerHandOver.
  ///
  /// In he, this message translates to:
  /// **'העברת ניהול הטיול'**
  String get travelerHandOver;

  /// No description provided for @travelerHandOverTitle.
  ///
  /// In he, this message translates to:
  /// **'להעביר את ניהול הטיול ל{name}?'**
  String travelerHandOverTitle(String name);

  /// No description provided for @travelerHandOverBody.
  ///
  /// In he, this message translates to:
  /// **'רק מי שמנהל את הטיול יכול להסיר נוסעים ולמחוק אותו. אחרי ההעברה לא תהיה לך אפשרות לבטל אותה לבד.'**
  String get travelerHandOverBody;

  /// No description provided for @travelerHandedOver.
  ///
  /// In he, this message translates to:
  /// **'ניהול הטיול עבר ל{name}'**
  String travelerHandedOver(String name);

  /// No description provided for @travelerRemove.
  ///
  /// In he, this message translates to:
  /// **'הסרה מהטיול'**
  String get travelerRemove;

  /// No description provided for @travelerRemoveTitle.
  ///
  /// In he, this message translates to:
  /// **'להסיר את {name} מהטיול?'**
  String travelerRemoveTitle(String name);

  /// No description provided for @travelerRemoveAccess.
  ///
  /// In he, this message translates to:
  /// **'הטיול ייעלם מהטלפון של {name}, בלי התראה.'**
  String travelerRemoveAccess(String name);

  /// No description provided for @travelerRemoveKeeps.
  ///
  /// In he, this message translates to:
  /// **'המקומות, המסמכים וההוצאות שנוספו יישארו בטיול.'**
  String get travelerRemoveKeeps;

  /// No description provided for @travelerRemoveTasks.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{משימה פתוחה אחת תחזור להיות של כולם.} other{{n} משימות פתוחות יחזרו להיות של כולם.}}'**
  String travelerRemoveTasks(int n);

  /// No description provided for @travelerOpenBalance.
  ///
  /// In he, this message translates to:
  /// **'יש חשבון פתוח'**
  String get travelerOpenBalance;

  /// No description provided for @travelerOpenBalanceHint.
  ///
  /// In he, this message translates to:
  /// **'יישאר בסיכום ההוצאות גם אחרי ההסרה.'**
  String get travelerOpenBalanceHint;

  /// No description provided for @travelerRemoved.
  ///
  /// In he, this message translates to:
  /// **'{name} כבר לא בטיול'**
  String travelerRemoved(String name);

  /// No description provided for @travelerBringBack.
  ///
  /// In he, this message translates to:
  /// **'החזרה'**
  String get travelerBringBack;

  /// No description provided for @travelerFormerHint.
  ///
  /// In he, this message translates to:
  /// **'ההוצאות והמקומות נשארו בטיול'**
  String get travelerFormerHint;

  /// No description provided for @travelerOnlyOrganizer.
  ///
  /// In he, this message translates to:
  /// **'רק מי שמנהל את הטיול יכול להסיר נוסעים.'**
  String get travelerOnlyOrganizer;

  /// No description provided for @travelerOrganizerLeaves.
  ///
  /// In he, this message translates to:
  /// **'כדי לעזוב את הטיול, צריך קודם להעביר את הניהול לנוסע אחר.'**
  String get travelerOrganizerLeaves;

  /// No description provided for @travelersAdd.
  ///
  /// In he, this message translates to:
  /// **'הוספת נוסעים'**
  String get travelersAdd;

  /// No description provided for @travelersAddMail.
  ///
  /// In he, this message translates to:
  /// **'הזמנה לפי מייל'**
  String get travelersAddMail;

  /// No description provided for @travelersAddHint.
  ///
  /// In he, this message translates to:
  /// **'המייל שאיתו נכנסים לאפליקציה. מי שכבר נרשם יצורף לטיול מיד, אחרת ההזמנה תחכה לכניסה הראשונה.'**
  String get travelersAddHint;

  /// No description provided for @travelersAddTell.
  ///
  /// In he, this message translates to:
  /// **'האפליקציה לא שולחת מייל, אז כדאי לעדכן בעצמכם.'**
  String get travelersAddTell;

  /// No description provided for @travelersInvite.
  ///
  /// In he, this message translates to:
  /// **'הזמנה'**
  String get travelersInvite;

  /// No description provided for @travelersBadMail.
  ///
  /// In he, this message translates to:
  /// **'זה לא נראה כמו כתובת מייל.'**
  String get travelersBadMail;

  /// No description provided for @travelersAlready.
  ///
  /// In he, this message translates to:
  /// **'המייל הזה כבר בטיול.'**
  String get travelersAlready;

  /// No description provided for @travelersBlocked.
  ///
  /// In he, this message translates to:
  /// **'מי שמנהל את הטיול הסיר את המייל הזה, ורק מי שמנהל יכול להחזיר אותו.'**
  String get travelersBlocked;

  /// No description provided for @travelersJoined.
  ///
  /// In he, this message translates to:
  /// **'{name} בטיול'**
  String travelersJoined(String name);

  /// No description provided for @travelersInviteSaved.
  ///
  /// In he, this message translates to:
  /// **'ההזמנה נשמרה'**
  String get travelersInviteSaved;

  /// No description provided for @travelersInviteCanceled.
  ///
  /// In he, this message translates to:
  /// **'ההזמנה בוטלה'**
  String get travelersInviteCanceled;

  /// No description provided for @travelersFailed.
  ///
  /// In he, this message translates to:
  /// **'זה לא נשמר. בדקו את החיבור ונסו שוב.'**
  String get travelersFailed;

  /// No description provided for @travelersSee.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{נוסע אחד, לרשימת הנוסעים} other{{n} נוסעים, לרשימת הנוסעים}}'**
  String travelersSee(int n);

  /// No description provided for @tripGone.
  ///
  /// In he, this message translates to:
  /// **'הטיול הזה כבר לא זמין לך'**
  String get tripGone;

  /// No description provided for @homeLeaveAt.
  ///
  /// In he, this message translates to:
  /// **'לצאת ב־{time}'**
  String homeLeaveAt(String time);

  /// No description provided for @homeLeaveNow.
  ///
  /// In he, this message translates to:
  /// **'זמן לצאת'**
  String get homeLeaveNow;

  /// No description provided for @homeWalkExact.
  ///
  /// In he, this message translates to:
  /// **'{n} דק׳ הליכה'**
  String homeWalkExact(int n);

  /// No description provided for @homeDriveExact.
  ///
  /// In he, this message translates to:
  /// **'{n} דק׳ נסיעה'**
  String homeDriveExact(int n);

  /// No description provided for @homeLines.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{קו {lines}} other{קווים {lines}}}'**
  String homeLines(int n, String lines);

  /// No description provided for @wxClear.
  ///
  /// In he, this message translates to:
  /// **'בהיר'**
  String get wxClear;

  /// No description provided for @wxPartly.
  ///
  /// In he, this message translates to:
  /// **'מעונן חלקית'**
  String get wxPartly;

  /// No description provided for @wxCloudy.
  ///
  /// In he, this message translates to:
  /// **'מעונן'**
  String get wxCloudy;

  /// No description provided for @wxFog.
  ///
  /// In he, this message translates to:
  /// **'ערפל'**
  String get wxFog;

  /// No description provided for @wxRain.
  ///
  /// In he, this message translates to:
  /// **'גשם'**
  String get wxRain;

  /// No description provided for @wxSnow.
  ///
  /// In he, this message translates to:
  /// **'שלג'**
  String get wxSnow;

  /// No description provided for @wxStorm.
  ///
  /// In he, this message translates to:
  /// **'סופת רעמים'**
  String get wxStorm;

  /// No description provided for @wxFrom.
  ///
  /// In he, this message translates to:
  /// **'{sky} מ־{time}'**
  String wxFrom(String sky, String time);

  /// No description provided for @wxUntil.
  ///
  /// In he, this message translates to:
  /// **'{sky} עד {time}'**
  String wxUntil(String sky, String time);

  /// No description provided for @wxBetween.
  ///
  /// In he, this message translates to:
  /// **'{sky} מ־{from} עד {to}'**
  String wxBetween(String sky, String from, String to);

  /// No description provided for @wxAtStop.
  ///
  /// In he, this message translates to:
  /// **'{sky} בזמן הביקור, סיכוי {chance}%'**
  String wxAtStop(String sky, int chance);

  /// No description provided for @wxDayNight.
  ///
  /// In he, this message translates to:
  /// **'{max} ביום, {min} בלילה'**
  String wxDayNight(String max, String min);

  /// No description provided for @wxHours.
  ///
  /// In he, this message translates to:
  /// **'לפי שעות'**
  String get wxHours;

  /// No description provided for @wxTitle.
  ///
  /// In he, this message translates to:
  /// **'מזג האוויר'**
  String get wxTitle;

  /// No description provided for @wxPlanned.
  ///
  /// In he, this message translates to:
  /// **'מה מתוכנן'**
  String get wxPlanned;

  /// No description provided for @wxSunset.
  ///
  /// In he, this message translates to:
  /// **'שקיעה {time}'**
  String wxSunset(String time);

  /// No description provided for @wxWind.
  ///
  /// In he, this message translates to:
  /// **'רוח עד {speed} קמ״ש'**
  String wxWind(int speed);

  /// No description provided for @wxUpdated.
  ///
  /// In he, this message translates to:
  /// **'עודכן ב־{time}'**
  String wxUpdated(String time);

  /// No description provided for @wxForecast.
  ///
  /// In he, this message translates to:
  /// **'מה מזג האוויר יהיה'**
  String get wxForecast;

  /// No description provided for @wxTomorrow.
  ///
  /// In he, this message translates to:
  /// **'התחזית תגיע מחר'**
  String get wxTomorrow;

  /// No description provided for @wxArrives.
  ///
  /// In he, this message translates to:
  /// **'התחזית תגיע ב־{date}'**
  String wxArrives(String date);

  /// No description provided for @wxOnwards.
  ///
  /// In he, this message translates to:
  /// **'{day} ואילך'**
  String wxOnwards(String day);

  /// No description provided for @wxEstimate.
  ///
  /// In he, this message translates to:
  /// **'יותר משבוע מראש זו הערכה. היא תתעדכן לבד.'**
  String get wxEstimate;

  /// No description provided for @wxMorning.
  ///
  /// In he, this message translates to:
  /// **'בבוקר'**
  String get wxMorning;

  /// No description provided for @wxNoon.
  ///
  /// In he, this message translates to:
  /// **'מהצהריים'**
  String get wxNoon;

  /// No description provided for @wxNoHours.
  ///
  /// In he, this message translates to:
  /// **'אין עדיין תחזית לפי שעות ליום הזה.'**
  String get wxNoHours;

  /// No description provided for @wxMoreDays.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{ועוד יום אחד בלו״ז} other{ועוד {n} ימים בלו״ז}}'**
  String wxMoreDays(int n);

  /// No description provided for @homeLate.
  ///
  /// In he, this message translates to:
  /// **'מתעכבים'**
  String get homeLate;

  /// No description provided for @lateTitle.
  ///
  /// In he, this message translates to:
  /// **'מתעכבים? נזיז את היום'**
  String get lateTitle;

  /// No description provided for @lateHowLong.
  ///
  /// In he, this message translates to:
  /// **'כמה עוד זמן ב״{stop}״?'**
  String lateHowLong(String stop);

  /// No description provided for @lateHowMuch.
  ///
  /// In he, this message translates to:
  /// **'בכמה נאחר?'**
  String get lateHowMuch;

  /// No description provided for @lateHour.
  ///
  /// In he, this message translates to:
  /// **'שעה'**
  String get lateHour;

  /// No description provided for @lateWas.
  ///
  /// In he, this message translates to:
  /// **'היה {time}'**
  String lateWas(String time);

  /// No description provided for @lateBooked.
  ///
  /// In he, this message translates to:
  /// **'יש כרטיס או מסמך, נשאר בשעה שלו'**
  String get lateBooked;

  /// No description provided for @lateSame.
  ///
  /// In he, this message translates to:
  /// **'בלי שינוי'**
  String get lateSame;

  /// No description provided for @lateRoom.
  ///
  /// In he, this message translates to:
  /// **'יישארו {n} דק׳ ב״{stop}״.'**
  String lateRoom(int n, String stop);

  /// No description provided for @lateLeave.
  ///
  /// In he, this message translates to:
  /// **'ל״{stop}״ צריך לצאת בערך ב־{time}.'**
  String lateLeave(String stop, String time);

  /// No description provided for @lateMissed.
  ///
  /// In he, this message translates to:
  /// **'לא נספיק להגיע ל״{stop}״ בזמן.'**
  String lateMissed(String stop);

  /// No description provided for @lateMidnight.
  ///
  /// In he, this message translates to:
  /// **'ככה היום גולש אחרי חצות. אפשר לבחור פחות זמן או לדלג.'**
  String get lateMidnight;

  /// No description provided for @lateNoDocs.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לבדוק לאילו עצירות יש כרטיסים, אז אי אפשר להזיז עכשיו.'**
  String get lateNoDocs;

  /// No description provided for @lateMove.
  ///
  /// In he, this message translates to:
  /// **'הזזה ב־{time}'**
  String lateMove(String time);

  /// No description provided for @lateStay.
  ///
  /// In he, this message translates to:
  /// **'להישאר עוד {time}'**
  String lateStay(String time);

  /// No description provided for @lateSkip.
  ///
  /// In he, this message translates to:
  /// **'לדלג על ״{stop}״'**
  String lateSkip(String stop);

  /// No description provided for @lateMoved.
  ///
  /// In he, this message translates to:
  /// **'היום זז ב־{time}'**
  String lateMoved(String time);

  /// No description provided for @lateStayed.
  ///
  /// In he, this message translates to:
  /// **'נשארים עוד {time}'**
  String lateStayed(String time);

  /// No description provided for @lateSkipped.
  ///
  /// In he, this message translates to:
  /// **'דילגנו על ״{stop}״. העצירה נשארה ביום, בלי שעה'**
  String lateSkipped(String stop);

  /// No description provided for @partMorning.
  ///
  /// In he, this message translates to:
  /// **'בוקר'**
  String get partMorning;

  /// No description provided for @partNoon.
  ///
  /// In he, this message translates to:
  /// **'צהריים'**
  String get partNoon;

  /// No description provided for @partEvening.
  ///
  /// In he, this message translates to:
  /// **'ערב'**
  String get partEvening;

  /// No description provided for @partMorningHours.
  ///
  /// In he, this message translates to:
  /// **'עד 12:00'**
  String get partMorningHours;

  /// No description provided for @partNoonHours.
  ///
  /// In he, this message translates to:
  /// **'12:00 עד 17:00'**
  String get partNoonHours;

  /// No description provided for @partEveningHours.
  ///
  /// In he, this message translates to:
  /// **'מ־17:00'**
  String get partEveningHours;

  /// No description provided for @partEmpty.
  ///
  /// In he, this message translates to:
  /// **'פנוי. גררו לכאן או הוסיפו מקום'**
  String get partEmpty;

  /// No description provided for @stopDrag.
  ///
  /// In he, this message translates to:
  /// **'גרירה לשינוי הסדר'**
  String get stopDrag;

  /// No description provided for @stopDetails.
  ///
  /// In he, this message translates to:
  /// **'פרטי המקום וניווט'**
  String get stopDetails;

  /// No description provided for @stopPart.
  ///
  /// In he, this message translates to:
  /// **'חלק ביום'**
  String get stopPart;

  /// No description provided for @stopTime.
  ///
  /// In he, this message translates to:
  /// **'שעה'**
  String get stopTime;

  /// No description provided for @stopNoTime.
  ///
  /// In he, this message translates to:
  /// **'בלי שעה'**
  String get stopNoTime;

  /// No description provided for @stopSetTime.
  ///
  /// In he, this message translates to:
  /// **'קביעת שעה'**
  String get stopSetTime;

  /// No description provided for @stopEarlier.
  ///
  /// In he, this message translates to:
  /// **'רבע שעה קודם'**
  String get stopEarlier;

  /// No description provided for @stopLater.
  ///
  /// In he, this message translates to:
  /// **'רבע שעה אחר כך'**
  String get stopLater;

  /// No description provided for @stopLength.
  ///
  /// In he, this message translates to:
  /// **'כמה זמן'**
  String get stopLength;

  /// No description provided for @stopDay.
  ///
  /// In he, this message translates to:
  /// **'יום'**
  String get stopDay;

  /// No description provided for @stopRemove.
  ///
  /// In he, this message translates to:
  /// **'הסרה מהיום'**
  String get stopRemove;

  /// No description provided for @stopSave.
  ///
  /// In he, this message translates to:
  /// **'שמירה'**
  String get stopSave;

  /// No description provided for @stopClose.
  ///
  /// In he, this message translates to:
  /// **'סגירה'**
  String get stopClose;

  /// No description provided for @stopSaved.
  ///
  /// In he, this message translates to:
  /// **'{stop} עודכן'**
  String stopSaved(String stop);

  /// No description provided for @stopMovedTo.
  ///
  /// In he, this message translates to:
  /// **'{stop} ב־{time}'**
  String stopMovedTo(String stop, String time);

  /// No description provided for @stopOrdered.
  ///
  /// In he, this message translates to:
  /// **'הסדר עודכן'**
  String get stopOrdered;

  /// No description provided for @stopMovedDay.
  ///
  /// In he, this message translates to:
  /// **'{stop} עבר ליום {day}'**
  String stopMovedDay(String stop, int day);

  /// No description provided for @stopRemoved.
  ///
  /// In he, this message translates to:
  /// **'{stop} הוסר מהיום'**
  String stopRemoved(String stop);

  /// No description provided for @stopRemovedInPool.
  ///
  /// In he, this message translates to:
  /// **'{stop} הוסר מהיום ונשאר במאגר'**
  String stopRemovedInPool(String stop);

  /// No description provided for @mapSearchHint.
  ///
  /// In he, this message translates to:
  /// **'חיפוש במפה'**
  String get mapSearchHint;

  /// No description provided for @mapClearSearch.
  ///
  /// In he, this message translates to:
  /// **'ניקוי החיפוש'**
  String get mapClearSearch;

  /// No description provided for @mapPickDay.
  ///
  /// In he, this message translates to:
  /// **'בחירת יום'**
  String get mapPickDay;

  /// No description provided for @mapWholePool.
  ///
  /// In he, this message translates to:
  /// **'כל המאגר'**
  String get mapWholePool;

  /// No description provided for @mapDay.
  ///
  /// In he, this message translates to:
  /// **'יום {day}'**
  String mapDay(int day);

  /// No description provided for @mapDayDate.
  ///
  /// In he, this message translates to:
  /// **'יום {day} · {date}'**
  String mapDayDate(int day, String date);

  /// No description provided for @mapShownCount.
  ///
  /// In he, this message translates to:
  /// **'{shown} מתוך {total} מקומות'**
  String mapShownCount(int shown, int total);

  /// No description provided for @mapShowAll.
  ///
  /// In he, this message translates to:
  /// **'ניקוי'**
  String get mapShowAll;

  /// No description provided for @mapNoneInCategories.
  ///
  /// In he, this message translates to:
  /// **'אין כאן מקומות בקטגוריות שבחרתם.'**
  String get mapNoneInCategories;

  /// No description provided for @mapNoResults.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו בטיול מקום כזה.'**
  String get mapNoResults;

  /// No description provided for @mapNoLocation.
  ///
  /// In he, this message translates to:
  /// **'בלי מיקום'**
  String get mapNoLocation;

  /// No description provided for @addedBy.
  ///
  /// In he, this message translates to:
  /// **'הוסף על ידי {name}'**
  String addedBy(String name);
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
