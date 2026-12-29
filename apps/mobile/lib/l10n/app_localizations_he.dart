// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appName => 'Tripalm';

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
  String get signInReviewer => 'כניסה לבודקי חנויות האפליקציות';

  @override
  String get signInEmail => 'אימייל';

  @override
  String get signInPassword => 'סיסמה';

  @override
  String get signInSubmit => 'כניסה';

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
      'כשמישהו יזמין את המייל שאיתו נכנסתם, ההזמנה תופיע כאן. משכו למטה כדי לרענן.';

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
  String get travelersInvited => 'הוזמנו';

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
      'המייל שאיתו נכנסים לאפליקציה. ההזמנה תחכה שם לתשובה.';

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
  String get travelersInviteSaved => 'ההזמנה נשמרה';

  @override
  String get travelersInviteCanceled => 'ההזמנה בוטלה';

  @override
  String get travelersFailed => 'זה לא נשמר. בדקו את החיבור ונסו שוב.';

  @override
  String get nameNotAllowed => 'השם הזה כולל מילה פוגענית. בחרו שם אחר.';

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

  @override
  String get save => 'שמירה';

  @override
  String get saving => 'שומרים…';

  @override
  String get delete => 'מחיקה';

  @override
  String get edit => 'עריכה';

  @override
  String get close => 'סגירה';

  @override
  String get copy => 'העתקה';

  @override
  String get change => 'שינוי';

  @override
  String get back => 'חזרה';

  @override
  String get remove => 'הסרה';

  @override
  String get clear => 'ניקוי';

  @override
  String get search => 'חיפוש';

  @override
  String get sending => 'שולחים…';

  @override
  String get all => 'הכל';

  @override
  String get me => 'אני';

  @override
  String get other => 'אחר';

  @override
  String get tryAgain => 'לנסות שוב';

  @override
  String get loadFailed => 'לא הצלחנו לטעון';

  @override
  String get saveFailed => 'השמירה נכשלה. בדקו את החיבור ונסו שוב.';

  @override
  String listAnd(String items, String last) {
    return '$items ו$last';
  }

  @override
  String quoted(String text) {
    return '״$text״';
  }

  @override
  String dayInTrip(int day) {
    return 'יום $day';
  }

  @override
  String weekdayShort(String day) {
    return 'יום $day';
  }

  @override
  String dateRange(String from, String to) {
    return '$from עד $to';
  }

  @override
  String get today => 'היום';

  @override
  String get notesLabel => 'הערות';

  @override
  String get notesOptional => 'הערות (לא חובה)';

  @override
  String get notALink => 'זה לא נראה כמו קישור.';

  @override
  String get noLocation => 'בלי מיקום';

  @override
  String get openInMaps => 'פתיחה בגוגל מפות';

  @override
  String get nights => 'לילות';

  @override
  String nightsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n לילות',
      one: 'לילה אחד',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ימים',
      one: 'יום אחד',
    );
    return '$_temp0';
  }

  @override
  String get catFood => 'אוכל';

  @override
  String get catBaths => 'מרחצאות';

  @override
  String get catSight => 'אטרקציות';

  @override
  String get catMarket => 'שווקים';

  @override
  String get catShopping => 'קניות';

  @override
  String get catNightlife => 'ברים';

  @override
  String get modeWalk => 'הליכה';

  @override
  String get modeTransit => 'תחב״צ';

  @override
  String get modeCar => 'רכב';

  @override
  String get expAttractions => 'אטרקציות';

  @override
  String get expTransport => 'תחבורה';

  @override
  String get expShopping => 'שופינג';

  @override
  String get expLodging => 'לינה';

  @override
  String get docFlights => 'טיסות';

  @override
  String get docFlight => 'טיסה';

  @override
  String get docLodging => 'לינה';

  @override
  String get docTickets => 'כרטיסים';

  @override
  String get docTicket => 'כרטיס';

  @override
  String get docInsurance => 'ביטוח';

  @override
  String get docPassports => 'דרכונים';

  @override
  String get docPassport => 'דרכון';

  @override
  String get docOne => 'מסמך';

  @override
  String get payPaid => 'שולם';

  @override
  String get payAtProperty => 'תשלום במקום';

  @override
  String get stayDirect => 'ישירות';

  @override
  String get srcTiktok => 'טיקטוק';

  @override
  String get srcInstagram => 'אינסטגרם';

  @override
  String get srcArticle => 'כתבה';

  @override
  String get srcText => 'טקסט';

  @override
  String get srcVideo => 'סרטון';

  @override
  String get srcLink => 'קישור';

  @override
  String get importQueued => 'בתור';

  @override
  String get importReadingArticle => 'קוראים את הכתבה';

  @override
  String get importDownloading => 'קוראים את הסרטון';

  @override
  String get importListening => 'מקשיבים לסרטון';

  @override
  String get importFinding => 'מחפשים מקומות';

  @override
  String get importReady => 'מוכן';

  @override
  String get importFailed => 'נכשל';

  @override
  String get kindFlight => 'טיסה';

  @override
  String get kindLodging => 'לינה';

  @override
  String get kindTransport => 'נסיעה';

  @override
  String get kindNote => 'הערה';

  @override
  String get errSignIn => 'צריך להתחבר מחדש.';

  @override
  String get errOffline => 'אין חיבור. בדקו את האינטרנט ונסו שוב.';

  @override
  String errServer(int code) {
    return 'משהו השתבש ($code). נסו שוב.';
  }

  @override
  String get errBusy => 'יותר מדי בקשות. נסו שוב עוד רגע.';

  @override
  String get searchLimitPerson =>
      'הגעתם למגבלת החיפושים שלכם. אפשר להדביק קישור מגוגל מפות או לסמן על המפה, או לנסות שוב מחר.';

  @override
  String get searchLimitApp =>
      'החיפושים באפליקציה נגמרו לחודש הזה. אפשר להדביק קישור מגוגל מפות או לסמן על המפה.';

  @override
  String get errMapsLink => 'לא מצאנו מיקום בקישור.';

  @override
  String get errDocOffline => 'המסמך לא שמור בטלפון ואין חיבור.';

  @override
  String get errDocNoApp => 'אין בטלפון אפליקציה שפותחת את הקובץ הזה.';

  @override
  String get errDocTooBig => 'הקובץ גדול מ־20MB.';

  @override
  String get errStayNoRate =>
      'המלון נשמר, אבל אין שער המרה, אז ההוצאה לא נוספה.';

  @override
  String get errRateRetry => 'אין שער המרה למטבע הזה. בדקו את החיבור ונסו שוב.';

  @override
  String get errRate => 'אין שער המרה למטבע הזה.';

  @override
  String get errTripGone => 'הטיול כבר לא זמין';

  @override
  String get poolTitle => 'המאגר שלנו';

  @override
  String get poolSearch => 'חיפוש במאגר';

  @override
  String poolAll(int n) {
    return 'הכל $n';
  }

  @override
  String get poolPutOnDay => 'לשבץ ביום';

  @override
  String get poolFindLocation => 'מצאו מיקום';

  @override
  String get poolDelete => 'מחיקה מהמאגר';

  @override
  String poolMissing(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n מקומות בלי מיקום',
      one: 'מקום אחד בלי מיקום',
    );
    return '$_temp0';
  }

  @override
  String get poolFindNow => 'מצאו עכשיו';

  @override
  String get poolHintTitle => 'ראיתם סרטון טוב?';

  @override
  String get poolHintBody =>
      'הדביקו קישור מטיקטוק, מאינסטגרם או מכתבה ונמצא בו מקומות';

  @override
  String get poolFromVideo => 'מסרטון';

  @override
  String get poolFromArticle => 'מכתבה';

  @override
  String importTextShort(int n) {
    return 'צריך לפחות $n תווים של טקסט.';
  }

  @override
  String get importTextTitle => 'מדביקים טקסט';

  @override
  String get importLinkTitle => 'ייבוא מקישור';

  @override
  String get importTextIntro =>
      'כתבה מאחורי חומת תשלום, או הודעה עם המלצות? הדביקו את הטקסט ונמצא בו מקומות.';

  @override
  String get importLinkIntro =>
      'סרטון מטיקטוק או מאינסטגרם, או כתבה עם המלצות. נמצא את המקומות ונציע להוסיף אותם למאגר.';

  @override
  String get importTextHint => 'הדביקו כאן את הטקסט';

  @override
  String get importPaste => 'הדבקה';

  @override
  String get importHaveLink => 'יש לי קישור';

  @override
  String get importNoLink => 'אין קישור? הדביקו טקסט';

  @override
  String get importFind => 'חיפוש מקומות';

  @override
  String get importNewLink => 'קישור חדש';

  @override
  String importLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'נשארו $n ייבואים חינם',
      one: 'נשאר ייבוא חינם אחד',
    );
    return '$_temp0';
  }

  @override
  String get importLimitTrip =>
      'ניצלתם את כל הייבואים החינמיים בטיול הזה. המקומות שכבר מצאתם נשארים, ואפשר להמשיך להוסיף ידנית.';

  @override
  String get importLimitPerson =>
      'ניצלתם את כל הייבואים החינמיים שלכם לשנה הזאת. המקומות שכבר מצאתם נשארים, ואפשר להמשיך להוסיף ידנית.';

  @override
  String get importLimitApp =>
      'הייבואים באפליקציה נגמרו לחודש הזה. הם יחזרו ב-1 בחודש הבא, ובינתיים אפשר להוסיף מקומות ידנית.';

  @override
  String get importCaptionOnly =>
      'המקומות נמצאו מהכיתוב של הפוסט, לא מהסרטון עצמו.';

  @override
  String get aiAskTitle => 'לשלוח את זה לבינה מלאכותית?';

  @override
  String get aiAskIntro =>
      'כך נמצא את המקומות. לא כדאי לשלוח תוכן עם פרטים אישיים.';

  @override
  String get aiAskWhat => 'מה נשלח';

  @override
  String get aiAskWhatBody =>
      'הסרטון והכיתוב שלו, או הכתבה או הטקסט שהדבקת, ויעד הטיול';

  @override
  String get aiAskWho => 'מי מקבל';

  @override
  String get aiAskWhoBody =>
      'OpenRouter ו־Google, שירותי בינה מלאכותית חיצוניים';

  @override
  String get aiAskNot => 'מה לא נשלח';

  @override
  String get aiAskNotBody => 'השם, המייל והמסמכים שלך';

  @override
  String get aiAskAllowAndFind => 'לאשר ולחפש מקומות';

  @override
  String get aiAskAllow => 'לאשר';

  @override
  String get aiAskNotNow => 'לא עכשיו';

  @override
  String get aiAskOnce => 'נשאל פעם אחת. אפשר לשנות בהגדרות.';

  @override
  String get aiDeclinedTitle => 'לא שלחנו כלום.';

  @override
  String get aiDeclinedBody =>
      'בלי אישור אי אפשר לחפש מקומות בייבוא, אבל תמיד אפשר להוסיף מקום ידנית.';

  @override
  String get aiPermissionNeeded =>
      'צריך לאשר שליחה לבינה מלאכותית לפני הייבוא.';

  @override
  String get aiPermissionFailed => 'האישור לא נשמר. בדקו את החיבור ונסו שוב.';

  @override
  String get settingsAiImport => 'ייבוא עם בינה מלאכותית';

  @override
  String get settingsAiImportHint => 'הייבוא נשלח אל OpenRouter ו־Google';

  @override
  String get placeAbout => 'על המקום';

  @override
  String get placeAboutByAi => 'נכתב בבינה מלאכותית, ייתכנו טעויות';

  @override
  String get placeAboutOffer => 'לכתוב תיאורים למקומות';

  @override
  String get aiPlacesTitle => 'לתאר את המקומות בעזרת בינה מלאכותית?';

  @override
  String get aiPlacesIntro =>
      'כמה מילים על כל מקום במאגר, גם על מקומות שיתווספו בהמשך.';

  @override
  String get aiPlacesWhatBody =>
      'השמות, הסוגים והכתובות של המקומות בטיולים שלך, היעדים ומה שנאמר על המקומות בייבואים';

  @override
  String get aiPlacesAllow => 'לאשר ולכתוב תיאורים';

  @override
  String get settingsAiPlaces => 'תיאורי מקומות עם בינה מלאכותית';

  @override
  String get settingsAiPlacesHint =>
      'פרטי המקומות שבמאגר נשלחים אל OpenRouter ו־Google';

  @override
  String get settingsShareUsage => 'שיתוף נתוני שימוש ותקלות';

  @override
  String get settingsShareUsageHint =>
      'אילו מסכים נפתחים ומה קרס, בלי מה שכתוב בטיולים';

  @override
  String get importByHand => 'הוספת מקום ידנית';

  @override
  String get importEmpty =>
      'עוד לא ייבאתם כלום.\nהדביקו קישור לסרטון או לכתבה, ונמצא בו מקומות.';

  @override
  String importAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n מקומות נוספו למאגר',
      one: 'מקום אחד נוסף למאגר',
    );
    return '$_temp0';
  }

  @override
  String importUpdated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n מקומות עודכנו',
      one: 'מקום אחד עודכן',
    );
    return '$_temp0';
  }

  @override
  String importUpdatedAndAdded(String updated, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n נוספו',
      one: 'אחד נוסף',
    );
    return '$updated, $_temp0';
  }

  @override
  String importSaveAdd(int n) {
    return 'הוספה למאגר ($n)';
  }

  @override
  String importSaveUpdate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'עדכון $n מקומות',
      one: 'עדכון מקום אחד',
    );
    return '$_temp0';
  }

  @override
  String importSaveBoth(String update, int n) {
    return '$update והוספת $n';
  }

  @override
  String get importNoneFound => 'לא מצאנו מקומות בקישור הזה.';

  @override
  String importFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'מצאנו $n מקומות',
    );
    return '$_temp0';
  }

  @override
  String get importKnown => 'כבר אצלכם במאגר';

  @override
  String importKnownHint(int n) {
    return '$n · נוסיף להם את המקור';
  }

  @override
  String get importFresh => 'מקומות חדשים';

  @override
  String get importDone => 'כבר הוספתם';

  @override
  String get importWait =>
      'לוקח בערך דקה. אפשר לסגור, נמשיך ברקע ותמצאו את זה ב״עוד״ > ״ייבוא״.';

  @override
  String get importUnreadable => 'לא הצלחנו לקרוא את הקישור';

  @override
  String get importUnreadableHint =>
      'ייתכן שהקישור פרטי, מאחורי חומת תשלום או לא זמין. אפשר לנסות שוב, או להעתיק את הטקסט ולהדביק אותו כייבוא חדש.';

  @override
  String get importRetrying => 'מנסים…';

  @override
  String get importInPool => 'במאגר';

  @override
  String get importHaveIt => 'כבר יש לנו אותו?';

  @override
  String get importJoins => 'מצטרף אל ';

  @override
  String get joinTitle => 'לאיזה מקום זה שייך?';

  @override
  String joinMeters(int n) {
    return '$n מ׳ מהמקום שמצאנו';
  }

  @override
  String joinKm(String n) {
    return '$n ק״מ מהמקום שמצאנו';
  }

  @override
  String get joinNoneNear => 'אין במאגר מקום קרוב. אפשר לחפש אותו בשם.';

  @override
  String get joinNoResults => 'לא מצאנו במאגר.';

  @override
  String get joinSearch => 'מקום אחר מהמאגר';

  @override
  String get joinNone => 'אף אחד מהם';

  @override
  String get joinAsNew => 'להוסיף כמקום חדש';

  @override
  String joinTo(String name) {
    return 'לצרף אל $name';
  }

  @override
  String placeDeleteTitle(String name) {
    return 'למחוק את $name?';
  }

  @override
  String placeDeleteBody(String days) {
    return 'המקום משובץ ב$days. המחיקה תוריד אותו גם מהלו״ז.';
  }

  @override
  String placeDeleted(String name) {
    return '$name נמחק מהמאגר';
  }

  @override
  String placeDeletedBoth(String name) {
    return '$name נמחק מהמאגר ומהלו״ז';
  }

  @override
  String placeDeleteFailed(String name) {
    return 'לא הצלחנו למחוק את $name. בדקו את החיבור ונסו שוב.';
  }

  @override
  String get placeWhichDay => 'לאיזה יום?';

  @override
  String placeAddedTo(String name, String day) {
    return '$name נוסף ל$day';
  }

  @override
  String get placeNeedsName => 'צריך שם למקום.';

  @override
  String get placeEdit => 'עריכת מקום';

  @override
  String get placeName => 'שם המקום';

  @override
  String get placeNameOrLink => 'שם המקום או קישור מגוגל מפות';

  @override
  String get placeNotInPool => 'המקום כבר לא במאגר.';

  @override
  String placeOnDay(String day) {
    return 'משובץ ב$day';
  }

  @override
  String get placeSearchMaps => 'חיפוש בגוגל מפות';

  @override
  String get placeFixLocation => 'תיקון מיקום';

  @override
  String get placeAddressCopied => 'הכתובת הועתקה';

  @override
  String get placeShowOnMap => 'הצגה במפה';

  @override
  String get placeNoLocationYet => 'אין עדיין מיקום, אז המקום לא מופיע במפה.';

  @override
  String get placeHeard => 'איפה שמענו על זה';

  @override
  String placeSources(int n) {
    return '$n מקורות';
  }

  @override
  String placeSameSource(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'עוד $n מקומות מאותו מקור',
      one: 'עוד מקום אחד מאותו מקור',
    );
    return '$_temp0';
  }

  @override
  String get srcWatchTiktok => 'לצפייה בטיקטוק';

  @override
  String get srcWatchInstagram => 'לצפייה באינסטגרם';

  @override
  String get srcReadArticle => 'לקריאת הכתבה';

  @override
  String get srcPastedText => 'טקסט שהודבק';

  @override
  String get srcUploadedVideo => 'סרטון שהועלה';

  @override
  String get srcOpenLink => 'פתיחת הקישור';

  @override
  String locateTitle(String name) {
    return 'איפה $name?';
  }

  @override
  String get locateNone =>
      'לא מצאנו. נסו שם אחר, קישור מגוגל מפות, או סמנו על המפה.';

  @override
  String get locateSave => 'שמירת המיקום';

  @override
  String get locateMark => 'לסמן בעצמי על המפה';

  @override
  String get locatePartFailed => 'חלק לא נשמר. בדקו את החיבור ונסו שוב.';

  @override
  String locateLooking(int done, int total) {
    return 'מחפשים מיקומים… $done/$total';
  }

  @override
  String locateFound(int n, int total) {
    return 'מצאנו מיקום ל־$n מתוך $total';
  }

  @override
  String get locateCheck =>
      'בדקו שזה המקום הנכון. אפשר לבטל סימון או לחפש ידנית.';

  @override
  String get locateNothing => 'אין מה לשמור';

  @override
  String locateSaveCount(int n) {
    return 'שמירת $n מיקומים';
  }

  @override
  String get locateSaved => 'נשמר';

  @override
  String get locateSearching => 'מחפשים…';

  @override
  String get locateNotFound => 'לא נמצא';

  @override
  String get locateManual => 'חיפוש ידני';

  @override
  String get locateDrag => 'הזיזו את המפה עד שהסיכה על המקום';

  @override
  String get locateHere => 'המקום כאן';

  @override
  String placeUpdated(String name) {
    return '$name עודכן';
  }

  @override
  String get placeCategory => 'קטגוריה';

  @override
  String get placePlanDay => 'לשבץ ביום?';

  @override
  String get placePoolOnly => 'רק למאגר';

  @override
  String get placeNoDay => 'בלי יום';

  @override
  String get placeWhatToAdd => 'מה להוסיף עליו?';

  @override
  String get placeLinkHint => 'קישור לכתבה, רילס או טיקטוק';

  @override
  String get placeUpdateExisting => 'עדכון המקום הקיים';

  @override
  String get placeIsOther => 'זה מקום אחר, להוסיף כחדש';

  @override
  String get placeAddToDay => 'הוספה ליום';

  @override
  String get placeAlready => 'המקום הזה כבר במאגר';

  @override
  String get placeLocated => 'המיקום נמצא, יופיע על המפה';

  @override
  String get placeNoResults =>
      'לא מצאנו. אפשר לשמור בלי מיקום, או להדביק קישור מגוגל מפות.';

  @override
  String dayAdded(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n מקומות נוספו ל$day',
      one: 'מקום אחד נוסף ל$day',
    );
    return '$_temp0';
  }

  @override
  String get dayUndoFailed => 'הביטול נכשל. בדקו את החיבור ונסו שוב.';

  @override
  String dayAddTo(String day) {
    return 'הוספה ל$day';
  }

  @override
  String dayFrom(String time) {
    return 'החל מ־$time';
  }

  @override
  String get dayAtEnd => 'בסוף היום';

  @override
  String get dayFromPool => 'מהמאגר';

  @override
  String get dayPoolEmpty => 'המאגר עוד ריק. אפשר להוסיף מקום חדש.';

  @override
  String get dayNoSuchPlace => 'אין במאגר מקום כזה.';

  @override
  String dayAlreadyOn(String days) {
    return 'כבר ב$days';
  }

  @override
  String dayPick(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'הוספת $n מקומות',
      one: 'הוספת מקום אחד',
      zero: 'בחרו מקומות להוספה',
    );
    return '$_temp0';
  }

  @override
  String todayTitleIn(int day, String city) {
    return 'יום $day ב$city';
  }

  @override
  String todayIn(int n) {
    return 'בעוד $n דק׳';
  }

  @override
  String todayInHours(int h, int n) {
    return 'בעוד $h ש׳ $n דק׳';
  }

  @override
  String get todayNext => 'הבא בתור';

  @override
  String get durHour => 'שעה';

  @override
  String get durHourHalf => 'שעה וחצי';

  @override
  String get durTwoHours => 'שעתיים';

  @override
  String durMinutes(int n) {
    return '$n דק׳';
  }

  @override
  String durHours(String n) {
    return '$n ש׳';
  }

  @override
  String get todayDone => 'הושלם';

  @override
  String todayFree(String from, String to) {
    return 'פנוי $from עד $to';
  }

  @override
  String get todayAddHere => 'הוספה כאן';

  @override
  String get todayEmpty => 'היום הזה עוד ריק. הוסיפו מקומות מהמאגר.';

  @override
  String get mapDayEmpty =>
      'אין ביום הזה מקומות עם מיקום. הוסיפו מקומות מהמאגר או בכפתור הפלוס.';

  @override
  String get mapPoolEmpty => 'אין עדיין מקומות עם מיקום במאגר.';

  @override
  String get yourTrips => 'הטיולים שלך';

  @override
  String get tripsLoadFailed => 'לא הצלחנו לטעון את הטיולים.';

  @override
  String get allTrips => 'לכל הטיולים';

  @override
  String get tripOpenNow => 'פתוח עכשיו';

  @override
  String get secDocuments => 'מסמכים';

  @override
  String get secBookings => 'הזמנות';

  @override
  String get secMoney => 'כסף ותקשורת';

  @override
  String get secHome => 'בבית';

  @override
  String get secEssentials => 'חובה';

  @override
  String get secClothes => 'בגדים';

  @override
  String get secHealth => 'טיפוח ובריאות';

  @override
  String get secGear => 'ציוד';

  @override
  String get dueOnDay => 'ביום הטיסה';

  @override
  String dueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ימים לפני',
      two: 'יומיים לפני',
      one: 'יום לפני',
    );
    return '$_temp0';
  }

  @override
  String get dueWeek => 'שבוע לפני';

  @override
  String get dueTwoWeeks => 'שבועיים לפני';

  @override
  String get dueMonth => 'חודש לפני';

  @override
  String get dueTwoMonths => 'חודשיים לפני';

  @override
  String get ideaPassportValid => 'דרכון בתוקף לחצי שנה לפחות';

  @override
  String get ideaInsurance => 'ביטוח נסיעות';

  @override
  String get ideaCheckIn => 'צ׳ק-אין לטיסה';

  @override
  String get ideaFlights => 'טיסות הלוך וחזור';

  @override
  String get ideaHotel => 'מלון לכל הלילות';

  @override
  String get ideaTransfer => 'הסעה משדה התעופה';

  @override
  String ideaCash(String currency) {
    return 'להזמין מזומן ($currency)';
  }

  @override
  String get ideaCard => 'לבדוק שהאשראי עובד בחו״ל';

  @override
  String get ideaEsim => 'eSIM או חבילת גלישה';

  @override
  String get ideaMaps => 'להוריד מפות אופליין';

  @override
  String ideaMapsOf(String place) {
    return 'להוריד מפות אופליין של $place';
  }

  @override
  String get ideaPlants => 'מישהו שישקה את העציצים';

  @override
  String get ideaFridge => 'לרוקן את המקרר ולכבות את הדוד';

  @override
  String get ideaPassport => 'דרכון';

  @override
  String get ideaWallet => 'ארנק וכרטיס אשראי';

  @override
  String get ideaCharger => 'מטען וסוללה ניידת';

  @override
  String ideaAdapter(String plugs) {
    return 'מתאם חשמל לשקע $plugs';
  }

  @override
  String get ideaPlugOr => ' או ';

  @override
  String get ideaShoes => 'נעלי הליכה נוחות';

  @override
  String get ideaCoat => 'מעיל חם';

  @override
  String get ideaGloves => 'כפפות וכובע';

  @override
  String get ideaSunHat => 'כובע ומשקפי שמש';

  @override
  String get ideaSwimsuit => 'בגד ים וכפכפים למרחצאות';

  @override
  String get ideaMedicine => 'תרופות קבועות';

  @override
  String get ideaToiletries => 'תיק רחצה';

  @override
  String get ideaHeadphones => 'אוזניות';

  @override
  String get ideaLiquids => 'שקית שקופה לנוזלים לטיסה';

  @override
  String get checkWhatPack => 'מה לארוז?';

  @override
  String get checkWhatDo => 'מה צריך לעשות?';

  @override
  String get checkNotSaved => 'לא נשמר. בדקו את החיבור ונסו שוב.';

  @override
  String get checkNewItem => 'פריט חדש לאריזה';

  @override
  String get checkEditItem => 'עריכת פריט';

  @override
  String get checkNewTask => 'משימה חדשה';

  @override
  String get checkEditTask => 'עריכת משימה';

  @override
  String get checkPackHint => 'מה לארוז';

  @override
  String get checkTaskHint => 'מה צריך לעשות';

  @override
  String get checkGroup => 'קבוצה';

  @override
  String get checkTopic => 'נושא';

  @override
  String get checkByWhen => 'עד מתי';

  @override
  String get checkNoDate => 'בלי מועד';

  @override
  String get checkWho => 'מי';

  @override
  String get checkAnyone => 'מישהו מאיתנו';

  @override
  String get checkEachPerson => 'כל אחד בנפרד';

  @override
  String get checkNote => 'הערה (לא חובה)';

  @override
  String get checkAdd => 'הוספה לרשימה';

  @override
  String get checkNotDeleted => 'לא נמחק. בדקו את החיבור ונסו שוב.';

  @override
  String get checkDelete => 'מחיקה מהרשימה';

  @override
  String get checkNotAdded => 'לא נוסף. בדקו את החיבור ונסו שוב.';

  @override
  String get checkIdeasTitle => 'רעיונות לרשימה';

  @override
  String checkIdeasHint(String place) {
    return 'לפי $place והתאריכים. אפשר להוריד סימון ממה שלא צריך.';
  }

  @override
  String get checkIdeasNone => 'כל הרעיונות כבר ברשימה.';

  @override
  String get checkTasks => 'משימות';

  @override
  String get checkPacking => 'אריזה';

  @override
  String checkAddCount(int n) {
    return 'הוספת $n לרשימה';
  }

  @override
  String get checkSomeone => 'מישהו מהטיול';

  @override
  String checkDaysLeft(int n) {
    return 'עוד $n ימים';
  }

  @override
  String get checkFlyTomorrow => 'טסים מחר';

  @override
  String get checkFlyToday => 'טסים היום';

  @override
  String get checkStarted => 'הטיול התחיל';

  @override
  String get checkTickFailed => 'הסימון לא נשמר. בדקו את החיבור ונסו שוב.';

  @override
  String get checkTitle => 'לפני הטיול';

  @override
  String get checkIdeas => 'רעיונות';

  @override
  String get checkItem => 'פריט';

  @override
  String get checkTask => 'משימה';

  @override
  String checkProgress(int done, int total, int packed, int toPack) {
    return 'משימות $done/$total · האריזה שלי $packed/$toPack';
  }

  @override
  String checkTasksOf(int done, int total) {
    return 'משימות $done/$total';
  }

  @override
  String get checkNoTasks =>
      'עוד אין משימות. אפשר להתחיל מרשימה מוכנה לפי היעד והתאריכים, ולמחוק מה שלא צריך.';

  @override
  String get checkMine => 'שלי';

  @override
  String get checkOpen => 'פתוחות';

  @override
  String get checkEveryone => 'כולם';

  @override
  String get checkAllDone => 'הכל בוצע, אפשר לטוס!';

  @override
  String checkLate(String date) {
    return 'באיחור · היה עד $date';
  }

  @override
  String checkDue(String date, String when) {
    return 'עד $date · $when';
  }

  @override
  String get checkAuto => 'סומן לבד: יש מלון בלינה';

  @override
  String checkEachOf(int n, int total) {
    return 'כל אחד בנפרד · $n מתוך $total';
  }

  @override
  String checkDoneBy(String name) {
    return 'בוצע · $name';
  }

  @override
  String get checkNoPacking =>
      'רשימת האריזה ריקה. כל אחד מסמן את מה שהוא ארז, אז אותה רשימה עובדת לכולם.';

  @override
  String checkPackedOf(int n, int total) {
    return 'ארוזים $n/$total';
  }

  @override
  String get checkOwnOnly => 'כל אחד מסמן רק את מה שהוא ארז';

  @override
  String get checkLongPress => 'לחיצה ארוכה על פריט לעריכה או מחיקה';

  @override
  String get checkReady => 'מוכנים';

  @override
  String get checkReadyList => 'רשימה מוכנה';

  @override
  String get checkAddOwn => 'להוסיף לבד';

  @override
  String get shareTitle => 'שיתוף לטיול';

  @override
  String get shareNoTrips => 'עוד אין טיולים. צרו טיול באתר ונסו שוב.';

  @override
  String get shareWhichTrip => 'לאיזה טיול';

  @override
  String get shareNoLink =>
      'לא מצאנו קישור בשיתוף. שתפו קישור לסרטון או לכתבה.';

  @override
  String get shareWillFind => 'נמצא בזה מקומות';

  @override
  String get newSearchFailed => 'החיפוש לא עבד. בדקו את החיבור ונסו שוב.';

  @override
  String newNameTo(String places) {
    return 'טיול ל$places';
  }

  @override
  String get newMoney => 'מטבעות';

  @override
  String get newLocalMoney => 'מטבע מקומי';

  @override
  String get newHomeMoney => 'מטבע הבית';

  @override
  String newInviteFailed(String names) {
    return 'הטיול נוצר, אבל לא הצלחנו להזמין את $names. אפשר לנסות שוב מתוך הטיול.';
  }

  @override
  String get newFailed => 'לא הצלחנו ליצור את הטיול. נסו שוב.';

  @override
  String newStep(int n) {
    return '$n מתוך 3';
  }

  @override
  String get newWhere => 'לאן נוסעים?';

  @override
  String newRemove(String name) {
    return 'הסרת $name';
  }

  @override
  String get newCityHint => 'עיר, למשל רומא';

  @override
  String get newMoreCity => 'עוד עיר…';

  @override
  String get newName => 'שם הטיול';

  @override
  String get newSuggestion => 'הצעה';

  @override
  String get newPickMoney => 'באיזה מטבע משלמים שם? בחרו מטבע מקומי.';

  @override
  String newMoneyLine(String local, String home) {
    return 'מטבע מקומי $local · מטבע הבית $home';
  }

  @override
  String get newNextWhen => 'הבא: מתי?';

  @override
  String get newPickDay => 'בחרו יום';

  @override
  String get newWhen => 'מתי?';

  @override
  String get newLeave => 'יציאה';

  @override
  String get newReturn => 'חזרה';

  @override
  String newLength(String days, String nights) {
    return '$days, $nights';
  }

  @override
  String get newNextWho => 'הבא: מי מצטרף?';

  @override
  String get newWho => 'מי מצטרף?';

  @override
  String get newWhoHint =>
      'הזינו את המייל שאיתו הם נכנסים לאפליקציה. ההזמנה תחכה להם שם.';

  @override
  String newBadMail(String mail) {
    return '״$mail״ לא נראה כמו מייל.';
  }

  @override
  String get newSkip => 'אפשר גם לדלג ולהזמין אחר כך.';

  @override
  String get newPreview => 'ככה זה ייראה';

  @override
  String newWith(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'עם עוד $n',
      one: 'עם עוד מישהו',
    );
    return '$_temp0';
  }

  @override
  String get newCreating => 'יוצרים…';

  @override
  String get newGo => 'יוצאים לדרך';

  @override
  String get newPrevMonth => 'החודש הקודם';

  @override
  String get newNextMonth => 'החודש הבא';

  @override
  String get stayDates => 'צ׳ק-אין וצ׳ק-אאוט';

  @override
  String get stayNeedsName => 'צריך שם למלון.';

  @override
  String get stayBadPrice => 'המחיר לא נראה כמו מספר.';

  @override
  String get staySaveFailed => 'המלון לא נשמר. בדקו את החיבור ונסו שוב.';

  @override
  String get stayNew => 'מלון חדש';

  @override
  String get stayEdit => 'עריכת מלון';

  @override
  String get stayName => 'שם המלון או קישור מגוגל מפות';

  @override
  String get stayFind => 'חיפוש מיקום';

  @override
  String get stayAddress => 'כתובת (כמו באישור ההזמנה)';

  @override
  String get stayCity => 'עיר';

  @override
  String get stayDatesLabel => 'תאריכים';

  @override
  String get stayConfirmation => 'מספר אישור';

  @override
  String get stayProvider => 'הוזמן דרך (Booking, Airbnb…)';

  @override
  String get stayTotal => 'מחיר כולל';

  @override
  String get optional => 'לא חובה';

  @override
  String get stayPaidHint => 'מלון ששולם עם מחיר נכנס גם להוצאות.';

  @override
  String get stayMore => 'עוד פרטים: שעות, טלפון, ביטול, הערות';

  @override
  String get stayInFrom => 'צ׳ק-אין משעה';

  @override
  String get stayOutBy => 'צ׳ק-אאוט עד';

  @override
  String get stayCancelBy => 'ביטול חינם עד';

  @override
  String get phone => 'טלפון';

  @override
  String get stayLink => 'קישור להזמנה';

  @override
  String get stayNotes => 'הערות: קוד לכספת, ארוחת בוקר, חניה…';

  @override
  String get stayAdd => 'הוספת המלון';

  @override
  String get notEntered => 'לא הוזן';

  @override
  String get staysTitle => 'לינה';

  @override
  String get stayHotel => 'מלון';

  @override
  String get stayNoCity => 'ללא עיר';

  @override
  String stayDocTitle(String name) {
    return 'אישור הזמנה · $name';
  }

  @override
  String get stayTransitNights => 'לילות בדרך';

  @override
  String get stayTransitNight => 'לילה בדרך';

  @override
  String get stayDeleteBody => 'ההוצאה והמסמכים שלו יישארו.';

  @override
  String stayCovered(int n, int total) {
    return '$n מתוך $total מכוסים';
  }

  @override
  String stayMissing(String date) {
    return 'חסרה לינה ללילה של $date';
  }

  @override
  String get stayAddThisNight => '+ מלון ללילה הזה';

  @override
  String get stayThisTransit => 'הלילה בדרך';

  @override
  String stayDouble(String dates) {
    return 'שני מלונות באותו לילה: $dates. כדאי לבדוק שזה לא כפל הזמנה.';
  }

  @override
  String get stayNone => 'אין לינה';

  @override
  String stayNoneOn(String date) {
    return '$date, אין לינה';
  }

  @override
  String get stayOnWay => 'בדרך';

  @override
  String get stayEmpty => 'עוד לא הוזנו מלונות';

  @override
  String get stayEmptyHint =>
      'הוסיפו כל מלון שהזמנתם: תאריכים, כתובת ומספר אישור. הוא יופיע בלו״ז, על המפה ובהוצאות.';

  @override
  String get stayFirst => '+ מלון ראשון';

  @override
  String get stayCheckIn => 'צ׳ק-אין';

  @override
  String get stayCheckOut => 'צ׳ק-אאוט';

  @override
  String get stayOpenMaps => 'פתיחה במפות';

  @override
  String get stayTapCopy => 'אישור · הקשה להעתקה';

  @override
  String get stayPrice => 'מחיר';

  @override
  String stayCancelUntil(String date) {
    return 'ביטול חינם עד $date';
  }

  @override
  String get stayPayThere => 'לתשלום במקום. אחרי התשלום זה ייכנס להוצאות.';

  @override
  String get stayUpload => 'העלאת אישור';

  @override
  String get stayBooking => 'להזמנה';

  @override
  String get stayInExpenses => 'בהוצאות ✓';

  @override
  String get expNeedsAmount => 'כתבו סכום.';

  @override
  String get expOffline =>
      'אין חיבור. ההוצאה שמורה בטלפון ותישמר כשהחיבור יחזור.';

  @override
  String get expSaveFailed => 'ההוצאה לא נשמרה. בדקו את החיבור ונסו שוב.';

  @override
  String get expDeleteFailed => 'המחיקה נכשלה. בדקו את החיבור ונסו שוב.';

  @override
  String get expNew => 'הוצאה חדשה';

  @override
  String get expEdit => 'עריכת הוצאה';

  @override
  String expRate(String currency, String rate, String home) {
    return 'שער שנשמר: 1 $currency = $rate $home';
  }

  @override
  String get expWhat => 'על מה';

  @override
  String get expDescription => 'תיאור (לא חובה)';

  @override
  String get expWhoPaid => 'מי שילם';

  @override
  String get expWhen => 'מתי';

  @override
  String get expNoLink => 'בלי קישור ללו״ז';

  @override
  String get expShared => 'הוצאה משותפת';

  @override
  String get expSharedHint => 'מתחלקת חצי־חצי';

  @override
  String get expPersonalHint => 'אישית: לא נכנסת לחשבון ביניכם';

  @override
  String get add => 'הוספה';

  @override
  String get expDeleteYes => 'כן, למחוק';

  @override
  String get expDelete => 'מחיקת ההוצאה';

  @override
  String get expNameFailed => 'השם לא נשמר. בדקו את החיבור.';

  @override
  String get expSummary => 'סיכום';

  @override
  String get expWhoOwes => 'מי חייב למי';

  @override
  String get expNeedTwo => 'צריך שני חברים בטיול כדי לחשב.';

  @override
  String get expEven => 'אתם מאוזנים 🎉';

  @override
  String get expSplitNote =>
      'הוצאות משותפות מתחלקות חצי־חצי. הוצאות אישיות לא נספרות.';

  @override
  String expPersonalPart(String amount) {
    return 'מזה אישי $amount';
  }

  @override
  String get expByCategory => 'לפי קטגוריה';

  @override
  String get expNoneYet => 'אין עדיין הוצאות.';

  @override
  String get expMyName => 'השם שלי ברשימה';

  @override
  String get expNameHint => 'למשל: שחר';

  @override
  String get expPartner => 'השותף/ה';

  @override
  String get expTitle => 'הוצאות';

  @override
  String get expSummaryButton => 'סיכום וחשבון';

  @override
  String get expOne => 'הוצאה';

  @override
  String get expEmpty =>
      'עוד אין הוצאות.\nלחצו על ״הוצאה״ כדי להוסיף את הראשונה.';

  @override
  String expTodayOn(String date) {
    return 'היום · $date';
  }

  @override
  String expYesterdayOn(String date) {
    return 'אתמול · $date';
  }

  @override
  String get expTotal => 'סה״כ עד עכשיו';

  @override
  String expCount(int n) {
    return '$n הוצאות';
  }

  @override
  String get expPersonal => 'אישי';

  @override
  String get expWaiting => 'שמורה בטלפון, תישמר כשיחזור החיבור';

  @override
  String expPaidBy(String name) {
    return 'שילם/ה: $name';
  }

  @override
  String get notifTestSent => 'נשלחה! בדקו את הטלפון';

  @override
  String get notifTitle => 'התראות';

  @override
  String get notifTripFailed => 'לא הצלחנו לטעון את הטיול';

  @override
  String get notifThisTrip => 'ספירה לאחור לטיול הזה';

  @override
  String get notifPast => 'כבר עבר';

  @override
  String get notifHint =>
      'ההתראות נקבעות לפי השעה בטלפון שלך, ומתעדכנות בכל פעם שפותחים את האפליקציה, גם אם תאריכי הטיול השתנו.';

  @override
  String get notifTest => 'שלחו לי התראת ניסיון';

  @override
  String get notifNextTrip => 'הטיול הבא';

  @override
  String get notifTrip => 'הטיול';

  @override
  String notifDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ימים',
      one: 'יום',
    );
    return '$_temp0';
  }

  @override
  String get notifBlocked => 'ההתראות של האפליקציה כבויות בטלפון.';

  @override
  String get notifTurnOn => 'להפעיל';

  @override
  String get notifChannel => 'ספירה לאחור';

  @override
  String get notifChannelHint =>
      'תזכורות שבוע, 3 ימים ויום לפני הטיול, ובבוקר היציאה';

  @override
  String get notifMute => 'השתק את הטיול';

  @override
  String get remWeek => 'שבוע לפני';

  @override
  String get remThreeDays => '3 ימים לפני';

  @override
  String get remDayBefore => 'יום לפני';

  @override
  String get remTripDay => 'ביום הטיול';

  @override
  String get remWeekWhat => 'משימות פתוחות';

  @override
  String get remThreeDaysWhat => 'התקדמות באריזה';

  @override
  String get remDayBeforeWhat => 'מזג אוויר ומסמכים';

  @override
  String get remTripDayWhat => 'הלו״ז של היום';

  @override
  String get remSkyClear => 'שמיים בהירים';

  @override
  String get remSkyPartly => 'מעונן חלקית';

  @override
  String get remSkyCloudy => 'מעונן';

  @override
  String get remSkyFog => 'ערפל';

  @override
  String get remSkyDrizzle => 'טפטוף';

  @override
  String get remSkyLightRain => 'גשם קל';

  @override
  String get remSkyRain => 'גשם';

  @override
  String get remSkySnow => 'שלג';

  @override
  String get remSkyStorm => 'סופות רעמים';

  @override
  String get remSkyMixed => 'מזג אוויר משתנה';

  @override
  String get remOpenList => 'פתח רשימה';

  @override
  String get remOpenPacking => 'לאריזה';

  @override
  String get remOpenStays => 'ללינה';

  @override
  String get remOpenDocuments => 'למסמכים';

  @override
  String get remOpenToday => 'לו״ז היום';

  @override
  String remWeekTitle(String place) {
    return 'עוד שבוע ב$place';
  }

  @override
  String remWeekTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'נשארו $n משימות ברשימה לפני הטיול.',
      one: 'נשארה משימה אחת ברשימה לפני הטיול.',
      zero: 'כל המשימות ברשימה סגורות. כל הכבוד!',
    );
    return '$_temp0';
  }

  @override
  String get remWeekNoStay => 'עוד אין לינה בטיול. זה הזמן לסגור מלון.';

  @override
  String get remWeekOther => 'זה הזמן לסגור את מה שנשאר לפני הטיול.';

  @override
  String get remPackTitle => '3 ימים לטיסה, מתחילים לארוז';

  @override
  String get remPackAll => 'כל הרשימה שלך כבר ארוזה.';

  @override
  String remPackSome(int n, int total) {
    return 'ארזת $n מתוך $total פריטים.';
  }

  @override
  String get remPackOther => 'זה הזמן להוציא את המזוודה.';

  @override
  String get remFlyTitle => 'מחר טסים!';

  @override
  String remFlyWeather(String place, int min, int max, String sky) {
    return 'ב$place מחר $min°–$max°, $sky.';
  }

  @override
  String get remFlyCheckDocs => 'כדאי לוודא שהדרכונים וכרטיסי הטיסה זמינים.';

  @override
  String remFlyDocs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n מסמכים שמורים במסמכים, גם בלי קליטה.',
      one: 'מסמך אחד שמור במסמכים, גם בלי קליטה.',
      zero: 'כדאי לשמור את כרטיסי הטיסה והדרכונים במסמכים.',
    );
    return '$_temp0';
  }

  @override
  String get remDayTitle => 'היום זה קורה';

  @override
  String remDayFirst(String name, String time) {
    return '$name ב־$time.';
  }

  @override
  String remDayCheckIn(String name) {
    return 'צ׳ק־אין ב$name.';
  }

  @override
  String remDayCheckInFrom(String name, String time) {
    return 'צ׳ק־אין ב$name מ־$time.';
  }

  @override
  String remDayThen(String name, String time) {
    return 'ואחר כך: $name ב־$time.';
  }

  @override
  String get remDayOther => 'נסיעה טובה! הלו״ז של היום מחכה באפליקציה.';

  @override
  String distMeters(int n) {
    return '$n מ׳';
  }

  @override
  String distKm(String n) {
    return '$n ק״מ';
  }

  @override
  String get timelineTitle => 'ציר זמן';

  @override
  String get timelineEmpty =>
      'עוד אין פריטים בלו״ז. מוסיפים ומסדרים בלשונית לו״ז.';

  @override
  String get timelineFreeDay => 'יום פנוי';

  @override
  String get timelineAnytime => 'בכל שעה';

  @override
  String timelineItems(int n) {
    return '$n פריטים';
  }

  @override
  String get timelineDeletedPlace => 'מקום שנמחק';

  @override
  String timelineWalk(int n, String distance) {
    return 'כ־$n דק׳ הליכה · $distance';
  }

  @override
  String timelineTransit(int n, String distance) {
    return 'כ־$n דק׳ תחבורה ציבורית · $distance';
  }

  @override
  String get timelineTight => ' · צפוף';

  @override
  String timelineFree(String time) {
    return 'זמן פנוי: $time';
  }

  @override
  String get docPickFile => 'בחרו קובץ.';

  @override
  String get docNeedsName => 'תנו למסמך שם.';

  @override
  String get docUploadFailed => 'ההעלאה נכשלה. בדקו את החיבור ונסו שוב.';

  @override
  String get docNew => 'מסמך חדש';

  @override
  String get docChoose => 'בחירת קובץ';

  @override
  String get docTypes => 'PDF או תמונה, עד 20MB';

  @override
  String get docReplace => 'להחלפה לחצו שוב';

  @override
  String get docName => 'שם המסמך, למשל: טיסה הלוך';

  @override
  String get docType => 'סוג';

  @override
  String get docWhichDay => 'לאיזה יום';

  @override
  String get docNoDate => 'בלי תאריך';

  @override
  String get docOnPhone => 'שמור בטלפון';

  @override
  String get docKeep => 'שמור בטלפון';

  @override
  String get docOnPhoneHint => 'נפתח גם בלי קליטה, בטלפונים של כולם';

  @override
  String get docSensitive => 'מסמך רגיש';

  @override
  String get docSensitiveHint => 'מוסתר עד שלוחצים ״הצגה״';

  @override
  String get docUploading => 'מעלים…';

  @override
  String get docUpload => 'העלאה';

  @override
  String get docsTitle => 'מסמכים';

  @override
  String get docsEmpty =>
      'כרטיסי טיסה, אישורי הזמנה, ביטוח ודרכונים במקום אחד.\nאפשר לשמור כל מסמך בטלפון לשימוש בלי קליטה.';

  @override
  String get docOpenPass => 'פתיחת כרטיס העלייה';

  @override
  String get docOpenDoc => 'פתיחת המסמך';

  @override
  String docProtected(String title) {
    return '$title · מוגן';
  }

  @override
  String get docOpensAfter => 'נפתח אחרי אישור';

  @override
  String get docOpenFailed => 'לא הצלחנו לפתוח את המסמך. נסו שוב.';

  @override
  String get docChangeFailed => 'השינוי לא נשמר. בדקו את החיבור.';

  @override
  String get docDeleteFailed => 'המחיקה נכשלה. בדקו את החיבור.';

  @override
  String get docShowSensitive => 'מסמך רגיש · הצגה';

  @override
  String get open => 'פתיחה';

  @override
  String get docKept => 'נפתח גם בלי קליטה';

  @override
  String get docKeeping => 'נשמר בטלפונים של כולם…';

  @override
  String get docWillKeep => 'יישמר בטלפונים של כולם';

  @override
  String get docDeleteForever => 'מחיקה לצמיתות';

  @override
  String get docDelete => 'מחיקת המסמך';

  @override
  String get settingsPrivacy => 'פרטיות וחשבון';

  @override
  String get privacyPolicy => 'מדיניות הפרטיות';

  @override
  String get privacyPolicyHint => 'מה נשמר, ומי מקבל אותו';

  @override
  String get deleteAccount => 'מחיקת החשבון';

  @override
  String get deleteAccountHint => 'החשבון, הטיולים שלך והמסמכים';

  @override
  String get deleteAccountShared => 'הטיולים המשותפים שבניהולך';

  @override
  String deleteAccountPeople(int count) {
    return '$count משתתפים';
  }

  @override
  String get deleteAccountKeepTrip => 'ממשיך בלעדיי';

  @override
  String get deleteAccountDropTrip => 'נמחק לכולם';

  @override
  String get deleteAccountDropHint => 'גם אצל שאר המשתתפים, בלי שחזור';

  @override
  String deleteAccountHeir(String name) {
    return '$name במקומך לניהול';
  }

  @override
  String get deleteAccountChange => 'להחליף';

  @override
  String deleteAccountPickHeir(String trip) {
    return 'מי ינהל את $trip?';
  }

  @override
  String get deleteAccountGone => 'נמחקים לתמיד';

  @override
  String get deleteAccountGoneAccount => 'החשבון';

  @override
  String deleteAccountGoneTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count טיולים שרק שלך',
      one: 'טיול אחד שרק שלך',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountGoneDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count מסמכים שהעלית',
      one: 'מסמך אחד שהעלית',
    );
    return '$_temp0';
  }

  @override
  String get listComma => ', ';

  @override
  String get deleteAccountStays => 'נשארים בטיולים המשותפים, בלי השם';

  @override
  String get deleteAccountStaysBody => 'מקומות, תוכנית, לינה והוצאות';

  @override
  String get deleteAccountContinue => 'להמשיך למחיקה';

  @override
  String get deleteAccountTitle => 'למחוק את החשבון?';

  @override
  String get deleteAccountBody => 'זה קורה עכשיו, ואי אפשר לשחזר.';

  @override
  String get deleteAccountForever => 'מחיקה לתמיד';

  @override
  String get deleteAccountBusy => 'מוחקים את החשבון';

  @override
  String get deleteAccountDone => 'החשבון נמחק.';

  @override
  String get deleteAccountDoneApple =>
      'החשבון נמחק. להסרת האפליקציה גם מחשבון Apple: הגדרות האייפון, השם שלך, כניסה עם Apple.';

  @override
  String get deleteAccountFailed => 'המחיקה לא הושלמה. נסו שוב.';

  @override
  String get deleteAccountOutdated =>
      'המשתתפים באחד הטיולים השתנו. בדקו את הבחירות ונסו שוב.';

  @override
  String get travelerDeleted => 'מטייל לשעבר';

  @override
  String get inviteHeading => 'הזמנות';

  @override
  String get inviteWaitingTitle => 'מחכה לך הזמנה';

  @override
  String get inviteWaiting => 'הזמנה לטיול מחכה לתשובה';

  @override
  String get inviteOwnTrip => 'או טיול חדש משלך';

  @override
  String get inviteLabel => 'הזמנה לטיול';

  @override
  String inviteFrom(String name) {
    return 'הזמנה מ$name';
  }

  @override
  String inviteToTrip(String trip) {
    return 'הזמנה לטיול $trip';
  }

  @override
  String get inviteJoin => 'הצטרפות';

  @override
  String get inviteJoinTrip => 'הצטרפות לטיול';

  @override
  String get inviteDecline => 'לא, תודה';

  @override
  String get inviteReport => 'דיווח או חסימה';

  @override
  String get inviteWhatOpens =>
      'אחרי ההצטרפות אפשר לראות ולערוך את התוכנית, המקומות, ההוצאות והמסמכים.';

  @override
  String get inviteWhatTheySee => 'שאר הנוסעים יראו את השם והמייל שלך.';

  @override
  String get inviteBlockedThere => 'בטיול הזה יש מישהו שחסמת.';

  @override
  String inviteJoined(String trip) {
    return '$trip ברשימת הטיולים שלך';
  }

  @override
  String get inviteDeclined => 'ההזמנה נדחתה';

  @override
  String travelersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n נוסעים',
      one: 'נוסע אחד',
    );
    return '$_temp0';
  }

  @override
  String get travelerInviteWaits => 'מחכה לתשובה';

  @override
  String get travelerInviteDeclined => 'ההזמנה נדחתה';

  @override
  String travelersInvitedAgain(String name) {
    return '$name יחזור לטיול אחרי אישור ההזמנה';
  }

  @override
  String get travelersYouBlocked =>
      'חסמת את האדם הזה. כדי להזמין, צריך קודם לבטל את החסימה בהגדרות.';

  @override
  String reportName(String name) {
    return 'דיווח על $name';
  }

  @override
  String get reportContent => 'דיווח על התוכן';

  @override
  String get reportTitle => 'מה הבעיה?';

  @override
  String get reportPrivate =>
      'הדיווח מגיע רק לצוות Tripalm. שאר הנוסעים לא יראו אותו.';

  @override
  String get reportSpam => 'ספאם או הונאה';

  @override
  String get reportHarassment => 'הטרדה או איומים';

  @override
  String get reportOffensive => 'תוכן מיני או פוגעני';

  @override
  String get reportImpersonation => 'התחזות';

  @override
  String get reportOther => 'משהו אחר';

  @override
  String get reportDetails => 'פרטים נוספים (לא חובה)';

  @override
  String get reportSend => 'שליחת הדיווח';

  @override
  String get reportFailed => 'הדיווח לא נשלח. בדקו את החיבור ונסו שוב.';

  @override
  String get reportSent => 'תודה, הדיווח נשלח';

  @override
  String get reportSentBody =>
      'נבדוק אותו בהקדם. תוכן שמפר את הכללים יוסר, ומי שמפר אותם עלול לאבד את החשבון.';

  @override
  String get reportDone => 'סיום';

  @override
  String get block => 'חסימה';

  @override
  String blockName(String name) {
    return 'חסימת $name';
  }

  @override
  String get blockNameHint => 'בלי הזמנות חדשות ביניכם';

  @override
  String blockTitle(String name) {
    return 'לחסום את $name?';
  }

  @override
  String get blockInvites => 'לא יהיו הזמנות חדשות ביניכם, לשני הכיוונים.';

  @override
  String get blockSilent => 'לא נשלחת על כך הודעה.';

  @override
  String get blockTrips => 'מה לעשות בטיולים המשותפים?';

  @override
  String get blockTripMine => 'בניהולך';

  @override
  String blockTripOf(String name) {
    return 'בניהול $name';
  }

  @override
  String blockRemove(String name) {
    return 'להסיר את $name';
  }

  @override
  String get blockKeep => 'להשאיר';

  @override
  String get blockLeave => 'לעזוב';

  @override
  String get blockStay => 'להישאר';

  @override
  String blockDone(String name) {
    return '$name בחסימה';
  }

  @override
  String get blockedPeople => 'אנשים שחסמת';

  @override
  String get blockedPeopleHint => 'ואיך מבטלים חסימה';

  @override
  String get blockedNone =>
      'אין אנשים שחסמת. אפשר לחסום מתוך הזמנה, או מפרטי הנוסע ברשימת הנוסעים.';

  @override
  String blockedSince(String date) {
    return 'בחסימה מ־$date';
  }

  @override
  String get unblock => 'ביטול חסימה';

  @override
  String get terms => 'תנאי השימוש';

  @override
  String get termsHint => 'הכללים של האפליקציה';

  @override
  String get termsTitle => 'כמה כללים\nלפני שיוצאים לדרך';

  @override
  String get termsKnown => 'מזמינים רק אנשים שמכירים.';

  @override
  String get termsRespect => 'בלי הטרדה, איומים, שנאה או תוכן מיני.';

  @override
  String get termsOwn => 'מעלים רק תוכן שמותר לך לשתף.';

  @override
  String get termsReport =>
      'אפשר לדווח על תוכן ולחסום אנשים. מי שמפר את הכללים עלול לאבד את החשבון.';

  @override
  String get termsAgree => 'הסכמה והמשך';

  @override
  String termsAgreeNote(String button) {
    return 'בלחיצה על \"$button\" יש הסכמה לתנאי השימוש. כדאי לקרוא גם את מדיניות הפרטיות.';
  }
}
