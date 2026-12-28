import 'package:flutter/foundation.dart';

import 'engine.dart';
import 'settings.dart';

class CalculatorController extends ChangeNotifier {
  CalculatorController({
    required this._grouping,
    required this.onEvaluate,
    String initialExpression = '',
  }) : _expression = initialExpression;

  final void Function(HistoryEntry entry) onEvaluate;

  NumberGrouping _grouping;
  String _expression;
  String? _pinnedResult;
  String? _lastExpression;
  String? _error;
  int? _cursorPosition;

  String get expression => _expression;
  String? get pinnedResult => _pinnedResult;
  String? get lastExpression => _lastExpression;
  String? get error => _error;
  int? get cursorPosition => _cursorPosition;
  void consumeCursorPosition() => _cursorPosition = null;

  String get display {
    if (_error != null) return _error!;
    if (_pinnedResult != null) return _pinnedResult!;
    if (_expression.isEmpty) return '0';
    try {
      return evaluateExpression(_expression, grouping: _grouping);
    } on CalcException {
      return _expression;
    }
  }

  String get expressionLine => _lastExpression ?? _prettify(_expression);

  bool get hasComputedDisplay {
    if (_error != null || _pinnedResult != null) return true;
    if (_expression.isEmpty) return false;
    try {
      evaluateValue(_expression, grouping: _grouping);
      return true;
    } on CalcException {
      return false;
    }
  }

  void setGrouping(NumberGrouping grouping) {
    if (_grouping == grouping) return;
    _grouping = grouping;
    if (_pinnedResult != null) {
      try {
        _pinnedResult = formatNumber(
          evaluateValue(_expression, grouping: grouping),
          grouping: grouping,
        );
      } catch (_) {}
    }
    notifyListeners();
  }

  void setExpression(String value) {
    _expression = value;
    _pinnedResult = null;
    _lastExpression = null;
    _error = null;
    _cursorPosition = null;
    notifyListeners();
  }

  void insertToken(String token, int position) {
    final start = position.clamp(0, _expression.length);
    final next = '${_expression.substring(0, start)}$token${_expression.substring(start)}';
    _expression = next;
    _pinnedResult = null;
    _lastExpression = null;
    _error = null;
    _cursorPosition = start + token.length;
    notifyListeners();
  }

  void input(String rawToken) {
    final token = _canonicalToken(rawToken);
    if (token.isEmpty) return;

    _error = null;
    if (token == 'AC') {
      clear();
      return;
    }
    if (token == '=') {
      equals();
      return;
    }
    if (token == '⌫') {
      backspace();
      return;
    }
    if (token == '±') {
      toggleSign();
      return;
    }

    if (_pinnedResult != null) {
      final startsNew = _isDigit(token) || token == '.' || token == '(' ||
          _isShortcut(token);
      if (startsNew) {
        _expression = '';
        _pinnedResult = null;
        _lastExpression = null;
      } else {
        _pinnedResult = null;
        _lastExpression = null;
      }
    }

    if (_isDigit(token)) {
      _appendDigit(token);
    } else if (token == '.') {
      _appendDecimal();
    } else if (_isOperator(token)) {
      _appendOperator(token);
    } else if (_isShortcut(token)) {
      _appendShortcut(token);
    } else if (token == '(') {
      _appendOpenParen();
    } else if (token == ')') {
      _appendCloseParen();
    } else if (token == '%') {
      _appendPercent();
    }

    _cursorPosition = null;
    notifyListeners();
  }

  void clear() {
    _expression = '';
    _pinnedResult = null;
    _lastExpression = null;
    _error = null;
    _cursorPosition = null;
    notifyListeners();
  }

  void backspace() {
    _error = null;
    if (_pinnedResult != null) {
      _pinnedResult = null;
      _lastExpression = null;
    }
    if (_expression.isNotEmpty) {
      _expression = _expression.substring(0, _expression.length - 1);
    }
    _cursorPosition = null;
    notifyListeners();
  }

  void toggleSign() {
    if (_expression.isEmpty) return;
    _error = null;
    _pinnedResult = null;
    _lastExpression = null;

    var end = _expression.length;
    while (end > 0 && _isShortcut(_expression[end - 1])) {
      end--;
    }
    var start = end;
    while (start > 0 &&
        (_isDigit(_expression[start - 1]) ||
            _expression[start - 1] == '.' ||
            _isShortcut(_expression[start - 1]))) {
      start--;
    }
    if (start == end) return;

    if (start > 0 && _expression[start - 1] == '−') {
      _expression =
          '${_expression.substring(0, start - 1)}${_expression.substring(start)}';
    } else if (start > 0 && _expression[start - 1] == '+') {
      _expression = '${_expression.substring(0, start - 1)}−${_expression.substring(start)}';
    } else {
      _expression = '${_expression.substring(0, start)}−${_expression.substring(start)}';
    }
    _cursorPosition = null;
    notifyListeners();
  }

