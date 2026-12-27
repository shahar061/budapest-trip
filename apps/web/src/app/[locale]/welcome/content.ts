import type { Locale } from "@/i18n/locales";

type Block = { title: string; text: string };

export type HomeText = {
  title: string;
  intro: string;
  soon: string;
  iphone: string;
  android: string;
  places: Block;
  days: Block;
  group: Block;
  /** Google's sign-in review wants the home page to say what the account details are for. */
  signIn: Block & { policy: string };
  offline: Block;
  /** The example trip in the pictures of the app. */
  preview: {
    day: string; weekdays: [string, string, string, string]; next: string; nextIn: string; nextTime: string;
    bath: string; sight: string; bar: string; market: string; baths: string; bars: string; markets: string;
    link: string; found: string; leg1: string; leg2: string;
    coffee: string; tickets: string; dinner: string; payers: [string, string]; train: string; saved: string;
  };
};

/** The public home page, in both languages. */
export const HOME: Record<Locale, HomeText> = {
  en: {
    title: "Turn travel videos into plans",
    intro: "Paste a link to a travel video or an article. {app} finds the places in it, and your group plans the days together.",
    soon: "Coming to iPhone and Android in early 2027.",
    iphone: "Get it for iPhone",
    android: "Get it for Android",
    places: {
      title: "The places are already in your saved videos",
      text: "Paste a link and {app} lists the places it finds, with what kind of place each one is and where it is on the map. You choose which to keep.",
    },
    days: {
      title: "Days that work on the map",
      text: "Put places into days and see how long it takes to get from one to the next, on foot, by public transport or by car.",
    },
    group: {
      title: "One trip, everyone in it",
      text: "Invite your group by email. Everyone adds places and moves the plan around, and shared expenses add up in one currency, so you know who owes whom.",
    },
    signIn: {
      title: "What we ask for when you sign in",
      text: "When you sign in with Google or Apple, {app} gets your name and email address, and your profile photo from Google. We use them to open your account, to show your travel companions who added what, and to match invitations to you. We never get your password, and we don't sell your information.",
      policy: "Read the privacy policy",
    },
    offline: {
      title: "Tickets open without a connection",
      text: "Keep tickets and bookings with the trip. The ones you save to your phone open on the metro, on the plane and abroad.",
    },
    preview: {
      day: "Day 2 in Budapest", weekdays: ["Sat", "Sun", "Mon", "Tue"], next: "Up next", nextIn: "In 40 min", nextTime: "13:30, 2 hours",
      bath: "Széchenyi Baths", sight: "Fisherman's Bastion", bar: "Szimpla Kert", market: "Great Market Hall",
      baths: "Baths", bars: "Bars", markets: "Markets",
      link: "Your link", found: "3 places found", leg1: "26 min by public transport", leg2: "21 min by public transport",
      coffee: "Coffee and cake", tickets: "Bath tickets", dinner: "Dinner", payers: ["N", "D"], train: "Train to Vienna", saved: "Saved on this phone",
    },
  },
  he: {
    title: "הופכים סרטוני טיולים לתוכנית",
    intro: "מדביקים קישור לסרטון או לכתבה על היעד. {app} מוצאת את המקומות שבהם, ומתכננים את הימים ביחד.",
    soon: "בקרוב לאייפון ולאנדרואיד, בתחילת 2027.",
    iphone: "להורדה לאייפון",
    android: "להורדה לאנדרואיד",
    places: {
      title: "המקומות כבר נמצאים בסרטונים ששמרת",
      text: "מדביקים קישור, ו־{app} מציגה את המקומות שנמצאו, איזה סוג מקום כל אחד ואיפה הוא במפה. נשאר רק לבחור מה לשמור.",
    },
    days: {
      title: "ימים שמסתדרים גם במפה",
      text: "משבצים מקומות בימים ורואים כמה זמן לוקח להגיע מאחד לשני, ברגל, בתחבורה ציבורית או ברכב.",
    },
    group: {
      title: "טיול אחד, וכולם בפנים",
      text: "מזמינים את הקבוצה במייל. כולם מוסיפים מקומות ומשנים את התוכנית, וההוצאות המשותפות מסתכמות במטבע אחד, כך שברור מי חייב למי.",
    },
    signIn: {
      title: "מה אנחנו מבקשים בכניסה",
      text: "בכניסה עם Google או Apple האפליקציה מקבלת את השם וכתובת המייל שלך, ומ־Google גם את תמונת הפרופיל. הם משמשים לפתיחת החשבון, להצגה של מי הוסיף מה לטיול, ולהתאמה של הזמנות אליך. הסיסמה אף פעם לא מגיעה אלינו, ואנחנו לא מוכרים את המידע.",
      policy: "למדיניות הפרטיות",
    },
    offline: {
      title: "הכרטיסים נפתחים גם בלי קליטה",
      text: "שומרים את הכרטיסים וההזמנות עם הטיול. מה ששמרתם בטלפון נפתח גם ברכבת, במטוס ובחו״ל.",
    },
    preview: {
      day: "יום 2 בבודפשט", weekdays: ["שבת", "ראשון", "שני", "שלישי"], next: "הבא בתור", nextIn: "בעוד 40 דק׳", nextTime: "13:30, שעתיים",
      bath: "מרחצאות סצ׳ני", sight: "מצודת הדייגים", bar: "סימפלה קרט", market: "השוק הגדול",
      baths: "מרחצאות", bars: "ברים", markets: "שווקים",
      link: "הקישור שלך", found: "נמצאו 3 מקומות", leg1: "26 דקות בתחבורה ציבורית", leg2: "21 דקות בתחבורה ציבורית",
      coffee: "קפה ועוגה", tickets: "כרטיסים למרחצאות", dinner: "ארוחת ערב", payers: ["נ", "ד"], train: "רכבת לווינה", saved: "שמור בטלפון הזה",
    },
  },
};
