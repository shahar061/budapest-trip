// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Tripalm';

  @override
  String get signInPitch =>
      'Todos los planes, lugares y gastos de tu viaje, en tu bolsillo. Incluso sin conexión.';

  @override
  String signInMissingConfig(String names) {
    return 'Faltan ajustes de compilación: $names';
  }

  @override
  String get signInApple => 'Continuar con Apple';

  @override
  String get signInGoogle => 'Continuar con Google';

  @override
  String get signInReviewer => 'Acceso para revisores de las tiendas de apps';

  @override
  String get signInEmail => 'Correo electrónico';

  @override
  String get signInPassword => 'Contraseña';

  @override
  String get signInSubmit => 'Iniciar sesión';

  @override
  String get signInInvitedOnly =>
      'Solo quienes están invitados a un viaje pueden verlo';

  @override
  String signInFailed(String message) {
    return 'No se pudo iniciar sesión: $message';
  }

  @override
  String get tripsComing => 'Próximos';

  @override
  String get tripsPast => 'Anteriores';

  @override
  String get newTrip => 'Nuevo viaje';

  @override
  String get myAccount => 'Mi cuenta';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get photoCredit => 'Foto';

  @override
  String get anotherPhoto => 'Otra foto';

  @override
  String get countdownNow => 'De viaje ahora';

  @override
  String countdownDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltan $days días',
      one: 'Sales mañana',
    );
    return '$_temp0';
  }

  @override
  String get noTripsTitle => 'Aún no hay viajes';

  @override
  String get noTripsBody =>
      '¿Planeas una escapada? Crea un viaje e invita a quienes te acompañen. Todo se mantiene sincronizado para todos.';

  @override
  String get waitingInviteTitle => '¿Esperas una invitación?';

  @override
  String get waitingInviteBody =>
      'Cuando alguien invite el correo con el que iniciaste sesión, la invitación aparecerá aquí. Desliza hacia abajo para actualizar.';

  @override
  String get tabToday => 'Plan';

  @override
  String get tabPool => 'Lugares';

  @override
  String get tabMap => 'Mapa';

  @override
  String get tabMore => 'Más';

  @override
  String get addToPool => 'Añadir a la colección';

  @override
  String get addLink => 'Un enlace de TikTok, Instagram o un artículo';

  @override
  String get addPlace => 'Un lugar nuevo';

  @override
  String get offlineBanner =>
      'Sin conexión. Se muestra lo guardado en el teléfono; los gastos nuevos se guardarán cuando vuelvas a tener conexión.';

  @override
  String get moreChecklist => 'Antes del viaje';

  @override
  String get moreImports => 'Importaciones';

  @override
  String get moreStays => 'Alojamiento';

  @override
  String get moreTimeline => 'Cronología';

  @override
  String get moreExpenses => 'Gastos';

  @override
  String get moreDocuments => 'Documentos';

  @override
  String get moreNotifications => 'Notificaciones';

  @override
  String get moreSwitchTrip => 'Cambiar de viaje';

  @override
  String get settings => 'Ajustes';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageHint =>
      'Se aplica a la app y al sitio web en todos tus dispositivos.';

  @override
  String get settingsLanguageAuto => 'Como mi dispositivo';

  @override
  String get settingsSaveFailed =>
      'Aún no se guardó en tu cuenta. Se reintentará cuando tengas conexión.';

  @override
  String get deleteTrip => 'Eliminar viaje';

  @override
  String get deleteTripHint => 'Puedes restaurarlo durante 30 días';

  @override
  String deleteTripTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get deleteTripBody =>
      'Desaparecerá para ti y para todas las personas invitadas. Puedes restaurarlo desde “Eliminados recientemente” durante 30 días. Después se eliminará para siempre, con sus documentos y videos.';

  @override
  String get leaveTrip => 'Salir del viaje';

  @override
  String get leaveTripHint => 'El viaje sigue para los demás';

  @override
  String leaveTripTitle(String name) {
    return '¿Salir de $name?';
  }

  @override
  String get leaveTripBody =>
      'El viaje queda igual para los demás. Para volver, alguien del viaje tendrá que invitarte de nuevo.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get undo => 'Deshacer';

  @override
  String tripDeleted(String name) {
    return 'Se eliminó “$name”';
  }

  @override
  String tripLeft(String name) {
    return 'Saliste de “$name”';
  }

  @override
  String get tripRemoveFailed =>
      'No funcionó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get recentlyDeleted => 'Eliminados recientemente';

  @override
  String recentlyDeletedCount(int count) {
    return 'Eliminados recientemente ($count)';
  }

  @override
  String get recentlyDeletedIntro =>
      'Los viajes que eliminas se quedan aquí 30 días. Al restaurarlo, el viaje vuelve para todos los que estaban en él, con todo lo que tenía.';

  @override
  String get recentlyDeletedEmpty =>
      'No hay nada aquí. Los viajes eliminados aparecen aquí durante 30 días.';

  @override
  String get recentlyDeletedCreatorOnly =>
      'Solo quien creó un viaje lo ve aquí y puede restaurarlo.';

  @override
  String get restore => 'Restaurar';

  @override
  String deletedAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Eliminado hace $days días',
      one: 'Eliminado ayer',
      zero: 'Eliminado hoy',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quedan $days días',
      one: 'Queda 1 día',
    );
    return '$_temp0';
  }

  @override
  String get tabHome => 'Viaje';

  @override
  String get homeMorning => '¡Buenos días!';

  @override
  String get homeEvening => 'Buenas noches';

  @override
  String get homeSetOff => '¡En marcha!';

  @override
  String homeDayIn(String day, String city) {
    return '$day en $city';
  }

  @override
  String homeDayOf(int n, int total) {
    return 'Día $n de $total';
  }

  @override
  String homeNowUntil(String time) {
    return 'Ahora · hasta las $time';
  }

  @override
  String get homeNow => 'Ahora';

  @override
  String homeNextAt(String time) {
    return 'A continuación · $time';
  }

  @override
  String homeFirstAt(String time) {
    return 'Primera parada · $time';
  }

  @override
  String get homeNextAnytime => 'Lo siguiente en la lista';

  @override
  String get homeAnytime => 'A cualquier hora';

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
    return 'Quedan $time';
  }

  @override
  String homeIn(String time) {
    return 'En $time';
  }

  @override
  String homeWalk(int n) {
    return 'Unos $n min a pie';
  }

  @override
  String homeRide(int n) {
    return 'Unos $n min en transporte público';
  }

  @override
  String get homeNavigate => 'Cómo llegar';

  @override
  String homeNavigateTo(String place) {
    return 'Cómo llegar a $place';
  }

  @override
  String get homeDone => 'Listo aquí';

  @override
  String homeMarkedDone(String stop) {
    return '“$stop” se marcó como hecho';
  }

  @override
  String get homeDetails => 'Detalles';

  @override
  String get homeLater => 'Más tarde hoy';

  @override
  String get homeFullPlan => 'Plan completo';

  @override
  String homeMoreStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'y $n paradas más',
      one: 'y 1 parada más',
    );
    return '$_temp0';
  }

  @override
  String get homeDocsToday => 'Documentos para hoy';

  @override
  String get homeAllDocs => 'Todos los documentos';

  @override
  String get homeSpentToday => 'Gastado hoy';

  @override
  String get homeAddExpense => 'Añadir gasto';

  @override
  String homeAbout(String amount) {
    return 'Aprox. $amount';
  }

  @override
  String get homeTonight => 'Esta noche';

  @override
  String get homeNoHotel => 'Sin alojamiento';

  @override
  String get homeAddHotel => 'Añadir un hotel';

  @override
  String get homeBackToHotel => 'Volver al hotel';

  @override
  String get homeCall => 'Llamar';

  @override
  String get homeDayDone => 'Eso es todo por hoy';

  @override
  String get homeDayDoneHint => 'Ya completaste todas las paradas de hoy';

  @override
  String get homeFreeDay => 'Un día libre';

  @override
  String homeFreeDayHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares esperan en la colección',
      one: '1 lugar espera en la colección',
      zero: 'Añade algunos lugares al plan',
    );
    return '$_temp0';
  }

  @override
  String get homeOpenPool => 'Abrir la colección';

  @override
  String homeTomorrow(String day) {
    return 'Mañana, $day';
  }

  @override
  String get homeTomorrowFree => 'Mañana sigue libre';

  @override
  String get homeBefore => 'Antes del viaje';

  @override
  String get homeMissing => 'Aún falta';

  @override
  String homeNoBed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n noches sin alojamiento',
      one: '1 noche sin alojamiento',
    );
    return '$_temp0';
  }

  @override
  String homeEmptyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días siguen vacíos',
      one: '1 día sigue vacío',
    );
    return '$_temp0';
  }

  @override
  String get homeAdd => 'Añadir';

  @override
  String get homePlan => 'Planificar';

  @override
  String get homePlannedDays => 'Días planificados';

  @override
  String homeOf(int n, int total) {
    return '$n de $total';
  }

  @override
  String get homeToPlan => 'Abrir el plan';

  @override
  String get homeDocs => 'Documentos';

  @override
  String homeDocsSaved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n guardados',
      one: '1 guardado',
      zero: 'Aún ninguno',
    );
    return '$_temp0';
  }

  @override
  String homeOffline(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sin conexión',
      zero: 'Ninguno sin conexión',
    );
    return '$_temp0';
  }

  @override
  String get homeAfterTitle => '¡Qué viaje!';

  @override
  String homeDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get homeStops => 'paradas';

  @override
  String get homeDays => 'días';

  @override
  String get homeExpenses => 'gastos';

  @override
  String get homeSettle => 'Saldar cuentas';

  @override
  String homeOwes(String from, String to) {
    return 'Paga: $from · Recibe: $to';
  }

  @override
  String get homeEven => 'Cuentas saldadas, nadie debe nada';

  @override
  String get homeSpentTotal => 'Gasto total';

  @override
  String get homeAllExpenses => 'Todos los gastos';

  @override
  String get homeMissed => 'Quedó pendiente';

  @override
  String homeMissedHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares se quedaron en la colección para la próxima',
      one: '1 lugar se quedó en la colección para la próxima',
    );
    return '$_temp0';
  }

  @override
  String get homeWhereNext => '¿Cuál es el próximo destino?';

  @override
  String get homeStartList => 'Haz una lista para antes del viaje';

  @override
  String get homeAllTasksDone => 'Todas las tareas están hechas';

  @override
  String get homeNextTask => 'Próxima tarea';

  @override
  String homeDue(String date) {
    return 'Antes del $date';
  }

  @override
  String get homeTaskDone => 'Hecho';

  @override
  String get homeStart => 'Empezar';

  @override
  String get homeWholeList => 'Ver lista';

  @override
  String get homeSaveFailed =>
      'No se guardó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get noteFree => 'Nota libre';

  @override
  String get noteNew => 'Nota nueva';

  @override
  String get noteEdit => 'Editar nota';

  @override
  String get noteText => '¿Cuál es el plan?';

  @override
  String get noteHint => 'Por ejemplo: compras por el centro';

  @override
  String get noteDay => '¿Qué día?';

  @override
  String get noteWhen => '¿Cuándo?';

  @override
  String get noteNoTime => 'Sin hora';

  @override
  String get noteFrom => 'Desde';

  @override
  String get noteTo => 'Hasta (opcional)';

  @override
  String get noteDetails => 'Detalles (opcional)';

  @override
  String noteAdd(int day) {
    return 'Añadir al día $day';
  }

  @override
  String get noteSave => 'Guardar';

  @override
  String get noteSaving => 'Guardando…';

  @override
  String get noteDelete => 'Eliminar';

  @override
  String get noteNeedsText => 'Escribe algo primero.';

  @override
  String get noteBadEnd => 'La hora de fin debe ser posterior a la de inicio.';

  @override
  String get noteFailed =>
      'La nota no se guardó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get noteDeleteFailed =>
      'La nota no se eliminó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String noteDayChip(int day, String date) {
    return 'Día $day · $date';
  }

  @override
  String get travelers => 'Viajeros';

  @override
  String travelersOnTrip(int n) {
    return 'En el viaje ($n)';
  }

  @override
  String get travelersInvited => 'Invitaciones enviadas';

  @override
  String get travelersFormer => 'Antes en el viaje';

  @override
  String travelerMe(String name) {
    return '$name (yo)';
  }

  @override
  String get travelerNoName => 'Sin nombre';

  @override
  String get travelerOrganizer => 'Organiza el viaje';

  @override
  String get travelerCompanion => 'Puede editar e invitar';

  @override
  String get travelerSince => 'Desde';

  @override
  String get travelerPaid => 'Pagado';

  @override
  String get travelerTasks => 'Tareas';

  @override
  String get travelerRename => 'Cambiar el nombre en este viaje';

  @override
  String get travelerRenameTitle => '¿Qué nombre mostrar?';

  @override
  String get travelerSave => 'Guardar';

  @override
  String get travelerHandOver => 'Pasar la organización del viaje';

  @override
  String travelerHandOverTitle(String name) {
    return '¿Pasar la organización a $name?';
  }

  @override
  String get travelerHandOverBody =>
      'Solo quien organiza el viaje puede quitar viajeros y eliminar el viaje. No podrás recuperar el rol por tu cuenta.';

  @override
  String travelerHandedOver(String name) {
    return 'Ahora $name organiza el viaje';
  }

  @override
  String get travelerRemove => 'Quitar del viaje';

  @override
  String travelerRemoveTitle(String name) {
    return '¿Quitar a $name del viaje?';
  }

  @override
  String travelerRemoveAccess(String name) {
    return 'El viaje desaparece del teléfono de $name, sin ninguna notificación.';
  }

  @override
  String get travelerRemoveKeeps =>
      'Los lugares, documentos y gastos que añadió se quedan en el viaje.';

  @override
  String travelerRemoveTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tareas pendientes vuelven a quedar libres para cualquiera.',
      one: 'Una tarea pendiente vuelve a quedar libre para cualquiera.',
    );
    return '$_temp0';
  }

  @override
  String get travelerOpenBalance => 'Saldo pendiente';

  @override
  String get travelerOpenBalanceHint =>
      'Seguirá en el resumen de gastos después de quitar a la persona.';

  @override
  String travelerRemoved(String name) {
    return '$name ya no está en el viaje';
  }

  @override
  String get travelerBringBack => 'Volver a incluir';

  @override
  String get travelerFormerHint => 'Sus gastos y lugares siguen aquí';

  @override
  String get travelerOnlyOrganizer =>
      'Solo quien organiza el viaje puede quitar viajeros.';

  @override
  String get travelerOrganizerLeaves =>
      'Para salir del viaje, primero pasa la organización a otra persona.';

  @override
  String get travelersAdd => 'Añadir viajeros';

  @override
  String get travelersAddMail => 'Invitar por correo';

  @override
  String get travelersAddHint =>
      'El correo con el que inicia sesión. La invitación esperará su respuesta en la app.';

  @override
  String get travelersAddTell =>
      'La app no envía ningún correo, así que avísale tú.';

  @override
  String get travelersInvite => 'Invitar';

  @override
  String get travelersBadMail => 'Eso no parece un correo electrónico.';

  @override
  String get travelersAlready => 'Ese correo ya está en el viaje.';

  @override
  String get travelersBlocked =>
      'Quien organiza el viaje quitó a esta persona, y solo quien lo organiza puede volver a incluirla.';

  @override
  String get travelersInviteSaved => 'Invitación guardada';

  @override
  String get travelersInviteCanceled => 'Invitación cancelada';

  @override
  String get travelersFailed =>
      'No se guardó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get nameNotAllowed =>
      'Este nombre contiene una palabra ofensiva. Elige otro.';

  @override
  String travelersSee(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n viajeros, abrir la lista',
      one: '1 viajero, abrir la lista',
    );
    return '$_temp0';
  }

  @override
  String get tripGone => 'Ya no tienes acceso a este viaje';

  @override
  String homeLeaveAt(String time) {
    return 'Sal a las $time';
  }

  @override
  String get homeLeaveNow => 'Hora de salir';

  @override
  String homeWalkExact(int n) {
    return '$n min a pie';
  }

  @override
  String homeDriveExact(int n) {
    return '$n min en auto';
  }

  @override
  String homeLines(int n, String lines) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Líneas $lines',
      one: 'Línea $lines',
    );
    return '$_temp0';
  }

  @override
  String get wxClear => 'Despejado';

  @override
  String get wxPartly => 'Parcialmente nublado';

  @override
  String get wxCloudy => 'Nublado';

  @override
  String get wxFog => 'Niebla';

  @override
  String get wxRain => 'Lluvia';

  @override
  String get wxSnow => 'Nieve';

  @override
  String get wxStorm => 'Tormenta';

  @override
  String wxFrom(String sky, String time) {
    return '$sky desde las $time';
  }

  @override
  String wxUntil(String sky, String time) {
    return '$sky hasta las $time';
  }

  @override
  String wxBetween(String sky, String from, String to) {
    return '$sky de $from a $to';
  }

  @override
  String wxAtStop(String sky, int chance) {
    return '$sky durante tu visita, $chance % de probabilidad';
  }

  @override
  String wxDayNight(String max, String min) {
    return '$max de día, $min de noche';
  }

  @override
  String get wxHours => 'Por horas';

  @override
  String get wxTitle => 'El tiempo';

  @override
  String get wxPlanned => 'Tu plan';

  @override
  String wxSunset(String time) {
    return 'Puesta de sol $time';
  }

  @override
  String wxWind(int speed) {
    return 'Viento de hasta $speed km/h';
  }

  @override
  String wxUpdated(String time) {
    return 'Actualizado $time';
  }

  @override
  String get wxForecast => 'El pronóstico';

  @override
  String get wxTomorrow => 'El pronóstico llega mañana';

  @override
  String wxArrives(String date) {
    return 'El pronóstico llega el $date';
  }

  @override
  String wxOnwards(String day) {
    return 'Desde $day';
  }

  @override
  String get wxEstimate =>
      'Con más de una semana de antelación, es una estimación. Se actualiza sola.';

  @override
  String get wxMorning => 'Por la mañana';

  @override
  String get wxNoon => 'Desde el mediodía';

  @override
  String get wxNoHours => 'Aún no hay pronóstico por horas para este día.';

  @override
  String wxMoreDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días más en el plan',
      one: '1 día más en el plan',
    );
    return '$_temp0';
  }

  @override
  String get homeLate => 'Retraso';

  @override
  String get lateTitle => '¿Vas con retraso? Movamos el día';

  @override
  String lateHowLong(String stop) {
    return '¿Cuánto más en “$stop”?';
  }

  @override
  String get lateHowMuch => '¿Cuánto te vas a retrasar?';

  @override
  String get lateHour => '1 hora';

  @override
  String lateWas(String time) {
    return 'Antes $time';
  }

  @override
  String get lateBooked => 'Tiene entrada o documento, mantiene su hora';

  @override
  String get lateSame => 'Sin cambios';

  @override
  String lateRoom(int n, String stop) {
    return 'Tendrás $n min en “$stop”.';
  }

  @override
  String lateLeave(String stop, String time) {
    return 'Sal hacia “$stop” sobre las $time.';
  }

  @override
  String lateMissed(String stop) {
    return 'No llegarás a tiempo a “$stop”.';
  }

  @override
  String get lateMidnight =>
      'Con eso el día pasa de la medianoche. Elige menos tiempo o salta una parada.';

  @override
  String get lateNoDocs =>
      'No pudimos comprobar qué paradas tienen entradas, así que ahora no se puede mover el día.';

  @override
  String lateMove(String time) {
    return 'Mover $time';
  }

  @override
  String lateStay(String time) {
    return 'Quedarse $time más';
  }

  @override
  String lateSkip(String stop) {
    return 'Saltar “$stop”';
  }

  @override
  String lateMoved(String time) {
    return 'El día se movió $time';
  }

  @override
  String lateStayed(String time) {
    return 'Te quedas $time más';
  }

  @override
  String lateSkipped(String stop) {
    return 'Saltaste “$stop”. Sigue en el día, sin hora';
  }

  @override
  String get partMorning => 'Mañana';

  @override
  String get partNoon => 'Tarde';

  @override
  String get partEvening => 'Noche';

  @override
  String get partMorningHours => 'hasta las 12:00';

  @override
  String get partNoonHours => 'de 12:00 a 17:00';

  @override
  String get partEveningHours => 'desde las 17:00';

  @override
  String get partEmpty => 'Libre. Arrastra una parada aquí o añade un lugar';

  @override
  String get stopDrag => 'Arrastra para ordenar';

  @override
  String get stopDetails => 'Detalles del lugar y cómo llegar';

  @override
  String get stopPart => 'Parte del día';

  @override
  String get stopTime => 'Hora';

  @override
  String get stopNoTime => 'Sin hora';

  @override
  String get stopSetTime => 'Poner una hora';

  @override
  String get stopEarlier => '15 minutos antes';

  @override
  String get stopLater => '15 minutos después';

  @override
  String get stopLength => 'Duración';

  @override
  String get stopDay => 'Día';

  @override
  String get stopRemove => 'Quitar del día';

  @override
  String get stopSave => 'Guardar';

  @override
  String get stopClose => 'Cerrar';

  @override
  String stopSaved(String stop) {
    return 'Se actualizó $stop';
  }

  @override
  String stopMovedTo(String stop, String time) {
    return '$stop a las $time';
  }

  @override
  String get stopOrdered => 'Se actualizó el orden';

  @override
  String stopMovedDay(String stop, int day) {
    return '$stop pasó al día $day';
  }

  @override
  String stopRemoved(String stop) {
    return 'Se quitó $stop del día';
  }

  @override
  String stopRemovedInPool(String stop) {
    return 'Se quitó $stop del día y sigue en la colección';
  }

  @override
  String get mapSearchHint => 'Buscar en el mapa';

  @override
  String get mapClearSearch => 'Borrar búsqueda';

  @override
  String get mapPickDay => 'Elige un día';

  @override
  String get mapWholePool => 'Toda la colección';

  @override
  String mapDay(int day) {
    return 'Día $day';
  }

  @override
  String mapDayDate(int day, String date) {
    return 'Día $day · $date';
  }

  @override
  String mapShownCount(int shown, int total) {
    return '$shown de $total lugares';
  }

  @override
  String get mapShowAll => 'Quitar filtros';

  @override
  String get mapNoneInCategories =>
      'No hay lugares aquí en las categorías elegidas.';

  @override
  String get mapNoResults => 'No hay ningún lugar así en este viaje.';

  @override
  String get mapNoLocation => 'Sin ubicación';

  @override
  String addedBy(String name) {
    return 'Añadido por $name';
  }

  @override
  String get save => 'Guardar';

  @override
  String get saving => 'Guardando…';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get close => 'Cerrar';

  @override
  String get copy => 'Copiar';

  @override
  String get change => 'Cambiar';

  @override
  String get back => 'Atrás';

  @override
  String get remove => 'Quitar';

  @override
  String get clear => 'Borrar';

  @override
  String get search => 'Buscar';

  @override
  String get sending => 'Enviando…';

  @override
  String get all => 'Todo';

  @override
  String get me => 'Yo';

  @override
  String get other => 'Otro';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get loadFailed => 'No se pudo cargar';

  @override
  String get saveFailed =>
      'No se pudo guardar. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String listAnd(String items, String last) {
    return '$items y $last';
  }

  @override
  String quoted(String text) {
    return '“$text”';
  }

  @override
  String dayInTrip(int day) {
    return 'Día $day';
  }

  @override
  String weekdayShort(String day) {
    return '$day';
  }

  @override
  String dateRange(String from, String to) {
    return '$from al $to';
  }

  @override
  String get today => 'Hoy';

  @override
  String get notesLabel => 'Notas';

  @override
  String get notesOptional => 'Notas (opcional)';

  @override
  String get notALink => 'Eso no parece un enlace.';

  @override
  String get noLocation => 'Sin ubicación';

  @override
  String get openInMaps => 'Abrir en Google Maps';

  @override
  String get nights => 'Noches';

  @override
  String nightsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n noches',
      one: '1 noche',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get catFood => 'Comida';

  @override
  String get catBaths => 'Termas';

  @override
  String get catSight => 'Atracciones';

  @override
  String get catMarket => 'Mercados';

  @override
  String get catShopping => 'Compras';

  @override
  String get catNightlife => 'Bares';

  @override
  String get modeWalk => 'A pie';

  @override
  String get modeTransit => 'Transporte público';

  @override
  String get modeCar => 'Auto';

  @override
  String get expAttractions => 'Atracciones';

  @override
  String get expTransport => 'Transporte';

  @override
  String get expShopping => 'Compras';

  @override
  String get expLodging => 'Alojamiento';

  @override
  String get docFlights => 'Vuelos';

  @override
  String get docFlight => 'Vuelo';

  @override
  String get docLodging => 'Alojamiento';

  @override
  String get docTickets => 'Entradas';

  @override
  String get docTicket => 'Entrada';

  @override
  String get docInsurance => 'Seguro';

  @override
  String get docPassports => 'Pasaportes';

  @override
  String get docPassport => 'Pasaporte';

  @override
  String get docOne => 'Documento';

  @override
  String get payPaid => 'Pagado';

  @override
  String get payAtProperty => 'Pago en el lugar';

  @override
  String get stayDirect => 'Directo';

  @override
  String get srcTiktok => 'TikTok';

  @override
  String get srcInstagram => 'Instagram';

  @override
  String get srcArticle => 'Artículo';

  @override
  String get srcText => 'Texto';

  @override
  String get srcVideo => 'Video';

  @override
  String get srcLink => 'Enlace';

  @override
  String get importQueued => 'En espera';

  @override
  String get importReadingArticle => 'Leyendo';

  @override
  String get importDownloading => 'Leyendo el video';

  @override
  String get importListening => 'Escuchando';

  @override
  String get importFinding => 'Buscando lugares';

  @override
  String get importReady => 'Listo';

  @override
  String get importFailed => 'Falló';

  @override
  String get kindFlight => 'Vuelo';

  @override
  String get kindLodging => 'Alojamiento';

  @override
  String get kindTransport => 'Trayecto';

  @override
  String get kindNote => 'Nota';

  @override
  String get errSignIn => 'Tienes que iniciar sesión de nuevo.';

  @override
  String get errOffline =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String errServer(int code) {
    return 'Algo salió mal ($code). Inténtalo de nuevo.';
  }

  @override
  String get errBusy =>
      'Demasiadas solicitudes. Inténtalo de nuevo en un momento.';

  @override
  String get searchLimitPerson =>
      'Llegaste a tu límite de búsquedas por ahora. Pega un enlace de Google Maps, marca el lugar en el mapa o inténtalo mañana.';

  @override
  String get searchLimitApp =>
      'La app agotó sus búsquedas de este mes. Pega un enlace de Google Maps o marca el lugar en el mapa.';

  @override
  String get errMapsLink => 'No encontramos ninguna ubicación en ese enlace.';

  @override
  String get errDocOffline =>
      'Este documento no está guardado en el teléfono y no hay conexión.';

  @override
  String get errDocNoApp =>
      'Ninguna app de este teléfono puede abrir este archivo.';

  @override
  String get errDocTooBig => 'El archivo supera los 20 MB.';

  @override
  String get errStayNoRate =>
      'El hotel se guardó, pero no hay tipo de cambio, así que no se añadió el gasto.';

  @override
  String get errRateRetry =>
      'No hay tipo de cambio para esta moneda. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errRate => 'No hay tipo de cambio para esta moneda.';

  @override
  String get errTripGone => 'Este viaje ya no está disponible';

  @override
  String get poolTitle => 'Nuestros lugares';

  @override
  String get poolSearch => 'Buscar en la colección';

  @override
  String poolAll(int n) {
    return 'Todos: $n';
  }

  @override
  String get poolPutOnDay => 'Añadir a un día';

  @override
  String get poolFindLocation => 'Buscar ubicación';

  @override
  String get poolDelete => 'Eliminar de la colección';

  @override
  String poolMissing(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares no tienen ubicación',
      one: '1 lugar no tiene ubicación',
    );
    return '$_temp0';
  }

  @override
  String get poolFindNow => 'Buscar ahora';

  @override
  String get poolHintTitle => '¿Viste un buen video?';

  @override
  String get poolHintBody =>
      'Pega un enlace de TikTok, Instagram o un artículo y encontraremos los lugares que menciona';

  @override
  String get poolFromVideo => 'De un video';

  @override
  String get poolFromArticle => 'De un artículo';

  @override
  String importTextShort(int n) {
    return 'El texto necesita al menos $n caracteres.';
  }

  @override
  String get importTextTitle => 'Pegar texto';

  @override
  String get importLinkTitle => 'Importar desde un enlace';

  @override
  String get importTextIntro =>
      '¿Un artículo de pago o un mensaje con consejos? Pega el texto y encontraremos los lugares que menciona.';

  @override
  String get importLinkIntro =>
      'Un video de TikTok o Instagram, o un artículo con consejos. Encontraremos los lugares y te propondremos añadirlos a la colección.';

  @override
  String get importTextHint => 'Pega el texto aquí';

  @override
  String get importPaste => 'Pegar';

  @override
  String get importHaveLink => 'Tengo un enlace';

  @override
  String get importNoLink => '¿Sin enlace? Pega el texto';

  @override
  String get importFind => 'Encontrar lugares';

  @override
  String get importNewLink => 'Enlace nuevo';

  @override
  String importLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Quedan $n importaciones gratis',
      one: 'Queda 1 importación gratis',
    );
    return '$_temp0';
  }

  @override
  String get importLimitTrip =>
      'Usaste todas las importaciones gratis de este viaje. Los lugares encontrados se quedan, y puedes seguir añadiendo lugares a mano.';

  @override
  String get importLimitPerson =>
      'Usaste todas tus importaciones gratis de este año. Los lugares encontrados se quedan, y puedes seguir añadiendo lugares a mano.';

  @override
  String get importLimitApp =>
      'La app agotó sus importaciones de este mes. Vuelven el día 1, y puedes seguir añadiendo lugares a mano.';

  @override
  String get importCaptionOnly =>
      'Estos lugares salen del texto de la publicación, no del video.';

  @override
  String get aiAskTitle => '¿Enviar esto a la IA?';

  @override
  String get aiAskIntro =>
      'Así encontramos los lugares. No envíes contenido con datos privados.';

  @override
  String get aiAskWhat => 'Qué se envía';

  @override
  String get aiAskWhatBody =>
      'El video y su texto, o el artículo o texto que pegaste, y el destino de tu viaje';

  @override
  String get aiAskWho => 'Quién lo recibe';

  @override
  String get aiAskWhoBody => 'OpenRouter y Google, servicios de IA externos';

  @override
  String get aiAskNot => 'Qué no se envía';

  @override
  String get aiAskNotBody => 'Tu nombre, tu correo y tus documentos';

  @override
  String get aiAskAllowAndFind => 'Permitir y encontrar lugares';

  @override
  String get aiAskAllow => 'Permitir';

  @override
  String get aiAskNotNow => 'Ahora no';

  @override
  String get aiAskOnce =>
      'Preguntamos una sola vez. Puedes cambiarlo en Ajustes.';

  @override
  String get aiDeclinedTitle => 'No se envió nada.';

  @override
  String get aiDeclinedBody =>
      'Sin permiso no podemos buscar lugares en una importación, pero siempre puedes añadir un lugar a mano.';

  @override
  String get aiPermissionNeeded =>
      'Las importaciones necesitan tu permiso para enviarse a la IA.';

  @override
  String get aiPermissionFailed =>
      'Tu respuesta no se guardó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get settingsAiImport => 'Importaciones con IA';

  @override
  String get settingsAiImportHint =>
      'Las importaciones se envían a OpenRouter y Google';

  @override
  String get placeAbout => 'Sobre el lugar';

  @override
  String get placeAboutByAi => 'Escrito por IA, puede contener errores';

  @override
  String get placeAboutOffer => 'Escribir descripciones de los lugares';

  @override
  String get aiPlacesTitle => '¿Describir tus lugares con IA?';

  @override
  String get aiPlacesIntro =>
      'Unas palabras sobre cada lugar de la colección, también los que agregues después.';

  @override
  String get aiPlacesWhatBody =>
      'Los nombres, tipos y direcciones de los lugares de tus viajes, los destinos y lo que tus importaciones dijeron de los lugares';

  @override
  String get aiPlacesAllow => 'Permitir y escribir descripciones';

  @override
  String get settingsAiPlaces => 'Descripciones de lugares con IA';

  @override
  String get settingsAiPlacesHint =>
      'Los datos de los lugares de la colección se envían a OpenRouter y Google';

  @override
  String get settingsShareUsage => 'Compartir uso y fallos';

  @override
  String get settingsShareUsageHint =>
      'Qué pantallas se abren y qué falló, nunca lo que hay en tus viajes';

  @override
  String get importByHand => 'Añadir un lugar a mano';

  @override
  String get importEmpty =>
      'Aún no hay importaciones.\nPega un enlace a un video o artículo y encontraremos los lugares que menciona.';

  @override
  String importAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares añadidos a la colección',
      one: '1 lugar añadido a la colección',
    );
    return '$_temp0';
  }

  @override
  String importUpdated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares actualizados',
      one: '1 lugar actualizado',
    );
    return '$_temp0';
  }

  @override
  String importUpdatedAndAdded(String updated, int n) {
    return '$updated, nuevos: $n';
  }

  @override
  String importSaveAdd(int n) {
    return 'Añadir a la colección ($n)';
  }

  @override
  String importSaveUpdate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Actualizar $n lugares',
      one: 'Actualizar 1 lugar',
    );
    return '$_temp0';
  }

  @override
  String importSaveBoth(String update, int n) {
    return '$update y añadir $n';
  }

  @override
  String get importNoneFound => 'No encontramos lugares en este enlace.';

  @override
  String importFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Encontramos $n lugares',
      one: 'Encontramos 1 lugar',
    );
    return '$_temp0';
  }

  @override
  String get importKnown => 'Ya en tu colección';

  @override
  String importKnownHint(int n) {
    return '$n · les añadiremos esta fuente';
  }

  @override
  String get importFresh => 'Lugares nuevos';

  @override
  String get importDone => 'Ya añadidos';

  @override
  String get importWait =>
      'Tarda alrededor de un minuto. Puedes cerrar esto; seguiremos trabajando y lo encontrarás en “Más” > “Importaciones”.';

  @override
  String get importUnreadable => 'No pudimos leer el enlace';

  @override
  String get importUnreadableHint =>
      'Puede ser privado, de pago o no estar disponible. Inténtalo de nuevo, o copia el texto y pégalo como una importación nueva.';

  @override
  String get importRetrying => 'Intentando…';

  @override
  String get importInPool => 'En la colección';

  @override
  String get importHaveIt => '¿Ya lo tenemos?';

  @override
  String get importJoins => 'Se une a ';

  @override
  String get joinTitle => '¿Qué lugar es este?';

  @override
  String joinMeters(int n) {
    return 'A $n m del lugar encontrado';
  }

  @override
  String joinKm(String n) {
    return 'A $n km del lugar encontrado';
  }

  @override
  String get joinNoneNear =>
      'No hay lugares cercanos en la colección. Puedes buscar por nombre.';

  @override
  String get joinNoResults => 'No está en la colección.';

  @override
  String get joinSearch => 'Otro lugar de la colección';

  @override
  String get joinNone => 'Ninguno de estos';

  @override
  String get joinAsNew => 'Añadir como lugar nuevo';

  @override
  String joinTo(String name) {
    return 'Unir a $name';
  }

  @override
  String placeDeleteTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String placeDeleteBody(String days) {
    return 'Este lugar está planificado: $days. Al eliminarlo, también se quita del plan.';
  }

  @override
  String placeDeleted(String name) {
    return 'Se eliminó $name de la colección';
  }

  @override
  String placeDeletedBoth(String name) {
    return 'Se eliminó $name de la colección y del plan';
  }

  @override
  String placeDeleteFailed(String name) {
    return 'No pudimos eliminar $name. Revisa tu conexión e inténtalo de nuevo.';
  }

  @override
  String get placeWhichDay => '¿Qué día?';

  @override
  String placeAddedTo(String name, String day) {
    return '$name se añadió: $day';
  }

  @override
  String get placeNeedsName => 'El lugar necesita un nombre.';

  @override
  String get placeEdit => 'Editar lugar';

  @override
  String get placeName => 'Nombre del lugar';

  @override
  String get placeNameOrLink => 'Nombre del lugar o enlace de Google Maps';

  @override
  String get placeNotInPool => 'Este lugar ya no está en la colección.';

  @override
  String placeOnDay(String day) {
    return 'Planificado: $day';
  }

  @override
  String get placeSearchMaps => 'Buscar en Google Maps';

  @override
  String get placeFixLocation => 'Corregir ubicación';

  @override
  String get placeAddressCopied => 'Dirección copiada';

  @override
  String get placeShowOnMap => 'Ver en el mapa';

  @override
  String get placeNoLocationYet =>
      'Aún no tiene ubicación, así que no aparece en el mapa.';

  @override
  String get placeHeard => 'Dónde lo descubrimos';

  @override
  String placeSources(int n) {
    return '$n fuentes';
  }

  @override
  String placeSameSource(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares más de esta fuente',
      one: '1 lugar más de esta fuente',
    );
    return '$_temp0';
  }

  @override
  String get srcWatchTiktok => 'Ver en TikTok';

  @override
  String get srcWatchInstagram => 'Ver en Instagram';

  @override
  String get srcReadArticle => 'Leer el artículo';

  @override
  String get srcPastedText => 'Texto pegado';

  @override
  String get srcUploadedVideo => 'Video subido';

  @override
  String get srcOpenLink => 'Abrir el enlace';

  @override
  String locateTitle(String name) {
    return '¿Dónde está $name?';
  }

  @override
  String get locateNone =>
      'No encontramos nada. Prueba con otro nombre o un enlace de Google Maps, o márcalo en el mapa.';

  @override
  String get locateSave => 'Guardar ubicación';

  @override
  String get locateMark => 'Marcarlo yo en el mapa';

  @override
  String get locatePartFailed =>
      'Algunas no se guardaron. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String locateLooking(int done, int total) {
    return 'Buscando ubicaciones… $done/$total';
  }

  @override
  String locateFound(int n, int total) {
    return 'Ubicaciones encontradas: $n de $total';
  }

  @override
  String get locateCheck =>
      'Comprueba que sean los lugares correctos. Puedes desmarcar alguno o buscarlo tú.';

  @override
  String get locateNothing => 'Nada que guardar';

  @override
  String locateSaveCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Guardar $n ubicaciones',
      one: 'Guardar 1 ubicación',
    );
    return '$_temp0';
  }

  @override
  String get locateSaved => 'Guardado';

  @override
  String get locateSearching => 'Buscando…';

  @override
  String get locateNotFound => 'No encontrado';

  @override
  String get locateManual => 'Buscar yo';

  @override
  String get locateDrag =>
      'Mueve el mapa hasta que el pin quede sobre el lugar';

  @override
  String get locateHere => 'Es aquí';

  @override
  String placeUpdated(String name) {
    return 'Se actualizó $name';
  }

  @override
  String get placeCategory => 'Categoría';

  @override
  String get placePlanDay => '¿Añadirlo a un día?';

  @override
  String get placePoolOnly => 'Solo colección';

  @override
  String get placeNoDay => 'Sin día';

  @override
  String get placeWhatToAdd => '¿Qué quieres añadirle?';

  @override
  String get placeLinkHint => 'Un enlace a un artículo, reel o TikTok';

  @override
  String get placeUpdateExisting => 'Actualizar el lugar existente';

  @override
  String get placeIsOther => 'Es otro lugar, añadirlo como nuevo';

  @override
  String get placeAddToDay => 'Añadir al día';

  @override
  String get placeAlready => 'Este lugar ya está en la colección';

  @override
  String get placeLocated => 'Ubicación encontrada, aparecerá en el mapa';

  @override
  String get placeNoResults =>
      'No encontramos nada. Puedes guardar sin ubicación o pegar un enlace de Google Maps.';

  @override
  String dayAdded(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares añadidos: $day',
      one: '1 lugar añadido: $day',
    );
    return '$_temp0';
  }

  @override
  String get dayUndoFailed =>
      'No se pudo deshacer. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String dayAddTo(String day) {
    return 'Añadir: $day';
  }

  @override
  String dayFrom(String time) {
    return 'Desde las $time';
  }

  @override
  String get dayAtEnd => 'Al final del día';

  @override
  String get dayFromPool => 'De la colección';

  @override
  String get dayPoolEmpty =>
      'La colección aún está vacía. Puedes añadir un lugar nuevo.';

  @override
  String get dayNoSuchPlace => 'No hay ningún lugar así en la colección.';

  @override
  String dayAlreadyOn(String days) {
    return 'Ya está en: $days';
  }

  @override
  String dayPick(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Añadir $n lugares',
      one: 'Añadir 1 lugar',
      zero: 'Elige lugares para añadir',
    );
    return '$_temp0';
  }

  @override
  String todayTitleIn(int day, String city) {
    return 'Día $day en $city';
  }

  @override
  String todayIn(int n) {
    return 'En $n min';
  }

  @override
  String todayInHours(int h, int n) {
    return 'En $h h $n min';
  }

  @override
  String get todayNext => 'A continuación';

  @override
  String get durHour => '1 hora';

  @override
  String get durHourHalf => '1,5 horas';

  @override
  String get durTwoHours => '2 horas';

  @override
  String durMinutes(int n) {
    return '$n min';
  }

  @override
  String durHours(String n) {
    return '$n horas';
  }

  @override
  String get todayDone => 'Hecho';

  @override
  String todayFree(String from, String to) {
    return 'Libre de $from a $to';
  }

  @override
  String get todayAddHere => 'Añadir aquí';

  @override
  String get todayEmpty =>
      'Este día aún está vacío. Añade lugares de la colección.';

  @override
  String get mapDayEmpty =>
      'No hay lugares con ubicación en este día. Añade lugares de la colección o con el botón más.';

  @override
  String get mapPoolEmpty =>
      'Aún no hay lugares con ubicación en la colección.';

  @override
  String get yourTrips => 'Tus viajes';

  @override
  String get tripsLoadFailed => 'No pudimos cargar tus viajes.';

  @override
  String get allTrips => 'Todos los viajes';

  @override
  String get tripOpenNow => 'Abierto ahora';

  @override
  String get secDocuments => 'Documentos';

  @override
  String get secBookings => 'Reservas';

  @override
  String get secMoney => 'Dinero y teléfono';

  @override
  String get secHome => 'En casa';

  @override
  String get secEssentials => 'Imprescindibles';

  @override
  String get secClothes => 'Ropa';

  @override
  String get secHealth => 'Aseo y salud';

  @override
  String get secGear => 'Equipo';

  @override
  String get dueOnDay => 'El día del vuelo';

  @override
  String dueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días antes',
      one: '1 día antes',
    );
    return '$_temp0';
  }

  @override
  String get dueWeek => '1 semana antes';

  @override
  String get dueTwoWeeks => '2 semanas antes';

  @override
  String get dueMonth => '1 mes antes';

  @override
  String get dueTwoMonths => '2 meses antes';

  @override
  String get ideaPassportValid => 'Pasaporte vigente al menos 6 meses';

  @override
  String get ideaInsurance => 'Seguro de viaje';

  @override
  String get ideaCheckIn => 'Hacer el check-in del vuelo';

  @override
  String get ideaFlights => 'Vuelos de ida y vuelta';

  @override
  String get ideaHotel => 'Un hotel para cada noche';

  @override
  String get ideaTransfer => 'Traslado del aeropuerto';

  @override
  String ideaCash(String currency) {
    return 'Pedir efectivo ($currency)';
  }

  @override
  String get ideaCard => 'Comprobar que la tarjeta funciona en el extranjero';

  @override
  String get ideaEsim => 'eSIM o plan de roaming';

  @override
  String get ideaMaps => 'Descargar mapas sin conexión';

  @override
  String ideaMapsOf(String place) {
    return 'Descargar mapas sin conexión de $place';
  }

  @override
  String get ideaPlants => 'Alguien que riegue las plantas';

  @override
  String get ideaFridge => 'Vaciar la nevera y apagar el calentador de agua';

  @override
  String get ideaPassport => 'Pasaporte';

  @override
  String get ideaWallet => 'Cartera y tarjeta de crédito';

  @override
  String get ideaCharger => 'Cargador y batería externa';

  @override
  String ideaAdapter(String plugs) {
    return 'Adaptador para enchufes tipo $plugs';
  }

  @override
  String get ideaPlugOr => ' o ';

  @override
  String get ideaShoes => 'Zapatos cómodos para caminar';

  @override
  String get ideaCoat => 'Abrigo';

  @override
  String get ideaGloves => 'Guantes y gorro';

  @override
  String get ideaSunHat => 'Sombrero y gafas de sol';

  @override
  String get ideaSwimsuit => 'Traje de baño y chanclas para las termas';

  @override
  String get ideaMedicine => 'Medicación habitual';

  @override
  String get ideaToiletries => 'Neceser';

  @override
  String get ideaHeadphones => 'Auriculares';

  @override
  String get ideaLiquids => 'Bolsa transparente para líquidos en el vuelo';

  @override
  String get checkWhatPack => '¿Qué hay que llevar?';

  @override
  String get checkWhatDo => '¿Qué hay que hacer?';

  @override
  String get checkNotSaved =>
      'No se guardó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get checkNewItem => 'Nuevo artículo para llevar';

  @override
  String get checkEditItem => 'Editar artículo';

  @override
  String get checkNewTask => 'Nueva tarea';

  @override
  String get checkEditTask => 'Editar tarea';

  @override
  String get checkPackHint => 'Qué llevar';

  @override
  String get checkTaskHint => 'Qué hay que hacer';

  @override
  String get checkGroup => 'Grupo';

  @override
  String get checkTopic => 'Tema';

  @override
  String get checkByWhen => 'Para cuándo';

  @override
  String get checkNoDate => 'Sin fecha';

  @override
  String get checkWho => 'Quién';

  @override
  String get checkAnyone => 'Cualquiera';

  @override
  String get checkEachPerson => 'Cada persona';

  @override
  String get checkNote => 'Nota (opcional)';

  @override
  String get checkAdd => 'Añadir a la lista';

  @override
  String get checkNotDeleted =>
      'No se eliminó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get checkDelete => 'Eliminar de la lista';

  @override
  String get checkNotAdded =>
      'No se añadió. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get checkIdeasTitle => 'Ideas para la lista';

  @override
  String checkIdeasHint(String place) {
    return 'Según $place y tus fechas. Desmarca lo que no necesites.';
  }

  @override
  String get checkIdeasNone => 'Todas las ideas ya están en la lista.';

  @override
  String get checkTasks => 'Tareas';

  @override
  String get checkPacking => 'Equipaje';

  @override
  String checkAddCount(int n) {
    return 'Añadir $n a la lista';
  }

  @override
  String get checkSomeone => 'Alguien del viaje';

  @override
  String checkDaysLeft(int n) {
    return 'Faltan $n días';
  }

  @override
  String get checkFlyTomorrow => 'El vuelo es mañana';

  @override
  String get checkFlyToday => 'El vuelo es hoy';

  @override
  String get checkStarted => 'El viaje ya empezó';

  @override
  String get checkTickFailed =>
      'La marca no se guardó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get checkTitle => 'Antes del viaje';

  @override
  String get checkIdeas => 'Ideas';

  @override
  String get checkItem => 'Artículo';

  @override
  String get checkTask => 'Tarea';

  @override
  String checkProgress(int done, int total, int packed, int toPack) {
    return 'Tareas $done/$total · Mi equipaje $packed/$toPack';
  }

  @override
  String checkTasksOf(int done, int total) {
    return 'Tareas $done/$total';
  }

  @override
  String get checkNoTasks =>
      'Aún no hay tareas. Puedes empezar con una lista ya hecha para tu destino y tus fechas, y eliminar lo que no necesites.';

  @override
  String get checkMine => 'Mías';

  @override
  String get checkOpen => 'Pendientes';

  @override
  String get checkEveryone => 'Todos';

  @override
  String get checkAllDone => '¡Todo listo para volar!';

  @override
  String checkLate(String date) {
    return 'Atrasada · era para el $date';
  }

  @override
  String checkDue(String date, String when) {
    return 'Antes del $date · $when';
  }

  @override
  String get checkAuto =>
      'Marcada automáticamente: hay un hotel en Alojamiento';

  @override
  String checkEachOf(int n, int total) {
    return 'Cada persona · $n de $total';
  }

  @override
  String checkDoneBy(String name) {
    return 'Hecho · $name';
  }

  @override
  String get checkNoPacking =>
      'La lista de equipaje está vacía. Cada persona marca lo que ya guardó, así que una lista sirve para todos.';

  @override
  String checkPackedOf(int n, int total) {
    return 'Guardado $n/$total';
  }

  @override
  String get checkOwnOnly => 'Cada persona marca solo lo que ya guardó';

  @override
  String get checkLongPress =>
      'Mantén pulsado un elemento para editarlo o eliminarlo';

  @override
  String get checkReady => 'listo';

  @override
  String get checkReadyList => 'Lista ya hecha';

  @override
  String get checkAddOwn => 'Añadir la mía';

  @override
  String get shareTitle => 'Compartir en un viaje';

  @override
  String get shareNoTrips =>
      'Aún no hay viajes. Crea uno e inténtalo de nuevo.';

  @override
  String get shareWhichTrip => 'Qué viaje';

  @override
  String get shareNoLink =>
      'No encontramos ningún enlace en lo que compartiste. Comparte un enlace a un video o un artículo.';

  @override
  String get shareWillFind => 'Encontraremos los lugares que menciona';

  @override
  String get newSearchFailed =>
      'La búsqueda no funcionó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String newNameTo(String places) {
    return 'Viaje a $places';
  }

  @override
  String get newMoney => 'Monedas';

  @override
  String get newLocalMoney => 'Moneda local';

  @override
  String get newHomeMoney => 'Tu moneda';

  @override
  String newInviteFailed(String names) {
    return 'El viaje se creó, pero no pudimos invitar a $names. Puedes intentarlo de nuevo desde el viaje.';
  }

  @override
  String get newFailed => 'No pudimos crear el viaje. Inténtalo de nuevo.';

  @override
  String newStep(int n) {
    return '$n de 3';
  }

  @override
  String get newWhere => '¿A dónde vas?';

  @override
  String newRemove(String name) {
    return 'Quitar $name';
  }

  @override
  String get newCityHint => 'Una ciudad, por ejemplo Roma';

  @override
  String get newMoreCity => 'Otra ciudad…';

  @override
  String get newName => 'Nombre del viaje';

  @override
  String get newSuggestion => 'Sugerencia';

  @override
  String get newPickMoney => '¿Qué moneda se usa allí? Elige una moneda local.';

  @override
  String newMoneyLine(String local, String home) {
    return 'Moneda local $local · Tu moneda $home';
  }

  @override
  String get newNextWhen => 'Siguiente: ¿cuándo?';

  @override
  String get newPickDay => 'Elige un día';

  @override
  String get newWhen => '¿Cuándo?';

  @override
  String get newLeave => 'Ida';

  @override
  String get newReturn => 'Vuelta';

  @override
  String newLength(String days, String nights) {
    return '$days, $nights';
  }

  @override
  String get newNextWho => 'Siguiente: ¿quién va?';

  @override
  String get newWho => '¿Quién va?';

  @override
  String get newWhoHint =>
      'Escribe el correo con el que inicia sesión. El viaje le aparecerá solo.';

  @override
  String newBadMail(String mail) {
    return '“$mail” no parece un correo electrónico.';
  }

  @override
  String get newSkip => 'También puedes saltarte esto e invitar más tarde.';

  @override
  String get newPreview => 'Así se verá';

  @override
  String newWith(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'con $n personas más',
      one: 'con 1 persona más',
    );
    return '$_temp0';
  }

  @override
  String get newCreating => 'Creando…';

  @override
  String get newGo => 'Vamos';

  @override
  String get newPrevMonth => 'Mes anterior';

  @override
  String get newNextMonth => 'Mes siguiente';

  @override
  String get stayDates => 'Entrada y salida';

  @override
  String get stayNeedsName => 'El hotel necesita un nombre.';

  @override
  String get stayBadPrice => 'El precio no parece un número.';

  @override
  String get staySaveFailed =>
      'El hotel no se guardó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get stayNew => 'Nuevo hotel';

  @override
  String get stayEdit => 'Editar hotel';

  @override
  String get stayName => 'Nombre del hotel o enlace de Google Maps';

  @override
  String get stayFind => 'Buscar ubicación';

  @override
  String get stayAddress => 'Dirección (como en la reserva)';

  @override
  String get stayCity => 'Ciudad';

  @override
  String get stayDatesLabel => 'Fechas';

  @override
  String get stayConfirmation => 'Número de confirmación';

  @override
  String get stayProvider => 'Reservado en (Booking, Airbnb…)';

  @override
  String get stayTotal => 'Precio total';

  @override
  String get optional => 'Opcional';

  @override
  String get stayPaidHint =>
      'Un hotel pagado y con precio también se añade a los gastos.';

  @override
  String get stayMore => 'Más detalles: horarios, teléfono, cancelación, notas';

  @override
  String get stayInFrom => 'Entrada desde';

  @override
  String get stayOutBy => 'Salida hasta';

  @override
  String get stayCancelBy => 'Cancelación gratis hasta';

  @override
  String get phone => 'Teléfono';

  @override
  String get stayLink => 'Enlace de la reserva';

  @override
  String get stayNotes =>
      'Notas: código de la caja fuerte, desayuno, aparcamiento…';

  @override
  String get stayAdd => 'Añadir hotel';

  @override
  String get notEntered => 'Sin indicar';

  @override
  String get staysTitle => 'Alojamiento';

  @override
  String get stayHotel => 'Hotel';

  @override
  String get stayNoCity => 'Sin ciudad';

  @override
  String stayDocTitle(String name) {
    return 'Confirmación de reserva · $name';
  }

  @override
  String get stayTransitNights => 'Noches en ruta';

  @override
  String get stayTransitNight => 'Noche en ruta';

  @override
  String get stayDeleteBody => 'Su gasto y sus documentos se quedan.';

  @override
  String stayCovered(int n, int total) {
    return '$n de $total cubiertas';
  }

  @override
  String stayMissing(String date) {
    return 'Sin alojamiento la noche del $date';
  }

  @override
  String get stayAddThisNight => '+ Hotel para esta noche';

  @override
  String get stayThisTransit => 'En ruta esa noche';

  @override
  String stayDouble(String dates) {
    return 'Dos hoteles la misma noche: $dates. Comprueba que no sea una reserva doble.';
  }

  @override
  String get stayNone => 'Nada';

  @override
  String stayNoneOn(String date) {
    return '$date, sin alojamiento';
  }

  @override
  String get stayOnWay => 'En ruta';

  @override
  String get stayEmpty => 'Aún no hay hoteles';

  @override
  String get stayEmptyHint =>
      'Añade cada hotel que reservaste: fechas, dirección y número de confirmación. Aparecerá en el plan, el mapa y los gastos.';

  @override
  String get stayFirst => '+ Primer hotel';

  @override
  String get stayCheckIn => 'Entrada';

  @override
  String get stayCheckOut => 'Salida';

  @override
  String get stayOpenMaps => 'Abrir en mapas';

  @override
  String get stayTapCopy => 'Confirmación · toca para copiar';

  @override
  String get stayPrice => 'Precio';

  @override
  String stayCancelUntil(String date) {
    return 'Cancelación gratis hasta el $date';
  }

  @override
  String get stayPayThere =>
      'Se paga en el lugar. Cuando esté pagado, pasará a los gastos.';

  @override
  String get stayUpload => 'Subir confirmación';

  @override
  String get stayBooking => 'Reserva';

  @override
  String get stayInExpenses => 'En los gastos ✓';

  @override
  String get expNeedsAmount => 'Escribe un importe.';

  @override
  String get expOffline =>
      'Sin conexión. El gasto está en el teléfono y se guardará cuando vuelvas a tener conexión.';

  @override
  String get expSaveFailed =>
      'El gasto no se guardó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get expDeleteFailed =>
      'No se pudo eliminar. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get expNew => 'Nuevo gasto';

  @override
  String get expEdit => 'Editar gasto';

  @override
  String expRate(String currency, String rate, String home) {
    return 'Tipo de cambio guardado: 1 $currency = $rate $home';
  }

  @override
  String get expWhat => 'En qué';

  @override
  String get expDescription => 'Descripción (opcional)';

  @override
  String get expWhoPaid => 'Quién pagó';

  @override
  String get expWhen => 'Cuándo';

  @override
  String get expNoLink => 'Sin vincular al plan';

  @override
  String get expShared => 'Gasto compartido';

  @override
  String get expSharedHint => 'Se divide a medias';

  @override
  String get expPersonalHint => 'Personal: no cuenta entre ustedes';

  @override
  String get add => 'Añadir';

  @override
  String get expDeleteYes => 'Sí, eliminar';

  @override
  String get expDelete => 'Eliminar gasto';

  @override
  String get expNameFailed => 'El nombre no se guardó. Revisa tu conexión.';

  @override
  String get expSummary => 'Resumen';

  @override
  String get expWhoOwes => 'Quién debe a quién';

  @override
  String get expNeedTwo => 'Para esto hacen falta dos personas en el viaje.';

  @override
  String get expEven => 'Cuentas saldadas 🎉';

  @override
  String get expSplitNote =>
      'Los gastos compartidos se dividen a medias. Los personales no cuentan.';

  @override
  String expPersonalPart(String amount) {
    return '$amount son personales';
  }

  @override
  String get expByCategory => 'Por categoría';

  @override
  String get expNoneYet => 'Aún no hay gastos.';

  @override
  String get expMyName => 'Mi nombre en la lista';

  @override
  String get expNameHint => 'Por ejemplo: Alex';

  @override
  String get expPartner => 'Acompañante';

  @override
  String get expTitle => 'Gastos';

  @override
  String get expSummaryButton => 'Resumen';

  @override
  String get expOne => 'Gasto';

  @override
  String get expEmpty =>
      'Aún no hay gastos.\nToca “Gasto” para añadir el primero.';

  @override
  String expTodayOn(String date) {
    return 'Hoy · $date';
  }

  @override
  String expYesterdayOn(String date) {
    return 'Ayer · $date';
  }

  @override
  String get expTotal => 'Total hasta ahora';

  @override
  String expCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gastos',
      one: '1 gasto',
    );
    return '$_temp0';
  }

  @override
  String get expPersonal => 'Personal';

  @override
  String get expWaiting => 'En el teléfono, se guardará cuando tengas conexión';

  @override
  String expPaidBy(String name) {
    return 'Pagó: $name';
  }

  @override
  String get notifTestSent => '¡Enviada! Mira tu teléfono';

  @override
  String get notifTitle => 'Notificaciones';

  @override
  String get notifTripFailed => 'No pudimos cargar el viaje';

  @override
  String get notifThisTrip => 'Cuenta atrás de este viaje';

  @override
  String get notifPast => 'Ya pasó';

  @override
  String get notifHint =>
      'Las notificaciones siguen la hora de tu teléfono y se actualizan cada vez que abres la app, aunque cambien las fechas del viaje.';

  @override
  String get notifTest => 'Enviarme una notificación de prueba';

  @override
  String get notifNextTrip => 'Próximo viaje';

  @override
  String get notifTrip => 'El viaje';

  @override
  String notifDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String get notifBlocked =>
      'Las notificaciones de esta app están desactivadas en el teléfono.';

  @override
  String get notifTurnOn => 'Activar';

  @override
  String get notifChannel => 'Cuenta atrás';

  @override
  String get notifChannelHint =>
      'Recordatorios una semana, 3 días y un día antes del viaje, y la mañana de la salida';

  @override
  String get notifMute => 'Silenciar este viaje';

  @override
  String get remWeek => 'Una semana antes';

  @override
  String get remThreeDays => '3 días antes';

  @override
  String get remDayBefore => 'El día anterior';

  @override
  String get remTripDay => 'El día del viaje';

  @override
  String get remWeekWhat => 'Tareas pendientes';

  @override
  String get remThreeDaysWhat => 'Progreso del equipaje';

  @override
  String get remDayBeforeWhat => 'Tiempo y documentos';

  @override
  String get remTripDayWhat => 'El plan del día';

  @override
  String get remSkyClear => 'cielo despejado';

  @override
  String get remSkyPartly => 'parcialmente nublado';

  @override
  String get remSkyCloudy => 'nublado';

  @override
  String get remSkyFog => 'niebla';

  @override
  String get remSkyDrizzle => 'llovizna';

  @override
  String get remSkyLightRain => 'lluvia ligera';

  @override
  String get remSkyRain => 'lluvia';

  @override
  String get remSkySnow => 'nieve';

  @override
  String get remSkyStorm => 'tormentas';

  @override
  String get remSkyMixed => 'tiempo variable';

  @override
  String get remOpenList => 'Abrir la lista';

  @override
  String get remOpenPacking => 'Equipaje';

  @override
  String get remOpenStays => 'Alojamiento';

  @override
  String get remOpenDocuments => 'Documentos';

  @override
  String get remOpenToday => 'Plan de hoy';

  @override
  String remWeekTitle(String place) {
    return '$place en una semana';
  }

  @override
  String remWeekTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Quedan $n tareas en la lista antes del viaje.',
      one: 'Queda 1 tarea en la lista antes del viaje.',
      zero: 'Todas las tareas de la lista están hechas. ¡Bien hecho!',
    );
    return '$_temp0';
  }

  @override
  String get remWeekNoStay =>
      'Aún no hay alojamiento. Es hora de reservar un hotel.';

  @override
  String get remWeekOther =>
      'Es hora de resolver lo que falta antes del viaje.';

  @override
  String get remPackTitle => '3 días para el vuelo, hora de hacer la maleta';

  @override
  String get remPackAll => 'Todo lo de tu lista está en la maleta.';

  @override
  String remPackSome(int n, int total) {
    return 'Ya guardaste $n de $total cosas.';
  }

  @override
  String get remPackOther => 'Es hora de sacar la maleta.';

  @override
  String get remFlyTitle => '¡Mañana es el vuelo!';

  @override
  String remFlyWeather(String place, int min, int max, String sky) {
    return '$place mañana: $min°–$max°, $sky.';
  }

  @override
  String get remFlyCheckDocs =>
      'Ten a mano los pasaportes y las tarjetas de embarque.';

  @override
  String remFlyDocs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Hay $n documentos guardados en Documentos, incluso sin conexión.',
      one: 'Hay 1 documento guardado en Documentos, incluso sin conexión.',
      zero: 'Guarda las tarjetas de embarque y los pasaportes en Documentos.',
    );
    return '$_temp0';
  }

  @override
  String get remDayTitle => 'Hoy es el día';

  @override
  String remDayFirst(String name, String time) {
    return '$name a las $time.';
  }

  @override
  String remDayCheckIn(String name) {
    return 'Entrada en $name.';
  }

  @override
  String remDayCheckInFrom(String name, String time) {
    return 'Entrada en $name desde las $time.';
  }

  @override
  String remDayThen(String name, String time) {
    return 'Después: $name a las $time.';
  }

  @override
  String get remDayOther => '¡Buen viaje! El plan de hoy te espera en la app.';

  @override
  String distMeters(int n) {
    return '$n m';
  }

  @override
  String distKm(String n) {
    return '$n km';
  }

  @override
  String get timelineTitle => 'Cronología';

  @override
  String get timelineEmpty =>
      'Aún no hay nada en el plan. Añade y ordena cosas en la pestaña Plan.';

  @override
  String get timelineFreeDay => 'Día libre';

  @override
  String get timelineAnytime => 'A cualquier hora';

  @override
  String timelineItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get timelineDeletedPlace => 'Lugar eliminado';

  @override
  String timelineWalk(int n, String distance) {
    return 'Unos $n min a pie · $distance';
  }

  @override
  String timelineTransit(int n, String distance) {
    return 'Unos $n min en transporte público · $distance';
  }

  @override
  String get timelineTight => ' · muy justo';

  @override
  String timelineFree(String time) {
    return 'Tiempo libre: $time';
  }

  @override
  String get docPickFile => 'Elige un archivo.';

  @override
  String get docNeedsName => 'Ponle un nombre al documento.';

  @override
  String get docUploadFailed =>
      'No se pudo subir. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get docNew => 'Nuevo documento';

  @override
  String get docChoose => 'Elegir un archivo';

  @override
  String get docTypes => 'PDF o imagen, hasta 20 MB';

  @override
  String get docReplace => 'toca de nuevo para cambiarlo';

  @override
  String get docName => 'Nombre del documento, por ejemplo: Vuelo de ida';

  @override
  String get docType => 'Tipo';

  @override
  String get docWhichDay => 'Qué día';

  @override
  String get docNoDate => 'Sin fecha';

  @override
  String get docOnPhone => 'Guardado en el teléfono';

  @override
  String get docKeep => 'Guardar en el teléfono';

  @override
  String get docOnPhoneHint => 'Se abre sin conexión, en el teléfono de todos';

  @override
  String get docSensitive => 'Documento sensible';

  @override
  String get docSensitiveHint => 'Oculto hasta que toques “Mostrar”';

  @override
  String get docUploading => 'Subiendo…';

  @override
  String get docUpload => 'Subir';

  @override
  String get docsTitle => 'Documentos';

  @override
  String get docsEmpty =>
      'Tarjetas de embarque, confirmaciones de reserva, seguro y pasaportes en un solo lugar.\nPuedes guardar cualquier documento en el teléfono para usarlo sin conexión.';

  @override
  String get docOpenPass => 'Abrir tarjeta de embarque';

  @override
  String get docOpenDoc => 'Abrir documento';

  @override
  String docProtected(String title) {
    return '$title · protegido';
  }

  @override
  String get docOpensAfter => 'Se abre cuando lo confirmes';

  @override
  String get docOpenFailed =>
      'No pudimos abrir el documento. Inténtalo de nuevo.';

  @override
  String get docChangeFailed => 'El cambio no se guardó. Revisa tu conexión.';

  @override
  String get docDeleteFailed => 'No se pudo eliminar. Revisa tu conexión.';

  @override
  String get docShowSensitive => 'Documento sensible · Mostrar';

  @override
  String get open => 'Abrir';

  @override
  String get docKept => 'Se abre sin conexión';

  @override
  String get docKeeping => 'Guardando en el teléfono de todos…';

  @override
  String get docWillKeep => 'Se guardará en el teléfono de todos';

  @override
  String get docDeleteForever => 'Eliminar para siempre';

  @override
  String get docDelete => 'Eliminar documento';

  @override
  String get settingsPrivacy => 'Privacidad y cuenta';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyPolicyHint => 'Qué se guarda y quién lo recibe';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountHint => 'Tu cuenta, tus viajes y tus documentos';

  @override
  String get deleteAccountShared => 'Viajes compartidos que organizas';

  @override
  String deleteAccountPeople(int count) {
    return '$count viajeros';
  }

  @override
  String get deleteAccountKeepTrip => 'Sigue sin mí';

  @override
  String get deleteAccountDropTrip => 'Eliminar para todos';

  @override
  String get deleteAccountDropHint =>
      'Los demás viajeros también lo pierden, para siempre';

  @override
  String deleteAccountHeir(String name) {
    return 'Lo organizará $name';
  }

  @override
  String get deleteAccountChange => 'Cambiar';

  @override
  String deleteAccountPickHeir(String trip) {
    return '¿Quién organizará $trip?';
  }

  @override
  String get deleteAccountGone => 'Se elimina para siempre';

  @override
  String get deleteAccountGoneAccount => 'Tu cuenta';

  @override
  String deleteAccountGoneTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viajes que son solo tuyos',
      one: '1 viaje que es solo tuyo',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountGoneDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documentos que subiste',
      one: '1 documento que subiste',
    );
    return '$_temp0';
  }

  @override
  String get listComma => ', ';

  @override
  String get deleteAccountStays =>
      'Se queda en los viajes compartidos, sin tu nombre';

  @override
  String get deleteAccountStaysBody => 'Lugares, plan, alojamiento y gastos';

  @override
  String get deleteAccountContinue => 'Continuar para eliminar';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountBody => 'Ocurre ahora mismo y no se puede deshacer.';

  @override
  String get deleteAccountForever => 'Eliminar para siempre';

  @override
  String get deleteAccountBusy => 'Eliminando tu cuenta';

  @override
  String get deleteAccountDone => 'Tu cuenta se eliminó.';

  @override
  String get deleteAccountDoneApple =>
      'Tu cuenta se eliminó. Para quitar también la app de tu cuenta de Apple: Ajustes del iPhone, tu nombre, Iniciar sesión con Apple.';

  @override
  String get deleteAccountFailed =>
      'Tu cuenta no se eliminó por completo. Inténtalo de nuevo.';

  @override
  String get deleteAccountOutdated =>
      'Cambiaron los viajeros de uno de tus viajes. Revisa tus elecciones e inténtalo de nuevo.';

  @override
  String get travelerDeleted => 'Ya no viaja';

  @override
  String get inviteHeading => 'Invitaciones';

  @override
  String get inviteWaitingTitle => 'Tienes una invitación';

  @override
  String get inviteWaiting => 'Te espera una invitación a un viaje';

  @override
  String get inviteOwnTrip => 'O empieza tu propio viaje';

  @override
  String get inviteLabel => 'Invitación a un viaje';

  @override
  String inviteFrom(String name) {
    return 'Invitación de $name';
  }

  @override
  String inviteToTrip(String trip) {
    return 'Invitación a $trip';
  }

  @override
  String get inviteJoin => 'Unirme';

  @override
  String get inviteJoinTrip => 'Unirme al viaje';

  @override
  String get inviteDecline => 'No, gracias';

  @override
  String get inviteReport => 'Denunciar o bloquear';

  @override
  String get inviteWhatOpens =>
      'Al unirte, podrás ver y editar el plan, los lugares, los gastos y los documentos.';

  @override
  String get inviteWhatTheySee =>
      'Los demás viajeros verán tu nombre y tu correo.';

  @override
  String get inviteBlockedThere => 'En este viaje hay alguien que bloqueaste.';

  @override
  String inviteJoined(String trip) {
    return '$trip ya está en tus viajes';
  }

  @override
  String get inviteDeclined => 'Invitación rechazada';

  @override
  String travelersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n viajeros',
      one: '1 viajero',
    );
    return '$_temp0';
  }

  @override
  String get travelerInviteWaits => 'Esperando respuesta';

  @override
  String get travelerInviteDeclined => 'Rechazada';

  @override
  String travelersInvitedAgain(String name) {
    return '$name volverá cuando acepte la invitación';
  }

  @override
  String get travelersYouBlocked =>
      'Bloqueaste a esta persona. Para invitarla, primero desbloquéala en Ajustes.';

  @override
  String reportName(String name) {
    return 'Denunciar a $name';
  }

  @override
  String get reportContent => 'Denunciar esto';

  @override
  String get reportTitle => '¿Qué ocurre?';

  @override
  String get reportPrivate =>
      'Tu denuncia solo llega al equipo de Tripalm. Los demás viajeros no la verán.';

  @override
  String get reportSpam => 'Spam o estafa';

  @override
  String get reportHarassment => 'Acoso o amenazas';

  @override
  String get reportOffensive => 'Contenido sexual u ofensivo';

  @override
  String get reportImpersonation => 'Se hace pasar por otra persona';

  @override
  String get reportOther => 'Otra cosa';

  @override
  String get reportDetails => 'Más detalles (opcional)';

  @override
  String get reportSend => 'Enviar denuncia';

  @override
  String get reportFailed =>
      'La denuncia no se envió. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get reportSent => 'Gracias, tu denuncia se envió';

  @override
  String get reportSentBody =>
      'La revisaremos pronto. El contenido que incumple las normas se elimina, y quien las incumple puede perder su cuenta.';

  @override
  String get reportDone => 'Listo';

  @override
  String get block => 'Bloquear';

  @override
  String blockName(String name) {
    return 'Bloquear a $name';
  }

  @override
  String get blockNameHint => 'Sin nuevas invitaciones entre ustedes';

  @override
  String blockTitle(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String get blockInvites =>
      'Sin nuevas invitaciones entre ustedes, en ninguna dirección.';

  @override
  String get blockSilent => 'La persona no recibe ningún aviso.';

  @override
  String get blockTrips => '¿Qué pasa con los viajes que comparten?';

  @override
  String get blockTripMine => 'Lo organizas tú';

  @override
  String blockTripOf(String name) {
    return 'Lo organiza $name';
  }

  @override
  String blockRemove(String name) {
    return 'Quitar a $name';
  }

  @override
  String get blockKeep => 'Mantener';

  @override
  String get blockLeave => 'Salir';

  @override
  String get blockStay => 'Quedarme';

  @override
  String blockDone(String name) {
    return 'Bloqueaste a $name';
  }

  @override
  String get blockedPeople => 'Personas que bloqueaste';

  @override
  String get blockedPeopleHint => 'Y cómo desbloquearlas';

  @override
  String get blockedNone =>
      'No bloqueaste a nadie. Puedes bloquear a alguien desde una invitación o desde sus detalles en la lista de viajeros.';

  @override
  String blockedSince(String date) {
    return 'Bloqueo desde el $date';
  }

  @override
  String get unblock => 'Desbloquear';

  @override
  String get terms => 'Términos de uso';

  @override
  String get termsHint => 'Las normas de la app';

  @override
  String get termsTitle => 'Unas normas\nantes de salir';

  @override
  String get termsKnown => 'Invita solo a personas que conozcas.';

  @override
  String get termsRespect =>
      'Nada de acoso, amenazas, odio ni contenido sexual.';

  @override
  String get termsOwn => 'Añade solo lo que tengas derecho a compartir.';

  @override
  String get termsReport =>
      'Puedes denunciar contenido y bloquear a personas. Quien incumpla las normas puede perder su cuenta.';

  @override
  String get termsAgree => 'Aceptar y continuar';

  @override
  String termsAgreeNote(String button) {
    return 'Al tocar “$button” aceptas los términos de uso. Lee también la política de privacidad.';
  }
}
