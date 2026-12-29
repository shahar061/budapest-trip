import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_he.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('he'),
    Locale('it'),
    Locale('pt'),
  ];

  /// No description provided for @appName.
  ///
  /// In he, this message translates to:
  /// **'Tripalm'**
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

  /// No description provided for @signInReviewer.
  ///
  /// In he, this message translates to:
  /// **'כניסה לבודקי חנויות האפליקציות'**
  String get signInReviewer;

  /// No description provided for @signInEmail.
  ///
  /// In he, this message translates to:
  /// **'אימייל'**
  String get signInEmail;

  /// No description provided for @signInPassword.
  ///
  /// In he, this message translates to:
  /// **'סיסמה'**
  String get signInPassword;

  /// No description provided for @signInSubmit.
  ///
  /// In he, this message translates to:
  /// **'כניסה'**
  String get signInSubmit;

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
  /// **'כשמישהו יזמין את המייל שאיתו נכנסתם, ההזמנה תופיע כאן. משכו למטה כדי לרענן.'**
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
  /// **'הוזמנו'**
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
  /// **'המייל שאיתו נכנסים לאפליקציה. ההזמנה תחכה שם לתשובה.'**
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

  /// No description provided for @nameNotAllowed.
  ///
  /// In he, this message translates to:
  /// **'השם הזה כולל מילה פוגענית. בחרו שם אחר.'**
  String get nameNotAllowed;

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

  /// No description provided for @save.
  ///
  /// In he, this message translates to:
  /// **'שמירה'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In he, this message translates to:
  /// **'שומרים…'**
  String get saving;

  /// No description provided for @delete.
  ///
  /// In he, this message translates to:
  /// **'מחיקה'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In he, this message translates to:
  /// **'עריכה'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In he, this message translates to:
  /// **'סגירה'**
  String get close;

  /// No description provided for @copy.
  ///
  /// In he, this message translates to:
  /// **'העתקה'**
  String get copy;

  /// No description provided for @change.
  ///
  /// In he, this message translates to:
  /// **'שינוי'**
  String get change;

  /// No description provided for @back.
  ///
  /// In he, this message translates to:
  /// **'חזרה'**
  String get back;

  /// No description provided for @remove.
  ///
  /// In he, this message translates to:
  /// **'הסרה'**
  String get remove;

  /// No description provided for @clear.
  ///
  /// In he, this message translates to:
  /// **'ניקוי'**
  String get clear;

  /// No description provided for @search.
  ///
  /// In he, this message translates to:
  /// **'חיפוש'**
  String get search;

  /// No description provided for @sending.
  ///
  /// In he, this message translates to:
  /// **'שולחים…'**
  String get sending;

  /// No description provided for @all.
  ///
  /// In he, this message translates to:
  /// **'הכל'**
  String get all;

  /// No description provided for @me.
  ///
  /// In he, this message translates to:
  /// **'אני'**
  String get me;

  /// No description provided for @other.
  ///
  /// In he, this message translates to:
  /// **'אחר'**
  String get other;

  /// No description provided for @tryAgain.
  ///
  /// In he, this message translates to:
  /// **'לנסות שוב'**
  String get tryAgain;

  /// No description provided for @loadFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לטעון'**
  String get loadFailed;

  /// No description provided for @saveFailed.
  ///
  /// In he, this message translates to:
  /// **'השמירה נכשלה. בדקו את החיבור ונסו שוב.'**
  String get saveFailed;

  /// No description provided for @listAnd.
  ///
  /// In he, this message translates to:
  /// **'{items} ו{last}'**
  String listAnd(String items, String last);

  /// No description provided for @quoted.
  ///
  /// In he, this message translates to:
  /// **'״{text}״'**
  String quoted(String text);

  /// No description provided for @dayInTrip.
  ///
  /// In he, this message translates to:
  /// **'יום {day}'**
  String dayInTrip(int day);

  /// No description provided for @weekdayShort.
  ///
  /// In he, this message translates to:
  /// **'יום {day}'**
  String weekdayShort(String day);

  /// No description provided for @dateRange.
  ///
  /// In he, this message translates to:
  /// **'{from} עד {to}'**
  String dateRange(String from, String to);

  /// No description provided for @today.
  ///
  /// In he, this message translates to:
  /// **'היום'**
  String get today;

  /// No description provided for @notesLabel.
  ///
  /// In he, this message translates to:
  /// **'הערות'**
  String get notesLabel;

  /// No description provided for @notesOptional.
  ///
  /// In he, this message translates to:
  /// **'הערות (לא חובה)'**
  String get notesOptional;

  /// No description provided for @notALink.
  ///
  /// In he, this message translates to:
  /// **'זה לא נראה כמו קישור.'**
  String get notALink;

  /// No description provided for @noLocation.
  ///
  /// In he, this message translates to:
  /// **'בלי מיקום'**
  String get noLocation;

  /// No description provided for @openInMaps.
  ///
  /// In he, this message translates to:
  /// **'פתיחה בגוגל מפות'**
  String get openInMaps;

  /// No description provided for @nights.
  ///
  /// In he, this message translates to:
  /// **'לילות'**
  String get nights;

  /// No description provided for @nightsCount.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{לילה אחד} other{{n} לילות}}'**
  String nightsCount(int n);

  /// No description provided for @daysCount.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{יום אחד} other{{n} ימים}}'**
  String daysCount(int n);

  /// No description provided for @catFood.
  ///
  /// In he, this message translates to:
  /// **'אוכל'**
  String get catFood;

  /// No description provided for @catBaths.
  ///
  /// In he, this message translates to:
  /// **'מרחצאות'**
  String get catBaths;

  /// No description provided for @catSight.
  ///
  /// In he, this message translates to:
  /// **'אטרקציות'**
  String get catSight;

  /// No description provided for @catMarket.
  ///
  /// In he, this message translates to:
  /// **'שווקים'**
  String get catMarket;

  /// No description provided for @catShopping.
  ///
  /// In he, this message translates to:
  /// **'קניות'**
  String get catShopping;

  /// No description provided for @catNightlife.
  ///
  /// In he, this message translates to:
  /// **'ברים'**
  String get catNightlife;

  /// No description provided for @modeWalk.
  ///
  /// In he, this message translates to:
  /// **'הליכה'**
  String get modeWalk;

  /// No description provided for @modeTransit.
  ///
  /// In he, this message translates to:
  /// **'תחב״צ'**
  String get modeTransit;

  /// No description provided for @modeCar.
  ///
  /// In he, this message translates to:
  /// **'רכב'**
  String get modeCar;

  /// No description provided for @expAttractions.
  ///
  /// In he, this message translates to:
  /// **'אטרקציות'**
  String get expAttractions;

  /// No description provided for @expTransport.
  ///
  /// In he, this message translates to:
  /// **'תחבורה'**
  String get expTransport;

  /// No description provided for @expShopping.
  ///
  /// In he, this message translates to:
  /// **'שופינג'**
  String get expShopping;

  /// No description provided for @expLodging.
  ///
  /// In he, this message translates to:
  /// **'לינה'**
  String get expLodging;

  /// No description provided for @docFlights.
  ///
  /// In he, this message translates to:
  /// **'טיסות'**
  String get docFlights;

  /// No description provided for @docFlight.
  ///
  /// In he, this message translates to:
  /// **'טיסה'**
  String get docFlight;

  /// No description provided for @docLodging.
  ///
  /// In he, this message translates to:
  /// **'לינה'**
  String get docLodging;

  /// No description provided for @docTickets.
  ///
  /// In he, this message translates to:
  /// **'כרטיסים'**
  String get docTickets;

  /// No description provided for @docTicket.
  ///
  /// In he, this message translates to:
  /// **'כרטיס'**
  String get docTicket;

  /// No description provided for @docInsurance.
  ///
  /// In he, this message translates to:
  /// **'ביטוח'**
  String get docInsurance;

  /// No description provided for @docPassports.
  ///
  /// In he, this message translates to:
  /// **'דרכונים'**
  String get docPassports;

  /// No description provided for @docPassport.
  ///
  /// In he, this message translates to:
  /// **'דרכון'**
  String get docPassport;

  /// No description provided for @docOne.
  ///
  /// In he, this message translates to:
  /// **'מסמך'**
  String get docOne;

  /// No description provided for @payPaid.
  ///
  /// In he, this message translates to:
  /// **'שולם'**
  String get payPaid;

  /// No description provided for @payAtProperty.
  ///
  /// In he, this message translates to:
  /// **'תשלום במקום'**
  String get payAtProperty;

  /// No description provided for @stayDirect.
  ///
  /// In he, this message translates to:
  /// **'ישירות'**
  String get stayDirect;

  /// No description provided for @srcTiktok.
  ///
  /// In he, this message translates to:
  /// **'טיקטוק'**
  String get srcTiktok;

  /// No description provided for @srcInstagram.
  ///
  /// In he, this message translates to:
  /// **'אינסטגרם'**
  String get srcInstagram;

  /// No description provided for @srcArticle.
  ///
  /// In he, this message translates to:
  /// **'כתבה'**
  String get srcArticle;

  /// No description provided for @srcText.
  ///
  /// In he, this message translates to:
  /// **'טקסט'**
  String get srcText;

  /// No description provided for @srcVideo.
  ///
  /// In he, this message translates to:
  /// **'סרטון'**
  String get srcVideo;

  /// No description provided for @srcLink.
  ///
  /// In he, this message translates to:
  /// **'קישור'**
  String get srcLink;

  /// No description provided for @importQueued.
  ///
  /// In he, this message translates to:
  /// **'בתור'**
  String get importQueued;

  /// No description provided for @importReadingArticle.
  ///
  /// In he, this message translates to:
  /// **'קוראים את הכתבה'**
  String get importReadingArticle;

  /// No description provided for @importDownloading.
  ///
  /// In he, this message translates to:
  /// **'קוראים את הסרטון'**
  String get importDownloading;

  /// No description provided for @importListening.
  ///
  /// In he, this message translates to:
  /// **'מקשיבים לסרטון'**
  String get importListening;

  /// No description provided for @importFinding.
  ///
  /// In he, this message translates to:
  /// **'מחפשים מקומות'**
  String get importFinding;

  /// No description provided for @importReady.
  ///
  /// In he, this message translates to:
  /// **'מוכן'**
  String get importReady;

  /// No description provided for @importFailed.
  ///
  /// In he, this message translates to:
  /// **'נכשל'**
  String get importFailed;

  /// No description provided for @kindFlight.
  ///
  /// In he, this message translates to:
  /// **'טיסה'**
  String get kindFlight;

  /// No description provided for @kindLodging.
  ///
  /// In he, this message translates to:
  /// **'לינה'**
  String get kindLodging;

  /// No description provided for @kindTransport.
  ///
  /// In he, this message translates to:
  /// **'נסיעה'**
  String get kindTransport;

  /// No description provided for @kindNote.
  ///
  /// In he, this message translates to:
  /// **'הערה'**
  String get kindNote;

  /// No description provided for @errSignIn.
  ///
  /// In he, this message translates to:
  /// **'צריך להתחבר מחדש.'**
  String get errSignIn;

  /// No description provided for @errOffline.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור. בדקו את האינטרנט ונסו שוב.'**
  String get errOffline;

  /// No description provided for @errServer.
  ///
  /// In he, this message translates to:
  /// **'משהו השתבש ({code}). נסו שוב.'**
  String errServer(int code);

  /// No description provided for @errBusy.
  ///
  /// In he, this message translates to:
  /// **'יותר מדי בקשות. נסו שוב עוד רגע.'**
  String get errBusy;

  /// No description provided for @searchLimitPerson.
  ///
  /// In he, this message translates to:
  /// **'הגעתם למגבלת החיפושים שלכם. אפשר להדביק קישור מגוגל מפות או לסמן על המפה, או לנסות שוב מחר.'**
  String get searchLimitPerson;

  /// No description provided for @searchLimitApp.
  ///
  /// In he, this message translates to:
  /// **'החיפושים באפליקציה נגמרו לחודש הזה. אפשר להדביק קישור מגוגל מפות או לסמן על המפה.'**
  String get searchLimitApp;

  /// No description provided for @errMapsLink.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו מיקום בקישור.'**
  String get errMapsLink;

  /// No description provided for @errDocOffline.
  ///
  /// In he, this message translates to:
  /// **'המסמך לא שמור בטלפון ואין חיבור.'**
  String get errDocOffline;

  /// No description provided for @errDocNoApp.
  ///
  /// In he, this message translates to:
  /// **'אין בטלפון אפליקציה שפותחת את הקובץ הזה.'**
  String get errDocNoApp;

  /// No description provided for @errDocTooBig.
  ///
  /// In he, this message translates to:
  /// **'הקובץ גדול מ־20MB.'**
  String get errDocTooBig;

  /// No description provided for @errStayNoRate.
  ///
  /// In he, this message translates to:
  /// **'המלון נשמר, אבל אין שער המרה, אז ההוצאה לא נוספה.'**
  String get errStayNoRate;

  /// No description provided for @errRateRetry.
  ///
  /// In he, this message translates to:
  /// **'אין שער המרה למטבע הזה. בדקו את החיבור ונסו שוב.'**
  String get errRateRetry;

  /// No description provided for @errRate.
  ///
  /// In he, this message translates to:
  /// **'אין שער המרה למטבע הזה.'**
  String get errRate;

  /// No description provided for @errTripGone.
  ///
  /// In he, this message translates to:
  /// **'הטיול כבר לא זמין'**
  String get errTripGone;

  /// No description provided for @poolTitle.
  ///
  /// In he, this message translates to:
  /// **'המאגר שלנו'**
  String get poolTitle;

  /// No description provided for @poolSearch.
  ///
  /// In he, this message translates to:
  /// **'חיפוש במאגר'**
  String get poolSearch;

  /// No description provided for @poolAll.
  ///
  /// In he, this message translates to:
  /// **'הכל {n}'**
  String poolAll(int n);

  /// No description provided for @poolPutOnDay.
  ///
  /// In he, this message translates to:
  /// **'לשבץ ביום'**
  String get poolPutOnDay;

  /// No description provided for @poolFindLocation.
  ///
  /// In he, this message translates to:
  /// **'מצאו מיקום'**
  String get poolFindLocation;

  /// No description provided for @poolDelete.
  ///
  /// In he, this message translates to:
  /// **'מחיקה מהמאגר'**
  String get poolDelete;

  /// No description provided for @poolMissing.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{מקום אחד בלי מיקום} other{{n} מקומות בלי מיקום}}'**
  String poolMissing(int n);

  /// No description provided for @poolFindNow.
  ///
  /// In he, this message translates to:
  /// **'מצאו עכשיו'**
  String get poolFindNow;

  /// No description provided for @poolHintTitle.
  ///
  /// In he, this message translates to:
  /// **'ראיתם סרטון טוב?'**
  String get poolHintTitle;

  /// No description provided for @poolHintBody.
  ///
  /// In he, this message translates to:
  /// **'הדביקו קישור מטיקטוק, מאינסטגרם או מכתבה ונמצא בו מקומות'**
  String get poolHintBody;

  /// No description provided for @poolFromVideo.
  ///
  /// In he, this message translates to:
  /// **'מסרטון'**
  String get poolFromVideo;

  /// No description provided for @poolFromArticle.
  ///
  /// In he, this message translates to:
  /// **'מכתבה'**
  String get poolFromArticle;

  /// No description provided for @importTextShort.
  ///
  /// In he, this message translates to:
  /// **'צריך לפחות {n} תווים של טקסט.'**
  String importTextShort(int n);

  /// No description provided for @importTextTitle.
  ///
  /// In he, this message translates to:
  /// **'מדביקים טקסט'**
  String get importTextTitle;

  /// No description provided for @importLinkTitle.
  ///
  /// In he, this message translates to:
  /// **'ייבוא מקישור'**
  String get importLinkTitle;

  /// No description provided for @importTextIntro.
  ///
  /// In he, this message translates to:
  /// **'כתבה מאחורי חומת תשלום, או הודעה עם המלצות? הדביקו את הטקסט ונמצא בו מקומות.'**
  String get importTextIntro;

  /// No description provided for @importLinkIntro.
  ///
  /// In he, this message translates to:
  /// **'סרטון מטיקטוק או מאינסטגרם, או כתבה עם המלצות. נמצא את המקומות ונציע להוסיף אותם למאגר.'**
  String get importLinkIntro;

  /// No description provided for @importTextHint.
  ///
  /// In he, this message translates to:
  /// **'הדביקו כאן את הטקסט'**
  String get importTextHint;

  /// No description provided for @importPaste.
  ///
  /// In he, this message translates to:
  /// **'הדבקה'**
  String get importPaste;

  /// No description provided for @importHaveLink.
  ///
  /// In he, this message translates to:
  /// **'יש לי קישור'**
  String get importHaveLink;

  /// No description provided for @importNoLink.
  ///
  /// In he, this message translates to:
  /// **'אין קישור? הדביקו טקסט'**
  String get importNoLink;

  /// No description provided for @importFind.
  ///
  /// In he, this message translates to:
  /// **'חיפוש מקומות'**
  String get importFind;

  /// No description provided for @importNewLink.
  ///
  /// In he, this message translates to:
  /// **'קישור חדש'**
  String get importNewLink;

  /// No description provided for @importLeft.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{נשאר ייבוא חינם אחד} other{נשארו {n} ייבואים חינם}}'**
  String importLeft(int n);

  /// No description provided for @importLimitTrip.
  ///
  /// In he, this message translates to:
  /// **'ניצלתם את כל הייבואים החינמיים בטיול הזה. המקומות שכבר מצאתם נשארים, ואפשר להמשיך להוסיף ידנית.'**
  String get importLimitTrip;

  /// No description provided for @importLimitPerson.
  ///
  /// In he, this message translates to:
  /// **'ניצלתם את כל הייבואים החינמיים שלכם לשנה הזאת. המקומות שכבר מצאתם נשארים, ואפשר להמשיך להוסיף ידנית.'**
  String get importLimitPerson;

  /// No description provided for @importLimitApp.
  ///
  /// In he, this message translates to:
  /// **'הייבואים באפליקציה נגמרו לחודש הזה. הם יחזרו ב-1 בחודש הבא, ובינתיים אפשר להוסיף מקומות ידנית.'**
  String get importLimitApp;

  /// No description provided for @importCaptionOnly.
  ///
  /// In he, this message translates to:
  /// **'המקומות נמצאו מהכיתוב של הפוסט, לא מהסרטון עצמו.'**
  String get importCaptionOnly;

  /// No description provided for @aiAskTitle.
  ///
  /// In he, this message translates to:
  /// **'לשלוח את זה לבינה מלאכותית?'**
  String get aiAskTitle;

  /// No description provided for @aiAskIntro.
  ///
  /// In he, this message translates to:
  /// **'כך נמצא את המקומות. לא כדאי לשלוח תוכן עם פרטים אישיים.'**
  String get aiAskIntro;

  /// No description provided for @aiAskWhat.
  ///
  /// In he, this message translates to:
  /// **'מה נשלח'**
  String get aiAskWhat;

  /// No description provided for @aiAskWhatBody.
  ///
  /// In he, this message translates to:
  /// **'הסרטון והכיתוב שלו, או הכתבה או הטקסט שהדבקת, ויעד הטיול'**
  String get aiAskWhatBody;

  /// No description provided for @aiAskWho.
  ///
  /// In he, this message translates to:
  /// **'מי מקבל'**
  String get aiAskWho;

  /// No description provided for @aiAskWhoBody.
  ///
  /// In he, this message translates to:
  /// **'OpenRouter ו־Google, שירותי בינה מלאכותית חיצוניים'**
  String get aiAskWhoBody;

  /// No description provided for @aiAskNot.
  ///
  /// In he, this message translates to:
  /// **'מה לא נשלח'**
  String get aiAskNot;

  /// No description provided for @aiAskNotBody.
  ///
  /// In he, this message translates to:
  /// **'השם, המייל והמסמכים שלך'**
  String get aiAskNotBody;

  /// No description provided for @aiAskAllowAndFind.
  ///
  /// In he, this message translates to:
  /// **'לאשר ולחפש מקומות'**
  String get aiAskAllowAndFind;

  /// No description provided for @aiAskAllow.
  ///
  /// In he, this message translates to:
  /// **'לאשר'**
  String get aiAskAllow;

  /// No description provided for @aiAskNotNow.
  ///
  /// In he, this message translates to:
  /// **'לא עכשיו'**
  String get aiAskNotNow;

  /// No description provided for @aiAskOnce.
  ///
  /// In he, this message translates to:
  /// **'נשאל פעם אחת. אפשר לשנות בהגדרות.'**
  String get aiAskOnce;

  /// No description provided for @aiDeclinedTitle.
  ///
  /// In he, this message translates to:
  /// **'לא שלחנו כלום.'**
  String get aiDeclinedTitle;

  /// No description provided for @aiDeclinedBody.
  ///
  /// In he, this message translates to:
  /// **'בלי אישור אי אפשר לחפש מקומות בייבוא, אבל תמיד אפשר להוסיף מקום ידנית.'**
  String get aiDeclinedBody;

  /// No description provided for @aiPermissionNeeded.
  ///
  /// In he, this message translates to:
  /// **'צריך לאשר שליחה לבינה מלאכותית לפני הייבוא.'**
  String get aiPermissionNeeded;

  /// No description provided for @aiPermissionFailed.
  ///
  /// In he, this message translates to:
  /// **'האישור לא נשמר. בדקו את החיבור ונסו שוב.'**
  String get aiPermissionFailed;

  /// No description provided for @settingsAiImport.
  ///
  /// In he, this message translates to:
  /// **'ייבוא עם בינה מלאכותית'**
  String get settingsAiImport;

  /// No description provided for @settingsAiImportHint.
  ///
  /// In he, this message translates to:
  /// **'הייבוא נשלח אל OpenRouter ו־Google'**
  String get settingsAiImportHint;

  /// No description provided for @placeAbout.
  ///
  /// In he, this message translates to:
  /// **'על המקום'**
  String get placeAbout;

  /// No description provided for @placeAboutByAi.
  ///
  /// In he, this message translates to:
  /// **'נכתב בבינה מלאכותית, ייתכנו טעויות'**
  String get placeAboutByAi;

  /// No description provided for @placeAboutOffer.
  ///
  /// In he, this message translates to:
  /// **'לכתוב תיאורים למקומות'**
  String get placeAboutOffer;

  /// No description provided for @aiPlacesTitle.
  ///
  /// In he, this message translates to:
  /// **'לתאר את המקומות בעזרת בינה מלאכותית?'**
  String get aiPlacesTitle;

  /// No description provided for @aiPlacesIntro.
  ///
  /// In he, this message translates to:
  /// **'כמה מילים על כל מקום במאגר, גם על מקומות שיתווספו בהמשך.'**
  String get aiPlacesIntro;

  /// No description provided for @aiPlacesWhatBody.
  ///
  /// In he, this message translates to:
  /// **'השמות, הסוגים והכתובות של המקומות בטיולים שלך, היעדים ומה שנאמר על המקומות בייבואים'**
  String get aiPlacesWhatBody;

  /// No description provided for @aiPlacesAllow.
  ///
  /// In he, this message translates to:
  /// **'לאשר ולכתוב תיאורים'**
  String get aiPlacesAllow;

  /// No description provided for @settingsAiPlaces.
  ///
  /// In he, this message translates to:
  /// **'תיאורי מקומות עם בינה מלאכותית'**
  String get settingsAiPlaces;

  /// No description provided for @settingsAiPlacesHint.
  ///
  /// In he, this message translates to:
  /// **'פרטי המקומות שבמאגר נשלחים אל OpenRouter ו־Google'**
  String get settingsAiPlacesHint;

  /// No description provided for @settingsShareUsage.
  ///
  /// In he, this message translates to:
  /// **'שיתוף נתוני שימוש ותקלות'**
  String get settingsShareUsage;

  /// No description provided for @settingsShareUsageHint.
  ///
  /// In he, this message translates to:
  /// **'אילו מסכים נפתחים ומה קרס, בלי מה שכתוב בטיולים'**
  String get settingsShareUsageHint;

  /// No description provided for @importByHand.
  ///
  /// In he, this message translates to:
  /// **'הוספת מקום ידנית'**
  String get importByHand;

  /// No description provided for @importEmpty.
  ///
  /// In he, this message translates to:
  /// **'עוד לא ייבאתם כלום.\nהדביקו קישור לסרטון או לכתבה, ונמצא בו מקומות.'**
  String get importEmpty;

  /// No description provided for @importAdded.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{מקום אחד נוסף למאגר} other{{n} מקומות נוספו למאגר}}'**
  String importAdded(int n);

  /// No description provided for @importUpdated.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{מקום אחד עודכן} other{{n} מקומות עודכנו}}'**
  String importUpdated(int n);

  /// No description provided for @importUpdatedAndAdded.
  ///
  /// In he, this message translates to:
  /// **'{updated}, {n, plural, =1{אחד נוסף} other{{n} נוספו}}'**
  String importUpdatedAndAdded(String updated, int n);

  /// No description provided for @importSaveAdd.
  ///
  /// In he, this message translates to:
  /// **'הוספה למאגר ({n})'**
  String importSaveAdd(int n);

  /// No description provided for @importSaveUpdate.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{עדכון מקום אחד} other{עדכון {n} מקומות}}'**
  String importSaveUpdate(int n);

  /// No description provided for @importSaveBoth.
  ///
  /// In he, this message translates to:
  /// **'{update} והוספת {n}'**
  String importSaveBoth(String update, int n);

  /// No description provided for @importNoneFound.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו מקומות בקישור הזה.'**
  String get importNoneFound;

  /// No description provided for @importFound.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, other{מצאנו {n} מקומות}}'**
  String importFound(int n);

  /// No description provided for @importKnown.
  ///
  /// In he, this message translates to:
  /// **'כבר אצלכם במאגר'**
  String get importKnown;

  /// No description provided for @importKnownHint.
  ///
  /// In he, this message translates to:
  /// **'{n} · נוסיף להם את המקור'**
  String importKnownHint(int n);

  /// No description provided for @importFresh.
  ///
  /// In he, this message translates to:
  /// **'מקומות חדשים'**
  String get importFresh;

  /// No description provided for @importDone.
  ///
  /// In he, this message translates to:
  /// **'כבר הוספתם'**
  String get importDone;

  /// No description provided for @importWait.
  ///
  /// In he, this message translates to:
  /// **'לוקח בערך דקה. אפשר לסגור, נמשיך ברקע ותמצאו את זה ב״עוד״ > ״ייבוא״.'**
  String get importWait;

  /// No description provided for @importUnreadable.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לקרוא את הקישור'**
  String get importUnreadable;

  /// No description provided for @importUnreadableHint.
  ///
  /// In he, this message translates to:
  /// **'ייתכן שהקישור פרטי, מאחורי חומת תשלום או לא זמין. אפשר לנסות שוב, או להעתיק את הטקסט ולהדביק אותו כייבוא חדש.'**
  String get importUnreadableHint;

  /// No description provided for @importRetrying.
  ///
  /// In he, this message translates to:
  /// **'מנסים…'**
  String get importRetrying;

  /// No description provided for @importInPool.
  ///
  /// In he, this message translates to:
  /// **'במאגר'**
  String get importInPool;

  /// No description provided for @importHaveIt.
  ///
  /// In he, this message translates to:
  /// **'כבר יש לנו אותו?'**
  String get importHaveIt;

  /// No description provided for @importJoins.
  ///
  /// In he, this message translates to:
  /// **'מצטרף אל '**
  String get importJoins;

  /// No description provided for @joinTitle.
  ///
  /// In he, this message translates to:
  /// **'לאיזה מקום זה שייך?'**
  String get joinTitle;

  /// No description provided for @joinMeters.
  ///
  /// In he, this message translates to:
  /// **'{n} מ׳ מהמקום שמצאנו'**
  String joinMeters(int n);

  /// No description provided for @joinKm.
  ///
  /// In he, this message translates to:
  /// **'{n} ק״מ מהמקום שמצאנו'**
  String joinKm(String n);

  /// No description provided for @joinNoneNear.
  ///
  /// In he, this message translates to:
  /// **'אין במאגר מקום קרוב. אפשר לחפש אותו בשם.'**
  String get joinNoneNear;

  /// No description provided for @joinNoResults.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו במאגר.'**
  String get joinNoResults;

  /// No description provided for @joinSearch.
  ///
  /// In he, this message translates to:
  /// **'מקום אחר מהמאגר'**
  String get joinSearch;

  /// No description provided for @joinNone.
  ///
  /// In he, this message translates to:
  /// **'אף אחד מהם'**
  String get joinNone;

  /// No description provided for @joinAsNew.
  ///
  /// In he, this message translates to:
  /// **'להוסיף כמקום חדש'**
  String get joinAsNew;

  /// No description provided for @joinTo.
  ///
  /// In he, this message translates to:
  /// **'לצרף אל {name}'**
  String joinTo(String name);

  /// No description provided for @placeDeleteTitle.
  ///
  /// In he, this message translates to:
  /// **'למחוק את {name}?'**
  String placeDeleteTitle(String name);

  /// No description provided for @placeDeleteBody.
  ///
  /// In he, this message translates to:
  /// **'המקום משובץ ב{days}. המחיקה תוריד אותו גם מהלו״ז.'**
  String placeDeleteBody(String days);

  /// No description provided for @placeDeleted.
  ///
  /// In he, this message translates to:
  /// **'{name} נמחק מהמאגר'**
  String placeDeleted(String name);

  /// No description provided for @placeDeletedBoth.
  ///
  /// In he, this message translates to:
  /// **'{name} נמחק מהמאגר ומהלו״ז'**
  String placeDeletedBoth(String name);

  /// No description provided for @placeDeleteFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו למחוק את {name}. בדקו את החיבור ונסו שוב.'**
  String placeDeleteFailed(String name);

  /// No description provided for @placeWhichDay.
  ///
  /// In he, this message translates to:
  /// **'לאיזה יום?'**
  String get placeWhichDay;

  /// No description provided for @placeAddedTo.
  ///
  /// In he, this message translates to:
  /// **'{name} נוסף ל{day}'**
  String placeAddedTo(String name, String day);

  /// No description provided for @placeNeedsName.
  ///
  /// In he, this message translates to:
  /// **'צריך שם למקום.'**
  String get placeNeedsName;

  /// No description provided for @placeEdit.
  ///
  /// In he, this message translates to:
  /// **'עריכת מקום'**
  String get placeEdit;

  /// No description provided for @placeName.
  ///
  /// In he, this message translates to:
  /// **'שם המקום'**
  String get placeName;

  /// No description provided for @placeNameOrLink.
  ///
  /// In he, this message translates to:
  /// **'שם המקום או קישור מגוגל מפות'**
  String get placeNameOrLink;

  /// No description provided for @placeNotInPool.
  ///
  /// In he, this message translates to:
  /// **'המקום כבר לא במאגר.'**
  String get placeNotInPool;

  /// No description provided for @placeOnDay.
  ///
  /// In he, this message translates to:
  /// **'משובץ ב{day}'**
  String placeOnDay(String day);

  /// No description provided for @placeSearchMaps.
  ///
  /// In he, this message translates to:
  /// **'חיפוש בגוגל מפות'**
  String get placeSearchMaps;

  /// No description provided for @placeFixLocation.
  ///
  /// In he, this message translates to:
  /// **'תיקון מיקום'**
  String get placeFixLocation;

  /// No description provided for @placeAddressCopied.
  ///
  /// In he, this message translates to:
  /// **'הכתובת הועתקה'**
  String get placeAddressCopied;

  /// No description provided for @placeShowOnMap.
  ///
  /// In he, this message translates to:
  /// **'הצגה במפה'**
  String get placeShowOnMap;

  /// No description provided for @placeNoLocationYet.
  ///
  /// In he, this message translates to:
  /// **'אין עדיין מיקום, אז המקום לא מופיע במפה.'**
  String get placeNoLocationYet;

  /// No description provided for @placeHeard.
  ///
  /// In he, this message translates to:
  /// **'איפה שמענו על זה'**
  String get placeHeard;

  /// No description provided for @placeSources.
  ///
  /// In he, this message translates to:
  /// **'{n} מקורות'**
  String placeSources(int n);

  /// No description provided for @placeSameSource.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{עוד מקום אחד מאותו מקור} other{עוד {n} מקומות מאותו מקור}}'**
  String placeSameSource(int n);

  /// No description provided for @srcWatchTiktok.
  ///
  /// In he, this message translates to:
  /// **'לצפייה בטיקטוק'**
  String get srcWatchTiktok;

  /// No description provided for @srcWatchInstagram.
  ///
  /// In he, this message translates to:
  /// **'לצפייה באינסטגרם'**
  String get srcWatchInstagram;

  /// No description provided for @srcReadArticle.
  ///
  /// In he, this message translates to:
  /// **'לקריאת הכתבה'**
  String get srcReadArticle;

  /// No description provided for @srcPastedText.
  ///
  /// In he, this message translates to:
  /// **'טקסט שהודבק'**
  String get srcPastedText;

  /// No description provided for @srcUploadedVideo.
  ///
  /// In he, this message translates to:
  /// **'סרטון שהועלה'**
  String get srcUploadedVideo;

  /// No description provided for @srcOpenLink.
  ///
  /// In he, this message translates to:
  /// **'פתיחת הקישור'**
  String get srcOpenLink;

  /// No description provided for @locateTitle.
  ///
  /// In he, this message translates to:
  /// **'איפה {name}?'**
  String locateTitle(String name);

  /// No description provided for @locateNone.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו. נסו שם אחר, קישור מגוגל מפות, או סמנו על המפה.'**
  String get locateNone;

  /// No description provided for @locateSave.
  ///
  /// In he, this message translates to:
  /// **'שמירת המיקום'**
  String get locateSave;

  /// No description provided for @locateMark.
  ///
  /// In he, this message translates to:
  /// **'לסמן בעצמי על המפה'**
  String get locateMark;

  /// No description provided for @locatePartFailed.
  ///
  /// In he, this message translates to:
  /// **'חלק לא נשמר. בדקו את החיבור ונסו שוב.'**
  String get locatePartFailed;

  /// No description provided for @locateLooking.
  ///
  /// In he, this message translates to:
  /// **'מחפשים מיקומים… {done}/{total}'**
  String locateLooking(int done, int total);

  /// No description provided for @locateFound.
  ///
  /// In he, this message translates to:
  /// **'מצאנו מיקום ל־{n} מתוך {total}'**
  String locateFound(int n, int total);

  /// No description provided for @locateCheck.
  ///
  /// In he, this message translates to:
  /// **'בדקו שזה המקום הנכון. אפשר לבטל סימון או לחפש ידנית.'**
  String get locateCheck;

  /// No description provided for @locateNothing.
  ///
  /// In he, this message translates to:
  /// **'אין מה לשמור'**
  String get locateNothing;

  /// No description provided for @locateSaveCount.
  ///
  /// In he, this message translates to:
  /// **'שמירת {n} מיקומים'**
  String locateSaveCount(int n);

  /// No description provided for @locateSaved.
  ///
  /// In he, this message translates to:
  /// **'נשמר'**
  String get locateSaved;

  /// No description provided for @locateSearching.
  ///
  /// In he, this message translates to:
  /// **'מחפשים…'**
  String get locateSearching;

  /// No description provided for @locateNotFound.
  ///
  /// In he, this message translates to:
  /// **'לא נמצא'**
  String get locateNotFound;

  /// No description provided for @locateManual.
  ///
  /// In he, this message translates to:
  /// **'חיפוש ידני'**
  String get locateManual;

  /// No description provided for @locateDrag.
  ///
  /// In he, this message translates to:
  /// **'הזיזו את המפה עד שהסיכה על המקום'**
  String get locateDrag;

  /// No description provided for @locateHere.
  ///
  /// In he, this message translates to:
  /// **'המקום כאן'**
  String get locateHere;

  /// No description provided for @placeUpdated.
  ///
  /// In he, this message translates to:
  /// **'{name} עודכן'**
  String placeUpdated(String name);

  /// No description provided for @placeCategory.
  ///
  /// In he, this message translates to:
  /// **'קטגוריה'**
  String get placeCategory;

  /// No description provided for @placePlanDay.
  ///
  /// In he, this message translates to:
  /// **'לשבץ ביום?'**
  String get placePlanDay;

  /// No description provided for @placePoolOnly.
  ///
  /// In he, this message translates to:
  /// **'רק למאגר'**
  String get placePoolOnly;

  /// No description provided for @placeNoDay.
  ///
  /// In he, this message translates to:
  /// **'בלי יום'**
  String get placeNoDay;

  /// No description provided for @placeWhatToAdd.
  ///
  /// In he, this message translates to:
  /// **'מה להוסיף עליו?'**
  String get placeWhatToAdd;

  /// No description provided for @placeLinkHint.
  ///
  /// In he, this message translates to:
  /// **'קישור לכתבה, רילס או טיקטוק'**
  String get placeLinkHint;

  /// No description provided for @placeUpdateExisting.
  ///
  /// In he, this message translates to:
  /// **'עדכון המקום הקיים'**
  String get placeUpdateExisting;

  /// No description provided for @placeIsOther.
  ///
  /// In he, this message translates to:
  /// **'זה מקום אחר, להוסיף כחדש'**
  String get placeIsOther;

  /// No description provided for @placeAddToDay.
  ///
  /// In he, this message translates to:
  /// **'הוספה ליום'**
  String get placeAddToDay;

  /// No description provided for @placeAlready.
  ///
  /// In he, this message translates to:
  /// **'המקום הזה כבר במאגר'**
  String get placeAlready;

  /// No description provided for @placeLocated.
  ///
  /// In he, this message translates to:
  /// **'המיקום נמצא, יופיע על המפה'**
  String get placeLocated;

  /// No description provided for @placeNoResults.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו. אפשר לשמור בלי מיקום, או להדביק קישור מגוגל מפות.'**
  String get placeNoResults;

  /// No description provided for @dayAdded.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{מקום אחד נוסף ל{day}} other{{n} מקומות נוספו ל{day}}}'**
  String dayAdded(int n, String day);

  /// No description provided for @dayUndoFailed.
  ///
  /// In he, this message translates to:
  /// **'הביטול נכשל. בדקו את החיבור ונסו שוב.'**
  String get dayUndoFailed;

  /// No description provided for @dayAddTo.
  ///
  /// In he, this message translates to:
  /// **'הוספה ל{day}'**
  String dayAddTo(String day);

  /// No description provided for @dayFrom.
  ///
  /// In he, this message translates to:
  /// **'החל מ־{time}'**
  String dayFrom(String time);

  /// No description provided for @dayAtEnd.
  ///
  /// In he, this message translates to:
  /// **'בסוף היום'**
  String get dayAtEnd;

  /// No description provided for @dayFromPool.
  ///
  /// In he, this message translates to:
  /// **'מהמאגר'**
  String get dayFromPool;

  /// No description provided for @dayPoolEmpty.
  ///
  /// In he, this message translates to:
  /// **'המאגר עוד ריק. אפשר להוסיף מקום חדש.'**
  String get dayPoolEmpty;

  /// No description provided for @dayNoSuchPlace.
  ///
  /// In he, this message translates to:
  /// **'אין במאגר מקום כזה.'**
  String get dayNoSuchPlace;

  /// No description provided for @dayAlreadyOn.
  ///
  /// In he, this message translates to:
  /// **'כבר ב{days}'**
  String dayAlreadyOn(String days);

  /// No description provided for @dayPick.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =0{בחרו מקומות להוספה} =1{הוספת מקום אחד} other{הוספת {n} מקומות}}'**
  String dayPick(int n);

  /// No description provided for @todayTitleIn.
  ///
  /// In he, this message translates to:
  /// **'יום {day} ב{city}'**
  String todayTitleIn(int day, String city);

  /// No description provided for @todayIn.
  ///
  /// In he, this message translates to:
  /// **'בעוד {n} דק׳'**
  String todayIn(int n);

  /// No description provided for @todayInHours.
  ///
  /// In he, this message translates to:
  /// **'בעוד {h} ש׳ {n} דק׳'**
  String todayInHours(int h, int n);

  /// No description provided for @todayNext.
  ///
  /// In he, this message translates to:
  /// **'הבא בתור'**
  String get todayNext;

  /// No description provided for @durHour.
  ///
  /// In he, this message translates to:
  /// **'שעה'**
  String get durHour;

  /// No description provided for @durHourHalf.
  ///
  /// In he, this message translates to:
  /// **'שעה וחצי'**
  String get durHourHalf;

  /// No description provided for @durTwoHours.
  ///
  /// In he, this message translates to:
  /// **'שעתיים'**
  String get durTwoHours;

  /// No description provided for @durMinutes.
  ///
  /// In he, this message translates to:
  /// **'{n} דק׳'**
  String durMinutes(int n);

  /// No description provided for @durHours.
  ///
  /// In he, this message translates to:
  /// **'{n} ש׳'**
  String durHours(String n);

  /// No description provided for @todayDone.
  ///
  /// In he, this message translates to:
  /// **'הושלם'**
  String get todayDone;

  /// No description provided for @todayFree.
  ///
  /// In he, this message translates to:
  /// **'פנוי {from} עד {to}'**
  String todayFree(String from, String to);

  /// No description provided for @todayAddHere.
  ///
  /// In he, this message translates to:
  /// **'הוספה כאן'**
  String get todayAddHere;

  /// No description provided for @todayEmpty.
  ///
  /// In he, this message translates to:
  /// **'היום הזה עוד ריק. הוסיפו מקומות מהמאגר.'**
  String get todayEmpty;

  /// No description provided for @mapDayEmpty.
  ///
  /// In he, this message translates to:
  /// **'אין ביום הזה מקומות עם מיקום. הוסיפו מקומות מהמאגר או בכפתור הפלוס.'**
  String get mapDayEmpty;

  /// No description provided for @mapPoolEmpty.
  ///
  /// In he, this message translates to:
  /// **'אין עדיין מקומות עם מיקום במאגר.'**
  String get mapPoolEmpty;

  /// No description provided for @yourTrips.
  ///
  /// In he, this message translates to:
  /// **'הטיולים שלך'**
  String get yourTrips;

  /// No description provided for @tripsLoadFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לטעון את הטיולים.'**
  String get tripsLoadFailed;

  /// No description provided for @allTrips.
  ///
  /// In he, this message translates to:
  /// **'לכל הטיולים'**
  String get allTrips;

  /// No description provided for @tripOpenNow.
  ///
  /// In he, this message translates to:
  /// **'פתוח עכשיו'**
  String get tripOpenNow;

  /// No description provided for @secDocuments.
  ///
  /// In he, this message translates to:
  /// **'מסמכים'**
  String get secDocuments;

  /// No description provided for @secBookings.
  ///
  /// In he, this message translates to:
  /// **'הזמנות'**
  String get secBookings;

  /// No description provided for @secMoney.
  ///
  /// In he, this message translates to:
  /// **'כסף ותקשורת'**
  String get secMoney;

  /// No description provided for @secHome.
  ///
  /// In he, this message translates to:
  /// **'בבית'**
  String get secHome;

  /// No description provided for @secEssentials.
  ///
  /// In he, this message translates to:
  /// **'חובה'**
  String get secEssentials;

  /// No description provided for @secClothes.
  ///
  /// In he, this message translates to:
  /// **'בגדים'**
  String get secClothes;

  /// No description provided for @secHealth.
  ///
  /// In he, this message translates to:
  /// **'טיפוח ובריאות'**
  String get secHealth;

  /// No description provided for @secGear.
  ///
  /// In he, this message translates to:
  /// **'ציוד'**
  String get secGear;

  /// No description provided for @dueOnDay.
  ///
  /// In he, this message translates to:
  /// **'ביום הטיסה'**
  String get dueOnDay;

  /// No description provided for @dueDays.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{יום לפני} =2{יומיים לפני} other{{n} ימים לפני}}'**
  String dueDays(int n);

  /// No description provided for @dueWeek.
  ///
  /// In he, this message translates to:
  /// **'שבוע לפני'**
  String get dueWeek;

  /// No description provided for @dueTwoWeeks.
  ///
  /// In he, this message translates to:
  /// **'שבועיים לפני'**
  String get dueTwoWeeks;

  /// No description provided for @dueMonth.
  ///
  /// In he, this message translates to:
  /// **'חודש לפני'**
  String get dueMonth;

  /// No description provided for @dueTwoMonths.
  ///
  /// In he, this message translates to:
  /// **'חודשיים לפני'**
  String get dueTwoMonths;

  /// No description provided for @ideaPassportValid.
  ///
  /// In he, this message translates to:
  /// **'דרכון בתוקף לחצי שנה לפחות'**
  String get ideaPassportValid;

  /// No description provided for @ideaInsurance.
  ///
  /// In he, this message translates to:
  /// **'ביטוח נסיעות'**
  String get ideaInsurance;

  /// No description provided for @ideaCheckIn.
  ///
  /// In he, this message translates to:
  /// **'צ׳ק-אין לטיסה'**
  String get ideaCheckIn;

  /// No description provided for @ideaFlights.
  ///
  /// In he, this message translates to:
  /// **'טיסות הלוך וחזור'**
  String get ideaFlights;

  /// No description provided for @ideaHotel.
  ///
  /// In he, this message translates to:
  /// **'מלון לכל הלילות'**
  String get ideaHotel;

  /// No description provided for @ideaTransfer.
  ///
  /// In he, this message translates to:
  /// **'הסעה משדה התעופה'**
  String get ideaTransfer;

  /// No description provided for @ideaCash.
  ///
  /// In he, this message translates to:
  /// **'להזמין מזומן ({currency})'**
  String ideaCash(String currency);

  /// No description provided for @ideaCard.
  ///
  /// In he, this message translates to:
  /// **'לבדוק שהאשראי עובד בחו״ל'**
  String get ideaCard;

  /// No description provided for @ideaEsim.
  ///
  /// In he, this message translates to:
  /// **'eSIM או חבילת גלישה'**
  String get ideaEsim;

  /// No description provided for @ideaMaps.
  ///
  /// In he, this message translates to:
  /// **'להוריד מפות אופליין'**
  String get ideaMaps;

  /// No description provided for @ideaMapsOf.
  ///
  /// In he, this message translates to:
  /// **'להוריד מפות אופליין של {place}'**
  String ideaMapsOf(String place);

  /// No description provided for @ideaPlants.
  ///
  /// In he, this message translates to:
  /// **'מישהו שישקה את העציצים'**
  String get ideaPlants;

  /// No description provided for @ideaFridge.
  ///
  /// In he, this message translates to:
  /// **'לרוקן את המקרר ולכבות את הדוד'**
  String get ideaFridge;

  /// No description provided for @ideaPassport.
  ///
  /// In he, this message translates to:
  /// **'דרכון'**
  String get ideaPassport;

  /// No description provided for @ideaWallet.
  ///
  /// In he, this message translates to:
  /// **'ארנק וכרטיס אשראי'**
  String get ideaWallet;

  /// No description provided for @ideaCharger.
  ///
  /// In he, this message translates to:
  /// **'מטען וסוללה ניידת'**
  String get ideaCharger;

  /// No description provided for @ideaAdapter.
  ///
  /// In he, this message translates to:
  /// **'מתאם חשמל לשקע {plugs}'**
  String ideaAdapter(String plugs);

  /// No description provided for @ideaPlugOr.
  ///
  /// In he, this message translates to:
  /// **' או '**
  String get ideaPlugOr;

  /// No description provided for @ideaShoes.
  ///
  /// In he, this message translates to:
  /// **'נעלי הליכה נוחות'**
  String get ideaShoes;

  /// No description provided for @ideaCoat.
  ///
  /// In he, this message translates to:
  /// **'מעיל חם'**
  String get ideaCoat;

  /// No description provided for @ideaGloves.
  ///
  /// In he, this message translates to:
  /// **'כפפות וכובע'**
  String get ideaGloves;

  /// No description provided for @ideaSunHat.
  ///
  /// In he, this message translates to:
  /// **'כובע ומשקפי שמש'**
  String get ideaSunHat;

  /// No description provided for @ideaSwimsuit.
  ///
  /// In he, this message translates to:
  /// **'בגד ים וכפכפים למרחצאות'**
  String get ideaSwimsuit;

  /// No description provided for @ideaMedicine.
  ///
  /// In he, this message translates to:
  /// **'תרופות קבועות'**
  String get ideaMedicine;

  /// No description provided for @ideaToiletries.
  ///
  /// In he, this message translates to:
  /// **'תיק רחצה'**
  String get ideaToiletries;

  /// No description provided for @ideaHeadphones.
  ///
  /// In he, this message translates to:
  /// **'אוזניות'**
  String get ideaHeadphones;

  /// No description provided for @ideaLiquids.
  ///
  /// In he, this message translates to:
  /// **'שקית שקופה לנוזלים לטיסה'**
  String get ideaLiquids;

  /// No description provided for @checkWhatPack.
  ///
  /// In he, this message translates to:
  /// **'מה לארוז?'**
  String get checkWhatPack;

  /// No description provided for @checkWhatDo.
  ///
  /// In he, this message translates to:
  /// **'מה צריך לעשות?'**
  String get checkWhatDo;

  /// No description provided for @checkNotSaved.
  ///
  /// In he, this message translates to:
  /// **'לא נשמר. בדקו את החיבור ונסו שוב.'**
  String get checkNotSaved;

  /// No description provided for @checkNewItem.
  ///
  /// In he, this message translates to:
  /// **'פריט חדש לאריזה'**
  String get checkNewItem;

  /// No description provided for @checkEditItem.
  ///
  /// In he, this message translates to:
  /// **'עריכת פריט'**
  String get checkEditItem;

  /// No description provided for @checkNewTask.
  ///
  /// In he, this message translates to:
  /// **'משימה חדשה'**
  String get checkNewTask;

  /// No description provided for @checkEditTask.
  ///
  /// In he, this message translates to:
  /// **'עריכת משימה'**
  String get checkEditTask;

  /// No description provided for @checkPackHint.
  ///
  /// In he, this message translates to:
  /// **'מה לארוז'**
  String get checkPackHint;

  /// No description provided for @checkTaskHint.
  ///
  /// In he, this message translates to:
  /// **'מה צריך לעשות'**
  String get checkTaskHint;

  /// No description provided for @checkGroup.
  ///
  /// In he, this message translates to:
  /// **'קבוצה'**
  String get checkGroup;

  /// No description provided for @checkTopic.
  ///
  /// In he, this message translates to:
  /// **'נושא'**
  String get checkTopic;

  /// No description provided for @checkByWhen.
  ///
  /// In he, this message translates to:
  /// **'עד מתי'**
  String get checkByWhen;

  /// No description provided for @checkNoDate.
  ///
  /// In he, this message translates to:
  /// **'בלי מועד'**
  String get checkNoDate;

  /// No description provided for @checkWho.
  ///
  /// In he, this message translates to:
  /// **'מי'**
  String get checkWho;

  /// No description provided for @checkAnyone.
  ///
  /// In he, this message translates to:
  /// **'מישהו מאיתנו'**
  String get checkAnyone;

  /// No description provided for @checkEachPerson.
  ///
  /// In he, this message translates to:
  /// **'כל אחד בנפרד'**
  String get checkEachPerson;

  /// No description provided for @checkNote.
  ///
  /// In he, this message translates to:
  /// **'הערה (לא חובה)'**
  String get checkNote;

  /// No description provided for @checkAdd.
  ///
  /// In he, this message translates to:
  /// **'הוספה לרשימה'**
  String get checkAdd;

  /// No description provided for @checkNotDeleted.
  ///
  /// In he, this message translates to:
  /// **'לא נמחק. בדקו את החיבור ונסו שוב.'**
  String get checkNotDeleted;

  /// No description provided for @checkDelete.
  ///
  /// In he, this message translates to:
  /// **'מחיקה מהרשימה'**
  String get checkDelete;

  /// No description provided for @checkNotAdded.
  ///
  /// In he, this message translates to:
  /// **'לא נוסף. בדקו את החיבור ונסו שוב.'**
  String get checkNotAdded;

  /// No description provided for @checkIdeasTitle.
  ///
  /// In he, this message translates to:
  /// **'רעיונות לרשימה'**
  String get checkIdeasTitle;

  /// No description provided for @checkIdeasHint.
  ///
  /// In he, this message translates to:
  /// **'לפי {place} והתאריכים. אפשר להוריד סימון ממה שלא צריך.'**
  String checkIdeasHint(String place);

  /// No description provided for @checkIdeasNone.
  ///
  /// In he, this message translates to:
  /// **'כל הרעיונות כבר ברשימה.'**
  String get checkIdeasNone;

  /// No description provided for @checkTasks.
  ///
  /// In he, this message translates to:
  /// **'משימות'**
  String get checkTasks;

  /// No description provided for @checkPacking.
  ///
  /// In he, this message translates to:
  /// **'אריזה'**
  String get checkPacking;

  /// No description provided for @checkAddCount.
  ///
  /// In he, this message translates to:
  /// **'הוספת {n} לרשימה'**
  String checkAddCount(int n);

  /// No description provided for @checkSomeone.
  ///
  /// In he, this message translates to:
  /// **'מישהו מהטיול'**
  String get checkSomeone;

  /// No description provided for @checkDaysLeft.
  ///
  /// In he, this message translates to:
  /// **'עוד {n} ימים'**
  String checkDaysLeft(int n);

  /// No description provided for @checkFlyTomorrow.
  ///
  /// In he, this message translates to:
  /// **'טסים מחר'**
  String get checkFlyTomorrow;

  /// No description provided for @checkFlyToday.
  ///
  /// In he, this message translates to:
  /// **'טסים היום'**
  String get checkFlyToday;

  /// No description provided for @checkStarted.
  ///
  /// In he, this message translates to:
  /// **'הטיול התחיל'**
  String get checkStarted;

  /// No description provided for @checkTickFailed.
  ///
  /// In he, this message translates to:
  /// **'הסימון לא נשמר. בדקו את החיבור ונסו שוב.'**
  String get checkTickFailed;

  /// No description provided for @checkTitle.
  ///
  /// In he, this message translates to:
  /// **'לפני הטיול'**
  String get checkTitle;

  /// No description provided for @checkIdeas.
  ///
  /// In he, this message translates to:
  /// **'רעיונות'**
  String get checkIdeas;

  /// No description provided for @checkItem.
  ///
  /// In he, this message translates to:
  /// **'פריט'**
  String get checkItem;

  /// No description provided for @checkTask.
  ///
  /// In he, this message translates to:
  /// **'משימה'**
  String get checkTask;

  /// No description provided for @checkProgress.
  ///
  /// In he, this message translates to:
  /// **'משימות {done}/{total} · האריזה שלי {packed}/{toPack}'**
  String checkProgress(int done, int total, int packed, int toPack);

  /// No description provided for @checkTasksOf.
  ///
  /// In he, this message translates to:
  /// **'משימות {done}/{total}'**
  String checkTasksOf(int done, int total);

  /// No description provided for @checkNoTasks.
  ///
  /// In he, this message translates to:
  /// **'עוד אין משימות. אפשר להתחיל מרשימה מוכנה לפי היעד והתאריכים, ולמחוק מה שלא צריך.'**
  String get checkNoTasks;

  /// No description provided for @checkMine.
  ///
  /// In he, this message translates to:
  /// **'שלי'**
  String get checkMine;

  /// No description provided for @checkOpen.
  ///
  /// In he, this message translates to:
  /// **'פתוחות'**
  String get checkOpen;

  /// No description provided for @checkEveryone.
  ///
  /// In he, this message translates to:
  /// **'כולם'**
  String get checkEveryone;

  /// No description provided for @checkAllDone.
  ///
  /// In he, this message translates to:
  /// **'הכל בוצע, אפשר לטוס!'**
  String get checkAllDone;

  /// No description provided for @checkLate.
  ///
  /// In he, this message translates to:
  /// **'באיחור · היה עד {date}'**
  String checkLate(String date);

  /// No description provided for @checkDue.
  ///
  /// In he, this message translates to:
  /// **'עד {date} · {when}'**
  String checkDue(String date, String when);

  /// No description provided for @checkAuto.
  ///
  /// In he, this message translates to:
  /// **'סומן לבד: יש מלון בלינה'**
  String get checkAuto;

  /// No description provided for @checkEachOf.
  ///
  /// In he, this message translates to:
  /// **'כל אחד בנפרד · {n} מתוך {total}'**
  String checkEachOf(int n, int total);

  /// No description provided for @checkDoneBy.
  ///
  /// In he, this message translates to:
  /// **'בוצע · {name}'**
  String checkDoneBy(String name);

  /// No description provided for @checkNoPacking.
  ///
  /// In he, this message translates to:
  /// **'רשימת האריזה ריקה. כל אחד מסמן את מה שהוא ארז, אז אותה רשימה עובדת לכולם.'**
  String get checkNoPacking;

  /// No description provided for @checkPackedOf.
  ///
  /// In he, this message translates to:
  /// **'ארוזים {n}/{total}'**
  String checkPackedOf(int n, int total);

  /// No description provided for @checkOwnOnly.
  ///
  /// In he, this message translates to:
  /// **'כל אחד מסמן רק את מה שהוא ארז'**
  String get checkOwnOnly;

  /// No description provided for @checkLongPress.
  ///
  /// In he, this message translates to:
  /// **'לחיצה ארוכה על פריט לעריכה או מחיקה'**
  String get checkLongPress;

  /// No description provided for @checkReady.
  ///
  /// In he, this message translates to:
  /// **'מוכנים'**
  String get checkReady;

  /// No description provided for @checkReadyList.
  ///
  /// In he, this message translates to:
  /// **'רשימה מוכנה'**
  String get checkReadyList;

  /// No description provided for @checkAddOwn.
  ///
  /// In he, this message translates to:
  /// **'להוסיף לבד'**
  String get checkAddOwn;

  /// No description provided for @shareTitle.
  ///
  /// In he, this message translates to:
  /// **'שיתוף לטיול'**
  String get shareTitle;

  /// No description provided for @shareNoTrips.
  ///
  /// In he, this message translates to:
  /// **'עוד אין טיולים. צרו טיול באתר ונסו שוב.'**
  String get shareNoTrips;

  /// No description provided for @shareWhichTrip.
  ///
  /// In he, this message translates to:
  /// **'לאיזה טיול'**
  String get shareWhichTrip;

  /// No description provided for @shareNoLink.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו קישור בשיתוף. שתפו קישור לסרטון או לכתבה.'**
  String get shareNoLink;

  /// No description provided for @shareWillFind.
  ///
  /// In he, this message translates to:
  /// **'נמצא בזה מקומות'**
  String get shareWillFind;

  /// No description provided for @newSearchFailed.
  ///
  /// In he, this message translates to:
  /// **'החיפוש לא עבד. בדקו את החיבור ונסו שוב.'**
  String get newSearchFailed;

  /// No description provided for @newNameTo.
  ///
  /// In he, this message translates to:
  /// **'טיול ל{places}'**
  String newNameTo(String places);

  /// No description provided for @newMoney.
  ///
  /// In he, this message translates to:
  /// **'מטבעות'**
  String get newMoney;

  /// No description provided for @newLocalMoney.
  ///
  /// In he, this message translates to:
  /// **'מטבע מקומי'**
  String get newLocalMoney;

  /// No description provided for @newHomeMoney.
  ///
  /// In he, this message translates to:
  /// **'מטבע הבית'**
  String get newHomeMoney;

  /// No description provided for @newInviteFailed.
  ///
  /// In he, this message translates to:
  /// **'הטיול נוצר, אבל לא הצלחנו להזמין את {names}. אפשר לנסות שוב מתוך הטיול.'**
  String newInviteFailed(String names);

  /// No description provided for @newFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו ליצור את הטיול. נסו שוב.'**
  String get newFailed;

  /// No description provided for @newStep.
  ///
  /// In he, this message translates to:
  /// **'{n} מתוך 3'**
  String newStep(int n);

  /// No description provided for @newWhere.
  ///
  /// In he, this message translates to:
  /// **'לאן נוסעים?'**
  String get newWhere;

  /// No description provided for @newRemove.
  ///
  /// In he, this message translates to:
  /// **'הסרת {name}'**
  String newRemove(String name);

  /// No description provided for @newCityHint.
  ///
  /// In he, this message translates to:
  /// **'עיר, למשל רומא'**
  String get newCityHint;

  /// No description provided for @newMoreCity.
  ///
  /// In he, this message translates to:
  /// **'עוד עיר…'**
  String get newMoreCity;

  /// No description provided for @newName.
  ///
  /// In he, this message translates to:
  /// **'שם הטיול'**
  String get newName;

  /// No description provided for @newSuggestion.
  ///
  /// In he, this message translates to:
  /// **'הצעה'**
  String get newSuggestion;

  /// No description provided for @newPickMoney.
  ///
  /// In he, this message translates to:
  /// **'באיזה מטבע משלמים שם? בחרו מטבע מקומי.'**
  String get newPickMoney;

  /// No description provided for @newMoneyLine.
  ///
  /// In he, this message translates to:
  /// **'מטבע מקומי {local} · מטבע הבית {home}'**
  String newMoneyLine(String local, String home);

  /// No description provided for @newNextWhen.
  ///
  /// In he, this message translates to:
  /// **'הבא: מתי?'**
  String get newNextWhen;

  /// No description provided for @newPickDay.
  ///
  /// In he, this message translates to:
  /// **'בחרו יום'**
  String get newPickDay;

  /// No description provided for @newWhen.
  ///
  /// In he, this message translates to:
  /// **'מתי?'**
  String get newWhen;

  /// No description provided for @newLeave.
  ///
  /// In he, this message translates to:
  /// **'יציאה'**
  String get newLeave;

  /// No description provided for @newReturn.
  ///
  /// In he, this message translates to:
  /// **'חזרה'**
  String get newReturn;

  /// No description provided for @newLength.
  ///
  /// In he, this message translates to:
  /// **'{days}, {nights}'**
  String newLength(String days, String nights);

  /// No description provided for @newNextWho.
  ///
  /// In he, this message translates to:
  /// **'הבא: מי מצטרף?'**
  String get newNextWho;

  /// No description provided for @newWho.
  ///
  /// In he, this message translates to:
  /// **'מי מצטרף?'**
  String get newWho;

  /// No description provided for @newWhoHint.
  ///
  /// In he, this message translates to:
  /// **'הזינו את המייל שאיתו הם נכנסים לאפליקציה. ההזמנה תחכה להם שם.'**
  String get newWhoHint;

  /// No description provided for @newBadMail.
  ///
  /// In he, this message translates to:
  /// **'״{mail}״ לא נראה כמו מייל.'**
  String newBadMail(String mail);

  /// No description provided for @newSkip.
  ///
  /// In he, this message translates to:
  /// **'אפשר גם לדלג ולהזמין אחר כך.'**
  String get newSkip;

  /// No description provided for @newPreview.
  ///
  /// In he, this message translates to:
  /// **'ככה זה ייראה'**
  String get newPreview;

  /// No description provided for @newWith.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{עם עוד מישהו} other{עם עוד {n}}}'**
  String newWith(int n);

  /// No description provided for @newCreating.
  ///
  /// In he, this message translates to:
  /// **'יוצרים…'**
  String get newCreating;

  /// No description provided for @newGo.
  ///
  /// In he, this message translates to:
  /// **'יוצאים לדרך'**
  String get newGo;

  /// No description provided for @newPrevMonth.
  ///
  /// In he, this message translates to:
  /// **'החודש הקודם'**
  String get newPrevMonth;

  /// No description provided for @newNextMonth.
  ///
  /// In he, this message translates to:
  /// **'החודש הבא'**
  String get newNextMonth;

  /// No description provided for @stayDates.
  ///
  /// In he, this message translates to:
  /// **'צ׳ק-אין וצ׳ק-אאוט'**
  String get stayDates;

  /// No description provided for @stayNeedsName.
  ///
  /// In he, this message translates to:
  /// **'צריך שם למלון.'**
  String get stayNeedsName;

  /// No description provided for @stayBadPrice.
  ///
  /// In he, this message translates to:
  /// **'המחיר לא נראה כמו מספר.'**
  String get stayBadPrice;

  /// No description provided for @staySaveFailed.
  ///
  /// In he, this message translates to:
  /// **'המלון לא נשמר. בדקו את החיבור ונסו שוב.'**
  String get staySaveFailed;

  /// No description provided for @stayNew.
  ///
  /// In he, this message translates to:
  /// **'מלון חדש'**
  String get stayNew;

  /// No description provided for @stayEdit.
  ///
  /// In he, this message translates to:
  /// **'עריכת מלון'**
  String get stayEdit;

  /// No description provided for @stayName.
  ///
  /// In he, this message translates to:
  /// **'שם המלון או קישור מגוגל מפות'**
  String get stayName;

  /// No description provided for @stayFind.
  ///
  /// In he, this message translates to:
  /// **'חיפוש מיקום'**
  String get stayFind;

  /// No description provided for @stayAddress.
  ///
  /// In he, this message translates to:
  /// **'כתובת (כמו באישור ההזמנה)'**
  String get stayAddress;

  /// No description provided for @stayCity.
  ///
  /// In he, this message translates to:
  /// **'עיר'**
  String get stayCity;

  /// No description provided for @stayDatesLabel.
  ///
  /// In he, this message translates to:
  /// **'תאריכים'**
  String get stayDatesLabel;

  /// No description provided for @stayConfirmation.
  ///
  /// In he, this message translates to:
  /// **'מספר אישור'**
  String get stayConfirmation;

  /// No description provided for @stayProvider.
  ///
  /// In he, this message translates to:
  /// **'הוזמן דרך (Booking, Airbnb…)'**
  String get stayProvider;

  /// No description provided for @stayTotal.
  ///
  /// In he, this message translates to:
  /// **'מחיר כולל'**
  String get stayTotal;

  /// No description provided for @optional.
  ///
  /// In he, this message translates to:
  /// **'לא חובה'**
  String get optional;

  /// No description provided for @stayPaidHint.
  ///
  /// In he, this message translates to:
  /// **'מלון ששולם עם מחיר נכנס גם להוצאות.'**
  String get stayPaidHint;

  /// No description provided for @stayMore.
  ///
  /// In he, this message translates to:
  /// **'עוד פרטים: שעות, טלפון, ביטול, הערות'**
  String get stayMore;

  /// No description provided for @stayInFrom.
  ///
  /// In he, this message translates to:
  /// **'צ׳ק-אין משעה'**
  String get stayInFrom;

  /// No description provided for @stayOutBy.
  ///
  /// In he, this message translates to:
  /// **'צ׳ק-אאוט עד'**
  String get stayOutBy;

  /// No description provided for @stayCancelBy.
  ///
  /// In he, this message translates to:
  /// **'ביטול חינם עד'**
  String get stayCancelBy;

  /// No description provided for @phone.
  ///
  /// In he, this message translates to:
  /// **'טלפון'**
  String get phone;

  /// No description provided for @stayLink.
  ///
  /// In he, this message translates to:
  /// **'קישור להזמנה'**
  String get stayLink;

  /// No description provided for @stayNotes.
  ///
  /// In he, this message translates to:
  /// **'הערות: קוד לכספת, ארוחת בוקר, חניה…'**
  String get stayNotes;

  /// No description provided for @stayAdd.
  ///
  /// In he, this message translates to:
  /// **'הוספת המלון'**
  String get stayAdd;

  /// No description provided for @notEntered.
  ///
  /// In he, this message translates to:
  /// **'לא הוזן'**
  String get notEntered;

  /// No description provided for @staysTitle.
  ///
  /// In he, this message translates to:
  /// **'לינה'**
  String get staysTitle;

  /// No description provided for @stayHotel.
  ///
  /// In he, this message translates to:
  /// **'מלון'**
  String get stayHotel;

  /// No description provided for @stayNoCity.
  ///
  /// In he, this message translates to:
  /// **'ללא עיר'**
  String get stayNoCity;

  /// No description provided for @stayDocTitle.
  ///
  /// In he, this message translates to:
  /// **'אישור הזמנה · {name}'**
  String stayDocTitle(String name);

  /// No description provided for @stayTransitNights.
  ///
  /// In he, this message translates to:
  /// **'לילות בדרך'**
  String get stayTransitNights;

  /// No description provided for @stayTransitNight.
  ///
  /// In he, this message translates to:
  /// **'לילה בדרך'**
  String get stayTransitNight;

  /// No description provided for @stayDeleteBody.
  ///
  /// In he, this message translates to:
  /// **'ההוצאה והמסמכים שלו יישארו.'**
  String get stayDeleteBody;

  /// No description provided for @stayCovered.
  ///
  /// In he, this message translates to:
  /// **'{n} מתוך {total} מכוסים'**
  String stayCovered(int n, int total);

  /// No description provided for @stayMissing.
  ///
  /// In he, this message translates to:
  /// **'חסרה לינה ללילה של {date}'**
  String stayMissing(String date);

  /// No description provided for @stayAddThisNight.
  ///
  /// In he, this message translates to:
  /// **'+ מלון ללילה הזה'**
  String get stayAddThisNight;

  /// No description provided for @stayThisTransit.
  ///
  /// In he, this message translates to:
  /// **'הלילה בדרך'**
  String get stayThisTransit;

  /// No description provided for @stayDouble.
  ///
  /// In he, this message translates to:
  /// **'שני מלונות באותו לילה: {dates}. כדאי לבדוק שזה לא כפל הזמנה.'**
  String stayDouble(String dates);

  /// No description provided for @stayNone.
  ///
  /// In he, this message translates to:
  /// **'אין לינה'**
  String get stayNone;

  /// No description provided for @stayNoneOn.
  ///
  /// In he, this message translates to:
  /// **'{date}, אין לינה'**
  String stayNoneOn(String date);

  /// No description provided for @stayOnWay.
  ///
  /// In he, this message translates to:
  /// **'בדרך'**
  String get stayOnWay;

  /// No description provided for @stayEmpty.
  ///
  /// In he, this message translates to:
  /// **'עוד לא הוזנו מלונות'**
  String get stayEmpty;

  /// No description provided for @stayEmptyHint.
  ///
  /// In he, this message translates to:
  /// **'הוסיפו כל מלון שהזמנתם: תאריכים, כתובת ומספר אישור. הוא יופיע בלו״ז, על המפה ובהוצאות.'**
  String get stayEmptyHint;

  /// No description provided for @stayFirst.
  ///
  /// In he, this message translates to:
  /// **'+ מלון ראשון'**
  String get stayFirst;

  /// No description provided for @stayCheckIn.
  ///
  /// In he, this message translates to:
  /// **'צ׳ק-אין'**
  String get stayCheckIn;

  /// No description provided for @stayCheckOut.
  ///
  /// In he, this message translates to:
  /// **'צ׳ק-אאוט'**
  String get stayCheckOut;

  /// No description provided for @stayOpenMaps.
  ///
  /// In he, this message translates to:
  /// **'פתיחה במפות'**
  String get stayOpenMaps;

  /// No description provided for @stayTapCopy.
  ///
  /// In he, this message translates to:
  /// **'אישור · הקשה להעתקה'**
  String get stayTapCopy;

  /// No description provided for @stayPrice.
  ///
  /// In he, this message translates to:
  /// **'מחיר'**
  String get stayPrice;

  /// No description provided for @stayCancelUntil.
  ///
  /// In he, this message translates to:
  /// **'ביטול חינם עד {date}'**
  String stayCancelUntil(String date);

  /// No description provided for @stayPayThere.
  ///
  /// In he, this message translates to:
  /// **'לתשלום במקום. אחרי התשלום זה ייכנס להוצאות.'**
  String get stayPayThere;

  /// No description provided for @stayUpload.
  ///
  /// In he, this message translates to:
  /// **'העלאת אישור'**
  String get stayUpload;

  /// No description provided for @stayBooking.
  ///
  /// In he, this message translates to:
  /// **'להזמנה'**
  String get stayBooking;

  /// No description provided for @stayInExpenses.
  ///
  /// In he, this message translates to:
  /// **'בהוצאות ✓'**
  String get stayInExpenses;

  /// No description provided for @expNeedsAmount.
  ///
  /// In he, this message translates to:
  /// **'כתבו סכום.'**
  String get expNeedsAmount;

  /// No description provided for @expOffline.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור. ההוצאה שמורה בטלפון ותישמר כשהחיבור יחזור.'**
  String get expOffline;

  /// No description provided for @expSaveFailed.
  ///
  /// In he, this message translates to:
  /// **'ההוצאה לא נשמרה. בדקו את החיבור ונסו שוב.'**
  String get expSaveFailed;

  /// No description provided for @expDeleteFailed.
  ///
  /// In he, this message translates to:
  /// **'המחיקה נכשלה. בדקו את החיבור ונסו שוב.'**
  String get expDeleteFailed;

  /// No description provided for @expNew.
  ///
  /// In he, this message translates to:
  /// **'הוצאה חדשה'**
  String get expNew;

  /// No description provided for @expEdit.
  ///
  /// In he, this message translates to:
  /// **'עריכת הוצאה'**
  String get expEdit;

  /// No description provided for @expRate.
  ///
  /// In he, this message translates to:
  /// **'שער שנשמר: 1 {currency} = {rate} {home}'**
  String expRate(String currency, String rate, String home);

  /// No description provided for @expWhat.
  ///
  /// In he, this message translates to:
  /// **'על מה'**
  String get expWhat;

  /// No description provided for @expDescription.
  ///
  /// In he, this message translates to:
  /// **'תיאור (לא חובה)'**
  String get expDescription;

  /// No description provided for @expWhoPaid.
  ///
  /// In he, this message translates to:
  /// **'מי שילם'**
  String get expWhoPaid;

  /// No description provided for @expWhen.
  ///
  /// In he, this message translates to:
  /// **'מתי'**
  String get expWhen;

  /// No description provided for @expNoLink.
  ///
  /// In he, this message translates to:
  /// **'בלי קישור ללו״ז'**
  String get expNoLink;

  /// No description provided for @expShared.
  ///
  /// In he, this message translates to:
  /// **'הוצאה משותפת'**
  String get expShared;

  /// No description provided for @expSharedHint.
  ///
  /// In he, this message translates to:
  /// **'מתחלקת חצי־חצי'**
  String get expSharedHint;

  /// No description provided for @expPersonalHint.
  ///
  /// In he, this message translates to:
  /// **'אישית: לא נכנסת לחשבון ביניכם'**
  String get expPersonalHint;

  /// No description provided for @add.
  ///
  /// In he, this message translates to:
  /// **'הוספה'**
  String get add;

  /// No description provided for @expDeleteYes.
  ///
  /// In he, this message translates to:
  /// **'כן, למחוק'**
  String get expDeleteYes;

  /// No description provided for @expDelete.
  ///
  /// In he, this message translates to:
  /// **'מחיקת ההוצאה'**
  String get expDelete;

  /// No description provided for @expNameFailed.
  ///
  /// In he, this message translates to:
  /// **'השם לא נשמר. בדקו את החיבור.'**
  String get expNameFailed;

  /// No description provided for @expSummary.
  ///
  /// In he, this message translates to:
  /// **'סיכום'**
  String get expSummary;

  /// No description provided for @expWhoOwes.
  ///
  /// In he, this message translates to:
  /// **'מי חייב למי'**
  String get expWhoOwes;

  /// No description provided for @expNeedTwo.
  ///
  /// In he, this message translates to:
  /// **'צריך שני חברים בטיול כדי לחשב.'**
  String get expNeedTwo;

  /// No description provided for @expEven.
  ///
  /// In he, this message translates to:
  /// **'אתם מאוזנים 🎉'**
  String get expEven;

  /// No description provided for @expSplitNote.
  ///
  /// In he, this message translates to:
  /// **'הוצאות משותפות מתחלקות חצי־חצי. הוצאות אישיות לא נספרות.'**
  String get expSplitNote;

  /// No description provided for @expPersonalPart.
  ///
  /// In he, this message translates to:
  /// **'מזה אישי {amount}'**
  String expPersonalPart(String amount);

  /// No description provided for @expByCategory.
  ///
  /// In he, this message translates to:
  /// **'לפי קטגוריה'**
  String get expByCategory;

  /// No description provided for @expNoneYet.
  ///
  /// In he, this message translates to:
  /// **'אין עדיין הוצאות.'**
  String get expNoneYet;

  /// No description provided for @expMyName.
  ///
  /// In he, this message translates to:
  /// **'השם שלי ברשימה'**
  String get expMyName;

  /// No description provided for @expNameHint.
  ///
  /// In he, this message translates to:
  /// **'למשל: שחר'**
  String get expNameHint;

  /// No description provided for @expPartner.
  ///
  /// In he, this message translates to:
  /// **'השותף/ה'**
  String get expPartner;

  /// No description provided for @expTitle.
  ///
  /// In he, this message translates to:
  /// **'הוצאות'**
  String get expTitle;

  /// No description provided for @expSummaryButton.
  ///
  /// In he, this message translates to:
  /// **'סיכום וחשבון'**
  String get expSummaryButton;

  /// No description provided for @expOne.
  ///
  /// In he, this message translates to:
  /// **'הוצאה'**
  String get expOne;

  /// No description provided for @expEmpty.
  ///
  /// In he, this message translates to:
  /// **'עוד אין הוצאות.\nלחצו על ״הוצאה״ כדי להוסיף את הראשונה.'**
  String get expEmpty;

  /// No description provided for @expTodayOn.
  ///
  /// In he, this message translates to:
  /// **'היום · {date}'**
  String expTodayOn(String date);

  /// No description provided for @expYesterdayOn.
  ///
  /// In he, this message translates to:
  /// **'אתמול · {date}'**
  String expYesterdayOn(String date);

  /// No description provided for @expTotal.
  ///
  /// In he, this message translates to:
  /// **'סה״כ עד עכשיו'**
  String get expTotal;

  /// No description provided for @expCount.
  ///
  /// In he, this message translates to:
  /// **'{n} הוצאות'**
  String expCount(int n);

  /// No description provided for @expPersonal.
  ///
  /// In he, this message translates to:
  /// **'אישי'**
  String get expPersonal;

  /// No description provided for @expWaiting.
  ///
  /// In he, this message translates to:
  /// **'שמורה בטלפון, תישמר כשיחזור החיבור'**
  String get expWaiting;

  /// No description provided for @expPaidBy.
  ///
  /// In he, this message translates to:
  /// **'שילם/ה: {name}'**
  String expPaidBy(String name);

  /// No description provided for @notifTestSent.
  ///
  /// In he, this message translates to:
  /// **'נשלחה! בדקו את הטלפון'**
  String get notifTestSent;

  /// No description provided for @notifTitle.
  ///
  /// In he, this message translates to:
  /// **'התראות'**
  String get notifTitle;

  /// No description provided for @notifTripFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לטעון את הטיול'**
  String get notifTripFailed;

  /// No description provided for @notifThisTrip.
  ///
  /// In he, this message translates to:
  /// **'ספירה לאחור לטיול הזה'**
  String get notifThisTrip;

  /// No description provided for @notifPast.
  ///
  /// In he, this message translates to:
  /// **'כבר עבר'**
  String get notifPast;

  /// No description provided for @notifHint.
  ///
  /// In he, this message translates to:
  /// **'ההתראות נקבעות לפי השעה בטלפון שלך, ומתעדכנות בכל פעם שפותחים את האפליקציה, גם אם תאריכי הטיול השתנו.'**
  String get notifHint;

  /// No description provided for @notifTest.
  ///
  /// In he, this message translates to:
  /// **'שלחו לי התראת ניסיון'**
  String get notifTest;

  /// No description provided for @notifNextTrip.
  ///
  /// In he, this message translates to:
  /// **'הטיול הבא'**
  String get notifNextTrip;

  /// No description provided for @notifTrip.
  ///
  /// In he, this message translates to:
  /// **'הטיול'**
  String get notifTrip;

  /// No description provided for @notifDays.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{יום} other{ימים}}'**
  String notifDays(int n);

  /// No description provided for @notifBlocked.
  ///
  /// In he, this message translates to:
  /// **'ההתראות של האפליקציה כבויות בטלפון.'**
  String get notifBlocked;

  /// No description provided for @notifTurnOn.
  ///
  /// In he, this message translates to:
  /// **'להפעיל'**
  String get notifTurnOn;

  /// No description provided for @notifChannel.
  ///
  /// In he, this message translates to:
  /// **'ספירה לאחור'**
  String get notifChannel;

  /// No description provided for @notifChannelHint.
  ///
  /// In he, this message translates to:
  /// **'תזכורות שבוע, 3 ימים ויום לפני הטיול, ובבוקר היציאה'**
  String get notifChannelHint;

  /// No description provided for @notifMute.
  ///
  /// In he, this message translates to:
  /// **'השתק את הטיול'**
  String get notifMute;

  /// No description provided for @remWeek.
  ///
  /// In he, this message translates to:
  /// **'שבוע לפני'**
  String get remWeek;

  /// No description provided for @remThreeDays.
  ///
  /// In he, this message translates to:
  /// **'3 ימים לפני'**
  String get remThreeDays;

  /// No description provided for @remDayBefore.
  ///
  /// In he, this message translates to:
  /// **'יום לפני'**
  String get remDayBefore;

  /// No description provided for @remTripDay.
  ///
  /// In he, this message translates to:
  /// **'ביום הטיול'**
  String get remTripDay;

  /// No description provided for @remWeekWhat.
  ///
  /// In he, this message translates to:
  /// **'משימות פתוחות'**
  String get remWeekWhat;

  /// No description provided for @remThreeDaysWhat.
  ///
  /// In he, this message translates to:
  /// **'התקדמות באריזה'**
  String get remThreeDaysWhat;

  /// No description provided for @remDayBeforeWhat.
  ///
  /// In he, this message translates to:
  /// **'מזג אוויר ומסמכים'**
  String get remDayBeforeWhat;

  /// No description provided for @remTripDayWhat.
  ///
  /// In he, this message translates to:
  /// **'הלו״ז של היום'**
  String get remTripDayWhat;

  /// No description provided for @remSkyClear.
  ///
  /// In he, this message translates to:
  /// **'שמיים בהירים'**
  String get remSkyClear;

  /// No description provided for @remSkyPartly.
  ///
  /// In he, this message translates to:
  /// **'מעונן חלקית'**
  String get remSkyPartly;

  /// No description provided for @remSkyCloudy.
  ///
  /// In he, this message translates to:
  /// **'מעונן'**
  String get remSkyCloudy;

  /// No description provided for @remSkyFog.
  ///
  /// In he, this message translates to:
  /// **'ערפל'**
  String get remSkyFog;

  /// No description provided for @remSkyDrizzle.
  ///
  /// In he, this message translates to:
  /// **'טפטוף'**
  String get remSkyDrizzle;

  /// No description provided for @remSkyLightRain.
  ///
  /// In he, this message translates to:
  /// **'גשם קל'**
  String get remSkyLightRain;

  /// No description provided for @remSkyRain.
  ///
  /// In he, this message translates to:
  /// **'גשם'**
  String get remSkyRain;

  /// No description provided for @remSkySnow.
  ///
  /// In he, this message translates to:
  /// **'שלג'**
  String get remSkySnow;

  /// No description provided for @remSkyStorm.
  ///
  /// In he, this message translates to:
  /// **'סופות רעמים'**
  String get remSkyStorm;

  /// No description provided for @remSkyMixed.
  ///
  /// In he, this message translates to:
  /// **'מזג אוויר משתנה'**
  String get remSkyMixed;

  /// No description provided for @remOpenList.
  ///
  /// In he, this message translates to:
  /// **'פתח רשימה'**
  String get remOpenList;

  /// No description provided for @remOpenPacking.
  ///
  /// In he, this message translates to:
  /// **'לאריזה'**
  String get remOpenPacking;

  /// No description provided for @remOpenStays.
  ///
  /// In he, this message translates to:
  /// **'ללינה'**
  String get remOpenStays;

  /// No description provided for @remOpenDocuments.
  ///
  /// In he, this message translates to:
  /// **'למסמכים'**
  String get remOpenDocuments;

  /// No description provided for @remOpenToday.
  ///
  /// In he, this message translates to:
  /// **'לו״ז היום'**
  String get remOpenToday;

  /// No description provided for @remWeekTitle.
  ///
  /// In he, this message translates to:
  /// **'עוד שבוע ב{place}'**
  String remWeekTitle(String place);

  /// No description provided for @remWeekTasks.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =0{כל המשימות ברשימה סגורות. כל הכבוד!} =1{נשארה משימה אחת ברשימה לפני הטיול.} other{נשארו {n} משימות ברשימה לפני הטיול.}}'**
  String remWeekTasks(int n);

  /// No description provided for @remWeekNoStay.
  ///
  /// In he, this message translates to:
  /// **'עוד אין לינה בטיול. זה הזמן לסגור מלון.'**
  String get remWeekNoStay;

  /// No description provided for @remWeekOther.
  ///
  /// In he, this message translates to:
  /// **'זה הזמן לסגור את מה שנשאר לפני הטיול.'**
  String get remWeekOther;

  /// No description provided for @remPackTitle.
  ///
  /// In he, this message translates to:
  /// **'3 ימים לטיסה, מתחילים לארוז'**
  String get remPackTitle;

  /// No description provided for @remPackAll.
  ///
  /// In he, this message translates to:
  /// **'כל הרשימה שלך כבר ארוזה.'**
  String get remPackAll;

  /// No description provided for @remPackSome.
  ///
  /// In he, this message translates to:
  /// **'ארזת {n} מתוך {total} פריטים.'**
  String remPackSome(int n, int total);

  /// No description provided for @remPackOther.
  ///
  /// In he, this message translates to:
  /// **'זה הזמן להוציא את המזוודה.'**
  String get remPackOther;

  /// No description provided for @remFlyTitle.
  ///
  /// In he, this message translates to:
  /// **'מחר טסים!'**
  String get remFlyTitle;

  /// No description provided for @remFlyWeather.
  ///
  /// In he, this message translates to:
  /// **'ב{place} מחר {min}°–{max}°, {sky}.'**
  String remFlyWeather(String place, int min, int max, String sky);

  /// No description provided for @remFlyCheckDocs.
  ///
  /// In he, this message translates to:
  /// **'כדאי לוודא שהדרכונים וכרטיסי הטיסה זמינים.'**
  String get remFlyCheckDocs;

  /// No description provided for @remFlyDocs.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =0{כדאי לשמור את כרטיסי הטיסה והדרכונים במסמכים.} =1{מסמך אחד שמור במסמכים, גם בלי קליטה.} other{{n} מסמכים שמורים במסמכים, גם בלי קליטה.}}'**
  String remFlyDocs(int n);

  /// No description provided for @remDayTitle.
  ///
  /// In he, this message translates to:
  /// **'היום זה קורה'**
  String get remDayTitle;

  /// No description provided for @remDayFirst.
  ///
  /// In he, this message translates to:
  /// **'{name} ב־{time}.'**
  String remDayFirst(String name, String time);

  /// No description provided for @remDayCheckIn.
  ///
  /// In he, this message translates to:
  /// **'צ׳ק־אין ב{name}.'**
  String remDayCheckIn(String name);

  /// No description provided for @remDayCheckInFrom.
  ///
  /// In he, this message translates to:
  /// **'צ׳ק־אין ב{name} מ־{time}.'**
  String remDayCheckInFrom(String name, String time);

  /// No description provided for @remDayThen.
  ///
  /// In he, this message translates to:
  /// **'ואחר כך: {name} ב־{time}.'**
  String remDayThen(String name, String time);

  /// No description provided for @remDayOther.
  ///
  /// In he, this message translates to:
  /// **'נסיעה טובה! הלו״ז של היום מחכה באפליקציה.'**
  String get remDayOther;

  /// No description provided for @distMeters.
  ///
  /// In he, this message translates to:
  /// **'{n} מ׳'**
  String distMeters(int n);

  /// No description provided for @distKm.
  ///
  /// In he, this message translates to:
  /// **'{n} ק״מ'**
  String distKm(String n);

  /// No description provided for @timelineTitle.
  ///
  /// In he, this message translates to:
  /// **'ציר זמן'**
  String get timelineTitle;

  /// No description provided for @timelineEmpty.
  ///
  /// In he, this message translates to:
  /// **'עוד אין פריטים בלו״ז. מוסיפים ומסדרים בלשונית לו״ז.'**
  String get timelineEmpty;

  /// No description provided for @timelineFreeDay.
  ///
  /// In he, this message translates to:
  /// **'יום פנוי'**
  String get timelineFreeDay;

  /// No description provided for @timelineAnytime.
  ///
  /// In he, this message translates to:
  /// **'בכל שעה'**
  String get timelineAnytime;

  /// No description provided for @timelineItems.
  ///
  /// In he, this message translates to:
  /// **'{n} פריטים'**
  String timelineItems(int n);

  /// No description provided for @timelineDeletedPlace.
  ///
  /// In he, this message translates to:
  /// **'מקום שנמחק'**
  String get timelineDeletedPlace;

  /// No description provided for @timelineWalk.
  ///
  /// In he, this message translates to:
  /// **'כ־{n} דק׳ הליכה · {distance}'**
  String timelineWalk(int n, String distance);

  /// No description provided for @timelineTransit.
  ///
  /// In he, this message translates to:
  /// **'כ־{n} דק׳ תחבורה ציבורית · {distance}'**
  String timelineTransit(int n, String distance);

  /// No description provided for @timelineTight.
  ///
  /// In he, this message translates to:
  /// **' · צפוף'**
  String get timelineTight;

  /// No description provided for @timelineFree.
  ///
  /// In he, this message translates to:
  /// **'זמן פנוי: {time}'**
  String timelineFree(String time);

  /// No description provided for @docPickFile.
  ///
  /// In he, this message translates to:
  /// **'בחרו קובץ.'**
  String get docPickFile;

  /// No description provided for @docNeedsName.
  ///
  /// In he, this message translates to:
  /// **'תנו למסמך שם.'**
  String get docNeedsName;

  /// No description provided for @docUploadFailed.
  ///
  /// In he, this message translates to:
  /// **'ההעלאה נכשלה. בדקו את החיבור ונסו שוב.'**
  String get docUploadFailed;

  /// No description provided for @docNew.
  ///
  /// In he, this message translates to:
  /// **'מסמך חדש'**
  String get docNew;

  /// No description provided for @docChoose.
  ///
  /// In he, this message translates to:
  /// **'בחירת קובץ'**
  String get docChoose;

  /// No description provided for @docTypes.
  ///
  /// In he, this message translates to:
  /// **'PDF או תמונה, עד 20MB'**
  String get docTypes;

  /// No description provided for @docReplace.
  ///
  /// In he, this message translates to:
  /// **'להחלפה לחצו שוב'**
  String get docReplace;

  /// No description provided for @docName.
  ///
  /// In he, this message translates to:
  /// **'שם המסמך, למשל: טיסה הלוך'**
  String get docName;

  /// No description provided for @docType.
  ///
  /// In he, this message translates to:
  /// **'סוג'**
  String get docType;

  /// No description provided for @docWhichDay.
  ///
  /// In he, this message translates to:
  /// **'לאיזה יום'**
  String get docWhichDay;

  /// No description provided for @docNoDate.
  ///
  /// In he, this message translates to:
  /// **'בלי תאריך'**
  String get docNoDate;

  /// No description provided for @docOnPhone.
  ///
  /// In he, this message translates to:
  /// **'שמור בטלפון'**
  String get docOnPhone;

  /// No description provided for @docKeep.
  ///
  /// In he, this message translates to:
  /// **'שמור בטלפון'**
  String get docKeep;

  /// No description provided for @docOnPhoneHint.
  ///
  /// In he, this message translates to:
  /// **'נפתח גם בלי קליטה, בטלפונים של כולם'**
  String get docOnPhoneHint;

  /// No description provided for @docSensitive.
  ///
  /// In he, this message translates to:
  /// **'מסמך רגיש'**
  String get docSensitive;

  /// No description provided for @docSensitiveHint.
  ///
  /// In he, this message translates to:
  /// **'מוסתר עד שלוחצים ״הצגה״'**
  String get docSensitiveHint;

  /// No description provided for @docUploading.
  ///
  /// In he, this message translates to:
  /// **'מעלים…'**
  String get docUploading;

  /// No description provided for @docUpload.
  ///
  /// In he, this message translates to:
  /// **'העלאה'**
  String get docUpload;

  /// No description provided for @docsTitle.
  ///
  /// In he, this message translates to:
  /// **'מסמכים'**
  String get docsTitle;

  /// No description provided for @docsEmpty.
  ///
  /// In he, this message translates to:
  /// **'כרטיסי טיסה, אישורי הזמנה, ביטוח ודרכונים במקום אחד.\nאפשר לשמור כל מסמך בטלפון לשימוש בלי קליטה.'**
  String get docsEmpty;

  /// No description provided for @docOpenPass.
  ///
  /// In he, this message translates to:
  /// **'פתיחת כרטיס העלייה'**
  String get docOpenPass;

  /// No description provided for @docOpenDoc.
  ///
  /// In he, this message translates to:
  /// **'פתיחת המסמך'**
  String get docOpenDoc;

  /// No description provided for @docProtected.
  ///
  /// In he, this message translates to:
  /// **'{title} · מוגן'**
  String docProtected(String title);

  /// No description provided for @docOpensAfter.
  ///
  /// In he, this message translates to:
  /// **'נפתח אחרי אישור'**
  String get docOpensAfter;

  /// No description provided for @docOpenFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לפתוח את המסמך. נסו שוב.'**
  String get docOpenFailed;

  /// No description provided for @docChangeFailed.
  ///
  /// In he, this message translates to:
  /// **'השינוי לא נשמר. בדקו את החיבור.'**
  String get docChangeFailed;

  /// No description provided for @docDeleteFailed.
  ///
  /// In he, this message translates to:
  /// **'המחיקה נכשלה. בדקו את החיבור.'**
  String get docDeleteFailed;

  /// No description provided for @docShowSensitive.
  ///
  /// In he, this message translates to:
  /// **'מסמך רגיש · הצגה'**
  String get docShowSensitive;

  /// No description provided for @open.
  ///
  /// In he, this message translates to:
  /// **'פתיחה'**
  String get open;

  /// No description provided for @docKept.
  ///
  /// In he, this message translates to:
  /// **'נפתח גם בלי קליטה'**
  String get docKept;

  /// No description provided for @docKeeping.
  ///
  /// In he, this message translates to:
  /// **'נשמר בטלפונים של כולם…'**
  String get docKeeping;

  /// No description provided for @docWillKeep.
  ///
  /// In he, this message translates to:
  /// **'יישמר בטלפונים של כולם'**
  String get docWillKeep;

  /// No description provided for @docDeleteForever.
  ///
  /// In he, this message translates to:
  /// **'מחיקה לצמיתות'**
  String get docDeleteForever;

  /// No description provided for @docDelete.
  ///
  /// In he, this message translates to:
  /// **'מחיקת המסמך'**
  String get docDelete;

  /// No description provided for @settingsPrivacy.
  ///
  /// In he, this message translates to:
  /// **'פרטיות וחשבון'**
  String get settingsPrivacy;

  /// No description provided for @privacyPolicy.
  ///
  /// In he, this message translates to:
  /// **'מדיניות הפרטיות'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyHint.
  ///
  /// In he, this message translates to:
  /// **'מה נשמר, ומי מקבל אותו'**
  String get privacyPolicyHint;

  /// No description provided for @deleteAccount.
  ///
  /// In he, this message translates to:
  /// **'מחיקת החשבון'**
  String get deleteAccount;

  /// No description provided for @deleteAccountHint.
  ///
  /// In he, this message translates to:
  /// **'החשבון, הטיולים שלך והמסמכים'**
  String get deleteAccountHint;

  /// No description provided for @deleteAccountShared.
  ///
  /// In he, this message translates to:
  /// **'הטיולים המשותפים שבניהולך'**
  String get deleteAccountShared;

  /// No description provided for @deleteAccountPeople.
  ///
  /// In he, this message translates to:
  /// **'{count} משתתפים'**
  String deleteAccountPeople(int count);

  /// No description provided for @deleteAccountKeepTrip.
  ///
  /// In he, this message translates to:
  /// **'ממשיך בלעדיי'**
  String get deleteAccountKeepTrip;

  /// No description provided for @deleteAccountDropTrip.
  ///
  /// In he, this message translates to:
  /// **'נמחק לכולם'**
  String get deleteAccountDropTrip;

  /// No description provided for @deleteAccountDropHint.
  ///
  /// In he, this message translates to:
  /// **'גם אצל שאר המשתתפים, בלי שחזור'**
  String get deleteAccountDropHint;

  /// No description provided for @deleteAccountHeir.
  ///
  /// In he, this message translates to:
  /// **'{name} במקומך לניהול'**
  String deleteAccountHeir(String name);

  /// No description provided for @deleteAccountChange.
  ///
  /// In he, this message translates to:
  /// **'להחליף'**
  String get deleteAccountChange;

  /// No description provided for @deleteAccountPickHeir.
  ///
  /// In he, this message translates to:
  /// **'מי ינהל את {trip}?'**
  String deleteAccountPickHeir(String trip);

  /// No description provided for @deleteAccountGone.
  ///
  /// In he, this message translates to:
  /// **'נמחקים לתמיד'**
  String get deleteAccountGone;

  /// No description provided for @deleteAccountGoneAccount.
  ///
  /// In he, this message translates to:
  /// **'החשבון'**
  String get deleteAccountGoneAccount;

  /// No description provided for @deleteAccountGoneTrips.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{טיול אחד שרק שלך} other{{count} טיולים שרק שלך}}'**
  String deleteAccountGoneTrips(int count);

  /// No description provided for @deleteAccountGoneDocuments.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{מסמך אחד שהעלית} other{{count} מסמכים שהעלית}}'**
  String deleteAccountGoneDocuments(int count);

  /// No description provided for @listComma.
  ///
  /// In he, this message translates to:
  /// **', '**
  String get listComma;

  /// No description provided for @deleteAccountStays.
  ///
  /// In he, this message translates to:
  /// **'נשארים בטיולים המשותפים, בלי השם'**
  String get deleteAccountStays;

  /// No description provided for @deleteAccountStaysBody.
  ///
  /// In he, this message translates to:
  /// **'מקומות, תוכנית, לינה והוצאות'**
  String get deleteAccountStaysBody;

  /// No description provided for @deleteAccountContinue.
  ///
  /// In he, this message translates to:
  /// **'להמשיך למחיקה'**
  String get deleteAccountContinue;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In he, this message translates to:
  /// **'למחוק את החשבון?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In he, this message translates to:
  /// **'זה קורה עכשיו, ואי אפשר לשחזר.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountForever.
  ///
  /// In he, this message translates to:
  /// **'מחיקה לתמיד'**
  String get deleteAccountForever;

  /// No description provided for @deleteAccountBusy.
  ///
  /// In he, this message translates to:
  /// **'מוחקים את החשבון'**
  String get deleteAccountBusy;

  /// No description provided for @deleteAccountDone.
  ///
  /// In he, this message translates to:
  /// **'החשבון נמחק.'**
  String get deleteAccountDone;

  /// No description provided for @deleteAccountDoneApple.
  ///
  /// In he, this message translates to:
  /// **'החשבון נמחק. להסרת האפליקציה גם מחשבון Apple: הגדרות האייפון, השם שלך, כניסה עם Apple.'**
  String get deleteAccountDoneApple;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In he, this message translates to:
  /// **'המחיקה לא הושלמה. נסו שוב.'**
  String get deleteAccountFailed;

  /// No description provided for @deleteAccountOutdated.
  ///
  /// In he, this message translates to:
  /// **'המשתתפים באחד הטיולים השתנו. בדקו את הבחירות ונסו שוב.'**
  String get deleteAccountOutdated;

  /// No description provided for @travelerDeleted.
  ///
  /// In he, this message translates to:
  /// **'מטייל לשעבר'**
  String get travelerDeleted;

  /// No description provided for @inviteHeading.
  ///
  /// In he, this message translates to:
  /// **'הזמנות'**
  String get inviteHeading;

  /// No description provided for @inviteWaitingTitle.
  ///
  /// In he, this message translates to:
  /// **'מחכה לך הזמנה'**
  String get inviteWaitingTitle;

  /// No description provided for @inviteWaiting.
  ///
  /// In he, this message translates to:
  /// **'הזמנה לטיול מחכה לתשובה'**
  String get inviteWaiting;

  /// No description provided for @inviteOwnTrip.
  ///
  /// In he, this message translates to:
  /// **'או טיול חדש משלך'**
  String get inviteOwnTrip;

  /// No description provided for @inviteLabel.
  ///
  /// In he, this message translates to:
  /// **'הזמנה לטיול'**
  String get inviteLabel;

  /// No description provided for @inviteFrom.
  ///
  /// In he, this message translates to:
  /// **'הזמנה מ{name}'**
  String inviteFrom(String name);

  /// No description provided for @inviteToTrip.
  ///
  /// In he, this message translates to:
  /// **'הזמנה לטיול {trip}'**
  String inviteToTrip(String trip);

  /// No description provided for @inviteJoin.
  ///
  /// In he, this message translates to:
  /// **'הצטרפות'**
  String get inviteJoin;

  /// No description provided for @inviteJoinTrip.
  ///
  /// In he, this message translates to:
  /// **'הצטרפות לטיול'**
  String get inviteJoinTrip;

  /// No description provided for @inviteDecline.
  ///
  /// In he, this message translates to:
  /// **'לא, תודה'**
  String get inviteDecline;

  /// No description provided for @inviteReport.
  ///
  /// In he, this message translates to:
  /// **'דיווח או חסימה'**
  String get inviteReport;

  /// No description provided for @inviteWhatOpens.
  ///
  /// In he, this message translates to:
  /// **'אחרי ההצטרפות אפשר לראות ולערוך את התוכנית, המקומות, ההוצאות והמסמכים.'**
  String get inviteWhatOpens;

  /// No description provided for @inviteWhatTheySee.
  ///
  /// In he, this message translates to:
  /// **'שאר הנוסעים יראו את השם והמייל שלך.'**
  String get inviteWhatTheySee;

  /// No description provided for @inviteBlockedThere.
  ///
  /// In he, this message translates to:
  /// **'בטיול הזה יש מישהו שחסמת.'**
  String get inviteBlockedThere;

  /// No description provided for @inviteJoined.
  ///
  /// In he, this message translates to:
  /// **'{trip} ברשימת הטיולים שלך'**
  String inviteJoined(String trip);

  /// No description provided for @inviteDeclined.
  ///
  /// In he, this message translates to:
  /// **'ההזמנה נדחתה'**
  String get inviteDeclined;

  /// No description provided for @travelersCount.
  ///
  /// In he, this message translates to:
  /// **'{n, plural, =1{נוסע אחד} other{{n} נוסעים}}'**
  String travelersCount(int n);

  /// No description provided for @travelerInviteWaits.
  ///
  /// In he, this message translates to:
  /// **'מחכה לתשובה'**
  String get travelerInviteWaits;

  /// No description provided for @travelerInviteDeclined.
  ///
  /// In he, this message translates to:
  /// **'ההזמנה נדחתה'**
  String get travelerInviteDeclined;

  /// No description provided for @travelersInvitedAgain.
  ///
  /// In he, this message translates to:
  /// **'{name} יחזור לטיול אחרי אישור ההזמנה'**
  String travelersInvitedAgain(String name);

  /// No description provided for @travelersYouBlocked.
  ///
  /// In he, this message translates to:
  /// **'חסמת את האדם הזה. כדי להזמין, צריך קודם לבטל את החסימה בהגדרות.'**
  String get travelersYouBlocked;

  /// No description provided for @reportName.
  ///
  /// In he, this message translates to:
  /// **'דיווח על {name}'**
  String reportName(String name);

  /// No description provided for @reportContent.
  ///
  /// In he, this message translates to:
  /// **'דיווח על התוכן'**
  String get reportContent;

  /// No description provided for @reportTitle.
  ///
  /// In he, this message translates to:
  /// **'מה הבעיה?'**
  String get reportTitle;

  /// No description provided for @reportPrivate.
  ///
  /// In he, this message translates to:
  /// **'הדיווח מגיע רק לצוות Tripalm. שאר הנוסעים לא יראו אותו.'**
  String get reportPrivate;

  /// No description provided for @reportSpam.
  ///
  /// In he, this message translates to:
  /// **'ספאם או הונאה'**
  String get reportSpam;

  /// No description provided for @reportHarassment.
  ///
  /// In he, this message translates to:
  /// **'הטרדה או איומים'**
  String get reportHarassment;

  /// No description provided for @reportOffensive.
  ///
  /// In he, this message translates to:
  /// **'תוכן מיני או פוגעני'**
  String get reportOffensive;

  /// No description provided for @reportImpersonation.
  ///
  /// In he, this message translates to:
  /// **'התחזות'**
  String get reportImpersonation;

  /// No description provided for @reportOther.
  ///
  /// In he, this message translates to:
  /// **'משהו אחר'**
  String get reportOther;

  /// No description provided for @reportDetails.
  ///
  /// In he, this message translates to:
  /// **'פרטים נוספים (לא חובה)'**
  String get reportDetails;

  /// No description provided for @reportSend.
  ///
  /// In he, this message translates to:
  /// **'שליחת הדיווח'**
  String get reportSend;

  /// No description provided for @reportFailed.
  ///
  /// In he, this message translates to:
  /// **'הדיווח לא נשלח. בדקו את החיבור ונסו שוב.'**
  String get reportFailed;

  /// No description provided for @reportSent.
  ///
  /// In he, this message translates to:
  /// **'תודה, הדיווח נשלח'**
  String get reportSent;

  /// No description provided for @reportSentBody.
  ///
  /// In he, this message translates to:
  /// **'נבדוק אותו בהקדם. תוכן שמפר את הכללים יוסר, ומי שמפר אותם עלול לאבד את החשבון.'**
  String get reportSentBody;

  /// No description provided for @reportDone.
  ///
  /// In he, this message translates to:
  /// **'סיום'**
  String get reportDone;

  /// No description provided for @block.
  ///
  /// In he, this message translates to:
  /// **'חסימה'**
  String get block;

  /// No description provided for @blockName.
  ///
  /// In he, this message translates to:
  /// **'חסימת {name}'**
  String blockName(String name);

  /// No description provided for @blockNameHint.
  ///
  /// In he, this message translates to:
  /// **'בלי הזמנות חדשות ביניכם'**
  String get blockNameHint;

  /// No description provided for @blockTitle.
  ///
  /// In he, this message translates to:
  /// **'לחסום את {name}?'**
  String blockTitle(String name);

  /// No description provided for @blockInvites.
  ///
  /// In he, this message translates to:
  /// **'לא יהיו הזמנות חדשות ביניכם, לשני הכיוונים.'**
  String get blockInvites;

  /// No description provided for @blockSilent.
  ///
  /// In he, this message translates to:
  /// **'לא נשלחת על כך הודעה.'**
  String get blockSilent;

  /// No description provided for @blockTrips.
  ///
  /// In he, this message translates to:
  /// **'מה לעשות בטיולים המשותפים?'**
  String get blockTrips;

  /// No description provided for @blockTripMine.
  ///
  /// In he, this message translates to:
  /// **'בניהולך'**
  String get blockTripMine;

  /// No description provided for @blockTripOf.
  ///
  /// In he, this message translates to:
  /// **'בניהול {name}'**
  String blockTripOf(String name);

  /// No description provided for @blockRemove.
  ///
  /// In he, this message translates to:
  /// **'להסיר את {name}'**
  String blockRemove(String name);

  /// No description provided for @blockKeep.
  ///
  /// In he, this message translates to:
  /// **'להשאיר'**
  String get blockKeep;

  /// No description provided for @blockLeave.
  ///
  /// In he, this message translates to:
  /// **'לעזוב'**
  String get blockLeave;

  /// No description provided for @blockStay.
  ///
  /// In he, this message translates to:
  /// **'להישאר'**
  String get blockStay;

  /// No description provided for @blockDone.
  ///
  /// In he, this message translates to:
  /// **'{name} בחסימה'**
  String blockDone(String name);

  /// No description provided for @blockedPeople.
  ///
  /// In he, this message translates to:
  /// **'אנשים שחסמת'**
  String get blockedPeople;

  /// No description provided for @blockedPeopleHint.
  ///
  /// In he, this message translates to:
  /// **'ואיך מבטלים חסימה'**
  String get blockedPeopleHint;

  /// No description provided for @blockedNone.
  ///
  /// In he, this message translates to:
  /// **'אין אנשים שחסמת. אפשר לחסום מתוך הזמנה, או מפרטי הנוסע ברשימת הנוסעים.'**
  String get blockedNone;

  /// No description provided for @blockedSince.
  ///
  /// In he, this message translates to:
  /// **'בחסימה מ־{date}'**
  String blockedSince(String date);

  /// No description provided for @unblock.
  ///
  /// In he, this message translates to:
  /// **'ביטול חסימה'**
  String get unblock;

  /// No description provided for @terms.
  ///
  /// In he, this message translates to:
  /// **'תנאי השימוש'**
  String get terms;

  /// No description provided for @termsHint.
  ///
  /// In he, this message translates to:
  /// **'הכללים של האפליקציה'**
  String get termsHint;

  /// No description provided for @termsTitle.
  ///
  /// In he, this message translates to:
  /// **'כמה כללים\nלפני שיוצאים לדרך'**
  String get termsTitle;

  /// No description provided for @termsKnown.
  ///
  /// In he, this message translates to:
  /// **'מזמינים רק אנשים שמכירים.'**
  String get termsKnown;

  /// No description provided for @termsRespect.
  ///
  /// In he, this message translates to:
  /// **'בלי הטרדה, איומים, שנאה או תוכן מיני.'**
  String get termsRespect;

  /// No description provided for @termsOwn.
  ///
  /// In he, this message translates to:
  /// **'מעלים רק תוכן שמותר לך לשתף.'**
  String get termsOwn;

  /// No description provided for @termsReport.
  ///
  /// In he, this message translates to:
  /// **'אפשר לדווח על תוכן ולחסום אנשים. מי שמפר את הכללים עלול לאבד את החשבון.'**
  String get termsReport;

  /// No description provided for @termsAgree.
  ///
  /// In he, this message translates to:
  /// **'הסכמה והמשך'**
  String get termsAgree;

  /// No description provided for @termsAgreeNote.
  ///
  /// In he, this message translates to:
  /// **'בלחיצה על \"{button}\" יש הסכמה לתנאי השימוש. כדאי לקרוא גם את מדיניות הפרטיות.'**
  String termsAgreeNote(String button);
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
    'de',
    'en',
    'es',
    'he',
    'it',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'he':
      return AppLocalizationsHe();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
