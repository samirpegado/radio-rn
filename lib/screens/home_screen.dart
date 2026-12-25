import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/recents/recents_store.dart';
import '../l10n/app_localizations.dart';
import '../models/recent_document.dart';
import '../providers.dart';
import '../theme/pdf_free_icons.dart';
import 'donation_screen.dart';
import 'reader_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _search = TextEditingController();
  StreamSubscription<String>? _incoming;

  @override
  void initState() {
    super.initState();
    _listenIncoming();
  }

  Future<void> _listenIncoming() async {
    final incoming = ref.read(incomingPdfProvider);
    final initial = await incoming.takeInitialPath();
    if (initial != null && mounted) {
      await _openPath(initial);
    }
    _incoming = incoming.paths().listen((path) {
      if (mounted) _openPath(path);
    });
  }

  @override
  void dispose() {
    _incoming?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _openPicker() async {
    try {
      final opened = await ref.read(pdfFileServiceProvider).pickPdf();
      if (opened == null || !mounted) return;
      await _openReader(
        RecentDocument(
          id: opened.id,
          path: opened.path,
          name: opened.name,
          page: 1,
          pageCount: 1,
          openedAt: DateTime.now(),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      _showError(AppLocalizations.of(context)!.openFailed);
    }
  }

  Future<void> _openPath(String path) async {
    try {
      final opened = await ref.read(pdfFileServiceProvider).importPath(path);
      if (!mounted) return;
      await _openReader(
        RecentDocument(
          id: opened.id,
          path: opened.path,
          name: opened.name,
          page: 1,
          pageCount: 1,
          openedAt: DateTime.now(),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      _showError(AppLocalizations.of(context)!.openFailed);
    }
  }

  Future<void> _openRecent(RecentDocument document) async {
    if (!File(document.path).existsSync()) {
      await ref.read(recentsProvider.notifier).remove(document.id);
      if (!mounted) return;
      _showError(AppLocalizations.of(context)!.openFailed);
      return;
    }
    await _openReader(document);
  }

  Future<void> _openReader(RecentDocument document) async {
    await ref.read(recentsProvider.notifier).upsert(
          document.copyWith(openedAt: DateTime.now()),
        );
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReaderScreen(document: document)),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final recents = ref.watch(recentsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: t.appName.startsWith('PDF ')
                                ? 'PDF '
                                : t.appName,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          TextSpan(
                            text: t.appName.startsWith('PDF ')
                                ? t.appName.substring(4)
                                : '',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w400,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: t.donate,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const DonationScreen()),
                    ),
                    icon: const PdfFreeIcon(PdfFreeIcons.heart),
                  ),
                  IconButton(
                    tooltip: t.settings,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                    icon: const PdfFreeIcon(PdfFreeIcons.settings),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: t.searchFiles,
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainer,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(12),
                    child: PdfFreeIcon(PdfFreeIcons.search),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(t.recent, style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              )),
              const SizedBox(height: 12),
              Expanded(
                child: recents.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(child: Text(t.openFailed)),
                  data: (documents) {
                    final visible = filterRecents(documents, _search.text);
                    if (documents.isEmpty) {
                      return Center(child: Text(t.emptyRecents, textAlign: TextAlign.center));
                    }
                    if (visible.isEmpty) {
                      return Center(child: Text(t.noSearchResults));
                    }
                    return ListView.separated(
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final doc = visible[index];
                        return _RecentTile(
                          document: doc,
                          onOpen: () => _openRecent(doc),
                          onFavorite: () => ref
                              .read(recentsProvider.notifier)
                              .toggleFavorite(doc.id),
                          onRemove: () =>
                              ref.read(recentsProvider.notifier).remove(doc.id),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openPicker,
        icon: const PdfFreeIcon(PdfFreeIcons.open, color: Colors.white),
        label: Text(t.openPdf),
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({
    required this.document,
    required this.onOpen,
    required this.onFavorite,
    required this.onRemove,
  });

  final RecentDocument document;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.brightness == Brightness.light
          ? Colors.white
          : theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 52,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Center(child: PdfFreeIcon(PdfFreeIcons.file)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${t.pageProgress(document.page, document.pageCount)} · ${_when(t, document.openedAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: document.favorite ? t.unfavorite : t.favorite,
                onPressed: onFavorite,
                icon: PdfFreeIcon(
                  PdfFreeIcons.favorite,
                  color: document.favorite
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              IconButton(
                tooltip: t.removeRecent,
                onPressed: onRemove,
                icon: const PdfFreeIcon(PdfFreeIcons.deletePage),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _when(AppLocalizations t, DateTime openedAt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(openedAt.year, openedAt.month, openedAt.day);
    if (date == today) return t.today;
    if (date == today.subtract(const Duration(days: 1))) return t.yesterday;
    return '${openedAt.day.toString().padLeft(2, '0')}/${openedAt.month.toString().padLeft(2, '0')}';
  }
}
