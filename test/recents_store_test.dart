import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_free/features/recents/recents_store.dart';
import 'package:pdf_free/models/recent_document.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  RecentDocument doc({
    required String id,
    required String name,
    bool favorite = false,
    DateTime? openedAt,
  }) {
    return RecentDocument(
      id: id,
      path: '/tmp/$id.pdf',
      name: name,
      page: 1,
      pageCount: 3,
      openedAt: openedAt ?? DateTime(2026, 1, 1),
      favorite: favorite,
    );
  }

  test('upsertRecent coloca o arquivo no topo e preserva favoritos primeiro', () {
    final current = [
      doc(id: 'a', name: 'A.pdf', openedAt: DateTime(2026, 1, 2)),
      doc(id: 'b', name: 'B.pdf', favorite: true, openedAt: DateTime(2026, 1, 1)),
    ];
    final next = upsertRecent(
      current,
      doc(id: 'c', name: 'C.pdf', openedAt: DateTime(2026, 1, 3)),
    );

    expect(next.map((item) => item.id), ['b', 'c', 'a']);
  });

  test('filterRecents busca pelo nome sem diferenciar maiusculas', () {
    final documents = [
      doc(id: 'a', name: 'Contrato.pdf'),
      doc(id: 'b', name: 'Apostila.pdf'),
    ];

    expect(filterRecents(documents, 'contrato').single.id, 'a');
    expect(filterRecents(documents, '  ').length, 2);
  });

  test('RecentsStore grava e recarrega os documentos recentes', () async {
    SharedPreferences.setMockInitialValues({});
    final store = RecentsStore();
    final documents = [
      doc(id: 'a', name: 'Contrato.pdf', openedAt: DateTime(2026, 1, 2)),
    ];

    await store.save(documents);
    final loaded = await store.load();

    expect(loaded, hasLength(1));
    expect(loaded.single.id, 'a');
    expect(loaded.single.name, 'Contrato.pdf');
    expect(loaded.single.pageCount, 3);
  });
}
