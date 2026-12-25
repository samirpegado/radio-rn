import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appName.
  ///
  /// In pt, this message translates to:
  /// **'PDF Livre'**
  String get appName;

  /// No description provided for @searchFiles.
  ///
  /// In pt, this message translates to:
  /// **'Buscar arquivos'**
  String get searchFiles;

  /// No description provided for @recent.
  ///
  /// In pt, this message translates to:
  /// **'Recentes'**
  String get recent;

  /// No description provided for @openPdf.
  ///
  /// In pt, this message translates to:
  /// **'Abrir PDF'**
  String get openPdf;

  /// No description provided for @settings.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @donate.
  ///
  /// In pt, this message translates to:
  /// **'Doação'**
  String get donate;

  /// No description provided for @donateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apoie o PDF Livre'**
  String get donateTitle;

  /// No description provided for @donateBody.
  ///
  /// In pt, this message translates to:
  /// **'O PDF Livre não tem anúncios. Se ele ajuda você, doe o valor que quiser por Pix.'**
  String get donateBody;

  /// No description provided for @donateNote.
  ///
  /// In pt, this message translates to:
  /// **'A doação é voluntária e não libera nenhum recurso.'**
  String get donateNote;

  /// No description provided for @pixKeyLabel.
  ///
  /// In pt, this message translates to:
  /// **'Chave Pix (CNPJ)'**
  String get pixKeyLabel;

  /// No description provided for @copyPix.
  ///
  /// In pt, this message translates to:
  /// **'Copiar chave Pix'**
  String get copyPix;

  /// No description provided for @pixCopied.
  ///
  /// In pt, this message translates to:
  /// **'Chave Pix copiada'**
  String get pixCopied;

  /// No description provided for @customTitle.
  ///
  /// In pt, this message translates to:
  /// **'Precisa de um software sob medida?'**
  String get customTitle;

  /// No description provided for @contactUs.
  ///
  /// In pt, this message translates to:
  /// **'Entre em contato'**
  String get contactUs;

  /// No description provided for @emailCopied.
  ///
  /// In pt, this message translates to:
  /// **'E-mail copiado'**
  String get emailCopied;

  /// No description provided for @emailSubject.
  ///
  /// In pt, this message translates to:
  /// **'Software sob medida'**
  String get emailSubject;

  /// No description provided for @emptyRecents.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum PDF recente. Toque em Abrir PDF para começar.'**
  String get emptyRecents;

  /// No description provided for @noSearchResults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum arquivo encontrado.'**
  String get noSearchResults;

  /// No description provided for @pageProgress.
  ///
  /// In pt, this message translates to:
  /// **'Página {current} de {total}'**
  String pageProgress(int current, int total);

  /// No description provided for @pageCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} páginas'**
  String pageCount(int count);

  /// No description provided for @today.
  ///
  /// In pt, this message translates to:
  /// **'hoje'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In pt, this message translates to:
  /// **'ontem'**
  String get yesterday;

  /// No description provided for @favorite.
  ///
  /// In pt, this message translates to:
  /// **'Favorito'**
  String get favorite;

  /// No description provided for @unfavorite.
  ///
  /// In pt, this message translates to:
  /// **'Remover dos favoritos'**
  String get unfavorite;

  /// No description provided for @removeRecent.
  ///
  /// In pt, this message translates to:
  /// **'Remover dos recentes'**
  String get removeRecent;

  /// No description provided for @openFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir este PDF.'**
  String get openFailed;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In pt, this message translates to:
  /// **'PDF salvo'**
  String get saved;

  /// No description provided for @saveFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar o PDF.'**
  String get saveFailed;

  /// No description provided for @share.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get share;

  /// No description provided for @print.
  ///
  /// In pt, this message translates to:
  /// **'Imprimir'**
  String get print;

  /// No description provided for @searchInDocument.
  ///
  /// In pt, this message translates to:
  /// **'Buscar no documento'**
  String get searchInDocument;

  /// No description provided for @searchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar texto'**
  String get searchHint;

  /// No description provided for @noMatches.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum resultado'**
  String get noMatches;

  /// No description provided for @highlight.
  ///
  /// In pt, this message translates to:
  /// **'Grifar'**
  String get highlight;

  /// No description provided for @underline.
  ///
  /// In pt, this message translates to:
  /// **'Sublinhar'**
  String get underline;

  /// No description provided for @draw.
  ///
  /// In pt, this message translates to:
  /// **'Desenhar'**
  String get draw;

  /// No description provided for @text.
  ///
  /// In pt, this message translates to:
  /// **'Texto'**
  String get text;

  /// No description provided for @signature.
  ///
  /// In pt, this message translates to:
  /// **'Assinar'**
  String get signature;

  /// No description provided for @eraser.
  ///
  /// In pt, this message translates to:
  /// **'Borracha'**
  String get eraser;

  /// No description provided for @undo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In pt, this message translates to:
  /// **'Refazer'**
  String get redo;

  /// No description provided for @pages.
  ///
  /// In pt, this message translates to:
  /// **'Páginas'**
  String get pages;

  /// No description provided for @nightMode.
  ///
  /// In pt, this message translates to:
  /// **'Modo noite'**
  String get nightMode;

  /// No description provided for @rotatePage.
  ///
  /// In pt, this message translates to:
  /// **'Girar página'**
  String get rotatePage;

  /// No description provided for @deletePage.
  ///
  /// In pt, this message translates to:
  /// **'Excluir página'**
  String get deletePage;

  /// No description provided for @deletePageConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir esta página do PDF?'**
  String get deletePageConfirm;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get delete;

  /// No description provided for @applyMark.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar'**
  String get applyMark;

  /// No description provided for @selectTextFirst.
  ///
  /// In pt, this message translates to:
  /// **'Selecione o texto e toque em Aplicar.'**
  String get selectTextFirst;

  /// No description provided for @addText.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar texto'**
  String get addText;

  /// No description provided for @textHint.
  ///
  /// In pt, this message translates to:
  /// **'Digite o texto'**
  String get textHint;

  /// No description provided for @add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get add;

  /// No description provided for @signHere.
  ///
  /// In pt, this message translates to:
  /// **'Desenhe sua assinatura'**
  String get signHere;

  /// No description provided for @clear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get clear;

  /// No description provided for @placeSignature.
  ///
  /// In pt, this message translates to:
  /// **'Toque na página para posicionar a assinatura.'**
  String get placeSignature;

  /// No description provided for @bookmark.
  ///
  /// In pt, this message translates to:
  /// **'Marcador'**
  String get bookmark;

  /// No description provided for @unsavedChanges.
  ///
  /// In pt, this message translates to:
  /// **'Há alterações não salvas. Sair mesmo assim?'**
  String get unsavedChanges;

  /// No description provided for @leave.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get leave;

  /// No description provided for @lastPage.
  ///
  /// In pt, this message translates to:
  /// **'Não é possível excluir a única página.'**
  String get lastPage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
