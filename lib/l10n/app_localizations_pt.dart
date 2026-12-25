// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'PDF Livre';

  @override
  String get searchFiles => 'Buscar arquivos';

  @override
  String get recent => 'Recentes';

  @override
  String get openPdf => 'Abrir PDF';

  @override
  String get settings => 'Ajustes';

  @override
  String get language => 'Idioma';

  @override
  String get donate => 'Doação';

  @override
  String get donateTitle => 'Apoie o PDF Livre';

  @override
  String get donateBody =>
      'O PDF Livre não tem anúncios. Se ele ajuda você, doe o valor que quiser por Pix.';

  @override
  String get donateNote => 'A doação é voluntária e não libera nenhum recurso.';

  @override
  String get pixKeyLabel => 'Chave Pix (CNPJ)';

  @override
  String get copyPix => 'Copiar chave Pix';

  @override
  String get pixCopied => 'Chave Pix copiada';

  @override
  String get customTitle => 'Precisa de um software sob medida?';

  @override
  String get contactUs => 'Entre em contato';

  @override
  String get emailCopied => 'E-mail copiado';

  @override
  String get emailSubject => 'Software sob medida';

  @override
  String get emptyRecents =>
      'Nenhum PDF recente. Toque em Abrir PDF para começar.';

  @override
  String get noSearchResults => 'Nenhum arquivo encontrado.';

  @override
  String pageProgress(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String pageCount(int count) {
    return '$count páginas';
  }

  @override
  String get today => 'hoje';

  @override
  String get yesterday => 'ontem';

  @override
  String get favorite => 'Favorito';

  @override
  String get unfavorite => 'Remover dos favoritos';

  @override
  String get removeRecent => 'Remover dos recentes';

  @override
  String get openFailed => 'Não foi possível abrir este PDF.';

  @override
  String get save => 'Salvar';

  @override
  String get saved => 'PDF salvo';

  @override
  String get saveFailed => 'Não foi possível salvar o PDF.';

  @override
  String get share => 'Compartilhar';

  @override
  String get print => 'Imprimir';

  @override
  String get searchInDocument => 'Buscar no documento';

  @override
  String get searchHint => 'Buscar texto';

  @override
  String get noMatches => 'Nenhum resultado';

  @override
  String get highlight => 'Grifar';

  @override
  String get underline => 'Sublinhar';

  @override
  String get draw => 'Desenhar';

  @override
  String get text => 'Texto';

  @override
  String get signature => 'Assinar';

  @override
  String get eraser => 'Borracha';

  @override
  String get undo => 'Desfazer';

  @override
  String get redo => 'Refazer';

  @override
  String get pages => 'Páginas';

  @override
  String get nightMode => 'Modo noite';

  @override
  String get rotatePage => 'Girar página';

  @override
  String get deletePage => 'Excluir página';

  @override
  String get deletePageConfirm => 'Excluir esta página do PDF?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Excluir';

  @override
  String get applyMark => 'Aplicar';

  @override
  String get selectTextFirst => 'Selecione o texto e toque em Aplicar.';

  @override
  String get addText => 'Adicionar texto';

  @override
  String get textHint => 'Digite o texto';

  @override
  String get add => 'Adicionar';

  @override
  String get signHere => 'Desenhe sua assinatura';

  @override
  String get clear => 'Limpar';

  @override
  String get placeSignature => 'Toque na página para posicionar a assinatura.';

  @override
  String get bookmark => 'Marcador';

  @override
  String get unsavedChanges => 'Há alterações não salvas. Sair mesmo assim?';

  @override
  String get leave => 'Sair';

  @override
  String get lastPage => 'Não é possível excluir a única página.';
}