  void equals() {
    if (_expression.trim().isEmpty) return;
    try {
      final value = evaluateValue(_expression, grouping: _grouping);
      final formatted = formatNumber(value, grouping: _grouping);
      final pretty = _prettify(_expression);

      _lastExpression = '$pretty =';
      _pinnedResult = formatted;
      _error = null;
      _expression = formatNumber(
        value,
        grouping: NumberGrouping.international,
      ).replaceAll(',', '');
      _cursorPosition = null;
      notifyListeners();

      onEvaluate(
        HistoryEntry(
          expression: pretty,
          result: formatted,
          timestamp: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    } on CalcException catch (e) {
      _error = e.message;
      _pinnedResult = null;
      _lastExpression = null;
      _cursorPosition = null;
      notifyListeners();
    }
  }

  void _appendDigit(String digit) {
    if (_expression.endsWith('0') && _expression.length == 1) {
      if (digit == '0') return;
      _expression = digit;
      return;
    }
    if (_expression.isNotEmpty && _isShortcut(_expression[_expression.length - 1])) {
      _expression += '×$digit';
      return;
    }
    _expression += digit;
  }

  void _appendDecimal() {
    if (_expression.isNotEmpty && _isShortcut(_expression[_expression.length - 1])) {
      _expression += '×0.';
      return;
    }
    final start = _lastNumberStart();
    if (_expression.substring(start).contains('.')) return;
    if (start == _expression.length ||
        _expression[start] == '(' ||
        _isOperator(_expression[start])) {
      _expression += '0.';
    } else {
      _expression += '.';
    }
  }

  void _appendOperator(String op) {
    if (_expression.isEmpty) {
      if (op == '−') _expression = op;
      return;
    }
    final last = _expression[_expression.length - 1];
    if (last == '(') {
      if (op == '−') _expression += op;
      return;
    }
    if (_isOperator(last)) {
      if (op == '−' && last != '−') {
        _expression += op;
      } else if (op != '−') {
        _expression = '${_expression.substring(0, _expression.length - 1)}$op';
      }
      return;
    }
    _expression += op;
  }

  void _appendShortcut(String letter) {
    final last = _expression.isEmpty ? '' : _expression[_expression.length - 1];
    if (_isShortcut(last)) {
      _expression = '${_expression.substring(0, _expression.length - 1)}$letter';
      return;
    }
    if (_isDigit(last) || last == '.' || last == ')' || last == '%') {
      _expression += letter;
    }
  }

  void _appendOpenParen() {
    if (_expression.isEmpty) {
      _expression = '(';
      return;
    }
    final last = _expression[_expression.length - 1];
    if (_isOperator(last) || last == '(') {
      _expression += '(';
    } else if (_isDigit(last) || _isShortcut(last) || last == ')') {
      _expression += '×(';
    }
  }

  void _appendCloseParen() {
    if (_expression.isEmpty) return;
    var balance = 0;
    for (var i = 0; i < _expression.length; i++) {
      if (_expression[i] == '(') balance++;
      if (_expression[i] == ')') balance--;
    }
    if (balance <= 0) return;
    final last = _expression[_expression.length - 1];
    if (_isDigit(last) || _isShortcut(last) || last == ')' || last == '%') {
      _expression += ')';
    }
  }

  void _appendPercent() {
    if (_expression.isEmpty) return;
    final last = _expression[_expression.length - 1];
    if (_isDigit(last) || _isShortcut(last) || last == ')' || last == '%') {
      _expression += '%';
    }
  }

  int _lastNumberStart() {
    var i = _expression.length;
    while (i > 0) {
      final c = _expression[i - 1];
      if (_isDigit(c) || c == '.' || c == ',') {
        i--;
      } else {
        break;
      }
    }
    return i;
  }
}

String _canonicalToken(String raw) {
  switch (raw) {
    case '−':
    case '–':
    case '-':
      return '−';
    case '×':
    case '*':
    case 'x':
    case 'X':
      return '×';
    case '÷':
    case '/':
      return '÷';
    case 'C':
      return 'AC';
    case 'DEL':
      return '⌫';
    case 'ENTER':
      return '=';
    default:
      return raw;
  }
}

bool _isDigit(String c) => c.length == 1 && c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

bool _isOperator(String c) => const <String>{'+', '−', '×', '÷', '^'}.contains(c);

bool _isShortcut(String c) => shortcutFactors.containsKey(c.toLowerCase());

String _prettify(String input) {
  if (input.isEmpty) return '';
  final buffer = StringBuffer();
  for (var i = 0; i < input.length; i++) {
    final c = input[i];
    if (c == '(') {
      if (buffer.isNotEmpty && !buffer.toString().endsWith(' ')) buffer.write(' ');
      buffer.write('(');
    } else if (c == ')') {
      buffer.write(')');
    } else if (_isOperator(c)) {
      final prev = i > 0 ? input[i - 1] : '';
      final unaryMinus =
          c == '−' && (i == 0 || _isOperator(prev) || prev == '(');
      if (!unaryMinus) buffer.write(' ');
      buffer.write(c);
      buffer.write(' ');
    } else {
      buffer.write(c);
    }
  }
  return buffer.toString().trim().replaceAll(RegExp(r' +'), ' ');
}
