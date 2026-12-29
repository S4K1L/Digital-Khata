import 'entry.dart';

enum Doubt { tooBig, twice }

/// Something to ask once before writing: ten times the usual amount, or the same page again within a minute.
Doubt? doubt(Entry fresh, List<Entry> before) {
  final same = before.where((e) => !e.crossed && e.kind == fresh.kind).toList();
  for (final e in same) {
    if ((fresh.writtenAt - e.writtenAt).abs() < 60000 && e.total == fresh.total && e.paid == fresh.paid) return Doubt.twice;
  }
  if (same.length < 3) return null;
  final sums = [for (final e in same) e.total]..sort();
  final usual = sums[sums.length ~/ 2];
  return usual > 0 && fresh.total > usual * 10 ? Doubt.tooBig : null;
}
