import 'dart:math';
import '../data/demo_verbs.dart';
import '../models/verb.dart';
import '../utils/chunks.dart';
import '../models/direction.dart';

class CardsPack {
  CardsPack(this.items);
  final List<Verb> items;
}

class CardOptions {
  CardOptions({required this.options, required this.correctIndex});
  final List<String> options;
  final int correctIndex;
}

class CardsService {
  const CardsService({this.random});
  final Random? random;
  Random _rng() => random ?? Random();

  CardsPack buildPack({
    required List<Verb> pool,
    required int groupIndex,
    int size = 15,
  }) {
    if (pool.isEmpty) pool = demoVerbs;
    final groups = chunkVerbs(pool, size: size);
    final gi = groupIndex.clamp(0, (groups.isEmpty ? 1 : groups.length) - 1);
    final items = groups.isEmpty ? pool.take(size).toList() : groups[gi];
    return CardsPack(items);
  }

  CardOptions buildOptions({
    required Verb verb,
    required Direction direction,
    int optionCount = 6,
  }) {
    final rng = _rng();

    String toAnswer(Verb v) => switch (direction) {
      Direction.esToEn  => v.translation ?? v.infinitive,
      Direction.enToEs  => v.infinitive,
      _ => v.infinitive, // cubre esToDef, defToEs, etc. por ahora
    };


    final correct = toAnswer(verb);
    final opts = <String>{correct};
    final all = demoVerbs.map(toAnswer).toList();

    int guard = 0;
    while (opts.length < optionCount && guard++ < 800) {
      opts.add(all[rng.nextInt(all.length)]);
    }

    final list = opts.toList()..shuffle(rng);
    final correctIdx = list.indexOf(correct);
    return CardOptions(options: list, correctIndex: correctIdx);
  }
}
