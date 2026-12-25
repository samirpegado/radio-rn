import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/files/incoming_pdf.dart';
import 'features/files/pdf_file_service.dart';
import 'features/recents/recents_store.dart';
import 'models/recent_document.dart';

final recentsStoreProvider = Provider((ref) => RecentsStore());
final pdfFileServiceProvider = Provider((ref) => PdfFileService());
final incomingPdfProvider = Provider((ref) => IncomingPdf());

class RecentsNotifier extends AsyncNotifier<List<RecentDocument>> {
  @override
  Future<List<RecentDocument>> build() {
    return ref.read(recentsStoreProvider).load();
  }

  Future<void> upsert(RecentDocument document) async {
    final current = state.value ?? await future;
    final next = upsertRecent(current, document);
    state = AsyncData(next);
    await ref.read(recentsStoreProvider).save(next);
  }

  Future<void> toggleFavorite(String id) async {
    final current = state.value ?? await future;
    final next = [
      for (final doc in current)
        if (doc.id == id) doc.copyWith(favorite: !doc.favorite) else doc,
    ];
    next.sort((a, b) {
      if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
      return b.openedAt.compareTo(a.openedAt);
    });
    state = AsyncData(next);
    await ref.read(recentsStoreProvider).save(next);
  }

  Future<void> remove(String id) async {
    final current = state.value ?? await future;
    final next = [for (final doc in current) if (doc.id != id) doc];
    state = AsyncData(next);
    await ref.read(recentsStoreProvider).save(next);
  }
}

final recentsProvider =
    AsyncNotifierProvider<RecentsNotifier, List<RecentDocument>>(
  RecentsNotifier.new,
);
