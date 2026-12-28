import 'package:numflow/calculator/controller.dart';
import 'package:numflow/calculator/engine.dart';
import 'package:numflow/calculator/settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Indian grouping and shortcuts', () {
    test('k, l, m, c, b and t map to the expected values', () {
      expect(evaluateExpression('1k'), '1,000');
      expect(evaluateExpression('1l'), '1,00,000');
      expect(evaluateExpression('10l'), '10,00,000');
      expect(evaluateExpression('1m'), '10,00,000');
      expect(evaluateValue('10l'), evaluateValue('1m'));
      expect(evaluateExpression('1c'), '1,00,00,000');
      expect(evaluateValue('1c'), evaluateValue('10m'));
      expect(evaluateExpression('1b'), '1,00,00,00,000');
      expect(evaluateExpression('1t'), '10,00,00,00,00,000');
    });

    test('shortcuts work inside expressions', () {
      expect(evaluateExpression('1l + 10l'), '11,00,000');
      expect(evaluateExpression('1m + 500k'), '15,00,000');
      expect(evaluateExpression('1.5l × 2'), '3,00,000');
      expect(evaluateExpression('(1m + 1) × 2'), '20,00,002');
      expect(evaluateExpression('1 l + 1'), '1,00,001');
      expect(evaluateExpression('1c + 50l'), '1,50,00,000');
      expect(evaluateExpression('2M + 1B'), '1,00,20,00,000');
      expect(evaluateExpression('1t + 1b'), '10,01,00,00,00,000');
    });

    test('formatNumber uses Indian digit grouping', () {
      expect(formatNumber(1000), '1,000');
      expect(formatNumber(100000), '1,00,000');
      expect(formatNumber(1000000), '10,00,000');
      expect(formatNumber(12345678), '1,23,45,678');
      expect(formatNumber(1234.5), '1,234.5');
      expect(formatNumber(-1234567), '-12,34,567');
    });
  });

  group('International grouping', () {
    test('million and lakh are grouped in threes', () {
      const grouping = NumberGrouping.international;
      expect(evaluateExpression('1k', grouping: grouping), '1,000');
      expect(evaluateExpression('1l', grouping: grouping), '100,000');
      expect(evaluateExpression('10l', grouping: grouping), '1,000,000');
      expect(evaluateExpression('1m', grouping: grouping), '1,000,000');
      expect(evaluateExpression('1m + 2m', grouping: grouping), '3,000,000');
      expect(evaluateExpression('1c', grouping: grouping), '10,000,000');
      expect(evaluateExpression('1b', grouping: grouping), '1,000,000,000');
    });
  });

  group('Operators and errors', () {
    test('arithmetic, precedence, brackets, power and percent', () {
      expect(evaluateExpression('12 + 7'), '19');
      expect(evaluateExpression('2 + 3 × 4'), '14');
      expect(evaluateExpression('(2 + 3) × 4'), '20');
      expect(evaluateExpression('10 ÷ 4'), '2.5');
      expect(evaluateExpression('0.1 + 0.2'), '0.3');
      expect(evaluateExpression('6x7'), '42');
      expect(evaluateExpression('2^10'), '1,024');
      expect(evaluateExpression('2^3^2'), '512');
      expect(evaluateExpression('2^-3'), '0.125');
      expect(evaluateExpression('-2^2'), '-4');
      expect(evaluateExpression('50%'), '0.5');
      expect(evaluateExpression('1l × 50%'), '50,000');
      expect(evaluateExpression('1,000,000 + 1'), '10,00,001');
    });

    test('reports friendly errors', () {
      expect(() => evaluateExpression(''), throwsA(isA<CalcException>()));
      expect(() => evaluateExpression('5 ÷ 0'),
          throwsCalcMessage('Cannot divide by zero'));
      expect(() => evaluateExpression('(1 + 2'),
          throwsCalcMessage('Check the expression'));
      expect(() => evaluateExpression('1..2'),
          throwsCalcMessage('Check the expression'));
      expect(() => evaluateExpression('1mx'),
          throwsCalcMessage('Check the expression'));
      expect(() => evaluateExpression('1t ^ 100'),
          throwsCalcMessage('The result is too large'));
    });
  });

  group('Shortcut normalization', () {
    test('normalizeShortcuts replaces all shortcuts', () {
      expect(normalizeShortcuts('1l + 10l'), '1,00,000 + 10,00,000');
      expect(normalizeShortcuts('1m+'), '10,00,000+');
      expect(normalizeShortcuts('1c+'), '1,00,00,000+');
      expect(normalizeShortcuts('1k×2'), '1,000×2');
      expect(
        normalizeShortcuts('1m', grouping: NumberGrouping.international),
        '1,000,000',
      );
    });

    test('normalizeTypedShortcuts only expands completed shortcuts', () {
      expect(normalizeTypedShortcuts('1l'), '1l');
      expect(normalizeTypedShortcuts('1l+'), '1,00,000+');
      expect(normalizeTypedShortcuts('1l+10l'), '1,00,000+10l');
      expect(normalizeTypedShortcuts('1l+10l×'), '1,00,000+10,00,000×');
    });

    test('normalized expression still evaluates', () {
      final normalized = normalizeShortcuts('2m + 3 × 1.5m');
      expect(evaluateExpression(normalized), '65,00,000');
    });
  });

  group('CalculatorController', () {
    test('typing shortcuts and evaluating records history', () {
      final entries = <HistoryEntry>[];
      final controller = CalculatorController(
        grouping: NumberGrouping.indian,
        onEvaluate: entries.add,
      );

      for (final key in ['1', 'l', '+', '1', '0', 'l', '=']) {
        controller.input(key);
      }

      expect(controller.display, '11,00,000');
      expect(controller.lastExpression, '1l + 10l =');
      expect(entries, hasLength(1));
      expect(entries.single.result, '11,00,000');

      controller.input('+');
      controller.input('1');
      controller.input('m');
      controller.input('=');
      expect(controller.display, '21,00,000');
    });

    test('replacing a shortcut letter, backspace and clear', () {
      final controller = CalculatorController(
        grouping: NumberGrouping.indian,
        onEvaluate: (_) {},
      );
      controller.input('1');
      controller.input('k');
      expect(controller.expression, '1k');
      controller.input('l');
      expect(controller.expression, '1l');
      expect(controller.display, '1,00,000');
      controller.input('⌫');
      expect(controller.expression, '1');
      controller.input('AC');
      expect(controller.expression, '');
      expect(controller.display, '0');
    });

    test('shows error messages on invalid calculations', () {
      final controller = CalculatorController(
        grouping: NumberGrouping.indian,
        onEvaluate: (_) {},
      );
      for (final key in ['5', '÷', '0', '=']) {
        controller.input(key);
      }
      expect(controller.display, 'Cannot divide by zero');
      controller.input('2');
      expect(controller.error, isNull);
    });

    test('grouping changes reformat the pinned result', () {
      final controller = CalculatorController(
        grouping: NumberGrouping.indian,
        onEvaluate: (_) {},
      );
      for (final key in ['1', 'm', '=']) {
        controller.input(key);
      }
      expect(controller.display, '10,00,000');
      controller.setGrouping(NumberGrouping.international);
      expect(controller.display, '1,000,000');
    });
  });
}

Matcher throwsCalcMessage(String message) => throwsA(
      isA<CalcException>().having((e) => e.message, 'message', message),
    );
