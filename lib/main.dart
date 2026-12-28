import 'package:material_ui/material_ui.dart';

import 'calculator/settings.dart';
import 'calculator/theme.dart';
import 'screens/calculator_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.init();
  runApp(CalculatorApp(store: store));
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: 'NumFlow',
        debugShowCheckedModeBanner: false,
        theme: store.settings.theme.buildTheme(),
        builder: (context, child) => AppBackground(child: child!),
        home: CalculatorScreen(store: store),
      ),
    );
  }
}
