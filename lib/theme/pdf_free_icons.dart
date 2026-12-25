import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Uso: PdfFreeIcon(PdfFreeIcons.highlight)
class PdfFreeIcons {
  static const _p = 'assets/icons';
  static const heart = '$_p/heart.svg';
  static const language = '$_p/language.svg';
  static const open = '$_p/open.svg';
  static const file = '$_p/file.svg';
  static const recent = '$_p/recent.svg';
  static const favorite = '$_p/favorite.svg';
  static const search = '$_p/search.svg';
  static const highlight = '$_p/highlight.svg';
  static const underline = '$_p/underline.svg';
  static const draw = '$_p/draw.svg';
  static const text = '$_p/text.svg';
  static const signature = '$_p/signature.svg';
  static const eraser = '$_p/eraser.svg';
  static const undo = '$_p/undo.svg';
  static const redo = '$_p/redo.svg';
  static const pages = '$_p/pages.svg';
  static const bookmark = '$_p/bookmark.svg';
  static const night = '$_p/night.svg';
  static const share = '$_p/share.svg';
  static const save = '$_p/save.svg';
  static const print = '$_p/print.svg';
  static const rotate = '$_p/rotate.svg';
  static const deletePage = '$_p/delete.svg';
  static const settings = '$_p/settings.svg';
}

class PdfFreeIcon extends StatelessWidget {
  const PdfFreeIcon(this.asset, {super.key, this.size, this.color, this.semanticLabel});
  final String asset;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    return SvgPicture.asset(
      asset,
      width: s,
      height: s,
      semanticsLabel: semanticLabel,
      colorFilter: ColorFilter.mode(
          color ?? theme.color ?? Theme.of(context).colorScheme.onSurface,
          BlendMode.srcIn),
    );
  }
}
