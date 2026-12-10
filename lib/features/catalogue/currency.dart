import '../../core/api/json_read.dart';

/// One entry of the nested `currencies` object, keyed by its ISO code.
class Currency {
  const Currency({required this.code, required this.name, this.symbol});

  factory Currency.fromJson(String code, Map<String, dynamic> json) => Currency(
    code: code,
    name: json.read<String>('name'),
    symbol: json.readOrNull<String>('symbol'),
  );

  final String code;
  final String name;
  final String? symbol;

  Map<String, dynamic> toJson() => {
    'name': name,
    if (symbol != null) 'symbol': symbol,
  };

  String get label => symbol == null ? '$name ($code)' : '$name ($symbol)';
}
