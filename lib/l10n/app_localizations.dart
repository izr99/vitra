import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'VITRA'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Light PDF viewer & editor'**
  String get appSubtitle;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get commonOpen;

  /// No description provided for @commonPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get commonPrint;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get commonRotate;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get commonPage;

  /// No description provided for @commonPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get commonPages;

  /// No description provided for @viewContinuous.
  ///
  /// In en, this message translates to:
  /// **'Continuous'**
  String get viewContinuous;

  /// No description provided for @viewSinglePage.
  ///
  /// In en, this message translates to:
  /// **'Single page'**
  String get viewSinglePage;

  /// No description provided for @viewTwoPages.
  ///
  /// In en, this message translates to:
  /// **'Two pages'**
  String get viewTwoPages;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @zoomReset.
  ///
  /// In en, this message translates to:
  /// **'Fit page'**
  String get zoomReset;

  /// No description provided for @fitWidth.
  ///
  /// In en, this message translates to:
  /// **'Fit width'**
  String get fitWidth;

  /// No description provided for @fitPage.
  ///
  /// In en, this message translates to:
  /// **'Fit page'**
  String get fitPage;

  /// No description provided for @rotateView.
  ///
  /// In en, this message translates to:
  /// **'Rotate view'**
  String get rotateView;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @pageIndicator.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String pageIndicator(int current, int total);

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search in document…'**
  String get searchPlaceholder;

  /// No description provided for @searchPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get searchPrevious;

  /// No description provided for @searchNext.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get searchNext;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get searchNoResults;

  /// No description provided for @searchCount.
  ///
  /// In en, this message translates to:
  /// **'{index} of {count}'**
  String searchCount(int index, int count);

  /// No description provided for @searchSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searchSearching;

  /// No description provided for @searchClose.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get searchClose;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Find in document (Ctrl+F)'**
  String get searchHint;

  /// No description provided for @goToPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get goToPageTitle;

  /// No description provided for @goToPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page number'**
  String get goToPageLabel;

  /// No description provided for @goToPageAction.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get goToPageAction;

  /// No description provided for @panelThumbnails.
  ///
  /// In en, this message translates to:
  /// **'Thumbnails'**
  String get panelThumbnails;

  /// No description provided for @panelOutline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get panelOutline;

  /// No description provided for @panelMarkup.
  ///
  /// In en, this message translates to:
  /// **'Markup'**
  String get panelMarkup;

  /// No description provided for @panelSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get panelSettings;

  /// No description provided for @collapsePanel.
  ///
  /// In en, this message translates to:
  /// **'Collapse panel'**
  String get collapsePanel;

  /// No description provided for @expandPanel.
  ///
  /// In en, this message translates to:
  /// **'Expand panel'**
  String get expandPanel;

  /// No description provided for @noOutline.
  ///
  /// In en, this message translates to:
  /// **'This document has no outline'**
  String get noOutline;

  /// No description provided for @outlineLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading outline…'**
  String get outlineLoading;

  /// No description provided for @dragToReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder pages'**
  String get dragToReorder;

  /// No description provided for @rotatePageRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate page 90°'**
  String get rotatePageRight;

  /// No description provided for @rotatePageLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate page -90°'**
  String get rotatePageLeft;

  /// No description provided for @deletePage.
  ///
  /// In en, this message translates to:
  /// **'Delete page'**
  String get deletePage;

  /// No description provided for @deletePageConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete page {page} from this document?'**
  String deletePageConfirm(int page);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsReader.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get settingsReader;

  /// No description provided for @nightMode.
  ///
  /// In en, this message translates to:
  /// **'Night reading mode'**
  String get nightMode;

  /// No description provided for @nightModeHint.
  ///
  /// In en, this message translates to:
  /// **'Inverts page colors on screen only; the saved file and printing stay untouched.'**
  String get nightModeHint;

  /// No description provided for @settingsModeSection.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get settingsModeSection;

  /// No description provided for @modeInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get modeInstalled;

  /// No description provided for @modePortable.
  ///
  /// In en, this message translates to:
  /// **'Portable'**
  String get modePortable;

  /// No description provided for @dataFolder.
  ///
  /// In en, this message translates to:
  /// **'Data folder'**
  String get dataFolder;

  /// No description provided for @portableHint.
  ///
  /// In en, this message translates to:
  /// **'Portable mode: all settings and files live next to the executable. Nothing is written to %APPDATA% or the registry.'**
  String get portableHint;

  /// No description provided for @installedHint.
  ///
  /// In en, this message translates to:
  /// **'Settings and files are stored in the standard user folder.'**
  String get installedHint;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @writeErrorWarning.
  ///
  /// In en, this message translates to:
  /// **'The data folder is read-only; changes will not persist.'**
  String get writeErrorWarning;

  /// No description provided for @shortcutsSection.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get shortcutsSection;

  /// No description provided for @homeDropTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop a PDF here'**
  String get homeDropTitle;

  /// No description provided for @homeDropSubtitle.
  ///
  /// In en, this message translates to:
  /// **'or choose a file to start reading'**
  String get homeDropSubtitle;

  /// No description provided for @homeBrowseFiles.
  ///
  /// In en, this message translates to:
  /// **'Open PDF…'**
  String get homeBrowseFiles;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent files'**
  String get homeRecent;

  /// No description provided for @homeNoRecents.
  ///
  /// In en, this message translates to:
  /// **'Your recent documents will appear here'**
  String get homeNoRecents;

  /// No description provided for @recentLastPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String recentLastPage(int page);

  /// No description provided for @recentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get recentRemove;

  /// No description provided for @homeDropHint.
  ///
  /// In en, this message translates to:
  /// **'Drag & drop supported · Multiple documents as tabs'**
  String get homeDropHint;

  /// No description provided for @errorOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The document could not be opened.'**
  String get errorOpenFailed;

  /// No description provided for @errorDamaged.
  ///
  /// In en, this message translates to:
  /// **'The PDF file is damaged or has an invalid format.'**
  String get errorDamaged;

  /// No description provided for @errorPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password required'**
  String get errorPasswordTitle;

  /// No description provided for @errorPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'This document is protected. Enter the password to open it.'**
  String get errorPasswordMessage;

  /// No description provided for @errorPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Document password'**
  String get errorPasswordHint;

  /// No description provided for @errorFileNotFound.
  ///
  /// In en, this message translates to:
  /// **'The file was moved or deleted.'**
  String get errorFileNotFound;

  /// No description provided for @errorWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved. Check folder permissions.'**
  String get errorWriteFailed;

  /// No description provided for @errorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The document could not be saved.'**
  String get errorSaveFailed;

  /// No description provided for @errorReadOnly.
  ///
  /// In en, this message translates to:
  /// **'The folder is read-only. Copy the app to a writable folder to keep changes.'**
  String get errorReadOnly;

  /// No description provided for @confirmCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Save changes?'**
  String get confirmCloseTitle;

  /// No description provided for @confirmCloseBody.
  ///
  /// In en, this message translates to:
  /// **'“{file}” has unsaved changes. Do you want to save them before closing?'**
  String confirmCloseBody(String file);

  /// No description provided for @confirmCloseSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get confirmCloseSave;

  /// No description provided for @confirmCloseDiscard.
  ///
  /// In en, this message translates to:
  /// **'Don\'t save'**
  String get confirmCloseDiscard;

  /// No description provided for @savedDone.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get savedDone;

  /// No description provided for @tabClose.
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get tabClose;

  /// No description provided for @tabDirtyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get tabDirtyTooltip;

  /// No description provided for @tabCloseOthers.
  ///
  /// In en, this message translates to:
  /// **'Close other tabs'**
  String get tabCloseOthers;

  /// No description provided for @markupHighlight.
  ///
  /// In en, this message translates to:
  /// **'Highlighter'**
  String get markupHighlight;

  /// No description provided for @markupUnderline.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get markupUnderline;

  /// No description provided for @markupStrike.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get markupStrike;

  /// No description provided for @markupErase.
  ///
  /// In en, this message translates to:
  /// **'Erase mark'**
  String get markupErase;

  /// No description provided for @markupColorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get markupColorYellow;

  /// No description provided for @markupColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get markupColorGreen;

  /// No description provided for @markupColorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get markupColorPink;

  /// No description provided for @markupColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get markupColorBlue;

  /// No description provided for @markupToolHint.
  ///
  /// In en, this message translates to:
  /// **'Drag over the text to mark it. Click a mark to select it.'**
  String get markupToolHint;

  /// No description provided for @editFreeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get editFreeText;

  /// No description provided for @editInk.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get editInk;

  /// No description provided for @editNote.
  ///
  /// In en, this message translates to:
  /// **'Sticky note'**
  String get editNote;

  /// No description provided for @editSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get editSignature;

  /// No description provided for @signatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Draw your signature'**
  String get signatureTitle;

  /// No description provided for @signatureClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get signatureClear;

  /// No description provided for @signatureInsert.
  ///
  /// In en, this message translates to:
  /// **'Insert signature'**
  String get signatureInsert;

  /// No description provided for @signatureSaved.
  ///
  /// In en, this message translates to:
  /// **'Signature saved for reuse'**
  String get signatureSaved;

  /// No description provided for @notePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write a note…'**
  String get notePlaceholder;

  /// No description provided for @textPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write here…'**
  String get textPlaceholder;

  /// No description provided for @formFillHint.
  ///
  /// In en, this message translates to:
  /// **'This document contains fillable form fields.'**
  String get formFillHint;

  /// No description provided for @rotatePagesDone.
  ///
  /// In en, this message translates to:
  /// **'Pages rotated'**
  String get rotatePagesDone;

  /// No description provided for @pageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Page deleted'**
  String get pageDeleted;

  /// No description provided for @pagesReordered.
  ///
  /// In en, this message translates to:
  /// **'Pages reordered'**
  String get pagesReordered;

  /// No description provided for @presentationEnter.
  ///
  /// In en, this message translates to:
  /// **'Presentation mode'**
  String get presentationEnter;

  /// No description provided for @presentationExitHint.
  ///
  /// In en, this message translates to:
  /// **'Press Esc or F11 to exit'**
  String get presentationExitHint;

  /// No description provided for @printDocument.
  ///
  /// In en, this message translates to:
  /// **'Print document'**
  String get printDocument;

  /// No description provided for @documentProperties.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get documentProperties;

  /// No description provided for @fileSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get fileSizeLabel;

  /// No description provided for @createdLabel.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get createdLabel;

  /// No description provided for @modifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get modifiedLabel;

  /// No description provided for @shortcutsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get shortcutsOpen;

  /// No description provided for @shortcutsSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get shortcutsSave;

  /// No description provided for @shortcutsSaveCopy.
  ///
  /// In en, this message translates to:
  /// **'Save a copy'**
  String get shortcutsSaveCopy;

  /// No description provided for @shortcutsCloseTab.
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get shortcutsCloseTab;

  /// No description provided for @shortcutsNextTab.
  ///
  /// In en, this message translates to:
  /// **'Next tab'**
  String get shortcutsNextTab;

  /// No description provided for @shortcutsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get shortcutsSearch;

  /// No description provided for @shortcutsGoToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get shortcutsGoToPage;

  /// No description provided for @shortcutsUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get shortcutsUndo;

  /// No description provided for @shortcutsRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get shortcutsRedo;

  /// No description provided for @shortcutsPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get shortcutsPrint;

  /// No description provided for @shortcutsPresentation.
  ///
  /// In en, this message translates to:
  /// **'Presentation mode'**
  String get shortcutsPresentation;

  /// No description provided for @shortcutsZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get shortcutsZoom;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
