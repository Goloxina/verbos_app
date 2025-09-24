import 'dart:math';
import '../models/verb.dart';
import '../models/tense.dart';

final _rnd = Random();

List<List<Verb>> chunkVerbs(List<Verb> all, {int size = 15}) {
  final sorted = [...all]..sort((a, b) => a.infinitive.compareTo(b.infinitive));
  final List<List<Verb>> out = [];
  for (int i = 0; i < sorted.length; i += size) {
    out.add(sorted.sublist(i, min(i + size, sorted.length)));
  }
  return out;
}

/// Hash simple para "fotografiar" el conjunto de tiempos activos.
int tensesHash(Set<Tense> s) =>
    s.fold<int>(0, (acc, t) => acc ^ (1 << t.index));

T shufflePick<T>(List<T> list) => (list..shuffle(_rnd)).first;
