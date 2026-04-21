// Parser de notación de rangos de póker.
//   "22+"        → todas las parejas desde 22
//   "A2s+"       → A2s..AKs
//   "KTo+"       → KTo..AKo (keeps hi card 'X' fixed when X!=A? No: KTo+ means KTo,KJo,KQo)
//   "KTs-K7s"    → K7s..KTs
//   "77-22"      → 22..77
//   "AKs"        → single hand
//   "AKs:0.5"    → con frecuencia 0.5 (mix)

const List<String> kRanks = [
  'A', 'K', 'Q', 'J', 'T', '9', '8', '7', '6', '5', '4', '3', '2'
];

int rankIdx(String r) => kRanks.indexOf(r);

/// Devuelve el identificador canónico de la mano en la celda (row, col) de la
/// matriz 13×13 (ambos índices 0..12, row=0/col=0 = A).
///
/// Convención estándar:
///   - diagonal: pares
///   - row < col: suited
///   - row > col: offsuit
String handAtCell(int row, int col) {
  if (row == col) return '${kRanks[row]}${kRanks[col]}';
  if (row < col) return '${kRanks[row]}${kRanks[col]}s';
  return '${kRanks[col]}${kRanks[row]}o';
}

/// Parsea una cadena de rango al mapa {hand: frecuencia}.
Map<String, double> parseRange(String input) {
  final out = <String, double>{};
  for (final raw in input.split(',')) {
    final token = raw.trim();
    if (token.isEmpty) continue;
    var body = token;
    double freq = 1.0;
    if (body.contains(':')) {
      final parts = body.split(':');
      body = parts[0].trim();
      freq = double.tryParse(parts[1].trim()) ?? 1.0;
    }
    _expand(body, freq, out);
  }
  return out;
}

void _expand(String t, double freq, Map<String, double> out) {
  if (t.endsWith('+')) {
    _expandPlus(t.substring(0, t.length - 1), freq, out);
  } else if (t.contains('-')) {
    final parts = t.split('-');
    _expandDash(parts[0], parts[1], freq, out);
  } else {
    out[t] = freq;
  }
}

void _expandPlus(String base, double freq, Map<String, double> out) {
  if (base.length == 2) {
    // Pareja "22+"
    final r = rankIdx(base[0]);
    for (int i = 0; i <= r; i++) {
      out['${kRanks[i]}${kRanks[i]}'] = freq;
    }
  } else if (base.length == 3) {
    // "A2s+" o "ATo+"
    final hi = rankIdx(base[0]);
    final lo = rankIdx(base[1]);
    final suit = base[2];
    for (int i = lo; i > hi; i--) {
      out['${base[0]}${kRanks[i]}$suit'] = freq;
    }
  }
}

void _expandDash(String a, String b, double freq, Map<String, double> out) {
  if (a.length == 2 && b.length == 2) {
    // pares "55-22"
    final i1 = rankIdx(a[0]);
    final i2 = rankIdx(b[0]);
    final lo = i1 < i2 ? i1 : i2;
    final hi = i1 > i2 ? i1 : i2;
    for (int i = lo; i <= hi; i++) {
      out['${kRanks[i]}${kRanks[i]}'] = freq;
    }
  } else if (a.length == 3 && b.length == 3) {
    final hi = a[0];
    final suit = a[2];
    final lo1 = rankIdx(a[1]);
    final lo2 = rankIdx(b[1]);
    final start = lo1 < lo2 ? lo1 : lo2;
    final end = lo1 > lo2 ? lo1 : lo2;
    for (int i = start; i <= end; i++) {
      out['$hi${kRanks[i]}$suit'] = freq;
    }
  }
}

/// Combos para ponderar el porcentaje real de manos jugadas.
/// Par = 6 combos, suited = 4, offsuit = 12. Total 1326.
int combosOf(String hand) {
  if (hand.length == 2) return 6;
  if (hand.endsWith('s')) return 4;
  return 12;
}

/// Calcula % de manos del rango sobre 1326 combos totales.
double percentPlayed(Map<String, double> range) {
  double combos = 0;
  for (final entry in range.entries) {
    combos += combosOf(entry.key) * entry.value;
  }
  return combos / 1326.0 * 100;
}
