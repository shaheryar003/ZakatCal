class Currency {
  final String code;
  final String name;
  final String symbol;
  final String country;
  final String flag;

  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.country,
    required this.flag,
  });

  @override
  String toString() => '$flag $code - $name';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Currency && code == other.code;

  @override
  int get hashCode => code.hashCode;
}
