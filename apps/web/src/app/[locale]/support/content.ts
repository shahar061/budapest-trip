import type { Locale } from "@/i18n/locales";

type Question = { q: string; a: string; link?: { href: "/delete-account" | "/privacy"; text: string } };

type Support = {
  title: string;
  description: string;
  write: { title: string; text: string; button: string };
  groups: { title: string; questions: Question[] }[];
};

/**
 * The support page, in every language of the website. The import numbers repeat the limits in the database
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
  de: {
    title: "Wie können wir helfen?",
    description: "Antworten auf häufige Fragen zu {app} und wie du uns erreichst.",
    write: { title: "Schreib uns", text: "Sag uns, welches Handy du hast und was passiert ist. Ein Screenshot hilft.", button: "E-Mail an uns" },
    groups: [
      {
        title: "Orte importieren",
        questions: [
          { q: "Welche Links kann ich importieren?", a: "Öffentliche TikTok-Videos, Instagram-Reels und Artikel mit Reisetipps. Kein Link? Füge den Text ein oder lade eine Videodatei hoch." },
          { q: "Wie viele Importe bekomme ich?", a: "Fünf für jede Reise und zehn pro Person in 12 Monaten. Sie sind kostenlos." },
          { q: "Ein Ort fehlt oder liegt an der falschen Stelle", a: "Öffne den Ort und korrigiere den Standort, oder füge ihn selbst hinzu, indem du nach dem Namen suchst." },
        ],
      },
      {
        title: "Deine Gruppe",
        questions: [
          { q: "Jemand hat meine Einladung nicht bekommen", a: "Die Einladung wartet in {app}, nicht im E-Mail-Postfach. Die Person muss sich mit genau der E-Mail-Adresse anmelden, die du eingegeben hast." },
          { q: "Wie melde oder blockiere ich jemanden?", a: "Tippe in der App auf den Namen der Person und dann auf „Melden“ oder „Blockieren“. Du kannst auch einen Ort oder etwas anderes melden, das sie hinzugefügt hat. Wir sagen ihr nichts davon." },
        ],
      },
      {
        title: "Dein Konto",
        questions: [
          { q: "Wie lösche ich mein Konto?", a: "Öffne in der App die Einstellungen und wähle „Konto löschen“. Es geht auch ohne die App.", link: { href: "/delete-account", text: "Zu den Schritten" } },
          { q: "Was speichert ihr über mich?", a: "In der Datenschutzerklärung steht alles, was wir speichern, warum, und wer es sonst noch bekommt.", link: { href: "/privacy", text: "Zur Datenschutzerklärung" } },
        ],
      },
    ],
  },
  es: {
    title: "¿Cómo podemos ayudarte?",
    description: "Respuestas a preguntas frecuentes sobre {app} y cómo contactarnos.",
    write: { title: "Escríbenos", text: "Cuéntanos qué teléfono tienes y qué pasó. Una captura de pantalla ayuda.", button: "Enviar un correo" },
    groups: [
      {
        title: "Importar lugares",
        questions: [
          { q: "¿Qué enlaces puedo importar?", a: "Videos públicos de TikTok, reels de Instagram y artículos con consejos de viaje. ¿No tienes un enlace? Pega el texto o sube un archivo de video." },
          { q: "¿Cuántas importaciones tengo?", a: "Cinco por viaje y diez por persona cada 12 meses. Son gratis." },
          { q: "Falta un lugar o está mal ubicado", a: "Abre el lugar y corrige su ubicación, o añádelo tú buscándolo por su nombre." },
        ],
      },
      {
        title: "Tu grupo",
        questions: [
          { q: "Alguien no recibió mi invitación", a: "La invitación espera dentro de {app}, no en su correo. Tiene que iniciar sesión con el mismo correo que escribiste." },
          { q: "¿Cómo denuncio o bloqueo a alguien?", a: "En la app, toca el nombre de la persona y luego “Denunciar” o “Bloquear”. También puedes denunciar un lugar o cualquier otra cosa que haya añadido. No le avisamos." },
        ],
      },
      {
        title: "Tu cuenta",
        questions: [
          { q: "¿Cómo elimino mi cuenta?", a: "En la app, abre Ajustes y elige “Eliminar cuenta”. También puedes hacerlo sin la app.", link: { href: "/delete-account", text: "Ver los pasos" } },
          { q: "¿Qué guardan sobre mí?", a: "La política de privacidad detalla todo lo que guardamos, por qué y quién más lo recibe.", link: { href: "/privacy", text: "Leer la política de privacidad" } },
        ],
      },
    ],
  },
  pt: {
    title: "Como podemos ajudar?",
    description: "Respostas a perguntas comuns sobre o {app} e como falar com a gente.",
    write: { title: "Escreva para nós", text: "Conte qual é o seu celular e o que aconteceu. Uma captura de tela ajuda.", button: "Enviar um e-mail" },
    groups: [
      {
        title: "Importar lugares",
        questions: [
          { q: "Quais links posso importar?", a: "Vídeos públicos do TikTok, reels do Instagram e artigos com dicas de viagem. Não tem link? Cole o texto ou envie um arquivo de vídeo." },
          { q: "Quantas importações eu tenho?", a: "Cinco por viagem e dez por pessoa em 12 meses. São grátis." },
          { q: "Um lugar está faltando ou no local errado", a: "Abra o lugar e corrija a localização, ou adicione você mesmo buscando pelo nome." },
        ],
      },
      {
        title: "Seu grupo",
        questions: [
          { q: "Alguém não recebeu meu convite", a: "O convite espera dentro do {app}, não na caixa de e-mail. A pessoa precisa entrar com o mesmo e-mail que você digitou." },
          { q: "Como denuncio ou bloqueio alguém?", a: "No app, toque no nome da pessoa e depois em “Denunciar” ou “Bloquear”. Você também pode denunciar um lugar ou qualquer outra coisa que ela tenha adicionado. Nós não a avisamos." },
        ],
      },
      {
        title: "Sua conta",
        questions: [
          { q: "Como excluo minha conta?", a: "No app, abra Configurações e escolha “Excluir conta”. Também dá para fazer isso sem o app.", link: { href: "/delete-account", text: "Ver os passos" } },
          { q: "O que vocês guardam sobre mim?", a: "A política de privacidade lista tudo o que guardamos, por quê e quem mais recebe.", link: { href: "/privacy", text: "Ler a política de privacidade" } },
        ],
      },
    ],
  },
  it: {
    title: "Come possiamo aiutarti?",
    description: "Risposte alle domande più comuni su {app} e come contattarci.",
    write: { title: "Scrivici", text: "Dicci che telefono hai e che cosa è successo. Uno screenshot aiuta.", button: "Invia un’email" },
    groups: [
      {
        title: "Importare luoghi",
        questions: [
          { q: "Quali link posso importare?", a: "Video pubblici di TikTok, reel di Instagram e articoli con consigli di viaggio. Non hai un link? Incolla il testo o carica un file video." },
          { q: "Quante importazioni ho?", a: "Cinque per ogni viaggio e dieci a persona in 12 mesi. Sono gratuite." },
          { q: "Un luogo manca o è nel punto sbagliato", a: "Apri il luogo e correggi la posizione, oppure aggiungilo tu cercandolo per nome." },
        ],
      },
      {
        title: "Il tuo gruppo",
        questions: [
          { q: "Qualcuno non ha ricevuto il mio invito", a: "L’invito aspetta dentro {app}, non nella casella di posta. La persona deve accedere con lo stesso indirizzo email che hai scritto." },
          { q: "Come segnalo o blocco qualcuno?", a: "Nell’app, tocca il nome della persona e poi “Segnala” o “Blocca”. Puoi segnalare anche un luogo o qualsiasi altra cosa abbia aggiunto. Non la avvisiamo." },
        ],
      },
      {
        title: "Il tuo account",
        questions: [
          { q: "Come elimino il mio account?", a: "Nell’app, apri Impostazioni e scegli “Elimina account”. Puoi farlo anche senza l’app.", link: { href: "/delete-account", text: "Vedi i passaggi" } },
          { q: "Che cosa conservate su di me?", a: "L’informativa sulla privacy elenca tutto ciò che conserviamo, perché e chi altro lo riceve.", link: { href: "/privacy", text: "Leggi l’informativa sulla privacy" } },
        ],
      },
    ],
  },
};
