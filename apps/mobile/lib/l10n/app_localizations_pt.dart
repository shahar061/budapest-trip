// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Tripalm';

  @override
  String get signInPitch =>
      'Todos os planos, lugares e gastos da sua viagem, no seu bolso. Mesmo sem sinal.';

  @override
  String signInMissingConfig(String names) {
    return 'Faltam configurações de compilação: $names';
  }

  @override
  String get signInApple => 'Continuar com a Apple';

  @override
  String get signInGoogle => 'Continuar com o Google';

  @override
  String get signInReviewer => 'Acesso para revisores das lojas de apps';

  @override
  String get signInEmail => 'E-mail';

  @override
  String get signInPassword => 'Senha';

  @override
  String get signInSubmit => 'Entrar';

  @override
  String get signInInvitedOnly =>
      'Só quem foi convidado para uma viagem pode vê-la';

  @override
  String signInFailed(String message) {
    return 'Não foi possível entrar: $message';
  }

  @override
  String get tripsComing => 'Próximas';

  @override
  String get tripsPast => 'Anteriores';

  @override
  String get newTrip => 'Nova viagem';

  @override
  String get myAccount => 'Minha conta';

  @override
  String get signOut => 'Sair';

  @override
  String get photoCredit => 'Foto';

  @override
  String get anotherPhoto => 'Outra foto';

  @override
  String get countdownNow => 'Em viagem agora';

  @override
  String countdownDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltam $days dias',
      one: 'A viagem é amanhã',
    );
    return '$_temp0';
  }

  @override
  String get noTripsTitle => 'Ainda não há viagens aqui';

  @override
  String get noTripsBody =>
      'Planejando viajar? Crie uma viagem e convide quem vai com você. Tudo fica sincronizado para todos.';

  @override
  String get waitingInviteTitle => 'Esperando um convite?';

  @override
  String get waitingInviteBody =>
      'Quando alguém convidar o e-mail que você usou para entrar, o convite aparece aqui. Puxe para baixo para atualizar.';

  @override
  String get tabToday => 'Roteiro';

  @override
  String get tabPool => 'Lugares';

  @override
  String get tabMap => 'Mapa';

  @override
  String get tabMore => 'Mais';

  @override
  String get addToPool => 'Adicionar à coleção';

  @override
  String get addLink => 'Um link do TikTok, do Instagram ou de um artigo';

  @override
  String get addPlace => 'Um novo lugar';

  @override
  String get offlineBanner =>
      'Você está offline. Mostrando o que está salvo no celular; novos gastos serão salvos quando a conexão voltar.';

  @override
  String get moreChecklist => 'Antes da viagem';

  @override
  String get moreImports => 'Importações';

  @override
  String get moreStays => 'Hospedagem';

  @override
  String get moreTimeline => 'Linha do tempo';

  @override
  String get moreExpenses => 'Gastos';

  @override
  String get moreDocuments => 'Documentos';

  @override
  String get moreNotifications => 'Notificações';

  @override
  String get moreSwitchTrip => 'Trocar de viagem';

  @override
  String get settings => 'Configurações';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageHint =>
      'Vale para o app e o site em todos os seus aparelhos.';

  @override
  String get settingsLanguageAuto => 'Igual ao meu aparelho';

  @override
  String get settingsSaveFailed =>
      'Ainda não foi salvo na sua conta. Tentaremos de novo quando você estiver online.';

  @override
  String get deleteTrip => 'Excluir viagem';

  @override
  String get deleteTripHint => 'Você pode restaurá-la por 30 dias';

  @override
  String deleteTripTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get deleteTripBody =>
      'Ela desaparece para você e para todos os convidados. Você pode restaurá-la em “Excluídas recentemente” por 30 dias. Depois disso, é excluída de vez, com seus documentos e vídeos.';

  @override
  String get leaveTrip => 'Sair da viagem';

  @override
  String get leaveTripHint => 'A viagem continua para os outros';

  @override
  String leaveTripTitle(String name) {
    return 'Sair de $name?';
  }

  @override
  String get leaveTripBody =>
      'A viagem continua como está para os outros. Para voltar, alguém da viagem precisará convidar você de novo.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get undo => 'Desfazer';

  @override
  String tripDeleted(String name) {
    return '“$name” foi excluída';
  }

  @override
  String tripLeft(String name) {
    return 'Você saiu de “$name”';
  }

  @override
  String get tripRemoveFailed =>
      'Não deu certo. Verifique sua conexão e tente de novo.';

  @override
  String get recentlyDeleted => 'Excluídas recentemente';

  @override
  String recentlyDeletedCount(int count) {
    return 'Excluídas recentemente ($count)';
  }

  @override
  String get recentlyDeletedIntro =>
      'As viagens que você exclui ficam aqui por 30 dias. Ao restaurar, a viagem volta para todos que estavam nela, com tudo o que tinha.';

  @override
  String get recentlyDeletedEmpty =>
      'Nada por aqui. As viagens excluídas aparecem aqui por 30 dias.';

  @override
  String get recentlyDeletedCreatorOnly =>
      'Só quem criou a viagem a vê aqui e pode restaurá-la.';

  @override
  String get restore => 'Restaurar';

  @override
  String deletedAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Excluída há $days dias',
      one: 'Excluída ontem',
      zero: 'Excluída hoje',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Restam $days dias',
      one: 'Resta 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get tabHome => 'Viagem';

  @override
  String get homeMorning => 'Bom dia!';

  @override
  String get homeEvening => 'Boa noite';

  @override
  String get homeSetOff => 'Hora de partir!';

  @override
  String homeDayIn(String day, String city) {
    return '$day em $city';
  }

  @override
  String homeDayOf(int n, int total) {
    return 'Dia $n de $total';
  }

  @override
  String homeNowUntil(String time) {
    return 'Agora · até $time';
  }

  @override
  String get homeNow => 'Agora';

  @override
  String homeNextAt(String time) {
    return 'A seguir · $time';
  }

  @override
  String homeFirstAt(String time) {
    return 'Primeira parada · $time';
  }

  @override
  String get homeNextAnytime => 'O próximo da lista';

  @override
  String get homeAnytime => 'A qualquer hora';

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
    return 'Restam $time';
  }

  @override
  String homeIn(String time) {
    return 'Em $time';
  }

  @override
  String homeWalk(int n) {
    return 'Cerca de $n min a pé';
  }

  @override
  String homeRide(int n) {
    return 'Cerca de $n min de transporte público';
  }

  @override
  String get homeNavigate => 'Como chegar';

  @override
  String homeNavigateTo(String place) {
    return 'Como chegar a $place';
  }

  @override
  String get homeDone => 'Terminei aqui';

  @override
  String homeMarkedDone(String stop) {
    return '“$stop” foi marcado como feito';
  }

  @override
  String get homeDetails => 'Detalhes';

  @override
  String get homeLater => 'Mais tarde hoje';

  @override
  String get homeFullPlan => 'Roteiro completo';

  @override
  String homeMoreStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'e mais $n paradas',
      one: 'e mais 1 parada',
    );
    return '$_temp0';
  }

  @override
  String get homeDocsToday => 'Documentos para hoje';

  @override
  String get homeAllDocs => 'Todos os documentos';

  @override
  String get homeSpentToday => 'Gasto de hoje';

  @override
  String get homeAddExpense => 'Adicionar gasto';

  @override
  String homeAbout(String amount) {
    return 'Cerca de $amount';
  }

  @override
  String get homeTonight => 'Esta noite';

  @override
  String get homeNoHotel => 'Sem hospedagem';

  @override
  String get homeAddHotel => 'Adicionar hotel';

  @override
  String get homeBackToHotel => 'Voltar ao hotel';

  @override
  String get homeCall => 'Ligar';

  @override
  String get homeDayDone => 'Por hoje é só';

  @override
  String get homeDayDoneHint => 'Todas as paradas de hoje ficaram para trás';

  @override
  String get homeFreeDay => 'Um dia livre';

  @override
  String homeFreeDayHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares esperam na coleção',
      one: '1 lugar espera na coleção',
      zero: 'Adicione alguns lugares ao roteiro',
    );
    return '$_temp0';
  }

  @override
  String get homeOpenPool => 'Abrir a coleção';

  @override
  String homeTomorrow(String day) {
    return 'Amanhã, $day';
  }

  @override
  String get homeTomorrowFree => 'Amanhã ainda está livre';

  @override
  String get homeBefore => 'Antes da viagem';

  @override
  String get homeMissing => 'Ainda falta';

  @override
  String homeNoBed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n noites sem hospedagem',
      one: '1 noite sem hospedagem',
    );
    return '$_temp0';
  }

  @override
  String homeEmptyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias ainda estão vazios',
      one: '1 dia ainda está vazio',
    );
    return '$_temp0';
  }

  @override
  String get homeAdd => 'Adicionar';

  @override
  String get homePlan => 'Planejar';

  @override
  String get homePlannedDays => 'Dias planejados';

  @override
  String homeOf(int n, int total) {
    return '$n de $total';
  }

  @override
  String get homeToPlan => 'Abrir o roteiro';

  @override
  String get homeDocs => 'Documentos';

  @override
  String homeDocsSaved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n salvos',
      one: '1 salvo',
      zero: 'Nenhum ainda',
    );
    return '$_temp0';
  }

  @override
  String homeOffline(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n offline',
      zero: 'Nenhum offline',
    );
    return '$_temp0';
  }

  @override
  String get homeAfterTitle => 'Que viagem!';

  @override
  String homeDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get homeStops => 'paradas';

  @override
  String get homeDays => 'dias';

  @override
  String get homeExpenses => 'gastos';

  @override
  String get homeSettle => 'Acertar as contas';

  @override
  String homeOwes(String from, String to) {
    return 'Paga: $from · Recebe: $to';
  }

  @override
  String get homeEven => 'Contas acertadas, ninguém deve nada';

  @override
  String get homeSpentTotal => 'Gasto total';

  @override
  String get homeAllExpenses => 'Todos os gastos';

  @override
  String get homeMissed => 'Ficou para depois';

  @override
  String homeMissedHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares ficaram na coleção para a próxima',
      one: '1 lugar ficou na coleção para a próxima',
    );
    return '$_temp0';
  }

  @override
  String get homeWhereNext => 'Qual é o próximo destino?';

  @override
  String get homeStartList => 'Faça uma lista para antes da viagem';

  @override
  String get homeAllTasksDone => 'Todas as tarefas estão feitas';

  @override
  String get homeNextTask => 'Próxima tarefa';

  @override
  String homeDue(String date) {
    return 'Até $date';
  }

  @override
  String get homeTaskDone => 'Feito';

  @override
  String get homeStart => 'Começar';

  @override
  String get homeWholeList => 'Ver lista';

  @override
  String get homeSaveFailed =>
      'Isso não foi salvo. Verifique sua conexão e tente de novo.';

  @override
  String get noteFree => 'Nota livre';

  @override
  String get noteNew => 'Nova nota';

  @override
  String get noteEdit => 'Editar nota';

  @override
  String get noteText => 'Qual é o plano?';

  @override
  String get noteHint => 'Por exemplo: compras no centro';

  @override
  String get noteDay => 'Que dia?';

  @override
  String get noteWhen => 'Quando?';

  @override
  String get noteNoTime => 'Sem horário';

  @override
  String get noteFrom => 'Das';

  @override
  String get noteTo => 'Até (opcional)';

  @override
  String get noteDetails => 'Detalhes (opcional)';

  @override
  String noteAdd(int day) {
    return 'Adicionar ao dia $day';
  }

  @override
  String get noteSave => 'Salvar';

  @override
  String get noteSaving => 'Salvando…';

  @override
  String get noteDelete => 'Excluir';

  @override
  String get noteNeedsText => 'Escreva algo primeiro.';

  @override
  String get noteBadEnd => 'O horário de término precisa ser depois do início.';

  @override
  String get noteFailed =>
      'A nota não foi salva. Verifique sua conexão e tente de novo.';

  @override
  String get noteDeleteFailed =>
      'A nota não foi excluída. Verifique sua conexão e tente de novo.';

  @override
  String noteDayChip(int day, String date) {
    return 'Dia $day · $date';
  }

  @override
  String get travelers => 'Viajantes';

  @override
  String travelersOnTrip(int n) {
    return 'Na viagem ($n)';
  }

  @override
  String get travelersInvited => 'Convites enviados';

  @override
  String get travelersFormer => 'Já fizeram parte da viagem';

  @override
  String travelerMe(String name) {
    return '$name (eu)';
  }

  @override
  String get travelerNoName => 'Sem nome';

  @override
  String get travelerOrganizer => 'Organiza a viagem';

  @override
  String get travelerCompanion => 'Pode editar e convidar';

  @override
  String get travelerSince => 'Desde';

  @override
  String get travelerPaid => 'Pago';

  @override
  String get travelerTasks => 'Tarefas';

  @override
  String get travelerRename => 'Mudar o nome nesta viagem';

  @override
  String get travelerRenameTitle => 'Que nome mostrar?';

  @override
  String get travelerSave => 'Salvar';

  @override
  String get travelerHandOver => 'Passar a organização da viagem';

  @override
  String travelerHandOverTitle(String name) {
    return 'Passar a organização para $name?';
  }

  @override
  String get travelerHandOverBody =>
      'Só quem organiza a viagem pode remover viajantes e excluir a viagem. Você não poderá retomar essa função por conta própria.';

  @override
  String travelerHandedOver(String name) {
    return 'Agora $name organiza a viagem';
  }

  @override
  String get travelerRemove => 'Remover da viagem';

  @override
  String travelerRemoveTitle(String name) {
    return 'Remover $name da viagem?';
  }

  @override
  String travelerRemoveAccess(String name) {
    return 'A viagem desaparece do celular de $name, sem nenhuma notificação.';
  }

  @override
  String get travelerRemoveKeeps =>
      'Os lugares, documentos e gastos que essa pessoa adicionou continuam na viagem.';

  @override
  String travelerRemoveTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tarefas abertas voltam a ficar livres para qualquer pessoa.',
      one: 'Uma tarefa aberta volta a ficar livre para qualquer pessoa.',
    );
    return '$_temp0';
  }

  @override
  String get travelerOpenBalance => 'Saldo em aberto';

  @override
  String get travelerOpenBalanceHint =>
      'Continua no resumo de gastos depois da remoção.';

  @override
  String travelerRemoved(String name) {
    return '$name não está mais na viagem';
  }

  @override
  String get travelerBringBack => 'Trazer de volta';

  @override
  String get travelerFormerHint =>
      'Os gastos e lugares dessa pessoa continuam aqui';

  @override
  String get travelerOnlyOrganizer =>
      'Só quem organiza a viagem pode remover viajantes.';

  @override
  String get travelerOrganizerLeaves =>
      'Para sair da viagem, primeiro passe a organização para outra pessoa.';

  @override
  String get travelersAdd => 'Adicionar viajantes';

  @override
  String get travelersAddMail => 'Convidar por e-mail';

  @override
  String get travelersAddHint =>
      'O e-mail que a pessoa usa para entrar. O convite fica no app dela esperando uma resposta.';

  @override
  String get travelersAddTell =>
      'O app não envia e-mail, então avise a pessoa você mesmo.';

  @override
  String get travelersInvite => 'Convidar';

  @override
  String get travelersBadMail => 'Isso não parece um endereço de e-mail.';

  @override
  String get travelersAlready => 'Esse e-mail já está na viagem.';

  @override
  String get travelersBlocked =>
      'Quem organiza a viagem removeu esta pessoa, e só quem organiza pode trazê-la de volta.';

  @override
  String get travelersInviteSaved => 'Convite salvo';

  @override
  String get travelersInviteCanceled => 'Convite cancelado';

  @override
  String get travelersFailed =>
      'Isso não foi salvo. Verifique sua conexão e tente de novo.';

  @override
  String get nameNotAllowed =>
      'Esse nome contém uma palavra ofensiva. Escolha outro.';

  @override
  String travelersSee(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n viajantes, abrir a lista',
      one: '1 viajante, abrir a lista',
    );
    return '$_temp0';
  }

  @override
  String get tripGone => 'Você não tem mais acesso a esta viagem';

  @override
  String homeLeaveAt(String time) {
    return 'Saia às $time';
  }

  @override
  String get homeLeaveNow => 'Hora de sair';

  @override
  String homeWalkExact(int n) {
    return '$n min a pé';
  }

  @override
  String homeDriveExact(int n) {
    return '$n min de carro';
  }

  @override
  String homeLines(int n, String lines) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Linhas $lines',
      one: 'Linha $lines',
    );
    return '$_temp0';
  }

  @override
  String get wxClear => 'Céu limpo';

  @override
  String get wxPartly => 'Parcialmente nublado';

  @override
  String get wxCloudy => 'Nublado';

  @override
  String get wxFog => 'Neblina';

  @override
  String get wxRain => 'Chuva';

  @override
  String get wxSnow => 'Neve';

  @override
  String get wxStorm => 'Tempestade';

  @override
  String wxFrom(String sky, String time) {
    return '$sky a partir das $time';
  }

  @override
  String wxUntil(String sky, String time) {
    return '$sky até as $time';
  }

  @override
  String wxBetween(String sky, String from, String to) {
    return '$sky das $from às $to';
  }

  @override
  String wxAtStop(String sky, int chance) {
    return '$sky durante a sua visita, $chance% de chance';
  }

  @override
  String wxDayNight(String max, String min) {
    return '$max de dia, $min à noite';
  }

  @override
  String get wxHours => 'Hora a hora';

  @override
  String get wxTitle => 'Clima';

  @override
  String get wxPlanned => 'Seu roteiro';

  @override
  String wxSunset(String time) {
    return 'Pôr do sol $time';
  }

  @override
  String wxWind(int speed) {
    return 'Vento de até $speed km/h';
  }

  @override
  String wxUpdated(String time) {
    return 'Atualizado $time';
  }

  @override
  String get wxForecast => 'A previsão';

  @override
  String get wxTomorrow => 'A previsão chega amanhã';

  @override
  String wxArrives(String date) {
    return 'A previsão chega em $date';
  }

  @override
  String wxOnwards(String day) {
    return 'A partir de $day';
  }

  @override
  String get wxEstimate =>
      'Com mais de uma semana de antecedência, é uma estimativa. Ela se atualiza sozinha.';

  @override
  String get wxMorning => 'De manhã';

  @override
  String get wxNoon => 'A partir do meio-dia';

  @override
  String get wxNoHours => 'Ainda não há previsão hora a hora para este dia.';

  @override
  String wxMoreDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mais $n dias no roteiro',
      one: 'Mais 1 dia no roteiro',
    );
    return '$_temp0';
  }

  @override
  String get homeLate => 'Atraso';

  @override
  String get lateTitle => 'Vai se atrasar? Vamos ajustar o dia';

  @override
  String lateHowLong(String stop) {
    return 'Quanto tempo a mais em “$stop”?';
  }

  @override
  String get lateHowMuch => 'De quanto será o atraso?';

  @override
  String get lateHour => '1 hora';

  @override
  String lateWas(String time) {
    return 'Antes $time';
  }

  @override
  String get lateBooked => 'Tem ingresso ou documento, mantém o horário';

  @override
  String get lateSame => 'Sem mudança';

  @override
  String lateRoom(int n, String stop) {
    return 'Você terá $n min em “$stop”.';
  }

  @override
  String lateLeave(String stop, String time) {
    return 'Saia para “$stop” por volta das $time.';
  }

  @override
  String lateMissed(String stop) {
    return 'Você não vai chegar a tempo em “$stop”.';
  }

  @override
  String get lateMidnight =>
      'Assim o dia passa da meia-noite. Escolha menos tempo ou pule uma parada.';

  @override
  String get lateNoDocs =>
      'Não conseguimos verificar quais paradas têm ingresso, então o dia não pode ser ajustado agora.';

  @override
  String lateMove(String time) {
    return 'Adiar $time';
  }

  @override
  String lateStay(String time) {
    return 'Ficar mais $time';
  }

  @override
  String lateSkip(String stop) {
    return 'Pular “$stop”';
  }

  @override
  String lateMoved(String time) {
    return 'O dia foi adiado em $time';
  }

  @override
  String lateStayed(String time) {
    return 'Você fica mais $time';
  }

  @override
  String lateSkipped(String stop) {
    return 'Você pulou “$stop”. Continua no dia, sem horário';
  }

  @override
  String get partMorning => 'Manhã';

  @override
  String get partNoon => 'Tarde';

  @override
  String get partEvening => 'Noite';

  @override
  String get partMorningHours => 'até 12:00';

  @override
  String get partNoonHours => 'das 12:00 às 17:00';

  @override
  String get partEveningHours => 'a partir das 17:00';

  @override
  String get partEmpty =>
      'Livre. Arraste uma parada para cá ou adicione um lugar';

  @override
  String get stopDrag => 'Arraste para reordenar';

  @override
  String get stopDetails => 'Detalhes do lugar e como chegar';

  @override
  String get stopPart => 'Parte do dia';

  @override
  String get stopTime => 'Horário';

  @override
  String get stopNoTime => 'Sem horário';

  @override
  String get stopSetTime => 'Definir horário';

  @override
  String get stopEarlier => '15 minutos antes';

  @override
  String get stopLater => '15 minutos depois';

  @override
  String get stopLength => 'Duração';

  @override
  String get stopDay => 'Dia';

  @override
  String get stopRemove => 'Remover do dia';

  @override
  String get stopSave => 'Salvar';

  @override
  String get stopClose => 'Fechar';

  @override
  String stopSaved(String stop) {
    return '$stop: alterações salvas';
  }

  @override
  String stopMovedTo(String stop, String time) {
    return '$stop às $time';
  }

  @override
  String get stopOrdered => 'A ordem foi atualizada';

  @override
  String stopMovedDay(String stop, int day) {
    return '$stop passou para o dia $day';
  }

  @override
  String stopRemoved(String stop) {
    return '$stop saiu do dia';
  }

  @override
  String stopRemovedInPool(String stop) {
    return '$stop saiu do dia e continua na coleção';
  }

  @override
  String get mapSearchHint => 'Buscar no mapa';

  @override
  String get mapClearSearch => 'Limpar busca';

  @override
  String get mapPickDay => 'Escolha um dia';

  @override
  String get mapWholePool => 'Toda a coleção';

  @override
  String mapDay(int day) {
    return 'Dia $day';
  }

  @override
  String mapDayDate(int day, String date) {
    return 'Dia $day · $date';
  }

  @override
  String mapShownCount(int shown, int total) {
    return '$shown de $total lugares';
  }

  @override
  String get mapShowAll => 'Limpar';

  @override
  String get mapNoneInCategories =>
      'Não há lugares aqui nas categorias escolhidas.';

  @override
  String get mapNoResults => 'Nenhum lugar assim nesta viagem.';

  @override
  String get mapNoLocation => 'Sem localização';

  @override
  String addedBy(String name) {
    return 'Adicionado por $name';
  }

  @override
  String get save => 'Salvar';

  @override
  String get saving => 'Salvando…';

  @override
  String get delete => 'Excluir';

  @override
  String get edit => 'Editar';

  @override
  String get close => 'Fechar';

  @override
  String get copy => 'Copiar';

  @override
  String get change => 'Mudar';

  @override
  String get back => 'Voltar';

  @override
  String get remove => 'Remover';

  @override
  String get clear => 'Limpar';

  @override
  String get search => 'Buscar';

  @override
  String get sending => 'Enviando…';

  @override
  String get all => 'Tudo';

  @override
  String get me => 'Eu';

  @override
  String get other => 'Outro';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get loadFailed => 'Não foi possível carregar';

  @override
  String get saveFailed =>
      'Não foi possível salvar. Verifique sua conexão e tente de novo.';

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
    return 'Dia $day';
  }

  @override
  String weekdayShort(String day) {
    return '$day';
  }

  @override
  String dateRange(String from, String to) {
    return '$from a $to';
  }

  @override
  String get today => 'Hoje';

  @override
  String get notesLabel => 'Notas';

  @override
  String get notesOptional => 'Notas (opcional)';

  @override
  String get notALink => 'Isso não parece um link.';

  @override
  String get noLocation => 'Sem localização';

  @override
  String get openInMaps => 'Abrir no Google Maps';

  @override
  String get nights => 'Noites';

  @override
  String nightsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n noites',
      one: '1 noite',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get catFood => 'Comida';

  @override
  String get catBaths => 'Termas';

  @override
  String get catSight => 'Atrações';

  @override
  String get catMarket => 'Mercados';

  @override
  String get catShopping => 'Compras';

  @override
  String get catNightlife => 'Bares';

  @override
  String get modeWalk => 'A pé';

  @override
  String get modeTransit => 'Transporte público';

  @override
  String get modeCar => 'Carro';

  @override
  String get expAttractions => 'Atrações';

  @override
  String get expTransport => 'Transporte';

  @override
  String get expShopping => 'Compras';

  @override
  String get expLodging => 'Hospedagem';

  @override
  String get docFlights => 'Voos';

  @override
  String get docFlight => 'Voo';

  @override
  String get docLodging => 'Hospedagem';

  @override
  String get docTickets => 'Ingressos';

  @override
  String get docTicket => 'Ingresso';

  @override
  String get docInsurance => 'Seguro';

  @override
  String get docPassports => 'Passaportes';

  @override
  String get docPassport => 'Passaporte';

  @override
  String get docOne => 'Documento';

  @override
  String get payPaid => 'Pago';

  @override
  String get payAtProperty => 'Pagar no local';

  @override
  String get stayDirect => 'Direto';

  @override
  String get srcTiktok => 'TikTok';

  @override
  String get srcInstagram => 'Instagram';

  @override
  String get srcArticle => 'Artigo';

  @override
  String get srcText => 'Texto';

  @override
  String get srcVideo => 'Vídeo';

  @override
  String get srcLink => 'Link';

  @override
  String get importQueued => 'Na fila';

  @override
  String get importReadingArticle => 'Lendo';

  @override
  String get importDownloading => 'Lendo o vídeo';

  @override
  String get importListening => 'Ouvindo';

  @override
  String get importFinding => 'Procurando lugares';

  @override
  String get importReady => 'Pronto';

  @override
  String get importFailed => 'Falhou';

  @override
  String get kindFlight => 'Voo';

  @override
  String get kindLodging => 'Hospedagem';

  @override
  String get kindTransport => 'Trajeto';

  @override
  String get kindNote => 'Nota';

  @override
  String get errSignIn => 'Você precisa entrar de novo.';

  @override
  String get errOffline =>
      'Sem conexão. Verifique sua internet e tente de novo.';

  @override
  String errServer(int code) {
    return 'Algo deu errado ($code). Tente de novo.';
  }

  @override
  String get errBusy => 'Solicitações demais. Tente de novo daqui a pouco.';

  @override
  String get searchLimitPerson =>
      'Você atingiu seu limite de buscas por enquanto. Cole um link do Google Maps, marque o lugar no mapa ou tente de novo amanhã.';

  @override
  String get searchLimitApp =>
      'O app já usou todas as buscas deste mês. Cole um link do Google Maps ou marque o lugar no mapa.';

  @override
  String get errMapsLink => 'Não encontramos uma localização nesse link.';

  @override
  String get errDocOffline =>
      'Este documento não está salvo no celular e não há conexão.';

  @override
  String get errDocNoApp =>
      'Nenhum app neste celular consegue abrir este arquivo.';

  @override
  String get errDocTooBig => 'O arquivo tem mais de 20 MB.';

  @override
  String get errStayNoRate =>
      'O hotel foi salvo, mas não há taxa de câmbio, então o gasto não foi adicionado.';

  @override
  String get errRateRetry =>
      'Não há taxa de câmbio para esta moeda. Verifique sua conexão e tente de novo.';

  @override
  String get errRate => 'Não há taxa de câmbio para esta moeda.';

  @override
  String get errTripGone => 'Esta viagem não está mais disponível';

  @override
  String get poolTitle => 'Nossos lugares';

  @override
  String get poolSearch => 'Buscar na coleção';

  @override
  String poolAll(int n) {
    return 'Todos: $n';
  }

  @override
  String get poolPutOnDay => 'Adicionar a um dia';

  @override
  String get poolFindLocation => 'Encontrar localização';

  @override
  String get poolDelete => 'Excluir da coleção';

  @override
  String poolMissing(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares estão sem localização',
      one: '1 lugar está sem localização',
    );
    return '$_temp0';
  }

  @override
  String get poolFindNow => 'Buscar agora';

  @override
  String get poolHintTitle => 'Viu um vídeo legal?';

  @override
  String get poolHintBody =>
      'Cole um link do TikTok, do Instagram ou de um artigo e encontramos os lugares citados';

  @override
  String get poolFromVideo => 'De um vídeo';

  @override
  String get poolFromArticle => 'De um artigo';

  @override
  String importTextShort(int n) {
    return 'O texto precisa ter pelo menos $n caracteres.';
  }

  @override
  String get importTextTitle => 'Colar texto';

  @override
  String get importLinkTitle => 'Importar de um link';

  @override
  String get importTextIntro =>
      'Um artigo só para assinantes ou uma mensagem com dicas? Cole o texto e encontramos os lugares citados.';

  @override
  String get importLinkIntro =>
      'Um vídeo do TikTok ou do Instagram, ou um artigo com dicas. Encontramos os lugares e sugerimos adicioná-los à coleção.';

  @override
  String get importTextHint => 'Cole o texto aqui';

  @override
  String get importPaste => 'Colar';

  @override
  String get importHaveLink => 'Tenho um link';

  @override
  String get importNoLink => 'Sem link? Cole o texto';

  @override
  String get importFind => 'Encontrar lugares';

  @override
  String get importNewLink => 'Novo link';

  @override
  String importLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Restam $n importações grátis',
      one: 'Resta 1 importação grátis',
    );
    return '$_temp0';
  }

  @override
  String get importLimitTrip =>
      'Você usou todas as importações grátis desta viagem. Os lugares encontrados ficam, e você pode continuar adicionando lugares manualmente.';

  @override
  String get importLimitPerson =>
      'Você usou todas as suas importações grátis deste ano. Os lugares encontrados ficam, e você pode continuar adicionando lugares manualmente.';

  @override
  String get importLimitApp =>
      'O app já usou todas as importações deste mês. Elas voltam no dia 1º, e você pode continuar adicionando lugares manualmente.';

  @override
  String get importCaptionOnly =>
      'Estes lugares vêm da legenda da publicação, não do vídeo em si.';

  @override
  String get aiAskTitle => 'Enviar isto para a IA?';

  @override
  String get aiAskIntro =>
      'É assim que encontramos os lugares. Não envie conteúdo com dados pessoais.';

  @override
  String get aiAskWhat => 'O que é enviado';

  @override
  String get aiAskWhatBody =>
      'O vídeo e a legenda, ou o artigo ou texto que você colou, e o destino da sua viagem';

  @override
  String get aiAskWho => 'Quem recebe';

  @override
  String get aiAskWhoBody => 'OpenRouter e Google, serviços externos de IA';

  @override
  String get aiAskNot => 'O que não é enviado';

  @override
  String get aiAskNotBody => 'Seu nome, seu e-mail e seus documentos';

  @override
  String get aiAskAllowAndFind => 'Permitir e encontrar lugares';

  @override
  String get aiAskAllow => 'Permitir';

  @override
  String get aiAskNotNow => 'Agora não';

  @override
  String get aiAskOnce =>
      'Perguntamos só uma vez. Você pode mudar isso em Configurações.';

  @override
  String get aiDeclinedTitle => 'Nada foi enviado.';

  @override
  String get aiDeclinedBody =>
      'Sem permissão não podemos procurar lugares em uma importação, mas você sempre pode adicionar um lugar manualmente.';

  @override
  String get aiPermissionNeeded =>
      'As importações precisam da sua permissão para serem enviadas à IA.';

  @override
  String get aiPermissionFailed =>
      'Sua resposta não foi salva. Verifique sua conexão e tente de novo.';

  @override
  String get settingsAiImport => 'Importações com IA';

  @override
  String get settingsAiImportHint =>
      'As importações são enviadas ao OpenRouter e ao Google';

  @override
  String get placeAbout => 'Sobre o lugar';

  @override
  String get placeAboutByAi => 'Escrito por IA, pode conter erros';

  @override
  String get placeAboutOffer => 'Escrever descrições dos lugares';

  @override
  String get aiPlacesTitle => 'Descrever seus lugares com IA?';

  @override
  String get aiPlacesIntro =>
      'Algumas palavras sobre cada lugar da coleção, inclusive os que você adicionar depois.';

  @override
  String get aiPlacesWhatBody =>
      'Os nomes, tipos e endereços dos lugares das suas viagens, os destinos e o que suas importações disseram sobre os lugares';

  @override
  String get aiPlacesAllow => 'Permitir e escrever descrições';

  @override
  String get settingsAiPlaces => 'Descrições de lugares com IA';

  @override
  String get settingsAiPlacesHint =>
      'Os dados dos lugares da coleção são enviados ao OpenRouter e ao Google';

  @override
  String get settingsShareUsage => 'Compartilhar uso e falhas';

  @override
  String get settingsShareUsageHint =>
      'Quais telas são abertas e o que falhou, nunca o que está nas suas viagens';

  @override
  String get importByHand => 'Adicionar um lugar manualmente';

  @override
  String get importEmpty =>
      'Nada importado ainda.\nCole um link de um vídeo ou artigo e encontramos os lugares citados.';

  @override
  String importAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares adicionados à coleção',
      one: '1 lugar adicionado à coleção',
    );
    return '$_temp0';
  }

  @override
  String importUpdated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares atualizados',
      one: '1 lugar atualizado',
    );
    return '$_temp0';
  }

  @override
  String importUpdatedAndAdded(String updated, int n) {
    return '$updated, novos: $n';
  }

  @override
  String importSaveAdd(int n) {
    return 'Adicionar à coleção ($n)';
  }

  @override
  String importSaveUpdate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Atualizar $n lugares',
      one: 'Atualizar 1 lugar',
    );
    return '$_temp0';
  }

  @override
  String importSaveBoth(String update, int n) {
    return '$update e adicionar $n';
  }

  @override
  String get importNoneFound => 'Não encontramos lugares neste link.';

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
  String get importKnown => 'Já na sua coleção';

  @override
  String importKnownHint(int n) {
    return '$n · vamos incluir esta fonte neles';
  }

  @override
  String get importFresh => 'Lugares novos';

  @override
  String get importDone => 'Já adicionados';

  @override
  String get importWait =>
      'Leva cerca de um minuto. Você pode fechar; continuamos por aqui, e você encontra tudo em “Mais” > “Importações”.';

  @override
  String get importUnreadable => 'Não conseguimos ler o link';

  @override
  String get importUnreadableHint =>
      'Pode ser privado, só para assinantes ou estar indisponível. Tente de novo, ou copie o texto e cole como uma nova importação.';

  @override
  String get importRetrying => 'Tentando…';

  @override
  String get importInPool => 'Na coleção';

  @override
  String get importHaveIt => 'Já temos este?';

  @override
  String get importJoins => 'Junta-se a ';

  @override
  String get joinTitle => 'Que lugar é este?';

  @override
  String joinMeters(int n) {
    return 'A $n m do lugar encontrado';
  }

  @override
  String joinKm(String n) {
    return 'A $n km do lugar encontrado';
  }

  @override
  String get joinNoneNear =>
      'Nenhum lugar próximo na coleção. Você pode buscar pelo nome.';

  @override
  String get joinNoResults => 'Não encontrado na coleção.';

  @override
  String get joinSearch => 'Outro lugar da coleção';

  @override
  String get joinNone => 'Nenhum destes';

  @override
  String get joinAsNew => 'Adicionar como novo lugar';

  @override
  String joinTo(String name) {
    return 'Juntar a $name';
  }

  @override
  String placeDeleteTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String placeDeleteBody(String days) {
    return 'Este lugar está planejado: $days. Ao excluir, ele também sai do roteiro.';
  }

  @override
  String placeDeleted(String name) {
    return '$name saiu da coleção';
  }

  @override
  String placeDeletedBoth(String name) {
    return '$name saiu da coleção e do roteiro';
  }

  @override
  String placeDeleteFailed(String name) {
    return 'Não foi possível excluir $name. Verifique sua conexão e tente de novo.';
  }

  @override
  String get placeWhichDay => 'Que dia?';

  @override
  String placeAddedTo(String name, String day) {
    return '$name entrou no roteiro: $day';
  }

  @override
  String get placeNeedsName => 'O lugar precisa de um nome.';

  @override
  String get placeEdit => 'Editar lugar';

  @override
  String get placeName => 'Nome do lugar';

  @override
  String get placeNameOrLink => 'Nome do lugar ou link do Google Maps';

  @override
  String get placeNotInPool => 'Este lugar não está mais na coleção.';

  @override
  String placeOnDay(String day) {
    return 'Planejado: $day';
  }

  @override
  String get placeSearchMaps => 'Buscar no Google Maps';

  @override
  String get placeFixLocation => 'Corrigir localização';

  @override
  String get placeAddressCopied => 'Endereço copiado';

  @override
  String get placeShowOnMap => 'Ver no mapa';

  @override
  String get placeNoLocationYet =>
      'Ainda sem localização, por isso este lugar não está no mapa.';

  @override
  String get placeHeard => 'Onde ficamos sabendo';

  @override
  String placeSources(int n) {
    return '$n fontes';
  }

  @override
  String placeSameSource(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mais $n lugares desta fonte',
      one: 'Mais 1 lugar desta fonte',
    );
    return '$_temp0';
  }

  @override
  String get srcWatchTiktok => 'Ver no TikTok';

  @override
  String get srcWatchInstagram => 'Ver no Instagram';

  @override
  String get srcReadArticle => 'Ler o artigo';

  @override
  String get srcPastedText => 'Texto colado';

  @override
  String get srcUploadedVideo => 'Vídeo enviado';

  @override
  String get srcOpenLink => 'Abrir o link';

  @override
  String locateTitle(String name) {
    return 'Onde fica $name?';
  }

  @override
  String get locateNone =>
      'Nada encontrado. Tente outro nome ou um link do Google Maps, ou marque no mapa.';

  @override
  String get locateSave => 'Salvar localização';

  @override
  String get locateMark => 'Marcar no mapa';

  @override
  String get locatePartFailed =>
      'Algumas não foram salvas. Verifique sua conexão e tente de novo.';

  @override
  String locateLooking(int done, int total) {
    return 'Procurando localizações… $done/$total';
  }

  @override
  String locateFound(int n, int total) {
    return 'Localizações encontradas: $n de $total';
  }

  @override
  String get locateCheck =>
      'Confira se são os lugares certos. Você pode desmarcar algum ou buscar por conta própria.';

  @override
  String get locateNothing => 'Nada para salvar';

  @override
  String locateSaveCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Salvar $n localizações',
      one: 'Salvar 1 localização',
    );
    return '$_temp0';
  }

  @override
  String get locateSaved => 'Salvo';

  @override
  String get locateSearching => 'Buscando…';

  @override
  String get locateNotFound => 'Não encontrado';

  @override
  String get locateManual => 'Buscar eu mesmo';

  @override
  String get locateDrag => 'Mova o mapa até o marcador ficar sobre o lugar';

  @override
  String get locateHere => 'É aqui';

  @override
  String placeUpdated(String name) {
    return '$name: alterações salvas';
  }

  @override
  String get placeCategory => 'Categoria';

  @override
  String get placePlanDay => 'Adicionar a um dia?';

  @override
  String get placePoolOnly => 'Só na coleção';

  @override
  String get placeNoDay => 'Sem dia';

  @override
  String get placeWhatToAdd => 'O que você quer adicionar?';

  @override
  String get placeLinkHint => 'Um link de artigo, reel ou TikTok';

  @override
  String get placeUpdateExisting => 'Atualizar o lugar existente';

  @override
  String get placeIsOther => 'É outro lugar, adicionar como novo';

  @override
  String get placeAddToDay => 'Adicionar ao dia';

  @override
  String get placeAlready => 'Este lugar já está na coleção';

  @override
  String get placeLocated => 'Localização encontrada, vai aparecer no mapa';

  @override
  String get placeNoResults =>
      'Nada encontrado. Você pode salvar sem localização ou colar um link do Google Maps.';

  @override
  String dayAdded(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lugares adicionados: $day',
      one: '1 lugar adicionado: $day',
    );
    return '$_temp0';
  }

  @override
  String get dayUndoFailed =>
      'Não foi possível desfazer. Verifique sua conexão e tente de novo.';

  @override
  String dayAddTo(String day) {
    return 'Adicionar: $day';
  }

  @override
  String dayFrom(String time) {
    return 'A partir das $time';
  }

  @override
  String get dayAtEnd => 'No fim do dia';

  @override
  String get dayFromPool => 'Da coleção';

  @override
  String get dayPoolEmpty =>
      'A coleção ainda está vazia. Você pode adicionar um novo lugar.';

  @override
  String get dayNoSuchPlace => 'Nenhum lugar assim na coleção.';

  @override
  String dayAlreadyOn(String days) {
    return 'Já está em: $days';
  }

  @override
  String dayPick(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Adicionar $n lugares',
      one: 'Adicionar 1 lugar',
      zero: 'Escolha lugares para adicionar',
    );
    return '$_temp0';
  }

  @override
  String todayTitleIn(int day, String city) {
    return 'Dia $day em $city';
  }

  @override
  String todayIn(int n) {
    return 'Em $n min';
  }

  @override
  String todayInHours(int h, int n) {
    return 'Em $h h $n min';
  }

  @override
  String get todayNext => 'A seguir';

  @override
  String get durHour => '1 hora';

  @override
  String get durHourHalf => '1,5 hora';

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
  String get todayDone => 'Feito';

  @override
  String todayFree(String from, String to) {
    return 'Livre das $from às $to';
  }

  @override
  String get todayAddHere => 'Adicionar aqui';

  @override
  String get todayEmpty =>
      'Este dia ainda está vazio. Adicione lugares da coleção.';

  @override
  String get mapDayEmpty =>
      'Nenhum lugar com localização neste dia. Adicione lugares da coleção ou com o botão de mais.';

  @override
  String get mapPoolEmpty => 'Ainda não há lugares com localização na coleção.';

  @override
  String get yourTrips => 'Suas viagens';

  @override
  String get tripsLoadFailed => 'Não conseguimos carregar suas viagens.';

  @override
  String get allTrips => 'Todas as viagens';

  @override
  String get tripOpenNow => 'Aberta agora';

  @override
  String get secDocuments => 'Documentos';

  @override
  String get secBookings => 'Reservas';

  @override
  String get secMoney => 'Dinheiro e celular';

  @override
  String get secHome => 'Em casa';

  @override
  String get secEssentials => 'Essenciais';

  @override
  String get secClothes => 'Roupas';

  @override
  String get secHealth => 'Higiene e saúde';

  @override
  String get secGear => 'Equipamentos';

  @override
  String get dueOnDay => 'No dia do voo';

  @override
  String dueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias antes',
      one: '1 dia antes',
    );
    return '$_temp0';
  }

  @override
  String get dueWeek => '1 semana antes';

  @override
  String get dueTwoWeeks => '2 semanas antes';

  @override
  String get dueMonth => '1 mês antes';

  @override
  String get dueTwoMonths => '2 meses antes';

  @override
  String get ideaPassportValid => 'Passaporte válido por pelo menos 6 meses';

  @override
  String get ideaInsurance => 'Seguro viagem';

  @override
  String get ideaCheckIn => 'Fazer o check-in do voo';

  @override
  String get ideaFlights => 'Voos de ida e volta';

  @override
  String get ideaHotel => 'Um hotel para cada noite';

  @override
  String get ideaTransfer => 'Traslado do aeroporto';

  @override
  String ideaCash(String currency) {
    return 'Encomendar dinheiro em espécie ($currency)';
  }

  @override
  String get ideaCard => 'Verificar se o cartão funciona no exterior';

  @override
  String get ideaEsim => 'eSIM ou plano de roaming';

  @override
  String get ideaMaps => 'Baixar mapas offline';

  @override
  String ideaMapsOf(String place) {
    return 'Baixar mapas offline de $place';
  }

  @override
  String get ideaPlants => 'Alguém para regar as plantas';

  @override
  String get ideaFridge =>
      'Esvaziar a geladeira e desligar o aquecedor de água';

  @override
  String get ideaPassport => 'Passaporte';

  @override
  String get ideaWallet => 'Carteira e cartão de crédito';

  @override
  String get ideaCharger => 'Carregador e bateria externa';

  @override
  String ideaAdapter(String plugs) {
    return 'Adaptador para tomadas tipo $plugs';
  }

  @override
  String get ideaPlugOr => ' ou ';

  @override
  String get ideaShoes => 'Sapatos confortáveis para caminhar';

  @override
  String get ideaCoat => 'Casaco quente';

  @override
  String get ideaGloves => 'Luvas e gorro';

  @override
  String get ideaSunHat => 'Chapéu e óculos de sol';

  @override
  String get ideaSwimsuit => 'Roupa de banho e chinelos para as termas';

  @override
  String get ideaMedicine => 'Remédios de uso contínuo';

  @override
  String get ideaToiletries => 'Nécessaire';

  @override
  String get ideaHeadphones => 'Fones de ouvido';

  @override
  String get ideaLiquids => 'Saco transparente para líquidos no voo';

  @override
  String get checkWhatPack => 'O que você precisa levar?';

  @override
  String get checkWhatDo => 'O que precisa ser feito?';

  @override
  String get checkNotSaved =>
      'Não foi salvo. Verifique sua conexão e tente de novo.';

  @override
  String get checkNewItem => 'Novo item para levar';

  @override
  String get checkEditItem => 'Editar item';

  @override
  String get checkNewTask => 'Nova tarefa';

  @override
  String get checkEditTask => 'Editar tarefa';

  @override
  String get checkPackHint => 'O que levar';

  @override
  String get checkTaskHint => 'O que fazer';

  @override
  String get checkGroup => 'Grupo';

  @override
  String get checkTopic => 'Tema';

  @override
  String get checkByWhen => 'Até quando';

  @override
  String get checkNoDate => 'Sem prazo';

  @override
  String get checkWho => 'Quem';

  @override
  String get checkAnyone => 'Qualquer um';

  @override
  String get checkEachPerson => 'Cada pessoa';

  @override
  String get checkNote => 'Nota (opcional)';

  @override
  String get checkAdd => 'Adicionar à lista';

  @override
  String get checkNotDeleted =>
      'Não foi excluído. Verifique sua conexão e tente de novo.';

  @override
  String get checkDelete => 'Excluir da lista';

  @override
  String get checkNotAdded =>
      'Não foi adicionado. Verifique sua conexão e tente de novo.';

  @override
  String get checkIdeasTitle => 'Ideias para a lista';

  @override
  String checkIdeasHint(String place) {
    return 'Com base em $place e nas suas datas. Desmarque o que não precisar.';
  }

  @override
  String get checkIdeasNone => 'Todas as ideias já estão na lista.';

  @override
  String get checkTasks => 'Tarefas';

  @override
  String get checkPacking => 'Mala';

  @override
  String checkAddCount(int n) {
    return 'Adicionar $n à lista';
  }

  @override
  String get checkSomeone => 'Alguém da viagem';

  @override
  String checkDaysLeft(int n) {
    return 'Faltam $n dias';
  }

  @override
  String get checkFlyTomorrow => 'O voo é amanhã';

  @override
  String get checkFlyToday => 'O voo é hoje';

  @override
  String get checkStarted => 'A viagem começou';

  @override
  String get checkTickFailed =>
      'A marcação não foi salva. Verifique sua conexão e tente de novo.';

  @override
  String get checkTitle => 'Antes da viagem';

  @override
  String get checkIdeas => 'Ideias';

  @override
  String get checkItem => 'Item';

  @override
  String get checkTask => 'Tarefa';

  @override
  String checkProgress(int done, int total, int packed, int toPack) {
    return 'Tarefas $done/$total · Minha mala $packed/$toPack';
  }

  @override
  String checkTasksOf(int done, int total) {
    return 'Tarefas $done/$total';
  }

  @override
  String get checkNoTasks =>
      'Nenhuma tarefa ainda. Você pode começar com uma lista pronta para o seu destino e as suas datas e excluir o que não precisar.';

  @override
  String get checkMine => 'Minhas';

  @override
  String get checkOpen => 'Abertas';

  @override
  String get checkEveryone => 'Todos';

  @override
  String get checkAllDone => 'Tudo pronto para voar!';

  @override
  String checkLate(String date) {
    return 'Atrasada · era para $date';
  }

  @override
  String checkDue(String date, String when) {
    return 'Até $date · $when';
  }

  @override
  String get checkAuto => 'Marcada automaticamente: há um hotel em Hospedagem';

  @override
  String checkEachOf(int n, int total) {
    return 'Cada pessoa · $n de $total';
  }

  @override
  String checkDoneBy(String name) {
    return 'Feito · $name';
  }

  @override
  String get checkNoPacking =>
      'A lista da mala está vazia. Cada pessoa marca o que já guardou, então uma lista serve para todos.';

  @override
  String checkPackedOf(int n, int total) {
    return 'Na mala $n/$total';
  }

  @override
  String get checkOwnOnly => 'Cada pessoa marca só o que já guardou';

  @override
  String get checkLongPress => 'Toque e segure um item para editar ou excluir';

  @override
  String get checkReady => 'pronto';

  @override
  String get checkReadyList => 'Lista pronta';

  @override
  String get checkAddOwn => 'Adicionar a minha';

  @override
  String get shareTitle => 'Compartilhar em uma viagem';

  @override
  String get shareNoTrips => 'Nenhuma viagem ainda. Crie uma e tente de novo.';

  @override
  String get shareWhichTrip => 'Qual viagem';

  @override
  String get shareNoLink =>
      'Não encontramos um link no que você compartilhou. Compartilhe um link de um vídeo ou artigo.';

  @override
  String get shareWillFind => 'Vamos encontrar os lugares citados';

  @override
  String get newSearchFailed =>
      'A busca não funcionou. Verifique sua conexão e tente de novo.';

  @override
  String newNameTo(String places) {
    return 'Viagem para $places';
  }

  @override
  String get newMoney => 'Moedas';

  @override
  String get newLocalMoney => 'Moeda local';

  @override
  String get newHomeMoney => 'Sua moeda';

  @override
  String newInviteFailed(String names) {
    return 'A viagem foi criada, mas não conseguimos convidar $names. Você pode tentar de novo na viagem.';
  }

  @override
  String get newFailed => 'Não conseguimos criar a viagem. Tente de novo.';

  @override
  String newStep(int n) {
    return '$n de 3';
  }

  @override
  String get newWhere => 'Para onde você vai?';

  @override
  String newRemove(String name) {
    return 'Remover $name';
  }

  @override
  String get newCityHint => 'Uma cidade, por exemplo Roma';

  @override
  String get newMoreCity => 'Outra cidade…';

  @override
  String get newName => 'Nome da viagem';

  @override
  String get newSuggestion => 'Sugestão';

  @override
  String get newPickMoney => 'Que moeda se usa lá? Escolha uma moeda local.';

  @override
  String newMoneyLine(String local, String home) {
    return 'Moeda local $local · Sua moeda $home';
  }

  @override
  String get newNextWhen => 'Próximo: quando?';

  @override
  String get newPickDay => 'Escolha um dia';

  @override
  String get newWhen => 'Quando?';

  @override
  String get newLeave => 'Ida';

  @override
  String get newReturn => 'Volta';

  @override
  String newLength(String days, String nights) {
    return '$days, $nights';
  }

  @override
  String get newNextWho => 'Próximo: quem vai?';

  @override
  String get newWho => 'Quem vai?';

  @override
  String get newWhoHint =>
      'Digite o e-mail que a pessoa usa para entrar. A viagem vai aparecer para ela automaticamente.';

  @override
  String newBadMail(String mail) {
    return '“$mail” não parece um endereço de e-mail.';
  }

  @override
  String get newSkip => 'Você também pode pular esta etapa e convidar depois.';

  @override
  String get newPreview => 'Vai ficar assim';

  @override
  String newWith(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'com mais $n pessoas',
      one: 'com mais 1 pessoa',
    );
    return '$_temp0';
  }

  @override
  String get newCreating => 'Criando…';

  @override
  String get newGo => 'Vamos lá';

  @override
  String get newPrevMonth => 'Mês anterior';

  @override
  String get newNextMonth => 'Próximo mês';

  @override
  String get stayDates => 'Check-in e check-out';

  @override
  String get stayNeedsName => 'O hotel precisa de um nome.';

  @override
  String get stayBadPrice => 'O preço não parece um número.';

  @override
  String get staySaveFailed =>
      'O hotel não foi salvo. Verifique sua conexão e tente de novo.';

  @override
  String get stayNew => 'Novo hotel';

  @override
  String get stayEdit => 'Editar hotel';

  @override
  String get stayName => 'Nome do hotel ou link do Google Maps';

  @override
  String get stayFind => 'Encontrar localização';

  @override
  String get stayAddress => 'Endereço (como na reserva)';

  @override
  String get stayCity => 'Cidade';

  @override
  String get stayDatesLabel => 'Datas';

  @override
  String get stayConfirmation => 'Número de confirmação';

  @override
  String get stayProvider => 'Reservado por (Booking, Airbnb…)';

  @override
  String get stayTotal => 'Preço total';

  @override
  String get optional => 'Opcional';

  @override
  String get stayPaidHint =>
      'Um hotel pago e com preço também entra nos gastos.';

  @override
  String get stayMore =>
      'Mais detalhes: horários, telefone, cancelamento, notas';

  @override
  String get stayInFrom => 'Check-in a partir de';

  @override
  String get stayOutBy => 'Check-out até';

  @override
  String get stayCancelBy => 'Cancelamento grátis até';

  @override
  String get phone => 'Telefone';

  @override
  String get stayLink => 'Link da reserva';

  @override
  String get stayNotes =>
      'Notas: senha do cofre, café da manhã, estacionamento…';

  @override
  String get stayAdd => 'Adicionar hotel';

  @override
  String get notEntered => 'Não informado';

  @override
  String get staysTitle => 'Hospedagem';

  @override
  String get stayHotel => 'Hotel';

  @override
  String get stayNoCity => 'Sem cidade';

  @override
  String stayDocTitle(String name) {
    return 'Confirmação da reserva · $name';
  }

  @override
  String get stayTransitNights => 'Noites em trânsito';

  @override
  String get stayTransitNight => 'Noite em trânsito';

  @override
  String get stayDeleteBody => 'O gasto e os documentos dele continuam.';

  @override
  String stayCovered(int n, int total) {
    return '$n de $total garantidas';
  }

  @override
  String stayMissing(String date) {
    return 'Sem hospedagem na noite de $date';
  }

  @override
  String get stayAddThisNight => '+ Hotel para esta noite';

  @override
  String get stayThisTransit => 'Em trânsito nessa noite';

  @override
  String stayDouble(String dates) {
    return 'Dois hotéis na mesma noite: $dates. Confira se não é uma reserva dupla.';
  }

  @override
  String get stayNone => 'Nada';

  @override
  String stayNoneOn(String date) {
    return '$date, sem hospedagem';
  }

  @override
  String get stayOnWay => 'Em trânsito';

  @override
  String get stayEmpty => 'Nenhum hotel ainda';

  @override
  String get stayEmptyHint =>
      'Adicione cada hotel que você reservou: datas, endereço e número de confirmação. Ele aparece no roteiro, no mapa e nos gastos.';

  @override
  String get stayFirst => '+ Primeiro hotel';

  @override
  String get stayCheckIn => 'Check-in';

  @override
  String get stayCheckOut => 'Check-out';

  @override
  String get stayOpenMaps => 'Abrir no mapa';

  @override
  String get stayTapCopy => 'Confirmação · toque para copiar';

  @override
  String get stayPrice => 'Preço';

  @override
  String stayCancelUntil(String date) {
    return 'Cancelamento grátis até $date';
  }

  @override
  String get stayPayThere =>
      'Pagamento no local. Depois de pago, entra nos gastos.';

  @override
  String get stayUpload => 'Enviar confirmação';

  @override
  String get stayBooking => 'Reserva';

  @override
  String get stayInExpenses => 'Nos gastos ✓';

  @override
  String get expNeedsAmount => 'Digite um valor.';

  @override
  String get expOffline =>
      'Sem conexão. O gasto está no celular e será salvo quando a conexão voltar.';

  @override
  String get expSaveFailed =>
      'O gasto não foi salvo. Verifique sua conexão e tente de novo.';

  @override
  String get expDeleteFailed =>
      'Não foi possível excluir. Verifique sua conexão e tente de novo.';

  @override
  String get expNew => 'Novo gasto';

  @override
  String get expEdit => 'Editar gasto';

  @override
  String expRate(String currency, String rate, String home) {
    return 'Câmbio salvo: 1 $currency = $rate $home';
  }

  @override
  String get expWhat => 'Com o quê';

  @override
  String get expDescription => 'Descrição (opcional)';

  @override
  String get expWhoPaid => 'Quem pagou';

  @override
  String get expWhen => 'Quando';

  @override
  String get expNoLink => 'Sem vínculo com o roteiro';

  @override
  String get expShared => 'Gasto compartilhado';

  @override
  String get expSharedHint => 'Dividido meio a meio';

  @override
  String get expPersonalHint => 'Pessoal: não entra na divisão';

  @override
  String get add => 'Adicionar';

  @override
  String get expDeleteYes => 'Sim, excluir';

  @override
  String get expDelete => 'Excluir gasto';

  @override
  String get expNameFailed => 'O nome não foi salvo. Verifique sua conexão.';

  @override
  String get expSummary => 'Resumo';

  @override
  String get expWhoOwes => 'Quem deve a quem';

  @override
  String get expNeedTwo => 'Para isso são necessárias duas pessoas na viagem.';

  @override
  String get expEven => 'Contas acertadas 🎉';

  @override
  String get expSplitNote =>
      'Os gastos compartilhados são divididos meio a meio. Os pessoais não contam.';

  @override
  String expPersonalPart(String amount) {
    return '$amount são pessoais';
  }

  @override
  String get expByCategory => 'Por categoria';

  @override
  String get expNoneYet => 'Nenhum gasto ainda.';

  @override
  String get expMyName => 'Meu nome na lista';

  @override
  String get expNameHint => 'Por exemplo: Alex';

  @override
  String get expPartner => 'Acompanhante';

  @override
  String get expTitle => 'Gastos';

  @override
  String get expSummaryButton => 'Resumo';

  @override
  String get expOne => 'Gasto';

  @override
  String get expEmpty =>
      'Nenhum gasto ainda.\nToque em “Gasto” para adicionar o primeiro.';

  @override
  String expTodayOn(String date) {
    return 'Hoje · $date';
  }

  @override
  String expYesterdayOn(String date) {
    return 'Ontem · $date';
  }

  @override
  String get expTotal => 'Total até agora';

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
  String get expPersonal => 'Pessoal';

  @override
  String get expWaiting => 'No celular, será salvo quando você estiver online';

  @override
  String expPaidBy(String name) {
    return 'Quem pagou: $name';
  }

  @override
  String get notifTestSent => 'Enviada! Olhe o seu celular';

  @override
  String get notifTitle => 'Notificações';

  @override
  String get notifTripFailed => 'Não conseguimos carregar a viagem';

  @override
  String get notifThisTrip => 'Contagem regressiva desta viagem';

  @override
  String get notifPast => 'Já passou';

  @override
  String get notifHint =>
      'As notificações seguem o horário do seu celular e se atualizam sempre que você abre o app, mesmo que as datas da viagem mudem.';

  @override
  String get notifTest => 'Enviar notificação de teste';

  @override
  String get notifNextTrip => 'Próxima viagem';

  @override
  String get notifTrip => 'A viagem';

  @override
  String notifDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dias',
      one: 'dia',
    );
    return '$_temp0';
  }

  @override
  String get notifBlocked =>
      'As notificações deste app estão desativadas no celular.';

  @override
  String get notifTurnOn => 'Ativar';

  @override
  String get notifChannel => 'Contagem regressiva';

  @override
  String get notifChannelHint =>
      'Lembretes uma semana, 3 dias e um dia antes da viagem, e na manhã da partida';

  @override
  String get notifMute => 'Silenciar esta viagem';

  @override
  String get remWeek => 'Uma semana antes';

  @override
  String get remThreeDays => '3 dias antes';

  @override
  String get remDayBefore => 'Na véspera';

  @override
  String get remTripDay => 'No dia da viagem';

  @override
  String get remWeekWhat => 'Tarefas abertas';

  @override
  String get remThreeDaysWhat => 'Andamento da mala';

  @override
  String get remDayBeforeWhat => 'Clima e documentos';

  @override
  String get remTripDayWhat => 'O roteiro do dia';

  @override
  String get remSkyClear => 'céu limpo';

  @override
  String get remSkyPartly => 'parcialmente nublado';

  @override
  String get remSkyCloudy => 'nublado';

  @override
  String get remSkyFog => 'neblina';

  @override
  String get remSkyDrizzle => 'garoa';

  @override
  String get remSkyLightRain => 'chuva fraca';

  @override
  String get remSkyRain => 'chuva';

  @override
  String get remSkySnow => 'neve';

  @override
  String get remSkyStorm => 'tempestades';

  @override
  String get remSkyMixed => 'tempo instável';

  @override
  String get remOpenList => 'Abrir a lista';

  @override
  String get remOpenPacking => 'Mala';

  @override
  String get remOpenStays => 'Hospedagem';

  @override
  String get remOpenDocuments => 'Documentos';

  @override
  String get remOpenToday => 'Roteiro de hoje';

  @override
  String remWeekTitle(String place) {
    return '$place em uma semana';
  }

  @override
  String remWeekTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faltam $n tarefas da lista antes da viagem.',
      one: 'Falta 1 tarefa da lista antes da viagem.',
      zero: 'Todas as tarefas da lista estão feitas. Muito bem!',
    );
    return '$_temp0';
  }

  @override
  String get remWeekNoStay =>
      'Ainda não há hospedagem. Hora de reservar um hotel.';

  @override
  String get remWeekOther => 'Hora de resolver o que falta antes da viagem.';

  @override
  String get remPackTitle => '3 dias para o voo, hora de fazer a mala';

  @override
  String get remPackAll => 'Tudo da sua lista já está na mala.';

  @override
  String remPackSome(int n, int total) {
    return 'Você já guardou $n de $total itens.';
  }

  @override
  String get remPackOther => 'Hora de tirar a mala do armário.';

  @override
  String get remFlyTitle => 'O voo é amanhã!';

  @override
  String remFlyWeather(String place, int min, int max, String sky) {
    return '$place amanhã: $min°–$max°, $sky.';
  }

  @override
  String get remFlyCheckDocs =>
      'Deixe os passaportes e cartões de embarque à mão.';

  @override
  String remFlyDocs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n documentos estão salvos em Documentos, mesmo sem sinal.',
      one: '1 documento está salvo em Documentos, mesmo sem sinal.',
      zero: 'Salve os cartões de embarque e passaportes em Documentos.',
    );
    return '$_temp0';
  }

  @override
  String get remDayTitle => 'É hoje';

  @override
  String remDayFirst(String name, String time) {
    return '$name às $time.';
  }

  @override
  String remDayCheckIn(String name) {
    return 'Check-in: $name.';
  }

  @override
  String remDayCheckInFrom(String name, String time) {
    return 'Check-in: $name, a partir das $time.';
  }

  @override
  String remDayThen(String name, String time) {
    return 'Depois: $name às $time.';
  }

  @override
  String get remDayOther =>
      'Boa viagem! O roteiro de hoje espera por você no app.';

  @override
  String distMeters(int n) {
    return '$n m';
  }

  @override
  String distKm(String n) {
    return '$n km';
  }

  @override
  String get timelineTitle => 'Linha do tempo';

  @override
  String get timelineEmpty =>
      'Ainda não há nada no roteiro. Adicione e organize na aba Roteiro.';

  @override
  String get timelineFreeDay => 'Dia livre';

  @override
  String get timelineAnytime => 'A qualquer hora';

  @override
  String timelineItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get timelineDeletedPlace => 'Lugar excluído';

  @override
  String timelineWalk(int n, String distance) {
    return 'Cerca de $n min a pé · $distance';
  }

  @override
  String timelineTransit(int n, String distance) {
    return 'Cerca de $n min de transporte público · $distance';
  }

  @override
  String get timelineTight => ' · apertado';

  @override
  String timelineFree(String time) {
    return 'Tempo livre: $time';
  }

  @override
  String get docPickFile => 'Escolha um arquivo.';

  @override
  String get docNeedsName => 'Dê um nome ao documento.';

  @override
  String get docUploadFailed =>
      'Não foi possível enviar. Verifique sua conexão e tente de novo.';

  @override
  String get docNew => 'Novo documento';

  @override
  String get docChoose => 'Escolher um arquivo';

  @override
  String get docTypes => 'PDF ou imagem, até 20 MB';

  @override
  String get docReplace => 'toque de novo para trocar';

  @override
  String get docName => 'Nome do documento, por exemplo: Voo de ida';

  @override
  String get docType => 'Tipo';

  @override
  String get docWhichDay => 'Que dia';

  @override
  String get docNoDate => 'Sem data';

  @override
  String get docOnPhone => 'Salvo no celular';

  @override
  String get docKeep => 'Manter no celular';

  @override
  String get docOnPhoneHint => 'Abre sem sinal, no celular de todos';

  @override
  String get docSensitive => 'Documento sensível';

  @override
  String get docSensitiveHint => 'Oculto até você tocar em “Mostrar”';

  @override
  String get docUploading => 'Enviando…';

  @override
  String get docUpload => 'Enviar';

  @override
  String get docsTitle => 'Documentos';

  @override
  String get docsEmpty =>
      'Cartões de embarque, confirmações de reserva, seguro e passaportes em um só lugar.\nVocê pode manter qualquer documento no celular para usar sem sinal.';

  @override
  String get docOpenPass => 'Abrir cartão de embarque';

  @override
  String get docOpenDoc => 'Abrir documento';

  @override
  String docProtected(String title) {
    return '$title · protegido';
  }

  @override
  String get docOpensAfter => 'Abre depois que você confirmar';

  @override
  String get docOpenFailed =>
      'Não conseguimos abrir o documento. Tente de novo.';

  @override
  String get docChangeFailed =>
      'A mudança não foi salva. Verifique sua conexão.';

  @override
  String get docDeleteFailed =>
      'Não foi possível excluir. Verifique sua conexão.';

  @override
  String get docShowSensitive => 'Documento sensível · Mostrar';

  @override
  String get open => 'Abrir';

  @override
  String get docKept => 'Abre sem sinal';

  @override
  String get docKeeping => 'Salvando no celular de todos…';

  @override
  String get docWillKeep => 'Será salvo no celular de todos';

  @override
  String get docDeleteForever => 'Excluir de vez';

  @override
  String get docDelete => 'Excluir documento';

  @override
  String get settingsPrivacy => 'Privacidade e conta';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get privacyPolicyHint => 'O que é guardado e quem recebe';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteAccountHint => 'Sua conta, suas viagens e seus documentos';

  @override
  String get deleteAccountShared => 'Viagens compartilhadas que você organiza';

  @override
  String deleteAccountPeople(int count) {
    return '$count viajantes';
  }

  @override
  String get deleteAccountKeepTrip => 'Continua sem mim';

  @override
  String get deleteAccountDropTrip => 'Excluir para todos';

  @override
  String get deleteAccountDropHint =>
      'Os outros viajantes também a perdem, para sempre';

  @override
  String deleteAccountHeir(String name) {
    return '$name vai organizar';
  }

  @override
  String get deleteAccountChange => 'Mudar';

  @override
  String deleteAccountPickHeir(String trip) {
    return 'Quem vai organizar $trip?';
  }

  @override
  String get deleteAccountGone => 'Excluído de vez';

  @override
  String get deleteAccountGoneAccount => 'Sua conta';

  @override
  String deleteAccountGoneTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viagens que são só suas',
      one: '1 viagem que é só sua',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountGoneDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documentos que você enviou',
      one: '1 documento que você enviou',
    );
    return '$_temp0';
  }

  @override
  String get listComma => ', ';

  @override
  String get deleteAccountStays =>
      'Fica nas viagens compartilhadas, sem o seu nome';

  @override
  String get deleteAccountStaysBody => 'Lugares, roteiro, hospedagem e gastos';

  @override
  String get deleteAccountContinue => 'Continuar para excluir';

  @override
  String get deleteAccountTitle => 'Excluir sua conta?';

  @override
  String get deleteAccountBody =>
      'Isso acontece agora e não pode ser desfeito.';

  @override
  String get deleteAccountForever => 'Excluir de vez';

  @override
  String get deleteAccountBusy => 'Excluindo sua conta';

  @override
  String get deleteAccountDone => 'Sua conta foi excluída.';

  @override
  String get deleteAccountDoneApple =>
      'Sua conta foi excluída. Para remover também o app da sua Conta Apple: Ajustes do iPhone, seu nome, Iniciar sessão com a Apple.';

  @override
  String get deleteAccountFailed =>
      'Sua conta não foi totalmente excluída. Tente de novo.';

  @override
  String get deleteAccountOutdated =>
      'Os viajantes de uma das suas viagens mudaram. Confira suas escolhas e tente de novo.';

  @override
  String get travelerDeleted => 'Não viaja mais';

  @override
  String get inviteHeading => 'Convites';

  @override
  String get inviteWaitingTitle => 'Você tem um convite';

  @override
  String get inviteWaiting => 'Um convite de viagem espera por você';

  @override
  String get inviteOwnTrip => 'Ou comece sua própria viagem';

  @override
  String get inviteLabel => 'Convite de viagem';

  @override
  String inviteFrom(String name) {
    return 'Convite de $name';
  }

  @override
  String inviteToTrip(String trip) {
    return 'Convite para $trip';
  }

  @override
  String get inviteJoin => 'Participar';

  @override
  String get inviteJoinTrip => 'Participar da viagem';

  @override
  String get inviteDecline => 'Não, obrigado';

  @override
  String get inviteReport => 'Denunciar ou bloquear';

  @override
  String get inviteWhatOpens =>
      'Ao participar, você pode ver e editar o roteiro, os lugares, os gastos e os documentos.';

  @override
  String get inviteWhatTheySee =>
      'Os outros viajantes verão seu nome e seu e-mail.';

  @override
  String get inviteBlockedThere => 'Há alguém que você bloqueou nesta viagem.';

  @override
  String inviteJoined(String trip) {
    return '$trip agora está nas suas viagens';
  }

  @override
  String get inviteDeclined => 'Convite recusado';

  @override
  String travelersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n viajantes',
      one: '1 viajante',
    );
    return '$_temp0';
  }

  @override
  String get travelerInviteWaits => 'Aguardando resposta';

  @override
  String get travelerInviteDeclined => 'Recusado';

  @override
  String travelersInvitedAgain(String name) {
    return '$name volta quando aceitar o convite';
  }

  @override
  String get travelersYouBlocked =>
      'Você bloqueou esta pessoa. Para convidá-la, primeiro desbloqueie em Configurações.';

  @override
  String reportName(String name) {
    return 'Denunciar $name';
  }

  @override
  String get reportContent => 'Denunciar isto';

  @override
  String get reportTitle => 'O que há de errado?';

  @override
  String get reportPrivate =>
      'Sua denúncia vai só para a equipe do Tripalm. Os outros viajantes não a verão.';

  @override
  String get reportSpam => 'Spam ou golpe';

  @override
  String get reportHarassment => 'Assédio ou ameaças';

  @override
  String get reportOffensive => 'Conteúdo sexual ou ofensivo';

  @override
  String get reportImpersonation => 'Finge ser outra pessoa';

  @override
  String get reportOther => 'Outra coisa';

  @override
  String get reportDetails => 'Mais detalhes (opcional)';

  @override
  String get reportSend => 'Enviar denúncia';

  @override
  String get reportFailed =>
      'A denúncia não foi enviada. Verifique sua conexão e tente de novo.';

  @override
  String get reportSent => 'Sua denúncia foi enviada. Agradecemos!';

  @override
  String get reportSentBody =>
      'Vamos analisá-la em breve. Conteúdo que viola as regras é removido, e quem as viola pode perder a conta.';

  @override
  String get reportDone => 'Pronto';

  @override
  String get block => 'Bloquear';

  @override
  String blockName(String name) {
    return 'Bloquear $name';
  }

  @override
  String get blockNameHint => 'Sem novos convites entre vocês';

  @override
  String blockTitle(String name) {
    return 'Bloquear $name?';
  }

  @override
  String get blockInvites =>
      'Sem novos convites entre vocês, em nenhuma direção.';

  @override
  String get blockSilent => 'A pessoa não é avisada.';

  @override
  String get blockTrips => 'E as viagens que vocês compartilham?';

  @override
  String get blockTripMine => 'Você organiza';

  @override
  String blockTripOf(String name) {
    return '$name organiza';
  }

  @override
  String blockRemove(String name) {
    return 'Remover $name';
  }

  @override
  String get blockKeep => 'Manter';

  @override
  String get blockLeave => 'Sair';

  @override
  String get blockStay => 'Ficar';

  @override
  String blockDone(String name) {
    return 'Você bloqueou $name';
  }

  @override
  String get blockedPeople => 'Pessoas que você bloqueou';

  @override
  String get blockedPeopleHint => 'E como desbloqueá-las';

  @override
  String get blockedNone =>
      'Você não bloqueou ninguém. Você pode bloquear alguém em um convite ou nos detalhes da pessoa na lista de viajantes.';

  @override
  String blockedSince(String date) {
    return 'Bloqueio desde $date';
  }

  @override
  String get unblock => 'Desbloquear';

  @override
  String get terms => 'Termos de uso';

  @override
  String get termsHint => 'As regras do app';

  @override
  String get termsTitle => 'Algumas regras\nantes de partir';

  @override
  String get termsKnown => 'Convide só pessoas que você conhece.';

  @override
  String get termsRespect =>
      'Nada de assédio, ameaças, ódio ou conteúdo sexual.';

  @override
  String get termsOwn =>
      'Adicione só o que você tem o direito de compartilhar.';

  @override
  String get termsReport =>
      'Você pode denunciar conteúdo e bloquear pessoas. Quem violar as regras pode perder a conta.';

  @override
  String get termsAgree => 'Concordar e continuar';

  @override
  String termsAgreeNote(String button) {
    return 'Ao tocar em “$button”, você concorda com os termos de uso. Leia também a política de privacidade.';
  }
}
