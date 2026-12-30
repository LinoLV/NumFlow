import 'dart:math' as math;

enum NumberGrouping {
  indian,
  international,
}

class CalcException implements Exception {
  const CalcException(this.message);

  final String message;

  @override
  String toString() => message;
}

const Map<String, double> shortcutFactors = <String, double>{
  'k': 1000,
  'l': 100000,
  'm': 1000000,
  'c': 10000000,
  'b': 1000000000,
  't': 1000000000000,
};

const List<(String token, String value)> shortcutLegend = <(String, String)>[
  ('1k', '1,000 (one thousand)'),
  ('1l', '1,00,000 (one lakh)'),
  ('10l', '10,00,000 = 1m'),
  ('1m', '10,00,000 (one million)'),
  ('1c', '1,00,00,000 (one crore)'),
  ('1b', '1,00,00,00,000 (one billion = 100 crore)'),
  ('1t', '10,00,00,00,00,000 (one trillion = 1 lakh crore)'),
];

const CalcException _emptyError = CalcException('Enter a calculation');
const CalcException _syntaxError = CalcException('Check the expression');
const CalcException _divideByZeroError = CalcException('Cannot divide by zero');
const CalcException _tooLargeError = CalcException('The result is too large');

double evaluateValue(
  String input, {
  NumberGrouping grouping = NumberGrouping.international,
}) {
  final expression = input.trim();
  if (expression.isEmpty) throw _emptyError;

  final parser = _Parser(_tokenize(expression));
  final value = parser.parseExpression();
  if (parser.pos != parser.tokens.length) throw _syntaxError;
  if (value.isNaN || value.isInfinite) throw _tooLargeError;
  return value;
}

String evaluateExpression(
  String input, {
  NumberGrouping grouping = NumberGrouping.international,
}) => formatNumber(
      evaluateValue(input, grouping: grouping),
      grouping: grouping,
    );

String formatNumber(
  double value, {
  NumberGrouping grouping = NumberGrouping.international,
}) {
  if (value.isNaN || value.isInfinite) return 'Error';
  if (value == 0 || value.abs() < 5e-11) value = 0;

  final abs = value.abs();
  if (abs != 0 && (abs >= 1e15 || abs < 1e-9)) {
    return _formatScientific(value);
  }

  final rounded = (value * 1e10).roundToDouble() / 1e10;
  var text = rounded.toStringAsFixed(10);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  if (text == '-0') text = '0';
  return _group(text, grouping);
}

String _formatScientific(double value) {
  final text = value.toStringAsExponential(10);
  final e = text.indexOf('e');
  var mantissa = text.substring(0, e);
  mantissa = mantissa.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return '$mantissa${text.substring(e)}';
}

String _group(String text, NumberGrouping grouping) {
  final negative = text.startsWith('-');
  if (negative) text = text.substring(1);

  final dot = text.indexOf('.');
  final integer = dot == -1 ? text : text.substring(0, dot);
  final fraction = dot == -1 ? '' : text.substring(dot);

  final grouped = grouping == NumberGrouping.indian
      ? _groupIndianInteger(integer)
      : _groupInternationalInteger(integer);

  return '${negative ? '-' : ''}$grouped$fraction';
}

