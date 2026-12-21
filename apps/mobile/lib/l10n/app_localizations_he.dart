// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appName => 'הטיולים שלנו';

  @override
  String get signInPitch =>
      'כל התוכניות, המקומות וההוצאות של הטיול, אצלכם בכיס. גם בלי קליטה.';

  @override
  String signInMissingConfig(String names) {
    return 'חסרות הגדרות בבנייה: $names';
  }

  @override
  String get signInApple => 'המשך עם Apple';

  @override
  String get signInGoogle => 'המשך עם Google';

  @override
  String get signInInvitedOnly => 'רק מי שהוזמן לטיול רואה אותו';

  @override
  String signInFailed(String message) {
    return 'הכניסה נכשלה: $message';
  }

  @override
  String get tripsComing => 'קרוב';

  @override
  String get tripsPast => 'היו';

  @override
  String get newTrip => 'טיול חדש';

  @override
  String get myAccount => 'החשבון שלי';

  @override
  String get signOut => 'התנתקות';

  @override
  String get photoCredit => 'צילום';

  @override
  String get anotherPhoto => 'תמונה אחרת';

  @override
  String get countdownNow => 'עכשיו בטיול';

  @override
  String countdownDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'עוד $days ימים',
      one: 'מחר יוצאים',
    );
    return '$_temp0';
  }

  @override
  String get noTripsTitle => 'עוד אין כאן טיולים';

  @override
  String get noTripsBody =>
      'מתכננים לצאת? צרו טיול חדש והזמינו את מי שמצטרף. הכול נשמר אצל כולם בזמן אמת.';

  @override
  String get waitingInviteTitle => 'מחכים להזמנה?';

  @override
  String get waitingInviteBody =>
      'כשמישהו יזמין את המייל שאיתו נכנסתם, הטיול יופיע כאן. משכו למטה כדי לרענן.';

  @override
  String get tabToday => 'לו״ז';

  @override
  String get tabPool => 'מאגר';

  @override
  String get tabMap => 'מפה';

  @override
  String get tabMore => 'עוד';

  @override
  String get addButton => 'הוספה';

  @override
  String get addSheetTitle => 'מה מוסיפים?';

  @override
  String get addLink => 'לינק מטיקטוק, אינסטגרם או כתבה';

  @override
  String get addPlace => 'מקום למאגר';

  @override
  String get addExpense => 'הוצאה';

  @override
  String get addDocument => 'מסמך';

  @override
  String get offlineBanner =>
      'אין חיבור. מוצג המידע השמור בטלפון, והוצאות חדשות יישמרו כשהחיבור יחזור.';

  @override
  String get moreChecklist => 'לפני הטיול';

  @override
  String get moreImports => 'ייבוא';

  @override
  String get moreStays => 'לינה';

  @override
  String get moreTimeline => 'ציר זמן';

  @override
  String get moreExpenses => 'הוצאות';

  @override
  String get moreDocuments => 'מסמכים';

  @override
  String get moreNotifications => 'התראות';

  @override
  String get moreSwitchTrip => 'החלפת טיול';

  @override
  String get settings => 'הגדרות';

  @override
  String get settingsLanguage => 'שפה';

  @override
  String get settingsLanguageHint =>
      'חל על האפליקציה ועל האתר בכל המכשירים שלך.';

  @override
  String get settingsLanguageAuto => 'כמו במכשיר';

  @override
  String get settingsSaveFailed => 'לא נשמר בחשבון. ננסה שוב כשיהיה חיבור.';
}
