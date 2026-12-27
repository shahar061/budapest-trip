import type { Locale } from "@/i18n/locales";

type Terms = {
  title: string;
  updated: string;
  intro: string;
  sections: { id?: string; title: string; text?: string[]; items?: string[]; contact?: boolean }[];
  privacy: string;
};

/**
 * The terms of use, in both languages. After a change that needs a new agreement, raise TERMS_DATE
 * (lib/legal.ts) and termsVersion in the mobile app (lib/src/safety/terms.dart) together: the app
 * then asks everyone again.
 */
export const TERMS: Record<Locale, Terms> = {
  en: {
    title: "Terms of use",
    updated: "Last updated: {date}",
    intro: "These terms cover the {app} mobile app and website, made by {developer}. By using {app} you agree to them. If you don't agree, please don't use it.",
    sections: [
      {
        title: "Your account",
        items: [
          "You must be at least 13 years old. If you are under 18, use {app} with a parent's or guardian's permission.",
          "Sign in with your own Google or Apple account, and don't pretend to be someone else.",
          "You can delete your account at any time, in Settings.",
        ],
      },
      {
        id: "rules",
        title: "What isn't allowed",
        text: ["This applies to everything you add or send: trip names, places, notes, documents, expenses, imports and invitations."],
        items: [
          "Harassment, threats, bullying, or sharing someone's private details without their consent.",
          "Hate or violence against people because of who they are.",
          "Sexual content, and anything that sexualizes or harms children.",
          "Content that promotes violence, terrorism, self-harm or anything illegal.",
          "Spam, scams, malicious links, and invitations to people you don't know.",
          "Content you have no right to use or share, such as a copy of someone else's work.",
          "Breaking into {app}, overloading it, getting around its limits, or collecting other people's information from it.",
        ],
      },
      {
        title: "Invitations and shared trips",
        items: [
          "You join a trip only if you accept its invitation, and you can leave it at any time. Whoever organizes a trip hands it over or deletes it instead.",
          "Everyone on a trip can see and change what is in it, and sees your name and email address.",
          "The trip's organizer can remove travelers.",
        ],
      },
      {
        id: "report",
        title: "Reporting and blocking",
        text: [
          "You can report a person, an invitation or something another traveler added, right where you see it in the app. You can also block a person, which stops invitations between you. Without the app, report by email.",
          "We review reports as soon as we can. We may remove content that breaks these terms, and suspend or close the account of whoever added it. If you think we got it wrong, write to us and we will look again.",
        ],
        contact: true,
      },
      {
        title: "Your content",
        text: [
          "What you add stays yours. You let us store it, process it and show it to the people on your trips, only as needed to run {app}. If you delete your account, some of it stays on shared trips, as the privacy policy explains.",
          "Import only links, videos and text you may use. Imports and maps come from other services, which have terms of their own.",
        ],
      },
      {
        title: "Check before you travel",
        text: ["Places, opening hours, routes, weather, exchange rates and what artificial intelligence finds in an import can be wrong or out of date. Check anything important, such as flights, bookings and entry rules, with the official source."],
      },
      {
        title: "Changes and availability",
        text: [
          "{app} is offered as it is. We work to keep it running and your trips safe, but can't promise that it will always be available or free of mistakes. Keep your own copy of important documents.",
          "We may change, limit or stop parts of {app}. If we close it, we will say so in advance when we can, so you have time to save your information.",
        ],
      },
      {
        title: "Responsibility",
        text: ["As far as the law allows, we aren't responsible for indirect loss, or for loss caused by relying on wrong information, by other travelers or by other services. Nothing here limits rights the law gives you as a consumer, or responsibility that can't be limited by law."],
      },
      {
        title: "If these terms change",
        text: ["We will update the date at the top, and ask for your agreement again in the app before a change that matters takes effect."],
      },
      { title: "Contact", text: ["For any question about these terms, write to:"], contact: true },
    ],
    privacy: "Privacy policy",
  },
  he: {
    title: "תנאי שימוש",
    updated: "עודכן לאחרונה: {date}",
    intro: "התנאים האלה חלים על האפליקציה ועל האתר של {app}. האחריות עליהם היא של {developer}. השימוש ב־{app} הוא הסכמה לתנאים. אם הם לא מקובלים עליך, אין להשתמש ב־{app}.",
    sections: [
      {
        title: "החשבון שלך",
        items: [
          "השימוש הוא מגיל 13 ומעלה. מתחת לגיל 18 צריך אישור של הורה או אפוטרופוס.",
          "נכנסים עם חשבון Google או Apple אישי, ולא מתחזים לאדם אחר.",
          "אפשר למחוק את החשבון בכל רגע, בהגדרות.",
        ],
      },
      {
        id: "rules",
        title: "מה אסור",
        text: ["הכללים חלים על כל מה שמוסיפים או שולחים: שמות של טיולים, מקומות, הערות, מסמכים, הוצאות, ייבואים והזמנות."],
        items: [
          "הטרדה, איומים, בריונות, או שיתוף פרטים אישיים של אדם בלי הסכמתו.",
          "שנאה או אלימות כלפי אנשים בגלל מי שהם.",
          "תוכן מיני, וכל תוכן שפוגע בילדים או מציג אותם באופן מיני.",
          "תוכן שמעודד אלימות, טרור, פגיעה עצמית או כל דבר לא חוקי.",
          "ספאם, הונאות, קישורים זדוניים, והזמנות לאנשים שלא מכירים.",
          "תוכן שאין לך זכות להשתמש בו או לשתף אותו, למשל העתק של יצירה של מישהו אחר.",
          "פריצה ל־{app}, העמסה עליה, עקיפת המגבלות שלה, או איסוף מידע על אנשים אחרים מתוכה.",
        ],
      },
      {
        title: "הזמנות וטיולים משותפים",
        items: [
          "מצטרפים לטיול רק אחרי אישור ההזמנה, ואפשר לעזוב אותו בכל רגע. מי שמנהל טיול מעביר את הניהול או מוחק את הטיול במקום לעזוב.",
          "כל מי שבטיול יכול לראות ולשנות את מה שיש בו, ורואה את השם וכתובת המייל שלך.",
          "מי שמנהל את הטיול יכול להסיר ממנו נוסעים.",
        ],
      },
      {
        id: "report",
        title: "דיווח וחסימה",
        text: [
          "אפשר לדווח על אדם, על הזמנה או על משהו שנוסע אחר הוסיף, ישר מהמקום שבו רואים אותו באפליקציה. אפשר גם לחסום אדם, וכך נעצרות ההזמנות ביניכם. בלי האפליקציה אפשר לדווח במייל.",
          "אנחנו בודקים דיווחים בהקדם האפשרי. ייתכן שנסיר תוכן שמפר את התנאים, ונשעה או נסגור את החשבון של מי שהוסיף אותו. אם נראה לך שטעינו, אפשר לכתוב לנו ונבדוק שוב.",
        ],
        contact: true,
      },
      {
        title: "התוכן שלך",
        text: [
          "מה שהוספת נשאר שלך. ניתנת לנו רשות לשמור אותו, לעבד אותו ולהציג אותו למשתתפי הטיולים שלך, רק במידה שנחוצה להפעלת {app}. אחרי מחיקת החשבון חלק מהתוכן נשאר בטיולים משותפים, כמו שמוסבר במדיניות הפרטיות.",
          "יש לייבא רק קישורים, סרטונים וטקסטים שמותר לך להשתמש בהם. הייבואים והמפות מגיעים משירותים אחרים, שיש להם תנאים משלהם.",
        ],
      },
      {
        title: "לבדוק לפני שנוסעים",
        text: ["מקומות, שעות פתיחה, מסלולים, מזג אוויר, שערי מטבע ומה שבינה מלאכותית מוצאת בייבוא עלולים להיות שגויים או לא מעודכנים. כל דבר חשוב, כמו טיסות, הזמנות וכללי כניסה למדינה, כדאי לבדוק במקור הרשמי."],
      },
      {
        title: "שינויים וזמינות",
        text: [
          "{app} ניתנת לשימוש כמו שהיא. אנחנו פועלים כדי שתעבוד ושהטיולים יישמרו, אבל לא יכולים להבטיח שתהיה זמינה תמיד או בלי טעויות. כדאי לשמור עותק נוסף של מסמכים חשובים.",
          "ייתכן שנשנה, נגביל או נפסיק חלקים מ־{app}. אם נסגור אותה, נודיע מראש ככל שנוכל, כדי שיהיה זמן לשמור את המידע.",
        ],
      },
      {
        title: "אחריות",
        text: ["ככל שהחוק מאפשר, אין לנו אחריות לנזק עקיף, או לנזק שנגרם מהסתמכות על מידע שגוי, מנוסעים אחרים או משירותים אחרים. שום דבר כאן לא מגביל זכויות שהחוק נותן לך כצרכן, או אחריות שאסור להגביל לפי החוק."],
      },
      {
        title: "אם התנאים משתנים",
        text: ["נעדכן את התאריך שלמעלה, ונבקש שוב הסכמה באפליקציה לפני ששינוי משמעותי נכנס לתוקף."],
      },
      { title: "יצירת קשר", text: ["לכל שאלה על התנאים אפשר לכתוב אל:"], contact: true },
    ],
    privacy: "מדיניות הפרטיות",
  },
};
