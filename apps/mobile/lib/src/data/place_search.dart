import '../../l10n/app_localizations.dart';
import 'models.dart';

const _plain = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'í': 'i', 'ï': 'i', 'î': 'i', //
  'ó': 'o', 'ô': 'o', 'ö': 'o', 'ő': 'o', 'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ű': 'u', 'ç': 'c', 'ñ': 'n', //
  '׳': "'", '’': "'", '‘': "'", '״': '"', '”': '"', '“': '"',
};

/// Lower case without accents, so "szechenyi" finds "Széchenyi" and ' finds ׳. Keeps the length,
/// so a match's position is the same in the original text.
String foldText(String s) => String.fromCharCodes([
  for (final c in s.codeUnits) _foldUnit(c),
]);

int _foldUnit(int c) {
  final lower = String.fromCharCode(c).toLowerCase();
  final plain = _plain[lower] ?? lower;
  return plain.length == 1 ? plain.codeUnitAt(0) : c;
}

/// Places whose name, address or category contains [query], the ones matching by name first.
List<Place> searchPlaces(Iterable<Place> places, String query, AppLocalizations l10n) {
  final q = foldText(query.trim());
  if (q.isEmpty) return const [];
  bool has(String? s) => s != null && foldText(s).contains(q);
  final byName = <Place>[], other = <Place>[];
  for (final p in places) {
    if (has(p.name)) {
      byName.add(p);
    } else if (has(p.address) || has(p.category.label(l10n))) {
      other.add(p);
    }
  }
  return [...byName, ...other];
}
