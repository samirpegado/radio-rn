import 'dart:ui';

import 'package:pdfrx/pdfrx.dart';

class PageCoords {
  static PdfPoint toPdf(Offset local, Size pageSize, PdfPage page) {
    final x = (local.dx / pageSize.width) * page.width;
    final y = page.height - (local.dy / pageSize.height) * page.height;
    return PdfPoint(x, y);
  }

  static Offset pdfToPage(PdfPoint point, Rect pageRect, PdfPage page) {
    return Offset(
      pageRect.left + (point.x / page.width) * pageRect.width,
      pageRect.top + ((page.height - point.y) / page.height) * pageRect.height,
    );
  }

  static Rect pdfRectToPage(PdfRect rect, Rect pageRect, PdfPage page) {
    final topLeft = pdfToPage(PdfPoint(rect.left, rect.top), pageRect, page);
    final bottomRight =
        pdfToPage(PdfPoint(rect.right, rect.bottom), pageRect, page);
    return Rect.fromPoints(topLeft, bottomRight);
  }

  static bool hits(PdfRect bounds, PdfPoint point, {double pad = 8}) {
    return point.x >= bounds.left - pad &&
        point.x <= bounds.right + pad &&
        point.y >= bounds.bottom - pad &&
        point.y <= bounds.top + pad;
  }
}
