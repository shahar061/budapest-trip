import type { Locale } from "@/i18n/locales";

type Entry = { name: string; text: string };
type Policy = {
  title: string;
  updated: string;
  intro: string;
  who: { title: string; text: string; contact: string };
  collect: { title: string; items: Entry[]; not: string };
  use: { title: string; items: string[] };
  share: { title: string; travelers: string; intro: string; items: Entry[]; no: string };
  keep: { title: string; items: string[] };
  remove: { title: string; text: string; link: string };
  protect: { title: string; text: string };
  rights: { title: string; text: string };
  children: { title: string; text: string };
  changes: { title: string; text: string };
};

/**
 * The policy, in both languages. It describes what the code does: update it (and POLICY_DATE in
 * lib/legal.ts) together with any change to what is stored or to which service receives something,
 * and the stores' own privacy forms with it.
 */
export const POLICY: Record<Locale, Policy> = {
  en: {
    title: "Privacy policy",
    updated: "Last updated: {date}",
    intro: "This policy covers the {app} mobile app and website. It says what we keep about you, why, who else receives it, and how to delete it.",
    who: {
      title: "Who we are",
      text: "{app} is made by {developer}, who is responsible for your information.",
      contact: "For any question or request about privacy, write to:",
    },
    collect: {
      title: "What we keep",
      items: [
        { name: "Your account", text: "your name, email address and profile picture link, as Google or Apple give them when you sign in. We never see your password. With Apple you can hide your email." },
        { name: "Your trips", text: "destinations, dates, places, plans, notes, checklists, hotel bookings, and expenses with who paid." },
        { name: "Documents you upload", text: "such as tickets and booking confirmations." },
        { name: "What you import", text: "the links, videos and text you add, and the text, summary and places found in them." },
        { name: "People you invite", text: "the email addresses you enter, so the invitation waits for that person until they answer it." },
        { name: "Reports and blocks", text: "the people you blocked, and what you report, with a copy of the reported content." },
        { name: "Settings and use", text: "your language, your plan, how many imports, searches and routes you made, and when you agreed to the terms of use." },
        { name: "How the app is used", text: "which days you opened it, on iPhone or Android and in which version. We also count how often each screen is opened by everyone together, and how many imports each trip had. The counts don't include what is written in your trips." },
        { name: "Crash reports", text: "when the mobile app fails: what broke in the code, the phone's model, system, language and state (such as free memory), the country it was sent from, and a random number for that installation. We leave out your name, your email and what is in your trips." },
        { name: "Technical records", text: "our servers record requests, which can include your IP address and device type, to keep the service working and safe." },
      ],
      not: "We don't read your phone's location or contacts, and we use no advertising tools or outside analytics service. You can turn off crash reports and the counts of days and screens in the mobile app, under Settings. The app keeps a copy of your trips and the documents you choose on your phone, so they open without a connection.",
    },
    use: {
      title: "Why we use it",
      items: [
        "To provide the app: show your trips, share them with the people on them, and sync your devices.",
        "To do what you ask for: read an import, search for a place, find a route or show the weather.",
        "To learn which parts of the app help people and which don't.",
        "To limit imports, searches and routes (we count how many you make, not what they were), fix faults, review reports and prevent abuse.",
      ],
    },
    share: {
      title: "Who else receives it",
      travelers: "Everyone on a trip sees what is in it, including its documents and expenses, along with your name and email address. Someone you invite sees them too, with the trip's name, dates and number of travelers. Share a document only with a trip whose travelers may see it.",
      intro: "We also use these services, and each receives only what its job needs:",
      items: [
        { name: "Supabase", text: "stores the accounts, trips and files. The database is in Frankfurt, Germany." },
        { name: "Vercel", text: "runs our website and servers." },
        { name: "Sentry", text: "receives the mobile app's crash reports and keeps them in the European Union." },
        { name: "Google and Apple", text: "sign you in. Google Maps or Apple Maps receive a place or route when you open it there." },
        { name: "OpenRouter and Google", text: "artificial intelligence that reads an import. They receive the video, its caption, or the article or text you pasted, and your trip's destination, but not your name or email. The app asks your permission before your first import, and you can take it back in Settings. Don't import text with private details." },
        { name: "TikWM and Apify", text: "fetch a public TikTok or Instagram post. They receive its link, not who asked." },
        { name: "HERE", text: "receives the words of a place search and the points of a route." },
        { name: "Open-Meteo", text: "receives your destination's name or location, for city search and the forecast." },
        { name: "OpenFreeMap", text: "receives the map area you look at." },
        { name: "Unsplash", text: "receives the destination's name and supplies the trip's photo." },
        { name: "Frankfurter", text: "receives a currency and a date, for exchange rates." },
      ],
      no: "Services your phone contacts directly, such as the map, the weather, the trip photo and crash reports, also see your IP address. Some of these services work outside your country. We don't sell your information, and don't give it to advertisers. We may disclose information when the law requires it.",
    },
    keep: {
      title: "How long we keep it",
      items: [
        "Your account and trips: until you delete them.",
        "A trip you delete: 30 days in \"Recently deleted\", then it is erased with its files. Deleting your account erases it right away.",
        "A video file you upload for an import: removed once it has been read. If reading fails, it stays until you delete the trip or your account.",
        "A report: until it is handled and no longer needed to prevent abuse, also after an account is deleted. It then has no link to the account, but the copied content can still show a name or email address.",
        "The days you opened the app: 13 months, or until you delete your account. Totals that aren't linked to anyone stay.",
        "A crash report: up to 90 days.",
        "Our providers' technical records and backups: erased on their own schedule.",
      ],
    },
    remove: {
      title: "Deleting your account and information",
      text: "In the app: Settings, then Delete account. It happens right away. Trips only you are on and every document you uploaded are erased. On trips shared with others, the places, plan, stays and expenses you added stay for them, without your name or email. Without the app, ask us by email.",
      link: "How to delete an account, step by step",
    },
    protect: {
      title: "How we protect it",
      text: "Information is encrypted on its way to and from our servers. Files are private, and the database lets only the people on a trip read it. No system is perfectly secure, so think before uploading documents such as passports.",
    },
    rights: {
      title: "Your rights",
      text: "You can ask us for a copy of your information, to correct or delete it, or to stop using it in some way. Write to the address above and we will answer within 30 days. You can also complain to the privacy authority where you live.",
    },
    children: { title: "Children", text: "The app isn't meant for children under 13, and we don't knowingly keep their information." },
    changes: { title: "Changes", text: "When this policy changes we update the date at the top. We will say so in the app before a change that matters takes effect." },
  },
  he: {
    title: "מדיניות פרטיות",
    updated: "עודכן לאחרונה: {date}",
    intro: "המדיניות הזאת חלה על האפליקציה ועל האתר של {app}. כתוב בה מה אנחנו שומרים עליך, למה, מי עוד מקבל את המידע ואיך מוחקים אותו.",
    who: {
      title: "מי אנחנו",
      text: "האחריות על {app} ועל המידע שלך היא של {developer}.",
      contact: "לכל שאלה או בקשה בנושא פרטיות אפשר לכתוב אל:",
    },
    collect: {
      title: "מה אנחנו שומרים",
      items: [
        { name: "החשבון שלך", text: "השם, כתובת המייל והקישור לתמונת הפרופיל, כפי ש־Google או Apple מוסרות בכניסה. הסיסמה שלך אף פעם לא מגיעה אלינו. עם Apple אפשר להסתיר את המייל." },
        { name: "הטיולים שלך", text: "יעדים, תאריכים, מקומות, תוכניות, הערות, רשימות, הזמנות של מלונות, והוצאות עם שם המשלם." },
        { name: "מסמכים שהעלית", text: "למשל כרטיסים ואישורי הזמנה." },
        { name: "מה שייבאת", text: "הקישורים, הסרטונים והטקסטים שהוספת, והטקסט, הסיכום והמקומות שנמצאו בהם." },
        { name: "מי שהזמנת", text: "כתובות המייל שהקלדת, כדי שההזמנה תחכה למוזמנים עד שיענו עליה." },
        { name: "דיווחים וחסימות", text: "האנשים שחסמת, ומה שדיווחת עליו, עם עותק של התוכן." },
        { name: "הגדרות ושימוש", text: "השפה, סוג המנוי, מספר הייבואים, החיפושים והמסלולים שעשית, ומתי הסכמת לתנאי השימוש." },
        { name: "השימוש באפליקציה", text: "באילו ימים פתחת אותה, באייפון או באנדרואיד ובאיזו גרסה. אנחנו גם סופרים כמה פעמים נפתח כל מסך אצל כולם ביחד, וכמה ייבואים היו בכל טיול. הספירה לא כוללת את מה שכתוב בטיולים." },
        { name: "דוחות קריסה", text: "כשיש תקלה באפליקציה: מה השתבש בקוד, דגם הטלפון, מערכת ההפעלה, השפה והמצב שלו (למשל זיכרון פנוי), המדינה שממנה נשלח הדוח, ומספר אקראי של ההתקנה. השם, המייל ותוכן הטיולים שלך לא נכללים." },
        { name: "רישום טכני", text: "השרתים שלנו רושמים פניות, ובהן ייתכנו כתובת ה־IP וסוג המכשיר, כדי שהשירות יעבוד ויישאר בטוח." },
      ],
      not: "אנחנו לא קוראים את המיקום או את אנשי הקשר בטלפון, ולא משתמשים בכלי פרסום או בשירות ניתוח חיצוני. אפשר לכבות את דוחות הקריסה ואת ספירת הימים והמסכים בהגדרות של האפליקציה. האפליקציה שומרת בטלפון עותק של הטיולים ושל המסמכים שבחרת, כדי שייפתחו גם בלי חיבור.",
    },
    use: {
      title: "למה אנחנו משתמשים במידע",
      items: [
        "כדי להפעיל את האפליקציה: להציג את הטיולים, לשתף אותם עם המשתתפים ולסנכרן בין המכשירים.",
        "כדי לבצע את מה שביקשת: לקרוא ייבוא, לחפש מקום, למצוא מסלול או להציג את מזג האוויר.",
        "כדי ללמוד אילו חלקים באפליקציה עוזרים ואילו לא.",
        "כדי להגביל ייבואים, חיפושים ומסלולים (אנחנו סופרים כמה עשית, לא מה חיפשת), לתקן תקלות, לבדוק דיווחים ולמנוע שימוש לרעה.",
      ],
    },
    share: {
      title: "מי עוד מקבל את המידע",
      travelers: "כל מי שבטיול רואה את מה שיש בו, כולל המסמכים וההוצאות, וגם את השם וכתובת המייל שלך. גם מי שהזמנת רואה אותם, עם שם הטיול, התאריכים ומספר הנוסעים. כדאי להעלות מסמך רק לטיול שכל המשתתפים בו יכולים לראות אותו.",
      intro: "אנחנו נעזרים גם בשירותים האלה, וכל אחד מקבל רק את מה שנחוץ לתפקידו:",
      items: [
        { name: "Supabase", text: "שומר את החשבונות, הטיולים והקבצים. מסד הנתונים נמצא בפרנקפורט שבגרמניה." },
        { name: "Vercel", text: "מפעיל את האתר ואת השרתים שלנו." },
        { name: "Sentry", text: "מקבל את דוחות הקריסה של האפליקציה ושומר אותם באיחוד האירופי." },
        { name: "Google ו־Apple", text: "מאמתות את הכניסה. Google Maps או Apple Maps מקבלות מקום או מסלול כשפותחים אותו שם." },
        { name: "OpenRouter ו־Google", text: "בינה מלאכותית שקוראת את הייבוא. הן מקבלות את הסרטון, את הכיתוב שלו, או את הכתבה או הטקסט שהדבקת, ואת יעד הטיול, אבל לא את השם או המייל שלך. לפני הייבוא הראשון האפליקציה מבקשת את רשותך, ואפשר לבטל אותה בהגדרות. לא כדאי לייבא טקסט עם פרטים אישיים." },
        { name: "TikWM ו־Apify", text: "מביאים פוסט ציבורי מטיקטוק או מאינסטגרם. הם מקבלים את הקישור, ולא מי ביקש." },
        { name: "HERE", text: "מקבל את מילות החיפוש של מקום ואת הנקודות של מסלול." },
        { name: "Open-Meteo", text: "מקבל את שם היעד או מיקומו, לחיפוש עיר ולתחזית." },
        { name: "OpenFreeMap", text: "מקבל את אזור המפה שמוצג." },
        { name: "Unsplash", text: "מקבל את שם היעד ומספק את תמונת הטיול." },
        { name: "Frankfurter", text: "מקבל מטבע ותאריך, לשערי המרה." },
      ],
      no: "שירותים שהטלפון פונה אליהם ישירות, כמו המפה, מזג האוויר, תמונת הטיול ודוחות הקריסה, רואים גם את כתובת ה־IP שלך. חלק מהשירותים פועלים מחוץ למדינה שלך. אנחנו לא מוכרים את המידע ולא מעבירים אותו למפרסמים. ייתכן שנמסור מידע אם החוק מחייב זאת.",
    },
    keep: {
      title: "כמה זמן המידע נשמר",
      items: [
        "החשבון והטיולים: עד שמוחקים אותם.",
        "טיול שנמחק: 30 יום ב\"נמחקו לאחרונה\", ואז הוא נמחק לתמיד עם הקבצים שלו. מחיקת החשבון מוחקת אותו מיד.",
        "קובץ סרטון שהעלית לייבוא: נמחק אחרי שנקרא. אם הקריאה נכשלה, הוא נשאר עד מחיקת הטיול או החשבון.",
        "דיווח: עד שטופל ואין בו עוד צורך למניעת שימוש לרעה, גם אחרי מחיקת חשבון. אז אין בו קישור לחשבון, אבל בעותק של התוכן עדיין יכולים להופיע שם או כתובת מייל.",
        "הימים שבהם פתחת את האפליקציה: 13 חודשים, או עד מחיקת החשבון. סיכומים שלא מקושרים לאף אחד נשארים.",
        "דוח קריסה: עד 90 יום.",
        "רישומים טכניים וגיבויים אצל הספקים שלנו: נמחקים לפי לוח הזמנים שלהם.",
      ],
    },
    remove: {
      title: "מחיקת החשבון והמידע",
      text: "באפליקציה: הגדרות, ואז מחיקת החשבון. זה קורה מיד. טיולים שרק שלך וכל המסמכים שהעלית נמחקים. בטיולים משותפים נשארים למשתתפים האחרים המקומות, התוכנית, הלינה וההוצאות שהוספת, בלי השם והמייל שלך. בלי האפליקציה אפשר לבקש מאיתנו במייל.",
      link: "איך מוחקים חשבון, שלב אחר שלב",
    },
    protect: {
      title: "איך אנחנו שומרים על המידע",
      text: "המידע מוצפן בדרך אל השרתים שלנו ומהם. הקבצים פרטיים, ומסד הנתונים מאפשר רק למשתתפי הטיול לקרוא אותו. אין מערכת בטוחה לחלוטין, ולכן כדאי לחשוב פעמיים לפני שמעלים מסמכים כמו דרכון.",
    },
    rights: {
      title: "הזכויות שלך",
      text: "אפשר לבקש מאיתנו עותק של המידע שלך, תיקון או מחיקה שלו, או הפסקה של שימוש מסוים בו. כתבו לכתובת שלמעלה ונענה תוך 30 יום. אפשר גם להתלונן ברשות להגנת הפרטיות במקום מגוריך.",
    },
    children: { title: "ילדים", text: "האפליקציה לא מיועדת לילדים מתחת לגיל 13, ואנחנו לא שומרים ביודעין מידע עליהם." },
    changes: { title: "שינויים", text: "כשהמדיניות משתנה אנחנו מעדכנים את התאריך שלמעלה. לפני שינוי משמעותי נודיע על כך באפליקציה." },
  },
};
