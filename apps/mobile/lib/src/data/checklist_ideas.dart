import '../../l10n/app_localizations.dart';
import 'checklist.dart';
import 'destinations.dart';
import 'models.dart';

/// Plug types by country, for the adapter on the packing list. Israel's sockets take C plugs too.
final _plugs = <String, String>{
  for (final c in ['HU', 'AT', 'DE', 'FR', 'ES', 'IT', 'NL', 'BE', 'CZ', 'SK', 'PL', 'PT', 'GR', 'HR', 'SI', 'RO', 'BG', 'SE', 'NO', 'DK', 'FI', 'TR', 'RS', 'ME', 'AL', 'LT', 'LV', 'EE', 'IS', 'LU'])
    c: 'C/F',
  for (final c in ['GB', 'IE', 'CY', 'MT', 'AE', 'SG', 'HK']) c: 'G',
  for (final c in ['US', 'CA', 'MX', 'JP', 'TH']) c: 'A/B',
  'CH': 'C/J',
  'IL': '',
};

/// A starter list for the trip, from its destination and dates: what most trips need, with the
/// local currency, the plug type and the season filled in.
List<ChecklistDraft> checklistIdeas(AppLocalizations l10n, Trip trip) {
  const task = ChecklistKind.task;
  const pack = ChecklistKind.pack;
  final where = trip.stops.isNotEmpty ? joinNames(l10n, trip.stops) : trip.destination;
  final plugs = {for (final c in trip.countryCodes) _plugs[c]}.whereType<String>().where((p) => p.isNotEmpty).toList();
  final allHome = trip.countryCodes.isNotEmpty && trip.countryCodes.every((c) => c == 'IL');
  final month = trip.startDate.month;
  final southern = (trip.lat ?? 40) < -10;
  final winter = southern ? month >= 6 && month <= 8 : month >= 11 || month <= 3;
  final summer = southern ? month >= 12 || month <= 2 : month >= 6 && month <= 8;
  final baths = trip.countryCodes.contains('HU') || (where != null && RegExp('בודפשט|budapest', caseSensitive: false).hasMatch(where));

  return [
    if (!allHome) ...[
      ChecklistDraft(kind: task, section: ChecklistSection.documents, title: l10n.ideaPassportValid, dueDaysBefore: 60, perPerson: true),
      ChecklistDraft(kind: task, section: ChecklistSection.documents, title: l10n.ideaInsurance, dueDaysBefore: 7, perPerson: true),
    ],
    ChecklistDraft(kind: task, section: ChecklistSection.documents, title: l10n.ideaCheckIn, dueDaysBefore: 1),
    ChecklistDraft(kind: task, section: ChecklistSection.bookings, title: l10n.ideaFlights, dueDaysBefore: 60),
    ChecklistDraft(kind: task, section: ChecklistSection.bookings, title: l10n.ideaHotel, dueDaysBefore: 30, auto: 'stays'),
    ChecklistDraft(kind: task, section: ChecklistSection.bookings, title: l10n.ideaTransfer, dueDaysBefore: 7),
    if (trip.localCurrency != trip.homeCurrency)
      ChecklistDraft(kind: task, section: ChecklistSection.money, title: l10n.ideaCash(trip.localCurrency), dueDaysBefore: 5),
    ChecklistDraft(kind: task, section: ChecklistSection.money, title: l10n.ideaCard, dueDaysBefore: 14),
    if (!allHome) ChecklistDraft(kind: task, section: ChecklistSection.money, title: l10n.ideaEsim, dueDaysBefore: 2, perPerson: true),
    ChecklistDraft(kind: task, section: ChecklistSection.other, title: where == null ? l10n.ideaMaps : l10n.ideaMapsOf(where), dueDaysBefore: 2),
    ChecklistDraft(kind: task, section: ChecklistSection.home, title: l10n.ideaPlants, dueDaysBefore: 7),
    ChecklistDraft(kind: task, section: ChecklistSection.home, title: l10n.ideaFridge, dueDaysBefore: 0),

    if (!allHome) ChecklistDraft(kind: pack, section: ChecklistSection.essentials, title: l10n.ideaPassport, perPerson: true),
    ChecklistDraft(kind: pack, section: ChecklistSection.essentials, title: l10n.ideaWallet, perPerson: true),
    ChecklistDraft(kind: pack, section: ChecklistSection.essentials, title: l10n.ideaCharger, perPerson: true),
    if (plugs.isNotEmpty) ChecklistDraft(kind: pack, section: ChecklistSection.essentials, title: l10n.ideaAdapter(plugs.join(l10n.ideaPlugOr)), perPerson: true),
    ChecklistDraft(kind: pack, section: ChecklistSection.clothes, title: l10n.ideaShoes, perPerson: true),
    if (winter) ...[
      ChecklistDraft(kind: pack, section: ChecklistSection.clothes, title: l10n.ideaCoat, perPerson: true),
      ChecklistDraft(kind: pack, section: ChecklistSection.clothes, title: l10n.ideaGloves, perPerson: true),
    ],
    if (summer) ChecklistDraft(kind: pack, section: ChecklistSection.clothes, title: l10n.ideaSunHat, perPerson: true),
    if (baths) ChecklistDraft(kind: pack, section: ChecklistSection.clothes, title: l10n.ideaSwimsuit, perPerson: true),
    ChecklistDraft(kind: pack, section: ChecklistSection.health, title: l10n.ideaMedicine, perPerson: true),
    ChecklistDraft(kind: pack, section: ChecklistSection.health, title: l10n.ideaToiletries, perPerson: true),
    ChecklistDraft(kind: pack, section: ChecklistSection.gear, title: l10n.ideaHeadphones, perPerson: true),
    ChecklistDraft(kind: pack, section: ChecklistSection.gear, title: l10n.ideaLiquids, perPerson: true),
  ];
}
