import type { Locale } from "@/i18n/locales";

type Terms = {
  title: string;
  updated: string;
  intro: string;
  sections: { id?: string; title: string; text?: string[]; items?: string[]; contact?: boolean }[];
  privacy: string;
};

/**
 * The terms of use, in every language of the website. After a change that needs a new agreement, raise TERMS_DATE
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
  de: {
    title: "Nutzungsbedingungen",
    updated: "Zuletzt aktualisiert: {date}",
    intro: "Diese Bedingungen gelten für die mobile App und die Website von {app}, gemacht von {developer}. Mit der Nutzung von {app} stimmst du ihnen zu. Wenn du nicht einverstanden bist, nutze {app} bitte nicht.",
    sections: [
      {
        title: "Dein Konto",
        items: [
          "Du musst mindestens 13 Jahre alt sein. Wenn du unter 18 bist, nutze {app} mit Erlaubnis eines Elternteils oder Erziehungsberechtigten.",
          "Melde dich mit deinem eigenen Google- oder Apple-Konto an und gib dich nicht als jemand anderes aus.",
          "Du kannst dein Konto jederzeit in den Einstellungen löschen.",
        ],
      },
      {
        id: "rules",
        title: "Was nicht erlaubt ist",
        text: ["Das gilt für alles, was du hinzufügst oder sendest: Reisenamen, Orte, Notizen, Dokumente, Ausgaben, Importe und Einladungen."],
        items: [
          "Belästigung, Drohungen, Mobbing oder das Teilen privater Angaben einer Person ohne ihre Zustimmung.",
          "Hass oder Gewalt gegen Menschen aufgrund dessen, wer sie sind.",
          "Sexuelle Inhalte sowie alles, was Kinder sexualisiert oder ihnen schadet.",
          "Inhalte, die Gewalt, Terrorismus, Selbstverletzung oder Illegales fördern.",
          "Spam, Betrug, schädliche Links und Einladungen an Menschen, die du nicht kennst.",
          "Inhalte, die du nicht nutzen oder teilen darfst, zum Beispiel eine Kopie des Werks einer anderen Person.",
          "In {app} einzudringen, den Dienst zu überlasten, seine Grenzen zu umgehen oder daraus Daten anderer Menschen zu sammeln.",
        ],
      },
      {
        title: "Einladungen und gemeinsame Reisen",
        items: [
          "Du nimmst an einer Reise nur teil, wenn du die Einladung annimmst, und kannst sie jederzeit verlassen. Wer eine Reise organisiert, übergibt sie stattdessen oder löscht sie.",
          "Alle Reisenden können den Inhalt der Reise sehen und ändern und sehen deinen Namen und deine E-Mail-Adresse.",
          "Wer die Reise organisiert, kann Reisende entfernen.",
        ],
      },
      {
        id: "report",
        title: "Melden und Blockieren",
        text: [
          "Du kannst eine Person, eine Einladung oder etwas, das andere Reisende hinzugefügt haben, direkt dort melden, wo du es in der App siehst. Du kannst eine Person auch blockieren. Dann sind zwischen euch keine Einladungen mehr möglich. Ohne die App kannst du per E-Mail melden.",
          "Wir prüfen Meldungen so schnell wie möglich. Wir können Inhalte entfernen, die gegen diese Bedingungen verstoßen, und das Konto der Person, die sie hinzugefügt hat, sperren oder schließen. Wenn du meinst, dass wir uns geirrt haben, schreib uns, und wir sehen es uns noch einmal an.",
        ],
        contact: true,
      },
      {
        title: "Deine Inhalte",
        text: [
          "Was du hinzufügst, bleibt deins. Du erlaubst uns, es zu speichern, zu verarbeiten und den Menschen in deinen Reisen zu zeigen, nur soweit es für den Betrieb von {app} nötig ist. Wenn du dein Konto löschst, bleibt ein Teil davon in gemeinsamen Reisen, wie die Datenschutzerklärung es beschreibt.",
          "Importiere nur Links, Videos und Texte, die du nutzen darfst. Importe und Karten kommen von anderen Diensten, die eigene Bedingungen haben.",
        ],
      },
      {
        title: "Vor der Reise prüfen",
        text: ["Orte, Öffnungszeiten, Routen, Wetter, Wechselkurse und was künstliche Intelligenz in einem Import findet, können falsch oder veraltet sein. Prüfe alles Wichtige, wie Flüge, Buchungen und Einreiseregeln, bei der offiziellen Quelle."],
      },
      {
        title: "Änderungen und Verfügbarkeit",
        text: [
          "{app} wird so angeboten, wie es ist. Wir arbeiten daran, dass alles läuft und deine Reisen sicher sind, können aber nicht versprechen, dass {app} immer verfügbar oder fehlerfrei ist. Bewahre von wichtigen Dokumenten eine eigene Kopie auf.",
          "Wir können Teile von {app} ändern, einschränken oder einstellen. Wenn wir {app} einstellen, sagen wir es nach Möglichkeit vorher, damit du Zeit hast, deine Daten zu sichern.",
        ],
      },
      {
        title: "Haftung",
        text: ["Soweit das Gesetz es erlaubt, haften wir nicht für indirekte Schäden oder für Schäden, die dadurch entstehen, dass du dich auf falsche Informationen verlässt, oder die durch andere Reisende oder andere Dienste entstehen. Nichts hier schränkt Rechte ein, die dir das Gesetz als Verbraucherin oder Verbraucher gibt, oder eine Haftung, die gesetzlich nicht beschränkt werden kann."],
      },
      {
        title: "Wenn sich diese Bedingungen ändern",
        text: ["Wir aktualisieren das Datum oben und bitten dich in der App erneut um deine Zustimmung, bevor eine wichtige Änderung gilt."],
      },
      { title: "Kontakt", text: ["Bei Fragen zu diesen Bedingungen schreib an:"], contact: true },
    ],
    privacy: "Datenschutzerklärung",
  },
  es: {
    title: "Términos de uso",
    updated: "Última actualización: {date}",
    intro: "Estos términos se aplican a la app móvil y al sitio web de {app}, creados por {developer}. Al usar {app}, los aceptas. Si no estás de acuerdo, no uses {app}.",
    sections: [
      {
        title: "Tu cuenta",
        items: [
          "Debes tener al menos 13 años. Si tienes menos de 18, usa {app} con el permiso de tu madre, padre o tutor.",
          "Inicia sesión con tu propia cuenta de Google o Apple y no te hagas pasar por otra persona.",
          "Puedes eliminar tu cuenta en cualquier momento, en Ajustes.",
        ],
      },
      {
        id: "rules",
        title: "Qué no está permitido",
        text: ["Esto se aplica a todo lo que añades o envías: nombres de viajes, lugares, notas, documentos, gastos, importaciones e invitaciones."],
        items: [
          "El acoso, las amenazas, la intimidación o compartir datos privados de alguien sin su consentimiento.",
          "El odio o la violencia contra las personas por ser quienes son.",
          "El contenido sexual y todo lo que sexualice o dañe a menores.",
          "El contenido que promueva la violencia, el terrorismo, las autolesiones o cualquier actividad ilegal.",
          "El spam, las estafas, los enlaces maliciosos y las invitaciones a personas que no conoces.",
          "El contenido que no tienes derecho a usar o compartir, como una copia de la obra de otra persona.",
          "Vulnerar la seguridad de {app}, sobrecargar el servicio, eludir sus límites o recopilar de él información de otras personas.",
        ],
      },
      {
        title: "Invitaciones y viajes compartidos",
        items: [
          "Solo te unes a un viaje si aceptas su invitación, y puedes salir en cualquier momento. Quien organiza un viaje, en cambio, lo pasa a otra persona o lo elimina.",
          "Todas las personas de un viaje pueden ver y cambiar su contenido, y ven tu nombre y tu correo.",
          "Quien organiza el viaje puede quitar viajeros.",
        ],
      },
      {
        id: "report",
        title: "Denunciar y bloquear",
        text: [
          "Puedes denunciar a una persona, una invitación o algo que añadió otro viajero, justo donde lo ves en la app. También puedes bloquear a una persona, lo que impide las invitaciones entre ustedes. Sin la app, denuncia por correo.",
          "Revisamos las denuncias lo antes posible. Podemos eliminar contenido que incumpla estos términos y suspender o cerrar la cuenta de quien lo añadió. Si crees que nos equivocamos, escríbenos y lo revisaremos de nuevo.",
        ],
        contact: true,
      },
      {
        title: "Tu contenido",
        text: [
          "Lo que añades sigue siendo tuyo. Nos permites guardarlo, procesarlo y mostrarlo a las personas de tus viajes, solo en la medida necesaria para que {app} funcione. Si eliminas tu cuenta, una parte se queda en los viajes compartidos, como explica la política de privacidad.",
          "Importa solo enlaces, videos y textos que puedas usar. Las importaciones y los mapas provienen de otros servicios, que tienen sus propios términos.",
        ],
      },
      {
        title: "Comprueba antes de viajar",
        text: ["Los lugares, los horarios, las rutas, el tiempo, los tipos de cambio y lo que la inteligencia artificial encuentra en una importación pueden ser incorrectos o estar desactualizados. Comprueba todo lo importante, como vuelos, reservas y requisitos de entrada, en la fuente oficial."],
      },
      {
        title: "Cambios y disponibilidad",
        text: [
          "{app} se ofrece tal como es. Trabajamos para que funcione y tus viajes estén seguros, pero no podemos prometer que siempre esté disponible o libre de errores. Guarda tu propia copia de los documentos importantes.",
          "Podemos cambiar, limitar o dejar de ofrecer partes de {app}. Si cerramos el servicio, avisaremos con antelación cuando sea posible, para que tengas tiempo de guardar tu información.",
        ],
      },
      {
        title: "Responsabilidad",
        text: ["En la medida en que la ley lo permita, no somos responsables de pérdidas indirectas ni de las causadas por confiar en información incorrecta, por otros viajeros o por otros servicios. Nada de esto limita los derechos que la ley te da como consumidor ni la responsabilidad que la ley no permite limitar."],
      },
      {
        title: "Si estos términos cambian",
        text: ["Actualizaremos la fecha de arriba y te pediremos de nuevo tu aceptación en la app antes de que entre en vigor un cambio importante."],
      },
      { title: "Contacto", text: ["Para cualquier pregunta sobre estos términos, escribe a:"], contact: true },
    ],
    privacy: "Política de privacidad",
  },
  pt: {
    title: "Termos de uso",
    updated: "Última atualização: {date}",
    intro: "Estes termos valem para o app e o site do {app}, feitos por {developer}. Ao usar o {app}, você concorda com eles. Se não concordar, não use o {app}.",
    sections: [
      {
        title: "Sua conta",
        items: [
          "Você precisa ter pelo menos 13 anos. Se tiver menos de 18, use o {app} com a permissão da sua mãe, do seu pai ou de outro responsável.",
          "Entre com a sua própria conta do Google ou da Apple e não finja ser outra pessoa.",
          "Você pode excluir sua conta a qualquer momento, em Configurações.",
        ],
      },
      {
        id: "rules",
        title: "O que não é permitido",
        text: ["Isto vale para tudo o que você adiciona ou envia: nomes de viagens, lugares, notas, documentos, gastos, importações e convites."],
        items: [
          "Assédio, ameaças, intimidação ou compartilhar dados pessoais de alguém sem consentimento.",
          "Ódio ou violência contra pessoas por serem quem são.",
          "Conteúdo sexual e tudo o que sexualize ou prejudique crianças.",
          "Conteúdo que promova violência, terrorismo, automutilação ou qualquer coisa ilegal.",
          "Spam, golpes, links maliciosos e convites a pessoas que você não conhece.",
          "Conteúdo que você não tem o direito de usar ou compartilhar, como uma cópia da obra de outra pessoa.",
          "Invadir o {app}, sobrecarregar o serviço, burlar seus limites ou coletar dele informações de outras pessoas.",
        ],
      },
      {
        title: "Convites e viagens compartilhadas",
        items: [
          "Você só entra em uma viagem se aceitar o convite, e pode sair a qualquer momento. Quem organiza a viagem, em vez de sair, passa a organização ou exclui a viagem.",
          "Todos em uma viagem podem ver e alterar o que há nela, e veem seu nome e seu e-mail.",
          "Quem organiza a viagem pode remover viajantes.",
        ],
      },
      {
        id: "report",
        title: "Denunciar e bloquear",
        text: [
          "Você pode denunciar uma pessoa, um convite ou algo que outro viajante adicionou, no próprio lugar em que aparece no app. Também pode bloquear uma pessoa, o que impede convites entre vocês. Sem o app, denuncie por e-mail.",
          "Analisamos as denúncias o mais rápido possível. Podemos remover conteúdo que viole estes termos e suspender ou encerrar a conta de quem o adicionou. Se achar que erramos, escreva para nós e analisaremos de novo.",
        ],
        contact: true,
      },
      {
        title: "Seu conteúdo",
        text: [
          "O que você adiciona continua sendo seu. Você nos permite guardar, processar e mostrar esse conteúdo às pessoas das suas viagens, só na medida necessária para o {app} funcionar. Se você excluir sua conta, parte dele fica nas viagens compartilhadas, como explica a política de privacidade.",
          "Importe só links, vídeos e textos que você pode usar. As importações e os mapas vêm de outros serviços, que têm seus próprios termos.",
        ],
      },
      {
        title: "Confira antes de viajar",
        text: ["Lugares, horários de funcionamento, trajetos, previsão do tempo, taxas de câmbio e o que a inteligência artificial encontra em uma importação podem estar errados ou desatualizados. Confira tudo o que for importante, como voos, reservas e regras de entrada, na fonte oficial."],
      },
      {
        title: "Mudanças e disponibilidade",
        text: [
          "O {app} é oferecido como está. Trabalhamos para mantê-lo no ar e suas viagens seguras, mas não podemos prometer que estará sempre disponível ou livre de erros. Guarde sua própria cópia de documentos importantes.",
          "Podemos mudar, limitar ou encerrar partes do {app}. Se encerrarmos o serviço, avisaremos com antecedência quando possível, para que você tenha tempo de salvar suas informações.",
        ],
      },
      {
        title: "Responsabilidade",
        text: ["Na medida permitida por lei, não somos responsáveis por perdas indiretas nem por perdas causadas pela confiança em informações erradas, por outros viajantes ou por outros serviços. Nada aqui limita os direitos que a lei dá a você como consumidor, nem a responsabilidade que a lei não permite limitar."],
      },
      {
        title: "Se estes termos mudarem",
        text: ["Atualizaremos a data no alto da página e pediremos sua concordância de novo no app antes que uma mudança importante entre em vigor."],
      },
      { title: "Contato", text: ["Para qualquer dúvida sobre estes termos, escreva para:"], contact: true },
    ],
    privacy: "Política de privacidade",
  },
  it: {
    title: "Termini di utilizzo",
    updated: "Ultimo aggiornamento: {date}",
    intro: "Questi termini valgono per l’app mobile e il sito di {app}, realizzati da {developer}. Usando {app} li accetti. Se non sei d’accordo, non usare {app}.",
    sections: [
      {
        title: "Il tuo account",
        items: [
          "Devi avere almeno 13 anni. Se hai meno di 18 anni, usa {app} con il permesso di un genitore o di un tutore.",
          "Accedi con il tuo account Google o Apple e non spacciarti per un’altra persona.",
          "Puoi eliminare il tuo account in qualsiasi momento, in Impostazioni.",
        ],
      },
      {
        id: "rules",
        title: "Che cosa non è consentito",
        text: ["Questo vale per tutto ciò che aggiungi o invii: nomi dei viaggi, luoghi, note, documenti, spese, importazioni e inviti."],
        items: [
          "Molestie, minacce, bullismo o la condivisione di dati privati di qualcuno senza il suo consenso.",
          "Odio o violenza contro le persone per ciò che sono.",
          "Contenuti sessuali e tutto ciò che sessualizza i minori o fa loro del male.",
          "Contenuti che promuovono violenza, terrorismo, autolesionismo o qualsiasi attività illegale.",
          "Spam, truffe, link dannosi e inviti a persone che non conosci.",
          "Contenuti che non hai il diritto di usare o condividere, come una copia dell’opera di qualcun altro.",
          "Violare la sicurezza di {app}, sovraccaricare il servizio, aggirarne i limiti o raccoglierne informazioni su altre persone.",
        ],
      },
      {
        title: "Inviti e viaggi condivisi",
        items: [
          "Partecipi a un viaggio solo se accetti l’invito, e puoi abbandonarlo in qualsiasi momento. Chi organizza un viaggio, invece, lo affida ad altri o lo elimina.",
          "Tutti i partecipanti a un viaggio possono vederne e modificarne il contenuto, e vedono il tuo nome e la tua email.",
          "Chi organizza il viaggio può rimuovere viaggiatori.",
        ],
      },
      {
        id: "report",
        title: "Segnalare e bloccare",
        text: [
          "Puoi segnalare una persona, un invito o qualcosa che un altro viaggiatore ha aggiunto, direttamente dove lo vedi nell’app. Puoi anche bloccare una persona, il che impedisce gli inviti tra voi. Senza l’app, segnala via email.",
          "Esaminiamo le segnalazioni il prima possibile. Possiamo rimuovere i contenuti che violano questi termini e sospendere o chiudere l’account di chi li ha aggiunti. Se pensi che abbiamo sbagliato, scrivici e ricontrolleremo.",
        ],
        contact: true,
      },
      {
        title: "I tuoi contenuti",
        text: [
          "Ciò che aggiungi resta tuo. Ci permetti di conservarlo, elaborarlo e mostrarlo alle persone dei tuoi viaggi, solo per quanto serve a far funzionare {app}. Se elimini il tuo account, una parte resta nei viaggi condivisi, come spiega l’informativa sulla privacy.",
          "Importa solo link, video e testi che puoi usare. Le importazioni e le mappe provengono da altri servizi, che hanno termini propri.",
        ],
      },
      {
        title: "Controlla prima di partire",
        text: ["Luoghi, orari di apertura, percorsi, meteo, tassi di cambio e ciò che l’intelligenza artificiale trova in un’importazione possono essere sbagliati o non aggiornati. Controlla tutto ciò che è importante, come voli, prenotazioni e regole d’ingresso, presso la fonte ufficiale."],
      },
      {
        title: "Modifiche e disponibilità",
        text: [
          "{app} è offerta così com’è. Lavoriamo perché funzioni e i tuoi viaggi siano al sicuro, ma non possiamo promettere che sia sempre disponibile o priva di errori. Conserva una tua copia dei documenti importanti.",
          "Possiamo modificare, limitare o interrompere parti di {app}. Se chiudiamo il servizio, lo diremo in anticipo quando possibile, così avrai il tempo di salvare le tue informazioni.",
        ],
      },
      {
        title: "Responsabilità",
        text: ["Nei limiti consentiti dalla legge, non siamo responsabili di perdite indirette né di perdite causate dall’aver fatto affidamento su informazioni sbagliate, da altri viaggiatori o da altri servizi. Nulla qui limita i diritti che la legge ti riconosce come consumatore, né la responsabilità che per legge non può essere limitata."],
      },
      {
        title: "Se questi termini cambiano",
        text: ["Aggiorneremo la data in alto e ti chiederemo di nuovo di accettarli nell’app prima che entri in vigore una modifica importante."],
      },
      { title: "Contatti", text: ["Per qualsiasi domanda su questi termini, scrivi a:"], contact: true },
    ],
    privacy: "Informativa sulla privacy",
  },
};
