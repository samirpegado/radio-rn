// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'PDF Free';

  @override
  String get searchFiles => 'Search files';

  @override
  String get recent => 'Recent';

  @override
  String get openPdf => 'Open PDF';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get donate => 'Donate';

  @override
  String get donateTitle => 'Support PDF Free';

  @override
  String get donateBody =>
      'PDF Free has no ads. If it helps you, donate any amount via Pix (Brazilian instant payment).';

  @override
  String get donateNote =>
      'Donations are voluntary and do not unlock any features.';

  @override
  String get pixKeyLabel => 'Pix key (company tax ID)';

  @override
  String get copyPix => 'Copy Pix key';

  @override
  String get pixCopied => 'Pix key copied';

  @override
  String get customTitle => 'Need custom software?';

  @override
  String get contactUs => 'Get in touch';

  @override
  String get emailCopied => 'Email copied';

  @override
  String get emailSubject => 'Custom software';

  @override
  String get emptyRecents => 'No recent PDFs yet. Tap Open PDF to start.';

  @override
  String get noSearchResults => 'No files found.';

  @override
  String pageProgress(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String pageCount(int count) {
    return '$count pages';
  }

  @override
  String get today => 'today';

  @override
  String get yesterday => 'yesterday';

  @override
  String get favorite => 'Favorite';

  @override
  String get unfavorite => 'Remove favorite';

  @override
  String get removeRecent => 'Remove from recents';

  @override
  String get openFailed => 'Could not open this PDF.';

  @override
  String get save => 'Save';

  @override
  String get saved => 'PDF saved';

  @override
  String get saveFailed => 'Could not save the PDF.';

  @override
  String get share => 'Share';

  @override
  String get print => 'Print';

  @override
  String get searchInDocument => 'Search in document';

  @override
  String get searchHint => 'Search text';

  @override
  String get noMatches => 'No matches';

  @override
  String get highlight => 'Highlight';

  @override
  String get underline => 'Underline';

  @override
  String get draw => 'Draw';

  @override
  String get text => 'Text';

  @override
  String get signature => 'Sign';

  @override
  String get eraser => 'Eraser';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get pages => 'Pages';

  @override
  String get nightMode => 'Night mode';

  @override
  String get rotatePage => 'Rotate page';

  @override
  String get deletePage => 'Delete page';

  @override
  String get deletePageConfirm => 'Delete this page from the PDF?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get applyMark => 'Apply';

  @override
  String get selectTextFirst => 'Select text, then tap Apply.';

  @override
  String get addText => 'Add text';

  @override
  String get textHint => 'Type text';

  @override
  String get add => 'Add';

  @override
  String get signHere => 'Draw your signature';

  @override
  String get clear => 'Clear';

  @override
  String get placeSignature => 'Tap the page to place the signature.';

  @override
  String get bookmark => 'Bookmark';

  @override
  String get unsavedChanges => 'You have unsaved changes. Leave anyway?';

  @override
  String get leave => 'Leave';

  @override
  String get lastPage => 'The only page cannot be deleted.';
}
