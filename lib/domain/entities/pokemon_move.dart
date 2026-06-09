class PokemonMove {
  const PokemonMove({
    required this.name,
    required this.learnMethod,
    this.levelLearnedAt,
    this.type,
    this.power,
    this.accuracy,
    this.pp,
    this.damageClass,
  });

  final String name;
  final String learnMethod;
  final int? levelLearnedAt;
  final String? type;
  final int? power;
  final int? accuracy;
  final int? pp;
  final String? damageClass;
}
