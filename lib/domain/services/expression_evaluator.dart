import 'dart:math' as math;

import 'value_ops.dart';

/// Contexte d'évaluation d'une formule.
class ExpressionContext {
  const ExpressionContext({required this.values, required this.today});

  final Map<String, Object?> values;

  /// Date de référence (`YYYY-MM-DD`) : celle de la collecte, pour qu'un âge ne
  /// change pas quand on rouvre une fiche plus tard.
  final String today;
}

typedef _Node = Object? Function(ExpressionContext context);

/// Formule compilée, ex. `round({poids} / pow({taille} / 100, 2), 1)`.
///
/// Une donnée manquante rend le résultat vide plutôt que faux : `{pb} < 115`
/// vaut « inconnu » si `pb` n'est pas renseigné, et `if()` sur une condition
/// inconnue est vide. `sum`, `avg`, `min` et `max` ignorent les valeurs
/// absentes ; `coalesce({x}, 0)` fournit une valeur par défaut.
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

  Object? evaluate(ExpressionContext context) {
    final value = _root(context);
    return value is num && !value.isFinite ? null : value;
  }
}

enum _Kind { number, string, reference, identifier, symbol, end }

class _Token {
  const _Token(this.kind, this.text);
  final _Kind kind;
  final String text;
}

final _tokenPattern = RegExp(
  r'''\s*(?:(\d+(?:\.\d+)?)|"([^"]*)"|'([^']*)'|\$?\{([^}]+)\}|([\p{L}_][\p{L}\p{N}_]*)|(==|!=|<>|<=|>=|&&|\|\||[-+*/%^(),<>=!]))''',
  unicode: true,
);

List<_Token> _tokenize(String source) {
  final tokens = <_Token>[];
  final text = source.trimRight();
  var position = 0;
  while (position < text.length) {
    final match = _tokenPattern.matchAsPrefix(text, position);
    if (match == null) {
      throw FormatException('Formule invalide « $source »');
    }
    position = match.end;
    tokens.add(switch (match) {
      _ when match[1] != null => _Token(_Kind.number, match[1]!),
      _ when match[2] != null => _Token(_Kind.string, match[2]!),
      _ when match[3] != null => _Token(_Kind.string, match[3]!),
      _ when match[4] != null => _Token(_Kind.reference, match[4]!.trim()),
      _ when match[5] != null => _Token(_Kind.identifier, match[5]!),
      _ => _Token(_Kind.symbol, match[6]!),
    });
  }
  return tokens..add(const _Token(_Kind.end, ''));
}

class _Parser {
  _Parser(this._tokens, this._source);

  final List<_Token> _tokens;
  final String _source;
  final references = <String>{};
  int _index = 0;

  _Token get _current => _tokens[_index];

  Never _fail(String message) =>
      throw FormatException('$message dans la formule « $_source »');

  bool _accept(Set<String> texts) {
    final token = _current;
    final matches =
        (token.kind == _Kind.symbol && texts.contains(token.text)) ||
        (token.kind == _Kind.identifier &&
            texts.contains(token.text.toLowerCase()));
    if (matches) _index++;
    return matches;
  }

  void _expect(String symbol) {
    if (!_accept({symbol})) _fail('« $symbol » attendu');
  }

  _Node parse() {
    final node = _or();
    if (_current.kind != _Kind.end) _fail('« ${_current.text} » inattendu');
    return node;
  }

  _Node _or() {
    var left = _and();
    while (_accept({'or', '||'})) {
      final (a, b) = (left, _and());
      left = (c) {
        final x = toBool(a(c));
        if (x == true) return true;
        final y = toBool(b(c));
        if (y == true) return true;
        return x == null || y == null ? null : false;
      };
    }
    return left;
  }

  _Node _and() {
    var left = _not();
    while (_accept({'and', '&&'})) {
      final (a, b) = (left, _not());
      left = (c) {
        final x = toBool(a(c));
        if (x == false) return false;
        final y = toBool(b(c));
        if (y == false) return false;
        return x == null || y == null ? null : true;
      };
    }
    return left;
  }

  _Node _not() {
    if (!_accept({'not', '!'})) return _comparison();
    final operand = _not();
    return (c) {
      final value = toBool(operand(c));
      return value == null ? null : !value;
    };
  }

  _Node _comparison() {
    final a = _additive();
    final operator = _current.text;
    if (!_accept({'=', '==', '!=', '<>', '<', '<=', '>', '>='})) return a;
    final b = _additive();
    return (c) {
      final (x, y) = (a(c), b(c));
      if (!isAnswered(x) || !isAnswered(y)) return null;
      switch (operator) {
        case '=' || '==':
          return looseEquals(x, y);
        case '!=' || '<>':
          return !looseEquals(x, y);
      }
      final order = looseCompare(x, y);
      if (order == null) return null;
      return switch (operator) {
        '<' => order < 0,
        '<=' => order <= 0,
        '>' => order > 0,
        _ => order >= 0,
      };
    };
  }

  _Node _additive() {
    var left = _multiplicative();
    while (true) {
      if (_accept({'+'})) {
        left = _arithmetic(left, _multiplicative(), (x, y) => x + y);
      } else if (_accept({'-'})) {
        left = _arithmetic(left, _multiplicative(), (x, y) => x - y);
      } else {
        return left;
      }
    }
  }

  _Node _multiplicative() {
    var left = _unary();
    while (true) {
      if (_accept({'*'})) {
        left = _arithmetic(left, _unary(), (x, y) => x * y);
      } else if (_accept({'/'})) {
        left = _arithmetic(left, _unary(), (x, y) => y == 0 ? null : x / y);
      } else if (_accept({'%'})) {
        left = _arithmetic(left, _unary(), (x, y) => y == 0 ? null : x % y);
      } else {
        return left;
      }
    }
  }

