import '../../core/api/json_read.dart';

/// One item of the nested `currencies` list.
class Currency {
  const Currency({required this.code, required this.name, this.symbol});

  factory Currency.fromJson(Map<String, dynamic> json) {
    final code = json.read<String>('code');
    return Currency(
      code: code,
      name: json.readOrNull<String>('name') ?? code,
      symbol: json.readOrNull<String>('symbol'),
    );
  }

  final String code;
  final String name;
  final String? symbol;

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'symbol': ?symbol,
  };

  String get label => symbol == null ? '$name ($code)' : '$name ($symbol)';
}
