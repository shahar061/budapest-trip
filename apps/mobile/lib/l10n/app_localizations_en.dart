// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Tripalm';

  @override
  String get signInPitch =>
      'Every plan, place and expense of your trip, in your pocket. Even without signal.';

  @override
  String signInMissingConfig(String names) {
    return 'Build settings missing: $names';
  }

  @override
  String get signInApple => 'Continue with Apple';

  @override
  String get signInGoogle => 'Continue with Google';

  @override
  String get signInReviewer => 'App store reviewer sign-in';

  @override
  String get signInEmail => 'Email';

  @override
  String get signInPassword => 'Password';

  @override
  String get signInSubmit => 'Sign in';

  @override
  String get signInInvitedOnly => 'Only people invited to a trip can see it';

  @override
  String signInFailed(String message) {
    return 'Sign-in failed: $message';
  }

  @override
  String get tripsComing => 'Coming up';

  @override
  String get tripsPast => 'Past';

  @override
  String get newTrip => 'New trip';

  @override
  String get myAccount => 'My account';

  @override
  String get signOut => 'Sign out';

  @override
  String get photoCredit => 'Photo';

  @override
  String get anotherPhoto => 'Another photo';

  @override
  String get countdownNow => 'On the trip now';

  @override
  String countdownDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days to go',
      one: 'Leaving tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get noTripsTitle => 'No trips here yet';

  @override
  String get noTripsBody =>
      'Planning to go somewhere? Create a trip and invite whoever\'s coming. Everything stays in sync for everyone.';

  @override
  String get waitingInviteTitle => 'Waiting for an invite?';

  @override
  String get waitingInviteBody =>
      'When someone invites the email you signed in with, the invitation shows up here. Pull down to refresh.';

  @override
  String get tabToday => 'Schedule';

  @override
  String get tabPool => 'Places';

  @override
  String get tabMap => 'Map';

  @override
  String get tabMore => 'More';

  @override
  String get addToPool => 'Add to the pool';

  @override
  String get addLink => 'A TikTok, Instagram or article link';

  @override
  String get addPlace => 'A new place';

  @override
  String get offlineBanner =>
      'You\'re offline. Showing what\'s saved on the phone; new expenses are saved when you\'re back online.';

  @override
  String get moreChecklist => 'Before the trip';

  @override
  String get moreImports => 'Imports';

  @override
  String get moreStays => 'Stays';

  @override
  String get moreTimeline => 'Timeline';

  @override
  String get moreExpenses => 'Expenses';

  @override
  String get moreDocuments => 'Documents';

  @override
  String get moreNotifications => 'Notifications';

  @override
  String get moreSwitchTrip => 'Switch trip';

  @override
  String get settings => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageHint =>
      'Applies to the app and the website on all your devices.';

  @override
  String get settingsLanguageAuto => 'Like my device';

  @override
  String get settingsSaveFailed =>
      'Not saved to your account yet. It will retry when you\'re online.';

  @override
  String get deleteTrip => 'Delete trip';

  @override
  String get deleteTripHint => 'You can restore it for 30 days';

  @override
  String deleteTripTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteTripBody =>
      'It disappears for you and everyone invited to it. You can restore it from Recently deleted for 30 days. After that it\'s deleted for good, with its documents and videos.';

  @override
  String get leaveTrip => 'Leave trip';

  @override
  String get leaveTripHint => 'The trip stays for everyone else';

  @override
  String leaveTripTitle(String name) {
    return 'Leave $name?';
  }

  @override
  String get leaveTripBody =>
      'The trip stays as it is for everyone else. To come back, someone in the trip will need to invite you again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get undo => 'Undo';

  @override
  String tripDeleted(String name) {
    return '\"$name\" was deleted';
  }

  @override
  String tripLeft(String name) {
    return 'You left \"$name\"';
  }

  @override
  String get tripRemoveFailed =>
      'That didn\'t work. Check your connection and try again.';

  @override
  String get recentlyDeleted => 'Recently deleted';

  @override
  String recentlyDeletedCount(int count) {
    return 'Recently deleted ($count)';
  }

  @override
  String get recentlyDeletedIntro =>
      'Trips you delete stay here for 30 days. Restoring brings the trip back for everyone in it, with everything it had.';

  @override
  String get recentlyDeletedEmpty =>
      'Nothing here. Deleted trips show up here for 30 days.';

  @override
  String get recentlyDeletedCreatorOnly =>
      'Only the person who created a trip sees it here and can restore it.';

  @override
  String get restore => 'Restore';

  @override
  String deletedAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Deleted $days days ago',
      one: 'Deleted yesterday',
      zero: 'Deleted today',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get tabHome => 'Trip';

  @override
  String get homeMorning => 'Good morning!';

  @override
  String get homeEvening => 'Good evening';

  @override
  String get homeSetOff => 'Off we go!';

  @override
  String homeDayIn(String day, String city) {
    return '$day in $city';
  }

  @override
  String homeDayOf(int n, int total) {
    return 'Day $n of $total';
  }

  @override
  String homeNowUntil(String time) {
    return 'Now · until $time';
  }

  @override
  String get homeNow => 'Now';

  @override
  String homeNextAt(String time) {
    return 'Up next · $time';
  }

  @override
  String homeFirstAt(String time) {
    return 'First stop · $time';
  }

  @override
  String get homeNextAnytime => 'Next on the list';

  @override
  String get homeAnytime => 'Any time';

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
    return '$time left';
  }

  @override
  String homeIn(String time) {
    return 'In $time';
  }

  @override
  String homeWalk(int n) {
    return 'About $n min on foot';
  }

  @override
  String homeRide(int n) {
    return 'About $n min by transit';
  }

  @override
  String get homeNavigate => 'Directions';

  @override
  String homeNavigateTo(String place) {
    return 'Directions to $place';
  }

  @override
  String get homeDone => 'Done here';

  @override
  String homeMarkedDone(String stop) {
    return '\"$stop\" marked as done';
  }

  @override
  String get homeDetails => 'Details';

  @override
  String get homeLater => 'Later today';

  @override
  String get homeFullPlan => 'Full plan';

  @override
  String homeMoreStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'and $n more stops',
      one: 'and 1 more stop',
    );
    return '$_temp0';
  }

  @override
  String get homeDocsToday => 'Documents for today';

  @override
  String get homeAllDocs => 'All documents';

  @override
  String get homeSpentToday => 'Spent today';

  @override
  String get homeAddExpense => 'Add expense';

  @override
  String homeAbout(String amount) {
    return 'About $amount';
  }

  @override
  String get homeTonight => 'Tonight';

  @override
  String get homeNoHotel => 'No place to stay';

  @override
  String get homeAddHotel => 'Add a hotel';

  @override
  String get homeBackToHotel => 'Back to the hotel';

  @override
  String get homeCall => 'Call';

  @override
  String get homeDayDone => 'That\'s it for today';

  @override
  String get homeDayDoneHint => 'All of today\'s stops are behind you';

  @override
  String get homeFreeDay => 'A free day';

  @override
  String homeFreeDayHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places are waiting in the pool',
      one: '1 place is waiting in the pool',
      zero: 'Add some places to the plan',
    );
    return '$_temp0';
  }

  @override
  String get homeOpenPool => 'Open the pool';

  @override
  String homeTomorrow(String day) {
    return 'Tomorrow, $day';
  }

  @override
  String get homeTomorrowFree => 'Tomorrow is still free';

  @override
  String get homeBefore => 'Before the trip';

  @override
  String get homeMissing => 'Still missing';

  @override
  String homeNoBed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nights without a place to stay',
      one: '1 night without a place to stay',
    );
    return '$_temp0';
  }

  @override
  String homeEmptyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days are still empty',
      one: '1 day is still empty',
    );
    return '$_temp0';
  }

  @override
  String get homeAdd => 'Add';

  @override
  String get homePlan => 'Plan';

  @override
  String get homePlannedDays => 'Days planned';

  @override
  String homeOf(int n, int total) {
    return '$n of $total';
  }

  @override
  String get homeToPlan => 'Open the plan';

  @override
  String get homeDocs => 'Documents';

  @override
  String homeDocsSaved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n saved',
      zero: 'None yet',
    );
    return '$_temp0';
  }

  @override
  String homeOffline(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kept offline',
      zero: 'None kept offline',
    );
    return '$_temp0';
  }

  @override
  String get homeAfterTitle => 'What a trip!';

  @override
  String homeDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get homeStops => 'stops';

  @override
  String get homeDays => 'days';

  @override
  String get homeExpenses => 'expenses';

  @override
  String get homeSettle => 'Settle up';

  @override
  String homeOwes(String from, String to) {
    return '$from pays $to';
  }

  @override
  String get homeEven => 'You\'re even, nobody owes anything';

  @override
  String get homeSpentTotal => 'Spent in all';

  @override
  String get homeAllExpenses => 'All expenses';

  @override
  String get homeMissed => 'Didn\'t get to';

  @override
  String homeMissedHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places stayed in the pool for next time',
      one: '1 place stayed in the pool for next time',
    );
    return '$_temp0';
  }

  @override
  String get homeWhereNext => 'Where to next?';

  @override
  String get homeStartList => 'Make a list for before the trip';

  @override
  String get homeAllTasksDone => 'All tasks are done';

  @override
  String get homeNextTask => 'Next task';

  @override
  String homeDue(String date) {
    return 'By $date';
  }

  @override
  String get homeTaskDone => 'Done';

  @override
  String get homeStart => 'Start';

  @override
  String get homeWholeList => 'Whole list';

  @override
  String get homeSaveFailed =>
      'That wasn\'t saved. Check your connection and try again.';

  @override
  String get noteFree => 'Free note';

  @override
  String get noteNew => 'New note';

  @override
  String get noteEdit => 'Edit note';

  @override
  String get noteText => 'What\'s the plan?';

  @override
  String get noteHint => 'For example: shopping downtown';

  @override
  String get noteDay => 'Which day?';

  @override
  String get noteWhen => 'When?';

  @override
  String get noteNoTime => 'No time';

  @override
  String get noteFrom => 'From';

  @override
  String get noteTo => 'Until (optional)';

  @override
  String get noteDetails => 'Details (optional)';

  @override
  String noteAdd(int day) {
    return 'Add to day $day';
  }

  @override
  String get noteSave => 'Save';

  @override
  String get noteSaving => 'Saving…';

  @override
  String get noteDelete => 'Delete';

  @override
  String get noteNeedsText => 'Write something first.';

  @override
  String get noteBadEnd => 'The end time must be after the start.';

  @override
  String get noteFailed =>
      'The note wasn\'t saved. Check your connection and try again.';

  @override
  String get noteDeleteFailed =>
      'The note wasn\'t deleted. Check your connection and try again.';

  @override
  String noteDayChip(int day, String date) {
    return 'Day $day · $date';
  }

  @override
  String get travelers => 'Travelers';

  @override
  String travelersOnTrip(int n) {
    return 'On the trip ($n)';
  }

  @override
  String get travelersInvited => 'Invited';

  @override
  String get travelersFormer => 'Used to be on the trip';

  @override
  String travelerMe(String name) {
    return '$name (me)';
  }

  @override
  String get travelerNoName => 'No name';

  @override
  String get travelerOrganizer => 'Trip organizer';

  @override
  String get travelerCompanion => 'Can edit and invite';

  @override
  String get travelerSince => 'Joined';

  @override
  String get travelerPaid => 'Paid';

  @override
  String get travelerTasks => 'Tasks';

  @override
  String get travelerRename => 'Change name on this trip';

  @override
  String get travelerRenameTitle => 'Which name to show?';

  @override
  String get travelerSave => 'Save';

  @override
  String get travelerHandOver => 'Make trip organizer';

  @override
  String travelerHandOverTitle(String name) {
    return 'Make $name the organizer?';
  }

  @override
  String get travelerHandOverBody =>
      'Only the organizer can remove travelers and delete the trip. You can\'t take the role back yourself.';

  @override
  String travelerHandedOver(String name) {
    return '$name is now the organizer';
  }

  @override
  String get travelerRemove => 'Remove from trip';

  @override
  String travelerRemoveTitle(String name) {
    return 'Remove $name from the trip?';
  }

  @override
  String travelerRemoveAccess(String name) {
    return 'The trip disappears from $name\'s phone, with no notification.';
  }

  @override
  String get travelerRemoveKeeps =>
      'Places, documents and expenses they added stay on the trip.';

  @override
  String travelerRemoveTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n open tasks become anyone\'s again.',
      one: 'One open task becomes anyone\'s again.',
    );
    return '$_temp0';
  }

  @override
  String get travelerOpenBalance => 'Open balance';

  @override
  String get travelerOpenBalanceHint =>
      'It stays in the expenses summary after removing.';

  @override
  String travelerRemoved(String name) {
    return '$name is no longer on the trip';
  }

  @override
  String get travelerBringBack => 'Bring back';

  @override
  String get travelerFormerHint => 'Their expenses and places are still here';

  @override
  String get travelerOnlyOrganizer =>
      'Only the trip\'s organizer can remove travelers.';

  @override
  String get travelerOrganizerLeaves =>
      'To leave the trip, first make someone else the organizer.';

  @override
  String get travelersAdd => 'Add travelers';

  @override
  String get travelersAddMail => 'Invite by email';

  @override
  String get travelersAddHint =>
      'The email they sign in with. The invitation waits in their app for an answer.';

  @override
  String get travelersAddTell =>
      'The app doesn\'t send an email, so let them know yourself.';

  @override
  String get travelersInvite => 'Invite';

  @override
  String get travelersBadMail => 'That doesn\'t look like an email address.';

  @override
  String get travelersAlready => 'That email is already on the trip.';

  @override
  String get travelersBlocked =>
      'The organizer removed this person, and only the organizer can bring them back.';

  @override
  String get travelersInviteSaved => 'Invite saved';

  @override
  String get travelersInviteCanceled => 'Invite canceled';

  @override
  String get travelersFailed =>
      'That wasn\'t saved. Check your connection and try again.';

  @override
  String get nameNotAllowed =>
      'This name has an offensive word in it. Choose another name.';

  @override
  String travelersSee(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n travelers, open the list',
      one: '1 traveler, open the list',
    );
    return '$_temp0';
  }

  @override
  String get tripGone => 'You no longer have access to this trip';

  @override
  String homeLeaveAt(String time) {
    return 'Leave at $time';
  }

  @override
  String get homeLeaveNow => 'Time to go';

  @override
  String homeWalkExact(int n) {
    return '$n min on foot';
  }

  @override
  String homeDriveExact(int n) {
    return '$n min by car';
  }

  @override
  String homeLines(int n, String lines) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Lines $lines',
      one: 'Line $lines',
    );
    return '$_temp0';
  }

  @override
  String get wxClear => 'Clear';

  @override
  String get wxPartly => 'Partly cloudy';

  @override
  String get wxCloudy => 'Cloudy';

  @override
  String get wxFog => 'Fog';

  @override
  String get wxRain => 'Rain';

  @override
  String get wxSnow => 'Snow';

  @override
  String get wxStorm => 'Thunderstorm';

  @override
  String wxFrom(String sky, String time) {
    return '$sky from $time';
  }

  @override
  String wxUntil(String sky, String time) {
    return '$sky until $time';
  }

  @override
  String wxBetween(String sky, String from, String to) {
    return '$sky from $from to $to';
  }

  @override
  String wxAtStop(String sky, int chance) {
    return '$sky during your visit, $chance% chance';
  }

  @override
  String wxDayNight(String max, String min) {
    return '$max by day, $min at night';
  }

  @override
  String get wxHours => 'By the hour';

  @override
  String get wxTitle => 'Weather';

  @override
  String get wxPlanned => 'Your plan';

  @override
  String wxSunset(String time) {
    return 'Sunset $time';
  }

  @override
  String wxWind(int speed) {
    return 'Wind up to $speed km/h';
  }

  @override
  String wxUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get wxForecast => 'The forecast';

  @override
  String get wxTomorrow => 'The forecast arrives tomorrow';

  @override
  String wxArrives(String date) {
    return 'The forecast arrives on $date';
  }

  @override
  String wxOnwards(String day) {
    return '$day onwards';
  }

  @override
  String get wxEstimate =>
      'More than a week ahead this is an estimate. It updates by itself.';

  @override
  String get wxMorning => 'In the morning';

  @override
  String get wxNoon => 'From noon';

  @override
  String get wxNoHours => 'There is no hourly forecast for this day yet.';

  @override
  String wxMoreDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more days in the plan',
      one: '1 more day in the plan',
    );
    return '$_temp0';
  }

  @override
  String get homeLate => 'Running late';

  @override
  String get lateTitle => 'Running late? Let\'s move the day';

  @override
  String lateHowLong(String stop) {
    return 'How much longer at \"$stop\"?';
  }

  @override
  String get lateHowMuch => 'How late will you be?';

  @override
  String get lateHour => '1 hour';

  @override
  String lateWas(String time) {
    return 'Was $time';
  }

  @override
  String get lateBooked => 'Has a ticket or document, keeps its time';

  @override
  String get lateSame => 'No change';

  @override
  String lateRoom(int n, String stop) {
    return 'You\'ll have $n min at \"$stop\".';
  }

  @override
  String lateLeave(String stop, String time) {
    return 'Leave for \"$stop\" at about $time.';
  }

  @override
  String lateMissed(String stop) {
    return 'You won\'t make it to \"$stop\" in time.';
  }

  @override
  String get lateMidnight =>
      'That pushes the day past midnight. Pick less time, or skip a stop.';

  @override
  String get lateNoDocs =>
      'Couldn\'t check which stops have tickets, so the day can\'t move right now.';

  @override
  String lateMove(String time) {
    return 'Move by $time';
  }

  @override
  String lateStay(String time) {
    return 'Stay $time longer';
  }

  @override
  String lateSkip(String stop) {
    return 'Skip \"$stop\"';
  }

  @override
  String lateMoved(String time) {
    return 'The day moved by $time';
  }

  @override
  String lateStayed(String time) {
    return 'Staying $time longer';
  }

  @override
  String lateSkipped(String stop) {
    return 'Skipped \"$stop\". It stays on the day without a time';
  }

  @override
  String get partMorning => 'Morning';

  @override
  String get partNoon => 'Afternoon';

  @override
  String get partEvening => 'Evening';

  @override
  String get partMorningHours => 'until 12:00';

  @override
  String get partNoonHours => '12:00 to 17:00';

  @override
  String get partEveningHours => 'from 17:00';

  @override
  String get partEmpty => 'Free. Drag a stop here or add a place';

  @override
  String get stopDrag => 'Drag to reorder';

  @override
  String get stopDetails => 'Place details and directions';

  @override
  String get stopPart => 'Part of the day';

  @override
  String get stopTime => 'Time';

  @override
  String get stopNoTime => 'No time';

  @override
  String get stopSetTime => 'Set a time';

  @override
  String get stopEarlier => '15 minutes earlier';

  @override
  String get stopLater => '15 minutes later';

  @override
  String get stopLength => 'How long';

  @override
  String get stopDay => 'Day';

  @override
  String get stopRemove => 'Remove from day';

  @override
  String get stopSave => 'Save';

  @override
  String get stopClose => 'Close';

  @override
  String stopSaved(String stop) {
    return '$stop was updated';
  }

  @override
  String stopMovedTo(String stop, String time) {
    return '$stop at $time';
  }

  @override
  String get stopOrdered => 'The order was updated';

  @override
  String stopMovedDay(String stop, int day) {
    return '$stop moved to day $day';
  }

  @override
  String stopRemoved(String stop) {
    return '$stop was removed from the day';
  }

  @override
  String stopRemovedInPool(String stop) {
    return '$stop was removed from the day and stays in the pool';
  }

  @override
  String get mapSearchHint => 'Search the map';

  @override
  String get mapClearSearch => 'Clear search';

  @override
  String get mapPickDay => 'Choose a day';

  @override
  String get mapWholePool => 'Whole pool';

  @override
  String mapDay(int day) {
    return 'Day $day';
  }

  @override
  String mapDayDate(int day, String date) {
    return 'Day $day · $date';
  }

  @override
  String mapShownCount(int shown, int total) {
    return '$shown of $total places';
  }

  @override
  String get mapShowAll => 'Clear';

  @override
  String get mapNoneInCategories =>
      'No places here in the categories you picked.';

  @override
  String get mapNoResults => 'No place like that in this trip.';

  @override
  String get mapNoLocation => 'No location';

  @override
  String addedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get close => 'Close';

  @override
  String get copy => 'Copy';

  @override
  String get change => 'Change';

  @override
  String get back => 'Back';

  @override
  String get remove => 'Remove';

  @override
  String get clear => 'Clear';

  @override
  String get search => 'Search';

  @override
  String get sending => 'Sending…';

  @override
  String get all => 'All';

  @override
  String get me => 'Me';

  @override
  String get other => 'Other';

  @override
  String get tryAgain => 'Try again';

  @override
  String get loadFailed => 'Couldn\'t load this';

  @override
  String get saveFailed =>
      'Saving failed. Check your connection and try again.';

  @override
  String listAnd(String items, String last) {
    return '$items and $last';
  }

  @override
  String quoted(String text) {
    return '\"$text\"';
  }

  @override
  String dayInTrip(int day) {
    return 'Day $day';
  }

  @override
  String weekdayShort(String day) {
    return '$day';
  }

  @override
  String dateRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get today => 'Today';

  @override
  String get notesLabel => 'Notes';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get notALink => 'That doesn\'t look like a link.';

  @override
  String get noLocation => 'No location';

  @override
  String get openInMaps => 'Open in Google Maps';

  @override
  String get nights => 'Nights';

  @override
  String nightsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nights',
      one: '1 night',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get catFood => 'Food';

  @override
  String get catBaths => 'Baths';

  @override
  String get catSight => 'Sights';

  @override
  String get catMarket => 'Markets';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catNightlife => 'Bars';

  @override
  String get modeWalk => 'Walk';

  @override
  String get modeTransit => 'Transit';

  @override
  String get modeCar => 'Car';

  @override
  String get expAttractions => 'Attractions';

  @override
  String get expTransport => 'Transport';

  @override
  String get expShopping => 'Shopping';

  @override
  String get expLodging => 'Lodging';

  @override
  String get docFlights => 'Flights';

  @override
  String get docFlight => 'Flight';

  @override
  String get docLodging => 'Lodging';

  @override
  String get docTickets => 'Tickets';

  @override
  String get docTicket => 'Ticket';

  @override
  String get docInsurance => 'Insurance';

  @override
  String get docPassports => 'Passports';

  @override
  String get docPassport => 'Passport';

  @override
  String get docOne => 'Document';

  @override
  String get payPaid => 'Paid';

  @override
  String get payAtProperty => 'Pay on site';

  @override
  String get stayDirect => 'Direct';

  @override
  String get srcTiktok => 'TikTok';

  @override
  String get srcInstagram => 'Instagram';

  @override
  String get srcArticle => 'Article';

  @override
  String get srcText => 'Text';

  @override
  String get srcVideo => 'Video';

  @override
  String get srcLink => 'Link';

  @override
  String get importQueued => 'Waiting';

  @override
  String get importReadingArticle => 'Reading';

  @override
  String get importDownloading => 'Reading the video';

  @override
  String get importListening => 'Listening';

  @override
  String get importFinding => 'Looking for places';

  @override
  String get importReady => 'Ready';

  @override
  String get importFailed => 'Failed';

  @override
  String get kindFlight => 'Flight';

  @override
  String get kindLodging => 'Lodging';

  @override
  String get kindTransport => 'Ride';

  @override
  String get kindNote => 'Note';

  @override
  String get errSignIn => 'You need to sign in again.';

  @override
  String get errOffline => 'No connection. Check your internet and try again.';

  @override
  String errServer(int code) {
    return 'Something went wrong ($code). Try again.';
  }

  @override
  String get errBusy => 'Too many requests. Try again in a moment.';

  @override
  String get searchLimitPerson =>
      'You\'ve reached your search limit for now. Paste a Google Maps link or mark the place on the map, or try again tomorrow.';

  @override
  String get searchLimitApp =>
      'The app has used up its searches for this month. Paste a Google Maps link, or mark the place on the map.';

  @override
  String get errMapsLink => 'We couldn\'t find a location in that link.';

  @override
  String get errDocOffline =>
      'This document isn\'t saved on the phone and there\'s no connection.';

  @override
  String get errDocNoApp => 'No app on this phone can open this file.';

  @override
  String get errDocTooBig => 'The file is larger than 20MB.';

  @override
  String get errStayNoRate =>
      'The hotel was saved, but there\'s no exchange rate, so the expense wasn\'t added.';

  @override
  String get errRateRetry =>
      'No exchange rate for this currency. Check your connection and try again.';

  @override
  String get errRate => 'No exchange rate for this currency.';

  @override
  String get errTripGone => 'This trip is no longer available';

  @override
  String get poolTitle => 'Our places';

  @override
  String get poolSearch => 'Search the pool';

  @override
  String poolAll(int n) {
    return 'All $n';
  }

  @override
  String get poolPutOnDay => 'Add to a day';

  @override
  String get poolFindLocation => 'Find location';

  @override
  String get poolDelete => 'Delete from the pool';

  @override
  String poolMissing(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places have no location',
      one: '1 place has no location',
    );
    return '$_temp0';
  }

  @override
  String get poolFindNow => 'Find now';

  @override
  String get poolHintTitle => 'Seen a good video?';

  @override
  String get poolHintBody =>
      'Paste a TikTok, Instagram or article link and we\'ll find the places in it';

  @override
  String get poolFromVideo => 'From a video';

  @override
  String get poolFromArticle => 'From an article';

  @override
  String importTextShort(int n) {
    return 'The text needs at least $n characters.';
  }

  @override
  String get importTextTitle => 'Paste text';

  @override
  String get importLinkTitle => 'Import from a link';

  @override
  String get importTextIntro =>
      'An article behind a paywall, or a message with tips? Paste the text and we\'ll find the places in it.';

  @override
  String get importLinkIntro =>
      'A TikTok or Instagram video, or an article with tips. We\'ll find the places and offer to add them to the pool.';

  @override
  String get importTextHint => 'Paste the text here';

  @override
  String get importPaste => 'Paste';

  @override
  String get importHaveLink => 'I have a link';

  @override
  String get importNoLink => 'No link? Paste text';

  @override
  String get importFind => 'Find places';

  @override
  String get importNewLink => 'New link';

  @override
  String importLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n free imports left',
      one: '1 free import left',
    );
    return '$_temp0';
  }

  @override
  String get importLimitTrip =>
      'You\'ve used all the free imports on this trip. The places you found stay, and you can keep adding places by hand.';

  @override
  String get importLimitPerson =>
      'You\'ve used all your free imports for this year. The places you found stay, and you can keep adding places by hand.';

  @override
  String get importLimitApp =>
      'The app has used up its imports for this month. They start again on the 1st, and you can keep adding places by hand.';

  @override
  String get importCaptionOnly =>
      'These places come from the post\'s caption, not from the video itself.';

  @override
  String get aiAskTitle => 'Send this to AI?';

  @override
  String get aiAskIntro =>
      'That\'s how we find the places. Don\'t send content with private details.';

  @override
  String get aiAskWhat => 'What is sent';

  @override
  String get aiAskWhatBody =>
      'The video and its caption, or the article or text you pasted, and your trip\'s destination';

  @override
  String get aiAskWho => 'Who gets it';

  @override
  String get aiAskWhoBody => 'OpenRouter and Google, outside AI services';

  @override
  String get aiAskNot => 'What isn\'t sent';

  @override
  String get aiAskNotBody => 'Your name, email and documents';

  @override
  String get aiAskAllowAndFind => 'Allow and find places';

  @override
  String get aiAskAllow => 'Allow';

  @override
  String get aiAskNotNow => 'Not now';

  @override
  String get aiAskOnce => 'We ask once. You can change this in Settings.';

  @override
  String get aiDeclinedTitle => 'Nothing was sent.';

  @override
  String get aiDeclinedBody =>
      'Without permission we can\'t look for places in an import, but you can always add a place by hand.';

  @override
  String get aiPermissionNeeded =>
      'Imports need your permission to send them to AI.';

  @override
  String get aiPermissionFailed =>
      'Your answer wasn\'t saved. Check your connection and try again.';

  @override
  String get settingsAiImport => 'AI imports';

  @override
  String get settingsAiImportHint =>
      'Imports are sent to OpenRouter and Google';

  @override
  String get placeAbout => 'About the place';

  @override
  String get placeAboutByAi => 'Written by AI, may contain mistakes';

  @override
  String get placeAboutOffer => 'Write descriptions of the places';

  @override
  String get aiPlacesTitle => 'Describe your places with AI?';

  @override
  String get aiPlacesIntro =>
      'A few words about every place in the pool, including ones you add later.';

  @override
  String get aiPlacesWhatBody =>
      'The names, types and addresses of the places in your trips, the destinations, and what your imports said about the places';

  @override
  String get aiPlacesAllow => 'Allow and write descriptions';

  @override
  String get settingsAiPlaces => 'AI place descriptions';

  @override
  String get settingsAiPlacesHint =>
      'Details of the places in the pool are sent to OpenRouter and Google';

  @override
  String get settingsShareUsage => 'Share usage and crashes';

  @override
  String get settingsShareUsageHint =>
      'Which screens are opened and what crashed, never what is in your trips';

  @override
  String get importByHand => 'Add a place by hand';

  @override
  String get importEmpty =>
      'Nothing imported yet.\nPaste a link to a video or an article and we\'ll find the places in it.';

  @override
  String importAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places added to the pool',
      one: '1 place added to the pool',
    );
    return '$_temp0';
  }

  @override
  String importUpdated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places updated',
      one: '1 place updated',
    );
    return '$_temp0';
  }

  @override
  String importUpdatedAndAdded(String updated, int n) {
    return '$updated, $n added';
  }

  @override
  String importSaveAdd(int n) {
    return 'Add to the pool ($n)';
  }

  @override
  String importSaveUpdate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Update $n places',
      one: 'Update 1 place',
    );
    return '$_temp0';
  }

  @override
  String importSaveBoth(String update, int n) {
    return '$update and add $n';
  }

  @override
  String get importNoneFound => 'We found no places in this link.';

  @override
  String importFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'We found $n places',
      one: 'We found 1 place',
    );
    return '$_temp0';
  }

  @override
  String get importKnown => 'Already in your pool';

  @override
  String importKnownHint(int n) {
    return '$n · we\'ll add this source to them';
  }

  @override
  String get importFresh => 'New places';

  @override
  String get importDone => 'Already added';

  @override
  String get importWait =>
      'This takes about a minute. You can close this; we\'ll keep going, and you\'ll find it under \"More\" > \"Imports\".';

  @override
  String get importUnreadable => 'We couldn\'t read the link';

  @override
  String get importUnreadableHint =>
      'It may be private, behind a paywall or unavailable. Try again, or copy its text and paste it as a new import.';

  @override
  String get importRetrying => 'Trying…';

  @override
  String get importInPool => 'In the pool';

  @override
  String get importHaveIt => 'Do we already have it?';

  @override
  String get importJoins => 'Joins ';

  @override
  String get joinTitle => 'Which place is this?';

  @override
  String joinMeters(int n) {
    return '$n m from the place we found';
  }

  @override
  String joinKm(String n) {
    return '$n km from the place we found';
  }

  @override
  String get joinNoneNear =>
      'No place nearby in the pool. You can search by name.';

  @override
  String get joinNoResults => 'Not found in the pool.';

  @override
  String get joinSearch => 'Another place from the pool';

  @override
  String get joinNone => 'None of these';

  @override
  String get joinAsNew => 'Add as a new place';

  @override
  String joinTo(String name) {
    return 'Join to $name';
  }

  @override
  String placeDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String placeDeleteBody(String days) {
    return 'This place is planned for $days. Deleting it also takes it off the schedule.';
  }

  @override
  String placeDeleted(String name) {
    return '$name was deleted from the pool';
  }

  @override
  String placeDeletedBoth(String name) {
    return '$name was deleted from the pool and the schedule';
  }

  @override
  String placeDeleteFailed(String name) {
    return 'We couldn\'t delete $name. Check your connection and try again.';
  }

  @override
  String get placeWhichDay => 'Which day?';

  @override
  String placeAddedTo(String name, String day) {
    return '$name was added to $day';
  }

  @override
  String get placeNeedsName => 'The place needs a name.';

  @override
  String get placeEdit => 'Edit place';

  @override
  String get placeName => 'Place name';

  @override
  String get placeNameOrLink => 'Place name or Google Maps link';

  @override
  String get placeNotInPool => 'This place is no longer in the pool.';

  @override
  String placeOnDay(String day) {
    return 'Planned for $day';
  }

  @override
  String get placeSearchMaps => 'Search in Google Maps';

  @override
  String get placeFixLocation => 'Fix location';

  @override
  String get placeAddressCopied => 'Address copied';

  @override
  String get placeShowOnMap => 'Show on map';

  @override
  String get placeNoLocationYet =>
      'No location yet, so this place isn\'t on the map.';

  @override
  String get placeHeard => 'Where we heard about it';

  @override
  String placeSources(int n) {
    return '$n sources';
  }

  @override
  String placeSameSource(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more places from this source',
      one: '1 more place from this source',
    );
    return '$_temp0';
  }

  @override
  String get srcWatchTiktok => 'Watch on TikTok';

  @override
  String get srcWatchInstagram => 'Watch on Instagram';

  @override
  String get srcReadArticle => 'Read the article';

  @override
  String get srcPastedText => 'Pasted text';

  @override
  String get srcUploadedVideo => 'Uploaded video';

  @override
  String get srcOpenLink => 'Open the link';

  @override
  String locateTitle(String name) {
    return 'Where is $name?';
  }

  @override
  String get locateNone =>
      'Nothing found. Try another name or a Google Maps link, or mark it on the map.';

  @override
  String get locateSave => 'Save location';

  @override
  String get locateMark => 'Mark it on the map myself';

  @override
  String get locatePartFailed =>
      'Some weren\'t saved. Check your connection and try again.';

  @override
  String locateLooking(int done, int total) {
    return 'Looking for locations… $done/$total';
  }

  @override
  String locateFound(int n, int total) {
    return 'Found locations for $n of $total';
  }

  @override
  String get locateCheck =>
      'Check that these are the right places. You can untick one or search yourself.';

  @override
  String get locateNothing => 'Nothing to save';

  @override
  String locateSaveCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Save $n locations',
      one: 'Save 1 location',
    );
    return '$_temp0';
  }

  @override
  String get locateSaved => 'Saved';

  @override
  String get locateSearching => 'Searching…';

  @override
  String get locateNotFound => 'Not found';

  @override
  String get locateManual => 'Search myself';

  @override
  String get locateDrag => 'Move the map until the pin is on the place';

  @override
  String get locateHere => 'It\'s here';

  @override
  String placeUpdated(String name) {
    return '$name was updated';
  }

  @override
  String get placeCategory => 'Category';

  @override
  String get placePlanDay => 'Add it to a day?';

  @override
  String get placePoolOnly => 'Pool only';

  @override
  String get placeNoDay => 'No day';

  @override
  String get placeWhatToAdd => 'What would you like to add to it?';

  @override
  String get placeLinkHint => 'A link to an article, reel or TikTok';

  @override
  String get placeUpdateExisting => 'Update the existing place';

  @override
  String get placeIsOther => 'It\'s a different place, add it as new';

  @override
  String get placeAddToDay => 'Add to the day';

  @override
  String get placeAlready => 'This place is already in the pool';

  @override
  String get placeLocated => 'Location found, it will show on the map';

  @override
  String get placeNoResults =>
      'Nothing found. You can save without a location, or paste a Google Maps link.';

  @override
  String dayAdded(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places added to $day',
      one: '1 place added to $day',
    );
    return '$_temp0';
  }

  @override
  String get dayUndoFailed =>
      'Undo failed. Check your connection and try again.';

  @override
  String dayAddTo(String day) {
    return 'Add to $day';
  }

  @override
  String dayFrom(String time) {
    return 'From $time';
  }

  @override
  String get dayAtEnd => 'At the end of the day';

  @override
  String get dayFromPool => 'From the pool';

  @override
  String get dayPoolEmpty =>
      'The pool is still empty. You can add a new place.';

  @override
  String get dayNoSuchPlace => 'No place like that in the pool.';

  @override
  String dayAlreadyOn(String days) {
    return 'Already on $days';
  }

  @override
  String dayPick(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Add $n places',
      one: 'Add 1 place',
      zero: 'Choose places to add',
    );
    return '$_temp0';
  }

  @override
  String todayTitleIn(int day, String city) {
    return 'Day $day in $city';
  }

  @override
  String todayIn(int n) {
    return 'In $n min';
  }

  @override
  String todayInHours(int h, int n) {
    return 'In $h h $n min';
  }

  @override
  String get todayNext => 'Up next';

  @override
  String get durHour => '1 hour';

  @override
  String get durHourHalf => '1.5 hours';

  @override
  String get durTwoHours => '2 hours';

  @override
  String durMinutes(int n) {
    return '$n min';
  }

  @override
  String durHours(String n) {
    return '$n hours';
  }

  @override
  String get todayDone => 'Done';

  @override
  String todayFree(String from, String to) {
    return 'Free $from to $to';
  }

  @override
  String get todayAddHere => 'Add here';

  @override
  String get todayEmpty => 'This day is still empty. Add places from the pool.';

  @override
  String get mapDayEmpty =>
      'No places with a location on this day. Add places from the pool or with the plus button.';

  @override
  String get mapPoolEmpty => 'No places with a location in the pool yet.';

  @override
  String get yourTrips => 'Your trips';

  @override
  String get tripsLoadFailed => 'We couldn\'t load your trips.';

  @override
  String get allTrips => 'All trips';

  @override
  String get tripOpenNow => 'Open now';

  @override
  String get secDocuments => 'Documents';

  @override
  String get secBookings => 'Bookings';

  @override
  String get secMoney => 'Money and phone';

  @override
  String get secHome => 'At home';

  @override
  String get secEssentials => 'Essentials';

  @override
  String get secClothes => 'Clothes';

  @override
  String get secHealth => 'Toiletries and health';

  @override
  String get secGear => 'Gear';

  @override
  String get dueOnDay => 'On the day of the flight';

  @override
  String dueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String get dueWeek => '1 week before';

  @override
  String get dueTwoWeeks => '2 weeks before';

  @override
  String get dueMonth => '1 month before';

  @override
  String get dueTwoMonths => '2 months before';

  @override
  String get ideaPassportValid => 'Passport valid for at least 6 months';

  @override
  String get ideaInsurance => 'Travel insurance';

  @override
  String get ideaCheckIn => 'Check in for the flight';

  @override
  String get ideaFlights => 'Return flights';

  @override
  String get ideaHotel => 'A hotel for every night';

  @override
  String get ideaTransfer => 'Airport transfer';

  @override
  String ideaCash(String currency) {
    return 'Order cash ($currency)';
  }

  @override
  String get ideaCard => 'Check that the credit card works abroad';

  @override
  String get ideaEsim => 'eSIM or a roaming plan';

  @override
  String get ideaMaps => 'Download offline maps';

  @override
  String ideaMapsOf(String place) {
    return 'Download offline maps of $place';
  }

  @override
  String get ideaPlants => 'Someone to water the plants';

  @override
  String get ideaFridge => 'Empty the fridge and turn off the water heater';

  @override
  String get ideaPassport => 'Passport';

  @override
  String get ideaWallet => 'Wallet and credit card';

  @override
  String get ideaCharger => 'Charger and power bank';

  @override
  String ideaAdapter(String plugs) {
    return 'Power adapter for type $plugs sockets';
  }

  @override
  String get ideaPlugOr => ' or ';

  @override
  String get ideaShoes => 'Comfortable walking shoes';

  @override
  String get ideaCoat => 'Warm coat';

  @override
  String get ideaGloves => 'Gloves and a hat';

  @override
  String get ideaSunHat => 'Sun hat and sunglasses';

  @override
  String get ideaSwimsuit => 'Swimsuit and flip-flops for the baths';

  @override
  String get ideaMedicine => 'Regular medication';

  @override
  String get ideaToiletries => 'Toiletry bag';

  @override
  String get ideaHeadphones => 'Headphones';

  @override
  String get ideaLiquids => 'Clear bag for liquids on the flight';

  @override
  String get checkWhatPack => 'What do you need to pack?';

  @override
  String get checkWhatDo => 'What needs to be done?';

  @override
  String get checkNotSaved => 'Not saved. Check your connection and try again.';

  @override
  String get checkNewItem => 'New item to pack';

  @override
  String get checkEditItem => 'Edit item';

  @override
  String get checkNewTask => 'New task';

  @override
  String get checkEditTask => 'Edit task';

  @override
  String get checkPackHint => 'What to pack';

  @override
  String get checkTaskHint => 'What needs doing';

  @override
  String get checkGroup => 'Group';

  @override
  String get checkTopic => 'Topic';

  @override
  String get checkByWhen => 'By when';

  @override
  String get checkNoDate => 'No due date';

  @override
  String get checkWho => 'Who';

  @override
  String get checkAnyone => 'Any of us';

  @override
  String get checkEachPerson => 'Each person';

  @override
  String get checkNote => 'Note (optional)';

  @override
  String get checkAdd => 'Add to the list';

  @override
  String get checkNotDeleted =>
      'Not deleted. Check your connection and try again.';

  @override
  String get checkDelete => 'Delete from the list';

  @override
  String get checkNotAdded => 'Not added. Check your connection and try again.';

  @override
  String get checkIdeasTitle => 'Ideas for the list';

  @override
  String checkIdeasHint(String place) {
    return 'Based on $place and your dates. Untick anything you don\'t need.';
  }

  @override
  String get checkIdeasNone => 'All the ideas are already on the list.';

  @override
  String get checkTasks => 'Tasks';

  @override
  String get checkPacking => 'Packing';

  @override
  String checkAddCount(int n) {
    return 'Add $n to the list';
  }

  @override
  String get checkSomeone => 'Someone on the trip';

  @override
  String checkDaysLeft(int n) {
    return '$n days to go';
  }

  @override
  String get checkFlyTomorrow => 'Flying tomorrow';

  @override
  String get checkFlyToday => 'Flying today';

  @override
  String get checkStarted => 'The trip has started';

  @override
  String get checkTickFailed =>
      'The tick wasn\'t saved. Check your connection and try again.';

  @override
  String get checkTitle => 'Before the trip';

  @override
  String get checkIdeas => 'Ideas';

  @override
  String get checkItem => 'Item';

  @override
  String get checkTask => 'Task';

  @override
  String checkProgress(int done, int total, int packed, int toPack) {
    return 'Tasks $done/$total · My packing $packed/$toPack';
  }

  @override
  String checkTasksOf(int done, int total) {
    return 'Tasks $done/$total';
  }

  @override
  String get checkNoTasks =>
      'No tasks yet. You can start from a ready-made list for your destination and dates, and delete what you don\'t need.';

  @override
  String get checkMine => 'Mine';

  @override
  String get checkOpen => 'Open';

  @override
  String get checkEveryone => 'All';

  @override
  String get checkAllDone => 'All done, ready to fly!';

  @override
  String checkLate(String date) {
    return 'Overdue · was due $date';
  }

  @override
  String checkDue(String date, String when) {
    return 'By $date · $when';
  }

  @override
  String get checkAuto => 'Ticked automatically: there\'s a hotel under Stays';

  @override
  String checkEachOf(int n, int total) {
    return 'Each person · $n of $total';
  }

  @override
  String checkDoneBy(String name) {
    return 'Done · $name';
  }

  @override
  String get checkNoPacking =>
      'The packing list is empty. Everyone ticks what they packed, so one list works for all of you.';

  @override
  String checkPackedOf(int n, int total) {
    return 'Packed $n/$total';
  }

  @override
  String get checkOwnOnly => 'Everyone ticks only what they packed';

  @override
  String get checkLongPress => 'Long-press an item to edit or delete it';

  @override
  String get checkReady => 'ready';

  @override
  String get checkReadyList => 'Ready-made list';

  @override
  String get checkAddOwn => 'Add my own';

  @override
  String get shareTitle => 'Share to a trip';

  @override
  String get shareNoTrips => 'No trips yet. Create a trip and try again.';

  @override
  String get shareWhichTrip => 'Which trip';

  @override
  String get shareNoLink =>
      'We found no link in what you shared. Share a link to a video or an article.';

  @override
  String get shareWillFind => 'We\'ll find the places in it';

  @override
  String get newSearchFailed =>
      'The search didn\'t work. Check your connection and try again.';

  @override
  String newNameTo(String places) {
    return 'Trip to $places';
  }

  @override
  String get newMoney => 'Currencies';

  @override
  String get newLocalMoney => 'Local currency';

  @override
  String get newHomeMoney => 'Home currency';

  @override
  String newInviteFailed(String names) {
    return 'The trip was created, but we couldn\'t invite $names. You can try again from the trip.';
  }

  @override
  String get newFailed => 'We couldn\'t create the trip. Try again.';

  @override
  String newStep(int n) {
    return '$n of 3';
  }

  @override
  String get newWhere => 'Where are you going?';

  @override
  String newRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get newCityHint => 'A city, such as Rome';

  @override
  String get newMoreCity => 'Another city…';

  @override
  String get newName => 'Trip name';

  @override
  String get newSuggestion => 'Suggested';

  @override
  String get newPickMoney =>
      'What currency do they use there? Choose a local currency.';

  @override
  String newMoneyLine(String local, String home) {
    return 'Local currency $local · Home currency $home';
  }

  @override
  String get newNextWhen => 'Next: when?';

  @override
  String get newPickDay => 'Choose a day';

  @override
  String get newWhen => 'When?';

  @override
  String get newLeave => 'Leaving';

  @override
  String get newReturn => 'Returning';

  @override
  String newLength(String days, String nights) {
    return '$days, $nights';
  }

  @override
  String get newNextWho => 'Next: who\'s coming?';

  @override
  String get newWho => 'Who\'s coming?';

  @override
  String get newWhoHint =>
      'Enter the email they sign in with. The trip will show up for them by itself.';

  @override
  String newBadMail(String mail) {
    return '\"$mail\" doesn\'t look like an email address.';
  }

  @override
  String get newSkip => 'You can also skip this and invite people later.';

  @override
  String get newPreview => 'This is how it will look';

  @override
  String newWith(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'with $n more people',
      one: 'with 1 more person',
    );
    return '$_temp0';
  }

  @override
  String get newCreating => 'Creating…';

  @override
  String get newGo => 'Let\'s go';

  @override
  String get newPrevMonth => 'Previous month';

  @override
  String get newNextMonth => 'Next month';

  @override
  String get stayDates => 'Check-in and check-out';

  @override
  String get stayNeedsName => 'The hotel needs a name.';

  @override
  String get stayBadPrice => 'The price doesn\'t look like a number.';

  @override
  String get staySaveFailed =>
      'The hotel wasn\'t saved. Check your connection and try again.';

  @override
  String get stayNew => 'New hotel';

  @override
  String get stayEdit => 'Edit hotel';

  @override
  String get stayName => 'Hotel name or Google Maps link';

  @override
  String get stayFind => 'Find location';

  @override
  String get stayAddress => 'Address (as on the booking)';

  @override
  String get stayCity => 'City';

  @override
  String get stayDatesLabel => 'Dates';

  @override
  String get stayConfirmation => 'Confirmation number';

  @override
  String get stayProvider => 'Booked through (Booking, Airbnb…)';

  @override
  String get stayTotal => 'Total price';

  @override
  String get optional => 'Optional';

  @override
  String get stayPaidHint =>
      'A paid hotel with a price is also added to the expenses.';

  @override
  String get stayMore => 'More details: times, phone, cancellation, notes';

  @override
  String get stayInFrom => 'Check-in from';

  @override
  String get stayOutBy => 'Check-out by';

  @override
  String get stayCancelBy => 'Free cancellation until';

  @override
  String get phone => 'Phone';

  @override
  String get stayLink => 'Booking link';

  @override
  String get stayNotes => 'Notes: safe code, breakfast, parking…';

  @override
  String get stayAdd => 'Add hotel';

  @override
  String get notEntered => 'Not entered';

  @override
  String get staysTitle => 'Stays';

  @override
  String get stayHotel => 'Hotel';

  @override
  String get stayNoCity => 'No city';

  @override
  String stayDocTitle(String name) {
    return 'Booking confirmation · $name';
  }

  @override
  String get stayTransitNights => 'Nights on the way';

  @override
  String get stayTransitNight => 'Night on the way';

  @override
  String get stayDeleteBody => 'Its expense and documents will stay.';

  @override
  String stayCovered(int n, int total) {
    return '$n of $total covered';
  }

  @override
  String stayMissing(String date) {
    return 'No place to stay on the night of $date';
  }

  @override
  String get stayAddThisNight => '+ Hotel for this night';

  @override
  String get stayThisTransit => 'On the way that night';

  @override
  String stayDouble(String dates) {
    return 'Two hotels on the same night: $dates. Check that it isn\'t a double booking.';
  }

  @override
  String get stayNone => 'No stay';

  @override
  String stayNoneOn(String date) {
    return '$date, no stay';
  }

  @override
  String get stayOnWay => 'On the way';

  @override
  String get stayEmpty => 'No hotels yet';

  @override
  String get stayEmptyHint =>
      'Add each hotel you booked: dates, address and confirmation number. It will show in the schedule, on the map and in the expenses.';

  @override
  String get stayFirst => '+ First hotel';

  @override
  String get stayCheckIn => 'Check-in';

  @override
  String get stayCheckOut => 'Check-out';

  @override
  String get stayOpenMaps => 'Open in maps';

  @override
  String get stayTapCopy => 'Confirmation · tap to copy';

  @override
  String get stayPrice => 'Price';

  @override
  String stayCancelUntil(String date) {
    return 'Free cancellation until $date';
  }

  @override
  String get stayPayThere =>
      'To be paid on site. Once paid, it goes into the expenses.';

  @override
  String get stayUpload => 'Upload confirmation';

  @override
  String get stayBooking => 'Booking';

  @override
  String get stayInExpenses => 'In expenses ✓';

  @override
  String get expNeedsAmount => 'Enter an amount.';

  @override
  String get expOffline =>
      'No connection. The expense is on the phone and will be saved when you\'re back online.';

  @override
  String get expSaveFailed =>
      'The expense wasn\'t saved. Check your connection and try again.';

  @override
  String get expDeleteFailed =>
      'Deleting failed. Check your connection and try again.';

  @override
  String get expNew => 'New expense';

  @override
  String get expEdit => 'Edit expense';

  @override
  String expRate(String currency, String rate, String home) {
    return 'Saved rate: 1 $currency = $rate $home';
  }

  @override
  String get expWhat => 'What for';

  @override
  String get expDescription => 'Description (optional)';

  @override
  String get expWhoPaid => 'Who paid';

  @override
  String get expWhen => 'When';

  @override
  String get expNoLink => 'Not linked to the schedule';

  @override
  String get expShared => 'Shared expense';

  @override
  String get expSharedHint => 'Split half and half';

  @override
  String get expPersonalHint => 'Personal: not counted between you';

  @override
  String get add => 'Add';

  @override
  String get expDeleteYes => 'Yes, delete';

  @override
  String get expDelete => 'Delete expense';

  @override
  String get expNameFailed => 'The name wasn\'t saved. Check your connection.';

  @override
  String get expSummary => 'Summary';

  @override
  String get expWhoOwes => 'Who owes whom';

  @override
  String get expNeedTwo => 'This needs two people on the trip.';

  @override
  String get expEven => 'You\'re even 🎉';

  @override
  String get expSplitNote =>
      'Shared expenses are split half and half. Personal ones aren\'t counted.';

  @override
  String expPersonalPart(String amount) {
    return '$amount of it personal';
  }

  @override
  String get expByCategory => 'By category';

  @override
  String get expNoneYet => 'No expenses yet.';

  @override
  String get expMyName => 'My name in the list';

  @override
  String get expNameHint => 'For example: Alex';

  @override
  String get expPartner => 'Travel partner';

  @override
  String get expTitle => 'Expenses';

  @override
  String get expSummaryButton => 'Summary';

  @override
  String get expOne => 'Expense';

  @override
  String get expEmpty =>
      'No expenses yet.\nTap \"Expense\" to add the first one.';

  @override
  String expTodayOn(String date) {
    return 'Today · $date';
  }

  @override
  String expYesterdayOn(String date) {
    return 'Yesterday · $date';
  }

  @override
  String get expTotal => 'Total so far';

  @override
  String expCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n expenses',
      one: '1 expense',
    );
    return '$_temp0';
  }

  @override
  String get expPersonal => 'Personal';

  @override
  String get expWaiting => 'On the phone, will be saved when you\'re online';

  @override
  String expPaidBy(String name) {
    return 'Paid by $name';
  }

  @override
  String get notifTestSent => 'Sent! Check your phone';

  @override
  String get notifTitle => 'Notifications';

  @override
  String get notifTripFailed => 'We couldn\'t load the trip';

  @override
  String get notifThisTrip => 'Countdown for this trip';

  @override
  String get notifPast => 'Already passed';

  @override
  String get notifHint =>
      'Notifications follow the time on your phone, and update each time you open the app, even if the trip dates changed.';

  @override
  String get notifTest => 'Send me a test notification';

  @override
  String get notifNextTrip => 'Next trip';

  @override
  String get notifTrip => 'The trip';

  @override
  String notifDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get notifBlocked =>
      'Notifications for this app are turned off on the phone.';

  @override
  String get notifTurnOn => 'Turn on';

  @override
  String get notifChannel => 'Countdown';

  @override
  String get notifChannelHint =>
      'Reminders a week, 3 days and a day before the trip, and on the morning you leave';

  @override
  String get notifMute => 'Mute this trip';

  @override
  String get remWeek => 'A week before';

  @override
  String get remThreeDays => '3 days before';

  @override
  String get remDayBefore => 'The day before';

  @override
  String get remTripDay => 'On the day';

  @override
  String get remWeekWhat => 'Open tasks';

  @override
  String get remThreeDaysWhat => 'Packing progress';

  @override
  String get remDayBeforeWhat => 'Weather and documents';

  @override
  String get remTripDayWhat => 'The day\'s schedule';

  @override
  String get remSkyClear => 'clear skies';

  @override
  String get remSkyPartly => 'partly cloudy';

  @override
  String get remSkyCloudy => 'cloudy';

  @override
  String get remSkyFog => 'fog';

  @override
  String get remSkyDrizzle => 'drizzle';

  @override
  String get remSkyLightRain => 'light rain';

  @override
  String get remSkyRain => 'rain';

  @override
  String get remSkySnow => 'snow';

  @override
  String get remSkyStorm => 'thunderstorms';

  @override
  String get remSkyMixed => 'changing weather';

  @override
  String get remOpenList => 'Open list';

  @override
  String get remOpenPacking => 'Packing';

  @override
  String get remOpenStays => 'Stays';

  @override
  String get remOpenDocuments => 'Documents';

  @override
  String get remOpenToday => 'Today\'s schedule';

  @override
  String remWeekTitle(String place) {
    return '$place in a week';
  }

  @override
  String remWeekTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tasks left on the list before the trip.',
      one: '1 task left on the list before the trip.',
      zero: 'Every task on the list is done. Well done!',
    );
    return '$_temp0';
  }

  @override
  String get remWeekNoStay =>
      'There\'s no place to stay yet. Time to book a hotel.';

  @override
  String get remWeekOther => 'Time to sort out what\'s left before the trip.';

  @override
  String get remPackTitle => '3 days to the flight, time to pack';

  @override
  String get remPackAll => 'Everything on your list is packed.';

  @override
  String remPackSome(int n, int total) {
    return 'You\'ve packed $n of $total items.';
  }

  @override
  String get remPackOther => 'Time to get the suitcase out.';

  @override
  String get remFlyTitle => 'Flying tomorrow!';

  @override
  String remFlyWeather(String place, int min, int max, String sky) {
    return '$place tomorrow: $min°–$max°, $sky.';
  }

  @override
  String get remFlyCheckDocs =>
      'Make sure the passports and boarding passes are at hand.';

  @override
  String remFlyDocs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n documents are saved under Documents, even without signal.',
      one: '1 document is saved under Documents, even without signal.',
      zero: 'Save the boarding passes and passports under Documents.',
    );
    return '$_temp0';
  }

  @override
  String get remDayTitle => 'Today\'s the day';

  @override
  String remDayFirst(String name, String time) {
    return '$name at $time.';
  }

  @override
  String remDayCheckIn(String name) {
    return 'Check-in at $name.';
  }

  @override
  String remDayCheckInFrom(String name, String time) {
    return 'Check-in at $name from $time.';
  }

  @override
  String remDayThen(String name, String time) {
    return 'Then: $name at $time.';
  }

  @override
  String get remDayOther =>
      'Have a good trip! Today\'s schedule is waiting in the app.';

  @override
  String distMeters(int n) {
    return '$n m';
  }

  @override
  String distKm(String n) {
    return '$n km';
  }

  @override
  String get timelineTitle => 'Timeline';

  @override
  String get timelineEmpty =>
      'Nothing on the schedule yet. Add and arrange things in the Schedule tab.';

  @override
  String get timelineFreeDay => 'Free day';

  @override
  String get timelineAnytime => 'Any time';

  @override
  String timelineItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get timelineDeletedPlace => 'Deleted place';

  @override
  String timelineWalk(int n, String distance) {
    return 'About $n min on foot · $distance';
  }

  @override
  String timelineTransit(int n, String distance) {
    return 'About $n min by transit · $distance';
  }

  @override
  String get timelineTight => ' · tight';

  @override
  String timelineFree(String time) {
    return 'Free time: $time';
  }

  @override
  String get docPickFile => 'Choose a file.';

  @override
  String get docNeedsName => 'Give the document a name.';

  @override
  String get docUploadFailed =>
      'Upload failed. Check your connection and try again.';

  @override
  String get docNew => 'New document';

  @override
  String get docChoose => 'Choose a file';

  @override
  String get docTypes => 'PDF or image, up to 20MB';

  @override
  String get docReplace => 'tap again to replace';

  @override
  String get docName => 'Document name, such as: Outbound flight';

  @override
  String get docType => 'Type';

  @override
  String get docWhichDay => 'Which day';

  @override
  String get docNoDate => 'No date';

  @override
  String get docOnPhone => 'Saved on the phone';

  @override
  String get docKeep => 'Keep on the phone';

  @override
  String get docOnPhoneHint => 'Opens without signal, on everyone\'s phone';

  @override
  String get docSensitive => 'Sensitive document';

  @override
  String get docSensitiveHint => 'Hidden until you tap \"Show\"';

  @override
  String get docUploading => 'Uploading…';

  @override
  String get docUpload => 'Upload';

  @override
  String get docsTitle => 'Documents';

  @override
  String get docsEmpty =>
      'Boarding passes, booking confirmations, insurance and passports in one place.\nYou can keep any document on the phone for use without signal.';

  @override
  String get docOpenPass => 'Open boarding pass';

  @override
  String get docOpenDoc => 'Open document';

  @override
  String docProtected(String title) {
    return '$title · protected';
  }

  @override
  String get docOpensAfter => 'Opens once you confirm';

  @override
  String get docOpenFailed => 'We couldn\'t open the document. Try again.';

  @override
  String get docChangeFailed =>
      'The change wasn\'t saved. Check your connection.';

  @override
  String get docDeleteFailed => 'Deleting failed. Check your connection.';

  @override
  String get docShowSensitive => 'Sensitive document · Show';

  @override
  String get open => 'Open';

  @override
  String get docKept => 'Opens without signal';

  @override
  String get docKeeping => 'Saving to everyone\'s phone…';

  @override
  String get docWillKeep => 'Will be saved on everyone\'s phone';

  @override
  String get docDeleteForever => 'Delete for good';

  @override
  String get docDelete => 'Delete document';

  @override
  String get settingsPrivacy => 'Privacy and account';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyHint => 'What is kept, and who gets it';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountHint => 'Your account, trips and documents';

  @override
  String get deleteAccountShared => 'Shared trips you organize';

  @override
  String deleteAccountPeople(int count) {
    return '$count travelers';
  }

  @override
  String get deleteAccountKeepTrip => 'Goes on without me';

  @override
  String get deleteAccountDropTrip => 'Delete for everyone';

  @override
  String get deleteAccountDropHint =>
      'The other travelers lose it too, for good';

  @override
  String deleteAccountHeir(String name) {
    return '$name will organize it';
  }

  @override
  String get deleteAccountChange => 'Change';

  @override
  String deleteAccountPickHeir(String trip) {
    return 'Who will organize $trip?';
  }

  @override
  String get deleteAccountGone => 'Deleted for good';

  @override
  String get deleteAccountGoneAccount => 'Your account';

  @override
  String deleteAccountGoneTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips that are only yours',
      one: '1 trip that is only yours',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountGoneDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents you uploaded',
      one: '1 document you uploaded',
    );
    return '$_temp0';
  }

  @override
  String get listComma => ', ';

  @override
  String get deleteAccountStays => 'Stay on shared trips, without your name';

  @override
  String get deleteAccountStaysBody => 'Places, plan, stays and expenses';

  @override
  String get deleteAccountContinue => 'Continue to delete';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody => 'This happens now and can\'t be undone.';

  @override
  String get deleteAccountForever => 'Delete for good';

  @override
  String get deleteAccountBusy => 'Deleting your account';

  @override
  String get deleteAccountDone => 'Your account was deleted.';

  @override
  String get deleteAccountDoneApple =>
      'Your account was deleted. To also remove the app from your Apple Account: iPhone Settings, your name, Sign in with Apple.';

  @override
  String get deleteAccountFailed =>
      'Your account wasn\'t fully deleted. Please try again.';

  @override
  String get deleteAccountOutdated =>
      'The travelers on one of your trips changed. Check your choices and try again.';

  @override
  String get travelerDeleted => 'Former traveler';

  @override
  String get inviteHeading => 'Invitations';

  @override
  String get inviteWaitingTitle => 'You have an invitation';

  @override
  String get inviteWaiting => 'A trip invitation is waiting';

  @override
  String get inviteOwnTrip => 'Or start your own trip';

  @override
  String get inviteLabel => 'Trip invitation';

  @override
  String inviteFrom(String name) {
    return 'Invitation from $name';
  }

  @override
  String inviteToTrip(String trip) {
    return 'Invitation to $trip';
  }

  @override
  String get inviteJoin => 'Join';

  @override
  String get inviteJoinTrip => 'Join the trip';

  @override
  String get inviteDecline => 'No, thanks';

  @override
  String get inviteReport => 'Report or block';

  @override
  String get inviteWhatOpens =>
      'Once you join, you can see and edit the plan, places, expenses and documents.';

  @override
  String get inviteWhatTheySee =>
      'The other travelers will see your name and email.';

  @override
  String get inviteBlockedThere => 'Someone you blocked is on this trip.';

  @override
  String inviteJoined(String trip) {
    return '$trip is now in your trips';
  }

  @override
  String get inviteDeclined => 'Invitation declined';

  @override
  String travelersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n travelers',
      one: '1 traveler',
    );
    return '$_temp0';
  }

  @override
  String get travelerInviteWaits => 'Waiting for an answer';

  @override
  String get travelerInviteDeclined => 'Declined';

  @override
  String travelersInvitedAgain(String name) {
    return '$name will be back once they accept the invitation';
  }

  @override
  String get travelersYouBlocked =>
      'You blocked this person. To invite them, unblock them in Settings first.';

  @override
  String reportName(String name) {
    return 'Report $name';
  }

  @override
  String get reportContent => 'Report this';

  @override
  String get reportTitle => 'What\'s wrong?';

  @override
  String get reportPrivate =>
      'Your report goes only to the Tripalm team. The other travelers won\'t see it.';

  @override
  String get reportSpam => 'Spam or a scam';

  @override
  String get reportHarassment => 'Harassment or threats';

  @override
  String get reportOffensive => 'Sexual or offensive content';

  @override
  String get reportImpersonation => 'Pretending to be someone else';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportDetails => 'More details (optional)';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportFailed =>
      'The report wasn\'t sent. Check your connection and try again.';

  @override
  String get reportSent => 'Thanks, your report was sent';

  @override
  String get reportSentBody =>
      'We\'ll look at it soon. Content that breaks the rules is removed, and people who break them can lose their account.';

  @override
  String get reportDone => 'Done';

  @override
  String get block => 'Block';

  @override
  String blockName(String name) {
    return 'Block $name';
  }

  @override
  String get blockNameHint => 'No new invitations between you';

  @override
  String blockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockInvites =>
      'No new invitations between you, in either direction.';

  @override
  String get blockSilent => 'They aren\'t told.';

  @override
  String get blockTrips => 'What about the trips you share?';

  @override
  String get blockTripMine => 'You organize it';

  @override
  String blockTripOf(String name) {
    return '$name organizes it';
  }

  @override
  String blockRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get blockKeep => 'Keep';

  @override
  String get blockLeave => 'Leave';

  @override
  String get blockStay => 'Stay';

  @override
  String blockDone(String name) {
    return '$name is blocked';
  }

  @override
  String get blockedPeople => 'People you blocked';

  @override
  String get blockedPeopleHint => 'And how to unblock them';

  @override
  String get blockedNone =>
      'You haven\'t blocked anyone. You can block someone from an invitation, or from their details in the travelers list.';

  @override
  String blockedSince(String date) {
    return 'Blocked since $date';
  }

  @override
  String get unblock => 'Unblock';

  @override
  String get terms => 'Terms of use';

  @override
  String get termsHint => 'The app\'s rules';

  @override
  String get termsTitle => 'A few rules\nbefore you set off';

  @override
  String get termsKnown => 'Invite only people you know.';

  @override
  String get termsRespect => 'No harassment, threats, hate or sexual content.';

  @override
  String get termsOwn => 'Add only what you have the right to share.';

  @override
  String get termsReport =>
      'You can report content and block people. Anyone who breaks the rules can lose their account.';

  @override
  String get termsAgree => 'Agree and continue';

  @override
  String termsAgreeNote(String button) {
    return 'By tapping \"$button\" you agree to the terms of use. Please read the privacy policy too.';
  }
}
