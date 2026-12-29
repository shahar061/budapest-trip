// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Tripalm';

  @override
  String get signInPitch =>
      'Tutti i programmi, i luoghi e le spese del tuo viaggio, in tasca. Anche senza rete.';

  @override
  String signInMissingConfig(String names) {
    return 'Impostazioni di build mancanti: $names';
  }

  @override
  String get signInApple => 'Continua con Apple';

  @override
  String get signInGoogle => 'Continua con Google';

  @override
  String get signInReviewer => 'Accesso per i revisori degli store';

  @override
  String get signInEmail => 'Email';

  @override
  String get signInPassword => 'Password';

  @override
  String get signInSubmit => 'Accedi';

  @override
  String get signInInvitedOnly =>
      'Solo chi è invitato a un viaggio può vederlo';

  @override
  String signInFailed(String message) {
    return 'Accesso non riuscito: $message';
  }

  @override
  String get tripsComing => 'In arrivo';

  @override
  String get tripsPast => 'Passati';

  @override
  String get newTrip => 'Nuovo viaggio';

  @override
  String get myAccount => 'Il mio account';

  @override
  String get signOut => 'Esci';

  @override
  String get photoCredit => 'Foto';

  @override
  String get anotherPhoto => 'Altra foto';

  @override
  String get countdownNow => 'In viaggio ora';

  @override
  String countdownDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tra $days giorni',
      one: 'Si parte domani',
    );
    return '$_temp0';
  }

  @override
  String get noTripsTitle => 'Ancora nessun viaggio';

  @override
  String get noTripsBody =>
      'Vuoi partire? Crea un viaggio e invita chi viene con te. Tutto resta sincronizzato per tutti.';

  @override
  String get waitingInviteTitle => 'Aspetti un invito?';

  @override
  String get waitingInviteBody =>
      'Quando qualcuno invita l’email con cui hai effettuato l’accesso, l’invito compare qui. Trascina verso il basso per aggiornare.';

  @override
  String get tabToday => 'Programma';

  @override
  String get tabPool => 'Luoghi';

  @override
  String get tabMap => 'Mappa';

  @override
  String get tabMore => 'Altro';

  @override
  String get addToPool => 'Aggiungi alla raccolta';

  @override
  String get addLink => 'Un link di TikTok, Instagram o un articolo';

  @override
  String get addPlace => 'Un nuovo luogo';

  @override
  String get offlineBanner =>
      'Sei offline. Vedi ciò che è salvato sul telefono; le nuove spese verranno salvate quando torni online.';

  @override
  String get moreChecklist => 'Prima del viaggio';

  @override
  String get moreImports => 'Importazioni';

  @override
  String get moreStays => 'Alloggi';

  @override
  String get moreTimeline => 'Cronologia';

  @override
  String get moreExpenses => 'Spese';

  @override
  String get moreDocuments => 'Documenti';

  @override
  String get moreNotifications => 'Notifiche';

  @override
  String get moreSwitchTrip => 'Cambia viaggio';

  @override
  String get settings => 'Impostazioni';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLanguageHint =>
      'Vale per l’app e il sito su tutti i tuoi dispositivi.';

  @override
  String get settingsLanguageAuto => 'Come il mio dispositivo';

  @override
  String get settingsSaveFailed =>
      'Non ancora salvato nel tuo account. Riproveremo quando sarai online.';

  @override
  String get deleteTrip => 'Elimina viaggio';

  @override
  String get deleteTripHint => 'Puoi ripristinarlo entro 30 giorni';

  @override
  String deleteTripTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get deleteTripBody =>
      'Scompare per te e per tutte le persone invitate. Puoi ripristinarlo da “Eliminati di recente” per 30 giorni. Dopo viene eliminato per sempre, con i suoi documenti e video.';

  @override
  String get leaveTrip => 'Abbandona viaggio';

  @override
  String get leaveTripHint => 'Il viaggio resta per gli altri';

  @override
  String leaveTripTitle(String name) {
    return 'Abbandonare $name?';
  }

  @override
  String get leaveTripBody =>
      'Il viaggio resta com’è per gli altri. Per tornare, qualcuno del viaggio dovrà invitarti di nuovo.';

  @override
  String get cancel => 'Annulla';

  @override
  String get undo => 'Annulla';

  @override
  String tripDeleted(String name) {
    return '“$name” è stato eliminato';
  }

  @override
  String tripLeft(String name) {
    return 'Hai abbandonato “$name”';
  }

  @override
  String get tripRemoveFailed =>
      'Non ha funzionato. Controlla la connessione e riprova.';

  @override
  String get recentlyDeleted => 'Eliminati di recente';

  @override
  String recentlyDeletedCount(int count) {
    return 'Eliminati di recente ($count)';
  }

  @override
  String get recentlyDeletedIntro =>
      'I viaggi che elimini restano qui per 30 giorni. Se lo ripristini, il viaggio torna per tutti i partecipanti, con tutto quello che conteneva.';

  @override
  String get recentlyDeletedEmpty =>
      'Qui non c’è nulla. I viaggi eliminati compaiono qui per 30 giorni.';

  @override
  String get recentlyDeletedCreatorOnly =>
      'Solo chi ha creato un viaggio lo vede qui e può ripristinarlo.';

  @override
  String get restore => 'Ripristina';

  @override
  String deletedAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Eliminato $days giorni fa',
      one: 'Eliminato ieri',
      zero: 'Eliminato oggi',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Restano $days giorni',
      one: 'Resta 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get tabHome => 'Viaggio';

  @override
  String get homeMorning => 'Buongiorno!';

  @override
  String get homeEvening => 'Buonasera';

  @override
  String get homeSetOff => 'Si parte!';

  @override
  String homeDayIn(String day, String city) {
    return '$day a $city';
  }

  @override
  String homeDayOf(int n, int total) {
    return 'Giorno $n di $total';
  }

  @override
  String homeNowUntil(String time) {
    return 'Ora · fino alle $time';
  }

  @override
  String get homeNow => 'Ora';

  @override
  String homeNextAt(String time) {
    return 'Prossima tappa · $time';
  }

  @override
  String homeFirstAt(String time) {
    return 'Prima tappa · $time';
  }

  @override
  String get homeNextAnytime => 'Il prossimo in lista';

  @override
  String get homeAnytime => 'A qualsiasi ora';

  @override
  String homeMinutes(int n) {
    return '$n min';
  }

  @override
  String homeHours(String time) {
    return '$time h';
  }

  @override
  String homeLeft(String time) {
    return 'Ancora $time';
  }

  @override
  String homeIn(String time) {
    return 'Tra $time';
  }

  @override
  String homeWalk(int n) {
    return 'Circa $n min a piedi';
  }

  @override
  String homeRide(int n) {
    return 'Circa $n min con i mezzi';
  }

  @override
  String get homeNavigate => 'Indicazioni';

  @override
  String homeNavigateTo(String place) {
    return 'Indicazioni per $place';
  }

  @override
  String get homeDone => 'Fatto qui';

  @override
  String homeMarkedDone(String stop) {
    return '“$stop” segnato come fatto';
  }

  @override
  String get homeDetails => 'Dettagli';

  @override
  String get homeLater => 'Più tardi oggi';

  @override
  String get homeFullPlan => 'Programma completo';

  @override
  String homeMoreStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'e altre $n tappe',
      one: 'e un’altra tappa',
    );
    return '$_temp0';
  }

  @override
  String get homeDocsToday => 'Documenti per oggi';

  @override
  String get homeAllDocs => 'Tutti i documenti';

  @override
  String get homeSpentToday => 'Speso oggi';

  @override
  String get homeAddExpense => 'Aggiungi spesa';

  @override
  String homeAbout(String amount) {
    return 'Circa $amount';
  }

  @override
  String get homeTonight => 'Stanotte';

  @override
  String get homeNoHotel => 'Nessun alloggio';

  @override
  String get homeAddHotel => 'Aggiungi un hotel';

  @override
  String get homeBackToHotel => 'Torna in hotel';

  @override
  String get homeCall => 'Chiama';

  @override
  String get homeDayDone => 'Per oggi è tutto';

  @override
  String get homeDayDoneHint => 'Hai finito tutte le tappe di oggi';

  @override
  String get homeFreeDay => 'Una giornata libera';

  @override
  String homeFreeDayHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n luoghi ti aspettano nella raccolta',
      one: '1 luogo ti aspetta nella raccolta',
      zero: 'Aggiungi qualche luogo al programma',
    );
    return '$_temp0';
  }

  @override
  String get homeOpenPool => 'Apri la raccolta';

  @override
  String homeTomorrow(String day) {
    return 'Domani, $day';
  }

  @override
  String get homeTomorrowFree => 'Domani è ancora libero';

  @override
  String get homeBefore => 'Prima del viaggio';

  @override
  String get homeMissing => 'Manca ancora';

  @override
  String homeNoBed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n notti senza alloggio',
      one: '1 notte senza alloggio',
    );
    return '$_temp0';
  }

  @override
  String homeEmptyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni sono ancora vuoti',
      one: '1 giorno è ancora vuoto',
    );
    return '$_temp0';
  }

  @override
  String get homeAdd => 'Aggiungi';

  @override
  String get homePlan => 'Pianifica';

  @override
  String get homePlannedDays => 'Giorni pianificati';

  @override
  String homeOf(int n, int total) {
    return '$n di $total';
  }

  @override
  String get homeToPlan => 'Apri il programma';

  @override
  String get homeDocs => 'Documenti';

  @override
  String homeDocsSaved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n salvati',
      one: '1 salvato',
      zero: 'Ancora nessuno',
    );
    return '$_temp0';
  }

  @override
  String homeOffline(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n offline',
      zero: 'Nessuno offline',
    );
    return '$_temp0';
  }

  @override
  String get homeAfterTitle => 'Che viaggio!';

  @override
  String homeDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get homeStops => 'tappe';

  @override
  String get homeDays => 'giorni';

  @override
  String get homeExpenses => 'spese';

  @override
  String get homeSettle => 'Pareggia i conti';

  @override
  String homeOwes(String from, String to) {
    return 'Paga: $from · Riceve: $to';
  }

  @override
  String get homeEven => 'Conti in pari, nessuno deve nulla';

  @override
  String get homeSpentTotal => 'Spesa totale';

  @override
  String get homeAllExpenses => 'Tutte le spese';

  @override
  String get homeMissed => 'Rimasti fuori';

  @override
  String homeMissedHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n luoghi sono rimasti nella raccolta per la prossima volta',
      one: '1 luogo è rimasto nella raccolta per la prossima volta',
    );
    return '$_temp0';
  }

  @override
  String get homeWhereNext => 'Dove si va adesso?';

  @override
  String get homeStartList => 'Crea una lista per prima del viaggio';

  @override
  String get homeAllTasksDone => 'Tutte le attività sono completate';

  @override
  String get homeNextTask => 'Prossima attività';

  @override
  String homeDue(String date) {
    return 'Entro il $date';
  }

  @override
  String get homeTaskDone => 'Fatto';

  @override
  String get homeStart => 'Inizia';

  @override
  String get homeWholeList => 'Vedi lista';

  @override
  String get homeSaveFailed =>
      'Non è stato salvato. Controlla la connessione e riprova.';

  @override
  String get noteFree => 'Nota libera';

  @override
  String get noteNew => 'Nuova nota';

  @override
  String get noteEdit => 'Modifica nota';

  @override
  String get noteText => 'Che cosa si fa?';

  @override
  String get noteHint => 'Per esempio: shopping in centro';

  @override
  String get noteDay => 'Che giorno?';

  @override
  String get noteWhen => 'Quando?';

  @override
  String get noteNoTime => 'Senza orario';

  @override
  String get noteFrom => 'Dalle';

  @override
  String get noteTo => 'Alle (facoltativo)';

  @override
  String get noteDetails => 'Dettagli (facoltativo)';

  @override
  String noteAdd(int day) {
    return 'Aggiungi al giorno $day';
  }

  @override
  String get noteSave => 'Salva';

  @override
  String get noteSaving => 'Salvataggio…';

  @override
  String get noteDelete => 'Elimina';

  @override
  String get noteNeedsText => 'Prima scrivi qualcosa.';

  @override
  String get noteBadEnd => 'L’orario di fine deve essere dopo l’inizio.';

  @override
  String get noteFailed =>
      'La nota non è stata salvata. Controlla la connessione e riprova.';

  @override
  String get noteDeleteFailed =>
      'La nota non è stata eliminata. Controlla la connessione e riprova.';

  @override
  String noteDayChip(int day, String date) {
    return 'Giorno $day · $date';
  }

  @override
  String get travelers => 'Viaggiatori';

  @override
  String travelersOnTrip(int n) {
    return 'In viaggio ($n)';
  }

  @override
  String get travelersInvited => 'Inviti in sospeso';

  @override
  String get travelersFormer => 'Prima nel viaggio';

  @override
  String travelerMe(String name) {
    return '$name (io)';
  }

  @override
  String get travelerNoName => 'Senza nome';

  @override
  String get travelerOrganizer => 'Organizza il viaggio';

  @override
  String get travelerCompanion => 'Può modificare e invitare';

  @override
  String get travelerSince => 'Dal';

  @override
  String get travelerPaid => 'Pagato';

  @override
  String get travelerTasks => 'Attività';

  @override
  String get travelerRename => 'Cambia nome in questo viaggio';

  @override
  String get travelerRenameTitle => 'Quale nome mostrare?';

  @override
  String get travelerSave => 'Salva';

  @override
  String get travelerHandOver => 'Affida l’organizzazione';

  @override
  String travelerHandOverTitle(String name) {
    return 'Affidare l’organizzazione a $name?';
  }

  @override
  String get travelerHandOverBody =>
      'Solo chi organizza può rimuovere viaggiatori ed eliminare il viaggio. Non potrai riprenderti il ruolo da solo.';

  @override
  String travelerHandedOver(String name) {
    return 'Ora $name organizza il viaggio';
  }

  @override
  String get travelerRemove => 'Rimuovi dal viaggio';

  @override
  String travelerRemoveTitle(String name) {
    return 'Rimuovere $name dal viaggio?';
  }

  @override
  String travelerRemoveAccess(String name) {
    return 'Il viaggio scompare dal telefono di $name, senza alcuna notifica.';
  }

  @override
  String get travelerRemoveKeeps =>
      'I luoghi, i documenti e le spese che ha aggiunto restano nel viaggio.';

  @override
  String travelerRemoveTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n attività aperte tornano disponibili per tutti.',
      one: 'Un’attività aperta torna disponibile per tutti.',
    );
    return '$_temp0';
  }

  @override
  String get travelerOpenBalance => 'Saldo aperto';

  @override
  String get travelerOpenBalanceHint =>
      'Resta nel riepilogo delle spese anche dopo la rimozione.';

  @override
  String travelerRemoved(String name) {
    return '$name non è più nel viaggio';
  }

  @override
  String get travelerBringBack => 'Riammetti';

  @override
  String get travelerFormerHint =>
      'Le sue spese e i suoi luoghi sono ancora qui';

  @override
  String get travelerOnlyOrganizer =>
      'Solo chi organizza il viaggio può rimuovere viaggiatori.';

  @override
  String get travelerOrganizerLeaves =>
      'Per abbandonare il viaggio, affida prima l’organizzazione a qualcun altro.';

  @override
  String get travelersAdd => 'Aggiungi viaggiatori';

  @override
  String get travelersAddMail => 'Invita via email';

  @override
  String get travelersAddHint =>
      'L’email con cui la persona accede. L’invito aspetta una risposta nella sua app.';

  @override
  String get travelersAddTell =>
      'L’app non invia email, quindi avvisa tu la persona.';

  @override
  String get travelersInvite => 'Invita';

  @override
  String get travelersBadMail => 'Non sembra un indirizzo email.';

  @override
  String get travelersAlready => 'Questa email è già nel viaggio.';

  @override
  String get travelersBlocked =>
      'Chi organizza ha rimosso questa persona, e solo chi organizza può riammetterla.';

  @override
  String get travelersInviteSaved => 'Invito salvato';

  @override
  String get travelersInviteCanceled => 'Invito annullato';

  @override
  String get travelersFailed =>
      'Non è stato salvato. Controlla la connessione e riprova.';

  @override
  String get nameNotAllowed =>
      'Questo nome contiene una parola offensiva. Scegline un altro.';

  @override
  String travelersSee(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n viaggiatori, apri la lista',
      one: '1 viaggiatore, apri la lista',
    );
    return '$_temp0';
  }

  @override
  String get tripGone => 'Non hai più accesso a questo viaggio';

  @override
  String homeLeaveAt(String time) {
    return 'Parti alle $time';
  }

  @override
  String get homeLeaveNow => 'È ora di andare';

  @override
  String homeWalkExact(int n) {
    return '$n min a piedi';
  }

  @override
  String homeDriveExact(int n) {
    return '$n min in auto';
  }

  @override
  String homeLines(int n, String lines) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Linee $lines',
      one: 'Linea $lines',
    );
    return '$_temp0';
  }

  @override
  String get wxClear => 'Sereno';

  @override
  String get wxPartly => 'Poco nuvoloso';

  @override
  String get wxCloudy => 'Nuvoloso';

  @override
  String get wxFog => 'Nebbia';

  @override
  String get wxRain => 'Pioggia';

  @override
  String get wxSnow => 'Neve';

  @override
  String get wxStorm => 'Temporale';

  @override
  String wxFrom(String sky, String time) {
    return '$sky dalle $time';
  }

  @override
  String wxUntil(String sky, String time) {
    return '$sky fino alle $time';
  }

  @override
  String wxBetween(String sky, String from, String to) {
    return '$sky dalle $from alle $to';
  }

  @override
  String wxAtStop(String sky, int chance) {
    return '$sky durante la visita, probabilità $chance%';
  }

  @override
  String wxDayNight(String max, String min) {
    return '$max di giorno, $min di notte';
  }

  @override
  String get wxHours => 'Ora per ora';

  @override
  String get wxTitle => 'Meteo';

  @override
  String get wxPlanned => 'Il tuo programma';

  @override
  String wxSunset(String time) {
    return 'Tramonto $time';
  }

  @override
  String wxWind(int speed) {
    return 'Vento fino a $speed km/h';
  }

  @override
  String wxUpdated(String time) {
    return 'Aggiornato $time';
  }

  @override
  String get wxForecast => 'Le previsioni';

  @override
  String get wxTomorrow => 'Le previsioni arrivano domani';

  @override
  String wxArrives(String date) {
    return 'Le previsioni arrivano il $date';
  }

  @override
  String wxOnwards(String day) {
    return 'Da $day';
  }

  @override
  String get wxEstimate =>
      'Con più di una settimana di anticipo è una stima. Si aggiorna da sola.';

  @override
  String get wxMorning => 'Al mattino';

  @override
  String get wxNoon => 'Da mezzogiorno';

  @override
  String get wxNoHours =>
      'Non ci sono ancora previsioni orarie per questo giorno.';

  @override
  String wxMoreDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Altri $n giorni nel programma',
      one: 'Un altro giorno nel programma',
    );
    return '$_temp0';
  }

  @override
  String get homeLate => 'In ritardo';

  @override
  String get lateTitle => 'In ritardo? Spostiamo la giornata';

  @override
  String lateHowLong(String stop) {
    return 'Quanto tempo in più a “$stop”?';
  }

  @override
  String get lateHowMuch => 'Di quanto ritardi?';

  @override
  String get lateHour => '1 ora';

  @override
  String lateWas(String time) {
    return 'Prima $time';
  }

  @override
  String get lateBooked => 'Ha un biglietto o un documento, l’orario resta';

  @override
  String get lateSame => 'Nessuna modifica';

  @override
  String lateRoom(int n, String stop) {
    return 'Avrai $n min a “$stop”.';
  }

  @override
  String lateLeave(String stop, String time) {
    return 'Parti per “$stop” verso le $time.';
  }

  @override
  String lateMissed(String stop) {
    return 'Non arriverai in tempo a “$stop”.';
  }

  @override
  String get lateMidnight =>
      'Così la giornata supera la mezzanotte. Scegli meno tempo o salta una tappa.';

  @override
  String get lateNoDocs =>
      'Non siamo riusciti a controllare quali tappe hanno biglietti, quindi ora la giornata non si può spostare.';

  @override
  String lateMove(String time) {
    return 'Sposta di $time';
  }

  @override
  String lateStay(String time) {
    return 'Resta $time in più';
  }

  @override
  String lateSkip(String stop) {
    return 'Salta “$stop”';
  }

  @override
  String lateMoved(String time) {
    return 'La giornata è stata spostata di $time';
  }

  @override
  String lateStayed(String time) {
    return 'Resti $time in più';
  }

  @override
  String lateSkipped(String stop) {
    return 'Hai saltato “$stop”. Resta nella giornata, senza orario';
  }

  @override
  String get partMorning => 'Mattina';

  @override
  String get partNoon => 'Pomeriggio';

  @override
  String get partEvening => 'Sera';

  @override
  String get partMorningHours => 'fino alle 12:00';

  @override
  String get partNoonHours => 'dalle 12:00 alle 17:00';

  @override
  String get partEveningHours => 'dalle 17:00';

  @override
  String get partEmpty => 'Libero. Trascina qui una tappa o aggiungi un luogo';

  @override
  String get stopDrag => 'Trascina per riordinare';

  @override
  String get stopDetails => 'Dettagli del luogo e indicazioni';

  @override
  String get stopPart => 'Parte della giornata';

  @override
  String get stopTime => 'Orario';

  @override
  String get stopNoTime => 'Senza orario';

  @override
  String get stopSetTime => 'Imposta un orario';

  @override
  String get stopEarlier => '15 minuti prima';

  @override
  String get stopLater => '15 minuti dopo';

  @override
  String get stopLength => 'Durata';

  @override
  String get stopDay => 'Giorno';

  @override
  String get stopRemove => 'Rimuovi dalla giornata';

  @override
  String get stopSave => 'Salva';

  @override
  String get stopClose => 'Chiudi';

  @override
  String stopSaved(String stop) {
    return '$stop: modifiche salvate';
  }

  @override
  String stopMovedTo(String stop, String time) {
    return '$stop alle $time';
  }

  @override
  String get stopOrdered => 'Ordine aggiornato';

  @override
  String stopMovedDay(String stop, int day) {
    return '$stop spostato al giorno $day';
  }

  @override
  String stopRemoved(String stop) {
    return '$stop: rimosso dalla giornata';
  }

  @override
  String stopRemovedInPool(String stop) {
    return '$stop: rimosso dalla giornata, resta nella raccolta';
  }

  @override
  String get mapSearchHint => 'Cerca sulla mappa';

  @override
  String get mapClearSearch => 'Cancella ricerca';

  @override
  String get mapPickDay => 'Scegli un giorno';

  @override
  String get mapWholePool => 'Tutta la raccolta';

  @override
  String mapDay(int day) {
    return 'Giorno $day';
  }

  @override
  String mapDayDate(int day, String date) {
    return 'Giorno $day · $date';
  }

  @override
  String mapShownCount(int shown, int total) {
    return '$shown di $total luoghi';
  }

  @override
  String get mapShowAll => 'Azzera';

  @override
  String get mapNoneInCategories =>
      'Qui non ci sono luoghi nelle categorie scelte.';

  @override
  String get mapNoResults => 'Nessun luogo del genere in questo viaggio.';

  @override
  String get mapNoLocation => 'Senza posizione';

  @override
  String addedBy(String name) {
    return 'Aggiunto da $name';
  }

  @override
  String get save => 'Salva';

  @override
  String get saving => 'Salvataggio…';

  @override
  String get delete => 'Elimina';

  @override
  String get edit => 'Modifica';

  @override
  String get close => 'Chiudi';

  @override
  String get copy => 'Copia';

  @override
  String get change => 'Cambia';

  @override
  String get back => 'Indietro';

  @override
  String get remove => 'Rimuovi';

  @override
  String get clear => 'Cancella';

  @override
  String get search => 'Cerca';

  @override
  String get sending => 'Invio…';

  @override
  String get all => 'Tutto';

  @override
  String get me => 'Io';

  @override
  String get other => 'Altro';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get loadFailed => 'Impossibile caricare';

  @override
  String get saveFailed =>
      'Salvataggio non riuscito. Controlla la connessione e riprova.';

  @override
  String listAnd(String items, String last) {
    return '$items e $last';
  }

  @override
  String quoted(String text) {
    return '“$text”';
  }

  @override
  String dayInTrip(int day) {
    return 'Giorno $day';
  }

  @override
  String weekdayShort(String day) {
    return '$day';
  }

  @override
  String dateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get today => 'Oggi';

  @override
  String get notesLabel => 'Note';

  @override
  String get notesOptional => 'Note (facoltativo)';

  @override
  String get notALink => 'Non sembra un link.';

  @override
  String get noLocation => 'Senza posizione';

  @override
  String get openInMaps => 'Apri in Google Maps';

  @override
  String get nights => 'Notti';

  @override
  String nightsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n notti',
      one: '1 notte',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get catFood => 'Cibo';

  @override
  String get catBaths => 'Terme';

  @override
  String get catSight => 'Attrazioni';

  @override
  String get catMarket => 'Mercati';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catNightlife => 'Bar';

  @override
  String get modeWalk => 'A piedi';

  @override
  String get modeTransit => 'Mezzi pubblici';

  @override
  String get modeCar => 'Auto';

  @override
  String get expAttractions => 'Attrazioni';

  @override
  String get expTransport => 'Trasporti';

  @override
  String get expShopping => 'Shopping';

  @override
  String get expLodging => 'Alloggio';

  @override
  String get docFlights => 'Voli';

  @override
  String get docFlight => 'Volo';

  @override
  String get docLodging => 'Alloggio';

  @override
  String get docTickets => 'Biglietti';

  @override
  String get docTicket => 'Biglietto';

  @override
  String get docInsurance => 'Assicurazione';

  @override
  String get docPassports => 'Passaporti';

  @override
  String get docPassport => 'Passaporto';

  @override
  String get docOne => 'Documento';

  @override
  String get payPaid => 'Pagato';

  @override
  String get payAtProperty => 'Si paga sul posto';

  @override
  String get stayDirect => 'Diretto';

  @override
  String get srcTiktok => 'TikTok';

  @override
  String get srcInstagram => 'Instagram';

  @override
  String get srcArticle => 'Articolo';

  @override
  String get srcText => 'Testo';

  @override
  String get srcVideo => 'Video';

  @override
  String get srcLink => 'Link';

  @override
  String get importQueued => 'In attesa';

  @override
  String get importReadingArticle => 'Lettura';

  @override
  String get importDownloading => 'Lettura del video';

  @override
  String get importListening => 'Ascolto';

  @override
  String get importFinding => 'Ricerca dei luoghi';

  @override
  String get importReady => 'Pronto';

  @override
  String get importFailed => 'Non riuscito';

  @override
  String get kindFlight => 'Volo';

  @override
  String get kindLodging => 'Alloggio';

  @override
  String get kindTransport => 'Tragitto';

  @override
  String get kindNote => 'Nota';

  @override
  String get errSignIn => 'Devi accedere di nuovo.';

  @override
  String get errOffline => 'Nessuna connessione. Controlla internet e riprova.';

  @override
  String errServer(int code) {
    return 'Qualcosa è andato storto ($code). Riprova.';
  }

  @override
  String get errBusy => 'Troppe richieste. Riprova tra poco.';

  @override
  String get searchLimitPerson =>
      'Per ora hai raggiunto il limite di ricerche. Incolla un link di Google Maps, segna il luogo sulla mappa o riprova domani.';

  @override
  String get searchLimitApp =>
      'L’app ha esaurito le ricerche di questo mese. Incolla un link di Google Maps o segna il luogo sulla mappa.';

  @override
  String get errMapsLink => 'Non abbiamo trovato una posizione in quel link.';

  @override
  String get errDocOffline =>
      'Questo documento non è salvato sul telefono e non c’è connessione.';

  @override
  String get errDocNoApp =>
      'Nessuna app su questo telefono può aprire questo file.';

  @override
  String get errDocTooBig => 'Il file supera i 20 MB.';

  @override
  String get errStayNoRate =>
      'L’hotel è stato salvato, ma manca il tasso di cambio, quindi la spesa non è stata aggiunta.';

  @override
  String get errRateRetry =>
      'Nessun tasso di cambio per questa valuta. Controlla la connessione e riprova.';

  @override
  String get errRate => 'Nessun tasso di cambio per questa valuta.';

  @override
  String get errTripGone => 'Questo viaggio non è più disponibile';

  @override
  String get poolTitle => 'I nostri luoghi';

  @override
  String get poolSearch => 'Cerca nella raccolta';

  @override
  String poolAll(int n) {
    return 'Tutti: $n';
  }

  @override
  String get poolPutOnDay => 'Aggiungi a un giorno';

  @override
  String get poolFindLocation => 'Trova posizione';

  @override
  String get poolDelete => 'Elimina dalla raccolta';

  @override
  String poolMissing(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n luoghi sono senza posizione',
      one: '1 luogo è senza posizione',
    );
    return '$_temp0';
  }

  @override
  String get poolFindNow => 'Cerca ora';

  @override
  String get poolHintTitle => 'Hai visto un bel video?';

  @override
  String get poolHintBody =>
      'Incolla un link di TikTok, Instagram o un articolo e troveremo i luoghi che contiene';

  @override
  String get poolFromVideo => 'Da un video';

  @override
  String get poolFromArticle => 'Da un articolo';

  @override
  String importTextShort(int n) {
    return 'Il testo deve avere almeno $n caratteri.';
  }

  @override
  String get importTextTitle => 'Incolla testo';

  @override
  String get importLinkTitle => 'Importa da un link';

  @override
  String get importTextIntro =>
      'Un articolo a pagamento o un messaggio con consigli? Incolla il testo e troveremo i luoghi che contiene.';

  @override
  String get importLinkIntro =>
      'Un video di TikTok o Instagram, o un articolo con consigli. Troviamo i luoghi e ti proponiamo di aggiungerli alla raccolta.';

  @override
  String get importTextHint => 'Incolla qui il testo';

  @override
  String get importPaste => 'Incolla';

  @override
  String get importHaveLink => 'Ho un link';

  @override
  String get importNoLink => 'Niente link? Incolla il testo';

  @override
  String get importFind => 'Trova i luoghi';

  @override
  String get importNewLink => 'Nuovo link';

  @override
  String importLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Restano $n importazioni gratuite',
      one: 'Resta 1 importazione gratuita',
    );
    return '$_temp0';
  }

  @override
  String get importLimitTrip =>
      'Hai usato tutte le importazioni gratuite di questo viaggio. I luoghi trovati restano e puoi continuare ad aggiungerne a mano.';

  @override
  String get importLimitPerson =>
      'Hai usato tutte le tue importazioni gratuite di quest’anno. I luoghi trovati restano e puoi continuare ad aggiungerne a mano.';

  @override
  String get importLimitApp =>
      'L’app ha esaurito le importazioni di questo mese. Ripartono il giorno 1 e puoi continuare ad aggiungere luoghi a mano.';

  @override
  String get importCaptionOnly =>
      'Questi luoghi vengono dalla didascalia del post, non dal video.';

  @override
  String get aiAskTitle => 'Inviare all’IA?';

  @override
  String get aiAskIntro =>
      'È così che troviamo i luoghi. Non inviare contenuti con dati privati.';

  @override
  String get aiAskWhat => 'Che cosa viene inviato';

  @override
  String get aiAskWhatBody =>
      'Il video e la didascalia, o l’articolo o il testo incollato, e la destinazione del viaggio';

  @override
  String get aiAskWho => 'Chi lo riceve';

  @override
  String get aiAskWhoBody => 'OpenRouter e Google, servizi di IA esterni';

  @override
  String get aiAskNot => 'Che cosa non viene inviato';

  @override
  String get aiAskNotBody => 'Il tuo nome, la tua email e i tuoi documenti';

  @override
  String get aiAskAllowAndFind => 'Consenti e trova i luoghi';

  @override
  String get aiAskAllow => 'Consenti';

  @override
  String get aiAskNotNow => 'Non ora';

  @override
  String get aiAskOnce =>
      'Lo chiediamo una volta sola. Puoi cambiarlo in Impostazioni.';

  @override
  String get aiDeclinedTitle => 'Non è stato inviato nulla.';

  @override
  String get aiDeclinedBody =>
      'Senza permesso non possiamo cercare luoghi in un’importazione, ma puoi sempre aggiungere un luogo a mano.';

  @override
  String get aiPermissionNeeded =>
      'Le importazioni richiedono il tuo permesso per essere inviate all’IA.';

  @override
  String get aiPermissionFailed =>
      'La tua risposta non è stata salvata. Controlla la connessione e riprova.';

  @override
  String get settingsAiImport => 'Importazioni con IA';

  @override
  String get settingsAiImportHint =>
      'Le importazioni vengono inviate a OpenRouter e Google';

  @override
  String get placeAbout => 'Informazioni sul luogo';

  @override
  String get placeAboutByAi => 'Scritto dall’IA, può contenere errori';

  @override
  String get placeAboutOffer => 'Scrivi le descrizioni dei luoghi';

  @override
  String get aiPlacesTitle => 'Descrivere i tuoi luoghi con l’IA?';

  @override
  String get aiPlacesIntro =>
      'Qualche parola su ogni luogo della raccolta, anche su quelli che aggiungerai.';

  @override
  String get aiPlacesWhatBody =>
      'I nomi, i tipi e gli indirizzi dei luoghi dei tuoi viaggi, le destinazioni e ciò che le tue importazioni dicevano dei luoghi';

  @override
  String get aiPlacesAllow => 'Consenti e scrivi le descrizioni';

  @override
  String get settingsAiPlaces => 'Descrizioni dei luoghi con l’IA';

  @override
  String get settingsAiPlacesHint =>
      'I dati dei luoghi della raccolta vengono inviati a OpenRouter e Google';

  @override
  String get settingsShareUsage => 'Condividi utilizzo e arresti anomali';

  @override
  String get settingsShareUsageHint =>
      'Quali schermate vengono aperte e che cosa si è bloccato, mai il contenuto dei tuoi viaggi';

  @override
  String get importByHand => 'Aggiungi un luogo a mano';

  @override
  String get importEmpty =>
      'Ancora nessuna importazione.\nIncolla un link a un video o a un articolo e troveremo i luoghi che contiene.';

  @override
  String importAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n luoghi aggiunti alla raccolta',
      one: '1 luogo aggiunto alla raccolta',
    );
    return '$_temp0';
  }

  @override
  String importUpdated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n luoghi aggiornati',
      one: '1 luogo aggiornato',
    );
    return '$_temp0';
  }

  @override
  String importUpdatedAndAdded(String updated, int n) {
    return '$updated, nuovi: $n';
  }

  @override
  String importSaveAdd(int n) {
    return 'Aggiungi alla raccolta ($n)';
  }

  @override
  String importSaveUpdate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Aggiorna $n luoghi',
      one: 'Aggiorna 1 luogo',
    );
    return '$_temp0';
  }

  @override
  String importSaveBoth(String update, int n) {
    return '$update e aggiungine $n';
  }

  @override
  String get importNoneFound => 'Non abbiamo trovato luoghi in questo link.';

  @override
  String importFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Abbiamo trovato $n luoghi',
      one: 'Abbiamo trovato 1 luogo',
    );
    return '$_temp0';
  }

  @override
  String get importKnown => 'Già nella tua raccolta';

  @override
  String importKnownHint(int n) {
    return '$n · aggiungeremo questa fonte';
  }

  @override
  String get importFresh => 'Nuovi luoghi';

  @override
  String get importDone => 'Già aggiunti';

  @override
  String get importWait =>
      'Ci vuole circa un minuto. Puoi chiudere: noi andiamo avanti e troverai tutto in “Altro” > “Importazioni”.';

  @override
  String get importUnreadable => 'Non siamo riusciti a leggere il link';

  @override
  String get importUnreadableHint =>
      'Potrebbe essere privato, a pagamento o non disponibile. Riprova, oppure copia il testo e incollalo come nuova importazione.';

  @override
  String get importRetrying => 'Nuovo tentativo…';

  @override
  String get importInPool => 'Nella raccolta';

  @override
  String get importHaveIt => 'Ce l’abbiamo già?';

  @override
  String get importJoins => 'Si unisce a ';

  @override
  String get joinTitle => 'Che luogo è?';

  @override
  String joinMeters(int n) {
    return 'A $n m dal luogo trovato';
  }

  @override
  String joinKm(String n) {
    return 'A $n km dal luogo trovato';
  }

  @override
  String get joinNoneNear =>
      'Nessun luogo vicino nella raccolta. Puoi cercare per nome.';

  @override
  String get joinNoResults => 'Non trovato nella raccolta.';

  @override
  String get joinSearch => 'Un altro luogo della raccolta';

  @override
  String get joinNone => 'Nessuno di questi';

  @override
  String get joinAsNew => 'Aggiungi come nuovo luogo';

  @override
  String joinTo(String name) {
    return 'Unisci a $name';
  }

  @override
  String placeDeleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String placeDeleteBody(String days) {
    return 'Questo luogo è in programma: $days. Eliminandolo, sparisce anche dal programma.';
  }

  @override
  String placeDeleted(String name) {
    return '$name: eliminato dalla raccolta';
  }

  @override
  String placeDeletedBoth(String name) {
    return '$name: eliminato dalla raccolta e dal programma';
  }

  @override
  String placeDeleteFailed(String name) {
    return 'Non siamo riusciti a eliminare $name. Controlla la connessione e riprova.';
  }

  @override
  String get placeWhichDay => 'Che giorno?';

  @override
  String placeAddedTo(String name, String day) {
    return '$name aggiunto: $day';
  }

  @override
  String get placeNeedsName => 'Il luogo ha bisogno di un nome.';

  @override
  String get placeEdit => 'Modifica luogo';

  @override
  String get placeName => 'Nome del luogo';

  @override
  String get placeNameOrLink => 'Nome del luogo o link di Google Maps';

  @override
  String get placeNotInPool => 'Questo luogo non è più nella raccolta.';

  @override
  String placeOnDay(String day) {
    return 'In programma: $day';
  }

  @override
  String get placeSearchMaps => 'Cerca in Google Maps';

  @override
  String get placeFixLocation => 'Correggi posizione';

  @override
  String get placeAddressCopied => 'Indirizzo copiato';

  @override
  String get placeShowOnMap => 'Mostra sulla mappa';

  @override
  String get placeNoLocationYet =>
      'Ancora senza posizione, quindi questo luogo non è sulla mappa.';

  @override
  String get placeHeard => 'Dove ne abbiamo sentito parlare';

  @override
  String placeSources(int n) {
    return '$n fonti';
  }

  @override
  String placeSameSource(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Altri $n luoghi da questa fonte',
      one: 'Un altro luogo da questa fonte',
    );
    return '$_temp0';
  }

  @override
  String get srcWatchTiktok => 'Guarda su TikTok';

  @override
  String get srcWatchInstagram => 'Guarda su Instagram';

  @override
  String get srcReadArticle => 'Leggi l’articolo';

  @override
  String get srcPastedText => 'Testo incollato';

  @override
  String get srcUploadedVideo => 'Video caricato';

  @override
  String get srcOpenLink => 'Apri il link';

  @override
  String locateTitle(String name) {
    return 'Dove si trova $name?';
  }

  @override
  String get locateNone =>
      'Nessun risultato. Prova un altro nome o un link di Google Maps, oppure segnalo sulla mappa.';

  @override
  String get locateSave => 'Salva posizione';

  @override
  String get locateMark => 'Segnalo sulla mappa';

  @override
  String get locatePartFailed =>
      'Alcune non sono state salvate. Controlla la connessione e riprova.';

  @override
  String locateLooking(int done, int total) {
    return 'Ricerca delle posizioni… $done/$total';
  }

  @override
  String locateFound(int n, int total) {
    return 'Posizioni trovate: $n di $total';
  }

  @override
  String get locateCheck =>
      'Controlla che siano i luoghi giusti. Puoi deselezionarne uno o cercarlo da te.';

  @override
  String get locateNothing => 'Niente da salvare';

  @override
  String locateSaveCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Salva $n posizioni',
      one: 'Salva 1 posizione',
    );
    return '$_temp0';
  }

  @override
  String get locateSaved => 'Salvato';

  @override
  String get locateSearching => 'Ricerca…';

  @override
  String get locateNotFound => 'Non trovato';

  @override
  String get locateManual => 'Cerca da te';

  @override
  String get locateDrag => 'Sposta la mappa finché il segnaposto è sul luogo';

  @override
  String get locateHere => 'È qui';

  @override
  String placeUpdated(String name) {
    return '$name: modifiche salvate';
  }

  @override
  String get placeCategory => 'Categoria';

  @override
  String get placePlanDay => 'Aggiungerlo a un giorno?';

  @override
  String get placePoolOnly => 'Solo raccolta';

  @override
  String get placeNoDay => 'Nessun giorno';

  @override
  String get placeWhatToAdd => 'Che cosa vuoi aggiungere?';

  @override
  String get placeLinkHint => 'Un link a un articolo, un reel o un TikTok';

  @override
  String get placeUpdateExisting => 'Aggiorna il luogo esistente';

  @override
  String get placeIsOther => 'È un altro luogo, aggiungilo come nuovo';

  @override
  String get placeAddToDay => 'Aggiungi al giorno';

  @override
  String get placeAlready => 'Questo luogo è già nella raccolta';

  @override
  String get placeLocated => 'Posizione trovata, comparirà sulla mappa';

  @override
  String get placeNoResults =>
      'Nessun risultato. Puoi salvare senza posizione o incollare un link di Google Maps.';

  @override
  String dayAdded(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n luoghi aggiunti: $day',
      one: '1 luogo aggiunto: $day',
    );
    return '$_temp0';
  }

  @override
  String get dayUndoFailed =>
      'Impossibile annullare. Controlla la connessione e riprova.';

  @override
  String dayAddTo(String day) {
    return 'Aggiungi: $day';
  }

  @override
  String dayFrom(String time) {
    return 'Dalle $time';
  }

  @override
  String get dayAtEnd => 'A fine giornata';

  @override
  String get dayFromPool => 'Dalla raccolta';

  @override
  String get dayPoolEmpty =>
      'La raccolta è ancora vuota. Puoi aggiungere un nuovo luogo.';

  @override
  String get dayNoSuchPlace => 'Nessun luogo del genere nella raccolta.';

  @override
  String dayAlreadyOn(String days) {
    return 'Già in: $days';
  }

  @override
  String dayPick(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Aggiungi $n luoghi',
      one: 'Aggiungi 1 luogo',
      zero: 'Scegli i luoghi da aggiungere',
    );
    return '$_temp0';
  }

  @override
  String todayTitleIn(int day, String city) {
    return 'Giorno $day a $city';
  }

  @override
  String todayIn(int n) {
    return 'Tra $n min';
  }

  @override
  String todayInHours(int h, int n) {
    return 'Tra $h h $n min';
  }

  @override
  String get todayNext => 'Prossima tappa';

  @override
  String get durHour => '1 ora';

  @override
  String get durHourHalf => '1,5 ore';

  @override
  String get durTwoHours => '2 ore';

  @override
  String durMinutes(int n) {
    return '$n min';
  }

  @override
  String durHours(String n) {
    return '$n ore';
  }

  @override
  String get todayDone => 'Fatto';

  @override
  String todayFree(String from, String to) {
    return 'Libero dalle $from alle $to';
  }

  @override
  String get todayAddHere => 'Aggiungi qui';

  @override
  String get todayEmpty =>
      'Questo giorno è ancora vuoto. Aggiungi luoghi dalla raccolta.';

  @override
  String get mapDayEmpty =>
      'Nessun luogo con posizione in questo giorno. Aggiungi luoghi dalla raccolta o con il pulsante più.';

  @override
  String get mapPoolEmpty =>
      'Nella raccolta non ci sono ancora luoghi con posizione.';

  @override
  String get yourTrips => 'I tuoi viaggi';

  @override
  String get tripsLoadFailed => 'Non siamo riusciti a caricare i tuoi viaggi.';

  @override
  String get allTrips => 'Tutti i viaggi';

  @override
  String get tripOpenNow => 'Aperto ora';

  @override
  String get secDocuments => 'Documenti';

  @override
  String get secBookings => 'Prenotazioni';

  @override
  String get secMoney => 'Soldi e telefono';

  @override
  String get secHome => 'A casa';

  @override
  String get secEssentials => 'Essenziali';

  @override
  String get secClothes => 'Vestiti';

  @override
  String get secHealth => 'Igiene e salute';

  @override
  String get secGear => 'Attrezzatura';

  @override
  String get dueOnDay => 'Il giorno del volo';

  @override
  String dueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni prima',
      one: '1 giorno prima',
    );
    return '$_temp0';
  }

  @override
  String get dueWeek => '1 settimana prima';

  @override
  String get dueTwoWeeks => '2 settimane prima';

  @override
  String get dueMonth => '1 mese prima';

  @override
  String get dueTwoMonths => '2 mesi prima';

  @override
  String get ideaPassportValid => 'Passaporto valido per almeno 6 mesi';

  @override
  String get ideaInsurance => 'Assicurazione di viaggio';

  @override
  String get ideaCheckIn => 'Fare il check-in del volo';

  @override
  String get ideaFlights => 'Voli di andata e ritorno';

  @override
  String get ideaHotel => 'Un hotel per ogni notte';

  @override
  String get ideaTransfer => 'Trasferimento dall’aeroporto';

  @override
  String ideaCash(String currency) {
    return 'Ordinare contanti ($currency)';
  }

  @override
  String get ideaCard => 'Controllare che la carta funzioni all’estero';

  @override
  String get ideaEsim => 'eSIM o piano roaming';

  @override
  String get ideaMaps => 'Scaricare le mappe offline';

  @override
  String ideaMapsOf(String place) {
    return 'Scaricare le mappe offline di $place';
  }

  @override
  String get ideaPlants => 'Qualcuno che annaffi le piante';

  @override
  String get ideaFridge => 'Svuotare il frigo e spegnere lo scaldabagno';

  @override
  String get ideaPassport => 'Passaporto';

  @override
  String get ideaWallet => 'Portafoglio e carta di credito';

  @override
  String get ideaCharger => 'Caricabatterie e power bank';

  @override
  String ideaAdapter(String plugs) {
    return 'Adattatore per prese di tipo $plugs';
  }

  @override
  String get ideaPlugOr => ' o ';

  @override
  String get ideaShoes => 'Scarpe comode per camminare';

  @override
  String get ideaCoat => 'Cappotto caldo';

  @override
  String get ideaGloves => 'Guanti e cappello';

  @override
  String get ideaSunHat => 'Cappello e occhiali da sole';

  @override
  String get ideaSwimsuit => 'Costume e ciabatte per le terme';

  @override
  String get ideaMedicine => 'Medicinali abituali';

  @override
  String get ideaToiletries => 'Beauty case';

  @override
  String get ideaHeadphones => 'Cuffie';

  @override
  String get ideaLiquids => 'Busta trasparente per i liquidi in volo';

  @override
  String get checkWhatPack => 'Che cosa devi mettere in valigia?';

  @override
  String get checkWhatDo => 'Che cosa c’è da fare?';

  @override
  String get checkNotSaved =>
      'Non salvato. Controlla la connessione e riprova.';

  @override
  String get checkNewItem => 'Nuovo oggetto da portare';

  @override
  String get checkEditItem => 'Modifica oggetto';

  @override
  String get checkNewTask => 'Nuova attività';

  @override
  String get checkEditTask => 'Modifica attività';

  @override
  String get checkPackHint => 'Che cosa portare';

  @override
  String get checkTaskHint => 'Che cosa fare';

  @override
  String get checkGroup => 'Gruppo';

  @override
  String get checkTopic => 'Argomento';

  @override
  String get checkByWhen => 'Entro quando';

  @override
  String get checkNoDate => 'Nessuna scadenza';

  @override
  String get checkWho => 'Chi';

  @override
  String get checkAnyone => 'Chiunque';

  @override
  String get checkEachPerson => 'Ogni persona';

  @override
  String get checkNote => 'Nota (facoltativo)';

  @override
  String get checkAdd => 'Aggiungi alla lista';

  @override
  String get checkNotDeleted =>
      'Non eliminato. Controlla la connessione e riprova.';

  @override
  String get checkDelete => 'Elimina dalla lista';

  @override
  String get checkNotAdded =>
      'Non aggiunto. Controlla la connessione e riprova.';

  @override
  String get checkIdeasTitle => 'Idee per la lista';

  @override
  String checkIdeasHint(String place) {
    return 'In base a $place e alle tue date. Deseleziona ciò che non ti serve.';
  }

  @override
  String get checkIdeasNone => 'Tutte le idee sono già nella lista.';

  @override
  String get checkTasks => 'Attività';

  @override
  String get checkPacking => 'Valigia';

  @override
  String checkAddCount(int n) {
    return 'Aggiungi $n alla lista';
  }

  @override
  String get checkSomeone => 'Qualcuno del viaggio';

  @override
  String checkDaysLeft(int n) {
    return 'Mancano $n giorni';
  }

  @override
  String get checkFlyTomorrow => 'Si vola domani';

  @override
  String get checkFlyToday => 'Si vola oggi';

  @override
  String get checkStarted => 'Il viaggio è iniziato';

  @override
  String get checkTickFailed =>
      'La spunta non è stata salvata. Controlla la connessione e riprova.';

  @override
  String get checkTitle => 'Prima del viaggio';

  @override
  String get checkIdeas => 'Idee';

  @override
  String get checkItem => 'Oggetto';

  @override
  String get checkTask => 'Attività';

  @override
  String checkProgress(int done, int total, int packed, int toPack) {
    return 'Attività $done/$total · La mia valigia $packed/$toPack';
  }

  @override
  String checkTasksOf(int done, int total) {
    return 'Attività $done/$total';
  }

  @override
  String get checkNoTasks =>
      'Ancora nessuna attività. Puoi partire da una lista già pronta per la tua destinazione e le tue date, ed eliminare ciò che non ti serve.';

  @override
  String get checkMine => 'Mie';

  @override
  String get checkOpen => 'Aperte';

  @override
  String get checkEveryone => 'Tutti';

  @override
  String get checkAllDone => 'Tutto fatto, si può partire!';

  @override
  String checkLate(String date) {
    return 'In ritardo · scadeva il $date';
  }

  @override
  String checkDue(String date, String when) {
    return 'Entro il $date · $when';
  }

  @override
  String get checkAuto => 'Spuntata in automatico: c’è un hotel in Alloggi';

  @override
  String checkEachOf(int n, int total) {
    return 'Ogni persona · $n di $total';
  }

  @override
  String checkDoneBy(String name) {
    return 'Fatto · $name';
  }

  @override
  String get checkNoPacking =>
      'La lista della valigia è vuota. Ognuno spunta ciò che ha messo in valigia, quindi una lista basta per tutti.';

  @override
  String checkPackedOf(int n, int total) {
    return 'In valigia $n/$total';
  }

  @override
  String get checkOwnOnly => 'Ognuno spunta solo ciò che ha messo in valigia';

  @override
  String get checkLongPress =>
      'Tieni premuta una voce per modificarla o eliminarla';

  @override
  String get checkReady => 'pronto';

  @override
  String get checkReadyList => 'Lista già pronta';

  @override
  String get checkAddOwn => 'Aggiungi la mia';

  @override
  String get shareTitle => 'Condividi in un viaggio';

  @override
  String get shareNoTrips => 'Ancora nessun viaggio. Creane uno e riprova.';

  @override
  String get shareWhichTrip => 'Quale viaggio';

  @override
  String get shareNoLink =>
      'Non abbiamo trovato link in ciò che hai condiviso. Condividi un link a un video o a un articolo.';

  @override
  String get shareWillFind => 'Troveremo i luoghi che contiene';

  @override
  String get newSearchFailed =>
      'La ricerca non ha funzionato. Controlla la connessione e riprova.';

  @override
  String newNameTo(String places) {
    return 'Viaggio a $places';
  }

  @override
  String get newMoney => 'Valute';

  @override
  String get newLocalMoney => 'Valuta locale';

  @override
  String get newHomeMoney => 'La tua valuta';

  @override
  String newInviteFailed(String names) {
    return 'Il viaggio è stato creato, ma non siamo riusciti a invitare $names. Puoi riprovare dal viaggio.';
  }

  @override
  String get newFailed => 'Non siamo riusciti a creare il viaggio. Riprova.';

  @override
  String newStep(int n) {
    return '$n di 3';
  }

  @override
  String get newWhere => 'Dove vai?';

  @override
  String newRemove(String name) {
    return 'Rimuovi $name';
  }

  @override
  String get newCityHint => 'Una città, per esempio Parigi';

  @override
  String get newMoreCity => 'Un’altra città…';

  @override
  String get newName => 'Nome del viaggio';

  @override
  String get newSuggestion => 'Suggerimento';

  @override
  String get newPickMoney => 'Che valuta si usa lì? Scegli una valuta locale.';

  @override
  String newMoneyLine(String local, String home) {
    return 'Valuta locale $local · La tua valuta $home';
  }

  @override
  String get newNextWhen => 'Avanti: quando?';

  @override
  String get newPickDay => 'Scegli un giorno';

  @override
  String get newWhen => 'Quando?';

  @override
  String get newLeave => 'Partenza';

  @override
  String get newReturn => 'Ritorno';

  @override
  String newLength(String days, String nights) {
    return '$days, $nights';
  }

  @override
  String get newNextWho => 'Avanti: chi viene?';

  @override
  String get newWho => 'Chi viene?';

  @override
  String get newWhoHint =>
      'Inserisci l’email con cui la persona accede. Il viaggio le comparirà da solo.';

  @override
  String newBadMail(String mail) {
    return '“$mail” non sembra un indirizzo email.';
  }

  @override
  String get newSkip =>
      'Puoi anche saltare questo passaggio e invitare più tardi.';

  @override
  String get newPreview => 'Ecco come apparirà';

  @override
  String newWith(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'con altre $n persone',
      one: 'con un’altra persona',
    );
    return '$_temp0';
  }

  @override
  String get newCreating => 'Creazione…';

  @override
  String get newGo => 'Si parte';

  @override
  String get newPrevMonth => 'Mese precedente';

  @override
  String get newNextMonth => 'Mese successivo';

  @override
  String get stayDates => 'Check-in e check-out';

  @override
  String get stayNeedsName => 'L’hotel ha bisogno di un nome.';

  @override
  String get stayBadPrice => 'Il prezzo non sembra un numero.';

  @override
  String get staySaveFailed =>
      'L’hotel non è stato salvato. Controlla la connessione e riprova.';

  @override
  String get stayNew => 'Nuovo hotel';

  @override
  String get stayEdit => 'Modifica hotel';

  @override
  String get stayName => 'Nome dell’hotel o link di Google Maps';

  @override
  String get stayFind => 'Trova posizione';

  @override
  String get stayAddress => 'Indirizzo (come nella prenotazione)';

  @override
  String get stayCity => 'Città';

  @override
  String get stayDatesLabel => 'Date';

  @override
  String get stayConfirmation => 'Numero di conferma';

  @override
  String get stayProvider => 'Prenotato su (Booking, Airbnb…)';

  @override
  String get stayTotal => 'Prezzo totale';

  @override
  String get optional => 'Facoltativo';

  @override
  String get stayPaidHint =>
      'Un hotel pagato e con prezzo viene aggiunto anche alle spese.';

  @override
  String get stayMore => 'Altri dettagli: orari, telefono, cancellazione, note';

  @override
  String get stayInFrom => 'Check-in dalle';

  @override
  String get stayOutBy => 'Check-out entro';

  @override
  String get stayCancelBy => 'Cancellazione gratuita fino al';

  @override
  String get phone => 'Telefono';

  @override
  String get stayLink => 'Link della prenotazione';

  @override
  String get stayNotes =>
      'Note: codice della cassaforte, colazione, parcheggio…';

  @override
  String get stayAdd => 'Aggiungi hotel';

  @override
  String get notEntered => 'Non indicato';

  @override
  String get staysTitle => 'Alloggi';

  @override
  String get stayHotel => 'Hotel';

  @override
  String get stayNoCity => 'Nessuna città';

  @override
  String stayDocTitle(String name) {
    return 'Conferma della prenotazione · $name';
  }

  @override
  String get stayTransitNights => 'Notti in viaggio';

  @override
  String get stayTransitNight => 'Notte in viaggio';

  @override
  String get stayDeleteBody => 'La spesa e i documenti collegati restano.';

  @override
  String stayCovered(int n, int total) {
    return '$n di $total coperte';
  }

  @override
  String stayMissing(String date) {
    return 'Nessun alloggio per la notte di $date';
  }

  @override
  String get stayAddThisNight => '+ Hotel per questa notte';

  @override
  String get stayThisTransit => 'In viaggio quella notte';

  @override
  String stayDouble(String dates) {
    return 'Due hotel nella stessa notte: $dates. Controlla che non sia una doppia prenotazione.';
  }

  @override
  String get stayNone => 'Nulla';

  @override
  String stayNoneOn(String date) {
    return '$date, nessun alloggio';
  }

  @override
  String get stayOnWay => 'In viaggio';

  @override
  String get stayEmpty => 'Ancora nessun hotel';

  @override
  String get stayEmptyHint =>
      'Aggiungi ogni hotel prenotato: date, indirizzo e numero di conferma. Comparirà nel programma, sulla mappa e nelle spese.';

  @override
  String get stayFirst => '+ Primo hotel';

  @override
  String get stayCheckIn => 'Check-in';

  @override
  String get stayCheckOut => 'Check-out';

  @override
  String get stayOpenMaps => 'Apri in mappe';

  @override
  String get stayTapCopy => 'Conferma · tocca per copiare';

  @override
  String get stayPrice => 'Prezzo';

  @override
  String stayCancelUntil(String date) {
    return 'Cancellazione gratuita fino al $date';
  }

  @override
  String get stayPayThere =>
      'Si paga sul posto. Una volta pagato, va nelle spese.';

  @override
  String get stayUpload => 'Carica conferma';

  @override
  String get stayBooking => 'Prenotazione';

  @override
  String get stayInExpenses => 'Nelle spese ✓';

  @override
  String get expNeedsAmount => 'Inserisci un importo.';

  @override
  String get expOffline =>
      'Nessuna connessione. La spesa è sul telefono e verrà salvata quando torni online.';

  @override
  String get expSaveFailed =>
      'La spesa non è stata salvata. Controlla la connessione e riprova.';

  @override
  String get expDeleteFailed =>
      'Eliminazione non riuscita. Controlla la connessione e riprova.';

  @override
  String get expNew => 'Nuova spesa';

  @override
  String get expEdit => 'Modifica spesa';

  @override
  String expRate(String currency, String rate, String home) {
    return 'Cambio salvato: 1 $currency = $rate $home';
  }

  @override
  String get expWhat => 'Per cosa';

  @override
  String get expDescription => 'Descrizione (facoltativo)';

  @override
  String get expWhoPaid => 'Chi ha pagato';

  @override
  String get expWhen => 'Quando';

  @override
  String get expNoLink => 'Non collegata al programma';

  @override
  String get expShared => 'Spesa condivisa';

  @override
  String get expSharedHint => 'Divisa a metà';

  @override
  String get expPersonalHint => 'Personale: non entra nei conti comuni';

  @override
  String get add => 'Aggiungi';

  @override
  String get expDeleteYes => 'Sì, elimina';

  @override
  String get expDelete => 'Elimina spesa';

  @override
  String get expNameFailed =>
      'Il nome non è stato salvato. Controlla la connessione.';

  @override
  String get expSummary => 'Riepilogo';

  @override
  String get expWhoOwes => 'Chi deve a chi';

  @override
  String get expNeedTwo => 'Servono due persone nel viaggio.';

  @override
  String get expEven => 'Conti in pari 🎉';

  @override
  String get expSplitNote =>
      'Le spese condivise si dividono a metà. Quelle personali non contano.';

  @override
  String expPersonalPart(String amount) {
    return 'di cui $amount personali';
  }

  @override
  String get expByCategory => 'Per categoria';

  @override
  String get expNoneYet => 'Ancora nessuna spesa.';

  @override
  String get expMyName => 'Il mio nome nella lista';

  @override
  String get expNameHint => 'Per esempio: Alex';

  @override
  String get expPartner => 'Compagnia di viaggio';

  @override
  String get expTitle => 'Spese';

  @override
  String get expSummaryButton => 'Riepilogo';

  @override
  String get expOne => 'Spesa';

  @override
  String get expEmpty =>
      'Ancora nessuna spesa.\nTocca “Spesa” per aggiungere la prima.';

  @override
  String expTodayOn(String date) {
    return 'Oggi · $date';
  }

  @override
  String expYesterdayOn(String date) {
    return 'Ieri · $date';
  }

  @override
  String get expTotal => 'Totale finora';

  @override
  String expCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n spese',
      one: '1 spesa',
    );
    return '$_temp0';
  }

  @override
  String get expPersonal => 'Personale';

  @override
  String get expWaiting => 'Sul telefono, verrà salvata quando sarai online';

  @override
  String expPaidBy(String name) {
    return 'Ha pagato: $name';
  }

  @override
  String get notifTestSent => 'Inviata! Guarda il telefono';

  @override
  String get notifTitle => 'Notifiche';

  @override
  String get notifTripFailed => 'Non siamo riusciti a caricare il viaggio';

  @override
  String get notifThisTrip => 'Conto alla rovescia per questo viaggio';

  @override
  String get notifPast => 'Già passato';

  @override
  String get notifHint =>
      'Le notifiche seguono l’ora del telefono e si aggiornano ogni volta che apri l’app, anche se le date del viaggio cambiano.';

  @override
  String get notifTest => 'Inviami una notifica di prova';

  @override
  String get notifNextTrip => 'Prossimo viaggio';

  @override
  String get notifTrip => 'Il viaggio';

  @override
  String notifDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'giorni',
      one: 'giorno',
    );
    return '$_temp0';
  }

  @override
  String get notifBlocked =>
      'Le notifiche di questa app sono disattivate sul telefono.';

  @override
  String get notifTurnOn => 'Attiva';

  @override
  String get notifChannel => 'Conto alla rovescia';

  @override
  String get notifChannelHint =>
      'Promemoria una settimana, 3 giorni e un giorno prima del viaggio, e la mattina della partenza';

  @override
  String get notifMute => 'Silenzia questo viaggio';

  @override
  String get remWeek => 'Una settimana prima';

  @override
  String get remThreeDays => '3 giorni prima';

  @override
  String get remDayBefore => 'Il giorno prima';

  @override
  String get remTripDay => 'Il giorno della partenza';

  @override
  String get remWeekWhat => 'Attività aperte';

  @override
  String get remThreeDaysWhat => 'A che punto è la valigia';

  @override
  String get remDayBeforeWhat => 'Meteo e documenti';

  @override
  String get remTripDayWhat => 'Il programma del giorno';

  @override
  String get remSkyClear => 'cielo sereno';

  @override
  String get remSkyPartly => 'poco nuvoloso';

  @override
  String get remSkyCloudy => 'nuvoloso';

  @override
  String get remSkyFog => 'nebbia';

  @override
  String get remSkyDrizzle => 'pioviggine';

  @override
  String get remSkyLightRain => 'pioggia leggera';

  @override
  String get remSkyRain => 'pioggia';

  @override
  String get remSkySnow => 'neve';

  @override
  String get remSkyStorm => 'temporali';

  @override
  String get remSkyMixed => 'tempo variabile';

  @override
  String get remOpenList => 'Apri la lista';

  @override
  String get remOpenPacking => 'Valigia';

  @override
  String get remOpenStays => 'Alloggi';

  @override
  String get remOpenDocuments => 'Documenti';

  @override
  String get remOpenToday => 'Programma di oggi';

  @override
  String remWeekTitle(String place) {
    return '$place tra una settimana';
  }

  @override
  String remWeekTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Restano $n attività nella lista prima del viaggio.',
      one: 'Resta 1 attività nella lista prima del viaggio.',
      zero: 'Tutte le attività della lista sono completate. Ottimo lavoro!',
    );
    return '$_temp0';
  }

  @override
  String get remWeekNoStay =>
      'Non c’è ancora un alloggio. È ora di prenotare un hotel.';

  @override
  String get remWeekOther =>
      'È ora di sistemare quello che manca prima del viaggio.';

  @override
  String get remPackTitle => '3 giorni al volo, è ora di fare la valigia';

  @override
  String get remPackAll => 'Tutto ciò che è nella tua lista è in valigia.';

  @override
  String remPackSome(int n, int total) {
    return 'Hai messo in valigia $n cose su $total.';
  }

  @override
  String get remPackOther => 'È ora di tirare fuori la valigia.';

  @override
  String get remFlyTitle => 'Domani si vola!';

  @override
  String remFlyWeather(String place, int min, int max, String sky) {
    return '$place domani: $min°–$max°, $sky.';
  }

  @override
  String get remFlyCheckDocs =>
      'Tieni a portata di mano passaporti e carte d’imbarco.';

  @override
  String remFlyDocs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n documenti sono salvati in Documenti, anche senza rete.',
      one: '1 documento è salvato in Documenti, anche senza rete.',
      zero: 'Salva le carte d’imbarco e i passaporti in Documenti.',
    );
    return '$_temp0';
  }

  @override
  String get remDayTitle => 'Oggi è il gran giorno';

  @override
  String remDayFirst(String name, String time) {
    return '$name alle $time.';
  }

  @override
  String remDayCheckIn(String name) {
    return 'Check-in: $name.';
  }

  @override
  String remDayCheckInFrom(String name, String time) {
    return 'Check-in: $name, dalle $time.';
  }

  @override
  String remDayThen(String name, String time) {
    return 'Poi: $name alle $time.';
  }

  @override
  String get remDayOther =>
      'Buon viaggio! Il programma di oggi ti aspetta nell’app.';

  @override
  String distMeters(int n) {
    return '$n m';
  }

  @override
  String distKm(String n) {
    return '$n km';
  }

  @override
  String get timelineTitle => 'Cronologia';

  @override
  String get timelineEmpty =>
      'Ancora niente in programma. Aggiungi e ordina nella scheda Programma.';

  @override
  String get timelineFreeDay => 'Giornata libera';

  @override
  String get timelineAnytime => 'A qualsiasi ora';

  @override
  String timelineItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n voci',
      one: '1 voce',
    );
    return '$_temp0';
  }

  @override
  String get timelineDeletedPlace => 'Luogo eliminato';

  @override
  String timelineWalk(int n, String distance) {
    return 'Circa $n min a piedi · $distance';
  }

  @override
  String timelineTransit(int n, String distance) {
    return 'Circa $n min con i mezzi · $distance';
  }

  @override
  String get timelineTight => ' · tempi stretti';

  @override
  String timelineFree(String time) {
    return 'Tempo libero: $time';
  }

  @override
  String get docPickFile => 'Scegli un file.';

  @override
  String get docNeedsName => 'Dai un nome al documento.';

  @override
  String get docUploadFailed =>
      'Caricamento non riuscito. Controlla la connessione e riprova.';

  @override
  String get docNew => 'Nuovo documento';

  @override
  String get docChoose => 'Scegli un file';

  @override
  String get docTypes => 'PDF o immagine, fino a 20 MB';

  @override
  String get docReplace => 'tocca di nuovo per sostituirlo';

  @override
  String get docName => 'Nome del documento, per esempio: Volo di andata';

  @override
  String get docType => 'Tipo';

  @override
  String get docWhichDay => 'Che giorno';

  @override
  String get docNoDate => 'Nessuna data';

  @override
  String get docOnPhone => 'Salvato sul telefono';

  @override
  String get docKeep => 'Tieni sul telefono';

  @override
  String get docOnPhoneHint => 'Si apre senza rete, sul telefono di tutti';

  @override
  String get docSensitive => 'Documento riservato';

  @override
  String get docSensitiveHint => 'Nascosto finché non tocchi “Mostra”';

  @override
  String get docUploading => 'Caricamento…';

  @override
  String get docUpload => 'Carica';

  @override
  String get docsTitle => 'Documenti';

  @override
  String get docsEmpty =>
      'Carte d’imbarco, conferme di prenotazione, assicurazione e passaporti in un unico posto.\nPuoi tenere qualsiasi documento sul telefono per usarlo senza rete.';

  @override
  String get docOpenPass => 'Apri carta d’imbarco';

  @override
  String get docOpenDoc => 'Apri documento';

  @override
  String docProtected(String title) {
    return '$title · protetto';
  }

  @override
  String get docOpensAfter => 'Si apre dopo la tua conferma';

  @override
  String get docOpenFailed =>
      'Non siamo riusciti ad aprire il documento. Riprova.';

  @override
  String get docChangeFailed =>
      'La modifica non è stata salvata. Controlla la connessione.';

  @override
  String get docDeleteFailed =>
      'Eliminazione non riuscita. Controlla la connessione.';

  @override
  String get docShowSensitive => 'Documento riservato · Mostra';

  @override
  String get open => 'Apri';

  @override
  String get docKept => 'Si apre senza rete';

  @override
  String get docKeeping => 'Salvataggio sul telefono di tutti…';

  @override
  String get docWillKeep => 'Verrà salvato sul telefono di tutti';

  @override
  String get docDeleteForever => 'Elimina per sempre';

  @override
  String get docDelete => 'Elimina documento';

  @override
  String get settingsPrivacy => 'Privacy e account';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get privacyPolicyHint => 'Che cosa viene conservato e chi lo riceve';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountHint =>
      'Il tuo account, i tuoi viaggi e i tuoi documenti';

  @override
  String get deleteAccountShared => 'Viaggi condivisi che organizzi';

  @override
  String deleteAccountPeople(int count) {
    return '$count viaggiatori';
  }

  @override
  String get deleteAccountKeepTrip => 'Continua senza di me';

  @override
  String get deleteAccountDropTrip => 'Elimina per tutti';

  @override
  String get deleteAccountDropHint =>
      'Anche gli altri viaggiatori lo perdono, per sempre';

  @override
  String deleteAccountHeir(String name) {
    return 'Lo organizzerà $name';
  }

  @override
  String get deleteAccountChange => 'Cambia';

  @override
  String deleteAccountPickHeir(String trip) {
    return 'Chi organizzerà $trip?';
  }

  @override
  String get deleteAccountGone => 'Eliminato per sempre';

  @override
  String get deleteAccountGoneAccount => 'Il tuo account';

  @override
  String deleteAccountGoneTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viaggi solo tuoi',
      one: '1 viaggio solo tuo',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountGoneDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documenti caricati da te',
      one: '1 documento caricato da te',
    );
    return '$_temp0';
  }

  @override
  String get listComma => ', ';

  @override
  String get deleteAccountStays =>
      'Resta nei viaggi condivisi, senza il tuo nome';

  @override
  String get deleteAccountStaysBody => 'Luoghi, programma, alloggi e spese';

  @override
  String get deleteAccountContinue => 'Continua per eliminare';

  @override
  String get deleteAccountTitle => 'Eliminare il tuo account?';

  @override
  String get deleteAccountBody => 'Succede subito e non si può annullare.';

  @override
  String get deleteAccountForever => 'Elimina per sempre';

  @override
  String get deleteAccountBusy => 'Eliminazione del tuo account';

  @override
  String get deleteAccountDone => 'Il tuo account è stato eliminato.';

  @override
  String get deleteAccountDoneApple =>
      'Il tuo account è stato eliminato. Per rimuovere l’app anche dal tuo account Apple: Impostazioni dell’iPhone, il tuo nome, Accedi con Apple.';

  @override
  String get deleteAccountFailed =>
      'Il tuo account non è stato eliminato del tutto. Riprova.';

  @override
  String get deleteAccountOutdated =>
      'I viaggiatori di uno dei tuoi viaggi sono cambiati. Controlla le tue scelte e riprova.';

  @override
  String get travelerDeleted => 'Non più in viaggio';

  @override
  String get inviteHeading => 'Inviti';

  @override
  String get inviteWaitingTitle => 'Hai un invito';

  @override
  String get inviteWaiting => 'Ti aspetta un invito a un viaggio';

  @override
  String get inviteOwnTrip => 'Oppure inizia il tuo viaggio';

  @override
  String get inviteLabel => 'Invito a un viaggio';

  @override
  String inviteFrom(String name) {
    return 'Invito da $name';
  }

  @override
  String inviteToTrip(String trip) {
    return 'Invito a $trip';
  }

  @override
  String get inviteJoin => 'Partecipa';

  @override
  String get inviteJoinTrip => 'Partecipa al viaggio';

  @override
  String get inviteDecline => 'No, grazie';

  @override
  String get inviteReport => 'Segnala o blocca';

  @override
  String get inviteWhatOpens =>
      'Se partecipi, puoi vedere e modificare programma, luoghi, spese e documenti.';

  @override
  String get inviteWhatTheySee =>
      'Gli altri viaggiatori vedranno il tuo nome e la tua email.';

  @override
  String get inviteBlockedThere =>
      'In questo viaggio c’è una persona che hai bloccato.';

  @override
  String inviteJoined(String trip) {
    return '$trip è ora tra i tuoi viaggi';
  }

  @override
  String get inviteDeclined => 'Invito rifiutato';

  @override
  String travelersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n viaggiatori',
      one: '1 viaggiatore',
    );
    return '$_temp0';
  }

  @override
  String get travelerInviteWaits => 'In attesa di risposta';

  @override
  String get travelerInviteDeclined => 'Rifiutato';

  @override
  String travelersInvitedAgain(String name) {
    return '$name tornerà quando accetterà l’invito';
  }

  @override
  String get travelersYouBlocked =>
      'Hai bloccato questa persona. Per invitarla, prima sbloccala in Impostazioni.';

  @override
  String reportName(String name) {
    return 'Segnala $name';
  }

  @override
  String get reportContent => 'Segnala';

  @override
  String get reportTitle => 'Che cosa non va?';

  @override
  String get reportPrivate =>
      'La segnalazione arriva solo al team di Tripalm. Gli altri viaggiatori non la vedranno.';

  @override
  String get reportSpam => 'Spam o truffa';

  @override
  String get reportHarassment => 'Molestie o minacce';

  @override
  String get reportOffensive => 'Contenuti sessuali o offensivi';

  @override
  String get reportImpersonation => 'Si spaccia per un’altra persona';

  @override
  String get reportOther => 'Altro';

  @override
  String get reportDetails => 'Altri dettagli (facoltativo)';

  @override
  String get reportSend => 'Invia segnalazione';

  @override
  String get reportFailed =>
      'La segnalazione non è stata inviata. Controlla la connessione e riprova.';

  @override
  String get reportSent => 'Grazie, la segnalazione è stata inviata';

  @override
  String get reportSentBody =>
      'La esamineremo presto. I contenuti che violano le regole vengono rimossi, e chi le viola può perdere l’account.';

  @override
  String get reportDone => 'Fine';

  @override
  String get block => 'Blocca';

  @override
  String blockName(String name) {
    return 'Blocca $name';
  }

  @override
  String get blockNameHint => 'Nessun nuovo invito tra voi';

  @override
  String blockTitle(String name) {
    return 'Bloccare $name?';
  }

  @override
  String get blockInvites =>
      'Nessun nuovo invito tra voi, in nessuna direzione.';

  @override
  String get blockSilent => 'La persona non viene avvisata.';

  @override
  String get blockTrips => 'E i viaggi che condividete?';

  @override
  String get blockTripMine => 'Lo organizzi tu';

  @override
  String blockTripOf(String name) {
    return 'Lo organizza $name';
  }

  @override
  String blockRemove(String name) {
    return 'Rimuovi $name';
  }

  @override
  String get blockKeep => 'Mantieni';

  @override
  String get blockLeave => 'Abbandona';

  @override
  String get blockStay => 'Resta';

  @override
  String blockDone(String name) {
    return 'Hai bloccato $name';
  }

  @override
  String get blockedPeople => 'Persone che hai bloccato';

  @override
  String get blockedPeopleHint => 'E come sbloccarle';

  @override
  String get blockedNone =>
      'Non hai bloccato nessuno. Puoi bloccare qualcuno da un invito o dai suoi dettagli nella lista dei viaggiatori.';

  @override
  String blockedSince(String date) {
    return 'Blocco dal $date';
  }

  @override
  String get unblock => 'Sblocca';

  @override
  String get terms => 'Termini di utilizzo';

  @override
  String get termsHint => 'Le regole dell’app';

  @override
  String get termsTitle => 'Qualche regola\nprima di partire';

  @override
  String get termsKnown => 'Invita solo persone che conosci.';

  @override
  String get termsRespect =>
      'Niente molestie, minacce, odio o contenuti sessuali.';

  @override
  String get termsOwn => 'Aggiungi solo ciò che hai il diritto di condividere.';

  @override
  String get termsReport =>
      'Puoi segnalare contenuti e bloccare persone. Chi viola le regole può perdere l’account.';

  @override
  String get termsAgree => 'Accetta e continua';

  @override
  String termsAgreeNote(String button) {
    return 'Toccando “$button” accetti i termini di utilizzo. Leggi anche l’informativa sulla privacy.';
  }
}
