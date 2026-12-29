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
 * The policy, in every language of the website. It describes what the code does: update it (and POLICY_DATE in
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
        { name: "OpenRouter and Google", text: "artificial intelligence that reads an import and, if you allow it, writes short descriptions of the places in your trip. For an import they receive the video, its caption, or the article or text you pasted, and your trip's destination, but not your name or email. The app asks your permission before your first import, and you can take it back in Settings. Don't import text with private details. For descriptions they receive the names, types and addresses of the trip's places, its destinations and what your imports said about those places, and the app asks for that separately." },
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
        { name: "OpenRouter ו־Google", text: "בינה מלאכותית שקוראת את הייבוא, ואם אישרת גם כותבת תיאורים קצרים למקומות שבטיול. בייבוא הן מקבלות את הסרטון, את הכיתוב שלו, או את הכתבה או הטקסט שהדבקת, ואת יעד הטיול, אבל לא את השם או המייל שלך. לפני הייבוא הראשון האפליקציה מבקשת את רשותך, ואפשר לבטל אותה בהגדרות. לא כדאי לייבא טקסט עם פרטים אישיים. לתיאורים הן מקבלות את השמות, הסוגים והכתובות של המקומות בטיול, את היעדים ואת מה שנאמר על המקומות בייבואים, ועל זה האפליקציה מבקשת רשות בנפרד." },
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
  de: {
    title: "Datenschutzerklärung",
    updated: "Zuletzt aktualisiert: {date}",
    intro: "Diese Erklärung gilt für die mobile App und die Website von {app}. Sie sagt, was wir über dich speichern, warum, wer es sonst noch bekommt und wie du es löschst.",
    who: {
      title: "Wer wir sind",
      text: "{app} wird von {developer} gemacht. {developer} ist für deine Daten verantwortlich.",
      contact: "Bei Fragen oder Anliegen zum Datenschutz schreib an:",
    },
    collect: {
      title: "Was wir speichern",
      items: [
        { name: "Dein Konto", text: "dein Name, deine E-Mail-Adresse und der Link zu deinem Profilbild, wie Google oder Apple sie bei der Anmeldung übermitteln. Dein Passwort sehen wir nie. Mit Apple kannst du deine E-Mail-Adresse verbergen." },
        { name: "Deine Reisen", text: "Reiseziele, Daten, Orte, Pläne, Notizen, Checklisten, Hotelbuchungen und Ausgaben mit der Angabe, wer bezahlt hat." },
        { name: "Dokumente, die du hochlädst", text: "zum Beispiel Tickets und Buchungsbestätigungen." },
        { name: "Was du importierst", text: "die Links, Videos und Texte, die du hinzufügst, und der Text, die Zusammenfassung und die Orte, die darin gefunden wurden." },
        { name: "Personen, die du einlädst", text: "die E-Mail-Adressen, die du eingibst, damit die Einladung auf die Person wartet, bis sie antwortet." },
        { name: "Meldungen und Blockierungen", text: "die Personen, die du blockiert hast, und was du meldest, mit einer Kopie des gemeldeten Inhalts." },
        { name: "Einstellungen und Nutzung", text: "deine Sprache, dein Tarif, wie viele Importe, Suchen und Routen du gemacht hast und wann du den Nutzungsbedingungen zugestimmt hast." },
        { name: "Wie die App genutzt wird", text: "an welchen Tagen du sie geöffnet hast, auf iPhone oder Android und in welcher Version. Wir zählen auch, wie oft jede Seite der App von allen zusammen geöffnet wird und wie viele Importe jede Reise hatte. Die Zählungen enthalten nicht, was in deinen Reisen steht." },
        { name: "Absturzberichte", text: "wenn die mobile App versagt: was im Code schiefging, Modell, System, Sprache und Zustand des Handys (zum Beispiel freier Speicher), das Land, aus dem der Bericht gesendet wurde, und eine zufällige Nummer für diese Installation. Deinen Namen, deine E-Mail-Adresse und den Inhalt deiner Reisen lassen wir weg." },
        { name: "Technische Aufzeichnungen", text: "unsere Server zeichnen Anfragen auf, die deine IP-Adresse und deinen Gerätetyp enthalten können, damit der Dienst funktioniert und sicher bleibt." },
      ],
      not: "Wir lesen weder den Standort noch die Kontakte deines Handys und verwenden keine Werbe-Tools und keinen externen Analysedienst. Absturzberichte und die Zählung von Tagen und Seiten kannst du in der mobilen App unter „Einstellungen“ ausschalten. Die App behält eine Kopie deiner Reisen und der ausgewählten Dokumente auf deinem Handy, damit sie sich ohne Verbindung öffnen.",
    },
    use: {
      title: "Wofür wir es verwenden",
      items: [
        "Um die App bereitzustellen: deine Reisen zu zeigen, sie mit den Reisenden zu teilen und deine Geräte abzugleichen.",
        "Um zu tun, worum du bittest: einen Import zu lesen, einen Ort zu suchen, eine Route zu finden oder das Wetter zu zeigen.",
        "Um zu lernen, welche Teile der App helfen und welche nicht.",
        "Um Importe, Suchen und Routen zu begrenzen (wir zählen, wie viele du machst, nicht welche), Fehler zu beheben, Meldungen zu prüfen und Missbrauch zu verhindern.",
      ],
    },
    share: {
      title: "Wer es sonst noch bekommt",
      travelers: "Alle in einer Reise sehen, was darin ist, auch die Dokumente und Ausgaben, sowie deinen Namen und deine E-Mail-Adresse. Auch wer von dir eingeladen wird, sieht Namen und E-Mail-Adresse, dazu den Namen der Reise, die Daten und die Anzahl der Reisenden. Teile ein Dokument nur in einer Reise, deren Reisende es sehen dürfen.",
      intro: "Wir nutzen außerdem diese Dienste, und jeder bekommt nur, was er für seine Aufgabe braucht:",
      items: [
        { name: "Supabase", text: "speichert Konten, Reisen und Dateien. Die Datenbank steht in Frankfurt, Deutschland." },
        { name: "Vercel", text: "betreibt unsere Website und unsere Server." },
        { name: "Sentry", text: "bekommt die Absturzberichte der mobilen App und bewahrt sie in der Europäischen Union auf." },
        { name: "Google und Apple", text: "melden dich an. Google Maps oder Apple Maps bekommen einen Ort oder eine Route, wenn du sie dort öffnest." },
        { name: "OpenRouter und Google", text: "künstliche Intelligenz, die einen Import liest und, wenn du es erlaubst, kurze Beschreibungen der Orte deiner Reise schreibt. Bei einem Import bekommen sie das Video, die Bildunterschrift oder den Artikel oder Text, den du eingefügt hast, und dein Reiseziel, aber nicht deinen Namen oder deine E-Mail-Adresse. Die App bittet dich vor dem ersten Import um Erlaubnis, und du kannst sie in den Einstellungen zurücknehmen. Importiere keinen Text mit privaten Angaben. Für Beschreibungen bekommen sie Namen, Art und Adressen der Orte der Reise, die Reiseziele und was deine Importe über diese Orte gesagt haben. Danach fragt die App gesondert." },
        { name: "TikWM und Apify", text: "holen einen öffentlichen Beitrag von TikTok oder Instagram. Sie bekommen den Link, aber nicht, wer gefragt hat." },
        { name: "HERE", text: "bekommt die Wörter einer Ortssuche und die Punkte einer Route." },
        { name: "Open-Meteo", text: "bekommt den Namen oder die Lage deines Reiseziels, für die Städtesuche und die Vorhersage." },
        { name: "OpenFreeMap", text: "bekommt den Kartenausschnitt, den du ansiehst." },
        { name: "Unsplash", text: "bekommt den Namen des Reiseziels und liefert das Foto der Reise." },
        { name: "Frankfurter", text: "bekommt eine Währung und ein Datum, für Wechselkurse." },
      ],
      no: "Dienste, die dein Handy direkt anspricht, wie Karte, Wetter, Reisefoto und Absturzberichte, sehen auch deine IP-Adresse. Einige dieser Dienste arbeiten außerhalb deines Landes. Wir verkaufen deine Daten nicht und geben sie nicht an Werbetreibende weiter. Wir können Daten offenlegen, wenn das Gesetz es verlangt.",
    },
    keep: {
      title: "Wie lange wir es aufbewahren",
      items: [
        "Dein Konto und deine Reisen: bis du sie löschst.",
        "Eine gelöschte Reise: 30 Tage unter „Zuletzt gelöscht“, dann wird sie mit ihren Dateien gelöscht. Wenn du dein Konto löschst, geschieht das sofort.",
        "Eine Videodatei, die du für einen Import hochlädst: wird entfernt, sobald sie gelesen wurde. Wenn das Lesen fehlschlägt, bleibt sie, bis du die Reise oder dein Konto löschst.",
        "Eine Meldung: bis sie bearbeitet ist und nicht mehr gebraucht wird, um Missbrauch zu verhindern, auch nachdem ein Konto gelöscht wurde. Dann hat sie keine Verbindung mehr zum Konto, aber der kopierte Inhalt kann noch einen Namen oder eine E-Mail-Adresse zeigen.",
        "Die Tage, an denen du die App geöffnet hast: 13 Monate oder bis du dein Konto löschst. Summen, die mit niemandem verknüpft sind, bleiben.",
        "Ein Absturzbericht: bis zu 90 Tage.",
        "Technische Aufzeichnungen und Sicherungskopien unserer Anbieter: werden nach deren eigenem Zeitplan gelöscht.",
      ],
    },
    remove: {
      title: "Dein Konto und deine Daten löschen",
      text: "In der App: „Einstellungen“, dann „Konto löschen“. Es geschieht sofort. Reisen, bei denen nur du dabei bist, und alle Dokumente, die du hochgeladen hast, werden gelöscht. In gemeinsamen Reisen bleiben die Orte, der Plan, die Unterkünfte und Ausgaben, die du hinzugefügt hast, für die anderen erhalten, ohne deinen Namen und deine E-Mail-Adresse. Ohne die App kannst du uns per E-Mail darum bitten.",
      link: "Ein Konto löschen, Schritt für Schritt",
    },
    protect: {
      title: "Wie wir es schützen",
      text: "Daten sind auf dem Weg zu unseren Servern und zurück verschlüsselt. Dateien sind privat, und die Datenbank lässt nur die Menschen in einer Reise sie lesen. Kein System ist vollkommen sicher, also überlege gut, bevor du Dokumente wie Reisepässe hochlädst.",
    },
    rights: {
      title: "Deine Rechte",
      text: "Du kannst uns um eine Kopie deiner Daten bitten, darum, sie zu berichtigen oder zu löschen, oder darum, sie für einen bestimmten Zweck nicht mehr zu verwenden. Schreib an die Adresse oben, und wir antworten innerhalb von 30 Tagen. Du kannst dich auch bei der Datenschutzbehörde an deinem Wohnort beschweren.",
    },
    children: { title: "Kinder", text: "Die App ist nicht für Kinder unter 13 Jahren gedacht, und wir speichern nicht wissentlich Daten über sie." },
    changes: { title: "Änderungen", text: "Wenn sich diese Erklärung ändert, aktualisieren wir das Datum oben. Vor einer wichtigen Änderung sagen wir in der App Bescheid." },
  },
  es: {
    title: "Política de privacidad",
    updated: "Última actualización: {date}",
    intro: "Esta política se aplica a la app móvil y al sitio web de {app}. Explica qué guardamos sobre ti, por qué, quién más lo recibe y cómo eliminarlo.",
    who: {
      title: "Quiénes somos",
      text: "{app} es obra de {developer}, responsable de tu información.",
      contact: "Para cualquier pregunta o solicitud sobre privacidad, escribe a:",
    },
    collect: {
      title: "Qué guardamos",
      items: [
        { name: "Tu cuenta", text: "tu nombre, tu correo y el enlace a tu foto de perfil, tal como los dan Google o Apple al iniciar sesión. Nunca vemos tu contraseña. Con Apple puedes ocultar tu correo." },
        { name: "Tus viajes", text: "destinos, fechas, lugares, planes, notas, listas, reservas de hotel y gastos con quién los pagó." },
        { name: "Los documentos que subes", text: "como entradas y confirmaciones de reserva." },
        { name: "Lo que importas", text: "los enlaces, videos y textos que añades, y el texto, el resumen y los lugares encontrados en ellos." },
        { name: "Las personas que invitas", text: "los correos que escribes, para que la invitación espere a esa persona hasta que responda." },
        { name: "Denuncias y bloqueos", text: "las personas que bloqueaste y lo que denuncias, con una copia del contenido denunciado." },
        { name: "Ajustes y uso", text: "tu idioma, tu plan, cuántas importaciones, búsquedas y rutas hiciste, y cuándo aceptaste los términos de uso." },
        { name: "Cómo se usa la app", text: "qué días la abriste, en iPhone o Android y en qué versión. También contamos cuántas veces abre cada pantalla el conjunto de las personas usuarias y cuántas importaciones tuvo cada viaje. Los recuentos no incluyen lo que está escrito en tus viajes." },
        { name: "Informes de fallos", text: "cuando falla la app móvil: qué se rompió en el código, el modelo, el sistema, el idioma y el estado del teléfono (como la memoria libre), el país desde el que se envió y un número aleatorio de esa instalación. No incluimos tu nombre, tu correo ni lo que hay en tus viajes." },
        { name: "Registros técnicos", text: "nuestros servidores registran las solicitudes, que pueden incluir tu dirección IP y el tipo de dispositivo, para que el servicio funcione y sea seguro." },
      ],
      not: "No leemos la ubicación ni los contactos de tu teléfono, y no usamos herramientas de publicidad ni un servicio de análisis externo. Puedes desactivar los informes de fallos y los recuentos de días y pantallas en la app móvil, en Ajustes. La app guarda en tu teléfono una copia de tus viajes y de los documentos que elijas, para que se abran sin conexión.",
    },
    use: {
      title: "Para qué lo usamos",
      items: [
        "Para ofrecer la app: mostrar tus viajes, compartirlos con las personas que están en ellos y sincronizar tus dispositivos.",
        "Para hacer lo que pides: leer una importación, buscar un lugar, encontrar una ruta o mostrar el tiempo.",
        "Para saber qué partes de la app ayudan y cuáles no.",
        "Para limitar las importaciones, búsquedas y rutas (contamos cuántas haces, no cuáles fueron), corregir fallos, revisar denuncias y evitar abusos.",
      ],
    },
    share: {
      title: "Quién más lo recibe",
      travelers: "Todas las personas de un viaje ven lo que hay en él, incluidos sus documentos y gastos, junto con tu nombre y tu correo. Quien recibe tu invitación también los ve, con el nombre del viaje, las fechas y el número de viajeros. Comparte un documento solo en un viaje cuyos viajeros puedan verlo.",
      intro: "También usamos estos servicios, y cada uno recibe solo lo que necesita para su función:",
      items: [
        { name: "Supabase", text: "guarda las cuentas, los viajes y los archivos. La base de datos está en Fráncfort, Alemania." },
        { name: "Vercel", text: "aloja nuestro sitio web y nuestros servidores." },
        { name: "Sentry", text: "recibe los informes de fallos de la app móvil y los conserva en la Unión Europea." },
        { name: "Google y Apple", text: "gestionan tu inicio de sesión. Google Maps o Apple Maps reciben un lugar o una ruta cuando los abres allí." },
        { name: "OpenRouter y Google", text: "inteligencia artificial que lee una importación y, si lo permites, escribe descripciones breves de los lugares de tu viaje. En una importación reciben el video, su texto, o el artículo o texto que pegaste, y el destino de tu viaje, pero no tu nombre ni tu correo. La app te pide permiso antes de tu primera importación y puedes retirarlo en Ajustes. No importes textos con datos privados. Para las descripciones reciben los nombres, tipos y direcciones de los lugares del viaje, sus destinos y lo que tus importaciones dijeron de esos lugares, y la app pide ese permiso por separado." },
        { name: "TikWM y Apify", text: "obtienen una publicación pública de TikTok o Instagram. Reciben su enlace, no quién la pidió." },
        { name: "HERE", text: "recibe las palabras de una búsqueda de lugar y los puntos de una ruta." },
        { name: "Open-Meteo", text: "recibe el nombre o la ubicación de tu destino, para la búsqueda de ciudades y el pronóstico." },
        { name: "OpenFreeMap", text: "recibe la zona del mapa que estás viendo." },
        { name: "Unsplash", text: "recibe el nombre del destino y proporciona la foto del viaje." },
        { name: "Frankfurter", text: "recibe una moneda y una fecha, para los tipos de cambio." },
      ],
      no: "Los servicios con los que tu teléfono se comunica directamente, como el mapa, el tiempo, la foto del viaje y los informes de fallos, también ven tu dirección IP. Algunos de estos servicios operan fuera de tu país. No vendemos tu información ni la damos a anunciantes. Podemos revelar información cuando la ley lo exija.",
    },
    keep: {
      title: "Cuánto tiempo lo guardamos",
      items: [
        "Tu cuenta y tus viajes: hasta que los elimines.",
        "Un viaje eliminado: 30 días en “Eliminados recientemente”; después se borra con sus archivos. Si eliminas tu cuenta, se borra de inmediato.",
        "Un archivo de video que subes para importar: se elimina una vez leído. Si la lectura falla, se queda hasta que elimines el viaje o tu cuenta.",
        "Una denuncia: hasta que se resuelva y ya no sea necesaria para evitar abusos, también después de eliminar una cuenta. Entonces no tiene relación con la cuenta, pero el contenido copiado aún puede mostrar un nombre o un correo.",
        "Los días en que abriste la app: 13 meses, o hasta que elimines tu cuenta. Los totales que no están vinculados a nadie se quedan.",
        "Un informe de fallos: hasta 90 días.",
        "Los registros técnicos y las copias de seguridad de nuestros proveedores: se borran según sus propios plazos.",
      ],
    },
    remove: {
      title: "Eliminar tu cuenta y tu información",
      text: "En la app: Ajustes y luego “Eliminar cuenta”. Ocurre de inmediato. Se borran los viajes en los que solo estás tú y todos los documentos que subiste. En los viajes compartidos, los lugares, el plan, el alojamiento y los gastos que añadiste se quedan para los demás, sin tu nombre ni tu correo. Sin la app, pídenoslo por correo.",
      link: "Cómo eliminar una cuenta, paso a paso",
    },
    protect: {
      title: "Cómo lo protegemos",
      text: "La información viaja cifrada hacia y desde nuestros servidores. Los archivos son privados, y la base de datos solo permite leerlos a las personas del viaje. Ningún sistema es completamente seguro, así que piénsalo bien antes de subir documentos como pasaportes.",
    },
    rights: {
      title: "Tus derechos",
      text: "Puedes pedirnos una copia de tu información, que la corrijamos o eliminemos, o que dejemos de usarla de alguna manera. Escribe a la dirección de arriba y responderemos en un plazo de 30 días. También puedes reclamar ante la autoridad de privacidad de donde vives.",
    },
    children: { title: "Menores", text: "La app no está pensada para menores de 13 años, y no guardamos su información a sabiendas." },
    changes: { title: "Cambios", text: "Cuando esta política cambia, actualizamos la fecha de arriba. Lo diremos en la app antes de que entre en vigor un cambio importante." },
  },
  pt: {
    title: "Política de privacidade",
    updated: "Última atualização: {date}",
    intro: "Esta política vale para o app e o site do {app}. Ela diz o que guardamos sobre você, por quê, quem mais recebe e como excluir.",
    who: {
      title: "Quem somos",
      text: "O {app} é feito por {developer}, responsável pelas suas informações.",
      contact: "Para qualquer dúvida ou pedido sobre privacidade, escreva para:",
    },
    collect: {
      title: "O que guardamos",
      items: [
        { name: "Sua conta", text: "seu nome, seu e-mail e o link da sua foto de perfil, como o Google ou a Apple os informam quando você entra. Nunca vemos sua senha. Com a Apple, você pode ocultar seu e-mail." },
        { name: "Suas viagens", text: "destinos, datas, lugares, roteiros, notas, listas, reservas de hotel e gastos com quem pagou." },
        { name: "Documentos que você envia", text: "como ingressos e confirmações de reserva." },
        { name: "O que você importa", text: "os links, vídeos e textos que você adiciona, e o texto, o resumo e os lugares encontrados neles." },
        { name: "Pessoas que você convida", text: "os e-mails que você digita, para que o convite espere pela pessoa até ela responder." },
        { name: "Denúncias e bloqueios", text: "as pessoas que você bloqueou e o que você denuncia, com uma cópia do conteúdo denunciado." },
        { name: "Configurações e uso", text: "seu idioma, seu plano, quantas importações, buscas e trajetos você fez, e quando concordou com os termos de uso." },
        { name: "Como o app é usado", text: "em que dias você o abriu, no iPhone ou no Android e em qual versão. Também contamos quantas vezes cada tela é aberta por todos em conjunto e quantas importações cada viagem teve. As contagens não incluem o que está escrito nas suas viagens." },
        { name: "Relatórios de falhas", text: "quando o app falha: o que quebrou no código, o modelo, o sistema, o idioma e o estado do celular (como a memória livre), o país de onde foi enviado e um número aleatório daquela instalação. Não incluímos seu nome, seu e-mail nem o que está nas suas viagens." },
        { name: "Registros técnicos", text: "nossos servidores registram solicitações, que podem incluir seu endereço IP e o tipo de aparelho, para manter o serviço funcionando e seguro." },
      ],
      not: "Não lemos a localização nem os contatos do seu celular e não usamos ferramentas de publicidade nem serviço externo de análise. Você pode desativar os relatórios de falhas e as contagens de dias e telas no app, em Configurações. O app mantém no celular uma cópia das suas viagens e dos documentos que você escolher, para que abram sem conexão.",
    },
    use: {
      title: "Por que usamos",
      items: [
        "Para oferecer o app: mostrar suas viagens, compartilhá-las com quem está nelas e sincronizar seus aparelhos.",
        "Para fazer o que você pede: ler uma importação, buscar um lugar, encontrar um trajeto ou mostrar a previsão do tempo.",
        "Para saber quais partes do app ajudam e quais não.",
        "Para limitar importações, buscas e trajetos (contamos quantos você faz, não quais foram), corrigir falhas, analisar denúncias e evitar abusos.",
      ],
    },
    share: {
      title: "Quem mais recebe",
      travelers: "Todos em uma viagem veem o que há nela, incluindo os documentos e gastos, junto com seu nome e seu e-mail. Quem você convida também os vê, com o nome da viagem, as datas e o número de viajantes. Compartilhe um documento só em uma viagem cujos viajantes possam vê-lo.",
      intro: "Também usamos estes serviços, e cada um recebe só o que precisa para a sua função:",
      items: [
        { name: "Supabase", text: "guarda as contas, as viagens e os arquivos. O banco de dados fica em Frankfurt, na Alemanha." },
        { name: "Vercel", text: "mantém nosso site e nossos servidores." },
        { name: "Sentry", text: "recebe os relatórios de falhas do app e os mantém na União Europeia." },
        { name: "Google e Apple", text: "fazem o seu login. O Google Maps ou o Apple Maps recebem um lugar ou trajeto quando você os abre lá." },
        { name: "OpenRouter e Google", text: "inteligência artificial que lê uma importação e, se você permitir, escreve descrições curtas dos lugares da sua viagem. Em uma importação, eles recebem o vídeo, a legenda, ou o artigo ou texto que você colou, e o destino da sua viagem, mas não seu nome nem seu e-mail. O app pede sua permissão antes da primeira importação, e você pode retirá-la em Configurações. Não importe textos com dados pessoais. Para as descrições, eles recebem os nomes, tipos e endereços dos lugares da viagem, os destinos e o que suas importações disseram sobre esses lugares, e o app pede essa permissão separadamente." },
        { name: "TikWM e Apify", text: "buscam uma publicação pública do TikTok ou do Instagram. Eles recebem o link, não quem pediu." },
        { name: "HERE", text: "recebe as palavras de uma busca de lugar e os pontos de um trajeto." },
        { name: "Open-Meteo", text: "recebe o nome ou a localização do seu destino, para a busca de cidades e a previsão do tempo." },
        { name: "OpenFreeMap", text: "recebe a área do mapa que você está vendo." },
        { name: "Unsplash", text: "recebe o nome do destino e fornece a foto da viagem." },
        { name: "Frankfurter", text: "recebe uma moeda e uma data, para as taxas de câmbio." },
      ],
      no: "Os serviços que o seu celular acessa diretamente, como o mapa, a previsão do tempo, a foto da viagem e os relatórios de falhas, também veem seu endereço IP. Alguns desses serviços funcionam fora do seu país. Não vendemos suas informações nem as repassamos a anunciantes. Podemos divulgar informações quando a lei exigir.",
    },
    keep: {
      title: "Por quanto tempo guardamos",
      items: [
        "Sua conta e suas viagens: até você excluí-las.",
        "Uma viagem excluída: 30 dias em “Excluídas recentemente”; depois é apagada com seus arquivos. Se você excluir sua conta, ela é apagada na hora.",
        "Um arquivo de vídeo enviado para importação: removido depois de lido. Se a leitura falhar, ele fica até você excluir a viagem ou a conta.",
        "Uma denúncia: até ser resolvida e não ser mais necessária para evitar abusos, mesmo depois da exclusão de uma conta. Nesse caso ela não tem vínculo com a conta, mas o conteúdo copiado ainda pode mostrar um nome ou e-mail.",
        "Os dias em que você abriu o app: 13 meses, ou até você excluir sua conta. Totais que não estão ligados a ninguém ficam.",
        "Um relatório de falha: até 90 dias.",
        "Registros técnicos e backups dos nossos fornecedores: apagados nos prazos deles.",
      ],
    },
    remove: {
      title: "Excluir sua conta e suas informações",
      text: "No app: Configurações e depois “Excluir conta”. Acontece na hora. As viagens em que só você está e todos os documentos que você enviou são apagados. Nas viagens compartilhadas, os lugares, o roteiro, a hospedagem e os gastos que você adicionou ficam para os outros, sem seu nome nem e-mail. Sem o app, peça por e-mail.",
      link: "Como excluir uma conta, passo a passo",
    },
    protect: {
      title: "Como protegemos",
      text: "As informações são criptografadas no caminho de ida e volta dos nossos servidores. Os arquivos são privados, e o banco de dados só permite a leitura por quem está na viagem. Nenhum sistema é totalmente seguro, então pense bem antes de enviar documentos como passaportes.",
    },
    rights: {
      title: "Seus direitos",
      text: "Você pode nos pedir uma cópia das suas informações, a correção ou exclusão delas, ou que paremos de usá-las de alguma forma. Escreva para o endereço acima e responderemos em até 30 dias. Você também pode reclamar à autoridade de proteção de dados de onde mora.",
    },
    children: { title: "Crianças", text: "O app não é destinado a menores de 13 anos, e não guardamos informações deles intencionalmente." },
    changes: { title: "Mudanças", text: "Quando esta política muda, atualizamos a data no alto da página. Avisaremos no app antes que uma mudança importante entre em vigor." },
  },
  it: {
    title: "Informativa sulla privacy",
    updated: "Ultimo aggiornamento: {date}",
    intro: "Questa informativa vale per l’app mobile e il sito di {app}. Spiega che cosa conserviamo su di te, perché, chi altro lo riceve e come eliminarlo.",
    who: {
      title: "Chi siamo",
      text: "{app} è realizzata da {developer}, responsabile delle tue informazioni.",
      contact: "Per qualsiasi domanda o richiesta sulla privacy, scrivi a:",
    },
    collect: {
      title: "Che cosa conserviamo",
      items: [
        { name: "Il tuo account", text: "il tuo nome, la tua email e il link alla foto del profilo, come li forniscono Google o Apple quando accedi. Non vediamo mai la tua password. Con Apple puoi nascondere la tua email." },
        { name: "I tuoi viaggi", text: "destinazioni, date, luoghi, programmi, note, liste, prenotazioni di hotel e spese con chi ha pagato." },
        { name: "I documenti che carichi", text: "come biglietti e conferme di prenotazione." },
        { name: "Ciò che importi", text: "i link, i video e i testi che aggiungi, e il testo, il riassunto e i luoghi trovati al loro interno." },
        { name: "Le persone che inviti", text: "gli indirizzi email che inserisci, così l’invito aspetta la persona finché non risponde." },
        { name: "Segnalazioni e blocchi", text: "le persone che hai bloccato e ciò che segnali, con una copia del contenuto segnalato." },
        { name: "Impostazioni e uso", text: "la tua lingua, il tuo piano, quante importazioni, ricerche e percorsi hai fatto e quando hai accettato i termini di utilizzo." },
        { name: "Come viene usata l’app", text: "in quali giorni l’hai aperta, su iPhone o Android e in quale versione. Contiamo anche quante volte ogni schermata viene aperta da tutti nel complesso e quante importazioni ha avuto ogni viaggio. I conteggi non includono ciò che è scritto nei tuoi viaggi." },
        { name: "Segnalazioni di arresti anomali", text: "quando l’app mobile si blocca: che cosa non ha funzionato nel codice, il modello, il sistema, la lingua e lo stato del telefono (come la memoria libera), il paese da cui è stata inviata e un numero casuale per quell’installazione. Non includiamo il tuo nome, la tua email né il contenuto dei tuoi viaggi." },
        { name: "Registrazioni tecniche", text: "i nostri server registrano le richieste, che possono includere il tuo indirizzo IP e il tipo di dispositivo, per mantenere il servizio funzionante e sicuro." },
      ],
      not: "Non leggiamo la posizione né i contatti del tuo telefono e non usiamo strumenti pubblicitari né servizi di analisi esterni. Puoi disattivare le segnalazioni di arresti anomali e i conteggi di giorni e schermate nell’app mobile, in Impostazioni. L’app tiene sul telefono una copia dei tuoi viaggi e dei documenti che scegli, così si aprono senza connessione.",
    },
    use: {
      title: "Perché lo usiamo",
      items: [
        "Per fornire l’app: mostrare i tuoi viaggi, condividerli con chi vi partecipa e sincronizzare i tuoi dispositivi.",
        "Per fare ciò che chiedi: leggere un’importazione, cercare un luogo, trovare un percorso o mostrare il meteo.",
        "Per capire quali parti dell’app sono utili e quali no.",
        "Per limitare importazioni, ricerche e percorsi (contiamo quanti ne fai, non quali erano), correggere errori, esaminare segnalazioni e prevenire abusi.",
      ],
    },
    share: {
      title: "Chi altro lo riceve",
      travelers: "Tutti i partecipanti a un viaggio vedono ciò che contiene, compresi documenti e spese, insieme al tuo nome e alla tua email. Li vede anche chi inviti, con il nome del viaggio, le date e il numero di viaggiatori. Condividi un documento solo in un viaggio i cui viaggiatori possono vederlo.",
      intro: "Usiamo anche questi servizi, e ognuno riceve solo ciò che serve al suo compito:",
      items: [
        { name: "Supabase", text: "conserva gli account, i viaggi e i file. Il database si trova a Francoforte, in Germania." },
        { name: "Vercel", text: "gestisce il nostro sito e i nostri server." },
        { name: "Sentry", text: "riceve le segnalazioni di arresti anomali dell’app mobile e le conserva nell’Unione Europea." },
        { name: "Google e Apple", text: "gestiscono il tuo accesso. Google Maps o Apple Maps ricevono un luogo o un percorso quando lo apri lì." },
        { name: "OpenRouter e Google", text: "intelligenza artificiale che legge un’importazione e, se lo consenti, scrive brevi descrizioni dei luoghi del tuo viaggio. Per un’importazione ricevono il video, la didascalia, oppure l’articolo o il testo che hai incollato, e la destinazione del viaggio, ma non il tuo nome né la tua email. L’app chiede il tuo permesso prima della prima importazione, e puoi revocarlo in Impostazioni. Non importare testi con dati privati. Per le descrizioni ricevono nomi, tipi e indirizzi dei luoghi del viaggio, le destinazioni e ciò che le tue importazioni dicevano di quei luoghi, e l’app chiede questo permesso a parte." },
        { name: "TikWM e Apify", text: "recuperano un post pubblico di TikTok o Instagram. Ricevono il link, non chi l’ha chiesto." },
        { name: "HERE", text: "riceve le parole di una ricerca di luoghi e i punti di un percorso." },
        { name: "Open-Meteo", text: "riceve il nome o la posizione della tua destinazione, per la ricerca delle città e le previsioni." },
        { name: "OpenFreeMap", text: "riceve l’area della mappa che stai guardando." },
        { name: "Unsplash", text: "riceve il nome della destinazione e fornisce la foto del viaggio." },
        { name: "Frankfurter", text: "riceve una valuta e una data, per i tassi di cambio." },
      ],
      no: "I servizi che il tuo telefono contatta direttamente, come la mappa, il meteo, la foto del viaggio e le segnalazioni di arresti anomali, vedono anche il tuo indirizzo IP. Alcuni di questi servizi operano fuori dal tuo paese. Non vendiamo le tue informazioni e non le diamo agli inserzionisti. Possiamo divulgare informazioni quando la legge lo richiede.",
    },
    keep: {
      title: "Per quanto tempo lo conserviamo",
      items: [
        "Il tuo account e i tuoi viaggi: finché non li elimini.",
        "Un viaggio eliminato: 30 giorni in “Eliminati di recente”, poi viene cancellato con i suoi file. Se elimini l’account, viene cancellato subito.",
        "Un file video caricato per un’importazione: rimosso dopo la lettura. Se la lettura non riesce, resta finché non elimini il viaggio o l’account.",
        "Una segnalazione: finché non è gestita e non serve più a prevenire abusi, anche dopo l’eliminazione di un account. A quel punto non è più collegata all’account, ma il contenuto copiato può ancora mostrare un nome o un’email.",
        "I giorni in cui hai aperto l’app: 13 mesi, o finché non elimini l’account. I totali non collegati a nessuno restano.",
        "Una segnalazione di arresto anomalo: fino a 90 giorni.",
        "Le registrazioni tecniche e i backup dei nostri fornitori: cancellati secondo i loro tempi.",
      ],
    },
    remove: {
      title: "Eliminare il tuo account e le tue informazioni",
      text: "Nell’app: Impostazioni, poi “Elimina account”. Avviene subito. I viaggi in cui ci sei solo tu e tutti i documenti che hai caricato vengono cancellati. Nei viaggi condivisi, i luoghi, il programma, gli alloggi e le spese che hai aggiunto restano per gli altri, senza il tuo nome né la tua email. Senza l’app, chiedicelo via email.",
      link: "Come eliminare un account, passo dopo passo",
    },
    protect: {
      title: "Come lo proteggiamo",
      text: "Le informazioni sono cifrate nel tragitto da e verso i nostri server. I file sono privati, e il database permette di leggerli solo a chi partecipa al viaggio. Nessun sistema è del tutto sicuro, quindi pensaci bene prima di caricare documenti come i passaporti.",
    },
    rights: {
      title: "I tuoi diritti",
      text: "Puoi chiederci una copia delle tue informazioni, di correggerle o eliminarle, o di smettere di usarle in un certo modo. Scrivi all’indirizzo qui sopra e risponderemo entro 30 giorni. Puoi anche presentare un reclamo all’autorità per la privacy del luogo in cui vivi.",
    },
    children: { title: "Minori", text: "L’app non è destinata ai minori di 13 anni, e non conserviamo consapevolmente le loro informazioni." },
    changes: { title: "Modifiche", text: "Quando questa informativa cambia, aggiorniamo la data in alto. Lo diremo nell’app prima che entri in vigore una modifica importante." },
  },
};