String _groupIndianInteger(String integer) {
  if (integer.length <= 3) return integer;
  final lastThree = integer.substring(integer.length - 3);
  var rest = integer.substring(0, integer.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  return '${groups.join(',')},$lastThree';
}

String _groupInternationalInteger(String integer) {
  if (integer.length <= 3) return integer;
  final buffer = StringBuffer();
  for (var i = 0; i < integer.length; i++) {
    if (i > 0 && (integer.length - i) % 3 == 0) buffer.write(',');
    buffer.write(integer[i]);
  }
  return buffer.toString();
}

String normalizeShortcuts(
  String expression, {
  NumberGrouping grouping = NumberGrouping.international,
}) => _rewriteShortcuts(
      expression,
      onlyCompleted: false,
      grouping: grouping,
    );

String normalizeTypedShortcuts(
  String expression, {
  NumberGrouping grouping = NumberGrouping.international,
}) => _rewriteShortcuts(
      expression,
      onlyCompleted: true,
      grouping: grouping,
    );

String _rewriteShortcuts(
  String expression, {
  required bool onlyCompleted,
  required NumberGrouping grouping,
}) {
  final buffer = StringBuffer();
  var last = 0;
  var i = 0;

  while (i < expression.length) {
    final c = expression[i];
    if (!_isDigit(c) && c != '.') {
      i++;
      continue;
    }

    final start = i;
    while (i < expression.length &&
        (_isDigit(expression[i]) || expression[i] == ',' || expression[i] == '.')) {
      i++;
    }
    final numberEnd = i;

    var j = i;
    while (j < expression.length && _isSpace(expression[j])) {
      j++;
    }
    if (j >= expression.length || !_isShortcutLetter(expression[j])) {
      continue;
    }

    final shortcutEnd = j + 1;
    if (shortcutEnd < expression.length && _isLetter(expression[shortcutEnd])) {
      i = shortcutEnd;
      continue;
    }

    if (onlyCompleted) {
      var k = shortcutEnd;
      while (k < expression.length && _isSpace(expression[k])) {
        k++;
      }
      if (k >= expression.length || !_isCompletionFollower(expression[k])) {
        i = shortcutEnd;
        continue;
      }
    }

    final numberText = expression.substring(start, numberEnd).replaceAll(',', '');
    final parsed = double.tryParse(numberText);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      i = shortcutEnd;
      continue;
    }

    final value = parsed * shortcutFactors[expression[j].toLowerCase()]!;
    if (value.isNaN || value.isInfinite) {
      i = shortcutEnd;
      continue;
    }

    buffer
      ..write(expression.substring(last, start))
      ..write(formatNumber(value, grouping: grouping));
    last = shortcutEnd;
    i = shortcutEnd;
  }

  if (last == 0) return expression;
  buffer.write(expression.substring(last));
  return buffer.toString();
}

enum _TokenKind { number, plus, minus, mul, div, pow, lparen, rparen }

class _Token {
  const _Token(this.kind, [this.value = 0]);

  final _TokenKind kind;
  final double value;
}

List<_Token> _tokenize(String input) {
  final tokens = <_Token>[];
  var i = 0;

  while (i < input.length) {
    final c = input[i];

    if (_isSpace(c)) {
      i++;
      continue;
    }

    if (_isDigit(c) || c == '.') {
      final start = i;
      var dots = 0;
      while (i < input.length &&
          (_isDigit(input[i]) || input[i] == ',' || input[i] == '.')) {
        if (input[i] == '.') {
          dots++;
          if (dots > 1) throw _syntaxError;
        }
        i++;
      }

      var numberText = input.substring(start, i).replaceAll(',', '');
      if (numberText.isEmpty || numberText == '.') throw _syntaxError;

      if (i < input.length && (input[i] == 'e' || input[i] == 'E')) {
        var k = i + 1;
        if (k < input.length &&
            (input[k] == '+' || input[k] == '-' || input[k] == '−')) {
          k++;
        }
        final exponentStart = k;
        while (k < input.length && _isDigit(input[k])) {
          k++;
        }
        if (k == exponentStart) throw _syntaxError;
        numberText += 'e${input.substring(i + 1, k).replaceAll('−', '-')}';
        i = k;
      }

      final parsed = double.tryParse(numberText);
      if (parsed == null || parsed.isNaN || parsed.isInfinite) {
        throw _tooLargeError;
      }
      var value = parsed;

      var j = i;
      while (j < input.length && _isSpace(input[j])) {
        j++;
      }
      if (j < input.length && _isShortcutLetter(input[j])) {
        final end = j + 1;
        if (end < input.length && _isLetter(input[end])) throw _syntaxError;
        value *= shortcutFactors[input[j].toLowerCase()]!;
        if (value.isNaN || value.isInfinite) throw _tooLargeError;
        i = end;
      } else if (i < input.length &&
          _isLetter(input[i]) &&
          input[i] != 'x' &&
          input[i] != 'X') {
        throw _syntaxError;
      }

      while (i < input.length && input[i] == '%') {
        value /= 100;
        i++;
      }
      if (value.isNaN || value.isInfinite) throw _tooLargeError;

      tokens.add(_Token(_TokenKind.number, value));
      continue;
    }

    switch (c) {
      case '+':
        tokens.add(const _Token(_TokenKind.plus));
      case '-' || '−' || '–':
        tokens.add(const _Token(_TokenKind.minus));
      case '*' || '×' || 'x' || 'X':
        tokens.add(const _Token(_TokenKind.mul));
      case '/' || '÷':
        tokens.add(const _Token(_TokenKind.div));
      case '^':
        tokens.add(const _Token(_TokenKind.pow));
      case '(':
        tokens.add(const _Token(_TokenKind.lparen));
      case ')':
        tokens.add(const _Token(_TokenKind.rparen));
      default:
        throw _syntaxError;
    }
    i++;
  }

  return tokens;
}

