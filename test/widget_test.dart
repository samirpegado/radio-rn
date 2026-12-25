import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_free/app.dart';
import 'package:pdf_free/screens/home_screen.dart';
import 'package:pdf_free/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('tela inicial mostra nome, busca e estado vazio', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: PdfFreeApp(home: HomeScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('PDF'), findsWidgets);
    expect(find.text('Open PDF'), findsOneWidget);
    expect(find.text('No recent PDFs yet. Tap Open PDF to start.'), findsOneWidget);
  });

  testWidgets('tela inicial lista PDFs recentes salvos', (tester) async {
    SharedPreferences.setMockInitialValues({
      'recent_documents': jsonEncode([
        {
          'id': 'a',
          'path': '/tmp/a.pdf',
          'name': 'Contrato.pdf',
          'page': 2,
          'pageCount': 5,
          'openedAt': DateTime(2026, 1, 2).toIso8601String(),
          'favorite': false,
          'bookmarkedPage': null,
        },
      ]),
    });

    await tester.pumpWidget(
      const ProviderScope(child: PdfFreeApp(home: HomeScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contrato.pdf'), findsOneWidget);
    expect(find.text('No recent PDFs yet. Tap Open PDF to start.'), findsNothing);
  });

  testWidgets('ajustes permitem trocar o idioma', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: PdfFreeApp(home: SettingsScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('Português (BR)'));
    await tester.pumpAndSettle();
    expect(find.text('Ajustes'), findsOneWidget);
  });
}
