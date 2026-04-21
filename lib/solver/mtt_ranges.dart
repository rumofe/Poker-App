// Rangos aproximados de MTT, compilados de charts públicos (Nash push-fold
// tipo HoldemResources, open ranges estándar estilo Upswing free). No son GTO
// exactos — son buenas referencias para estudio.

import 'range_parser.dart';

enum SpotContext { pushFold, openRaise, defendVsPush, defendVsOpen }

class RangeData {
  final String stackLabel;      // "10bb", "25bb", ...
  final int stackBB;
  final String position;        // posición del actor ("UTG", ..., "BB")
  final String? vsPosition;     // posición del rival (solo en defend)
  final SpotContext context;
  final String actionLabel;     // "Push", "Open raise", "Call (all-in)", "Defend"
  final String rawRange;        // rango principal (call / push / open)
  final String? raw3betRange;   // opcional — 3bet overlay en defend vs open

  late final Map<String, double> frequencies = parseRange(rawRange);
  late final Map<String, double> threeBetFrequencies =
      raw3betRange != null ? parseRange(raw3betRange!) : const <String, double>{};
  late final double pctPlayed = percentPlayed(frequencies) +
      (raw3betRange != null ? percentPlayed(threeBetFrequencies) : 0);

  RangeData({
    required this.stackLabel,
    required this.stackBB,
    required this.position,
    this.vsPosition,
    required this.context,
    required this.actionLabel,
    required this.rawRange,
    this.raw3betRange,
  });
}

const positions = ['UTG', 'MP', 'CO', 'BTN', 'SB', 'BB'];
const openerPositions = ['UTG', 'MP', 'CO', 'BTN', 'SB']; // para BB defend
const stackBuckets = [10, 15, 25, 40];

// ============================================================
// PUSH ranges (10bb, 15bb)
// ============================================================

final _push10 = <String, String>{
  'UTG': '33+, A8s+, AJo+, KTs+, KQo',
  'MP':  '22+, A5s+, A9o+, KTs+, KJo+, QJs',
  'CO':  '22+, A2s+, A7o+, K9s+, KTo+, Q9s+, QTo+, J9s+, JTo, T9s, 98s',
  'BTN': '22+, A2s+, A2o+, K2s+, K7o+, Q4s+, Q9o+, J6s+, J9o+, T7s+, T9o, 97s+, 87s, 76s, 65s, 54s',
  'SB':  '22+, A2s+, A2o+, K2s+, K2o+, Q3s+, Q6o+, J5s+, J8o+, T6s+, T8o+, 95s+, 98o, 85s+, 75s+, 64s+, 54s',
};

final _push15 = <String, String>{
  'UTG': '55+, A9s+, AQo+, KQs',
  'MP':  '33+, A7s+, AJo+, KJs+, KQo',
  'CO':  '22+, A2s+, ATo+, KTs+, KJo+, QTs+, QJo, JTs',
  'BTN': '22+, A2s+, A7o+, K8s+, KTo+, Q9s+, QJo, J9s+, JTo, T9s, 98s',
  'SB':  '22+, A2s+, A2o+, K5s+, K9o+, Q8s+, Q9o+, J8s+, JTo, T8s+, 98s, 87s',
};

// ============================================================
// OPEN RAISE (RFI) — 25bb, 40bb
// ============================================================

final _open25 = <String, String>{
  'UTG': '22+, ATs+, AQo+, KJs+, KQo, QJs',
  'MP':  '22+, A9s+, AJo+, KTs+, KJo+, QTs+, QJo, JTs',
  'CO':  '22+, A2s+, A9o+, K7s+, KTo+, Q9s+, QJo, J9s+, JTo, T8s+, 98s',
  'BTN': '22+, A2s+, A2o+, K2s+, K5o+, Q4s+, Q8o+, J7s+, J9o+, T7s+, T9o, 96s+, 87s, 76s, 65s',
  'SB':  '22+, A2s+, A7o+, K7s+, K9o+, Q9s+, QTo+, J9s+, JTo, T9s, 98s',
};

