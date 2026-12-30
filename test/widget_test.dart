import 'package:numflow/calculator/engine.dart';
import 'package:numflow/calculator/settings.dart';
import 'package:numflow/calculator/storage.dart';
import 'package:numflow/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:numflow/widgets/calculator_key.dart';
import 'package:numflow/widgets/display_panel.dart';

class _FakePersistence implements LocalPersistence {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

Finder key(String label) => find.byWidgetPredicate(
      (widget) => widget is CalculatorKey && widget.label == label,
    );

Future<AppStore> pumpApp(WidgetTester tester) async {
  final store = AppStore(persistence: _FakePersistence());
  await store.init();
  await tester.pumpWidget(CalculatorApp(store: store));
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('traditional keypad evaluates k, l and m shortcuts',
      (WidgetTester tester) async {
    final store = await pumpApp(tester);
    expect(store.settings.grouping, NumberGrouping.international);

    for (final token in ['1', 'l', '+', '1', '0', 'l', '=']) {
      await tester.tap(key(token));
      await tester.pump();
    }

    expect(find.text('1,100,000'), findsOneWidget);
    expect(store.history, hasLength(1));
    expect(store.history.first.result, '1,100,000');
  });

  testWidgets('icon, coffee button and crore, billion, trillion keys',
      (WidgetTester tester) async {
    final store = await pumpApp(tester);

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'icon.png',
      ),
      findsOneWidget,
    );
    expect(find.text('Buy me a coffee'), findsOneWidget);
    expect(find.text('Offline'), findsNothing);
    expect(find.text('AI calculations (coming soon)'), findsNothing);

    for (final token in ['1', 'c', '+', '1', 'c', '=']) {
      await tester.tap(key(token));
      await tester.pump();
    }
    expect(store.history.first.result, '20,000,000');

    for (final token in ['1', 'b', '+', '1', 't', '=']) {
      await tester.tap(key(token));
      await tester.pump();
    }
    expect(store.history.first.result, '1,001,000,000,000');
  });

  testWidgets('keyboard layout accepts typed expressions',
      (WidgetTester tester) async {
    final store = await pumpApp(tester);

    await tester.tap(find.byTooltip('Switch to keyboard layout'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1m + 10l');
    await tester.pump();
    expect(find.text('2,000,000'), findsOneWidget);

    await tester.tap(key('='));
    await tester.pump();
    expect(store.history.first.expression, '1m + 10l');
    expect(store.history.first.result, '2,000,000');
  });

  testWidgets('display panel height stays fixed when entering a digit',
      (WidgetTester tester) async {
    await pumpApp(tester);

    final before = tester.getSize(find.byType(DisplayPanel));
    await tester.tap(key('5'));
    await tester.pump();
    final after = tester.getSize(find.byType(DisplayPanel));

    expect(after, before);
  });

  testWidgets('appearance settings can switch to a gradient theme',
      (WidgetTester tester) async {
    final store = await pumpApp(tester);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Gradient themes'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aurora'));
    await tester.pumpAndSettle();
    expect(store.settings.themeId, 'aurora');
  });
}
