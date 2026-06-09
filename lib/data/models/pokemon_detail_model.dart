import 'package:bodytech/data/models/pokemon_list_item_model.dart';
import 'package:bodytech/domain/entities/pokemon_detail.dart';
import 'package:bodytech/domain/entities/pokemon_move.dart';

class PokemonStatModel extends PokemonStat {
  const PokemonStatModel({
    required super.name,
    required super.baseStat,
  });

  factory PokemonStatModel.fromApiJson(Map<String, dynamic> json) {
    return PokemonStatModel(
      name: json['stat']['name'] as String,
      baseStat: json['base_stat'] as int,
    );
  }

  factory PokemonStatModel.fromCacheJson(Map<String, dynamic> json) {
    return PokemonStatModel(
      name: json['name'] as String,
      baseStat: json['baseStat'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'baseStat': baseStat,
      };
}

class PokemonMoveModel extends PokemonMove {
  const PokemonMoveModel({
    required super.name,
    required super.learnMethod,
    super.levelLearnedAt,
    super.type,
    super.power,
    super.accuracy,
    super.pp,
    super.damageClass,
    this.moveApiUrl,
  });

  final String? moveApiUrl;

  factory PokemonMoveModel.fromApiJson(Map<String, dynamic> json) {
    final move = json['move'] as Map<String, dynamic>;
    final name = move['name'] as String;
    final url = move['url'] as String;
    final details = json['version_group_details'] as List<dynamic>;

    var learnMethod = 'unknown';
    int? levelLearnedAt;

    for (final detail in details) {
      final entry = detail as Map<String, dynamic>;
      final method =
          (entry['move_learn_method'] as Map<String, dynamic>)['name'] as String;
      final level = entry['level_learned_at'] as int;

      if (method == 'level-up') {
        if (levelLearnedAt == null || level < levelLearnedAt) {
          levelLearnedAt = level;
          learnMethod = method;
        }
      } else if (learnMethod == 'unknown') {
        learnMethod = method;
        levelLearnedAt = level > 0 ? level : null;
      }
    }

    return PokemonMoveModel(
      name: name,
      learnMethod: learnMethod,
      levelLearnedAt: levelLearnedAt,
      moveApiUrl: url,
    );
  }

  factory PokemonMoveModel.fromMoveApiJson(
    Map<String, dynamic> json, {
    required PokemonMoveModel base,
  }) {
    return PokemonMoveModel(
      name: base.name,
      learnMethod: base.learnMethod,
      levelLearnedAt: base.levelLearnedAt,
      moveApiUrl: base.moveApiUrl,
      type: (json['type'] as Map<String, dynamic>)['name'] as String,
      power: json['power'] as int?,
      accuracy: json['accuracy'] as int?,
      pp: json['pp'] as int?,
      damageClass:
          (json['damage_class'] as Map<String, dynamic>)['name'] as String,
    );
  }

  factory PokemonMoveModel.fromCacheJson(Map<String, dynamic> json) {
    return PokemonMoveModel(
      name: json['name'] as String,
      learnMethod: json['learnMethod'] as String,
      levelLearnedAt: json['levelLearnedAt'] as int?,
      type: json['type'] as String?,
      power: json['power'] as int?,
      accuracy: json['accuracy'] as int?,
      pp: json['pp'] as int?,
      damageClass: json['damageClass'] as String?,
      moveApiUrl: json['moveApiUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'learnMethod': learnMethod,
        'levelLearnedAt': levelLearnedAt,
        'type': type,
        'power': power,
        'accuracy': accuracy,
        'pp': pp,
        'damageClass': damageClass,
        'moveApiUrl': moveApiUrl,
      };

  PokemonMoveModel copyWithDetails({
    String? type,
    int? power,
    int? accuracy,
    int? pp,
    String? damageClass,
  }) {
    return PokemonMoveModel(
      name: name,
      learnMethod: learnMethod,
      levelLearnedAt: levelLearnedAt,
      moveApiUrl: moveApiUrl,
      type: type ?? this.type,
      power: power ?? this.power,
      accuracy: accuracy ?? this.accuracy,
      pp: pp ?? this.pp,
      damageClass: damageClass ?? this.damageClass,
    );
  }
}

class PokemonDetailModel extends PokemonDetail {
  const PokemonDetailModel({
    required super.id,
    required super.name,
    required super.imageUrl,
    required super.height,
    required super.weight,
    required super.types,
    required super.stats,
    super.moves = const [],
  });

  factory PokemonDetailModel.fromApiJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final sprites = json['sprites'] as Map<String, dynamic>;
    final imageUrl = sprites['other']?['official-artwork']?['front_default'] ??
        sprites['front_default'] ??
        '';

    final movesRaw = json['moves'] as List<dynamic>? ?? [];
    final movesByName = <String, PokemonMoveModel>{};

    for (final entry in movesRaw) {
      final move = PokemonMoveModel.fromApiJson(
        Map<String, dynamic>.from(entry as Map),
      );
      if (move.learnMethod != 'level-up') continue;

      final existing = movesByName[move.name];
      if (existing == null) {
        movesByName[move.name] = move;
        continue;
      }

      if (move.learnMethod == 'level-up' && existing.learnMethod == 'level-up') {
        final newLevel = move.levelLearnedAt ?? 999;
        final oldLevel = existing.levelLearnedAt ?? 999;
        if (newLevel < oldLevel) {
          movesByName[move.name] = move;
        }
      }
    }

    final moves = movesByName.values.toList()
      ..sort((a, b) {
        final methodOrder = _learnMethodOrder(a.learnMethod)
            .compareTo(_learnMethodOrder(b.learnMethod));
        if (methodOrder != 0) return methodOrder;

        final levelA = a.levelLearnedAt ?? 0;
        final levelB = b.levelLearnedAt ?? 0;
        if (levelA != levelB) return levelA.compareTo(levelB);

        return a.name.compareTo(b.name);
      });

    return PokemonDetailModel(
      id: id,
      name: json['name'] as String,
      imageUrl: imageUrl as String,
      height: json['height'] as int,
      weight: json['weight'] as int,
      types: (json['types'] as List)
          .map((t) => t['type']['name'] as String)
          .toList(),
      stats: (json['stats'] as List)
          .map(
            (s) => PokemonStatModel.fromApiJson(s as Map<String, dynamic>),
          )
          .toList(),
      moves: moves,
    );
  }

  factory PokemonDetailModel.fromCacheJson(Map<String, dynamic> json) {
    return PokemonDetailModel(
      id: json['id'] as int,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
      height: json['height'] as int,
      weight: json['weight'] as int,
      types: (json['types'] as List).map((t) => t as String).toList(),
      stats: (json['stats'] as List)
          .map(
            (s) => PokemonStatModel.fromCacheJson(
              Map<String, dynamic>.from(s as Map),
            ),
          )
          .toList(),
      moves: (json['moves'] as List?)
              ?.map(
                (m) => PokemonMoveModel.fromCacheJson(
                  Map<String, dynamic>.from(m as Map),
                ),
              )
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imageUrl': imageUrl,
        'height': height,
        'weight': weight,
        'types': types,
        'stats': stats
            .map((s) => {'name': s.name, 'baseStat': s.baseStat})
            .toList(),
        'moves': moves.map((m) => (m as PokemonMoveModel).toJson()).toList(),
      };

  PokemonDetailModel copyWithMoves(List<PokemonMoveModel> moves) {
    return PokemonDetailModel(
      id: id,
      name: name,
      imageUrl: imageUrl,
      height: height,
      weight: weight,
      types: types,
      stats: stats.cast<PokemonStatModel>(),
      moves: moves,
    );
  }

  PokemonListItemModel toListItemModel() {
    return PokemonListItemModel(
      id: id,
      name: name,
      imageUrl: imageUrl,
      types: types,
    );
  }

  static int _learnMethodOrder(String method) {
    switch (method) {
      case 'level-up':
        return 0;
      case 'machine':
        return 1;
      case 'egg':
        return 2;
      case 'tutor':
        return 3;
      default:
        return 4;
    }
  }
}
