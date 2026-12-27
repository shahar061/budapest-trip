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

/** The public home page, in every language of the website. */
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
  de: {
    title: "Aus Reisevideos wird dein Plan",
    intro: "Füge einen Link zu einem Reisevideo oder Artikel ein. {app} findet die Orte darin, und ihr plant die Tage gemeinsam.",
    soon: "Anfang 2027 für iPhone und Android.",
    iphone: "Für iPhone laden",
    android: "Für Android laden",
    places: {
      title: "Die Orte stecken schon in deinen gespeicherten Videos",
      text: "Füge einen Link ein, und {app} zeigt dir die gefundenen Orte: was für ein Ort es ist und wo er auf der Karte liegt. Du entscheidest, welche du behältst.",
    },
    days: {
      title: "Tage, die auch auf der Karte aufgehen",
      text: "Verteile Orte auf Tage und sieh, wie lange der Weg vom einen zum nächsten dauert, zu Fuß, mit Bus und Bahn oder mit dem Auto.",
    },
    group: {
      title: "Eine Reise, alle dabei",
      text: "Lade deine Gruppe per E-Mail ein. Alle fügen Orte hinzu und ändern den Plan, und gemeinsame Ausgaben werden in einer Währung zusammengerechnet. So ist klar, wer wem etwas schuldet.",
    },
    signIn: {
      title: "Wonach wir bei der Anmeldung fragen",
      text: "Wenn du dich mit Google oder Apple anmeldest, bekommt {app} deinen Namen und deine E-Mail-Adresse, von Google auch dein Profilbild. Damit legen wir dein Konto an, zeigen deinen Mitreisenden, wer was hinzugefügt hat, und ordnen dir Einladungen zu. Dein Passwort bekommen wir nie, und wir verkaufen deine Daten nicht.",
      policy: "Zur Datenschutzerklärung",
    },
    offline: {
      title: "Tickets öffnen sich auch ohne Empfang",
      text: "Bewahre Tickets und Buchungen bei der Reise auf. Was du auf dem Handy speicherst, öffnet sich auch in der U-Bahn, im Flugzeug und im Ausland.",
    },
    preview: {
      day: "Tag 2 in Budapest", weekdays: ["Sa", "So", "Mo", "Di"], next: "Als Nächstes", nextIn: "In 40 Min.", nextTime: "13:30, 2 Stunden",
      bath: "Széchenyi-Bad", sight: "Fischerbastei", bar: "Szimpla Kert", market: "Große Markthalle",
      baths: "Thermen", bars: "Bars", markets: "Märkte",
      link: "Dein Link", found: "3 Orte gefunden", leg1: "26 Min. mit Bus und Bahn", leg2: "21 Min. mit Bus und Bahn",
      coffee: "Kaffee und Kuchen", tickets: "Tickets für das Bad", dinner: "Abendessen", payers: ["N", "D"], train: "Zug nach Wien", saved: "Auf diesem Handy gespeichert",
    },
  },
  es: {
    title: "Convierte videos de viajes en planes",
    intro: "Pega un enlace a un video de viajes o a un artículo. {app} encuentra los lugares que aparecen, y tu grupo planifica los días en conjunto.",
    soon: "Llega a iPhone y Android a principios de 2027.",
    iphone: "Descargar para iPhone",
    android: "Descargar para Android",
    places: {
      title: "Los lugares ya están en tus videos guardados",
      text: "Pega un enlace y {app} te muestra los lugares que encuentra, qué tipo de lugar es cada uno y dónde está en el mapa. Tú eliges cuáles guardar.",
    },
    days: {
      title: "Días que funcionan en el mapa",
      text: "Reparte los lugares por días y mira cuánto se tarda en ir de uno al siguiente, a pie, en transporte público o en auto.",
    },
    group: {
      title: "Un viaje con todo el grupo dentro",
      text: "Invita a tu grupo por correo. Todos añaden lugares y ajustan el plan, y los gastos compartidos se suman en una sola moneda, así queda claro quién debe a quién.",
    },
    signIn: {
      title: "Qué pedimos al iniciar sesión",
      text: "Cuando inicias sesión con Google o Apple, {app} recibe tu nombre y tu correo, y también tu foto de perfil si usas Google. Los usamos para abrir tu cuenta, mostrar a tus compañeros de viaje quién añadió qué y hacerte llegar tus invitaciones. Nunca recibimos tu contraseña y no vendemos tu información.",
      policy: "Leer la política de privacidad",
    },
    offline: {
      title: "Las entradas se abren sin conexión",
      text: "Guarda entradas y reservas junto con el viaje. Las que guardas en el teléfono se abren en el metro, en el avión y en el extranjero.",
    },
    preview: {
      day: "Día 2 en Budapest", weekdays: ["Sáb", "Dom", "Lun", "Mar"], next: "A continuación", nextIn: "En 40 min", nextTime: "13:30, 2 horas",
      bath: "Baños Széchenyi", sight: "Bastión de los Pescadores", bar: "Szimpla Kert", market: "Gran Mercado Central",
      baths: "Termas", bars: "Bares", markets: "Mercados",
      link: "Tu enlace", found: "3 lugares encontrados", leg1: "26 min en transporte público", leg2: "21 min en transporte público",
      coffee: "Café y pastel", tickets: "Entradas a los baños", dinner: "Cena", payers: ["N", "D"], train: "Tren a Viena", saved: "Guardado en este teléfono",
    },
  },
  pt: {
    title: "Transforme vídeos de viagem em roteiros",
    intro: "Cole o link de um vídeo de viagem ou de um artigo. O {app} encontra os lugares citados, e o seu grupo planeja os dias em conjunto.",
    soon: "Chega ao iPhone e ao Android no início de 2027.",
    iphone: "Baixar para iPhone",
    android: "Baixar para Android",
    places: {
      title: "Os lugares já estão nos vídeos que você salvou",
      text: "Cole um link e o {app} lista os lugares que encontra, que tipo de lugar é cada um e onde fica no mapa. Você escolhe quais guardar.",
    },
    days: {
      title: "Dias que funcionam no mapa",
      text: "Distribua os lugares pelos dias e veja quanto tempo leva de um até o outro, a pé, de transporte público ou de carro.",
    },
    group: {
      title: "Uma viagem com todo mundo dentro",
      text: "Convide seu grupo por e-mail. Todos adicionam lugares e ajustam o roteiro, e os gastos compartilhados são somados em uma só moeda, para ficar claro quem deve a quem.",
    },
    signIn: {
      title: "O que pedimos quando você entra",
      text: "Quando você entra com o Google ou a Apple, o {app} recebe seu nome e seu e-mail, e também sua foto de perfil, no caso do Google. Usamos esses dados para abrir sua conta, mostrar a quem viaja com você quem adicionou o quê e fazer os convites chegarem até você. Nunca recebemos sua senha e não vendemos suas informações.",
      policy: "Ler a política de privacidade",
    },
    offline: {
      title: "Os ingressos abrem sem conexão",
      text: "Guarde ingressos e reservas junto com a viagem. Os que você salva no celular abrem no metrô, no avião e no exterior.",
    },
    preview: {
      day: "Dia 2 em Budapeste", weekdays: ["Sáb", "Dom", "Seg", "Ter"], next: "A seguir", nextIn: "Em 40 min", nextTime: "13:30, 2 horas",
      bath: "Termas Széchenyi", sight: "Bastião dos Pescadores", bar: "Szimpla Kert", market: "Mercado Central",
      baths: "Termas", bars: "Bares", markets: "Mercados",
      link: "Seu link", found: "3 lugares encontrados", leg1: "26 min de transporte público", leg2: "21 min de transporte público",
      coffee: "Café e bolo", tickets: "Ingressos para as termas", dinner: "Jantar", payers: ["N", "D"], train: "Trem para Viena", saved: "Salvo neste celular",
    },
  },
  it: {
    title: "Trasforma i video di viaggio in programmi",
    intro: "Incolla il link a un video di viaggio o a un articolo. {app} trova i luoghi che contiene, e il tuo gruppo pianifica le giornate insieme.",
    soon: "In arrivo su iPhone e Android all’inizio del 2027.",
    iphone: "Scarica per iPhone",
    android: "Scarica per Android",
    places: {
      title: "I luoghi sono già nei video che hai salvato",
      text: "Incolla un link e {app} elenca i luoghi che trova, di che tipo sono e dove si trovano sulla mappa. Scegli tu quali tenere.",
    },
    days: {
      title: "Giornate che funzionano sulla mappa",
      text: "Distribuisci i luoghi nelle giornate e guarda quanto ci vuole per andare dall’uno all’altro, a piedi, con i mezzi pubblici o in auto.",
    },
    group: {
      title: "Un viaggio con dentro tutto il gruppo",
      text: "Invita il tuo gruppo via email. Tutti aggiungono luoghi e modificano il programma, e le spese condivise si sommano in un’unica valuta, così è chiaro chi deve a chi.",
    },
    signIn: {
      title: "Che cosa chiediamo quando accedi",
      text: "Quando accedi con Google o Apple, {app} riceve il tuo nome e la tua email, e da Google anche la foto del profilo. Li usiamo per aprire il tuo account, mostrare a chi viaggia con te chi ha aggiunto che cosa e farti arrivare gli inviti. Non riceviamo mai la tua password e non vendiamo le tue informazioni.",
      policy: "Leggi l’informativa sulla privacy",
    },
    offline: {
      title: "I biglietti si aprono anche senza connessione",
      text: "Tieni biglietti e prenotazioni insieme al viaggio. Quelli che salvi sul telefono si aprono in metropolitana, in aereo e all’estero.",
    },
    preview: {
      day: "Giorno 2 a Budapest", weekdays: ["Sab", "Dom", "Lun", "Mar"], next: "Prossima tappa", nextIn: "Tra 40 min", nextTime: "13:30, 2 ore",
      bath: "Terme Széchenyi", sight: "Bastione dei Pescatori", bar: "Szimpla Kert", market: "Mercato Centrale",
      baths: "Terme", bars: "Bar", markets: "Mercati",
      link: "Il tuo link", found: "3 luoghi trovati", leg1: "26 min con i mezzi pubblici", leg2: "21 min con i mezzi pubblici",
      coffee: "Caffè e torta", tickets: "Biglietti per le terme", dinner: "Cena", payers: ["N", "D"], train: "Treno per Vienna", saved: "Salvato su questo telefono",
    },
  },
};