  _Node _unary() {
    if (_accept({'-'})) {
      final operand = _unary();
      return (c) {
        final value = toNum(operand(c));
        return value == null ? null : -value;
      };
    }
    return _power();
  }

  _Node _power() {
    final base = _primary();
    if (!_accept({'^'})) return base;
    return _arithmetic(base, _unary(), math.pow);
  }

  static _Node _arithmetic(_Node a, _Node b, num? Function(num, num) apply) =>
      (c) {
        final (x, y) = (toNum(a(c)), toNum(b(c)));
        return x == null || y == null ? null : apply(x, y);
      };

  _Node _primary() {
    final token = _current;
    switch (token.kind) {
      case _Kind.number:
        _index++;
        final value = num.parse(token.text);
        return (_) => value;
      case _Kind.string:
        _index++;
        return (_) => token.text;
      case _Kind.reference:
        _index++;
        return _reference(token.text);
      case _Kind.identifier:
        _index++;
        if (_accept({'('})) return _call(token.text.toLowerCase());
        return switch (token.text.toLowerCase()) {
          'true' => (_) => true,
          'false' => (_) => false,
          _ => _reference(token.text),
        };
      case _Kind.symbol when token.text == '(':
        _index++;
        final node = _or();
        _expect(')');
        return node;
      case _Kind.symbol || _Kind.end:
        _fail(
          token.kind == _Kind.end
              ? 'Fin inattendue'
              : '« ${token.text} » inattendu',
        );
    }
  }

  _Node _reference(String code) {
    references.add(code);
    return (c) => c.values[code];
  }

  _Node _call(String name) {
    final args = <_Node>[];
    if (!_accept({')'})) {
      do {
        args.add(_or());
      } while (_accept({','}));
      _expect(')');
    }

    void arity(int min, [int? max]) {
      if (args.length < min || args.length > (max ?? min)) {
        _fail('Nombre d\'arguments incorrect pour $name()');
      }
    }

    _Node numeric(num? Function(num) apply) {
      arity(1);
      return (c) {
        final value = toNum(args[0](c));
        return value == null ? null : apply(value);
      };
    }

    _Node aggregate(num Function(List<num>) apply) {
      arity(1, 999);
      return (c) {
        final numbers = <num>[
          for (final arg in args)
            for (final item in _toSelection(arg(c))) ?toNum(item),
        ];
        return numbers.isEmpty ? null : apply(numbers);
      };
    }

    _Node dates(int min, int max, num Function(DateTime, DateTime) apply) {
      arity(min, max);
      return (c) {
        final from = _date(args[0](c));
        final to = _date(args.length > 1 ? args[1](c) : c.today);
        return from == null || to == null ? null : apply(from, to);
      };
    }

    switch (name) {
      case 'if':
        arity(3);
        return (c) => switch (toBool(args[0](c))) {
          null => null,
          true => args[1](c),
          false => args[2](c),
        };
      case 'coalesce':
        arity(1, 999);
        return (c) {
          for (final arg in args) {
            final value = arg(c);
            if (isAnswered(value)) return value;
          }
          return null;
        };
      case 'is_answered':
        arity(1);
        return (c) => isAnswered(args[0](c));
      case 'round':
        arity(1, 2);
        return (c) {
          final value = toNum(args[0](c));
          final digits = args.length > 1 ? toNum(args[1](c)) : 0;
          if (value == null || digits == null) return null;
          final factor = math.pow(10, digits.toInt());
          final scaled = value * factor;
          return scaled.isFinite ? scaled.round() / factor : null;
        };
      case 'abs':
        return numeric((v) => v.abs());
      case 'floor':
        return numeric((v) => v.floor());
      case 'ceil':
        return numeric((v) => v.ceil());
      case 'sqrt':
        return numeric((v) => v < 0 ? null : math.sqrt(v));
      case 'ln':
        return numeric((v) => v <= 0 ? null : math.log(v));
      case 'exp':
        return numeric(math.exp);
      case 'pow':
        arity(2);
        return _arithmetic(args[0], args[1], math.pow);
      case 'sum':
        return aggregate((n) => n.reduce((a, b) => a + b));
      case 'avg':
        return aggregate((n) => n.reduce((a, b) => a + b) / n.length);
      case 'min':
        return aggregate((n) => n.reduce(math.min));
      case 'max':
        return aggregate((n) => n.reduce(math.max));
      case 'selected':
        arity(2);
        return (c) {
          final wanted = args[1](c);
          return _toSelection(args[0](c))
              .any((item) => looseEquals(item, wanted));
        };
      case 'count_selected':
        arity(1);
        return (c) {
          final value = args[0](c);
          return isAnswered(value) ? _toSelection(value).length : null;
        };
      case 'today':
        arity(0);
        return (c) => c.today;
      case 'days_between':
        return dates(2, 2, (a, b) => b.difference(a).inDays);
      case 'age_months':
        return dates(1, 2, _fullMonths);
      case 'age_years':
        return dates(1, 2, (a, b) => _fullMonths(a, b) ~/ 12);
    }
    _fail('Fonction inconnue « $name »');
  }

  static List<Object?> _toSelection(Object? value) =>
      value is List ? value : [value];

  /// En UTC, pour qu'un changement d'heure ne fausse pas un écart en jours.
  static DateTime? _date(Object? value) {
    if (value is! String) return null;
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return null;
    return DateTime.utc(parsed.year, parsed.month, parsed.day);
  }

  static int _fullMonths(DateTime from, DateTime to) {
    final months = (to.year - from.year) * 12 + to.month - from.month;
    return to.day < from.day ? months - 1 : months;
  }
}