final _open40 = <String, String>{
  'UTG': '22+, ATs+, AJo+, KTs+, KQo, QJs, JTs',
  'MP':  '22+, A9s+, ATo+, KTs+, KJo+, QTs+, QJo, JTs, T9s',
  'CO':  '22+, A2s+, A9o+, K8s+, KTo+, Q9s+, QJo, J8s+, JTo, T8s+, 98s, 87s',
  'BTN': '22+, A2s+, A2o+, K2s+, K7o+, Q2s+, Q8o+, J4s+, J8o+, T5s+, T8o+, 94s+, 97o+, 84s+, 74s+, 64s+, 53s+, 43s',
  'SB':  '22+, A2s+, A2o+, K5s+, K9o+, Q7s+, Q9o+, J7s+, J9o+, T8s+, T9o, 97s+, 87s, 76s, 65s, 54s',
};

// ============================================================
// BB vs PUSH (call all-in) — 10bb, 15bb
// Rangos se ensanchan frente a pusher más loose (BTN/SB) y se estrechan
// frente a UTG/MP.
// ============================================================

final _bbVsPush10 = <String, String>{
  'UTG': '88+, ATs+, AJo+, KQs',
  'MP':  '77+, A9s+, ATo+, KJs+, KQo',
  'CO':  '44+, A7s+, A9o+, KTs+, KJo+, QJs',
  'BTN': '22+, A2s+, A5o+, K7s+, K9o+, Q9s+, QTo+, J9s+, JTo, T9s',
  'SB':  '22+, A2s+, A2o+, K4s+, K8o+, Q7s+, Q9o+, J7s+, J9o+, T7s+, T9o, 97s+, 87s, 76s',
};

final _bbVsPush15 = <String, String>{
  'UTG': 'TT+, AQs+, AKo',
  'MP':  '88+, AJs+, AQo+, KQs',
  'CO':  '66+, A9s+, AJo+, KTs+, KQo',
  'BTN': '33+, A5s+, A8o+, K9s+, KJo+, QTs+, QJo, JTs',
  'SB':  '22+, A2s+, A5o+, K7s+, K9o+, Q8s+, QTo+, J8s+, JTo, T8s+, 98s',
};

// ============================================================
// BB DEFEND vs open — 25bb, 40bb
// Mapa: opener -> (rawCall, raw3bet)
// ============================================================

final _bbDefend25 = <String, (String, String)>{
  'UTG': (
    // call
    '55-JJ, AQs, AJs, KQs, QJs, JTs, T9s',
    // 3bet
    'QQ+, AKs, AKo, A5s:0.5, A4s:0.5',
  ),
  'MP': (
    '22-TT, A9s-AJs, AJo, KJs, KQo, QTs-QJs, J9s-JTs, T9s, 98s',
    'JJ+, AQs+, AKo, A5s:0.5, A4s:0.5',
  ),
  'CO': (
    '22-99, A2s-A9s, A9o-AJo, K8s-KJs, KJo-KQo, Q8s-QTs, QJo, J8s-JTs, T8s-T9s, 97s-98s, 87s, 76s, 65s',
    'TT+, AJs+, AQo+, KQs, A5s, A4s, A3s:0.5',
  ),
  'BTN': (
    '22-88, A2s-A9s, A4o-AJo, K3s-KTs, K9o-KJo, Q5s-QTs, Q9o-QJo, J5s-J9s, J9o-JTo, T5s-T9s, T9o, 95s-98s, 85s-87s, 74s-76s, 64s-65s, 53s-54s',
    '99+, ATs+, AJo+, KQs, A5s, A4s, A3s:0.5, KTs, QTs:0.5',
  ),
  'SB': (
    '22-TT, A2s-A9s, A2o-ATo, K2s-KTs, K8o-KJo, Q4s-QTs, Q8o-QJo, J4s-J9s, J9o-JTo, T5s-T8s, T9o, 95s-98s, 85s-87s, 74s-76s, 64s-65s, 54s',
    'JJ+, ATs+, AJo+, KJs+, KQo, A5s, A4s, A3s, A2s:0.5',
  ),
};

