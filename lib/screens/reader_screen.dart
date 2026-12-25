import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paperlet/paperlet.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../features/pdf/page_coords.dart';
import '../features/pdf/reader_annotation.dart';
import '../l10n/app_localizations.dart';
import '../models/recent_document.dart';
import '../providers.dart';
import '../theme/pdf_free_icons.dart';
import 'pages_screen.dart';
import 'signature_screen.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, required this.document});

  final RecentDocument document;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  final _controller = PdfViewerController();
  PdfTextSearcher? _searcher;
  ReaderTool _tool = ReaderTool.pan;
  bool _night = false;
  bool _dirty = false;
  bool _saving = false;
  int _page = 1;
  int _pageCount = 1;
  final _annotations = <ReaderAnnotation>[];
  final _undo = <List<ReaderAnnotation>>[];
  final _redo = <List<ReaderAnnotation>>[];
  List<PdfPoint> _stroke = [];
  List<List<PdfPoint>>? _pendingSignature;
  int _ids = 0;
  int _viewerEpoch = 0;
  bool _searchOpen = false;
  final _searchController = TextEditingController();
  late final RecentsNotifier _recents;

  RecentDocument get _doc => widget.document;

  @override
  void initState() {
    super.initState();
    _page = widget.document.page;
    _pageCount = widget.document.pageCount;
    _recents = ref.read(recentsProvider.notifier);
    unawaited(_persistProgress());
  }

  @override
  void dispose() {
    _searcher?.dispose();
    _searchController.dispose();
    unawaited(_persistProgress());
    super.dispose();
  }

  Future<void> _persistProgress() {
    return _recents.upsert(
      _doc.copyWith(
        page: _page,
        pageCount: _pageCount,
        openedAt: DateTime.now(),
      ),
    );
  }

  void _pushUndo() {
    _undo.add(List.of(_annotations));
    _redo.clear();
  }

  void _addAnnotation(PaperletAnnotation annotation) {
    _pushUndo();
    setState(() {
      _annotations.add(ReaderAnnotation(id: 'a${_ids++}', annotation: annotation));
      _dirty = true;
    });
  }

  Future<bool> _confirmLeave() async {
    if (!_dirty) return true;
    final t = AppLocalizations.of(context)!;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.unsavedChanges),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.leave),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final t = AppLocalizations.of(context)!;
    try {
      if (!_controller.isReady) {
        throw StateError('viewer');
      }
      final document = _controller.document;
      await writeAnnotations(
        document,
        [for (final item in _annotations) item.annotation],
      );
      final bytes = await savePdf(document);
      await ref.read(pdfFileServiceProvider).writeBytes(_doc.path, bytes);
      _annotations.clear();
      _undo.clear();
      _redo.clear();
      _dirty = false;
      _viewerEpoch++;
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.saved)));
        setState(() {});
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.saveFailed)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _share() async {
    if (_dirty) await _save();
    await SharePlus.instance.share(
      ShareParams(files: [XFile(_doc.path)], fileNameOverrides: [_doc.name]),
    );
  }

  Future<void> _print() async {
    if (_dirty) await _save();
    final bytes = await File(_doc.path).readAsBytes();
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: _doc.name);
  }

  Future<void> _applyMarkup(MarkupStyle style) async {
    final t = AppLocalizations.of(context)!;
    if (!_controller.isReady ||
        !_controller.textSelectionDelegate.hasSelectedText) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.selectTextFirst)));
      return;
    }
    final ranges = await _controller.textSelectionDelegate.getSelectedTextRanges();
    if (ranges.isEmpty) return;
    _pushUndo();
    setState(() {
      for (final range in ranges) {
        _annotations.add(
          ReaderAnnotation(
            id: 'a${_ids++}',
            annotation: highlightFromRange(range, style: style),
          ),
        );
      }
      _dirty = true;
    });
    await _controller.textSelectionDelegate.clearTextSelection();
  }

  Future<void> _addTextAt(int pageNumber, PdfPoint point) async {
    final t = AppLocalizations.of(context)!;
    final text = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: Text(t.addText),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(hintText: t.textHint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: Text(t.add),
            ),
          ],
        );
      },
    );
    if (text == null || text.isEmpty) return;
    _addAnnotation(
      FreeTextAnnotation.at(
        pageNumber: pageNumber,
        color: const Color(0xFF14201C),
        at: point,
        text: text,
      ),
    );
  }

  void _eraseAt(int pageNumber, PdfPoint point) {
    final index = _annotations.lastIndexWhere(
      (item) =>
          item.pageNumber == pageNumber && PageCoords.hits(item.bounds, point),
    );
    if (index < 0) return;
    _pushUndo();
    setState(() {
      _annotations.removeAt(index);
      _dirty = true;
    });
  }

  Future<void> _openPages() async {
    if (!_controller.isReady) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PagesScreen(
          document: _controller.document,
          currentPage: _page,
          onOpenPage: (page) => _controller.goToPage(pageNumber: page),
          onRotate: _rotatePage,
          onDelete: _deletePage,
        ),
      ),
    );
    setState(() {});
  }

  Future<void> _rotatePage(int pageNumber) async {
    if (!_controller.isReady) return;
    final document = _controller.document;
    final pages = [...document.pages];
    pages[pageNumber - 1] = pages[pageNumber - 1].rotatedCW90();
    document.pages = pages;
    _dirty = true;
    _controller.invalidate();
    setState(() {});
  }

  Future<void> _deletePage(int pageNumber) async {
    final t = AppLocalizations.of(context)!;
    if (!_controller.isReady) return;
    if (_controller.document.pages.length <= 1) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.lastPage)));
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.deletePageConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final document = _controller.document;
    document.pages = [
      for (var i = 0; i < document.pages.length; i++)
        if (i != pageNumber - 1) document.pages[i],
    ];
    _dirty = true;
    _pageCount = document.pages.length;
    _controller.invalidate();
    setState(() {});
  }

  Future<void> _captureSignature() async {
    final strokes = await Navigator.of(context).push<List<List<PdfPoint>>>(
      MaterialPageRoute(builder: (_) => const SignatureScreen()),
    );
    if (strokes == null) return;
    setState(() {
      _tool = ReaderTool.signature;
      _pendingSignature = strokes;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.placeSignature)),
    );
  }

  void _placeSignature(int pageNumber, PdfPoint point) {
    final signature = _pendingSignature;
    if (signature == null) return;
    _addAnnotation(
      InkAnnotation(
        pageNumber: pageNumber,
        color: const Color(0xFF14201C),
        width: 1.8,
        strokes: [
          for (final stroke in signature)
            [
              for (final p in stroke) PdfPoint(point.x + p.x, point.y + p.y),
            ],
        ],
      ),
    );
    setState(() => _pendingSignature = null);
  }

  void _paintAnnotations(Canvas canvas, Rect pageRect, PdfPage page) {
    for (final item in _annotations.where((a) => a.pageNumber == page.pageNumber)) {
      final annotation = item.annotation;
      if (annotation is HighlightAnnotation) {
        final rect = PageCoords.pdfRectToPage(annotation.rect, pageRect, page);
        if (annotation.style == MarkupStyle.underline) {
          final paint = Paint()
            ..color = annotation.color
            ..strokeWidth = 2;
          canvas.drawLine(rect.bottomLeft, rect.bottomRight, paint);
        } else {
          canvas.drawRect(rect, Paint()..color = annotation.color);
        }
      } else if (annotation is InkAnnotation) {
        final paint = Paint()
          ..color = annotation.color
          ..strokeWidth = annotation.width
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        for (final stroke in annotation.strokes) {
          if (stroke.isEmpty) continue;
          final path = Path();
          final first = PageCoords.pdfToPage(stroke.first, pageRect, page);
          path.moveTo(first.dx, first.dy);
          for (final point in stroke.skip(1)) {
            final local = PageCoords.pdfToPage(point, pageRect, page);
            path.lineTo(local.dx, local.dy);
          }
          canvas.drawPath(path, paint);
        }
      } else if (annotation is FreeTextAnnotation) {
        final rect = PageCoords.pdfRectToPage(annotation.rect, pageRect, page);
        final builder = TextPainter(
          text: TextSpan(
            text: annotation.text,
            style: TextStyle(
              color: annotation.color,
              fontSize: annotation.fontSize,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: rect.width);
        builder.paint(canvas, rect.topLeft);
      }
    }
    if (_stroke.isNotEmpty && page.pageNumber == _page) {
      final paint = Paint()
        ..color = const Color(0xFF0F7A5A)
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final path = Path();
      final first = PageCoords.pdfToPage(_stroke.first, pageRect, page);
      path.moveTo(first.dx, first.dy);
      for (final point in _stroke.skip(1)) {
        final local = PageCoords.pdfToPage(point, pageRect, page);
        path.lineTo(local.dx, local.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final selecting =
        _tool == ReaderTool.highlight || _tool == ReaderTool.underline;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave() && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_doc.name, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(
              tooltip: t.searchInDocument,
              onPressed: () => setState(() => _searchOpen = !_searchOpen),
              icon: const PdfFreeIcon(PdfFreeIcons.search),
            ),
            IconButton(
              tooltip: t.bookmark,
              onPressed: () async {
                await _recents.upsert(
                  _doc.copyWith(
                    bookmarkedPage: _page,
                    page: _page,
                    pageCount: _pageCount,
                  ),
                );
              },
              icon: PdfFreeIcon(
                PdfFreeIcons.bookmark,
                color: _doc.bookmarkedPage == _page
                    ? theme.colorScheme.primary
                    : null,
              ),
            ),
            IconButton(
              tooltip: t.nightMode,
              onPressed: () => setState(() => _night = !_night),
              icon: const PdfFreeIcon(PdfFreeIcons.night),
            ),
            IconButton(
              tooltip: t.undo,
              onPressed: _undo.isEmpty
                  ? null
                  : () {
                      _redo.add(List.of(_annotations));
                      setState(() {
                        _annotations
                          ..clear()
                          ..addAll(_undo.removeLast());
                        _dirty = true;
                      });
                    },
              icon: const PdfFreeIcon(PdfFreeIcons.undo),
            ),
            IconButton(
              tooltip: t.redo,
              onPressed: _redo.isEmpty
                  ? null
                  : () {
                      _undo.add(List.of(_annotations));
                      setState(() {
                        _annotations
                          ..clear()
                          ..addAll(_redo.removeLast());
                        _dirty = true;
                      });
                    },
              icon: const PdfFreeIcon(PdfFreeIcons.redo),
            ),
            IconButton(
              tooltip: t.save,
              onPressed: _saving ? null : _save,
              icon: const PdfFreeIcon(PdfFreeIcons.save),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'share') _share();
                if (value == 'print') _print();
                if (value == 'underline') {
                  setState(() => _tool = ReaderTool.underline);
                }
                if (value == 'eraser') {
                  setState(() => _tool = ReaderTool.eraser);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'share', child: Text(t.share)),
                PopupMenuItem(value: 'print', child: Text(t.print)),
                PopupMenuItem(value: 'underline', child: Text(t.underline)),
                PopupMenuItem(value: 'eraser', child: Text(t.eraser)),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            if (_searchOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(hintText: t.searchHint),
                        onSubmitted: (value) =>
                            _searcher?.startTextSearch(value),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _searcher?.goToPrevMatch(),
                      icon: const Icon(Icons.keyboard_arrow_up),
                    ),
                    IconButton(
                      onPressed: () => _searcher?.goToNextMatch(),
                      icon: const Icon(Icons.keyboard_arrow_down),
                    ),
                  ],
                ),
              ),
            if (selecting)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton(
                  onPressed: () => _applyMarkup(
                    _tool == ReaderTool.underline
                        ? MarkupStyle.underline
                        : MarkupStyle.highlight,
                  ),
                  child: Text(t.applyMark),
                ),
              ),
            Expanded(
              child: PdfViewer.file(
                _doc.path,
                key: ValueKey(_viewerEpoch),
                controller: _controller,
                initialPageNumber: _page,
                params: PdfViewerParams(
                  backgroundColor: theme.colorScheme.surface,
                  darkMode: _night ? const PdfDarkModeSettings() : null,
                  matchTextColor: const Color(0x66FFD44A),
                  activeMatchTextColor: const Color(0xFFFFD44A),
                  textSelectionParams: PdfTextSelectionParams(enabled: selecting),
                  pagePaintCallbacks: [
                    if (_searcher != null) _searcher!.pageTextMatchPaintCallback,
                    _paintAnnotations,
                  ],
                  onViewerReady: (document, controller) {
                    _searcher?.dispose();
                    _searcher = PdfTextSearcher(controller)..addListener(() {
                      if (mounted) setState(() {});
                    });
                    setState(() {
                      _pageCount = document.pages.length;
                      _page = controller.pageNumber ?? _page;
                    });
                    unawaited(_persistProgress());
                  },
                  onPageChanged: (page) {
                    if (page == null) return;
                    setState(() => _page = page);
                  },
                  pageOverlaysBuilder: (context, pageRect, page) {
                    if (_tool == ReaderTool.pan || selecting) {
                      return const [];
                    }
                    return [
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (details) {
                            final point = PageCoords.toPdf(
                              details.localPosition,
                              pageRect.size,
                              page,
                            );
                            if (_tool == ReaderTool.text) {
                              _addTextAt(page.pageNumber, point);
                            } else if (_tool == ReaderTool.eraser) {
                              _eraseAt(page.pageNumber, point);
                            } else if (_tool == ReaderTool.signature) {
                              _placeSignature(page.pageNumber, point);
                            }
                          },
                          onPanStart: _tool == ReaderTool.draw
                              ? (details) {
                                  setState(() {
                                    _page = page.pageNumber;
                                    _stroke = [
                                      PageCoords.toPdf(
                                        details.localPosition,
                                        pageRect.size,
                                        page,
                                      ),
                                    ];
                                  });
                                }
                              : null,
                          onPanUpdate: _tool == ReaderTool.draw
                              ? (details) {
                                  setState(() {
                                    _stroke.add(
                                      PageCoords.toPdf(
                                        details.localPosition,
                                        pageRect.size,
                                        page,
                                      ),
                                    );
                                  });
                                }
                              : null,
                          onPanEnd: _tool == ReaderTool.draw
                              ? (_) {
                                  if (_stroke.length > 1) {
                                    _addAnnotation(
                                      InkAnnotation(
                                        pageNumber: page.pageNumber,
                                        color: const Color(0xFF0F7A5A),
                                        width: 2.4,
                                        strokes: [_stroke],
                                      ),
                                    );
                                  }
                                  setState(() => _stroke = []);
                                }
                              : null,
                        ),
                      ),
                    ];
                  },
                  errorBannerBuilder: (context, error, stackTrace, documentRef) {
                    return Center(child: Text(t.openFailed));
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(t.pageProgress(_page, _pageCount)),
            ),
            SafeArea(
              top: false,
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                height: 64,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _ToolButton(
                      icon: PdfFreeIcons.highlight,
                      label: t.highlight,
                      selected: _tool == ReaderTool.highlight,
                      highlight: true,
                      onTap: () => setState(() {
                        _tool = _tool == ReaderTool.highlight
                            ? ReaderTool.pan
                            : ReaderTool.highlight;
                      }),
                    ),
                    _ToolButton(
                      icon: PdfFreeIcons.draw,
                      label: t.draw,
                      selected: _tool == ReaderTool.draw,
                      onTap: () => setState(() {
                        _tool = _tool == ReaderTool.draw
                            ? ReaderTool.pan
                            : ReaderTool.draw;
                      }),
                    ),
                    _ToolButton(
                      icon: PdfFreeIcons.text,
                      label: t.text,
                      selected: _tool == ReaderTool.text,
                      onTap: () => setState(() {
                        _tool = _tool == ReaderTool.text
                            ? ReaderTool.pan
                            : ReaderTool.text;
                      }),
                    ),
                    _ToolButton(
                      icon: PdfFreeIcons.signature,
                      label: t.signature,
                      selected: _tool == ReaderTool.signature,
                      onTap: _captureSignature,
                    ),
                    _ToolButton(
                      icon: PdfFreeIcons.pages,
                      label: t.pages,
                      selected: false,
                      onTap: _openPages,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.highlight = false,
  });

  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final selectedColor =
        highlight ? const Color(0xFFFFD44A) : Theme.of(context).colorScheme.primaryContainer;
    return IconButton(
      tooltip: label,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: selected ? selectedColor : Colors.transparent,
        foregroundColor: selected && highlight
            ? const Color(0xFF14201C)
            : Theme.of(context).colorScheme.onSurface,
      ),
      icon: PdfFreeIcon(
        icon,
        color: selected && highlight ? const Color(0xFF14201C) : null,
      ),
    );
  }
}
