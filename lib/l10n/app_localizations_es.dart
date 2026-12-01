// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'VITRA';

  @override
  String get appSubtitle => 'Visor y editor ligero de PDF';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonOpen => 'Abrir';

  @override
  String get commonPrint => 'Imprimir';

  @override
  String get commonCopy => 'Copiar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonRotate => 'Rotar';

  @override
  String get commonDone => 'Hecho';

  @override
  String get commonYes => 'Sí';

  @override
  String get commonNo => 'No';

  @override
  String get commonPage => 'Página';

  @override
  String get commonPages => 'Páginas';

  @override
  String get viewContinuous => 'Continuo';

  @override
  String get viewSinglePage => 'Una página';

  @override
  String get viewTwoPages => 'Dos páginas';

  @override
  String get zoomIn => 'Acercar';

  @override
  String get zoomOut => 'Alejar';

  @override
  String get zoomReset => 'Ajustar a página';

  @override
  String get fitWidth => 'Ajustar al ancho';

  @override
  String get fitPage => 'Ajustar a la página';

  @override
  String get rotateView => 'Rotar vista';

  @override
  String get nextPage => 'Página siguiente';

  @override
  String get previousPage => 'Página anterior';

  @override
  String pageIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String get searchPlaceholder => 'Buscar en el documento…';

  @override
  String get searchPrevious => 'Resultado anterior';

  @override
  String get searchNext => 'Resultado siguiente';

  @override
  String get searchNoResults => 'Sin resultados';

  @override
  String searchCount(int index, int count) {
    return '$index de $count';
  }

  @override
  String get searchSearching => 'Buscando…';

  @override
  String get searchClose => 'Cerrar búsqueda';

  @override
  String get searchHint => 'Buscar en el documento (Ctrl+F)';

  @override
  String get goToPageTitle => 'Ir a página';

  @override
  String get goToPageLabel => 'Número de página';

  @override
  String get goToPageAction => 'Ir';

  @override
  String get panelThumbnails => 'Miniaturas';

  @override
  String get panelOutline => 'Índice';

  @override
  String get panelMarkup => 'Marcado';

  @override
  String get panelSettings => 'Ajustes';

  @override
  String get collapsePanel => 'Colapsar panel';

  @override
  String get expandPanel => 'Expandir panel';

  @override
  String get noOutline => 'Este documento no tiene índice';

  @override
  String get outlineLoading => 'Cargando índice…';

  @override
  String get dragToReorder => 'Arrastra para reordenar páginas';

  @override
  String get rotatePageRight => 'Rotar página 90°';

  @override
  String get rotatePageLeft => 'Rotar página -90°';

  @override
  String get deletePage => 'Eliminar página';

  @override
  String deletePageConfirm(int page) {
    return '¿Eliminar la página $page de este documento?';
  }

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'Inglés';

  @override
  String get settingsReader => 'Lectura';

  @override
  String get nightMode => 'Modo noche de lectura';

  @override
  String get nightModeHint =>
      'Invierte los colores de las páginas solo en pantalla; el archivo guardado y la impresión no cambian.';

  @override
  String get settingsModeSection => 'Aplicación';

  @override
  String get modeInstalled => 'Instalado';

  @override
  String get modePortable => 'Portable';

  @override
  String get dataFolder => 'Carpeta de datos';

  @override
  String get portableHint =>
      'Modo portable: todos los ajustes y archivos viven junto al ejecutable. No se escribe en %APPDATA% ni en el Registro.';

  @override
  String get installedHint =>
      'Los ajustes y archivos se guardan en la carpeta estándar del usuario.';

  @override
  String get settingsVersion => 'Versión';

  @override
  String get writeErrorWarning =>
      'La carpeta de datos es de solo lectura; los cambios no se conservarán.';

  @override
  String get shortcutsSection => 'Atajos de teclado';

  @override
  String get homeDropTitle => 'Suelta un PDF aquí';

  @override
  String get homeDropSubtitle => 'o elige un archivo para empezar a leer';

  @override
  String get homeBrowseFiles => 'Abrir PDF…';

  @override
  String get homeRecent => 'Archivos recientes';

  @override
  String get homeNoRecents => 'Tus documentos recientes aparecerán aquí';

  @override
  String recentLastPage(int page) {
    return 'Página $page';
  }

  @override
  String get recentRemove => 'Quitar de la lista';

  @override
  String get homeDropHint =>
      'Arrastrar y soltar compatible · Varios documentos como pestañas';

  @override
  String get errorOpenFailed => 'No se pudo abrir el documento.';

  @override
  String get errorDamaged =>
      'El archivo PDF está dañado o tiene un formato no válido.';

  @override
  String get errorPasswordTitle => 'Contraseña requerida';

  @override
  String get errorPasswordMessage =>
      'Este documento está protegido. Escribe la contraseña para abrirlo.';

  @override
  String get errorPasswordHint => 'Contraseña del documento';

  @override
  String get errorFileNotFound => 'El archivo fue movido o eliminado.';

  @override
  String get errorWriteFailed =>
      'No se pudo guardar el archivo. Revisa los permisos de la carpeta.';

  @override
  String get errorSaveFailed => 'No se pudo guardar el documento.';

  @override
  String get errorReadOnly =>
      'La carpeta es de solo lectura. Copia la app a una carpeta con permisos de escritura para conservar los cambios.';

  @override
  String get confirmCloseTitle => '¿Guardar cambios?';

  @override
  String confirmCloseBody(String file) {
    return '“$file” tiene cambios sin guardar. ¿Quieres guardarlos antes de cerrar?';
  }

  @override
  String get confirmCloseSave => 'Guardar';

  @override
  String get confirmCloseDiscard => 'No guardar';

  @override
  String get savedDone => 'Cambios guardados';

  @override
  String get tabClose => 'Cerrar pestaña';

  @override
  String get tabDirtyTooltip => 'Cambios sin guardar';

  @override
  String get tabCloseOthers => 'Cerrar las demás pestañas';

  @override
  String get markupHighlight => 'Resaltador';

  @override
  String get markupUnderline => 'Subrayado';

  @override
  String get markupStrike => 'Tachado';

  @override
  String get markupErase => 'Borrar marca';

  @override
  String get markupColorYellow => 'Amarillo';

  @override
  String get markupColorGreen => 'Verde';

  @override
  String get markupColorPink => 'Rosa';

  @override
  String get markupColorBlue => 'Azul';

  @override
  String get markupToolHint =>
      'Arrastra sobre el texto para marcarlo. Haz clic en una marca para seleccionarla.';

  @override
  String get editFreeText => 'Texto';

  @override
  String get editInk => 'Dibujo';

  @override
  String get editNote => 'Nota adhesiva';

  @override
  String get editSignature => 'Firma';

  @override
  String get signatureTitle => 'Dibuja tu firma';

  @override
  String get signatureClear => 'Borrar';

  @override
  String get signatureInsert => 'Insertar firma';

  @override
  String get signatureSaved => 'Firma guardada para reutilizar';

  @override
  String get notePlaceholder => 'Escribe una nota…';

  @override
  String get textPlaceholder => 'Escribe aquí…';

  @override
  String get formFillHint =>
      'Este documento contiene campos de formulario rellenables.';

  @override
  String get rotatePagesDone => 'Páginas rotadas';

  @override
  String get pageDeleted => 'Página eliminada';

  @override
  String get pagesReordered => 'Páginas reordenadas';

  @override
  String get presentationEnter => 'Modo presentación';

  @override
  String get presentationExitHint => 'Pulsa Esc o F11 para salir';

  @override
  String get printDocument => 'Imprimir documento';

  @override
  String get documentProperties => 'Documento';

  @override
  String get fileSizeLabel => 'Tamaño';

  @override
  String get createdLabel => 'Creado';

  @override
  String get modifiedLabel => 'Modificado';

  @override
  String get shortcutsOpen => 'Abrir archivo';

  @override
  String get shortcutsSave => 'Guardar cambios';

  @override
  String get shortcutsSaveCopy => 'Guardar una copia';

  @override
  String get shortcutsCloseTab => 'Cerrar pestaña';

  @override
  String get shortcutsNextTab => 'Pestaña siguiente';

  @override
  String get shortcutsSearch => 'Buscar';

  @override
  String get shortcutsGoToPage => 'Ir a página';

  @override
  String get shortcutsUndo => 'Deshacer';

  @override
  String get shortcutsRedo => 'Rehacer';

  @override
  String get shortcutsPrint => 'Imprimir';

  @override
  String get shortcutsPresentation => 'Modo presentación';

  @override
  String get shortcutsZoom => 'Zoom';
}
