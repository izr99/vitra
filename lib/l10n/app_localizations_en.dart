// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'VITRA';

  @override
  String get appSubtitle => 'Light PDF viewer & editor';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonSave => 'Save';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonPrint => 'Print';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRotate => 'Rotate';

  @override
  String get commonDone => 'Done';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonPage => 'Page';

  @override
  String get commonPages => 'Pages';

  @override
  String get viewContinuous => 'Continuous';

  @override
  String get viewSinglePage => 'Single page';

  @override
  String get viewTwoPages => 'Two pages';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get zoomReset => 'Fit page';

  @override
  String get fitWidth => 'Fit width';

  @override
  String get fitPage => 'Fit page';

  @override
  String get rotateView => 'Rotate view';

  @override
  String get nextPage => 'Next page';

  @override
  String get previousPage => 'Previous page';

  @override
  String pageIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String get searchPlaceholder => 'Search in document…';

  @override
  String get searchPrevious => 'Previous match';

  @override
  String get searchNext => 'Next match';

  @override
  String get searchNoResults => 'No matches';

  @override
  String searchCount(int index, int count) {
    return '$index of $count';
  }

  @override
  String get searchSearching => 'Searching…';

  @override
  String get searchClose => 'Close search';

  @override
  String get searchHint => 'Find in document (Ctrl+F)';

  @override
  String get goToPageTitle => 'Go to page';

  @override
  String get goToPageLabel => 'Page number';

  @override
  String get goToPageAction => 'Go';

  @override
  String get panelThumbnails => 'Thumbnails';

  @override
  String get panelOutline => 'Outline';

  @override
  String get panelMarkup => 'Markup';

  @override
  String get panelSettings => 'Settings';

  @override
  String get collapsePanel => 'Collapse panel';

  @override
  String get expandPanel => 'Expand panel';

  @override
  String get noOutline => 'This document has no outline';

  @override
  String get outlineLoading => 'Loading outline…';

  @override
  String get dragToReorder => 'Drag to reorder pages';

  @override
  String get rotatePageRight => 'Rotate page 90°';

  @override
  String get rotatePageLeft => 'Rotate page -90°';

  @override
  String get deletePage => 'Delete page';

  @override
  String deletePageConfirm(int page) {
    return 'Delete page $page from this document?';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageSpanish => 'Spanish';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsReader => 'Reading';

  @override
  String get nightMode => 'Night reading mode';

  @override
  String get nightModeHint =>
      'Inverts page colors on screen only; the saved file and printing stay untouched.';

  @override
  String get settingsModeSection => 'Application';

  @override
  String get modeInstalled => 'Installed';

  @override
  String get modePortable => 'Portable';

  @override
  String get dataFolder => 'Data folder';

  @override
  String get portableHint =>
      'Portable mode: all settings and files live next to the executable. Nothing is written to %APPDATA% or the registry.';

  @override
  String get installedHint =>
      'Settings and files are stored in the standard user folder.';

  @override
  String get settingsVersion => 'Version';

  @override
  String get writeErrorWarning =>
      'The data folder is read-only; changes will not persist.';

  @override
  String get shortcutsSection => 'Keyboard shortcuts';

  @override
  String get homeDropTitle => 'Drop a PDF here';

  @override
  String get homeDropSubtitle => 'or choose a file to start reading';

  @override
  String get homeBrowseFiles => 'Open PDF…';

  @override
  String get homeRecent => 'Recent files';

  @override
  String get homeNoRecents => 'Your recent documents will appear here';

  @override
  String recentLastPage(int page) {
    return 'Page $page';
  }

  @override
  String get recentRemove => 'Remove from list';

  @override
  String get homeDropHint =>
      'Drag & drop supported · Multiple documents as tabs';

  @override
  String get errorOpenFailed => 'The document could not be opened.';

  @override
  String get errorDamaged =>
      'The PDF file is damaged or has an invalid format.';

  @override
  String get errorPasswordTitle => 'Password required';

  @override
  String get errorPasswordMessage =>
      'This document is protected. Enter the password to open it.';

  @override
  String get errorPasswordHint => 'Document password';

  @override
  String get errorFileNotFound => 'The file was moved or deleted.';

  @override
  String get errorWriteFailed =>
      'The file could not be saved. Check folder permissions.';

  @override
  String get errorSaveFailed => 'The document could not be saved.';

  @override
  String get errorReadOnly =>
      'The folder is read-only. Copy the app to a writable folder to keep changes.';

  @override
  String get confirmCloseTitle => 'Save changes?';

  @override
  String confirmCloseBody(String file) {
    return '“$file” has unsaved changes. Do you want to save them before closing?';
  }

  @override
  String get confirmCloseSave => 'Save';

  @override
  String get confirmCloseDiscard => 'Don\'t save';

  @override
  String get savedDone => 'Changes saved';

  @override
  String get tabClose => 'Close tab';

  @override
  String get tabDirtyTooltip => 'Unsaved changes';

  @override
  String get tabCloseOthers => 'Close other tabs';

  @override
  String get markupHighlight => 'Highlighter';

  @override
  String get markupUnderline => 'Underline';

  @override
  String get markupStrike => 'Strikethrough';

  @override
  String get markupErase => 'Erase mark';

  @override
  String get markupColorYellow => 'Yellow';

  @override
  String get markupColorGreen => 'Green';

  @override
  String get markupColorPink => 'Pink';

  @override
  String get markupColorBlue => 'Blue';

  @override
  String get markupToolHint =>
      'Drag over the text to mark it. Click a mark to select it.';

  @override
  String get editFreeText => 'Text';

  @override
  String get editInk => 'Draw';

  @override
  String get editNote => 'Sticky note';

  @override
  String get editSignature => 'Signature';

  @override
  String get signatureTitle => 'Draw your signature';

  @override
  String get signatureClear => 'Clear';

  @override
  String get signatureInsert => 'Insert signature';

  @override
  String get signatureSaved => 'Signature saved for reuse';

  @override
  String get notePlaceholder => 'Write a note…';

  @override
  String get textPlaceholder => 'Write here…';

  @override
  String get formFillHint => 'This document contains fillable form fields.';

  @override
  String get rotatePagesDone => 'Pages rotated';

  @override
  String get pageDeleted => 'Page deleted';

  @override
  String get pagesReordered => 'Pages reordered';

  @override
  String get presentationEnter => 'Presentation mode';

  @override
  String get presentationExitHint => 'Press Esc or F11 to exit';

  @override
  String get printDocument => 'Print document';

  @override
  String get documentProperties => 'Document';

  @override
  String get fileSizeLabel => 'Size';

  @override
  String get createdLabel => 'Created';

  @override
  String get modifiedLabel => 'Modified';

  @override
  String get shortcutsOpen => 'Open file';

  @override
  String get shortcutsSave => 'Save changes';

  @override
  String get shortcutsSaveCopy => 'Save a copy';

  @override
  String get shortcutsCloseTab => 'Close tab';

  @override
  String get shortcutsNextTab => 'Next tab';

  @override
  String get shortcutsSearch => 'Search';

  @override
  String get shortcutsGoToPage => 'Go to page';

  @override
  String get shortcutsUndo => 'Undo';

  @override
  String get shortcutsRedo => 'Redo';

  @override
  String get shortcutsPrint => 'Print';

  @override
  String get shortcutsPresentation => 'Presentation mode';

  @override
  String get shortcutsZoom => 'Zoom';
}
