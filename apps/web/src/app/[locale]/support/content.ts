import type { Locale } from "@/i18n/locales";

type Question = { q: string; a: string; link?: { href: "/delete-account" | "/privacy"; text: string } };

type Support = {
  title: string;
  description: string;
  write: { title: string; text: string; button: string };
  groups: { title: string; questions: Question[] }[];
};

/**
 * The support page, in both languages. The import numbers repeat the limits in the database
 * (supabase/migrations, "How access works" in README.md); change them together.
 */
export const SUPPORT: Record<Locale, Support> = {
  en: {
    title: "How can we help?",
    description: "Answers to common questions about {app}, and how to reach us.",
    write: { title: "Write to us", text: "Tell us which phone you have and what happened. A screenshot helps.", button: "Email support" },
    groups: [
      {
        title: "Importing places",
        questions: [
          { q: "Which links can I import?", a: "Public TikTok videos, Instagram reels, and articles with travel tips. No link? Paste the text, or upload a video file." },
          { q: "How many imports do I get?", a: "Five for each trip, and ten per person in 12 months. They are free." },
          { q: "A place is missing or in the wrong spot", a: "Open the place and fix its location, or add it yourself by searching for its name." },
        ],
      },
      {
        title: "Your group",
        questions: [
          { q: "Someone didn't get my invitation", a: "The invitation waits inside {app}, not in their inbox. They need to sign in with the same email address you typed." },
          { q: "How do I report or block someone?", a: "In the app, tap the person's name, then Report or Block. You can also report a place or anything else they added. We don't tell them." },
        ],
      },
      {
        title: "Your account",
        questions: [
          { q: "How do I delete my account?", a: "In the app, open Settings and choose Delete account. You can also do it without the app.", link: { href: "/delete-account", text: "See the steps" } },
          { q: "What do you keep about me?", a: "The privacy policy lists everything we keep, why, and who else receives it.", link: { href: "/privacy", text: "Read the privacy policy" } },
        ],
      },
    ],
  },
  he: {
    title: "איך אפשר לעזור?",
    description: "תשובות לשאלות נפוצות על {app}, ודרך לפנות אלינו.",
    write: { title: "כתבו לנו", text: "ספרו לנו איזה טלפון יש לכם ומה קרה. צילום מסך עוזר.", button: "מייל לתמיכה" },
    groups: [
      {
        title: "ייבוא מקומות",
        questions: [
          { q: "אילו קישורים אפשר לייבא?", a: "סרטונים ציבוריים מטיקטוק, רילס מאינסטגרם, וכתבות עם המלצות. אין קישור? אפשר להדביק את הטקסט או להעלות קובץ סרטון." },
          { q: "כמה ייבואים מקבלים?", a: "חמישה לכל טיול, ועשרה לאדם ב־12 חודשים. הם בחינם." },
          { q: "מקום חסר או מופיע במיקום לא נכון", a: "פותחים את המקום ומתקנים את המיקום, או מוסיפים אותו לבד בחיפוש לפי שם." },
        ],
      },
      {
        title: "הקבוצה",
        questions: [
          { q: "מישהו לא קיבל את ההזמנה שלי", a: "ההזמנה מחכה בתוך {app} ולא בתיבת המייל. צריך להיכנס עם אותה כתובת מייל שהקלדת." },
          { q: "איך מדווחים על מישהו או חוסמים אותו?", a: "באפליקציה לוחצים על שם האדם, ואז על דיווח או חסימה. אפשר לדווח גם על מקום או על כל דבר אחר שהוא הוסיף. אנחנו לא מודיעים לו על כך." },
        ],
      },
      {
        title: "החשבון",
        questions: [
          { q: "איך מוחקים את החשבון?", a: "באפליקציה פותחים את ההגדרות ובוחרים מחיקת החשבון. אפשר גם בלי האפליקציה.", link: { href: "/delete-account", text: "לשלבים" } },
          { q: "איזה מידע נשמר עליי?", a: "במדיניות הפרטיות כתוב מה נשמר, למה ומי עוד מקבל אותו.", link: { href: "/privacy", text: "למדיניות הפרטיות" } },
        ],
      },
    ],
  },
};
