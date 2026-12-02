class Watchlist {
  final String id;
  final String name;
  final List<String> symbols;

  Watchlist({required this.id, required this.name, required this.symbols});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'symbols': symbols};

  factory Watchlist.fromJson(Map<String, dynamic> j) => Watchlist(
    id: j['id'],
    name: j['name'],
    symbols: List<String>.from(j['symbols']),
  );

  Watchlist copyWith({String? name, List<String>? symbols}) => Watchlist(
    id: id,
    name: name ?? this.name,
    symbols: symbols ?? this.symbols,
  );
}
