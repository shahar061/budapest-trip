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

  @override
  String get deleteTrip => 'מחיקת הטיול';

  @override
  String get deleteTripHint => 'אפשר לשחזר תוך 30 יום';

  @override
  String deleteTripTitle(String name) {
    return 'למחוק את $name?';
  }

  @override
  String get deleteTripBody =>
      'הטיול ייעלם לך ולכל מי שמוזמן אליו. אפשר לשחזר אותו מ״נמחקו לאחרונה״ במשך 30 יום, ואחרי זה הוא נמחק לגמרי, כולל המסמכים והסרטונים.';

  @override
  String get leaveTrip => 'עזיבת הטיול';

  @override
  String get leaveTripHint => 'הטיול יישאר לשאר המשתתפים';

  @override
  String leaveTripTitle(String name) {
    return 'לעזוב את $name?';
  }

  @override
  String get leaveTripBody =>
      'הטיול יישאר כמו שהוא לכל השאר. כדי לחזור אליו, מישהו מהטיול יצטרך להזמין אותך שוב.';

  @override
  String get cancel => 'ביטול';

  @override
  String get undo => 'ביטול';

  @override
  String tripDeleted(String name) {
    return 'הטיול ״$name״ נמחק';
  }

  @override
  String tripLeft(String name) {
    return 'עזבת את ״$name״';
  }

  @override
  String get tripRemoveFailed => 'זה לא הצליח. בדקו את החיבור ונסו שוב.';

  @override
  String get recentlyDeleted => 'נמחקו לאחרונה';

  @override
  String recentlyDeletedCount(int count) {
    return 'נמחקו לאחרונה ($count)';
  }

  @override
  String get recentlyDeletedIntro =>
      'טיולים שמחקת נשמרים כאן 30 יום. שחזור מחזיר את הטיול לכל מי שהיה בו, עם כל מה שהיה בו.';

  @override
  String get recentlyDeletedEmpty =>
      'אין כאן כלום. טיולים שנמחקו מופיעים כאן במשך 30 יום.';

  @override
  String get recentlyDeletedCreatorOnly =>
      'רק מי שיצר את הטיול רואה אותו כאן ויכול לשחזר אותו.';

  @override
  String get restore => 'שחזור';

  @override
  String deletedAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'נמחק לפני $days ימים',
      one: 'נמחק אתמול',
      zero: 'נמחק היום',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'נשארו $days ימים',
      one: 'נשאר יום אחד',
    );
    return '$_temp0';
  }

  @override
  String get noteNew => 'הערה חדשה';

  @override
  String get noteEdit => 'עריכת הערה';

  @override
  String get noteText => 'מה התוכנית?';

  @override
  String get noteHint => 'למשל: שופינג במרכז';

  @override
  String get noteDay => 'באיזה יום?';

  @override
  String get noteWhen => 'מתי?';

  @override
  String get noteNoTime => 'בלי שעה';

  @override
  String get noteFrom => 'משעה';

  @override
  String get noteTo => 'עד שעה (לא חובה)';

  @override
  String get noteDetails => 'פרטים (לא חובה)';

  @override
  String noteAdd(int day) {
    return 'הוספה ליום $day';
  }

  @override
  String get noteSave => 'שמירה';

  @override
  String get noteSaving => 'שומרים…';

  @override
  String get noteDelete => 'מחיקה';

  @override
  String get noteNeedsText => 'צריך לכתוב משהו.';

  @override
  String get noteBadEnd => 'שעת הסיום צריכה להיות אחרי ההתחלה.';

  @override
  String get noteFailed => 'ההערה לא נשמרה. בדקו את החיבור ונסו שוב.';

  @override
  String get noteDeleteFailed => 'ההערה לא נמחקה. בדקו את החיבור ונסו שוב.';

  @override
  String noteDayChip(int day, String date) {
    return 'יום $day · $date';
  }
}
