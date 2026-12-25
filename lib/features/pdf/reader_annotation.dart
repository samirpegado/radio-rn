import 'package:material_ui/material_ui.dart';
import 'package:paperlet/paperlet.dart';
import 'package:pdfrx/pdfrx.dart';

enum ReaderTool { pan, highlight, underline, draw, text, signature, eraser }

class ReaderAnnotation {
  const ReaderAnnotation({
    required this.id,
    required this.annotation,
  });

  final String id;
  final PaperletAnnotation annotation;

  int get pageNumber => annotation.pageNumber;
  PdfRect get bounds => annotation.bounds;
}

PaperletAnnotation highlightFromRange(
  PdfPageTextRange range, {
  required MarkupStyle style,
}) {
  return HighlightAnnotation(
    pageNumber: range.pageNumber,
    color: style == MarkupStyle.highlight
        ? const Color(0x99FFD44A)
        : const Color(0xFF0F7A5A),
    rect: range.bounds,
    style: style,
  );
}
