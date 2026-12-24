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
  String get addToPool => 'הוספה למאגר';

  @override
  String get addLink => 'לינק מטיקטוק, אינסטגרם או כתבה';

  @override
  String get addPlace => 'מקום חדש';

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
  String get tabHome => 'הטיול';

  @override
  String get homeMorning => 'בוקר טוב!';

  @override
  String get homeEvening => 'ערב טוב';

  @override
  String get homeSetOff => 'יוצאים לדרך!';

  @override
  String homeDayIn(String day, String city) {
    return '$day ב$city';
  }

  @override
  String homeDayOf(int n, int total) {
    return 'יום $n מתוך $total';
  }

  @override
  String homeNowUntil(String time) {
    return 'עכשיו · עד $time';
  }

  @override
  String get homeNow => 'עכשיו';

  @override
  String homeNextAt(String time) {
    return 'הבא בתור · $time';
  }

  @override
  String homeFirstAt(String time) {
    return 'התחנה הראשונה · $time';
  }

  @override
  String get homeNextAnytime => 'הבא ברשימה';

  @override
  String get homeAnytime => 'מתי שנוח';

  @override
  String homeMinutes(int n) {
    return '$n דק׳';
  }

  @override
  String homeHours(String time) {
    return '$time שע׳';
  }

  @override
  String homeLeft(String time) {
    return 'עוד $time';
  }

  @override
  String homeIn(String time) {
    return 'בעוד $time';
  }

  @override
  String homeWalk(int n) {
    return 'כ־$n דק׳ הליכה';
  }

  @override
  String homeRide(int n) {
    return 'כ־$n דק׳ בתחב״צ';
  }

  @override
  String get homeNavigate => 'ניווט';

  @override
  String homeNavigateTo(String place) {
    return 'ניווט אל $place';
  }

  @override
  String get homeDone => 'סיימנו';

  @override
  String homeMarkedDone(String stop) {
    return '״$stop״ סומן כהושלם';
  }

  @override
  String get homeDetails => 'פרטים';

  @override
  String get homeLater => 'אחר כך היום';

  @override
  String get homeFullPlan => 'כל הלו״ז';

  @override
  String homeMoreStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ועוד $n תחנות',
      one: 'ועוד תחנה אחת',
    );
    return '$_temp0';
  }

  @override
  String get homeDocsToday => 'מסמכים להיום';

  @override
  String get homeAllDocs => 'כל המסמכים';

  @override
  String get homeSpentToday => 'הוצאות היום';

  @override
  String get homeAddExpense => 'הוספת הוצאה';

  @override
  String homeAbout(String amount) {
    return 'בערך $amount';
  }

  @override
  String get homeTonight => 'הלילה';

  @override
  String get homeNoHotel => 'אין לינה';

  @override
  String get homeAddHotel => 'הוספת מלון';

  @override
  String get homeBackToHotel => 'חזרה למלון';

  @override
  String get homeCall => 'התקשרות';

  @override
  String get homeDayDone => 'סיימתם את היום';

  @override
  String get homeDayDoneHint => 'כל התחנות של היום מאחוריכם';

  @override
  String get homeFreeDay => 'היום פנוי';

  @override
  String homeFreeDayHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n מקומות מחכים במאגר',
      one: 'מקום אחד מחכה במאגר',
      zero: 'אפשר להוסיף מקומות ללו״ז',
    );
    return '$_temp0';
  }

  @override
  String get homeOpenPool => 'למאגר';

  @override
  String homeTomorrow(String day) {
    return 'מחר, $day';
  }

  @override
  String get homeTomorrowFree => 'מחר עוד פנוי';

  @override
  String get homeBefore => 'לפני הטיול';

  @override
  String get homeMissing => 'מה עוד חסר';

  @override
  String homeNoBed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n לילות בלי לינה',
      one: 'לילה אחד בלי לינה',
    );
    return '$_temp0';
  }

  @override
  String homeEmptyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ימים עוד ריקים',
      one: 'יום אחד עוד ריק',
    );
    return '$_temp0';
  }

  @override
  String get homeAdd => 'הוספה';

  @override
  String get homePlan => 'לתכנון';

  @override
  String get homePlannedDays => 'ימים מתוכננים';

  @override
  String homeOf(int n, int total) {
    return '$n מתוך $total';
  }

  @override
  String get homeToPlan => 'ללו״ז';

  @override
  String get homeDocs => 'מסמכים';

  @override
  String homeDocsSaved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n שמורים',
      one: 'אחד שמור',
      zero: 'אין עדיין',
    );
    return '$_temp0';
  }

  @override
  String homeOffline(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n זמינים בלי אינטרנט',
      zero: 'לא זמינים בלי אינטרנט',
    );
    return '$_temp0';
  }

  @override
  String get homeAfterTitle => 'איזה טיול!';

  @override
  String homeDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ימים',
      two: 'יומיים',
      one: 'יום אחד',
    );
    return '$_temp0';
  }

  @override
  String get homeStops => 'תחנות';

  @override
  String get homeDays => 'ימים';

  @override
  String get homeExpenses => 'הוצאות';

  @override
  String get homeSettle => 'לסגור חשבון';

  @override
  String homeOwes(String from, String to) {
    return '$from מעביר/ה ל־$to';
  }

  @override
  String get homeEven => 'אתם מאוזנים, אף אחד לא חייב';

  @override
  String get homeSpentTotal => 'סך הכול הוצאתם';

  @override
  String get homeAllExpenses => 'לכל ההוצאות';

  @override
  String get homeMissed => 'לא הספקתם';

  @override
  String homeMissedHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n מקומות נשארו במאגר, לפעם הבאה',
      one: 'מקום אחד נשאר במאגר, לפעם הבאה',
    );
    return '$_temp0';
  }

  @override
  String get homeWhereNext => 'לאן נוסעים עכשיו?';

  @override
  String get homeStartList => 'להכין רשימה לפני הטיול';

  @override
  String get homeAllTasksDone => 'כל המשימות בוצעו';

  @override
  String get homeNextTask => 'המשימה הבאה';

  @override
  String homeDue(String date) {
    return 'עד $date';
  }

  @override
  String get homeTaskDone => 'בוצע';

  @override
  String get homeStart => 'להתחיל';

  @override
  String get homeWholeList => 'כל הרשימה';

  @override
  String get homeSaveFailed => 'זה לא נשמר. בדקו את החיבור ונסו שוב.';

  @override
  String get noteFree => 'הערה חופשית';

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

  @override
  String get travelers => 'נוסעים';

  @override
  String travelersOnTrip(int n) {
    return 'בטיול ($n)';
  }

  @override
  String get travelersInvited => 'מחכים להצטרפות';

  @override
  String get travelersFormer => 'היו בטיול';

  @override
  String travelerMe(String name) {
    return '$name (אני)';
  }

  @override
  String get travelerNoName => 'בלי שם';

  @override
  String get travelerOrganizer => 'ניהול הטיול';

  @override
  String get travelerCompanion => 'עריכה והזמנת נוסעים';

  @override
  String get travelerInvitedByMail => 'הזמנה במייל';

  @override
  String get travelerSince => 'בטיול מאז';

  @override
  String get travelerPaid => 'הוצאות';

  @override
  String get travelerTasks => 'משימות';

  @override
  String get travelerRename => 'שינוי השם בטיול';

  @override
  String get travelerRenameTitle => 'איזה שם להציג?';

  @override
  String get travelerSave => 'שמירה';

  @override
  String get travelerHandOver => 'העברת ניהול הטיול';

  @override
  String travelerHandOverTitle(String name) {
    return 'להעביר את ניהול הטיול ל$name?';
  }

  @override
  String get travelerHandOverBody =>
      'רק מי שמנהל את הטיול יכול להסיר נוסעים ולמחוק אותו. אחרי ההעברה לא תהיה לך אפשרות לבטל אותה לבד.';

  @override
  String travelerHandedOver(String name) {
    return 'ניהול הטיול עבר ל$name';
  }

  @override
  String get travelerRemove => 'הסרה מהטיול';

  @override
  String travelerRemoveTitle(String name) {
    return 'להסיר את $name מהטיול?';
  }

  @override
  String travelerRemoveAccess(String name) {
    return 'הטיול ייעלם מהטלפון של $name, בלי התראה.';
  }

  @override
  String get travelerRemoveKeeps =>
      'המקומות, המסמכים וההוצאות שנוספו יישארו בטיול.';

  @override
  String travelerRemoveTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n משימות פתוחות יחזרו להיות של כולם.',
      one: 'משימה פתוחה אחת תחזור להיות של כולם.',
    );
    return '$_temp0';
  }

  @override
  String get travelerOpenBalance => 'יש חשבון פתוח';

  @override
  String get travelerOpenBalanceHint => 'יישאר בסיכום ההוצאות גם אחרי ההסרה.';

  @override
  String travelerRemoved(String name) {
    return '$name כבר לא בטיול';
  }

  @override
  String get travelerBringBack => 'החזרה';

  @override
  String get travelerFormerHint => 'ההוצאות והמקומות נשארו בטיול';

  @override
  String get travelerOnlyOrganizer => 'רק מי שמנהל את הטיול יכול להסיר נוסעים.';

  @override
  String get travelerOrganizerLeaves =>
      'כדי לעזוב את הטיול, צריך קודם להעביר את הניהול לנוסע אחר.';

  @override
  String get travelersAdd => 'הוספת נוסעים';

  @override
  String get travelersAddMail => 'הזמנה לפי מייל';

  @override
  String get travelersAddHint =>
      'המייל שאיתו נכנסים לאפליקציה. מי שכבר נרשם יצורף לטיול מיד, אחרת ההזמנה תחכה לכניסה הראשונה.';

  @override
  String get travelersAddTell =>
      'האפליקציה לא שולחת מייל, אז כדאי לעדכן בעצמכם.';

  @override
  String get travelersInvite => 'הזמנה';

  @override
  String get travelersBadMail => 'זה לא נראה כמו כתובת מייל.';

  @override
  String get travelersAlready => 'המייל הזה כבר בטיול.';

  @override
  String get travelersBlocked =>
      'מי שמנהל את הטיול הסיר את המייל הזה, ורק מי שמנהל יכול להחזיר אותו.';

  @override
  String travelersJoined(String name) {
    return '$name בטיול';
  }

  @override
  String get travelersInviteSaved => 'ההזמנה נשמרה';

  @override
  String get travelersInviteCanceled => 'ההזמנה בוטלה';

  @override
  String get travelersFailed => 'זה לא נשמר. בדקו את החיבור ונסו שוב.';

  @override
  String travelersSee(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n נוסעים, לרשימת הנוסעים',
      one: 'נוסע אחד, לרשימת הנוסעים',
    );
    return '$_temp0';
  }

  @override
  String get tripGone => 'הטיול הזה כבר לא זמין לך';

  @override
  String homeLeaveAt(String time) {
    return 'לצאת ב־$time';
  }

  @override
  String get homeLeaveNow => 'זמן לצאת';

  @override
  String homeWalkExact(int n) {
    return '$n דק׳ הליכה';
  }

  @override
  String homeDriveExact(int n) {
    return '$n דק׳ נסיעה';
  }

  @override
  String homeLines(int n, String lines) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'קווים $lines',
      one: 'קו $lines',
    );
    return '$_temp0';
  }

  @override
  String get wxClear => 'בהיר';

  @override
  String get wxPartly => 'מעונן חלקית';

  @override
  String get wxCloudy => 'מעונן';

  @override
  String get wxFog => 'ערפל';

  @override
  String get wxRain => 'גשם';

  @override
  String get wxSnow => 'שלג';

  @override
  String get wxStorm => 'סופת רעמים';

  @override
  String wxFrom(String sky, String time) {
    return '$sky מ־$time';
  }

  @override
  String wxUntil(String sky, String time) {
    return '$sky עד $time';
  }

  @override
  String wxBetween(String sky, String from, String to) {
    return '$sky מ־$from עד $to';
  }

  @override
  String wxAtStop(String sky, int chance) {
    return '$sky בזמן הביקור, סיכוי $chance%';
  }

  @override
  String wxDayNight(String max, String min) {
    return '$max ביום, $min בלילה';
  }

  @override
  String get wxHours => 'לפי שעות';

  @override
  String get wxTitle => 'מזג האוויר';

  @override
  String get wxPlanned => 'מה מתוכנן';

  @override
  String wxSunset(String time) {
    return 'שקיעה $time';
  }

  @override
  String wxWind(int speed) {
    return 'רוח עד $speed קמ״ש';
  }

  @override
  String wxUpdated(String time) {
    return 'עודכן ב־$time';
  }

  @override
  String get wxForecast => 'מה מזג האוויר יהיה';

  @override
  String get wxTomorrow => 'התחזית תגיע מחר';

  @override
  String wxArrives(String date) {
    return 'התחזית תגיע ב־$date';
  }

  @override
  String wxOnwards(String day) {
    return '$day ואילך';
  }

  @override
  String get wxEstimate => 'יותר משבוע מראש זו הערכה. היא תתעדכן לבד.';

  @override
  String get wxMorning => 'בבוקר';

  @override
  String get wxNoon => 'מהצהריים';

  @override
  String get wxNoHours => 'אין עדיין תחזית לפי שעות ליום הזה.';

  @override
  String wxMoreDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ועוד $n ימים בלו״ז',
      one: 'ועוד יום אחד בלו״ז',
    );
    return '$_temp0';
  }

  @override
  String get homeLate => 'מתעכבים';

  @override
  String get lateTitle => 'מתעכבים? נזיז את היום';

  @override
  String lateHowLong(String stop) {
    return 'כמה עוד זמן ב״$stop״?';
  }

  @override
  String get lateHowMuch => 'בכמה נאחר?';

  @override
  String get lateHour => 'שעה';

  @override
  String lateWas(String time) {
    return 'היה $time';
  }

  @override
  String get lateBooked => 'יש כרטיס או מסמך, נשאר בשעה שלו';

  @override
  String get lateSame => 'בלי שינוי';

  @override
  String lateRoom(int n, String stop) {
    return 'יישארו $n דק׳ ב״$stop״.';
  }

  @override
  String lateLeave(String stop, String time) {
    return 'ל״$stop״ צריך לצאת בערך ב־$time.';
  }

  @override
  String lateMissed(String stop) {
    return 'לא נספיק להגיע ל״$stop״ בזמן.';
  }

  @override
  String get lateMidnight =>
      'ככה היום גולש אחרי חצות. אפשר לבחור פחות זמן או לדלג.';

  @override
  String get lateNoDocs =>
      'לא הצלחנו לבדוק לאילו עצירות יש כרטיסים, אז אי אפשר להזיז עכשיו.';

  @override
  String lateMove(String time) {
    return 'הזזה ב־$time';
  }

  @override
  String lateStay(String time) {
    return 'להישאר עוד $time';
  }

  @override
  String lateSkip(String stop) {
    return 'לדלג על ״$stop״';
  }

  @override
  String lateMoved(String time) {
    return 'היום זז ב־$time';
  }

  @override
  String lateStayed(String time) {
    return 'נשארים עוד $time';
  }

  @override
  String lateSkipped(String stop) {
    return 'דילגנו על ״$stop״. העצירה נשארה ביום, בלי שעה';
  }

  @override
  String get partMorning => 'בוקר';

  @override
  String get partNoon => 'צהריים';

  @override
  String get partEvening => 'ערב';

  @override
  String get partMorningHours => 'עד 12:00';

  @override
  String get partNoonHours => '12:00 עד 17:00';

  @override
  String get partEveningHours => 'מ־17:00';

  @override
  String get partEmpty => 'פנוי. גררו לכאן או הוסיפו מקום';

  @override
  String get stopDrag => 'גרירה לשינוי הסדר';

  @override
  String get stopDetails => 'פרטי המקום וניווט';

  @override
  String get stopPart => 'חלק ביום';

  @override
  String get stopTime => 'שעה';

  @override
  String get stopNoTime => 'בלי שעה';

  @override
  String get stopSetTime => 'קביעת שעה';

  @override
  String get stopEarlier => 'רבע שעה קודם';

  @override
  String get stopLater => 'רבע שעה אחר כך';

  @override
  String get stopLength => 'כמה זמן';

  @override
  String get stopDay => 'יום';

  @override
  String get stopRemove => 'הסרה מהיום';

  @override
  String get stopSave => 'שמירה';

  @override
  String get stopClose => 'סגירה';

  @override
  String stopSaved(String stop) {
    return '$stop עודכן';
  }

  @override
  String stopMovedTo(String stop, String time) {
    return '$stop ב־$time';
  }

  @override
  String get stopOrdered => 'הסדר עודכן';

  @override
  String stopMovedDay(String stop, int day) {
    return '$stop עבר ליום $day';
  }

  @override
  String stopRemoved(String stop) {
    return '$stop הוסר מהיום';
  }

  @override
  String stopRemovedInPool(String stop) {
    return '$stop הוסר מהיום ונשאר במאגר';
  }

  @override
  String get mapSearchHint => 'חיפוש במפה';

  @override
  String get mapClearSearch => 'ניקוי החיפוש';

  @override
  String get mapPickDay => 'בחירת יום';

  @override
  String get mapWholePool => 'כל המאגר';

  @override
  String mapDay(int day) {
    return 'יום $day';
  }

  @override
  String mapDayDate(int day, String date) {
    return 'יום $day · $date';
  }

  @override
  String mapShownCount(int shown, int total) {
    return '$shown מתוך $total מקומות';
  }

  @override
  String get mapShowAll => 'ניקוי';

  @override
  String get mapNoneInCategories => 'אין כאן מקומות בקטגוריות שבחרתם.';

  @override
  String get mapNoResults => 'לא מצאנו בטיול מקום כזה.';

  @override
  String get mapNoLocation => 'בלי מיקום';

  @override
  String addedBy(String name) {
    return 'הוסף על ידי $name';
  }
}
