import 'dart:math' as math;

typedef _Node = double? Function(Map<String, double?> variables);

/// Formule compilée, ex. `round({poids} / ({taille} / 100) ^ 2, 1)`.
///
/// Même langage que `app/Support/Forms/FormulaEvaluator.php` ; toute évolution
/// doit toucher les deux. Une variable absente rend le résultat vide, sauf dans
/// `sum` et `coalesce`. Une comparaison vaut 1 ou 0.
class Expression {
  Expression._(this._root, this.references);

  final _Node _root;

  /// Codes des questions utilisées par la formule.
  final Set<String> references;

  /// Lève une [FormatException] si la formule est invalide.
  factory Expression.parse(String source) {
    final parser = _Parser(_tokenize(source), source);
    final root = parser.parse();
    return Expression._(root, parser.references);
  }

  double? evaluate(Map<String, double?> variables) {
    final value = _root(variables);
    return value != null && value.isFinite ? value : null;
  }
}

enum _Kind { number, variable, name, symbol, end }

typedef _Token = ({_Kind kind, String text});

final _tokenPattern = RegExp(
  r'\s*(?:(\d+(?:\.\d+)?)|\{\s*([A-Za-z0-9_]+)\s*\}|([A-Za-z_]+)'
  r'|(<=|>=|==|!=|[-+*/^()<>,]))',
);

List<_Token> _tokenize(String source) {
  final tokens = <_Token>[];
  final text = source.trimRight();
  var position = 0;
  while (position < text.length) {
    final match = _tokenPattern.matchAsPrefix(text, position);
    if (match == null) throw FormatException('Formule invalide « $source »');
    position = match.end;
    tokens.add(switch (match) {
      _ when match[1] != null => (kind: _Kind.number, text: match[1]!),
      _ when match[2] != null => (kind: _Kind.variable, text: match[2]!),
      _ when match[3] != null => (
        kind: _Kind.name,
        text: match[3]!.toLowerCase(),
      ),
      _ => (kind: _Kind.symbol, text: match[4]!),
    });
  }
  return tokens..add((kind: _Kind.end, text: ''));
}

class _Parser {
  _Parser(this._tokens, this._source);

  final List<_Token> _tokens;
  final String _source;
  final references = <String>{};
  int _index = 0;

  Never _fail(String message) =>
      throw FormatException('$message dans la formule « $_source »');

  bool _accept(String symbol) {
    final token = _tokens[_index];
    if (token.kind != _Kind.symbol || token.text != symbol) return false;
    _index++;
    return true;
  }

  void _expect(String symbol) {
    if (!_accept(symbol)) _fail('« $symbol » attendu');
  }

  _Node parse() {
    final node = _comparison();
    final rest = _tokens[_index];
    if (rest.kind != _Kind.end) _fail('« ${rest.text} » inattendu');
    return node;
  }

  static _Node _binary(
    _Node a,
    _Node b,
    double? Function(double, double) apply,
  ) => (v) {
    final (x, y) = (a(v), b(v));
    return x == null || y == null ? null : apply(x, y);
  };

  _Node _comparison() {
    final left = _additive();
    final tests = <String, bool Function(double, double)>{
      '<=': (x, y) => x <= y,
      '>=': (x, y) => x >= y,
      '==': (x, y) => x == y,
      '!=': (x, y) => x != y,
      '<': (x, y) => x < y,
      '>': (x, y) => x > y,
    };
    for (final MapEntry(key: symbol, value: test) in tests.entries) {
      if (_accept(symbol)) {
        return _binary(left, _additive(), (x, y) => test(x, y) ? 1 : 0);
      }
    }
    return left;
  }

  _Node _additive() {
    var left = _multiplicative();
    while (true) {
      if (_accept('+')) {
        left = _binary(left, _multiplicative(), (x, y) => x + y);
      } else if (_accept('-')) {
        left = _binary(left, _multiplicative(), (x, y) => x - y);
      } else {
        return left;
      }
    }
  }

  _Node _multiplicative() {
    var left = _unary();
    while (true) {
      if (_accept('*')) {
        left = _binary(left, _unary(), (x, y) => x * y);
      } else if (_accept('/')) {
        left = _binary(left, _unary(), (x, y) => y == 0 ? null : x / y);
      } else {
        return left;
      }
    }
  }

  _Node _unary() {
    if (!_accept('-')) return _power();
    final operand = _unary();
    return (v) {
      final value = operand(v);
      return value == null ? null : -value;
    };
  }

  _Node _power() {
    final base = _primary();
    if (!_accept('^')) return base;
    return _binary(base, _unary(), (x, y) => math.pow(x, y).toDouble());
  }

  _Node _primary() {
    final token = _tokens[_index];
    if (_accept('(')) {
      final node = _comparison();
      _expect(')');
      return node;
    }
    switch (token.kind) {
      case _Kind.number:
        _index++;
        final value = double.parse(token.text);
        return (_) => value;
      case _Kind.variable:
        _index++;
        references.add(token.text);
        return (v) => v[token.text];
      case _Kind.name:
        _index++;
        return _call(token.text);
      case _Kind.symbol:
        _fail('« ${token.text} » inattendu');
      case _Kind.end:
        _fail('Fin inattendue');
    }
  }

  _Node _call(String name) {
    _expect('(');
    final args = <_Node>[];
    do {
      args.add(_comparison());
    } while (_accept(','));
    _expect(')');

    /// Fonction vide dès qu'un argument l'est.
    _Node strict(double? Function(List<double> values) apply) => (v) {
      final values = [for (final arg in args) ?arg(v)];
      return values.length < args.length ? null : apply(values);
    };

    switch (name) {
      case 'sum':
        return (v) {
          final present = [for (final arg in args) ?arg(v)];
          return present.isEmpty ? null : present.reduce((a, b) => a + b);
        };
      case 'coalesce':
        return (v) => args.map((arg) => arg(v)).nonNulls.firstOrNull;
      case 'if':
        if (args.length != 3) _fail('if() attend 3 arguments');
        return (v) {
          final condition = args[0](v);
          if (condition == null) return null;
          return condition != 0 ? args[1](v) : args[2](v);
        };
      case 'round':
        return strict((n) => _round(n[0], n.length > 1 ? n[1].toInt() : 0));
      case 'abs':
        return strict((n) => n[0].abs());
      case 'sqrt':
        return strict((n) => n[0] < 0 ? null : math.sqrt(n[0]));
      case 'min':
        return strict((n) => n.reduce(math.min));
      case 'max':
        return strict((n) => n.reduce(math.max));
    }
    _fail('Fonction inconnue « $name »');
  }

  /// Arrondi de PHP 8.4 : `round(1.005, 2)` donne 1.01, pas 1.0.
  static double _round(double value, int digits) {
    final factor = math.pow(10, digits).toDouble();
    final size = value.abs();
    final scaled = size * factor;
    if (!scaled.isFinite || scaled >= 1e15) return value;
    final floor = scaled.floorToDouble();
    final rounded = size >= (floor + 0.5) / factor ? floor + 1 : floor;
    return (rounded / factor) * value.sign;
  }
}
