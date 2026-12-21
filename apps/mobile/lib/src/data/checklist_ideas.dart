import 'checklist.dart';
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
List<ChecklistDraft> checklistIdeas(Trip trip) {
  const task = ChecklistKind.task;
  const pack = ChecklistKind.pack;
  final where = trip.stops.isNotEmpty ? trip.stops.join(' ו') : trip.destination;
  final plugs = {for (final c in trip.countryCodes) _plugs[c]}.whereType<String>().where((p) => p.isNotEmpty).toList();
  final allHome = trip.countryCodes.isNotEmpty && trip.countryCodes.every((c) => c == 'IL');
  final month = trip.startDate.month;
  final southern = (trip.lat ?? 40) < -10;
  final winter = southern ? month >= 6 && month <= 8 : month >= 11 || month <= 3;
  final summer = southern ? month >= 12 || month <= 2 : month >= 6 && month <= 8;
  final baths = trip.countryCodes.contains('HU') || (where?.contains('בודפשט') ?? false);

  return [
    if (!allHome) ...[
      const ChecklistDraft(kind: task, section: ChecklistSection.documents, title: 'דרכון בתוקף לחצי שנה לפחות', dueDaysBefore: 60, perPerson: true),
      const ChecklistDraft(kind: task, section: ChecklistSection.documents, title: 'ביטוח נסיעות', dueDaysBefore: 7, perPerson: true),
    ],
    const ChecklistDraft(kind: task, section: ChecklistSection.documents, title: 'צ׳ק-אין לטיסה', dueDaysBefore: 1),
    const ChecklistDraft(kind: task, section: ChecklistSection.bookings, title: 'טיסות הלוך וחזור', dueDaysBefore: 60),
    const ChecklistDraft(kind: task, section: ChecklistSection.bookings, title: 'מלון לכל הלילות', dueDaysBefore: 30, auto: 'stays'),
    const ChecklistDraft(kind: task, section: ChecklistSection.bookings, title: 'הסעה משדה התעופה', dueDaysBefore: 7),
    if (trip.localCurrency != trip.homeCurrency)
      ChecklistDraft(kind: task, section: ChecklistSection.money, title: 'להזמין מזומן (${trip.localCurrency})', dueDaysBefore: 5),
    const ChecklistDraft(kind: task, section: ChecklistSection.money, title: 'לבדוק שהאשראי עובד בחו״ל', dueDaysBefore: 14),
    if (!allHome) const ChecklistDraft(kind: task, section: ChecklistSection.money, title: 'eSIM או חבילת גלישה', dueDaysBefore: 2, perPerson: true),
    ChecklistDraft(kind: task, section: ChecklistSection.other, title: where == null ? 'להוריד מפות אופליין' : 'להוריד מפות אופליין של $where', dueDaysBefore: 2),
    const ChecklistDraft(kind: task, section: ChecklistSection.home, title: 'מישהו שישקה את העציצים', dueDaysBefore: 7),
    const ChecklistDraft(kind: task, section: ChecklistSection.home, title: 'לרוקן את המקרר ולכבות את הדוד', dueDaysBefore: 0),

    if (!allHome) const ChecklistDraft(kind: pack, section: ChecklistSection.essentials, title: 'דרכון', perPerson: true),
    const ChecklistDraft(kind: pack, section: ChecklistSection.essentials, title: 'ארנק וכרטיס אשראי', perPerson: true),
    const ChecklistDraft(kind: pack, section: ChecklistSection.essentials, title: 'מטען וסוללה ניידת', perPerson: true),
    if (plugs.isNotEmpty) ChecklistDraft(kind: pack, section: ChecklistSection.essentials, title: 'מתאם חשמל לשקע ${plugs.join(' או ')}', perPerson: true),
    const ChecklistDraft(kind: pack, section: ChecklistSection.clothes, title: 'נעלי הליכה נוחות', perPerson: true),
    if (winter) ...[
      const ChecklistDraft(kind: pack, section: ChecklistSection.clothes, title: 'מעיל חם', perPerson: true),
      const ChecklistDraft(kind: pack, section: ChecklistSection.clothes, title: 'כפפות וכובע', perPerson: true),
    ],
    if (summer) const ChecklistDraft(kind: pack, section: ChecklistSection.clothes, title: 'כובע ומשקפי שמש', perPerson: true),
    if (baths) const ChecklistDraft(kind: pack, section: ChecklistSection.clothes, title: 'בגד ים וכפכפים למרחצאות', perPerson: true),
    const ChecklistDraft(kind: pack, section: ChecklistSection.health, title: 'תרופות קבועות', perPerson: true),
    const ChecklistDraft(kind: pack, section: ChecklistSection.health, title: 'תיק רחצה', perPerson: true),
    const ChecklistDraft(kind: pack, section: ChecklistSection.gear, title: 'אוזניות', perPerson: true),
    const ChecklistDraft(kind: pack, section: ChecklistSection.gear, title: 'שקית שקופה לנוזלים לטיסה', perPerson: true),
  ];
}