class _Parser {
  _Parser(this.tokens);

  final List<_Token> tokens;
  int pos = 0;

  _Token? get _peek => pos < tokens.length ? tokens[pos] : null;

  double parseExpression() {
    var left = _parseTerm();

    while (true) {
      final next = _peek;
      if (next == null ||
          (next.kind != _TokenKind.plus && next.kind != _TokenKind.minus)) {
        return left;
      }
      pos++;
      final right = _parseTerm();
      left = next.kind == _TokenKind.plus ? left + right : left - right;
      _checkFinite(left);
    }
  }

  double _parseTerm() {
    var left = _parseUnary();

    while (true) {
      final next = _peek;
      if (next == null ||
          (next.kind != _TokenKind.mul && next.kind != _TokenKind.div)) {
        return left;
      }
      pos++;
      final right = _parseUnary();
      if (next.kind == _TokenKind.mul) {
        left *= right;
      } else {
        if (right == 0) throw _divideByZeroError;
        left /= right;
      }
      _checkFinite(left);
    }
  }

  double _parseUnary() {
    final next = _peek;
    if (next == null) throw _syntaxError;
    if (next.kind == _TokenKind.plus) {
      pos++;
      return _parseUnary();
    }
    if (next.kind == _TokenKind.minus) {
      pos++;
      return -_parseUnary();
    }
    return _parsePower();
  }

  double _parsePower() {
    final base = _parsePrimary();
    final next = _peek;
    if (next != null && next.kind == _TokenKind.pow) {
      pos++;
      final exponent = _parseUnary();
      final value = _pow(base, exponent);
      _checkFinite(value);
      return value;
    }
    return base;
  }

  double _parsePrimary() {
    final next = _peek;
    if (next == null) throw _syntaxError;

    switch (next.kind) {
      case _TokenKind.number:
        pos++;
        return next.value;
      case _TokenKind.lparen:
        pos++;
        final value = parseExpression();
        final closing = _peek;
        if (closing == null || closing.kind != _TokenKind.rparen) {
          throw _syntaxError;
        }
        pos++;
        return value;
      default:
        throw _syntaxError;
    }
  }

  void _checkFinite(double value) {
    if (value.isNaN || value.isInfinite) throw _tooLargeError;
  }
}

double _pow(double base, double exponent) {
  if (exponent == exponent.roundToDouble() && exponent.abs() <= 1024) {
    final n = exponent.toInt();
    if (n >= 0) {
      var result = 1.0;
      for (var i = 0; i < n; i++) {
        result *= base;
        if (result.isInfinite) return result;
      }
      return result;
    }
  }
  return math.pow(base, exponent).toDouble();
}

bool _isShortcutLetter(String c) => shortcutFactors.containsKey(c.toLowerCase());

bool _isCompletionFollower(String c) => const {
      '+',
      '-',
      '−',
      '–',
      '×',
      '÷',
      '*',
      '/',
      '^',
      'x',
      'X',
      '=',
      ')',
      '(',
      '%',
    }.contains(c);

bool _isDigit(String c) {
  final code = c.codeUnitAt(0);
  return code >= 48 && code <= 57;
}

bool _isLetter(String c) {
  final code = c.codeUnitAt(0);
  return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
}

bool _isSpace(String c) => c == ' ' || c == '\t' || c == '\n' || c == '\r';