final _bbDefend40 = <String, (String, String)>{
  'UTG': (
    '44-JJ, ATs-AJs, AJo-AQo, KJs+, KQo, QJs, JTs, T9s, 98s',
    'QQ+, AKs, AKo, A5s:0.5, A4s:0.5',
  ),
  'MP': (
    '22-TT, A7s-AJs, ATo-AJo, K9s-KJs, KQo, Q9s-QJs, QJo, J8s-JTs, T8s-T9s, 97s-98s, 87s, 76s',
    'JJ+, AQs+, AKo, A5s:0.5, A4s:0.5',
  ),
  'CO': (
    '22-TT, A2s-A9s, A7o-AJo, K7s-KJs, KTo-KQo, Q7s-QTs, QTo-QJo, J7s-JTs, JTo, T7s-T9s, 97s-98s, 86s-87s, 75s-76s, 65s, 54s',
    'JJ+, AJs+, AQo+, KQs, A5s, A4s, A3s:0.5',
  ),
  'BTN': (
    '22-99, A2s-ATs, A4o-AJo, K3s-KTs, K8o-KJo, Q4s-QTs, Q9o-QJo, J5s-J9s, J9o-JTo, T5s-T9s, T9o, 95s-98s, 84s-87s, 74s-76s, 63s-65s, 53s-54s, 43s',
    'TT+, ATs+, AJo+, KJs+, KQo, A5s, A4s, A3s:0.5, A2s:0.5, QTs:0.5',
  ),
  'SB': (
    '22-JJ, A2s-A9s, A2o-ATo, K2s-KTs, K7o-KJo, Q3s-QTs, Q7o-QJo, J3s-J9s, J8o-JTo, T4s-T8s, T8o-T9o, 94s-98s, 85s-87s, 74s-76s, 64s-65s, 54s, 43s',
    'JJ+, ATs+, AJo+, KTs+, KQo, A5s, A4s, A3s, A2s:0.5, QTs:0.5',
  ),
};

// ============================================================
// Ensamblaje
// ============================================================

final List<RangeData> allRanges = () {
  final out = <RangeData>[];

  _push10.forEach((pos, rng) => out.add(RangeData(
        stackLabel: '10bb', stackBB: 10, position: pos,
        context: SpotContext.pushFold, actionLabel: 'Push', rawRange: rng,
      )));
  _push15.forEach((pos, rng) => out.add(RangeData(
        stackLabel: '15bb', stackBB: 15, position: pos,
        context: SpotContext.pushFold, actionLabel: 'Push', rawRange: rng,
      )));
  _open25.forEach((pos, rng) => out.add(RangeData(
        stackLabel: '25bb', stackBB: 25, position: pos,
        context: SpotContext.openRaise, actionLabel: 'Open raise', rawRange: rng,
      )));
  _open40.forEach((pos, rng) => out.add(RangeData(
        stackLabel: '40bb', stackBB: 40, position: pos,
        context: SpotContext.openRaise, actionLabel: 'Open raise', rawRange: rng,
      )));

  // BB vs push
  _bbVsPush10.forEach((opener, rng) => out.add(RangeData(
        stackLabel: '10bb', stackBB: 10, position: 'BB', vsPosition: opener,
        context: SpotContext.defendVsPush, actionLabel: 'Call all-in',
        rawRange: rng,
      )));
  _bbVsPush15.forEach((opener, rng) => out.add(RangeData(
        stackLabel: '15bb', stackBB: 15, position: 'BB', vsPosition: opener,
        context: SpotContext.defendVsPush, actionLabel: 'Call all-in',
        rawRange: rng,
      )));

  // BB defend vs open
  _bbDefend25.forEach((opener, rangeTuple) => out.add(RangeData(
        stackLabel: '25bb', stackBB: 25, position: 'BB', vsPosition: opener,
        context: SpotContext.defendVsOpen, actionLabel: 'Defend',
        rawRange: rangeTuple.$1, raw3betRange: rangeTuple.$2,
      )));
  _bbDefend40.forEach((opener, rangeTuple) => out.add(RangeData(
        stackLabel: '40bb', stackBB: 40, position: 'BB', vsPosition: opener,
        context: SpotContext.defendVsOpen, actionLabel: 'Defend',
        rawRange: rangeTuple.$1, raw3betRange: rangeTuple.$2,
      )));

  return out;
}();

RangeData? findRange({
  required int stackBB,
  required String position,
  String? vsPosition,
}) {
  try {
    return allRanges.firstWhere((r) =>
        r.stackBB == stackBB &&
        r.position == position &&
        r.vsPosition == vsPosition);
  } catch (_) {
    return null;
  }
}
