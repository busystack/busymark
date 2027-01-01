// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment, deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_et.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('et'),
    Locale('fa'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nb'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ru'),
    Locale('tr'),
    Locale('uk'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'CN'),
  ];

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @addBookmark.
  ///
  /// In en, this message translates to:
  /// **'Add Bookmark'**
  String get addBookmark;

  /// Label for New Bookmark List in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'New Bookmark List'**
  String get bookmarkListNew;

  /// Label for Edit Bookmark in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'Edit Bookmark'**
  String get bookmarkEdit;

  /// Label for Bookmark list in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'Bookmark list'**
  String get bookmarkList;

  /// Label for Default bookmark list in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'Default bookmark list'**
  String get bookmarkDefault;

  /// Label for General in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get bookmarkGeneral;

  /// Label for Description (optional) in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get bookmarkDescription;

  /// Label for Add in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addAction;

  /// Validation error for a duplicate bookmark list name.
  ///
  /// In en, this message translates to:
  /// **'A list with this name already exists.'**
  String get bookmarkNameConflict;

  /// Bookmark destination line number.
  ///
  /// In en, this message translates to:
  /// **'Line {line}'**
  String bookmarkLine(int line);

  /// Label for Name in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get resourceName;

  /// Label for Refresh in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshAction;

  /// Label for Move up in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// Label for Move down in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// Label for Unresolved in resource and bookmark controls.
  ///
  /// In en, this message translates to:
  /// **'Unresolved'**
  String get unresolved;

  /// No description provided for @bookmarkPosition.
  ///
  /// In en, this message translates to:
  /// **'Bookmark Position'**
  String get bookmarkPosition;

  /// No description provided for @bookmarkSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as Default'**
  String get bookmarkSetDefault;

  /// Navigate to the destination of a bookmark.
  ///
  /// In en, this message translates to:
  /// **'Go to Bookmark'**
  String get bookmarkGoTo;

  /// Title of the bookmark indicator details dialog.
  ///
  /// In en, this message translates to:
  /// **'Bookmark Details'**
  String get bookmarkDetails;

  /// Label for the date and time the bookmark was added.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get bookmarkCreated;

  /// Label for the last edit of the bookmark.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get bookmarkUpdated;

  /// Shown for a bookmark timestamp missing from an older catalog.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get bookmarkDateUnknown;

  /// Kind of destination for a bookmark.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get bookmarkTarget;

  /// Edit the selected item.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @bookmarkChange.
  ///
  /// In en, this message translates to:
  /// **'Change Target'**
  String get bookmarkChange;

  /// No description provided for @bookmarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove Bookmark'**
  String get bookmarkRemove;

  /// No description provided for @bookmarkRemoveMissing.
  ///
  /// In en, this message translates to:
  /// **'Remove Missing Bookmarks'**
  String get bookmarkRemoveMissing;

  /// No description provided for @bookmarkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get bookmarkUnavailable;

  /// No description provided for @bookmarkCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy to List'**
  String get bookmarkCopy;

  /// No description provided for @bookmarkFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not update bookmarks.'**
  String get bookmarkFailure;

  /// No description provided for @bookmarkAdded.
  ///
  /// In en, this message translates to:
  /// **'Bookmark added'**
  String get bookmarkAdded;

  /// No description provided for @bookmarkSearch.
  ///
  /// In en, this message translates to:
  /// **'Search Bookmarks'**
  String get bookmarkSearch;

  /// No description provided for @clipboardView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get clipboardView;

  /// No description provided for @clipboardAddExisting.
  ///
  /// In en, this message translates to:
  /// **'Add to Existing'**
  String get clipboardAddExisting;

  /// No description provided for @clipboardMarkdownFile.
  ///
  /// In en, this message translates to:
  /// **'Markdown File'**
  String get clipboardMarkdownFile;

  /// No description provided for @clipboardNote.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud Note'**
  String get clipboardNote;

  /// No description provided for @clipboardTopic.
  ///
  /// In en, this message translates to:
  /// **'Writerside Topic'**
  String get clipboardTopic;

  /// No description provided for @clipboardProject.
  ///
  /// In en, this message translates to:
  /// **'Writerside Project'**
  String get clipboardProject;

  /// No description provided for @clipboardCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy to Clipboard'**
  String get clipboardCopy;

  /// No description provided for @clipboardRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from History'**
  String get clipboardRemove;

  /// No description provided for @clipboardPosition.
  ///
  /// In en, this message translates to:
  /// **'Insertion position'**
  String get clipboardPosition;

  /// No description provided for @clipboardBeginning.
  ///
  /// In en, this message translates to:
  /// **'Beginning'**
  String get clipboardBeginning;

  /// No description provided for @clipboardEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get clipboardEnd;

  /// No description provided for @clipboardBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse…'**
  String get clipboardBrowse;

  /// No description provided for @searchClipboard.
  ///
  /// In en, this message translates to:
  /// **'Search Clipboard History'**
  String get searchClipboard;

  /// No description provided for @saveAsEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Save As…'**
  String get saveAsEllipsis;

  /// No description provided for @shortcutSaveAsDescription.
  ///
  /// In en, this message translates to:
  /// **'Save the current Markdown document to a new location'**
  String get shortcutSaveAsDescription;

  /// No description provided for @documentSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get documentSaved;

  /// No description provided for @documentModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get documentModified;

  /// No description provided for @documentSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get documentSaving;

  /// No description provided for @documentNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get documentNotSaved;

  /// No description provided for @documentSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed'**
  String get documentSaveFailed;

  /// No description provided for @documentSaveConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict'**
  String get documentSaveConflict;

  /// No description provided for @documentFileMissing.
  ///
  /// In en, this message translates to:
  /// **'File missing'**
  String get documentFileMissing;

  /// No description provided for @documentSaveUnverified.
  ///
  /// In en, this message translates to:
  /// **'File status unknown'**
  String get documentSaveUnverified;

  /// No description provided for @documentSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'Saved locally'**
  String get documentSavedLocally;

  /// No description provided for @documentSyncPending.
  ///
  /// In en, this message translates to:
  /// **'Sync pending'**
  String get documentSyncPending;

  /// No description provided for @documentSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get documentSyncFailed;

  /// No description provided for @saveAsSeparateMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Choose a separate Markdown file that is not already open.'**
  String get saveAsSeparateMarkdown;

  /// No description provided for @notesNewFromRetainedText.
  ///
  /// In en, this message translates to:
  /// **'New note from retained text'**
  String get notesNewFromRetainedText;

  /// No description provided for @notesAccountThrottled.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud requested a pause. Wait before starting sign-in again.'**
  String get notesAccountThrottled;

  /// No description provided for @notesSettingsRefreshing.
  ///
  /// In en, this message translates to:
  /// **'Refreshing Notes after the acknowledged settings update'**
  String get notesSettingsRefreshing;

  /// No description provided for @notesExportOperationFailed.
  ///
  /// In en, this message translates to:
  /// **'The export failed before publication. Check the source and destination, then export again.'**
  String get notesExportOperationFailed;

  /// No description provided for @notesRecoveryCreatedNotOpened.
  ///
  /// In en, this message translates to:
  /// **'The recovered note was saved. Opening it failed. Resolve pending editor or property changes, then open this existing note.'**
  String get notesRecoveryCreatedNotOpened;

  /// No description provided for @notesSettingsPendingNotes.
  ///
  /// In en, this message translates to:
  /// **'Pending notes, conflicts, or uncertain creations block this collection change. Open Notes and synchronize or review them, then retry this retained settings draft.'**
  String get notesSettingsPendingNotes;

  /// No description provided for @notesSettingsPendingAttachments.
  ///
  /// In en, this message translates to:
  /// **'Pending attachment operations block this collection change. Open Notes and review the attachments, then retry this retained settings draft.'**
  String get notesSettingsPendingAttachments;

  /// No description provided for @notesAccountServerAddress.
  ///
  /// In en, this message translates to:
  /// **'Use the canonical HTTPS address of your Nextcloud server, then start sign-in again. The address or redirect could not be verified.'**
  String get notesAccountServerAddress;

  /// No description provided for @notesAccountUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Notes is unavailable or its API is unsupported. Enable Nextcloud Notes with API major version 1, minor version 4 or later.'**
  String get notesAccountUnsupported;

  /// No description provided for @notesAccountAuthorizeAgain.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud rejected the credentials. Authorize this account again or reconnect.'**
  String get notesAccountAuthorizeAgain;

  /// No description provided for @notesAccountCheckForbidden.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud denied the Notes capability check. Ask the server administrator to allow it, then try again.'**
  String get notesAccountCheckForbidden;

  /// No description provided for @notesAccountMalformed.
  ///
  /// In en, this message translates to:
  /// **'The Nextcloud response could not be verified. Check the server installation, then start sign-in again.'**
  String get notesAccountMalformed;

  /// No description provided for @notesAccountTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign-in timed out. Start sign-in again and complete authorization in your browser.'**
  String get notesAccountTimedOut;

  /// No description provided for @notesAccountBrowserUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The system browser could not open. Check your default browser, then start sign-in again.'**
  String get notesAccountBrowserUnavailable;

  /// No description provided for @notesAccountNetwork.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not reach Nextcloud. Check your connection and the server, then try signing in again.'**
  String get notesAccountNetwork;

  /// No description provided for @notesAccountRejected.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud rejected the capability request. Check server access with your administrator, then try again.'**
  String get notesAccountRejected;

  /// No description provided for @notesAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not complete account setup. Try signing in again.'**
  String get notesAccountFailed;

  /// No description provided for @notesTransferSourceChanged.
  ///
  /// In en, this message translates to:
  /// **'The source changed after review. Review the current file or capture a new snapshot before retrying.'**
  String get notesTransferSourceChanged;

  /// No description provided for @notesTransferUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The source could not be read. Check access to the file or folder, then review it again.'**
  String get notesTransferUnreadable;

  /// No description provided for @notesTransferInvalidSnapshot.
  ///
  /// In en, this message translates to:
  /// **'The snapshot is invalid or unsupported. Choose a valid BusyMark Notes snapshot or Markdown source.'**
  String get notesTransferInvalidSnapshot;

  /// No description provided for @notesTransferMediaLimit.
  ///
  /// In en, this message translates to:
  /// **'Media exceeds the import size limit. Reduce the affected item\'s media before reviewing it again.'**
  String get notesTransferMediaLimit;

  /// No description provided for @notesTransferUnsafeSource.
  ///
  /// In en, this message translates to:
  /// **'The source contains an unsafe path. Choose files within the selected source folder and review again.'**
  String get notesTransferUnsafeSource;

  /// No description provided for @notesTransferDestination.
  ///
  /// In en, this message translates to:
  /// **'The export could not be written. Check access and free space at the destination, then export again.'**
  String get notesTransferDestination;

  /// No description provided for @notesTransferOperationFailed.
  ///
  /// In en, this message translates to:
  /// **'The transfer could not finish. Review the affected items and try again. Earlier imported items remain saved.'**
  String get notesTransferOperationFailed;

  /// No description provided for @notesExportPublishedWithOmissions.
  ///
  /// In en, this message translates to:
  /// **'Export available with omissions'**
  String get notesExportPublishedWithOmissions;

  /// No description provided for @notesBatchUnchanged.
  ///
  /// In en, this message translates to:
  /// **'The requested values were already set.'**
  String get notesBatchUnchanged;

  /// No description provided for @notesBatchReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This note is read-only. Protected properties cannot change; Favorite is still permitted.'**
  String get notesBatchReadOnly;

  /// No description provided for @notesBatchReviewChanged.
  ///
  /// In en, this message translates to:
  /// **'This note changed after review. Review its current state before applying this action again.'**
  String get notesBatchReviewChanged;

  /// No description provided for @notesBatchMissing.
  ///
  /// In en, this message translates to:
  /// **'This note is no longer available. Refresh the list and review the targets again.'**
  String get notesBatchMissing;

  /// No description provided for @notesBatchStorage.
  ///
  /// In en, this message translates to:
  /// **'The local save failed. Check local storage and retry this item; successful items remain saved.'**
  String get notesBatchStorage;

  /// No description provided for @notesBatchDeleteHelp.
  ///
  /// In en, this message translates to:
  /// **'BusyMark checks and deletes each note individually. Existing server notes require a connection.'**
  String get notesBatchDeleteHelp;

  /// No description provided for @notesBatchDeleteHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not capture Local History. The note was kept.'**
  String get notesBatchDeleteHistoryFailed;

  /// No description provided for @notesBatchDeleteUncertain.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud did not confirm deletion. Refresh and review this note before trying again.'**
  String get notesBatchDeleteUncertain;

  /// No description provided for @notesRemoteReviewChanged.
  ///
  /// In en, this message translates to:
  /// **'The server note changed. Your merge draft is retained. Review the updated comparison and choose how to resolve it again.'**
  String get notesRemoteReviewChanged;

  /// No description provided for @notesReviewRemote.
  ///
  /// In en, this message translates to:
  /// **'I have reviewed the current server version'**
  String get notesReviewRemote;

  /// No description provided for @wsModuleCapsNotPublished.
  ///
  /// In en, this message translates to:
  /// **'Module capitalization is not published.'**
  String get wsModuleCapsNotPublished;

  /// Opens the existing instance-specific and TOC title workflow, separate from the default title.
  ///
  /// In en, this message translates to:
  /// **'Instance and TOC titles…'**
  String get wsTitleOverridesAction;

  /// Compact property-specific publishing limitation; full explanation remains in contextual help.
  ///
  /// In en, this message translates to:
  /// **'Not published by this builder.'**
  String get wsHeadingNotPublished;

  /// Pinned-builder limitation shown in the existing instance/TOC title workflow.
  ///
  /// In en, this message translates to:
  /// **'The pinned builder does not publish instance title overrides in Markdown topics. Existing markup is preserved; inspect it in Source.'**
  String get wsMarkdownInstanceTitleLimitation;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Topic ID'**
  String get wsTopicIdentity;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Element anchor'**
  String get wsElementAnchor;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Heading text'**
  String get wsHeadingText;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Default title'**
  String get wsDefaultTitle;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Topic navigation'**
  String get wsTopicNavigation;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Heading attributes'**
  String get wsHeadingOptions;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Document settings'**
  String get wsDocumentOptions;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Authored settings present'**
  String get wsSettingsPresent;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Overrides the published heading title; the heading text remains unchanged.'**
  String get wsTitleOverrideExplanation;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Treat variable text literally'**
  String get wsIgnoreVariables;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'When enabled, variable-looking text is not substituted.'**
  String get wsIgnoreVariablesExplanation;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Help instances'**
  String get wsInstanceSelection;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Select help outputs with names, groups, lists, exclusions, or expressions.'**
  String get wsInstanceExplanation;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Filter reusable content by criteria; this does not select a help instance.'**
  String get wsFilterExplanation;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Context help ID'**
  String get wsContextHelp;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Capitalization'**
  String get wsCapitalization;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Library topic'**
  String get wsLibraryTopic;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Last modified'**
  String get wsLastModified;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'No topic H1 is authored. Add the topic heading in Source.'**
  String get wsMissingTopicHeading;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'The first H1 owns the topic title. Later H1s are separate headings.'**
  String get wsMultipleTopicHeadings;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'The authored root id differs from the filename-derived Topic ID. Use Rename topic file or inspect Source.'**
  String get wsTopicIdentityMismatch;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Unsupported authored attributes are preserved. Inspect them in Source.'**
  String get wsUnsupportedProperties;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'Generated anchor; setting a value authors an override.'**
  String get wsGeneratedAnchor;

  /// Writerside inspector source ownership, applicability, or field explanation.
  ///
  /// In en, this message translates to:
  /// **'The pinned builder does not publish topic H1 attributes: inline attributes render literally and separate-line attributes are ignored. These belong to the heading, not the XML root.'**
  String get wsHeadingBuilderLimitation;

  /// Document tab context menu action that closes every other document and comparison tab while retaining this document.
  ///
  /// In en, this message translates to:
  /// **'Close other tabs'**
  String get closeOtherTabs;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Topic from Template...'**
  String get tocTopicFromTemplate;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Save as Template'**
  String get tocSaveAsTemplate;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Create Topic from Template'**
  String get tocTemplateDialog;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'File and Code Templates'**
  String get tocTemplatesEditor;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Edit templates...'**
  String get tocEditTemplates;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Create custom template...'**
  String get tocCreateCustomTemplate;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Template created'**
  String get tocTemplateCreated;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get tocTemplateDefault;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get tocTemplateCustom;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Filename:'**
  String get tocTemplateFilename;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Markdown (.md)'**
  String get tocTemplateMarkdown;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'XML (.topic)'**
  String get tocTemplateXml;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Internal'**
  String get tocTemplatesInternal;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get tocTemplateUnnamed;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'New template...'**
  String get tocTemplateNew;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Name:'**
  String get tocTemplateName;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Extension:'**
  String get tocTemplateExtension;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Could not load templates. Existing templates have not been changed.'**
  String get tocTemplateLoadError;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Could not save templates. Your edits are still available here.'**
  String get tocTemplateSaveError;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Templates changed in another window. Cancel and reopen the editor before editing again.'**
  String get tocTemplateConflict;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'A template with this name and extension already exists.'**
  String get tocTemplateDuplicateName;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Format:'**
  String get tocTemplateFormat;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get tocTemplateReset;

  /// Writerside template dialog or user-template storage feedback.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get tocTemplateRetry;

  /// Compact removal confirmation title; counts selected elements, not promoted descendants.
  ///
  /// In en, this message translates to:
  /// **'Remove {count} TOC Elements'**
  String tocRemoveElementsDialog(int count);

  /// Original compact group/multiple TOC removal explanation.
  ///
  /// In en, this message translates to:
  /// **'The source files associated with these TOC elements won\'t be deleted.'**
  String get tocRemoveElementsRetainFiles;

  /// No description provided for @tocOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get tocOk;

  /// No description provided for @tocSelectExistingTopic.
  ///
  /// In en, this message translates to:
  /// **'Select Topic to Add to the Current Instance'**
  String get tocSelectExistingTopic;

  /// No description provided for @tocGroupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get tocGroupName;

  /// No description provided for @tocMoveLineUp.
  ///
  /// In en, this message translates to:
  /// **'Move Line Up'**
  String get tocMoveLineUp;

  /// No description provided for @tocMoveLineDown.
  ///
  /// In en, this message translates to:
  /// **'Move Line Down'**
  String get tocMoveLineDown;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Empty MD Topic'**
  String get tocEmptyMdTopic;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Empty XML Topic'**
  String get tocEmptyXmlTopic;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Copy Special'**
  String get tocCopySpecial;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Topic File Name \'{name}\''**
  String tocCopyFileName(String name);

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Topic File Path'**
  String get tocCopyFilePath;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Topic Title \'{title}\''**
  String tocCopyTopicTitle(String title);

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'TOC Element ID \'{id}\''**
  String tocCopyElementId(String id);

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Topic File Name'**
  String get tocCopyFileNameUnavailable;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Topic Title'**
  String get tocCopyTopicTitleUnavailable;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'TOC Element ID'**
  String get tocCopyElementIdUnavailable;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Edit Title...'**
  String get tocEditTitleAction;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Edit Title'**
  String get tocEditTitleDialog;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Remove TOC Element'**
  String get tocRemoveElementAction;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Set as Home Page'**
  String get tocSetHomePage;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Go to TOC Element in \'{fileName}\''**
  String tocGoToElement(String fileName);

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Synchronize TOC and Editor'**
  String get tocSynchronize;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Empty Group'**
  String get tocEmptyGroupAction;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'New Empty Group'**
  String get tocNewEmptyGroup;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get tocGroupAction;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'New Group'**
  String get tocNewGroup;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Sort Child Topics Alphabetically'**
  String get tocSortChildren;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Link Topic Files to TOC...'**
  String get tocLinkTopicFiles;

  /// Action and dialog title for importing selected Markdown files as topics into an existing Writerside instance.
  ///
  /// In en, this message translates to:
  /// **'Add Local Markdown Files'**
  String get addLocalMarkdownFiles;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'TOC title:'**
  String get tocTitleField;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Topic title:'**
  String get tocTopicTitleField;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Advanced Settings'**
  String get tocAdvancedSettings;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Title for \'{instanceId}\':'**
  String tocInstanceTitleField(String instanceId);

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'TOC-only title:'**
  String get tocOnlyTitleField;

  /// Visible inheritance explanation below the instance-specific title field.
  ///
  /// In en, this message translates to:
  /// **'Used for the current instance only. By default, inherited from topic title.'**
  String get tocInstanceTitleExplanation;

  /// Visible TOC-only title inheritance explanation, followed by the documentation link.
  ///
  /// In en, this message translates to:
  /// **'Used in TOC only. By default, inherited from the topic title or instance-specific title if set. Titles are explained'**
  String get tocOnlyTitleExplanation;

  /// Link following the title explanation, opening Writerside's title documentation.
  ///
  /// In en, this message translates to:
  /// **'here'**
  String get tocTitleDocumentationLink;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get tocFindUsages;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Refactor'**
  String get tocRefactorMenu;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Safe Delete'**
  String get tocSafeDelete;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get tocDuplicate;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Topic Filename:'**
  String get tocDuplicateFilename;

  /// Writerside Table of Contents command or dialog text.
  ///
  /// In en, this message translates to:
  /// **'Duplicate Topic'**
  String get tocDuplicateDialog;

  /// PDF-specific title-page settings group.
  ///
  /// In en, this message translates to:
  /// **'Title page'**
  String get pdfTitlePage;

  /// Toggle for a generated PDF title page, disabled by default.
  ///
  /// In en, this message translates to:
  /// **'Include title page'**
  String get pdfIncludeTitlePage;

  /// Explains that a PDF title page always suppresses running text and its visible number.
  ///
  /// In en, this message translates to:
  /// **'This page has no running header, footer, or visible page number.'**
  String get pdfTitlePageNote;

  /// Required plain-text title for the current PDF export's title page.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get pdfTitlePageTitle;

  /// Optional plain-text title-page subtitle; may contain multiple lines.
  ///
  /// In en, this message translates to:
  /// **'Subtitle'**
  String get pdfTitlePageSubtitle;

  /// Optional author display text on the current PDF title page.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get pdfTitlePageAuthor;

  /// Optional organization display text on the current PDF title page.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get pdfTitlePageOrganization;

  /// Optional free-form version display text, not the BusyMark application version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get pdfTitlePageVersion;

  /// Optional free-form date display text; no particular date format is required.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get pdfTitlePageDate;

  /// Validation message when the enabled PDF title page has an empty title.
  ///
  /// In en, this message translates to:
  /// **'Enter a title for the title page.'**
  String get pdfTitlePageTitleRequired;

  /// PDF-only explanation that a native table of contents occupies its own section.
  ///
  /// In en, this message translates to:
  /// **'Starts on a separate page and may span multiple pages.'**
  String get pdfTocSectionNote;

  /// Application name.
  ///
  /// In en, this message translates to:
  /// **'BusyMark'**
  String get appTitle;

  /// Short application description.
  ///
  /// In en, this message translates to:
  /// **'Editor for Markdown files and Writerside-compatible documentation projects.'**
  String get appSubtitle;

  /// Menu item and tooltip for the About dialog.
  ///
  /// In en, this message translates to:
  /// **'About BusyMark'**
  String get aboutBusyMark;

  /// Short tagline shown under the app name in the About dialog.
  ///
  /// In en, this message translates to:
  /// **'Workspace for Markdown documents, Nextcloud Notes, and Writerside projects.'**
  String get aboutTagline;

  /// Heading for the app information section in the About dialog.
  ///
  /// In en, this message translates to:
  /// **'App information'**
  String get aboutAppInformation;

  /// Label for the license row in the About dialog.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get aboutLicenseLabel;

  /// Formal license name shown in the About dialog. Keep the legal license name exact.
  ///
  /// In en, this message translates to:
  /// **'Apache License 2.0'**
  String get aboutLicenseName;

  /// Label for the website row in the About dialog.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get aboutWebsite;

  /// Heading for the source code section in the About dialog.
  ///
  /// In en, this message translates to:
  /// **'Source Code'**
  String get aboutSourceCode;

  /// Menu action and dialog title for reporting an issue.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get reportIssue;

  /// Feedback category field label.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get feedbackCategory;

  /// Placeholder for the feedback category selector.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get feedbackChooseCategory;

  /// Feedback category for a problem or bug.
  ///
  /// In en, this message translates to:
  /// **'Problem or bug'**
  String get feedbackCategoryProblem;

  /// Feedback category for a feature request.
  ///
  /// In en, this message translates to:
  /// **'Feature request'**
  String get feedbackCategoryFeature;

  /// Feedback category for a privacy or security concern.
  ///
  /// In en, this message translates to:
  /// **'Privacy or security concern'**
  String get feedbackCategoryPrivacySecurity;

  /// Feedback category for a usability concern.
  ///
  /// In en, this message translates to:
  /// **'Usability concern'**
  String get feedbackCategoryUsability;

  /// Feedback category for other concerns.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackCategoryOther;

  /// Feedback subject field label.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get feedbackSubject;

  /// Detailed feedback message field label.
  ///
  /// In en, this message translates to:
  /// **'Detailed message'**
  String get feedbackMessage;

  /// Optional reply email field label.
  ///
  /// In en, this message translates to:
  /// **'Email address for replies (optional)'**
  String get feedbackReplyEmail;

  /// Checkbox label for optional technical details.
  ///
  /// In en, this message translates to:
  /// **'Include technical details'**
  String get feedbackIncludeTechnicalDetails;

  /// Disclosure explaining exactly which optional technical details are submitted.
  ///
  /// In en, this message translates to:
  /// **'When enabled, this adds only your Linux operating-system version and BusyMark application locale. No logs, files, account data, or other diagnostics are attached.'**
  String get feedbackTechnicalDetailsDisclosure;

  /// Button that submits feedback.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get feedbackSubmit;

  /// Button label while feedback is being submitted.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get feedbackSubmitting;

  /// Validation error for a missing feedback category.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get feedbackCategoryRequired;

  /// Validation error for feedback subject length.
  ///
  /// In en, this message translates to:
  /// **'Subject must be between 3 and 120 characters.'**
  String get feedbackSubjectLength;

  /// Validation error for feedback message length.
  ///
  /// In en, this message translates to:
  /// **'Message must be between 10 and 5,000 characters.'**
  String get feedbackMessageLength;

  /// Validation error for an invalid optional reply email.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address or leave this field empty.'**
  String get feedbackReplyEmailInvalid;

  /// Feedback submission error for a connection failure.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not connect. Check your internet connection and try again.'**
  String get feedbackConnectionFailure;

  /// Feedback submission error for a timeout.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Try again.'**
  String get feedbackTimeoutFailure;

  /// Feedback submission error when the server rate limit is reached.
  ///
  /// In en, this message translates to:
  /// **'Too many reports were sent from this connection. Wait and try again.'**
  String get feedbackRateLimitedFailure;

  /// Feedback submission error when the server rejects invalid request data.
  ///
  /// In en, this message translates to:
  /// **'The server rejected this report. Check the form fields and try again.'**
  String get feedbackRejectedFailure;

  /// Generic feedback submission server error.
  ///
  /// In en, this message translates to:
  /// **'The server could not accept the report. Try again later.'**
  String get feedbackServerFailure;

  /// Success message containing the server reference ID.
  ///
  /// In en, this message translates to:
  /// **'Feedback sent. Reference ID: {id}'**
  String feedbackSuccess(String id);

  /// Settings section title for advanced actions.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// Menu action that stages the selected file or folder in Git.
  ///
  /// In en, this message translates to:
  /// **'Add to Git'**
  String get addToGit;

  /// Settings section title for appearance options.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// Button label that applies a dialog change.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// Tooltip for navigating back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Editing button position option.
  ///
  /// In en, this message translates to:
  /// **'Bottom left'**
  String get bottomLeft;

  /// Editing button position option.
  ///
  /// In en, this message translates to:
  /// **'Bottom right'**
  String get bottomRight;

  /// Cancel button label.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Button label for choosing a file or path.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choose;

  /// File picker confirmation label for choosing a directory.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get chooseLocation;

  /// Copy command label.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// Copies the Editor selection without formatting or Markdown syntax.
  ///
  /// In en, this message translates to:
  /// **'Copy Plain Text'**
  String get copyPlainText;

  /// Shown when Editor copy or cut cannot write the clipboard; cut leaves the document intact.
  ///
  /// In en, this message translates to:
  /// **'Could not copy the selection to the clipboard.'**
  String get clipboardCopyFailed;

  /// Menu action that copies the selected file, folder, or workspace name.
  ///
  /// In en, this message translates to:
  /// **'Copy name'**
  String get copyName;

  /// Menu action that copies a resource name without its path.
  ///
  /// In en, this message translates to:
  /// **'Copy File Name'**
  String get copyFileName;

  /// Menu action that copies the selected file, folder, or workspace path.
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get copyPath;

  /// Create action label.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// Progress label while a project or topic is being created.
  ///
  /// In en, this message translates to:
  /// **'Creating...'**
  String get creating;

  /// Cut command label.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cut;

  /// Outline action that raises a heading section, including descendant headings, by one rank.
  ///
  /// In en, this message translates to:
  /// **'Promote section'**
  String get promoteSection;

  /// Outline action that lowers a heading section, including descendant headings, by one rank.
  ///
  /// In en, this message translates to:
  /// **'Demote section'**
  String get demoteSection;

  /// Outline action that swaps a heading section with its previous sibling section.
  ///
  /// In en, this message translates to:
  /// **'Move section up'**
  String get moveSectionUp;

  /// Outline action that swaps a heading section with its next sibling section.
  ///
  /// In en, this message translates to:
  /// **'Move section down'**
  String get moveSectionDown;

  /// Confirmation title before deleting a Markdown heading section.
  ///
  /// In en, this message translates to:
  /// **'Delete section?'**
  String get confirmDeleteSectionTitle;

  /// Confirmation message before deleting a Markdown heading section.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}” and all content in its section? This cannot be undone.'**
  String confirmDeleteSectionMessage(String name);

  /// Dark theme option.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// Delete command label.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Destructive button that throws away unsaved editor changes. Translate it distinctly from Cancel.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// Editor view label.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get editor;

  /// Generic file kind label.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// Menu action and sidebar title for showing Git history for a single file.
  ///
  /// In en, this message translates to:
  /// **'File History'**
  String get fileHistory;

  /// Folder kind label.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get folder;

  /// Insert button label.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get insert;

  /// Keyboard shortcuts dialog title and menu item.
  ///
  /// In en, this message translates to:
  /// **'Keyboard Shortcuts'**
  String get keyboardShortcuts;

  /// Reason shown for a disabled contextual command.
  ///
  /// In en, this message translates to:
  /// **'Unavailable in the current editor context'**
  String get commandUnavailableInContext;

  /// Light theme option.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// Native header bar main menu tooltip.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get mainMenu;

  /// Command that toggles full-screen window mode.
  ///
  /// In en, this message translates to:
  /// **'Full Screen'**
  String get fullScreen;

  /// Markdown format label.
  ///
  /// In en, this message translates to:
  /// **'Markdown'**
  String get markdown;

  /// Short tooltip for the header button that opens creation options.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newResource;

  /// Open action label.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// Menu action that opens the selected file or folder location in the system file manager.
  ///
  /// In en, this message translates to:
  /// **'Open in Files'**
  String get openInFiles;

  /// Tooltip for the workspace path action menu button.
  ///
  /// In en, this message translates to:
  /// **'Path actions'**
  String get pathActions;

  /// Outline sidebar tab label.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get outline;

  /// Button label for overwriting a changed file.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get overwrite;

  /// Paste command label.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// Reading view label.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get reading;

  /// Action that removes a workspace from the Recent list without deleting its files.
  ///
  /// In en, this message translates to:
  /// **'Remove from Recent'**
  String get removeFromRecent;

  /// Recent workspaces section title.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// Redo command label.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// Save action label.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Search action label and field hint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Select all command label.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// Settings action label.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Source view label.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// Dual content view label (source and reading side by side).
  ///
  /// In en, this message translates to:
  /// **'Dual'**
  String get split;

  /// System theme option.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// Theme setting label.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Application language setting label.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get appLanguage;

  /// Language selector option that follows the operating system locale.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemLanguage;

  /// Language selector option for English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Language selector option for German.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// Language selector option for Dutch.
  ///
  /// In en, this message translates to:
  /// **'Nederlands'**
  String get languageDutch;

  /// Language selector option for Turkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// Language selector option for Italian.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get languageItalian;

  /// Language selector option for Norwegian.
  ///
  /// In en, this message translates to:
  /// **'Norsk bokmål'**
  String get languageNorwegian;

  /// Language selector option for French.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// Language selector option for Russian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// Language selector option for Ukrainian.
  ///
  /// In en, this message translates to:
  /// **'Українська'**
  String get languageUkrainian;

  /// Language selector option for Polish.
  ///
  /// In en, this message translates to:
  /// **'Polski'**
  String get languagePolish;

  /// Language selector option for Spanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// Language selector option for Portuguese.
  ///
  /// In en, this message translates to:
  /// **'Português'**
  String get languagePortuguese;

  /// Language selector option for Arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// Language selector option for Persian.
  ///
  /// In en, this message translates to:
  /// **'فارسی'**
  String get languagePersian;

  /// Language selector option for Hindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// Language selector option for Indonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// Language selector option for Estonian.
  ///
  /// In en, this message translates to:
  /// **'Eesti'**
  String get languageEstonian;

  /// Language selector option for Vietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// Language selector option for Japanese.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// Language selector option for Korean.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get languageKorean;

  /// Language selector option for Simplified Chinese.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get languageSimplifiedChinese;

  /// Keyboard shortcuts label for the sidebar panel toggle.
  ///
  /// In en, this message translates to:
  /// **'Sidebar panel'**
  String get toggleSidebar;

  /// Editing button position option.
  ///
  /// In en, this message translates to:
  /// **'Top left'**
  String get topLeft;

  /// Editing button position option.
  ///
  /// In en, this message translates to:
  /// **'Top right'**
  String get topRight;

  /// Undo command label.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Validate action label.
  ///
  /// In en, this message translates to:
  /// **'Validate'**
  String get validate;

  /// Settings section title for validation options.
  ///
  /// In en, this message translates to:
  /// **'Validation'**
  String get validation;

  /// Native header bar view mode control label.
  ///
  /// In en, this message translates to:
  /// **'View mode'**
  String get viewMode;

  /// Welcome screen label and tooltip.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// Writerside workspace kind label.
  ///
  /// In en, this message translates to:
  /// **'Writerside'**
  String get writerside;

  /// XML format label.
  ///
  /// In en, this message translates to:
  /// **'XML'**
  String get xml;

  /// Native file picker type label for Markdown files.
  ///
  /// In en, this message translates to:
  /// **'Markdown'**
  String get fileTypeMarkdown;

  /// Native file picker type label for images.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get fileTypeImages;

  /// Action label for opening a Markdown file.
  ///
  /// In en, this message translates to:
  /// **'Open Markdown File'**
  String get openMarkdownFile;

  /// Subtitle describing supported Markdown file extensions.
  ///
  /// In en, this message translates to:
  /// **'.md or .markdown'**
  String get markdownFileExtensions;

  /// Action label for opening a folder or Writerside project.
  ///
  /// In en, this message translates to:
  /// **'Open Folder or Writerside Project'**
  String get openFolderOrWritersideProject;

  /// Subtitle describing supported folder workspace types.
  ///
  /// In en, this message translates to:
  /// **'Markdown folder or Writerside-compatible project'**
  String get markdownFolderOrWritersideProject;

  /// Header title when a folder or Writerside workspace has no open editor tab.
  ///
  /// In en, this message translates to:
  /// **'No open file'**
  String get noOpenFile;

  /// Keyboard shortcut description for deleting the selected Files item or removing the selected topic from the table of contents.
  ///
  /// In en, this message translates to:
  /// **'Delete the selected Files item, or remove the selected topic from the table of contents'**
  String get shortcutDeleteTreeItemDescription;

  /// Keyboard shortcut group for general application commands.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get shortcutGroupGeneral;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open Menu'**
  String get openMenu;

  /// No description provided for @newNextcloudNote.
  ///
  /// In en, this message translates to:
  /// **'New Nextcloud Note'**
  String get newNextcloudNote;

  /// Keyboard shortcut label for opening the content creation chooser.
  ///
  /// In en, this message translates to:
  /// **'New Menu'**
  String get shortcutNewDocument;

  /// Keyboard shortcut description for creating Markdown files or Writerside projects.
  ///
  /// In en, this message translates to:
  /// **'Show the menu for creating resources'**
  String get shortcutNewDocumentDescription;

  /// Keyboard shortcut description for opening content.
  ///
  /// In en, this message translates to:
  /// **'Show the menu for opening resources'**
  String get shortcutOpenDescription;

  /// Keyboard shortcut description for saving content.
  ///
  /// In en, this message translates to:
  /// **'Save the current document'**
  String get shortcutSaveDescription;

  /// Keyboard shortcut description for search.
  ///
  /// In en, this message translates to:
  /// **'Search the current workspace'**
  String get shortcutSearchDescription;

  /// Keyboard shortcut description for opening shortcuts.
  ///
  /// In en, this message translates to:
  /// **'Customize application keyboard shortcuts'**
  String get shortcutKeyboardShortcutsDescription;

  /// Keyboard shortcut description for opening the Syntax Reference.
  ///
  /// In en, this message translates to:
  /// **'Open the Syntax Reference'**
  String get shortcutSyntaxReferenceDescription;

  /// Keyboard shortcut description for opening settings.
  ///
  /// In en, this message translates to:
  /// **'Open BusyMark settings'**
  String get shortcutSettingsDescription;

  /// Keyboard shortcut label for moving to the next tab.
  ///
  /// In en, this message translates to:
  /// **'Next tab'**
  String get shortcutNextTab;

  /// Keyboard shortcut description for moving to the next tab.
  ///
  /// In en, this message translates to:
  /// **'Move to the next open tab'**
  String get shortcutNextTabDescription;

  /// Keyboard shortcut label for moving to the previous tab.
  ///
  /// In en, this message translates to:
  /// **'Previous tab'**
  String get shortcutPreviousTab;

  /// Keyboard shortcut description for moving to the previous tab.
  ///
  /// In en, this message translates to:
  /// **'Move to the previous open tab'**
  String get shortcutPreviousTabDescription;

  /// Keyboard shortcut label for closing the active tab.
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get shortcutCloseTab;

  /// Keyboard shortcut description for closing the active tab.
  ///
  /// In en, this message translates to:
  /// **'Close the active tab'**
  String get shortcutCloseTabDescription;

  /// Keyboard shortcut label for closing all tabs.
  ///
  /// In en, this message translates to:
  /// **'Close all tabs'**
  String get shortcutCloseAllTabs;

  /// Keyboard shortcut description for closing all tabs.
  ///
  /// In en, this message translates to:
  /// **'Close all open tabs'**
  String get shortcutCloseAllTabsDescription;

  /// Keyboard shortcut group for text editing commands.
  ///
  /// In en, this message translates to:
  /// **'Text Editing'**
  String get shortcutGroupTextEditing;

  /// Keyboard shortcut description for selecting source text or visual-editor blocks.
  ///
  /// In en, this message translates to:
  /// **'In Source mode, select all text; in Editor mode, press twice to select every block'**
  String get shortcutSelectAllDescription;

  /// Keyboard shortcut description for cut.
  ///
  /// In en, this message translates to:
  /// **'Cut the selected text'**
  String get shortcutCutDescription;

  /// Keyboard shortcut description for copy.
  ///
  /// In en, this message translates to:
  /// **'Copy the selected text'**
  String get shortcutCopyDescription;

  /// Keyboard shortcut description for paste.
  ///
  /// In en, this message translates to:
  /// **'Paste from the clipboard'**
  String get shortcutPasteDescription;

  /// Keyboard shortcut description for plain text paste.
  ///
  /// In en, this message translates to:
  /// **'Paste clipboard text without formatting'**
  String get shortcutPastePlainTextDescription;

  /// Keyboard shortcut description for undo.
  ///
  /// In en, this message translates to:
  /// **'Undo the last edit'**
  String get shortcutUndoDescription;

  /// Keyboard shortcut description for redo.
  ///
  /// In en, this message translates to:
  /// **'Redo the last undone edit'**
  String get shortcutRedoDescription;

  /// Keyboard shortcut label for inserting indentation.
  ///
  /// In en, this message translates to:
  /// **'Insert indentation'**
  String get shortcutInsertIndentation;

  /// Keyboard shortcut description for inserting indentation.
  ///
  /// In en, this message translates to:
  /// **'Insert indentation at the cursor'**
  String get shortcutInsertIndentationDescription;

  /// Keyboard shortcut label for outdenting in Source mode.
  ///
  /// In en, this message translates to:
  /// **'Outdent source'**
  String get shortcutOutdentSource;

  /// Keyboard shortcut description for outdenting in Source mode.
  ///
  /// In en, this message translates to:
  /// **'Remove one indentation level in Source mode'**
  String get shortcutOutdentSourceDescription;

  /// Keyboard shortcut label for closing search or clearing a block selection.
  ///
  /// In en, this message translates to:
  /// **'Close search or clear block selection'**
  String get shortcutEscape;

  /// Keyboard shortcut description for closing search or clearing a block selection.
  ///
  /// In en, this message translates to:
  /// **'Close workspace search or clear a block selection in Editor mode'**
  String get shortcutEscapeDescription;

  /// Keyboard shortcut group for inline formatting.
  ///
  /// In en, this message translates to:
  /// **'Formatting'**
  String get shortcutGroupFormatting;

  /// Keyboard shortcut description for bold.
  ///
  /// In en, this message translates to:
  /// **'Toggle bold on the selected text'**
  String get shortcutBoldDescription;

  /// Keyboard shortcut description for italic.
  ///
  /// In en, this message translates to:
  /// **'Toggle italic on the selected text'**
  String get shortcutItalicDescription;

  /// Keyboard shortcut description for underline.
  ///
  /// In en, this message translates to:
  /// **'Toggle underline on the selected text'**
  String get shortcutUnderlineDescription;

  /// Keyboard shortcut description for link insertion.
  ///
  /// In en, this message translates to:
  /// **'Insert or edit a link'**
  String get shortcutLinkDescription;

  /// Keyboard shortcut description for inline code.
  ///
  /// In en, this message translates to:
  /// **'Toggle inline code on the selected text'**
  String get shortcutInlineCodeDescription;

  /// Keyboard shortcut description for strikethrough.
  ///
  /// In en, this message translates to:
  /// **'Toggle strikethrough on the selected text'**
  String get shortcutStrikethroughDescription;

  /// Keyboard shortcut group for block styles.
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get shortcutGroupBlocks;

  /// Keyboard shortcut description for paragraph style.
  ///
  /// In en, this message translates to:
  /// **'Set the current block to paragraph'**
  String get shortcutParagraphDescription;

  /// Keyboard shortcut description for heading 1.
  ///
  /// In en, this message translates to:
  /// **'Set the current block to Heading 1'**
  String get shortcutHeading1Description;

  /// Keyboard shortcut description for heading 2.
  ///
  /// In en, this message translates to:
  /// **'Set the current block to Heading 2'**
  String get shortcutHeading2Description;

  /// Keyboard shortcut description for heading 3.
  ///
  /// In en, this message translates to:
  /// **'Set the current block to Heading 3'**
  String get shortcutHeading3Description;

  /// Keyboard shortcut description for heading 4.
  ///
  /// In en, this message translates to:
  /// **'Set the current block to Heading 4'**
  String get shortcutHeading4Description;

  /// Keyboard shortcut description for heading 5.
  ///
  /// In en, this message translates to:
  /// **'Set the current block to Heading 5'**
  String get shortcutHeading5Description;

  /// Keyboard shortcut description for heading 6.
  ///
  /// In en, this message translates to:
  /// **'Set the current block to Heading 6'**
  String get shortcutHeading6Description;

  /// Keyboard shortcut group for list commands.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get shortcutGroupLists;

  /// Keyboard shortcut label for numbered list formatting.
  ///
  /// In en, this message translates to:
  /// **'Numbered list'**
  String get numberedList;

  /// Keyboard shortcut description for numbered list.
  ///
  /// In en, this message translates to:
  /// **'Toggle numbered list formatting'**
  String get shortcutNumberedListDescription;

  /// Keyboard shortcut label for bulleted list formatting.
  ///
  /// In en, this message translates to:
  /// **'Bulleted list'**
  String get bulletedList;

  /// Keyboard shortcut description for bulleted list.
  ///
  /// In en, this message translates to:
  /// **'Toggle bulleted list formatting'**
  String get shortcutBulletedListDescription;

  /// Keyboard shortcut label for checklist formatting.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklist;

  /// Keyboard shortcut description for checklist.
  ///
  /// In en, this message translates to:
  /// **'Toggle checklist formatting'**
  String get shortcutChecklistDescription;

  /// Keyboard shortcut group for sidebar view switching.
  ///
  /// In en, this message translates to:
  /// **'Sidebar'**
  String get shortcutGroupSidebar;

  /// Content view selector tooltip and accessible label.
  ///
  /// In en, this message translates to:
  /// **'Content view'**
  String get contentViewMenu;

  /// Tooltip for the sidebar view selector button.
  ///
  /// In en, this message translates to:
  /// **'Sidebar view'**
  String get sidebarViewMenu;

  /// Welcome screen action for creating a Markdown file.
  ///
  /// In en, this message translates to:
  /// **'New Markdown File'**
  String get createMarkdownFile;

  /// Welcome screen subtitle for creating a Markdown file.
  ///
  /// In en, this message translates to:
  /// **'Start an unsaved local Markdown document'**
  String get createMarkdownFileDescription;

  /// Welcome screen action for creating a Writerside project.
  ///
  /// In en, this message translates to:
  /// **'New Writerside Project'**
  String get createWritersideProject;

  /// Welcome screen subtitle for creating a Writerside project.
  ///
  /// In en, this message translates to:
  /// **'Start a local Writerside-compatible project'**
  String get createWritersideProjectDescription;

  /// Default project name shown in the create project dialog.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get defaultProjectName;

  /// Default Writerside instance name shown in the create project dialog.
  ///
  /// In en, this message translates to:
  /// **'User Guide'**
  String get defaultInstanceName;

  /// Default start topic title shown in the create project dialog.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get defaultStartTopicTitle;

  /// Create project dialog field label.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectName;

  /// Create project dialog field label.
  ///
  /// In en, this message translates to:
  /// **'Directory name'**
  String get directoryName;

  /// Create project dialog field label.
  ///
  /// In en, this message translates to:
  /// **'Instance name'**
  String get instanceName;

  /// Create project dialog field label.
  ///
  /// In en, this message translates to:
  /// **'Instance ID'**
  String get instanceId;

  /// Create project dialog field label.
  ///
  /// In en, this message translates to:
  /// **'Start topic title'**
  String get startTopicTitle;

  /// Create dialog location section label.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// Validation message for missing project name.
  ///
  /// In en, this message translates to:
  /// **'Project name is required.'**
  String get projectNameRequired;

  /// Validation message for missing directory name.
  ///
  /// In en, this message translates to:
  /// **'Directory name is required.'**
  String get directoryNameRequired;

  /// Validation message for unsafe directory names.
  ///
  /// In en, this message translates to:
  /// **'Use a single safe directory name.'**
  String get useSingleSafeDirectoryName;

  /// Validation message for invalid Writerside instance IDs.
  ///
  /// In en, this message translates to:
  /// **'Use a lowercase identifier with letters, numbers, underscores, or hyphens.'**
  String get useLowercaseIdentifier;

  /// Validation message for missing start topic title.
  ///
  /// In en, this message translates to:
  /// **'Start topic title is required.'**
  String get startTopicTitleRequired;

  /// Fallback error shown when Writerside project creation fails.
  ///
  /// In en, this message translates to:
  /// **'Could not create Writerside project.'**
  String get createWritersideProjectFailed;

  /// Settings screen title.
  ///
  /// In en, this message translates to:
  /// **'BusyMark Settings'**
  String get settingsTitle;

  /// Editor setting label for saving files automatically.
  ///
  /// In en, this message translates to:
  /// **'Auto Save'**
  String get autoSave;

  /// Editor setting description for saving files automatically.
  ///
  /// In en, this message translates to:
  /// **'Save file changes automatically after a short idle delay.'**
  String get autoSaveDescription;

  /// Word wrap setting label.
  ///
  /// In en, this message translates to:
  /// **'Word wrap'**
  String get wordWrap;

  /// Editor setting description for wrapping long lines.
  ///
  /// In en, this message translates to:
  /// **'Wrap long lines to fit the editor width instead of scrolling horizontally.'**
  String get wordWrapDescription;

  /// Editor font size setting label.
  ///
  /// In en, this message translates to:
  /// **'Editor font size'**
  String get editorFontSize;

  /// Validation setting label.
  ///
  /// In en, this message translates to:
  /// **'Validate on edit'**
  String get validateOnEdit;

  /// Settings action for clearing Recent navigation metadata in both document and workspace sections.
  ///
  /// In en, this message translates to:
  /// **'Clear recent history'**
  String get clearRecentWorkspaces;

  /// Settings label for WYSIWYG editing button position.
  ///
  /// In en, this message translates to:
  /// **'Editing buttons position'**
  String get editingButtonsPosition;

  /// Description for WYSIWYG editing button position setting.
  ///
  /// In en, this message translates to:
  /// **'Choose where the floating WYSIWYG editing buttons appear.'**
  String get editingButtonsPositionDescription;

  /// Settings label for WYSIWYG editing button direction.
  ///
  /// In en, this message translates to:
  /// **'Editing buttons direction'**
  String get editingButtonsDirection;

  /// Description for WYSIWYG editing button direction setting.
  ///
  /// In en, this message translates to:
  /// **'Choose whether the floating WYSIWYG editing buttons are arranged horizontally or vertically.'**
  String get editingButtonsDirectionDescription;

  /// Editing button direction option.
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get horizontal;

  /// Editing button direction option.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get vertical;

  /// Settings section title for privacy options.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// Settings switch title for loading remote images.
  ///
  /// In en, this message translates to:
  /// **'Load remote images'**
  String get allowRemoteImages;

  /// Settings switch description for loading remote images.
  ///
  /// In en, this message translates to:
  /// **'Allow Markdown preview and editor images to load from http and https URLs.'**
  String get allowRemoteImagesDescription;

  /// Settings action label for clearing per-workspace remote image permissions.
  ///
  /// In en, this message translates to:
  /// **'Clear workspace image permissions'**
  String get clearRemoteImagePermissions;

  /// Settings action description for clearing per-workspace remote image permissions.
  ///
  /// In en, this message translates to:
  /// **'Forget all workspace permissions for remote images.'**
  String get clearRemoteImagePermissionsDescription;

  /// Settings action label for clearing trusted Git workspaces.
  ///
  /// In en, this message translates to:
  /// **'Clear trusted Git workspaces'**
  String get clearGitWorkspaceTrust;

  /// Settings action description for clearing trusted Git workspaces.
  ///
  /// In en, this message translates to:
  /// **'Ask before enabling Git features for previously trusted workspaces.'**
  String get clearGitWorkspaceTrustDescription;

  /// Editor-settings section title for editing-button controls.
  ///
  /// In en, this message translates to:
  /// **'Editing buttons'**
  String get settingsEditingButtonsSectionTitle;

  /// Title for the spelling-dictionary management subpage and its navigation row.
  ///
  /// In en, this message translates to:
  /// **'Spelling Dictionaries'**
  String get spellingDictionaries;

  /// Description for the navigation row that opens spelling-dictionary management.
  ///
  /// In en, this message translates to:
  /// **'Install and manage spelling dictionaries'**
  String get spellingDictionariesDescription;

  /// Editor-settings section title for dictionary management and word-store controls.
  ///
  /// In en, this message translates to:
  /// **'Dictionaries'**
  String get settingsDictionariesSectionTitle;

  /// Settings group title for downloadable spelling dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Available Dictionaries'**
  String get availableSpellingDictionaries;

  /// Settings group title for imported spelling dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Custom Dictionaries'**
  String get customSpellingDictionaries;

  /// Settings group title for invalid imported spelling dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Dictionary Problems'**
  String get spellingDictionaryProblems;

  /// Settings section title for native window behavior.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get settingsWindowSectionTitle;

  /// Settings switch title for reopening the previous workspace on a normal startup.
  ///
  /// In en, this message translates to:
  /// **'Reopen previous workspace on startup'**
  String get settingsReopenWorkspaceOnStartupTitle;

  /// Settings switch description for reopening the previous workspace on a normal startup.
  ///
  /// In en, this message translates to:
  /// **'Open the workspace and tabs from the previous session when BusyMark starts.'**
  String get settingsReopenWorkspaceOnStartupDescription;

  /// Settings switch title for close confirmation when documents have unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Confirm before closing with unsaved changes'**
  String get settingsConfirmCloseWithUnsavedChangesTitle;

  /// Settings switch description for close confirmation when documents have unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Ask before closing BusyMark when documents have unsaved changes.'**
  String get settingsConfirmCloseWithUnsavedChangesDescription;

  /// Window close confirmation dialog title when documents have unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get closeUnsavedChangesTitle;

  /// Window close confirmation message when one document has unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'This document has unsaved changes. Save changes before closing BusyMark?'**
  String get closeUnsavedChangesSingleMessage;

  /// Window close confirmation message when multiple documents have unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Save changes before closing BusyMark?} =1{1 document has unsaved changes. Save changes before closing BusyMark?} other{{count} documents have unsaved changes. Save changes before closing BusyMark?}}'**
  String closeUnsavedChangesMultipleMessage(int count);

  /// Cancel button label in the window close unsaved-changes dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get closeUnsavedChangesCancel;

  /// Destructive button that closes BusyMark without saving editor changes. Translate it distinctly from Cancel.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get closeUnsavedChangesDiscard;

  /// Save button label in the window close unsaved-changes dialog.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get closeUnsavedChangesSave;

  /// Fallback file name in unsaved changes dialog.
  ///
  /// In en, this message translates to:
  /// **'current file'**
  String get currentFile;

  /// Unsaved changes dialog title.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get unsavedChanges;

  /// Unsaved changes confirmation message.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes in {fileName}. Save them before continuing?'**
  String unsavedChangesMessage(String fileName);

  /// Confirmation message before replacing workspace state when several documents are dirty.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document has unsaved changes. Save it before continuing?} other{{count} documents have unsaved changes. Save them before continuing?}}'**
  String unsavedChangesMultipleMessage(int count);

  /// File changed confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'File changed on disk'**
  String get fileChangedOnDisk;

  /// File changed confirmation dialog message.
  ///
  /// In en, this message translates to:
  /// **'This file changed on disk since you opened it. Overwrite it?'**
  String get fileChangedOnDiskMessage;

  /// Display name for a new unsaved Markdown document.
  ///
  /// In en, this message translates to:
  /// **'Untitled.md'**
  String get untitledMarkdownFileName;

  /// WYSIWYG toolbar tooltip for unordered list.
  ///
  /// In en, this message translates to:
  /// **'Unordered list'**
  String get unorderedList;

  /// WYSIWYG toolbar tooltip for ordered list.
  ///
  /// In en, this message translates to:
  /// **'Ordered list'**
  String get orderedList;

  /// WYSIWYG toolbar tooltip for task list.
  ///
  /// In en, this message translates to:
  /// **'Task list'**
  String get taskList;

  /// WYSIWYG toolbar tooltip for toggling task state.
  ///
  /// In en, this message translates to:
  /// **'Toggle task checked'**
  String get toggleTaskChecked;

  /// WYSIWYG toolbar tooltip for indenting a list item.
  ///
  /// In en, this message translates to:
  /// **'Indent list item'**
  String get indentListItem;

  /// WYSIWYG toolbar tooltip for outdenting a list item.
  ///
  /// In en, this message translates to:
  /// **'Outdent list item'**
  String get outdentListItem;

  /// Blockquote command label.
  ///
  /// In en, this message translates to:
  /// **'Blockquote'**
  String get blockquote;

  /// Code block command or preview label.
  ///
  /// In en, this message translates to:
  /// **'Code block'**
  String get codeBlock;

  /// Dialog title and toolbar tooltip for code block language.
  ///
  /// In en, this message translates to:
  /// **'Code block language'**
  String get codeBlockLanguage;

  /// Image command and document kind label.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @openVideo.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get openVideo;

  /// No description provided for @pauseVideo.
  ///
  /// In en, this message translates to:
  /// **'Pause video'**
  String get pauseVideo;

  /// No description provided for @videoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video unavailable'**
  String get videoUnavailable;

  /// No description provided for @videoPreview.
  ///
  /// In en, this message translates to:
  /// **'Video preview'**
  String get videoPreview;

  /// No description provided for @diagnosticWritersideVideoMissingSource.
  ///
  /// In en, this message translates to:
  /// **'Video is missing its src attribute.'**
  String get diagnosticWritersideVideoMissingSource;

  /// No description provided for @diagnosticWritersideVideoUnsupportedSource.
  ///
  /// In en, this message translates to:
  /// **'Unsupported video source: {source}'**
  String diagnosticWritersideVideoUnsupportedSource(String source);

  /// No description provided for @diagnosticWritersideVideoMissingFile.
  ///
  /// In en, this message translates to:
  /// **'Video file does not exist: {source}'**
  String diagnosticWritersideVideoMissingFile(String source);

  /// No description provided for @diagnosticWritersideVideoMissingPreview.
  ///
  /// In en, this message translates to:
  /// **'Video preview image does not exist: {preview}'**
  String diagnosticWritersideVideoMissingPreview(String preview);

  /// Inline image command label.
  ///
  /// In en, this message translates to:
  /// **'Inline image'**
  String get inlineImage;

  /// Table command label.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get table;

  /// HTML block command label.
  ///
  /// In en, this message translates to:
  /// **'HTML block'**
  String get htmlBlock;

  /// Default editable text inserted into a new HTML block.
  ///
  /// In en, this message translates to:
  /// **'HTML content'**
  String get htmlContentDefault;

  /// Keyboard shortcut description for inserting or editing an HTML block.
  ///
  /// In en, this message translates to:
  /// **'Insert or edit an HTML block'**
  String get shortcutHtmlBlockDescription;

  /// Badge label for HTML rendered in the WYSIWYG editor.
  ///
  /// In en, this message translates to:
  /// **'Rendered HTML'**
  String get renderedHtml;

  /// Dialog title and tooltip for editing raw HTML source.
  ///
  /// In en, this message translates to:
  /// **'Edit HTML'**
  String get editHtml;

  /// Text field label for raw HTML source.
  ///
  /// In en, this message translates to:
  /// **'HTML source'**
  String get htmlSource;

  /// Thematic break command label.
  ///
  /// In en, this message translates to:
  /// **'Thematic break'**
  String get thematicBreak;

  /// Bold command label.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get bold;

  /// Italic command label.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get italic;

  /// Underline command label.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get underline;

  /// Strikethrough command label.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get strikethrough;

  /// Inline code command label.
  ///
  /// In en, this message translates to:
  /// **'Inline code'**
  String get inlineCode;

  /// Link command and preview label.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// Hard line break command label.
  ///
  /// In en, this message translates to:
  /// **'Hard line break'**
  String get hardLineBreak;

  /// Insert blank line command label.
  ///
  /// In en, this message translates to:
  /// **'Insert blank line'**
  String get insertBlankLine;

  /// Text style menu tooltip.
  ///
  /// In en, this message translates to:
  /// **'Text style'**
  String get textStyle;

  /// Paragraph style label.
  ///
  /// In en, this message translates to:
  /// **'Paragraph'**
  String get paragraph;

  /// Heading 1 style label.
  ///
  /// In en, this message translates to:
  /// **'Heading 1'**
  String get heading1;

  /// Heading 2 style label.
  ///
  /// In en, this message translates to:
  /// **'Heading 2'**
  String get heading2;

  /// Heading 3 style label.
  ///
  /// In en, this message translates to:
  /// **'Heading 3'**
  String get heading3;

  /// Heading 4 style label.
  ///
  /// In en, this message translates to:
  /// **'Heading 4'**
  String get heading4;

  /// Heading 5 style label.
  ///
  /// In en, this message translates to:
  /// **'Heading 5'**
  String get heading5;

  /// Heading 6 style label.
  ///
  /// In en, this message translates to:
  /// **'Heading 6'**
  String get heading6;

  /// Compact outline badge for a heading level.
  ///
  /// In en, this message translates to:
  /// **'H{level}'**
  String headingLevelAbbreviation(int level);

  /// Tooltip for deleting a table.
  ///
  /// In en, this message translates to:
  /// **'Delete table'**
  String get deleteTable;

  /// Tooltip for a table column control.
  ///
  /// In en, this message translates to:
  /// **'Column {columnNumber}'**
  String tableColumnNumber(int columnNumber);

  /// Menu item for inserting a table column to the left.
  ///
  /// In en, this message translates to:
  /// **'Insert column left'**
  String get insertColumnLeft;

  /// Menu item for inserting a table column to the right.
  ///
  /// In en, this message translates to:
  /// **'Insert column right'**
  String get insertColumnRight;

  /// Menu item for deleting a table column.
  ///
  /// In en, this message translates to:
  /// **'Delete column'**
  String get deleteColumn;

  /// Menu item for using unspecified Markdown table-column alignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment: Unspecified'**
  String get tableAlignmentUnspecified;

  /// Menu item for left-aligning a Markdown table column.
  ///
  /// In en, this message translates to:
  /// **'Alignment: Left'**
  String get tableAlignmentLeft;

  /// Menu item for centering a Markdown table column.
  ///
  /// In en, this message translates to:
  /// **'Alignment: Center'**
  String get tableAlignmentCenter;

  /// Menu item for right-aligning a Markdown table column.
  ///
  /// In en, this message translates to:
  /// **'Alignment: Right'**
  String get tableAlignmentRight;

  /// Tooltip for a table row control.
  ///
  /// In en, this message translates to:
  /// **'Row {rowNumber}'**
  String tableRowNumber(int rowNumber);

  /// Menu item for inserting a table row above.
  ///
  /// In en, this message translates to:
  /// **'Insert row above'**
  String get insertRowAbove;

  /// Menu item for inserting a table row below.
  ///
  /// In en, this message translates to:
  /// **'Insert row below'**
  String get insertRowBelow;

  /// Menu item for deleting a table row.
  ///
  /// In en, this message translates to:
  /// **'Delete row'**
  String get deleteRow;

  /// Hint for an empty table header cell.
  ///
  /// In en, this message translates to:
  /// **'Header'**
  String get tableHeaderHint;

  /// Hint for an empty table body cell.
  ///
  /// In en, this message translates to:
  /// **'Cell'**
  String get tableCellHint;

  /// Code block language field label.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Tooltip for hiding floating editing buttons.
  ///
  /// In en, this message translates to:
  /// **'Hide editing buttons'**
  String get hideEditingButtons;

  /// Tooltip for showing floating editing buttons.
  ///
  /// In en, this message translates to:
  /// **'Show editing buttons'**
  String get showEditingButtons;

  /// Image alt text field label.
  ///
  /// In en, this message translates to:
  /// **'Alt text'**
  String get altText;

  /// Default selected text inserted by a source-editor formatting command.
  ///
  /// In en, this message translates to:
  /// **'text'**
  String get editorPlaceholderText;

  /// Default selected code inserted by a source-editor code command.
  ///
  /// In en, this message translates to:
  /// **'code'**
  String get editorPlaceholderCode;

  /// Default selected image description inserted by a source-editor image command.
  ///
  /// In en, this message translates to:
  /// **'alt text'**
  String get editorPlaceholderAltText;

  /// Image alt text hint.
  ///
  /// In en, this message translates to:
  /// **'Describe the image'**
  String get describeTheImage;

  /// Table dialog columns field label.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get columns;

  /// Table dialog rows field label.
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get rows;

  /// Default header text for a newly inserted table column.
  ///
  /// In en, this message translates to:
  /// **'Header {columnNumber}'**
  String tableHeaderNumber(int columnNumber);

  /// Default cell text for newly inserted table cells.
  ///
  /// In en, this message translates to:
  /// **'Cell'**
  String get tableCellDefault;

  /// Placeholder shown when an image has no source.
  ///
  /// In en, this message translates to:
  /// **'No image source'**
  String get noImageSource;

  /// Placeholder label shown when a remote image is blocked.
  ///
  /// In en, this message translates to:
  /// **'Remote image blocked'**
  String get remoteImageBlocked;

  /// Tooltip for a blocked remote image placeholder.
  ///
  /// In en, this message translates to:
  /// **'Remote image blocked. Click for loading options.'**
  String get remoteImageBlockedTooltip;

  /// Dialog title for remote image loading permission.
  ///
  /// In en, this message translates to:
  /// **'Remote images are blocked'**
  String get remoteImagesBlockedTitle;

  /// Dialog message explaining the privacy risk of remote images.
  ///
  /// In en, this message translates to:
  /// **'This document references images from the internet. Loading them can reveal network information to the image host.'**
  String get remoteImagesBlockedMessage;

  /// Primary action on a blocked image.
  ///
  /// In en, this message translates to:
  /// **'Load this image'**
  String get loadThisRemoteImage;

  /// Opens the additional remote image permission choices.
  ///
  /// In en, this message translates to:
  /// **'More options…'**
  String get remoteImageMoreOptions;

  /// Title of the remote image permission dialog.
  ///
  /// In en, this message translates to:
  /// **'Remote image permissions'**
  String get remoteImageMoreOptionsTitle;

  /// Temporary permission for all images in a single document.
  ///
  /// In en, this message translates to:
  /// **'Load images in this document'**
  String get loadRemoteImagesInDocument;

  /// Lifetime of a temporary remote image permission.
  ///
  /// In en, this message translates to:
  /// **'Until this document closes.'**
  String get remoteImageUntilClose;

  /// Shows the identity of the workspace and explains how to revoke the permission.
  ///
  /// In en, this message translates to:
  /// **'Allows remote images in {workspace} until you clear workspace permissions in Privacy settings.'**
  String remoteImageWorkspacePermissionDetail(String workspace);

  /// Explains how to revoke the app-wide remote image permission.
  ///
  /// In en, this message translates to:
  /// **'Allows remote images throughout BusyMark until you turn this off in Privacy settings.'**
  String get remoteImageGlobalPermissionDetail;

  /// Description for the app-wide Privacy switch.
  ///
  /// In en, this message translates to:
  /// **'Allow remote images throughout BusyMark. Workspace permissions are managed separately.'**
  String get remoteImageGlobalSettingsDetail;

  /// Dialog button that allows remote images for the current workspace.
  ///
  /// In en, this message translates to:
  /// **'Always allow in this workspace'**
  String get loadRemoteImagesForWorkspace;

  /// Dialog button that enables remote images globally.
  ///
  /// In en, this message translates to:
  /// **'Always load remote images'**
  String get alwaysLoadRemoteImages;

  /// Tooltip for hiding the workspace sidebar panel.
  ///
  /// In en, this message translates to:
  /// **'Hide sidebar'**
  String get hideSidebar;

  /// Tooltip for showing the workspace sidebar panel.
  ///
  /// In en, this message translates to:
  /// **'Show sidebar'**
  String get showSidebar;

  /// Tooltip for showing the preview pane.
  ///
  /// In en, this message translates to:
  /// **'Show preview'**
  String get showPreview;

  /// Tooltip for hiding the preview pane.
  ///
  /// In en, this message translates to:
  /// **'Hide preview'**
  String get hidePreview;

  /// Workspace kind label for an unsaved Markdown file.
  ///
  /// In en, this message translates to:
  /// **'Unsaved Markdown file'**
  String get workspaceKindUnsavedMarkdown;

  /// Workspace kind label for a single Markdown file.
  ///
  /// In en, this message translates to:
  /// **'Single Markdown file'**
  String get workspaceKindSingleMarkdown;

  /// Workspace kind label for a Markdown folder.
  ///
  /// In en, this message translates to:
  /// **'Markdown folder'**
  String get workspaceKindMarkdownFolder;

  /// Workspace kind label for a Writerside module.
  ///
  /// In en, this message translates to:
  /// **'Writerside module'**
  String get workspaceKindWritersideModule;

  /// Diagnostics dialog title.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get problems;

  /// Count of diagnostics in the workspace.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No diagnostics} =1{1 diagnostic} other{{count} diagnostics}}'**
  String diagnosticCount(int count);

  /// Files sidebar tab label.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// Writerside Table of Contents sidebar view label.
  ///
  /// In en, this message translates to:
  /// **'Table of Contents'**
  String get toc;

  /// Tooltip for the Writerside TOC action menu button.
  ///
  /// In en, this message translates to:
  /// **'TOC actions'**
  String get tocActions;

  /// Workspace detail label for an unsaved Markdown file.
  ///
  /// In en, this message translates to:
  /// **'Markdown - unsaved'**
  String get markdownUnsaved;

  /// Workspace detail with kind and file count.
  ///
  /// In en, this message translates to:
  /// **'{kind} - {count, plural, =1{1 file} other{{count} files}}'**
  String workspaceDetail(String kind, int count);

  /// Empty state shown when there are no files.
  ///
  /// In en, this message translates to:
  /// **'No files'**
  String get noFiles;

  /// Menu action and dialog title for creating a new file.
  ///
  /// In en, this message translates to:
  /// **'New file'**
  String get newFile;

  /// Empty state shown when there is no Writerside TOC.
  ///
  /// In en, this message translates to:
  /// **'No Writerside TOC'**
  String get noWritersideToc;

  /// Fallback label for a Writerside TOC section.
  ///
  /// In en, this message translates to:
  /// **'TOC section'**
  String get tocSection;

  /// Create new Writerside topic action label.
  ///
  /// In en, this message translates to:
  /// **'New Topic'**
  String get newTopic;

  /// Create new child Writerside topic action label.
  ///
  /// In en, this message translates to:
  /// **'New Child Topic'**
  String get newChildTopic;

  /// Create new sibling Writerside topic action label.
  ///
  /// In en, this message translates to:
  /// **'New Topic'**
  String get newSiblingTopic;

  /// Context-menu action that renames a Writerside topic file.
  ///
  /// In en, this message translates to:
  /// **'Rename Topic File'**
  String get renameTopicFile;

  /// Create topic dialog label for selecting TOC placement.
  ///
  /// In en, this message translates to:
  /// **'TOC placement'**
  String get topicPlacement;

  /// TOC placement option for the root level.
  ///
  /// In en, this message translates to:
  /// **'At TOC root'**
  String get tocRoot;

  /// TOC placement option after the selected topic.
  ///
  /// In en, this message translates to:
  /// **'After selected topic'**
  String get afterSelectedTopic;

  /// TOC placement option inside the selected topic.
  ///
  /// In en, this message translates to:
  /// **'Inside selected topic'**
  String get insideSelectedTopic;

  /// Action that moves a cut TOC entry after the selected topic.
  ///
  /// In en, this message translates to:
  /// **'Paste After'**
  String get pasteAfterTopic;

  /// Action that moves a cut TOC entry inside the selected topic.
  ///
  /// In en, this message translates to:
  /// **'Paste as Child'**
  String get pasteAsChildTopic;

  /// Action that removes an entry from a Writerside table of contents without deleting its topic file.
  ///
  /// In en, this message translates to:
  /// **'Remove from TOC'**
  String get removeFromToc;

  /// Confirmation title before removing a Writerside TOC entry.
  ///
  /// In en, this message translates to:
  /// **'Remove from TOC?'**
  String get confirmRemoveFromTocTitle;

  /// Confirmation message before removing a Writerside TOC entry without deleting its topic file.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this table of contents? The topic file will be kept.'**
  String confirmRemoveFromTocMessage(String name);

  /// Confirmation title before deleting a Writerside topic file.
  ///
  /// In en, this message translates to:
  /// **'Delete topic file?'**
  String get confirmDeleteTopicTitle;

  /// Confirmation message before deleting a Writerside topic file and removing its TOC entries.
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and remove it from every table of contents? This cannot be undone.'**
  String confirmDeleteTopicMessage(String name);

  /// Writerside action that safely deletes a topic after checking usages.
  ///
  /// In en, this message translates to:
  /// **'Safe Delete Topic File…'**
  String get safeDeleteTopicFile;

  /// Writerside action and dialog title for removing a topic from one table of contents.
  ///
  /// In en, this message translates to:
  /// **'Remove TOC Element'**
  String get removeTocElement;

  /// Action that removes multiple selected elements from one Writerside table of contents.
  ///
  /// In en, this message translates to:
  /// **'Remove TOC Elements'**
  String get removeTocElements;

  /// Action that opens the Writerside topic usages review.
  ///
  /// In en, this message translates to:
  /// **'Review Usages'**
  String get reviewUsages;

  /// Action that deletes a Writerside topic source file.
  ///
  /// In en, this message translates to:
  /// **'Delete Topic File'**
  String get deleteTopicFile;

  /// Short action label for removing an item without deleting its source file.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// Summary in the dialog for removing a topic from one Writerside instance.
  ///
  /// In en, this message translates to:
  /// **'Remove TOC element \'{topic}\'? The source file associated with the TOC won\'t be deleted.'**
  String topicRemovalSummary(String topic);

  /// Summary in the Writerside safe-delete dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete “{topic}” and safely update its references throughout this Writerside project.'**
  String safeDeleteTopicSummary(String topic);

  /// Disclosure that children of a removed TOC element are promoted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 child topic will move up one level.} other{{count} child topics will move up one level.}}'**
  String childTopicsPromoted(int count);

  /// Home Page replacement in the Remove TOC Element dialog.
  ///
  /// In en, this message translates to:
  /// **'This topic is the Home Page for this instance. Choose another Home Page before removing it from the TOC.'**
  String get topicIsHomePageRemovalWarning;

  /// Home Page replacement in the Remove TOC Element dialog.
  ///
  /// In en, this message translates to:
  /// **'New Home Page'**
  String get newHomePage;

  /// Home Page replacement in the Remove TOC Element dialog.
  ///
  /// In en, this message translates to:
  /// **'Choose a Home Page'**
  String get chooseHomePage;

  /// Home Page replacement in the Remove TOC Element dialog.
  ///
  /// In en, this message translates to:
  /// **'Add or link another eligible topic to this instance before removing its Home Page.'**
  String get noHomePageReplacement;

  /// Warning that blocks Safe Delete of a Writerside Home Page.
  ///
  /// In en, this message translates to:
  /// **'This topic is a Home Page for an instance. Assign another Home Page before deleting its source file.'**
  String get topicIsStartPageRemovalWarning;

  /// Sentence reporting the number of Writerside topic usages in the removal dialog.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} usage found.} other{{count} usages found.}}'**
  String topicUsagesCount(int count);

  /// Safe-delete message when no breaking references were found.
  ///
  /// In en, this message translates to:
  /// **'No references that would be broken were found.'**
  String get noBreakingTopicUsages;

  /// Description above Writerside topic usage groups.
  ///
  /// In en, this message translates to:
  /// **'BusyMark found the following references to this topic.'**
  String get topicUsagesFound;

  /// Usage group label for Writerside TOC elements.
  ///
  /// In en, this message translates to:
  /// **'TOC elements'**
  String get topicUsageTocElements;

  /// Usage group label for Writerside instance Home Pages.
  ///
  /// In en, this message translates to:
  /// **'Home Pages'**
  String get topicUsageStartPages;

  /// Usage group label for links to a Writerside topic.
  ///
  /// In en, this message translates to:
  /// **'Topic links'**
  String get topicUsageTopicLinks;

  /// Usage group label for Writerside include elements.
  ///
  /// In en, this message translates to:
  /// **'Includes'**
  String get topicUsageIncludes;

  /// Number of references that use a Writerside topic.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 usage} other{{count} usages}}'**
  String usageCount(int count);

  /// Heading for Writerside topic removal options.
  ///
  /// In en, this message translates to:
  /// **'Refactoring options'**
  String get refactoringOptions;

  /// Option to rewrite Writerside topic usages during removal.
  ///
  /// In en, this message translates to:
  /// **'Update usages automatically'**
  String get updateUsagesAutomatically;

  /// Description of automatic Writerside usage updates.
  ///
  /// In en, this message translates to:
  /// **'Remove TOC references and includes, and preserve link text.'**
  String get updateUsagesAutomaticallyDescription;

  /// Message when some Writerside usages cannot be updated automatically.
  ///
  /// In en, this message translates to:
  /// **'Some usages require manual changes before this refactoring.'**
  String get manualUsageUpdatesRequired;

  /// Option to redirect an old Writerside page to another topic.
  ///
  /// In en, this message translates to:
  /// **'Set redirect to:'**
  String get setRedirectTo;

  /// Description when no Writerside page redirect is selected.
  ///
  /// In en, this message translates to:
  /// **'Do not redirect the old published page.'**
  String get noRedirectDescription;

  /// Field label for a Writerside redirect destination.
  ///
  /// In en, this message translates to:
  /// **'Redirect target'**
  String get redirectTarget;

  /// Instruction shown when unresolved usages block topic removal.
  ///
  /// In en, this message translates to:
  /// **'Review and update the remaining usages before continuing, or enable automatic updates when available.'**
  String get remainingUsagesBlockRemoval;

  /// Writerside usages sidebar title.
  ///
  /// In en, this message translates to:
  /// **'Usages of {topic}'**
  String usagesOfTopic(String topic);

  /// Empty state in the Writerside usages review.
  ///
  /// In en, this message translates to:
  /// **'No usages found'**
  String get noUsagesFound;

  /// Marker for a usage outside the selected Writerside instance.
  ///
  /// In en, this message translates to:
  /// **'outside selected instance'**
  String get outsideSelectedInstance;

  /// Action to return from usage review and continue the topic refactoring.
  ///
  /// In en, this message translates to:
  /// **'Do Refactor'**
  String get doRefactor;

  /// Action that opens a read-only refactoring preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// Title of the Writerside topic-file refactoring review.
  ///
  /// In en, this message translates to:
  /// **'Rename Preview'**
  String get topicRenamePreviewTitle;

  /// Old and new topic paths in a rename preview.
  ///
  /// In en, this message translates to:
  /// **'{oldPath} → {newPath}'**
  String topicRenamePathChange(String oldPath, String newPath);

  /// XML topic ID change in a rename preview.
  ///
  /// In en, this message translates to:
  /// **'Topic ID: {oldId} → {newId}'**
  String topicRenameIdChange(String oldId, String newId);

  /// Published URL filename change in a rename preview.
  ///
  /// In en, this message translates to:
  /// **'{instance}: {oldName} → {newName}'**
  String topicRenameUrlChange(String instance, String oldName, String newName);

  /// Heading for files changed by a topic refactoring.
  ///
  /// In en, this message translates to:
  /// **'Affected files'**
  String get topicRenameAffectedFiles;

  /// Dialog title after a topic is removed from its last table of contents.
  ///
  /// In en, this message translates to:
  /// **'Topic file is no longer used'**
  String get orphanTopicTitle;

  /// Action that keeps an orphaned Writerside topic file.
  ///
  /// In en, this message translates to:
  /// **'Keep Topic File'**
  String get keepTopicFile;

  /// Prompt to delete or keep an orphaned Writerside topic file.
  ///
  /// In en, this message translates to:
  /// **'“{topic}” is no longer used anywhere in this Writerside project. Delete the file, or keep it for use in another instance.'**
  String orphanTopicMessage(String topic);

  /// Default topic title in the create topic dialog.
  ///
  /// In en, this message translates to:
  /// **'New topic'**
  String get defaultNewTopicTitle;

  /// Create topic dialog field label.
  ///
  /// In en, this message translates to:
  /// **'Topic title'**
  String get topicTitle;

  /// Create topic dialog field label.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get fileName;

  /// Validation message for missing topic title.
  ///
  /// In en, this message translates to:
  /// **'Topic title is required.'**
  String get topicTitleRequired;

  /// Validation message for missing file name.
  ///
  /// In en, this message translates to:
  /// **'File name is required.'**
  String get fileNameRequired;

  /// Rename command label.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// Confirmation dialog title before deleting a file.
  ///
  /// In en, this message translates to:
  /// **'Delete file?'**
  String get confirmDeleteFileTitle;

  /// Confirmation dialog title before deleting a folder.
  ///
  /// In en, this message translates to:
  /// **'Delete folder?'**
  String get confirmDeleteFolderTitle;

  /// Confirmation dialog message before deleting a file.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This cannot be undone.'**
  String confirmDeleteFileMessage(String name);

  /// Confirmation dialog message before deleting a folder.
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and all files inside it? This cannot be undone.'**
  String confirmDeleteFolderMessage(String name);

  /// Validation message for unsafe file names.
  ///
  /// In en, this message translates to:
  /// **'Use a single safe file name.'**
  String get useSingleSafeFileName;

  /// Validation message for an unexpected file extension.
  ///
  /// In en, this message translates to:
  /// **'Use the {extension} extension for the selected format.'**
  String useExpectedExtension(String extension);

  /// Validation message for invalid topic IDs.
  ///
  /// In en, this message translates to:
  /// **'Use letters, numbers, underscores, or hyphens before the extension.'**
  String get useIdentifierCharacters;

  /// Validation message for duplicate topic IDs.
  ///
  /// In en, this message translates to:
  /// **'Topic ID already exists.'**
  String get topicIdAlreadyExists;

  /// Fallback error shown when topic creation fails.
  ///
  /// In en, this message translates to:
  /// **'Could not create Writerside topic.'**
  String get createWritersideTopicFailed;

  /// Empty state shown when a document has no outline.
  ///
  /// In en, this message translates to:
  /// **'No outline'**
  String get noOutline;

  /// Tooltip for expanding a foldable source section.
  ///
  /// In en, this message translates to:
  /// **'Expand {kind}'**
  String expandKind(String kind);

  /// Tooltip for collapsing a foldable source section.
  ///
  /// In en, this message translates to:
  /// **'Collapse {kind}'**
  String collapseKind(String kind);

  /// Fold kind label for a section.
  ///
  /// In en, this message translates to:
  /// **'section'**
  String get foldKindSection;

  /// Fold kind label for a list.
  ///
  /// In en, this message translates to:
  /// **'list'**
  String get foldKindList;

  /// Fold kind label for a blockquote.
  ///
  /// In en, this message translates to:
  /// **'quote'**
  String get foldKindQuote;

  /// Fold kind label for an XML tag.
  ///
  /// In en, this message translates to:
  /// **'tag'**
  String get foldKindTag;

  /// Tooltip for moving to the previous source search match.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get sourceSearchPreviousMatch;

  /// Tooltip for moving to the next source search match.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get sourceSearchNextMatch;

  /// Placeholder for the active-document replacement field.
  ///
  /// In en, this message translates to:
  /// **'Replace with'**
  String get sourceSearchReplacement;

  /// Tooltip for replacing the current search match.
  ///
  /// In en, this message translates to:
  /// **'Replace current match'**
  String get sourceSearchReplaceCurrent;

  /// Tooltip for replacing the current match and moving to the next.
  ///
  /// In en, this message translates to:
  /// **'Replace and find next'**
  String get sourceSearchReplaceAndFindNext;

  /// Tooltip for replacing every active-document search match.
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get sourceSearchReplaceAll;

  /// Action that previews replacements across the workspace.
  ///
  /// In en, this message translates to:
  /// **'Replace in Workspace'**
  String get workspaceReplace;

  /// Action and dialog title for reviewing workspace replacements.
  ///
  /// In en, this message translates to:
  /// **'Review replacements'**
  String get reviewReplacements;

  /// Action that applies selected workspace replacements.
  ///
  /// In en, this message translates to:
  /// **'Apply replacements'**
  String get applyReplacements;

  /// Heading for files excluded from a workspace replacement.
  ///
  /// In en, this message translates to:
  /// **'Skipped files'**
  String get skippedFiles;

  /// Source label for a workspace replacement preview using a dirty document buffer.
  ///
  /// In en, this message translates to:
  /// **'Unsaved editor content'**
  String get workspaceReplaceDirtyBuffer;

  /// Source label for a workspace replacement preview using disk content.
  ///
  /// In en, this message translates to:
  /// **'Saved disk content'**
  String get workspaceReplaceDiskContent;

  /// Checkbox label for selecting every replacement match in a file.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Select 1 match} other{Select all {count} matches}}'**
  String selectFileMatches(int count);

  /// Summary shown after applying workspace replacements.
  ///
  /// In en, this message translates to:
  /// **'Replaced {matches} matches in {files} files; skipped {skipped}.'**
  String workspaceReplaceApplied(int matches, int files, int skipped);

  /// Document format tooltip when the file ends with a newline.
  ///
  /// In en, this message translates to:
  /// **'{encoding} · {lineEnding} · Final newline'**
  String documentFormatWithFinalNewline(String encoding, String lineEnding);

  /// Document format tooltip when the file does not end with a newline.
  ///
  /// In en, this message translates to:
  /// **'{encoding} · {lineEnding} · No final newline'**
  String documentFormatWithoutFinalNewline(String encoding, String lineEnding);

  /// Dialog title for selecting a line-ending style.
  ///
  /// In en, this message translates to:
  /// **'Normalize line endings'**
  String get normalizeLineEndings;

  /// Prompt shown before saving a document with mixed line endings.
  ///
  /// In en, this message translates to:
  /// **'This document contains mixed line endings. Choose a format.'**
  String get mixedLineEndingsSavePrompt;

  /// Prompt shown before replacing content in a mixed-line-ending file.
  ///
  /// In en, this message translates to:
  /// **'{fileName} uses mixed line endings. Choose the format to use before replacing.'**
  String workspaceReplaceMixedLineEndings(String fileName);

  /// Workspace replacement issue for a file above the size limit.
  ///
  /// In en, this message translates to:
  /// **'Skipped an oversized file.'**
  String get workspaceReplaceIssueOversized;

  /// Workspace replacement issue for an unreadable file.
  ///
  /// In en, this message translates to:
  /// **'Skipped a file that could not be read.'**
  String get workspaceReplaceIssueUnreadable;

  /// Workspace replacement issue for invalid UTF-8 content.
  ///
  /// In en, this message translates to:
  /// **'Skipped a file that is not valid UTF-8.'**
  String get workspaceReplaceIssueInvalidUtf8;

  /// Workspace replacement issue when the match limit is reached.
  ///
  /// In en, this message translates to:
  /// **'The replacement preview was truncated.'**
  String get workspaceReplaceIssueTruncated;

  /// Workspace replacement issue for stale disk content.
  ///
  /// In en, this message translates to:
  /// **'Skipped a file that changed after the preview.'**
  String get workspaceReplaceIssueFileChanged;

  /// Workspace replacement issue for stale in-memory content.
  ///
  /// In en, this message translates to:
  /// **'Skipped an editor buffer that changed after the preview.'**
  String get workspaceReplaceIssueBufferChanged;

  /// Workspace replacement issue for mixed line endings without a selected format.
  ///
  /// In en, this message translates to:
  /// **'Choose LF or CRLF normalization before replacing.'**
  String get workspaceReplaceIssueNormalizationRequired;

  /// Workspace replacement issue when a concurrent edit prevents safe transactional rollback.
  ///
  /// In en, this message translates to:
  /// **'Rollback stopped because the file changed concurrently. Some replacements may remain; displaced content was preserved at the path below.'**
  String get workspaceReplaceIssuePartialConflict;

  /// Workspace replacement issue when the transactional file commit fails.
  ///
  /// In en, this message translates to:
  /// **'The reviewed replacement could not be committed; no files were changed.'**
  String get workspaceReplaceIssueApplyFailed;

  /// Title of the external-file comparison dialog.
  ///
  /// In en, this message translates to:
  /// **'External changes — {fileName}'**
  String externalChangesTitle(String fileName);

  /// Persistent banner shown when an open file is deleted externally.
  ///
  /// In en, this message translates to:
  /// **'This file was deleted on disk.'**
  String get externalFileDeleted;

  /// Persistent banner shown when a dirty file changes externally.
  ///
  /// In en, this message translates to:
  /// **'This file changed on disk while you have unsaved edits.'**
  String get externalFileChanged;

  /// Persistent recovery review banner.
  ///
  /// In en, this message translates to:
  /// **'Recovered unsaved content for {fileName}. Inspect it, then save, save as, or discard it.'**
  String recoveredDocumentReview(String fileName);

  /// Action that compares the editor buffer with the disk version.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// Action that replaces the editor buffer with the disk version.
  ///
  /// In en, this message translates to:
  /// **'Reload from Disk'**
  String get reloadFromDisk;

  /// Action that keeps the editor buffer after an external change.
  ///
  /// In en, this message translates to:
  /// **'Keep Mine'**
  String get keepMine;

  /// Action that saves the current document to another path.
  ///
  /// In en, this message translates to:
  /// **'Save As'**
  String get saveAs;

  /// No description provided for @workspaceSearchIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Only some results are shown. Show more or narrow your search.'**
  String get workspaceSearchIncomplete;

  /// No description provided for @workspaceSearchShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more results'**
  String get workspaceSearchShowMore;

  /// No description provided for @workspaceSearchSkippedFiles.
  ///
  /// In en, this message translates to:
  /// **'Search is incomplete. These files exceeded 1 MiB or could not be read:'**
  String get workspaceSearchSkippedFiles;

  /// Status banner shown when source highlighting and folding are disabled for a large file.
  ///
  /// In en, this message translates to:
  /// **'Large file: highlighting and folding are paused'**
  String get sourceLargeFileFeaturesPaused;

  /// Empty state shown when there is no content to read.
  ///
  /// In en, this message translates to:
  /// **'Nothing to read'**
  String get nothingToRead;

  /// Tooltip for the Writerside admonition editing menu.
  ///
  /// In en, this message translates to:
  /// **'Admonition'**
  String get admonition;

  /// Label for a neutral Writerside quote block.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get quote;

  /// Preview label for a note admonition.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// Preview label for a tip admonition.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get tip;

  /// Preview label for a warning admonition.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// Preview label for a tabs block.
  ///
  /// In en, this message translates to:
  /// **'Tabs'**
  String get tabs;

  /// Preview label for a tab block.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get tab;

  /// Preview label for a procedure block.
  ///
  /// In en, this message translates to:
  /// **'Procedure'**
  String get procedure;

  /// Preview label for a procedure step.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get step;

  /// Preview label for a topic element.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get topic;

  /// Preview label for a chapter element.
  ///
  /// In en, this message translates to:
  /// **'Chapter'**
  String get chapter;

  /// Toast shown when a link target cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'Could not open {target}'**
  String couldNotOpenTarget(String target);

  /// Toast shown when a link target path is missing.
  ///
  /// In en, this message translates to:
  /// **'Link target not found: {targetPath}'**
  String linkTargetNotFound(String targetPath);

  /// Toast shown when a file type cannot be opened in the editor.
  ///
  /// In en, this message translates to:
  /// **'Cannot open this file type in editor'**
  String get cannotOpenFileTypeInEditor;

  /// Toast shown when a link anchor is missing.
  ///
  /// In en, this message translates to:
  /// **'Anchor not found: {anchor}'**
  String anchorNotFound(String anchor);

  /// Diagnostics empty state.
  ///
  /// In en, this message translates to:
  /// **'No problems found'**
  String get noProblemsFound;

  /// Search empty state.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// Search result subtitle with file path and line number.
  ///
  /// In en, this message translates to:
  /// **'{relativePath} - Line {lineNumber}'**
  String searchResultLine(String relativePath, int lineNumber);

  /// Fallback search result title.
  ///
  /// In en, this message translates to:
  /// **'Untitled result'**
  String get untitledResult;

  /// Search result document kind label.
  ///
  /// In en, this message translates to:
  /// **'Markdown file'**
  String get documentKindMarkdownFile;

  /// Search result document kind label.
  ///
  /// In en, this message translates to:
  /// **'Writerside Markdown topic'**
  String get documentKindWritersideMarkdownTopic;

  /// Search result document kind label.
  ///
  /// In en, this message translates to:
  /// **'Writerside XML topic'**
  String get documentKindWritersideXmlTopic;

  /// Search result document kind label.
  ///
  /// In en, this message translates to:
  /// **'Writerside tree'**
  String get documentKindWritersideTree;

  /// Search result document kind label.
  ///
  /// In en, this message translates to:
  /// **'Configuration file'**
  String get documentKindConfigurationFile;

  /// Search result document kind label.
  ///
  /// In en, this message translates to:
  /// **'Variables file'**
  String get documentKindVariablesFile;

  /// Search result document kind label.
  ///
  /// In en, this message translates to:
  /// **'Categories file'**
  String get documentKindCategoriesFile;

  /// Search result document kind label.
  ///
  /// In en, this message translates to:
  /// **'Resource file'**
  String get documentKindResourceFile;

  /// Warning when updating Recent items fails after a successful open or save.
  ///
  /// In en, this message translates to:
  /// **'Could not update Recent items: {error}.'**
  String workspaceErrorRecentWorkspaceUpdateFailed(String error);

  /// Workspace error message shown when opening a path fails.
  ///
  /// In en, this message translates to:
  /// **'Open failed: {error}'**
  String workspaceErrorOpenFailed(String error);

  /// Workspace error message shown when Writerside project creation fails.
  ///
  /// In en, this message translates to:
  /// **'Could not create Writerside project: {error}'**
  String workspaceErrorCreateWritersideProjectFailed(String error);

  /// Workspace error message shown when Writerside topic creation fails.
  ///
  /// In en, this message translates to:
  /// **'Could not create Writerside topic: {error}'**
  String workspaceErrorCreateWritersideTopicFailed(String error);

  /// Workspace error message shown when opening a file fails.
  ///
  /// In en, this message translates to:
  /// **'Could not open file: {error}'**
  String workspaceErrorCouldNotOpenFile(String error);

  /// Workspace error message shown when an untitled file needs a save location.
  ///
  /// In en, this message translates to:
  /// **'Choose where to save this Markdown file.'**
  String get workspaceErrorChooseWhereToSaveMarkdown;

  /// Workspace error message shown when a save is blocked by external changes.
  ///
  /// In en, this message translates to:
  /// **'Save blocked: file changed on disk.'**
  String get workspaceErrorSaveBlockedFileChangedOnDisk;

  /// Workspace error message shown when saving fails.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String workspaceErrorSaveFailed(String error);

  /// Workspace error message shown when creating, renaming, moving, or deleting a file fails.
  ///
  /// In en, this message translates to:
  /// **'File operation failed: {error}'**
  String workspaceErrorFileOperationFailed(String error);

  /// Workspace error message shown when validation fails.
  ///
  /// In en, this message translates to:
  /// **'Validation failed: {error}'**
  String workspaceErrorValidationFailed(String error);

  /// Notice shown after crash recovery restores documents.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Recovered 1 unsaved document. Review it before saving or discarding it.} other{Recovered {count} unsaved documents. Review each one before saving or discarding it.}}'**
  String workspaceRecoveryRestored(int count);

  /// Persistent warning while recovery or session storage is unavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not save recovery data. Recent changes may be lost if BusyMark closes unexpectedly.'**
  String get workspaceRecoveryWriteFailed;

  /// Retry saving the latest recovery data and session.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get workspaceRecoveryRetry;

  /// Notice shown when recovery data is partly or wholly malformed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One damaged recovery record could not be restored. The original recovery file was preserved for inspection.} other{{count} damaged recovery records could not be restored. Valid recovery records remain available.}}'**
  String workspaceRecoveryDamaged(int count);

  /// Detail for a missing path error.
  ///
  /// In en, this message translates to:
  /// **'Path does not exist: {path}'**
  String errorPathDoesNotExist(String path);

  /// Detail for a non-empty target directory error.
  ///
  /// In en, this message translates to:
  /// **'Target directory already exists and is not empty: {path}'**
  String errorTargetDirectoryNotEmpty(String path);

  /// Detail for a target path that is not a directory.
  ///
  /// In en, this message translates to:
  /// **'Target path already exists and is not a directory: {path}'**
  String errorTargetPathNotDirectory(String path);

  /// Detail for a generated file conflict.
  ///
  /// In en, this message translates to:
  /// **'Generated file already exists: {path}'**
  String errorGeneratedFileAlreadyExists(String path);

  /// Detail for missing parent directory input.
  ///
  /// In en, this message translates to:
  /// **'Parent directory is required.'**
  String get errorParentDirectoryRequired;

  /// Detail for a missing parent directory.
  ///
  /// In en, this message translates to:
  /// **'Parent directory does not exist: {path}'**
  String errorParentDirectoryMissing(String path);

  /// Detail for a missing directory.
  ///
  /// In en, this message translates to:
  /// **'Directory does not exist: {path}'**
  String errorDirectoryMissing(String path);

  /// Detail for a file operation target that already exists.
  ///
  /// In en, this message translates to:
  /// **'Path already exists: {path}'**
  String errorPathAlreadyExists(String path);

  /// Detail for a missing file name in a file operation.
  ///
  /// In en, this message translates to:
  /// **'File name is required.'**
  String get errorFileNameRequired;

  /// Detail for an unsafe file name in a file operation.
  ///
  /// In en, this message translates to:
  /// **'File name must be a single safe path segment.'**
  String get errorFileNameUnsafe;

  /// Detail for an invalid file operation target.
  ///
  /// In en, this message translates to:
  /// **'Cannot move a folder into itself.'**
  String get errorFileOperationInvalidTarget;

  /// Detail for a file operation outside the workspace root.
  ///
  /// In en, this message translates to:
  /// **'File operation must stay inside the workspace.'**
  String get errorFileOperationOutsideRoot;

  /// Detail for a file operation attempted on the workspace root.
  ///
  /// In en, this message translates to:
  /// **'The workspace root cannot be changed from the file tree.'**
  String get errorFileOperationRoot;

  /// Detail for a missing project name.
  ///
  /// In en, this message translates to:
  /// **'Project name is required.'**
  String get errorProjectNameRequired;

  /// Detail for a missing directory name.
  ///
  /// In en, this message translates to:
  /// **'Directory name is required.'**
  String get errorDirectoryNameRequired;

  /// Detail for an unsafe directory name.
  ///
  /// In en, this message translates to:
  /// **'Directory name must be a single safe path segment.'**
  String get errorDirectoryNameUnsafe;

  /// Detail for an invalid Writerside instance ID.
  ///
  /// In en, this message translates to:
  /// **'Instance ID must start with a lowercase letter and contain only lowercase letters, numbers, underscores, and hyphens.'**
  String get errorInstanceIdInvalid;

  /// Detail for an invalid topic file name.
  ///
  /// In en, this message translates to:
  /// **'Topic file name must be a Markdown file name without path separators.'**
  String get errorTopicFileInvalid;

  /// Detail for a missing topic title.
  ///
  /// In en, this message translates to:
  /// **'Topic title is required.'**
  String get errorTopicTitleRequired;

  /// Detail for a missing Writerside module root.
  ///
  /// In en, this message translates to:
  /// **'Writerside module root does not exist: {path}'**
  String errorWritersideModuleRootMissing(String path);

  /// Detail shown when creating a topic without an open Writerside module.
  ///
  /// In en, this message translates to:
  /// **'A Writerside module must be open to create a topic.'**
  String get errorWritersideModuleNotOpen;

  /// Detail shown when creating a topic without a Writerside instance tree.
  ///
  /// In en, this message translates to:
  /// **'The Writerside module has no instance tree.'**
  String get errorWritersideInstanceTreeMissing;

  /// Detail for a missing Writerside tree file.
  ///
  /// In en, this message translates to:
  /// **'Writerside tree file does not exist: {path}'**
  String errorWritersideTreeFileMissing(String path);

  /// Detail for a duplicate topic ID.
  ///
  /// In en, this message translates to:
  /// **'Topic ID \"{topicId}\" already exists in this help module.'**
  String errorTopicIdAlreadyExists(String topicId);

  /// Detail for an existing topic file.
  ///
  /// In en, this message translates to:
  /// **'Topic file already exists: {path}'**
  String errorTopicFileAlreadyExists(String path);

  /// Detail for a missing reference topic in a tree.
  ///
  /// In en, this message translates to:
  /// **'Reference topic is not present in the selected tree: {topic}'**
  String errorReferenceTopicMissing(String topic);

  /// Detail shown when a selected Writerside TOC entry no longer exists.
  ///
  /// In en, this message translates to:
  /// **'The selected TOC entry no longer exists.'**
  String get errorWritersideTocNodeMissing;

  /// Detail shown when a Writerside TOC move would create a cycle.
  ///
  /// In en, this message translates to:
  /// **'A TOC entry cannot be moved into itself or one of its children.'**
  String get errorWritersideTocInvalidMove;

  /// Detail shown when attempting to delete the Home Page of a Writerside instance.
  ///
  /// In en, this message translates to:
  /// **'The Home Page {topic} cannot be deleted. Choose another Home Page first.'**
  String errorWritersideStartTopicDelete(String topic);

  /// Error shown when generic file deletion is attempted for a Writerside topic.
  ///
  /// In en, this message translates to:
  /// **'Use Safe Delete for Writerside topic files.'**
  String get errorWritersideSafeDeleteRequired;

  /// Error shown when safe-delete usage analysis cannot complete reliably.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the topic usage scan. No files were changed.'**
  String get errorWritersideTopicUsageScanFailed;

  /// Error shown when unresolved topic usages block removal.
  ///
  /// In en, this message translates to:
  /// **'Some topic usages still require attention. Review them before continuing.'**
  String get errorWritersideTopicUsagesRemain;

  /// Error shown when a safe-delete redirect target is stale or conflicts.
  ///
  /// In en, this message translates to:
  /// **'The selected redirect target is no longer valid. Choose it again.'**
  String get errorWritersideRedirectInvalid;

  /// Error shown when safe-delete recovery leaves files requiring manual review.
  ///
  /// In en, this message translates to:
  /// **'Topic removal could not be fully rolled back. Review these paths before continuing: {paths}'**
  String errorWritersideRollbackFailed(String paths);

  /// Error shown when topic rename cannot prove complete project-wide semantic coverage.
  ///
  /// In en, this message translates to:
  /// **'Rename cannot safely update every project reference because {count} topic file(s) in module {module} were not parsed: {paths}'**
  String errorWritersideTopicRenameIncompleteProjectIndex(
    String module,
    String count,
    String paths,
  );

  /// Error shown when a topic rename or reviewed rename plan is blocked by a dirty Writerside project buffer.
  ///
  /// In en, this message translates to:
  /// **'Writerside project files have unsaved changes. Resolve them and prepare a new rename preview.'**
  String get errorWritersideTopicRenameProjectBuffersDirty;

  /// Error shown when module discovery differs from a prepared topic rename plan.
  ///
  /// In en, this message translates to:
  /// **'The Writerside project module set changed. Prepare a new rename preview before refactoring.'**
  String get errorWritersideTopicRenameProjectInventoryChanged;

  /// Detail for an unsafe topics root directory.
  ///
  /// In en, this message translates to:
  /// **'Topics root must be a safe relative directory.'**
  String get errorTopicsRootUnsafe;

  /// Detail for an unsafe topic file name.
  ///
  /// In en, this message translates to:
  /// **'Topic file name must be a single safe path segment.'**
  String get errorTopicFileNameUnsafe;

  /// Detail for a topic file extension mismatch.
  ///
  /// In en, this message translates to:
  /// **'Topic file extension must match the selected format ({extension}).'**
  String errorTopicFileExtensionMismatch(String extension);

  /// Detail for a topic file name with invalid characters.
  ///
  /// In en, this message translates to:
  /// **'Topic file name must contain only letters, numbers, underscores, and hyphens.'**
  String get errorTopicFileNameInvalid;

  /// Fallback detail for an unknown coded application error.
  ///
  /// In en, this message translates to:
  /// **'Unknown error: {code}'**
  String errorUnknown(String code);

  /// Diagnostic shown when file metadata cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Could not read file metadata: {error}'**
  String diagnosticWorkspaceFileStatFailed(String error);

  /// Diagnostic shown when workspace scanning skips files.
  ///
  /// In en, this message translates to:
  /// **'Large workspace detected. Some files were skipped to keep the app responsive.'**
  String get diagnosticWorkspaceScanSkipped;

  /// Diagnostic shown when a workspace entry cannot be inspected.
  ///
  /// In en, this message translates to:
  /// **'Could not inspect workspace entry: {error}'**
  String diagnosticWorkspaceScanInspectFailed(String error);

  /// Diagnostic shown when a file is too large to parse automatically.
  ///
  /// In en, this message translates to:
  /// **'File is larger than the beta auto-parse limit.'**
  String get diagnosticWorkspaceFileTooLarge;

  /// Diagnostic shown when a Markdown file cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Could not read Markdown file: {error}'**
  String diagnosticWorkspaceFileReadFailed(String error);

  /// Markdown parser diagnostic for malformed Writerside heading attributes.
  ///
  /// In en, this message translates to:
  /// **'Malformed Writerside heading attribute block.'**
  String get diagnosticMarkdownAttributeMalformed;

  /// Markdown parser diagnostic for duplicate heading IDs.
  ///
  /// In en, this message translates to:
  /// **'Duplicate heading ID \"{id}\".'**
  String diagnosticMarkdownHeadingDuplicateId(String id);

  /// Markdown parser diagnostic for additional H1 headings in Writerside mode.
  ///
  /// In en, this message translates to:
  /// **'Additional top-level H1 headings are treated as chapters.'**
  String get diagnosticWritersideTopicH1ConvertedToChapter;

  /// Diagnostic for a Writerside Markdown topic without a title.
  ///
  /// In en, this message translates to:
  /// **'Writerside Markdown topic has no H1 or front matter title.'**
  String get diagnosticWritersideMarkdownTopicMissingTitle;

  /// Diagnostic for a Writerside XML topic without a title.
  ///
  /// In en, this message translates to:
  /// **'XML topic is missing title.'**
  String get diagnosticWritersideXmlTopicMissingTitle;

  /// Diagnostic for a Writerside topic file without a title.
  ///
  /// In en, this message translates to:
  /// **'Topic \"{fileName}\" is missing a title.'**
  String diagnosticWritersideTopicFileMissingTitle(String fileName);

  /// Markdown parser diagnostic for unclosed front matter.
  ///
  /// In en, this message translates to:
  /// **'Front matter is not closed.'**
  String get diagnosticMarkdownFrontMatterMalformed;

  /// Markdown parser diagnostic for unsafe raw HTML.
  ///
  /// In en, this message translates to:
  /// **'Unsafe HTML element.'**
  String get diagnosticMarkdownRawHtmlUnsafe;

  /// Markdown parser diagnostic for a missing link target.
  ///
  /// In en, this message translates to:
  /// **'Link target does not exist: {targetPath}'**
  String diagnosticMarkdownLinkUnresolvedTarget(String targetPath);

  /// Markdown parser diagnostic for a missing local anchor.
  ///
  /// In en, this message translates to:
  /// **'Anchor \"{anchor}\" does not exist.'**
  String diagnosticMarkdownLinkUnresolvedAnchor(String anchor);

  /// Markdown parser diagnostic for a missing image alt text.
  ///
  /// In en, this message translates to:
  /// **'Image \"{destination}\" is missing alt text.'**
  String diagnosticMarkdownImageMissingAlt(String destination);

  /// Markdown parser diagnostic for a missing image file.
  ///
  /// In en, this message translates to:
  /// **'Image does not exist: {destination}'**
  String diagnosticMarkdownImageMissingFile(String destination);

  /// XML parser diagnostic for invalid XML.
  ///
  /// In en, this message translates to:
  /// **'Invalid XML: {message}'**
  String diagnosticInvalidXml(String message);

  /// Writerside parser diagnostic for an invalid writerside.cfg root element.
  ///
  /// In en, this message translates to:
  /// **'writerside.cfg root must be <ihp>.'**
  String get diagnosticWritersideConfigInvalidRoot;

  /// Writerside parser diagnostic for a snippets declaration without src.
  ///
  /// In en, this message translates to:
  /// **'snippets declaration is missing src.'**
  String get diagnosticWritersideConfigMissingSnippetsSrc;

  /// Writerside parser diagnostic for an instance-groups declaration without src.
  ///
  /// In en, this message translates to:
  /// **'instance-groups declaration is missing src.'**
  String get diagnosticWritersideConfigMissingInstanceGroupsSrc;

  /// Writerside parser diagnostic for an unsupported keymaps mode.
  ///
  /// In en, this message translates to:
  /// **'Unsupported keymaps mode: {mode}'**
  String diagnosticWritersideConfigInvalidKeymapsMode(String mode);

  /// Writerside parser diagnostic for an instance declaration without src.
  ///
  /// In en, this message translates to:
  /// **'Instance declaration is missing src.'**
  String get diagnosticWritersideConfigMissingInstanceSrc;

  /// Writerside parser diagnostic for a config with no instance.
  ///
  /// In en, this message translates to:
  /// **'writerside.cfg does not register an instance.'**
  String get diagnosticWritersideConfigMissingInstance;

  /// Writerside parser diagnostic for an invalid tree root element.
  ///
  /// In en, this message translates to:
  /// **'.tree root must be <instance-profile>.'**
  String get diagnosticWritersideTreeInvalidRoot;

  /// Writerside parser diagnostic for an instance profile without id.
  ///
  /// In en, this message translates to:
  /// **'Instance profile is missing id.'**
  String get diagnosticWritersideTreeMissingId;

  /// Writerside parser diagnostic for a tree filename and ID mismatch.
  ///
  /// In en, this message translates to:
  /// **'Tree file stem does not match instance id \"{id}\".'**
  String diagnosticWritersideTreeIdMismatch(String id);

  /// Writerside parser diagnostic for a tree missing start-page.
  ///
  /// In en, this message translates to:
  /// **'Non-library instance is missing start-page.'**
  String get diagnosticWritersideTreeMissingStartPage;

  /// Writerside diagnostic for a missing start page.
  ///
  /// In en, this message translates to:
  /// **'Start page \"{startPage}\" does not exist.'**
  String diagnosticWritersideStartPageMissing(String startPage);

  /// Writerside parser diagnostic for a duplicate topic in a TOC.
  ///
  /// In en, this message translates to:
  /// **'Topic \"{topic}\" appears more than once in this instance TOC.'**
  String diagnosticWritersideTreeDuplicateTopic(String topic);

  /// Writerside parser diagnostic for a malformed variable declaration.
  ///
  /// In en, this message translates to:
  /// **'Variable declaration must have name and value.'**
  String get diagnosticWritersideVariableMalformedDeclaration;

  /// Writerside parser diagnostic for a duplicate variable name.
  ///
  /// In en, this message translates to:
  /// **'Variable \"{name}\" is declared more than once.'**
  String diagnosticWritersideVariableDuplicateName(String name);

  /// Writerside parser diagnostic for a category without id.
  ///
  /// In en, this message translates to:
  /// **'Category is missing id.'**
  String get diagnosticWritersideCategoryMissingId;

  /// Writerside parser diagnostic for a duplicate category ID.
  ///
  /// In en, this message translates to:
  /// **'Category \"{id}\" is declared more than once.'**
  String diagnosticWritersideCategoryDuplicateId(String id);

  /// Writerside parser diagnostic for a duplicate category order.
  ///
  /// In en, this message translates to:
  /// **'Category order \"{order}\" is declared more than once.'**
  String diagnosticWritersideCategoryDuplicateOrder(String order);

  /// Writerside parser diagnostic for an invalid XML topic root.
  ///
  /// In en, this message translates to:
  /// **'.topic root must be <topic>.'**
  String get diagnosticWritersideTopicInvalidRoot;

  /// Writerside parser diagnostic for an XML topic missing root id.
  ///
  /// In en, this message translates to:
  /// **'XML topic is missing root id.'**
  String get diagnosticWritersideTopicMissingRootId;

  /// Writerside parser diagnostic for an XML topic root ID mismatch.
  ///
  /// In en, this message translates to:
  /// **'XML topic root id \"{id}\" must match filename \"{expectedId}\".'**
  String diagnosticWritersideTopicRootIdMismatch(String id, String expectedId);

  /// Writerside parser diagnostic for a duplicate XML element ID.
  ///
  /// In en, this message translates to:
  /// **'Element id \"{elementId}\" appears more than once.'**
  String diagnosticWritersideTopicDuplicateElementId(String elementId);

  /// Writerside parser diagnostic for an anchor without href.
  ///
  /// In en, this message translates to:
  /// **'<a> is missing href.'**
  String get diagnosticWritersideTopicAnchorMissingHref;

  /// Writerside module diagnostic for a missing writerside.cfg.
  ///
  /// In en, this message translates to:
  /// **'Writerside mode requires writerside.cfg.'**
  String get diagnosticWritersideConfigMissing;

  /// Writerside module diagnostic for a missing build config directory.
  ///
  /// In en, this message translates to:
  /// **'Configured build config directory is missing: {relativePath}'**
  String diagnosticWritersideConfigMissingBuildConfigDirectory(
    String relativePath,
  );

  /// Writerside module diagnostic for a missing API specifications directory.
  ///
  /// In en, this message translates to:
  /// **'Configured API specifications directory is missing: {relativePath}'**
  String diagnosticWritersideConfigMissingApiSpecificationsDirectory(
    String relativePath,
  );

  /// Writerside module diagnostic for a missing snippets directory.
  ///
  /// In en, this message translates to:
  /// **'Configured snippets directory is missing: {relativePath}'**
  String diagnosticWritersideConfigMissingSnippetsDirectory(
    String relativePath,
  );

  /// Writerside module diagnostic for a missing variables file.
  ///
  /// In en, this message translates to:
  /// **'Configured variables file is missing: {relativePath}'**
  String diagnosticWritersideConfigMissingVarsFile(String relativePath);

  /// Writerside module diagnostic for a missing categories file.
  ///
  /// In en, this message translates to:
  /// **'Configured categories file is missing: {relativePath}'**
  String diagnosticWritersideConfigMissingCategoriesFile(String relativePath);

  /// Writerside module diagnostic for a missing instance groups file.
  ///
  /// In en, this message translates to:
  /// **'Configured instance groups file is missing: {relativePath}'**
  String diagnosticWritersideConfigMissingInstanceGroupsFile(
    String relativePath,
  );

  /// Writerside module diagnostic for a missing registered instance tree.
  ///
  /// In en, this message translates to:
  /// **'Registered instance tree \"{source}\" does not exist.'**
  String diagnosticWritersideConfigMissingInstanceTree(String source);

  /// Writerside module diagnostic for a topic file read failure.
  ///
  /// In en, this message translates to:
  /// **'Could not read topic file: {error}'**
  String diagnosticWritersideTopicReadFailed(String error);

  /// Writerside module diagnostic for a missing default topics directory.
  ///
  /// In en, this message translates to:
  /// **'Default topics directory is missing: {relativePath}'**
  String diagnosticWritersideDefaultTopicsDirectoryMissing(String relativePath);

  /// Writerside module diagnostic for a missing topics directory.
  ///
  /// In en, this message translates to:
  /// **'Configured topics directory is missing: {relativePath}'**
  String diagnosticWritersideTopicsDirectoryMissing(String relativePath);

  /// Writerside module diagnostic for a missing images directory.
  ///
  /// In en, this message translates to:
  /// **'Configured images directory is missing: {relativePath}'**
  String diagnosticWritersideImagesDirectoryMissing(String relativePath);

  /// Writerside module diagnostic for a duplicate topic element ID.
  ///
  /// In en, this message translates to:
  /// **'Element id \"{id}\" appears more than once.'**
  String diagnosticWritersideTopicDuplicateId(String id);

  /// Invalid effective Writerside web filename diagnostic.
  ///
  /// In en, this message translates to:
  /// **'Instance \"{instanceId}\" publishes invalid web filename \"{webFileName}\" for topic \"{topic}\".'**
  String diagnosticWritersideWebFileNameInvalid(
    String instanceId,
    String webFileName,
    String topic,
  );

  /// Per-instance Writerside web filename collision diagnostic.
  ///
  /// In en, this message translates to:
  /// **'Instance \"{instanceId}\" publishes both \"{firstTopic}\" and \"{secondTopic}\" as \"{webFileName}\".'**
  String diagnosticWritersideWebFileNameCollision(
    String instanceId,
    String webFileName,
    String firstTopic,
    String secondTopic,
  );

  /// Writerside module diagnostic for a TOC reference to a missing topic.
  ///
  /// In en, this message translates to:
  /// **'TOC references missing topic \"{topic}\".'**
  String diagnosticWritersideTreeMissingTopic(String topic);

  /// Writerside module diagnostic for an invalid external href.
  ///
  /// In en, this message translates to:
  /// **'External href \"{href}\" is invalid.'**
  String diagnosticWritersideTreeInvalidHref(String href);

  /// Writerside module diagnostic for an undeclared variable.
  ///
  /// In en, this message translates to:
  /// **'Variable \"%{name}%\" is not declared.'**
  String diagnosticWritersideVariableUnresolved(String name);

  /// Writerside module diagnostic for an unresolved topic link.
  ///
  /// In en, this message translates to:
  /// **'Topic link \"{destination}\" does not resolve.'**
  String diagnosticWritersideTopicLinkUnresolved(String destination);

  /// Writerside module diagnostic for an unresolved topic anchor.
  ///
  /// In en, this message translates to:
  /// **'Anchor \"{anchor}\" does not exist in \"{targetName}\".'**
  String diagnosticWritersideAnchorUnresolved(String anchor, String targetName);

  /// Writerside module diagnostic for an include without a from attribute.
  ///
  /// In en, this message translates to:
  /// **'<include> is missing the from attribute.'**
  String get diagnosticWritersideIncludeMissingFrom;

  /// Writerside module diagnostic for a missing include source.
  ///
  /// In en, this message translates to:
  /// **'Include source \"{from}\" does not exist.'**
  String diagnosticWritersideIncludeSourceMissing(String from);

  /// Writerside module diagnostic for a missing include element.
  ///
  /// In en, this message translates to:
  /// **'Include element \"{elementId}\" does not exist in \"{from}\".'**
  String diagnosticWritersideIncludeElementMissing(
    String elementId,
    String from,
  );

  /// Writerside module diagnostic for an unresolved seealso category.
  ///
  /// In en, this message translates to:
  /// **'Seealso category \"{ref}\" is not declared.'**
  String diagnosticWritersideCategoryUnresolved(String ref);

  /// Writerside module diagnostic for an ambiguous topic reference.
  ///
  /// In en, this message translates to:
  /// **'Topic reference \"{reference}\" is ambiguous.'**
  String diagnosticWritersideTopicAmbiguousReference(String reference);

  /// Fallback text for an unknown diagnostic code.
  ///
  /// In en, this message translates to:
  /// **'Unknown diagnostic: {code}'**
  String diagnosticUnknown(String code);

  /// Close action label.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Git sidebar tab label.
  ///
  /// In en, this message translates to:
  /// **'Git'**
  String get git;

  /// Title for the Git diff viewer.
  ///
  /// In en, this message translates to:
  /// **'Git diff'**
  String get gitDiff;

  /// Menu action that opens the diff for a file in Git history.
  ///
  /// In en, this message translates to:
  /// **'Show diff'**
  String get gitShowDiff;

  /// Readable old-to-new line range shown for a Git diff hunk.
  ///
  /// In en, this message translates to:
  /// **'old {oldRange} → new {newRange}'**
  String gitDiffHunkRange(String oldRange, String newRange);

  /// Line range text for an empty side of a Git diff hunk.
  ///
  /// In en, this message translates to:
  /// **'no lines'**
  String get gitDiffNoLines;

  /// Git empty state title when Git cannot be used.
  ///
  /// In en, this message translates to:
  /// **'Git is unavailable'**
  String get gitUnavailableTitle;

  /// Git empty state message when Git cannot be used.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, other{Install Git or configure BusyMark to use an available Git executable. {reason}}}'**
  String gitUnavailableMessage(String reason);

  /// Concise exclusive Commit sidebar authorization explanation; passive metadata inspection is still restricted but possible.
  ///
  /// In en, this message translates to:
  /// **'Git operations require workspace trust.'**
  String get gitOperationsRequireTrust;

  /// Action tooltip and accessible name of the current-branch button; opens the complete Branches modal.
  ///
  /// In en, this message translates to:
  /// **'Manage branches'**
  String get gitManageBranches;

  /// Git empty state title shown before repository-controlled commands may run.
  ///
  /// In en, this message translates to:
  /// **'Trust this workspace for Git?'**
  String get gitTrustRequiredTitle;

  /// Confirmation explaining restricted passive inspection and authorization of potentially executable repository operations.
  ///
  /// In en, this message translates to:
  /// **'BusyMark can inspect limited repository metadata without trust. Granting trust enables Git operations for this repository that may execute configured hooks, filters, credential helpers, and signing tools.'**
  String get gitTrustRequiredMessage;

  /// Action label for trusting a workspace before enabling Git.
  ///
  /// In en, this message translates to:
  /// **'Trust workspace'**
  String get gitTrustWorkspace;

  /// Git empty state title for non-repository workspaces.
  ///
  /// In en, this message translates to:
  /// **'Not a Git repository'**
  String get gitNotRepositoryTitle;

  /// Git empty state message for non-repository workspaces.
  ///
  /// In en, this message translates to:
  /// **'This workspace is not inside a Git repository.'**
  String get gitNotRepositoryMessage;

  /// Action label for git init.
  ///
  /// In en, this message translates to:
  /// **'Initialize repository'**
  String get gitInitializeRepository;

  /// Detached HEAD label.
  ///
  /// In en, this message translates to:
  /// **'Detached HEAD'**
  String get gitDetachedHead;

  /// Detached HEAD label with short commit.
  ///
  /// In en, this message translates to:
  /// **'Detached at {commit}'**
  String gitDetachedHeadAt(String commit);

  /// Repository label when no upstream branch is configured.
  ///
  /// In en, this message translates to:
  /// **'No upstream'**
  String get gitNoUpstream;

  /// Count of local commits not pushed to the upstream branch.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unpushed commit} other{{count} unpushed commits}}'**
  String gitAheadCount(int count);

  /// Count of upstream commits not pulled into the local branch.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 commit to pull} other{{count} commits to pull}}'**
  String gitBehindCount(int count);

  /// Git clean state label.
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get gitClean;

  /// Git conflicts group label.
  ///
  /// In en, this message translates to:
  /// **'Conflicts'**
  String get gitConflicts;

  /// Git changes view label.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get gitChanges;

  /// Git staged changes group label.
  ///
  /// In en, this message translates to:
  /// **'Staged'**
  String get gitStaged;

  /// Git unstaged changes group label.
  ///
  /// In en, this message translates to:
  /// **'Unstaged'**
  String get gitUnstaged;

  /// Git history view label.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get gitHistory;

  /// Git branch menu label.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get gitBranches;

  /// Tooltip for the Git action menu button.
  ///
  /// In en, this message translates to:
  /// **'Git actions'**
  String get gitActions;

  /// Git pull action label.
  ///
  /// In en, this message translates to:
  /// **'Pull'**
  String get gitPull;

  /// Git fetch action label.
  ///
  /// In en, this message translates to:
  /// **'Fetch'**
  String get gitFetch;

  /// Git push action label.
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get gitPush;

  /// Git commit action label.
  ///
  /// In en, this message translates to:
  /// **'Commit'**
  String get gitCommit;

  /// Tooltip for staging a Git file.
  ///
  /// In en, this message translates to:
  /// **'Stage file'**
  String get gitSelectForCommit;

  /// Tooltip for unstaging a Git file.
  ///
  /// In en, this message translates to:
  /// **'Unstage file'**
  String get gitRemoveFromCommit;

  /// Action that rolls a tracked file back to HEAD.
  ///
  /// In en, this message translates to:
  /// **'Rollback'**
  String get gitDiscard;

  /// Action label for opening a file from a Git row or diff.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get gitOpenFile;

  /// Tooltip for marking a conflicted Git file as resolved.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get gitMarkResolved;

  /// Git untracked files group label.
  ///
  /// In en, this message translates to:
  /// **'Untracked'**
  String get gitUntracked;

  /// Commit message field label.
  ///
  /// In en, this message translates to:
  /// **'Commit message'**
  String get gitCommitMessage;

  /// Commit panel selected files section label.
  ///
  /// In en, this message translates to:
  /// **'Selected files'**
  String get gitCommitSelectedFiles;

  /// Commit validation error when the repository index is empty.
  ///
  /// In en, this message translates to:
  /// **'Stage at least one file before committing.'**
  String get gitCommitNoSelectedFiles;

  /// Number of repository files currently staged for commit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 staged file} other{{count} staged files}}'**
  String gitStagedFileCount(int count);

  /// Marker for a staged repository file outside the opened workspace.
  ///
  /// In en, this message translates to:
  /// **'Outside workspace'**
  String get gitOutsideWorkspace;

  /// Commit validation error when the message is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a commit message.'**
  String get gitCommitMessageRequired;

  /// Git create branch action label.
  ///
  /// In en, this message translates to:
  /// **'Create branch'**
  String get gitCreateBranch;

  /// Git branch dropdown action for creating a new branch.
  ///
  /// In en, this message translates to:
  /// **'New Branch'**
  String get gitNewBranch;

  /// Branch name field label.
  ///
  /// In en, this message translates to:
  /// **'Branch name'**
  String get gitBranchName;

  /// Git switch branch action label.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get gitSwitchBranch;

  /// Git empty state when there are no changes.
  ///
  /// In en, this message translates to:
  /// **'No changes'**
  String get gitNoChanges;

  /// Git empty state when history is empty.
  ///
  /// In en, this message translates to:
  /// **'No history'**
  String get gitNoHistory;

  /// Git empty state when branch list is empty.
  ///
  /// In en, this message translates to:
  /// **'No branches'**
  String get gitNoBranches;

  /// Git diff empty state.
  ///
  /// In en, this message translates to:
  /// **'No diff to show'**
  String get gitNoDiff;

  /// Git diff binary file message.
  ///
  /// In en, this message translates to:
  /// **'Binary file. BusyMark does not render binary patches.'**
  String get gitBinaryFile;

  /// Git diff binary file message with file size.
  ///
  /// In en, this message translates to:
  /// **'Binary file ({size} bytes). BusyMark does not render binary patches.'**
  String gitBinaryFileInfo(int size);

  /// Git diff banner for unsaved editor changes.
  ///
  /// In en, this message translates to:
  /// **'Unsaved editor changes are not included until saved.'**
  String get gitUnsavedChangesBanner;

  /// Confirmation title for discarding Git changes.
  ///
  /// In en, this message translates to:
  /// **'Discard Git changes?'**
  String get gitConfirmDiscardTitle;

  /// Confirmation body for discarding tracked changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{All staged and unstaged changes in the selected tracked file will be restored to HEAD.} other{All staged and unstaged changes in the selected tracked files will be restored to HEAD.}}'**
  String gitConfirmDiscardTracked(int count);

  /// Confirmation body for deleting untracked files.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The selected untracked file will be deleted.} other{The selected untracked files will be deleted.}}'**
  String gitConfirmDiscardUntracked(int count);

  /// Confirmation body for discarding mixed tracked and untracked files.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The selected file will be restored or deleted based on its Git status.} other{The selected files will be restored or deleted based on their Git status.}}'**
  String gitConfirmDiscardMixed(int count);

  /// Confirmation title for switching branches.
  ///
  /// In en, this message translates to:
  /// **'Switch to {branch}?'**
  String gitConfirmSwitchBranchTitle(String branch);

  /// Confirmation body for switching branches.
  ///
  /// In en, this message translates to:
  /// **'BusyMark will reload the workspace from disk after Git switches branches.'**
  String get gitConfirmSwitchBranchMessage;

  /// Confirmation title for pushing with set-upstream.
  ///
  /// In en, this message translates to:
  /// **'Set upstream branch?'**
  String get gitConfirmPushSetUpstreamTitle;

  /// Confirmation body for pushing with set-upstream.
  ///
  /// In en, this message translates to:
  /// **'This branch has no upstream. BusyMark can push {branch} and set its upstream when exactly one remote is configured.'**
  String gitConfirmPushSetUpstreamMessage(String branch);

  /// Project history action label.
  ///
  /// In en, this message translates to:
  /// **'Project History'**
  String get gitProjectHistory;

  /// Current file history action label.
  ///
  /// In en, this message translates to:
  /// **'File History'**
  String get gitFileHistory;

  /// File History empty state when no Markdown file is active.
  ///
  /// In en, this message translates to:
  /// **'File History requires an open Markdown file.'**
  String get gitFileHistoryRequiresOpenFile;

  /// Action to load another page of Git history.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get gitLoadMore;

  /// Historical comparison between a commit and its parent.
  ///
  /// In en, this message translates to:
  /// **'Changes in this commit'**
  String get gitChangesInCommit;

  /// Historical comparison between a commit and the working-tree file.
  ///
  /// In en, this message translates to:
  /// **'Compare with current'**
  String get gitCompareWithCurrent;

  /// Action to restore one file from a selected commit.
  ///
  /// In en, this message translates to:
  /// **'Restore this version'**
  String get gitRestoreVersion;

  /// Confirmation title for restoring a historical file version.
  ///
  /// In en, this message translates to:
  /// **'Restore this file version?'**
  String get gitConfirmRestoreTitle;

  /// Confirmation body for restoring a historical file version.
  ///
  /// In en, this message translates to:
  /// **'BusyMark will replace the current working-tree file with the selected committed version. The restored file will remain unstaged.'**
  String get gitConfirmRestoreMessage;

  /// Tooltip for actions on a selected Git commit.
  ///
  /// In en, this message translates to:
  /// **'Commit actions'**
  String get gitCommitActions;

  /// Project History action that moves the current branch to the selected commit.
  ///
  /// In en, this message translates to:
  /// **'Reset current branch to here…'**
  String get gitResetCurrentBranchToHere;

  /// Title for choosing how to reset the current branch to a selected commit.
  ///
  /// In en, this message translates to:
  /// **'Reset {branch} to {commit}?'**
  String gitResetCurrentBranchTitle(String branch, String commit);

  /// Explanation shown before resetting the current branch.
  ///
  /// In en, this message translates to:
  /// **'This moves branch {branch} to commit {commit}. Choose how Git updates the index and working tree.'**
  String gitResetCurrentBranchMessage(String branch, String commit);

  /// Action that confirms resetting the current Git branch.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get gitReset;

  /// Git soft reset mode label.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get gitResetModeSoft;

  /// Git soft reset mode explanation.
  ///
  /// In en, this message translates to:
  /// **'Move the branch only. Keep the index and working tree unchanged; differences from the selected commit remain staged.'**
  String get gitResetModeSoftDescription;

  /// Git mixed reset mode label.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get gitResetModeMixed;

  /// Git mixed reset mode explanation.
  ///
  /// In en, this message translates to:
  /// **'Move the branch and reset the index. Keep the working tree unchanged, leaving differences unstaged.'**
  String get gitResetModeMixedDescription;

  /// Git hard reset mode label.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get gitResetModeHard;

  /// Git hard reset mode explanation.
  ///
  /// In en, this message translates to:
  /// **'Move the branch and reset the index and working tree. Tracked changes are discarded; obstructing untracked files may be deleted.'**
  String get gitResetModeHardDescription;

  /// Git keep reset mode label.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get gitResetModeKeep;

  /// Git keep reset mode explanation.
  ///
  /// In en, this message translates to:
  /// **'Move the branch and reset tracked files while preserving local changes. Git aborts if those changes conflict with the reset.'**
  String get gitResetModeKeepDescription;

  /// Diff additions and deletions count.
  ///
  /// In en, this message translates to:
  /// **'+{additions} -{deletions}'**
  String gitAdditionsDeletions(int additions, int deletions);

  /// Tooltip for a file action menu.
  ///
  /// In en, this message translates to:
  /// **'File actions'**
  String get fileActions;

  /// Tooltip for a general action menu.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// Git file status label.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get gitStatusAdded;

  /// Git file status label.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get gitStatusDeleted;

  /// Git file status label.
  ///
  /// In en, this message translates to:
  /// **'Renamed'**
  String get gitStatusRenamed;

  /// Git file status label.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get gitStatusCopied;

  /// Git file status label.
  ///
  /// In en, this message translates to:
  /// **'Untracked'**
  String get gitStatusUntracked;

  /// Git file status label.
  ///
  /// In en, this message translates to:
  /// **'Conflicted'**
  String get gitStatusConflicted;

  /// Git file status label.
  ///
  /// In en, this message translates to:
  /// **'Ignored'**
  String get gitStatusIgnored;

  /// Git file status label.
  ///
  /// In en, this message translates to:
  /// **'Type changed'**
  String get gitStatusTypeChanged;

  /// Git file status label.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get gitStatusModified;

  /// Git file status label.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get gitStatusUnknown;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'Git is unavailable.'**
  String get gitErrorUnavailable;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'This workspace is not a Git repository.'**
  String get gitErrorNotRepository;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'BusyMark blocked an unsafe Git path.'**
  String get gitErrorUnsafePath;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid branch name.'**
  String get gitErrorInvalidBranchName;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'No Git remote is configured.'**
  String get gitErrorNoRemote;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'No upstream branch is configured.'**
  String get gitErrorNoUpstream;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'Multiple remotes are configured. Choose an upstream outside this BusyMark version.'**
  String get gitErrorMultipleRemotes;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'Save or discard BusyMark editor changes before switching branches.'**
  String get gitErrorDirtyWorkspace;

  /// Git reset error shown when the editor has unsaved content.
  ///
  /// In en, this message translates to:
  /// **'Save or discard BusyMark editor changes before resetting the current branch.'**
  String get gitErrorResetDirtyWorkspace;

  /// Git error shown when historical restoration is blocked because the current file is staged.
  ///
  /// In en, this message translates to:
  /// **'Unstage this file before restoring a historical version.'**
  String get gitErrorRestoreStagedFile;

  /// Git reset error shown while HEAD is detached.
  ///
  /// In en, this message translates to:
  /// **'Check out a branch before resetting it.'**
  String get gitErrorResetDetachedHead;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'Branch has diverged. Resolve merge or rebase outside this BusyMark version.'**
  String get gitErrorDiverged;

  /// Git error shown when no commit author identity is configured.
  ///
  /// In en, this message translates to:
  /// **'Git needs an author name and email address before it can commit.'**
  String get gitErrorAuthorIdentity;

  /// Title of the Git author identity recovery dialog.
  ///
  /// In en, this message translates to:
  /// **'Git Author Identity'**
  String get gitAuthorIdentityTitle;

  /// Explanation in the Git author identity recovery dialog.
  ///
  /// In en, this message translates to:
  /// **'Enter the identity Git should record on commits. BusyMark will save it and retry this commit.'**
  String get gitAuthorIdentityMessage;

  /// Git commit author name field label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get gitAuthorName;

  /// Git commit author email field label.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get gitAuthorEmail;

  /// Switch label for saving Git identity globally.
  ///
  /// In en, this message translates to:
  /// **'Use for all repositories'**
  String get gitAuthorIdentityGlobal;

  /// Description of global Git identity scope in the Snap.
  ///
  /// In en, this message translates to:
  /// **'When installed as a Snap, this applies to repositories opened in BusyMark.'**
  String get gitAuthorIdentityGlobalDescription;

  /// Action that saves Git author identity and retries a commit.
  ///
  /// In en, this message translates to:
  /// **'Save and Commit'**
  String get gitSaveIdentityAndCommit;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'Git authentication failed.'**
  String get gitErrorAuthentication;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'Git network operation failed.'**
  String get gitErrorNetwork;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'Git reported unresolved conflicts.'**
  String get gitErrorConflict;

  /// Git error message.
  ///
  /// In en, this message translates to:
  /// **'Git command failed.'**
  String get gitErrorCommandFailed;

  /// Syntax Reference dialog title and menu item.
  ///
  /// In en, this message translates to:
  /// **'Syntax Reference'**
  String get syntaxReference;

  /// Reference section title for Markdown block syntax.
  ///
  /// In en, this message translates to:
  /// **'Markdown Blocks'**
  String get syntaxReferenceMarkdownBlocks;

  /// Reference section description for Markdown block syntax.
  ///
  /// In en, this message translates to:
  /// **'Block structures supported in Markdown source and preview.'**
  String get syntaxReferenceMarkdownBlocksDescription;

  /// Reference section title for Markdown inline syntax.
  ///
  /// In en, this message translates to:
  /// **'Inline Markdown'**
  String get syntaxReferenceInlineFormatting;

  /// Reference section description for Markdown inline syntax.
  ///
  /// In en, this message translates to:
  /// **'Formatting that can appear inside paragraphs, list items, and table cells.'**
  String get syntaxReferenceInlineFormattingDescription;

  /// Reference section title for supported raw HTML block tags.
  ///
  /// In en, this message translates to:
  /// **'Raw HTML Blocks'**
  String get syntaxReferenceRawHtmlBlocks;

  /// Reference section description for supported raw HTML block tags.
  ///
  /// In en, this message translates to:
  /// **'Safe block-level HTML tags rendered through BusyMark preview widgets.'**
  String get syntaxReferenceRawHtmlBlocksDescription;

  /// Reference section title for supported raw HTML inline tags.
  ///
  /// In en, this message translates to:
  /// **'Raw HTML Inline Tags'**
  String get syntaxReferenceRawHtmlInline;

  /// Reference section description for supported raw HTML inline tags.
  ///
  /// In en, this message translates to:
  /// **'Safe inline HTML tags rendered without showing literal tags.'**
  String get syntaxReferenceRawHtmlInlineDescription;

  /// Reference row label for Markdown headings.
  ///
  /// In en, this message translates to:
  /// **'Headings'**
  String get syntaxReferenceHeadings;

  /// Reference row label for Markdown paragraphs.
  ///
  /// In en, this message translates to:
  /// **'Paragraphs'**
  String get syntaxReferenceParagraphs;

  /// Reference row label for list syntax.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get syntaxReferenceLists;

  /// Reference row label for HTML container tags.
  ///
  /// In en, this message translates to:
  /// **'Containers'**
  String get syntaxReferenceHtmlContainers;

  /// Reference row label for HTML text block tags.
  ///
  /// In en, this message translates to:
  /// **'Text blocks'**
  String get syntaxReferenceHtmlTextBlocks;

  /// Reference row label for HTML figure and image tags.
  ///
  /// In en, this message translates to:
  /// **'Figures and images'**
  String get syntaxReferenceHtmlFigures;

  /// Reference row label for HTML preformatted/code tags.
  ///
  /// In en, this message translates to:
  /// **'Preformatted code'**
  String get syntaxReferenceHtmlPreformatted;

  /// Reference row label for HTML details/summary tags.
  ///
  /// In en, this message translates to:
  /// **'Disclosure blocks'**
  String get syntaxReferenceHtmlDisclosure;

  /// Reference row label for HTML description list tags.
  ///
  /// In en, this message translates to:
  /// **'Description lists'**
  String get syntaxReferenceHtmlDescriptionLists;

  /// Reference row label for HTML inline formatting tags.
  ///
  /// In en, this message translates to:
  /// **'Formatting tags'**
  String get syntaxReferenceHtmlFormattingTags;

  /// Reference row label for HTML inline code-related tags.
  ///
  /// In en, this message translates to:
  /// **'Inline code tags'**
  String get syntaxReferenceHtmlInlineCodeTags;

  /// Reference row label for HTML inline semantic tags that render as text.
  ///
  /// In en, this message translates to:
  /// **'Semantic text tags'**
  String get syntaxReferenceHtmlNeutralInlineTags;

  /// Description of how BusyMark previews allowed raw HTML.
  ///
  /// In en, this message translates to:
  /// **'Allowed HTML is converted to BusyMark preview blocks, not rendered in a browser.'**
  String get syntaxReferenceSanitizedPreviewDescription;

  /// Description of raw HTML source preservation.
  ///
  /// In en, this message translates to:
  /// **'Unedited raw HTML is saved back exactly as source text.'**
  String get syntaxReferenceSourcePreservedDescription;

  /// Limitation for Markdown markers inside raw HTML.
  ///
  /// In en, this message translates to:
  /// **'Markdown markers inside raw HTML render as literal text.'**
  String get syntaxReferenceMarkdownInsideHtmlDescription;

  /// Description of raw HTML content blocked from preview.
  ///
  /// In en, this message translates to:
  /// **'Scripts, styles, frames, forms, SVG, MathML, events, and unsafe attributes are blocked.'**
  String get syntaxReferenceBlockedContentDescription;

  /// Limitation describing URL schemes accepted in raw HTML.
  ///
  /// In en, this message translates to:
  /// **'Links allow http, https, mailto, tel, relative, and fragment URLs; unsafe schemes are blocked.'**
  String get syntaxReferenceSafeUrlsDescription;

  /// Label for the Syntax Reference category selector.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get syntaxReferenceCategory;

  /// HTML category in the Syntax Reference.
  ///
  /// In en, this message translates to:
  /// **'HTML'**
  String get syntaxReferenceCategoryHtml;

  /// Diagrams and API category in the Syntax Reference.
  ///
  /// In en, this message translates to:
  /// **'Diagrams and API'**
  String get syntaxReferenceCategoryDiagramsAndApi;

  /// Mathematics category in the Syntax Reference.
  ///
  /// In en, this message translates to:
  /// **'Mathematics'**
  String get syntaxReferenceCategoryMathematics;

  /// Label for a syntax example.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get syntaxReferenceExample;

  /// Label for accepted syntax identifiers and aliases.
  ///
  /// In en, this message translates to:
  /// **'Identifiers and aliases'**
  String get syntaxReferenceIdentifiers;

  /// Label for the document types where syntax is recognized.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get syntaxReferenceScope;

  /// Label for a concise BusyMark-specific syntax limitation.
  ///
  /// In en, this message translates to:
  /// **'BusyMark limitation'**
  String get syntaxReferenceLimitation;

  /// Action that opens official external documentation.
  ///
  /// In en, this message translates to:
  /// **'Official documentation'**
  String get syntaxReferenceOfficialDocumentation;

  /// Scope label for syntax recognized only in Writerside Markdown.
  ///
  /// In en, this message translates to:
  /// **'Writerside Markdown only'**
  String get syntaxReferenceScopeWritersideMarkdown;

  /// Scope label for syntax recognized in Writerside Markdown and XML topics.
  ///
  /// In en, this message translates to:
  /// **'Writerside Markdown and Writerside XML only'**
  String get syntaxReferenceScopeWritersideMarkdownAndXml;

  /// Introduction to the Markdown syntax category.
  ///
  /// In en, this message translates to:
  /// **'The core Markdown forms BusyMark can author and preview.'**
  String get syntaxReferenceMarkdownDescription;

  /// Short localized paragraph used as a Markdown syntax example.
  ///
  /// In en, this message translates to:
  /// **'A paragraph of text.'**
  String get syntaxReferenceParagraphExample;

  /// BusyMark limitation for Markdown table syntax.
  ///
  /// In en, this message translates to:
  /// **'Tables use GitHub Flavored Markdown pipe syntax.'**
  String get syntaxReferenceTableLimitation;

  /// Accepted hard-line-break forms. Keep the backslash and HTML tag exact.
  ///
  /// In en, this message translates to:
  /// **'two trailing spaces, \\, <br>'**
  String get syntaxReferenceHardBreakIdentifiers;

  /// Introduction to the HTML syntax category.
  ///
  /// In en, this message translates to:
  /// **'BusyMark accepts a focused safe subset of raw HTML in Markdown source.'**
  String get syntaxReferenceHtmlDescription;

  /// Introduction and fence behavior for diagrams and OpenAPI.
  ///
  /// In en, this message translates to:
  /// **'Fenced Mermaid, PlantUML, D2, and OpenAPI work in Markdown source. Fence identifiers are case-insensitive, and BusyMark preserves their original spelling.'**
  String get syntaxReferenceDiagramsDescription;

  /// Mermaid feature title. Keep the product name exact.
  ///
  /// In en, this message translates to:
  /// **'Mermaid'**
  String get syntaxReferenceMermaid;

  /// PlantUML feature title. Keep the product name exact.
  ///
  /// In en, this message translates to:
  /// **'PlantUML'**
  String get syntaxReferencePlantUml;

  /// D2 feature title. Keep the product name exact.
  ///
  /// In en, this message translates to:
  /// **'D2'**
  String get syntaxReferenceD2;

  /// OpenAPI feature title. Keep the product name exact.
  ///
  /// In en, this message translates to:
  /// **'OpenAPI'**
  String get syntaxReferenceOpenApi;

  /// BusyMark limitation for OpenAPI source recognition.
  ///
  /// In en, this message translates to:
  /// **'Use fenced YAML or JSON content. BusyMark does not treat an arbitrary whole-file YAML or JSON document as an OpenAPI reference.'**
  String get syntaxReferenceOpenApiLimitation;

  /// Feature title for Writerside semantic diagram code blocks.
  ///
  /// In en, this message translates to:
  /// **'Semantic diagram code blocks'**
  String get syntaxReferenceSemanticDiagramBlocks;

  /// BusyMark boundary for Writerside semantic diagram code blocks.
  ///
  /// In en, this message translates to:
  /// **'Semantic code-block and src forms support Mermaid, PlantUML, and D2, not OpenAPI, and only inside Writerside projects.'**
  String get syntaxReferenceSemanticDiagramLimitation;

  /// Feature title for Writerside referenced diagram files.
  ///
  /// In en, this message translates to:
  /// **'Referenced diagram source'**
  String get syntaxReferenceReferencedDiagramSource;

  /// BusyMark boundary for Writerside referenced diagram paths.
  ///
  /// In en, this message translates to:
  /// **'Paths must be relative and remain inside the opened Writerside project; the fence-plus-src form is Writerside Markdown only.'**
  String get syntaxReferenceReferencedDiagramLimitation;

  /// Introduction to the mathematics syntax category.
  ///
  /// In en, this message translates to:
  /// **'BusyMark supports TeX expressions, not complete TeX or LaTeX documents.'**
  String get syntaxReferenceMathematicsDescription;

  /// Feature title for inline dollar-delimited math.
  ///
  /// In en, this message translates to:
  /// **'Inline math'**
  String get syntaxReferenceInlineMath;

  /// Feature title for GitHub dollar/backtick math syntax.
  ///
  /// In en, this message translates to:
  /// **'GitHub dollar/backtick math'**
  String get syntaxReferenceGithubMath;

  /// Feature title for double-dollar display math.
  ///
  /// In en, this message translates to:
  /// **'Display math'**
  String get syntaxReferenceDisplayMath;

  /// Feature title for a fenced code block identified by math. Keep math exact.
  ///
  /// In en, this message translates to:
  /// **'math fence'**
  String get syntaxReferenceMathFence;

  /// Feature title for a Writerside fenced code block identified by tex. Keep tex exact.
  ///
  /// In en, this message translates to:
  /// **'tex fence'**
  String get syntaxReferenceTexFence;

  /// BusyMark boundary for unsupported Markdown math delimiters. Keep delimiter tokens exact.
  ///
  /// In en, this message translates to:
  /// **'BusyMark does not recognize \\(...\\) or \\[...\\] as Markdown math delimiters.'**
  String get syntaxReferenceMathDelimitersLimitation;

  /// BusyMark boundary for tex fences outside Writerside.
  ///
  /// In en, this message translates to:
  /// **'Outside Writerside mode, a tex fence remains an ordinary code block.'**
  String get syntaxReferenceTexFenceLimitation;

  /// Feature title for the Writerside math semantic element.
  ///
  /// In en, this message translates to:
  /// **'Writerside math element'**
  String get syntaxReferenceWritersideMathElement;

  /// Clarifies that Writerside math is not raw HTML MathML.
  ///
  /// In en, this message translates to:
  /// **'The math element is semantic Writerside syntax, not permitted raw HTML MathML.'**
  String get syntaxReferenceWritersideMathElementLimitation;

  /// Feature title for semantic Writerside TeX code blocks.
  ///
  /// In en, this message translates to:
  /// **'Semantic TeX code block'**
  String get syntaxReferenceSemanticTexBlock;

  /// Introduction to the Writerside syntax category.
  ///
  /// In en, this message translates to:
  /// **'These focused extensions are interpreted only inside opened Writerside projects.'**
  String get syntaxReferenceWritersideDescription;

  /// Feature title for Writerside blockquote admonitions.
  ///
  /// In en, this message translates to:
  /// **'Admonition blockquote'**
  String get syntaxReferenceAdmonitionBlockquote;

  /// BusyMark boundary for Writerside blockquote admonitions.
  ///
  /// In en, this message translates to:
  /// **'A plain blockquote is a tip in Writerside Markdown; it remains an ordinary quote in ordinary Markdown.'**
  String get syntaxReferenceAdmonitionLimitation;

  /// Feature title for Writerside semantic admonition elements.
  ///
  /// In en, this message translates to:
  /// **'Semantic admonitions'**
  String get syntaxReferenceSemanticAdmonitions;

  /// BusyMark boundary for Writerside-only semantic markup.
  ///
  /// In en, this message translates to:
  /// **'Ordinary Markdown does not interpret these Writerside semantic elements.'**
  String get syntaxReferenceSemanticMarkupLimitation;

  /// Feature title for a collapsible Writerside Markdown heading.
  ///
  /// In en, this message translates to:
  /// **'Collapsible heading'**
  String get syntaxReferenceCollapsibleHeading;

  /// Feature title for a collapsible Writerside Markdown code fence.
  ///
  /// In en, this message translates to:
  /// **'Collapsible code fence'**
  String get syntaxReferenceCollapsibleCode;

  /// Feature title for supported semantic Writerside collapsible forms.
  ///
  /// In en, this message translates to:
  /// **'Semantic collapsible content'**
  String get syntaxReferenceSemanticCollapsibles;

  /// Focused BusyMark boundary for semantic collapsible forms.
  ///
  /// In en, this message translates to:
  /// **'BusyMark supports collapsible chapter, procedure, code-block, and definition-list forms, not the full Writerside catalog.'**
  String get syntaxReferenceSemanticCollapsiblesLimitation;

  /// Feature title for Writerside semantic math and diagram code blocks.
  ///
  /// In en, this message translates to:
  /// **'Semantic code blocks for math and diagrams'**
  String get syntaxReferenceSemanticCodeBlocks;

  /// Feature title for Writerside semantic video elements.
  ///
  /// In en, this message translates to:
  /// **'Writerside video'**
  String get syntaxReferenceVideo;

  /// BusyMark boundary for Writerside local and hosted video sources.
  ///
  /// In en, this message translates to:
  /// **'Local video uses a local preview-src image; hosted video sources must be supported HTTPS YouTube or Vimeo URLs.'**
  String get syntaxReferenceVideoLimitation;

  /// Menu action and dialog title for exporting the active document or Writerside module as PDF.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get exportAsPdf;

  /// Introductory text in the PDF export options dialog.
  ///
  /// In en, this message translates to:
  /// **'Choose the page layout for a polished, self-contained PDF.'**
  String get pdfExportDescription;

  /// Privacy note explaining image handling during PDF export.
  ///
  /// In en, this message translates to:
  /// **'Remote images are not downloaded during export. Local images are included when available.'**
  String get pdfRemoteImagesNote;

  /// PDF export page-size setting.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get pdfPageSize;

  /// A4 PDF page-size option.
  ///
  /// In en, this message translates to:
  /// **'A4'**
  String get pdfPageSizeA4;

  /// US Letter PDF page-size option.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get pdfPageSizeLetter;

  /// PDF export page-orientation setting.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get pdfOrientation;

  /// Portrait PDF page-orientation option.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get pdfPortrait;

  /// Landscape PDF page-orientation option.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get pdfLandscape;

  /// PDF export page-margin setting.
  ///
  /// In en, this message translates to:
  /// **'Margins'**
  String get pdfMargins;

  /// Narrow PDF page-margin option.
  ///
  /// In en, this message translates to:
  /// **'Narrow'**
  String get pdfMarginNarrow;

  /// Normal PDF page-margin option.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get pdfMarginNormal;

  /// Wide PDF page-margin option.
  ///
  /// In en, this message translates to:
  /// **'Wide'**
  String get pdfMarginWide;

  /// Toggle for page numbers in an exported PDF.
  ///
  /// In en, this message translates to:
  /// **'Include page numbers'**
  String get pdfIncludePageNumbers;

  /// Button label that starts an export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// Output format selector in the export dialog.
  ///
  /// In en, this message translates to:
  /// **'Output format'**
  String get exportFormat;

  /// Progress dialog title while a PDF is being exported.
  ///
  /// In en, this message translates to:
  /// **'Exporting PDF…'**
  String get exportingPdf;

  /// File picker label for PDF documents.
  ///
  /// In en, this message translates to:
  /// **'PDF document'**
  String get fileTypePdf;

  /// PDF export success message.
  ///
  /// In en, this message translates to:
  /// **'{fileName} was exported.'**
  String pdfExported(String fileName);

  /// PDF export success message when some content fell back or was omitted.
  ///
  /// In en, this message translates to:
  /// **'{fileName} was exported with {count, plural, =1{1 warning} other{{count} warnings}}.'**
  String pdfExportedWithWarnings(String fileName, int count);

  /// Error shown when the bundled PDF compiler is unavailable.
  ///
  /// In en, this message translates to:
  /// **'The PDF export component is missing. Reinstall BusyMark and try again.'**
  String get pdfExportUnavailable;

  /// Error shown when PDF compilation times out.
  ///
  /// In en, this message translates to:
  /// **'PDF export took too long and was stopped.'**
  String get pdfExportTimedOut;

  /// Generic PDF export failure message.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not export this document as PDF.'**
  String get pdfExportFailed;

  /// Status shown while a fenced visualization is rendering.
  ///
  /// In en, this message translates to:
  /// **'Rendering…'**
  String get visualizationRendering;

  /// Status shown when a visualization displays its last valid result while newer source renders or is invalid.
  ///
  /// In en, this message translates to:
  /// **'Showing the last valid render'**
  String get visualizationStale;

  /// Action that reveals the original source fence for a visualization.
  ///
  /// In en, this message translates to:
  /// **'Show source'**
  String get visualizationShowSource;

  /// Action that returns from visualization source to its rendered output.
  ///
  /// In en, this message translates to:
  /// **'Show render'**
  String get visualizationShowRender;

  /// Action that resets diagram zoom to fit its card.
  ///
  /// In en, this message translates to:
  /// **'Fit to width'**
  String get visualizationFitWidth;

  /// Action that saves a rendered diagram as an SVG or PNG file.
  ///
  /// In en, this message translates to:
  /// **'Save image'**
  String get visualizationSaveImage;

  /// Action that copies a rendered diagram to the image clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy image'**
  String get visualizationCopyImage;

  /// Confirmation after copying a rendered diagram to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Image copied'**
  String get visualizationImageCopied;

  /// Action that opens the complete interactive OpenAPI reference window.
  ///
  /// In en, this message translates to:
  /// **'Open API Reference'**
  String get visualizationOpenApiReference;

  /// OpenAPI validation success state.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get visualizationValid;

  /// OpenAPI validation failure state.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get visualizationInvalid;

  /// OpenAPI server count label.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get visualizationServers;

  /// OpenAPI path count label.
  ///
  /// In en, this message translates to:
  /// **'Paths'**
  String get visualizationPaths;

  /// OpenAPI operation count label.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get visualizationOperations;

  /// OpenAPI tag summary label.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get visualizationTags;

  /// Empty state for the filtered OpenAPI operation list.
  ///
  /// In en, this message translates to:
  /// **'No matching operations'**
  String get visualizationNoOperations;

  /// Hint for the OpenAPI operation search field.
  ///
  /// In en, this message translates to:
  /// **'Search operations'**
  String get visualizationSearchOperations;

  /// Fallback message for a failed visualization render.
  ///
  /// In en, this message translates to:
  /// **'This visualization could not be rendered.'**
  String get visualizationRenderFailed;

  /// Action that retries a failed visualization render.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get visualizationRetry;

  /// Confirmation after saving a rendered diagram.
  ///
  /// In en, this message translates to:
  /// **'Saved {fileName}'**
  String visualizationSaved(String fileName);

  /// Keyboard-shortcut description for PDF export.
  ///
  /// In en, this message translates to:
  /// **'Export the active document or Writerside module as a PDF.'**
  String get shortcutExportPdfDescription;

  /// Heading for the Writerside instances shown in the Topics sidebar.
  ///
  /// In en, this message translates to:
  /// **'Instances'**
  String get instances;

  /// Action that creates a Writerside instance.
  ///
  /// In en, this message translates to:
  /// **'New instance'**
  String get newInstance;

  /// Action that creates a Writerside library instance for reusable TOC sections.
  ///
  /// In en, this message translates to:
  /// **'New TOC library'**
  String get newTocLibrary;

  /// Action and dialog title for editing a Writerside instance.
  ///
  /// In en, this message translates to:
  /// **'Edit instance'**
  String get editInstance;

  /// Action that opens the selected Writerside instance tree file.
  ///
  /// In en, this message translates to:
  /// **'Open TOC File'**
  String get openTocFile;

  /// Dialog title for creating a Writerside instance.
  ///
  /// In en, this message translates to:
  /// **'Create instance'**
  String get createInstance;

  /// Dialog title for creating a Writerside TOC library instance.
  ///
  /// In en, this message translates to:
  /// **'Create TOC library'**
  String get createTocLibrary;

  /// Group title for choosing the initial content of a Writerside instance.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get instanceContent;

  /// Field for choosing how a Writerside instance is initialized.
  ///
  /// In en, this message translates to:
  /// **'Create from'**
  String get instanceContentSource;

  /// Option to create a Writerside instance without imported topics.
  ///
  /// In en, this message translates to:
  /// **'Empty instance'**
  String get emptyInstance;

  /// Option to initialize a Writerside instance from Markdown files.
  ///
  /// In en, this message translates to:
  /// **'Local Markdown files'**
  String get markdownFiles;

  /// Action to choose a folder containing Markdown files.
  ///
  /// In en, this message translates to:
  /// **'Choose Markdown folder'**
  String get chooseMarkdownFolder;

  /// Validation shown when an imported instance has no source folder.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder containing Markdown files.'**
  String get errorWritersideInstanceImportSourceRequired;

  /// Group title for the local appearance of a Writerside instance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get instanceAppearance;

  /// Writerside instance icon-color field.
  ///
  /// In en, this message translates to:
  /// **'Icon color'**
  String get instanceColor;

  /// Writerside instance version field.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get instanceVersion;

  /// Explanation of an inherited Writerside project version.
  ///
  /// In en, this message translates to:
  /// **'The project version is {version} when this field is empty.'**
  String instanceVersionInherited(String version);

  /// Writerside instance publication web-path field.
  ///
  /// In en, this message translates to:
  /// **'Web path'**
  String get instanceWebPath;

  /// Writerside instance status field.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get instanceStatus;

  /// Regular Writerside instance status.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get instanceStatusRelease;

  /// Writerside early-access instance status.
  ///
  /// In en, this message translates to:
  /// **'Early access'**
  String get instanceStatusEap;

  /// Writerside deprecated instance status.
  ///
  /// In en, this message translates to:
  /// **'Deprecated'**
  String get instanceStatusDeprecated;

  /// Per-instance Writerside search-engine indexing setting.
  ///
  /// In en, this message translates to:
  /// **'Allow search engine indexing'**
  String get allowSearchEngineIndexing;

  /// Description of the Writerside indexing setting.
  ///
  /// In en, this message translates to:
  /// **'Allow external search engines to index this output.'**
  String get allowSearchEngineIndexingDescription;

  /// Per-instance Writerside offline artifact setting.
  ///
  /// In en, this message translates to:
  /// **'Offline artifact'**
  String get offlineArtifact;

  /// Description of the Writerside offline artifact setting.
  ///
  /// In en, this message translates to:
  /// **'Bundle resources so the built documentation is self-contained.'**
  String get offlineArtifactDescription;

  /// Group title for Writerside instance build and publication settings.
  ///
  /// In en, this message translates to:
  /// **'Output settings'**
  String get instanceOutputSettings;

  /// Group title for the source directory of a Writerside Markdown import.
  ///
  /// In en, this message translates to:
  /// **'Markdown source'**
  String get markdownImportSource;

  /// Group title for files selected for a Writerside Markdown import.
  ///
  /// In en, this message translates to:
  /// **'Markdown files'**
  String get markdownImportFiles;

  /// Action that clears all items in a multiple selection.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get selectNone;

  /// Count of discovered Markdown import files.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Markdown file found} other{{count} Markdown files found}}'**
  String markdownFilesFound(int count);

  /// Empty state for a Writerside Markdown import source.
  ///
  /// In en, this message translates to:
  /// **'No Markdown files were found in this directory.'**
  String get noMarkdownFilesFound;

  /// Option to copy media used by imported Markdown files.
  ///
  /// In en, this message translates to:
  /// **'Copy referenced media'**
  String get copyReferencedMedia;

  /// Description of the Writerside Markdown media import option.
  ///
  /// In en, this message translates to:
  /// **'Copy local images and video referenced by the selected files while preserving relative paths.'**
  String get copyReferencedMediaDescription;

  /// Confirmation title before refactoring a Writerside instance ID.
  ///
  /// In en, this message translates to:
  /// **'Rename instance ID?'**
  String get instanceIdRenameWarningTitle;

  /// Warning shown before a Writerside instance ID refactor.
  ///
  /// In en, this message translates to:
  /// **'BusyMark will rename the .tree file and update Writerside project references from “{oldId}” to “{newId}”. Publication scripts are not changed and must be updated separately.'**
  String instanceIdRenameWarning(String oldId, String newId);

  /// Confirmation action for a Writerside instance ID refactor.
  ///
  /// In en, this message translates to:
  /// **'Rename and update references'**
  String get renameAndUpdateReferences;

  /// Explanation shown while creating a Writerside TOC library.
  ///
  /// In en, this message translates to:
  /// **'A TOC library stores reusable sections and does not produce its own output.'**
  String get tocLibraryDescription;

  /// Default name for a new Writerside TOC library instance.
  ///
  /// In en, this message translates to:
  /// **'Shared TOC'**
  String get defaultTocLibraryName;

  /// Automatic Writerside instance icon color option.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get instanceColorAutomatic;

  /// Blue Writerside instance icon color option.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get instanceColorBlue;

  /// Green Writerside instance icon color option.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get instanceColorGreen;

  /// Orange Writerside instance icon color option.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get instanceColorOrange;

  /// Purple Writerside instance icon color option.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get instanceColorPurple;

  /// Red Writerside instance icon color option.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get instanceColorRed;

  /// Teal Writerside instance icon color option.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get instanceColorTeal;

  /// Yellow Writerside instance icon color option.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get instanceColorYellow;

  /// Validation error for an empty Writerside instance name.
  ///
  /// In en, this message translates to:
  /// **'Enter an instance name.'**
  String get errorWritersideInstanceNameRequired;

  /// Error for a duplicate Writerside instance ID.
  ///
  /// In en, this message translates to:
  /// **'An instance with ID “{id}” already exists.'**
  String errorWritersideInstanceIdExists(String id);

  /// Error for an existing Writerside instance tree path.
  ///
  /// In en, this message translates to:
  /// **'The instance tree already exists: {path}'**
  String errorWritersideInstanceTreeExists(String path);

  /// Error for a missing Writerside Markdown import source.
  ///
  /// In en, this message translates to:
  /// **'The Markdown source directory does not exist: {path}'**
  String errorWritersideInstanceImportSourceMissing(String path);

  /// Validation error when no Markdown import files are selected.
  ///
  /// In en, this message translates to:
  /// **'Select at least one Markdown file to import.'**
  String get errorWritersideInstanceImportSelectionRequired;

  /// Error for an invalid Writerside Markdown import file.
  ///
  /// In en, this message translates to:
  /// **'This is not a readable Markdown file inside the selected source: {path}'**
  String errorWritersideInstanceImportFileInvalid(String path);

  /// Error for a colliding Writerside Markdown import target.
  ///
  /// In en, this message translates to:
  /// **'Import would overwrite an existing project file: {path}'**
  String errorWritersideInstanceImportTargetExists(String path);

  /// Concurrent-change error for a Writerside instance mutation.
  ///
  /// In en, this message translates to:
  /// **'Instance files changed on disk. Review them and try again.'**
  String get errorWritersideInstanceFilesChanged;

  /// Error when a Writerside instance mutation rollback is incomplete.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not completely roll back the instance change. Review these files before continuing: {paths}'**
  String errorWritersideInstanceRollbackFailed(String paths);

  /// Error when Markdown import is requested for a TOC library.
  ///
  /// In en, this message translates to:
  /// **'A TOC library cannot import Markdown topics.'**
  String get errorWritersideInstanceLibraryImport;

  /// Validation error for an invalid Writerside instance web path.
  ///
  /// In en, this message translates to:
  /// **'The web path must be a single line.'**
  String get errorWritersideInstanceWebPathInvalid;

  /// Error when an instance tree, project config, or build profiles file cannot be safely edited.
  ///
  /// In en, this message translates to:
  /// **'The Writerside instance configuration is invalid. Correct its diagnostics and try again.'**
  String get errorWritersideInstanceConfigurationInvalid;

  /// Error when a temporary file for an instance mutation cannot be created.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not stage the instance changes safely.'**
  String get errorWritersideInstanceTemporaryFile;

  /// Diagnostic for an unsupported Writerside instance status.
  ///
  /// In en, this message translates to:
  /// **'Unknown instance status “{status}”. Use release, eap, or deprecated.'**
  String diagnosticWritersideTreeInvalidStatus(String status);

  /// Diagnostic for a duplicate Writerside instance ID.
  ///
  /// In en, this message translates to:
  /// **'The instance ID “{id}” is used by more than one tree file.'**
  String diagnosticWritersideDuplicateInstanceId(String id);

  /// Diagnostic for an invalid Writerside build profiles root.
  ///
  /// In en, this message translates to:
  /// **'buildprofiles.xml must have a <buildprofiles> root element.'**
  String get diagnosticWritersideBuildProfilesInvalidRoot;

  /// Diagnostic for an invalid Writerside build profile Boolean.
  ///
  /// In en, this message translates to:
  /// **'The {name} value “{value}” must be true or false.'**
  String diagnosticWritersideBuildProfilesInvalidBoolean(
    String name,
    String value,
  );

  /// Diagnostic for a Writerside build profile without an instance attribute.
  ///
  /// In en, this message translates to:
  /// **'A <build-profile> element must specify an instance ID.'**
  String get diagnosticWritersideBuildProfileMissingInstance;

  /// Diagnostic for an incomplete Writerside tree include.
  ///
  /// In en, this message translates to:
  /// **'A tree <include> must specify both from and element-id.'**
  String get diagnosticWritersideTreeInvalidInclude;

  /// Diagnostic for a Writerside tree snippet without an ID.
  ///
  /// In en, this message translates to:
  /// **'A tree <snippet> must specify an id.'**
  String get diagnosticWritersideTreeMissingSnippetId;

  /// Diagnostic for an incomplete Writerside ref/in pair.
  ///
  /// In en, this message translates to:
  /// **'A cross-instance TOC reference must specify both ref and in.'**
  String get diagnosticWritersideTreeInvalidCrossInstanceReference;

  /// Diagnostic for conflicting Writerside TOC targets.
  ///
  /// In en, this message translates to:
  /// **'A TOC element cannot target more than one topic, reference, link, or redirect.'**
  String get diagnosticWritersideTreeConflictingTargets;

  /// Diagnostic for a duplicate Writerside tree element ID.
  ///
  /// In en, this message translates to:
  /// **'Tree element ID “{id}” is declared more than once.'**
  String diagnosticWritersideTreeDuplicateElementId(String id);

  /// Diagnostic for an invalid Writerside instance groups root.
  ///
  /// In en, this message translates to:
  /// **'The instance groups file must have an <instance-groups> root element.'**
  String get diagnosticWritersideInstanceGroupsInvalidRoot;

  /// Diagnostic for an invalid Writerside instance group.
  ///
  /// In en, this message translates to:
  /// **'An instance group must specify a non-empty id and instances list.'**
  String get diagnosticWritersideInstanceGroupInvalid;

  /// Diagnostic for a duplicate Writerside instance group ID.
  ///
  /// In en, this message translates to:
  /// **'Instance group ID “{id}” is declared more than once.'**
  String diagnosticWritersideInstanceGroupDuplicateId(String id);

  /// Diagnostic for a tree include from another Writerside module.
  ///
  /// In en, this message translates to:
  /// **'TOC include “{source}#{id}” belongs to external module “{origin}” and cannot be expanded in this workspace.'**
  String diagnosticWritersideExternalTreeInclude(
    String source,
    String id,
    String origin,
  );

  /// Diagnostic for a missing reusable tree element.
  ///
  /// In en, this message translates to:
  /// **'Tree element “{id}” does not exist in registered tree “{source}”.'**
  String diagnosticWritersideTreeIncludeElementMissing(
    String source,
    String id,
  );

  /// Diagnostic for a circular Writerside tree include.
  ///
  /// In en, this message translates to:
  /// **'Tree include “{source}#{id}” creates a cycle.'**
  String diagnosticWritersideTreeCircularInclude(String source, String id);

  /// Diagnostic for an unknown Writerside instance group.
  ///
  /// In en, this message translates to:
  /// **'Instance condition references unknown group “@{group}”.'**
  String diagnosticWritersideUnknownInstanceGroup(String group);

  /// Diagnostic for a missing Writerside reference instance.
  ///
  /// In en, this message translates to:
  /// **'Cross-instance reference targets unknown instance “{instance}”.'**
  String diagnosticWritersideReferenceInstanceMissing(String instance);

  /// Diagnostic for a missing topic in a cross-instance Writerside reference.
  ///
  /// In en, this message translates to:
  /// **'Topic “{topic}” is not in referenced instance “{instance}”.'**
  String diagnosticWritersideReferenceTopicMissing(
    String topic,
    String instance,
  );

  /// Button label that downloads a required component.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// Menu action and dialog title for exporting a Writerside instance as PDF.
  ///
  /// In en, this message translates to:
  /// **'Export Writerside as PDF'**
  String get exportWritersideAsPdf;

  /// Group title for selecting Writerside PDF content.
  ///
  /// In en, this message translates to:
  /// **'Export content'**
  String get writersidePdfContent;

  /// Writerside PDF page settings group title.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get writersidePdfPage;

  /// Progress title while building a Writerside PDF.
  ///
  /// In en, this message translates to:
  /// **'Exporting Writerside PDF…'**
  String get exportingWritersidePdf;

  /// Settings section and editing menu label for artificial-intelligence features.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get ai;

  /// AI provider option for a loopback Ollama service.
  ///
  /// In en, this message translates to:
  /// **'Local Ollama'**
  String get aiLocalOllama;

  /// AI provider option that disables AI features.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get aiDisabled;

  /// Privacy disclosure for explicit AI editing with selected-provider context visibility.
  ///
  /// In en, this message translates to:
  /// **'AI editing is explicit. BusyMark sends only the context shown for the selected provider and never applies a proposal without review.'**
  String get aiExplicitEditingDescription;

  /// Label for an AI provider selection.
  ///
  /// In en, this message translates to:
  /// **'AI provider'**
  String get aiProvider;

  /// Settings label for the provider selected by default for AI actions.
  ///
  /// In en, this message translates to:
  /// **'Default provider'**
  String get aiDefaultProvider;

  /// Settings label for choosing which AI provider configuration to edit.
  ///
  /// In en, this message translates to:
  /// **'Configure provider'**
  String get aiConfigureProvider;

  /// Dialog title shown before selecting the AI provider for an action.
  ///
  /// In en, this message translates to:
  /// **'Choose AI provider'**
  String get aiChooseProvider;

  /// Settings label for the local Ollama origin.
  ///
  /// In en, this message translates to:
  /// **'Ollama endpoint'**
  String get aiOllamaEndpoint;

  /// Settings label for the installed Ollama model.
  ///
  /// In en, this message translates to:
  /// **'Ollama model'**
  String get aiOllamaModel;

  /// Button that verifies generation with the configured AI provider and model.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get aiTestConnection;

  /// Status while BusyMark verifies the configured AI provider and model.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get aiTestingConnection;

  /// Successful Ollama connection status.
  ///
  /// In en, this message translates to:
  /// **'Connected. {count, plural, =1{1 installed model found} other{{count} installed models found}}.'**
  String aiConnectionReady(int count);

  /// AI model setting shown before a model has been selected or discovered.
  ///
  /// In en, this message translates to:
  /// **'No model selected.'**
  String get aiNoModels;

  /// Generic failure shown while testing AI generation.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not verify AI text generation.'**
  String get aiConnectionFailed;

  /// Message shown when an AI action is unavailable.
  ///
  /// In en, this message translates to:
  /// **'Enable an AI provider and verify a model in Settings → AI.'**
  String get aiConfigureFirst;

  /// No description provided for @aiEditWithAi.
  ///
  /// In en, this message translates to:
  /// **'Edit with AI'**
  String get aiEditWithAi;

  /// Selected-text context-menu action that opens AI refinement.
  ///
  /// In en, this message translates to:
  /// **'Refine with AI'**
  String get aiRefineWithAi;

  /// No description provided for @aiInstruction.
  ///
  /// In en, this message translates to:
  /// **'Instruction'**
  String get aiInstruction;

  /// No description provided for @aiChangeTarget.
  ///
  /// In en, this message translates to:
  /// **'Content to modify'**
  String get aiChangeTarget;

  /// No description provided for @aiSharedContext.
  ///
  /// In en, this message translates to:
  /// **'Context shared'**
  String get aiSharedContext;

  /// No description provided for @aiTargetSelection.
  ///
  /// In en, this message translates to:
  /// **'Selected content'**
  String get aiTargetSelection;

  /// No description provided for @aiTargetInsertAfterBlock.
  ///
  /// In en, this message translates to:
  /// **'Insert after current block'**
  String get aiTargetInsertAfterBlock;

  /// No description provided for @aiTargetCurrentBlock.
  ///
  /// In en, this message translates to:
  /// **'Current block'**
  String get aiTargetCurrentBlock;

  /// No description provided for @aiTargetCurrentSection.
  ///
  /// In en, this message translates to:
  /// **'Current section'**
  String get aiTargetCurrentSection;

  /// No description provided for @aiTargetCompleteDocument.
  ///
  /// In en, this message translates to:
  /// **'Complete document'**
  String get aiTargetCompleteDocument;

  /// No description provided for @aiContextNone.
  ///
  /// In en, this message translates to:
  /// **'No document context'**
  String get aiContextNone;

  /// No description provided for @aiContextSelection.
  ///
  /// In en, this message translates to:
  /// **'Selected content'**
  String get aiContextSelection;

  /// No description provided for @aiContextCurrentBlock.
  ///
  /// In en, this message translates to:
  /// **'Current block'**
  String get aiContextCurrentBlock;

  /// No description provided for @aiContextCurrentSection.
  ///
  /// In en, this message translates to:
  /// **'Current section'**
  String get aiContextCurrentSection;

  /// No description provided for @aiContextCompleteDocument.
  ///
  /// In en, this message translates to:
  /// **'Complete document'**
  String get aiContextCompleteDocument;

  /// Progress text while an AI proposal streams.
  ///
  /// In en, this message translates to:
  /// **'Generating proposal…'**
  String get aiGenerating;

  /// Title of the AI proposal review dialog.
  ///
  /// In en, this message translates to:
  /// **'AI proposal'**
  String get aiProposal;

  /// Button that starts generation after the user reviews the AI instruction, change target, and shared context.
  ///
  /// In en, this message translates to:
  /// **'Generate proposal'**
  String get aiGenerateProposal;

  /// Disclosure of AI context size.
  ///
  /// In en, this message translates to:
  /// **'The selected provider will receive {count, plural, =1{1 character} other{{count} characters}} from the displayed context.'**
  String aiContextDisclosure(int count);

  /// Label for original text in an AI proposal review.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get aiOriginal;

  /// Label for proposed text in an AI proposal review.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get aiSuggested;

  /// Button that applies a reviewed AI proposal.
  ///
  /// In en, this message translates to:
  /// **'Apply proposal'**
  String get aiApplyProposal;

  /// Local Ollama token usage for one proposal.
  ///
  /// In en, this message translates to:
  /// **'{input} input tokens · {output} output tokens'**
  String aiTokenUsage(int input, int output);

  /// Message for an AI result based on an old editor revision.
  ///
  /// In en, this message translates to:
  /// **'The document changed while this proposal was generated. Run the action again.'**
  String get aiStaleProposal;

  /// Warning shown when an AI commit-message proposal was generated from an obsolete staged diff.
  ///
  /// In en, this message translates to:
  /// **'The staged changes changed while this commit message was generated. Run the action again.'**
  String get gitAiStagedChangesChanged;

  /// Action that reveals the exact AI input context.
  ///
  /// In en, this message translates to:
  /// **'View context sent'**
  String get aiViewContext;

  /// Action that reveals the exact content affected by and shared with an AI edit.
  ///
  /// In en, this message translates to:
  /// **'Review exact content'**
  String get aiReviewExactContent;

  /// Label for the exact Markdown that an AI proposal may change.
  ///
  /// In en, this message translates to:
  /// **'Content to change'**
  String get aiContentToChange;

  /// Label for the exact document context that will be sent to the configured AI provider.
  ///
  /// In en, this message translates to:
  /// **'Content sent to AI'**
  String get aiContentSentToAi;

  /// Label for a cloud AI provider API key.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get aiApiKey;

  /// Hint for entering a cloud provider API key.
  ///
  /// In en, this message translates to:
  /// **'Enter a provider API key'**
  String get aiApiKeyEnterHint;

  /// Action that replaces a stored cloud provider key.
  ///
  /// In en, this message translates to:
  /// **'Replace API key'**
  String get aiReplaceApiKey;

  /// Action that saves a cloud provider key to the system credential store.
  ///
  /// In en, this message translates to:
  /// **'Add API key'**
  String get aiSaveApiKey;

  /// Action that removes a cloud provider key from the system credential store.
  ///
  /// In en, this message translates to:
  /// **'Remove API key'**
  String get aiRemoveApiKey;

  /// Confirmation after saving an AI provider key.
  ///
  /// In en, this message translates to:
  /// **'API key saved in the system credential store.'**
  String get aiCredentialSaved;

  /// Confirmation after removing an AI provider key.
  ///
  /// In en, this message translates to:
  /// **'The saved API key was removed.'**
  String get aiCredentialRemoved;

  /// Settings label for AI model routing.
  ///
  /// In en, this message translates to:
  /// **'Model routing'**
  String get aiModelRouting;

  /// AI model routing option that chooses by task class.
  ///
  /// In en, this message translates to:
  /// **'Automatic by task'**
  String get aiAutomaticRouting;

  /// AI model routing option that always uses the preferred model.
  ///
  /// In en, this message translates to:
  /// **'Use selected model'**
  String get aiFixedModelRouting;

  /// Settings label for a preferred cloud AI model.
  ///
  /// In en, this message translates to:
  /// **'Preferred model'**
  String get aiPreferredModel;

  /// Label for selecting a model for one AI request.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get aiModel;

  /// Local monthly AI usage summary.
  ///
  /// In en, this message translates to:
  /// **'{requests} requests · {input} input tokens · {output} output tokens'**
  String aiUsageThisMonth(int requests, int input, int output);

  /// Cloud AI data-sharing confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Send content to {provider}?'**
  String aiCloudConsentTitle(String provider);

  /// Action that confirms use of a cloud AI provider.
  ///
  /// In en, this message translates to:
  /// **'Enable {provider}'**
  String aiCloudConsentEnable(String provider);

  /// Cloud AI data-sharing and credential disclosure.
  ///
  /// In en, this message translates to:
  /// **'Only content shown in each AI review dialog is sent. Requests are stateless, proposals require review, and the API key is stored in the Linux system credential store.'**
  String get aiCloudConsentMessage;

  /// AI action error when cloud consent is missing.
  ///
  /// In en, this message translates to:
  /// **'Confirm {provider} data sharing in Settings → AI first.'**
  String aiCloudConsentRequired(String provider);

  /// Successful AI model generation qualification.
  ///
  /// In en, this message translates to:
  /// **'Generation verified with {model}. {count, plural, =1{1 compatible model available} other{{count} compatible models available}}.'**
  String aiGenerationVerified(String model, int count);

  /// Additional model qualification status when local generation required a cold start.
  ///
  /// In en, this message translates to:
  /// **'A local model cold start was observed.'**
  String get aiColdStartObserved;

  /// AI connection status when no compatible generation model is available.
  ///
  /// In en, this message translates to:
  /// **'No compatible text-generation model is available.'**
  String get aiNoCompatibleModels;

  /// AI settings error when no provider is enabled.
  ///
  /// In en, this message translates to:
  /// **'Enable an AI provider first.'**
  String get aiEnableProvider;

  /// AI action that drafts a Git commit message.
  ///
  /// In en, this message translates to:
  /// **'Draft commit message'**
  String get aiDraftCommitMessage;

  /// Progress label while AI drafts a commit message.
  ///
  /// In en, this message translates to:
  /// **'Drafting…'**
  String get aiDrafting;

  /// Action that drafts a Git commit message with AI.
  ///
  /// In en, this message translates to:
  /// **'Draft with AI'**
  String get aiDraftWithAi;

  /// Accessibility diagnostic for a skipped Markdown heading level.
  ///
  /// In en, this message translates to:
  /// **'Heading level {level} follows level {previousLevel}; review the section nesting.'**
  String diagnosticMarkdownHeadingSkippedLevel(int level, int previousLevel);

  /// Accessibility diagnostic for a Markdown link without text.
  ///
  /// In en, this message translates to:
  /// **'Link text is empty; provide an accessible name that describes its purpose.'**
  String get diagnosticMarkdownLinkEmptyText;

  /// Accessibility hint for potentially non-descriptive Markdown link text.
  ///
  /// In en, this message translates to:
  /// **'Review whether the link text “{text}” describes its purpose in context.'**
  String diagnosticMarkdownLinkReviewText(String text);

  /// Accessibility diagnostic for an empty Markdown table header cell.
  ///
  /// In en, this message translates to:
  /// **'Table header cells must identify their columns; complete each empty header.'**
  String get diagnosticMarkdownTableEmptyHeader;

  /// Tooltip and diagnostic text shown when a mathematical expression cannot be rendered.
  ///
  /// In en, this message translates to:
  /// **'The mathematical expression could not be rendered.'**
  String get mathRenderFailed;

  /// Editor action that inserts an inline mathematical expression.
  ///
  /// In en, this message translates to:
  /// **'Inline math'**
  String get inlineMath;

  /// Editor action that inserts a display mathematical expression.
  ///
  /// In en, this message translates to:
  /// **'Display math'**
  String get displayMath;

  /// No description provided for @goToDeclaration.
  ///
  /// In en, this message translates to:
  /// **'Go to Declaration'**
  String get goToDeclaration;

  /// No description provided for @findUsages.
  ///
  /// In en, this message translates to:
  /// **'Find Usages'**
  String get findUsages;

  /// No description provided for @cannotRenameSymbol.
  ///
  /// In en, this message translates to:
  /// **'The symbol cannot be renamed safely. Check the name and refresh the reference before trying again.'**
  String get cannotRenameSymbol;

  /// Message shown when source semantic rename targets a Writerside topic ID.
  ///
  /// In en, this message translates to:
  /// **'Topic IDs come from their filenames. Use Rename Topic File in the Table of Contents or Files sidebar.'**
  String get renameTopicFileInstead;

  /// No description provided for @keyboardLayout.
  ///
  /// In en, this message translates to:
  /// **'Keyboard layout'**
  String get keyboardLayout;

  /// No description provided for @diagnosticWritersideUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported or malformed content is displayed as source.'**
  String get diagnosticWritersideUnsupported;

  /// No description provided for @diagnosticWritersideSource.
  ///
  /// In en, this message translates to:
  /// **'Cannot resolve source “{reference}”: {reason}'**
  String diagnosticWritersideSource(String reference, String reason);

  /// No description provided for @diagnosticWritersideLink.
  ///
  /// In en, this message translates to:
  /// **'Link target is unavailable in this instance: {destination}'**
  String diagnosticWritersideLink(String destination);

  /// No description provided for @diagnosticWritersideSchema.
  ///
  /// In en, this message translates to:
  /// **'Invalid Writerside markup: {element}, {attribute}. {reason}'**
  String diagnosticWritersideSchema(
    String element,
    String attribute,
    String reason,
  );

  /// No description provided for @diagnosticWritersideLlmsTxt.
  ///
  /// In en, this message translates to:
  /// **'Use <llms-txt>true</llms-txt> or <llms-txt>false</llms-txt>; single-file is no longer supported.'**
  String get diagnosticWritersideLlmsTxt;

  /// No description provided for @diagnosticWritersideReference.
  ///
  /// In en, this message translates to:
  /// **'Cannot resolve {kind}: {reference}'**
  String diagnosticWritersideReference(String kind, String reference);

  /// No description provided for @exportAsHtml.
  ///
  /// In en, this message translates to:
  /// **'Export as HTML…'**
  String get exportAsHtml;

  /// No description provided for @fileTypeHtml.
  ///
  /// In en, this message translates to:
  /// **'HTML document'**
  String get fileTypeHtml;

  /// No description provided for @exportingHtml.
  ///
  /// In en, this message translates to:
  /// **'Exporting HTML…'**
  String get exportingHtml;

  /// No description provided for @htmlExported.
  ///
  /// In en, this message translates to:
  /// **'HTML export complete'**
  String get htmlExported;

  /// No description provided for @htmlExportFailed.
  ///
  /// In en, this message translates to:
  /// **'HTML export failed'**
  String get htmlExportFailed;

  /// No description provided for @htmlKeepAssetsTogether.
  ///
  /// In en, this message translates to:
  /// **'Keep the HTML file and its companion assets directory together when copying this export.'**
  String get htmlKeepAssetsTogether;

  /// No description provided for @htmlInstanceDescription.
  ///
  /// In en, this message translates to:
  /// **'Export one instance as linked offline pages. Choose a name for a dedicated output directory.'**
  String get htmlInstanceDescription;

  /// No description provided for @htmlInstance.
  ///
  /// In en, this message translates to:
  /// **'Instance'**
  String get htmlInstance;

  /// No description provided for @htmlOwnedDirectoryOnly.
  ///
  /// In en, this message translates to:
  /// **'Only a directory created by BusyMark HTML export can be replaced. Modified or unrelated files will be preserved.'**
  String get htmlOwnedDirectoryOnly;

  /// No description provided for @showInFolder.
  ///
  /// In en, this message translates to:
  /// **'Show in Folder'**
  String get showInFolder;

  /// No description provided for @sortTableColumn.
  ///
  /// In en, this message translates to:
  /// **'Sort {column}'**
  String sortTableColumn(String column);

  /// No description provided for @exportReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get exportReset;

  /// No description provided for @exportToc.
  ///
  /// In en, this message translates to:
  /// **'Include table of contents'**
  String get exportToc;

  /// No description provided for @exportTocDepth.
  ///
  /// In en, this message translates to:
  /// **'TOC depth'**
  String get exportTocDepth;

  /// No description provided for @exportNumberHeadings.
  ///
  /// In en, this message translates to:
  /// **'Number headings'**
  String get exportNumberHeadings;

  /// No description provided for @exportLegal.
  ///
  /// In en, this message translates to:
  /// **'US Legal'**
  String get exportLegal;

  /// No description provided for @exportCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get exportCustom;

  /// No description provided for @exportPageWidth.
  ///
  /// In en, this message translates to:
  /// **'Page width (mm)'**
  String get exportPageWidth;

  /// No description provided for @exportPageHeight.
  ///
  /// In en, this message translates to:
  /// **'Page height (mm)'**
  String get exportPageHeight;

  /// No description provided for @exportMarginTop.
  ///
  /// In en, this message translates to:
  /// **'Top margin (mm)'**
  String get exportMarginTop;

  /// No description provided for @exportMarginRight.
  ///
  /// In en, this message translates to:
  /// **'Right margin (mm)'**
  String get exportMarginRight;

  /// No description provided for @exportMarginBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom margin (mm)'**
  String get exportMarginBottom;

  /// No description provided for @exportMarginLeft.
  ///
  /// In en, this message translates to:
  /// **'Left margin (mm)'**
  String get exportMarginLeft;

  /// No description provided for @exportTypography.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get exportTypography;

  /// No description provided for @exportSans.
  ///
  /// In en, this message translates to:
  /// **'Sans-serif'**
  String get exportSans;

  /// No description provided for @exportSerif.
  ///
  /// In en, this message translates to:
  /// **'Serif'**
  String get exportSerif;

  /// No description provided for @exportBodySize.
  ///
  /// In en, this message translates to:
  /// **'Body font size'**
  String get exportBodySize;

  /// No description provided for @exportCodeSize.
  ///
  /// In en, this message translates to:
  /// **'Code font size'**
  String get exportCodeSize;

  /// No description provided for @exportRunningText.
  ///
  /// In en, this message translates to:
  /// **'Header & Footer'**
  String get exportRunningText;

  /// No description provided for @exportHeader.
  ///
  /// In en, this message translates to:
  /// **'Header'**
  String get exportHeader;

  /// No description provided for @exportFooter.
  ///
  /// In en, this message translates to:
  /// **'Footer'**
  String get exportFooter;

  /// No description provided for @exportNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get exportNone;

  /// No description provided for @exportDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'Document title'**
  String get exportDocumentTitle;

  /// No description provided for @exportBottomLeft.
  ///
  /// In en, this message translates to:
  /// **'Bottom left'**
  String get exportBottomLeft;

  /// No description provided for @exportBottomCenter.
  ///
  /// In en, this message translates to:
  /// **'Bottom center'**
  String get exportBottomCenter;

  /// No description provided for @exportBottomRight.
  ///
  /// In en, this message translates to:
  /// **'Bottom right'**
  String get exportBottomRight;

  /// No description provided for @exportFirstPage.
  ///
  /// In en, this message translates to:
  /// **'Show header and footer on first page'**
  String get exportFirstPage;

  /// No description provided for @exportAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent / link color'**
  String get exportAccent;

  /// No description provided for @exportTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get exportTheme;

  /// No description provided for @exportAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get exportAutomatic;

  /// No description provided for @exportLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get exportLayout;

  /// No description provided for @exportContentWidth.
  ///
  /// In en, this message translates to:
  /// **'Maximum content width'**
  String get exportContentWidth;

  /// No description provided for @exportOutput.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get exportOutput;

  /// No description provided for @exportPackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get exportPackaging;

  /// No description provided for @exportSingleFile.
  ///
  /// In en, this message translates to:
  /// **'Single HTML file'**
  String get exportSingleFile;

  /// No description provided for @exportAssetsDirectory.
  ///
  /// In en, this message translates to:
  /// **'HTML + assets directory'**
  String get exportAssetsDirectory;

  /// No description provided for @exportRemoteAudioPlayback.
  ///
  /// In en, this message translates to:
  /// **'Allow external HTTPS audio playback'**
  String get exportRemoteAudioPlayback;

  /// No description provided for @exportRemoteAudioPlaybackNote.
  ///
  /// In en, this message translates to:
  /// **'External audio requires a network connection. Offline exports keep links to those recordings.'**
  String get exportRemoteAudioPlaybackNote;

  /// No description provided for @exportCustomCss.
  ///
  /// In en, this message translates to:
  /// **'Custom stylesheet…'**
  String get exportCustomCss;

  /// No description provided for @exportRemoveCss.
  ///
  /// In en, this message translates to:
  /// **'Remove custom stylesheet'**
  String get exportRemoveCss;

  /// No description provided for @exportCssNote.
  ///
  /// In en, this message translates to:
  /// **'Select an optional UTF-8 CSS file (up to 256 KiB). Imports, resource URLs, and executable or escaped CSS are not accepted. Styles are applied after BusyMark’s stylesheet. Remote resources are never fetched.'**
  String get exportCssNote;

  /// No description provided for @exportSitePackagingNote.
  ///
  /// In en, this message translates to:
  /// **'Writerside keeps separate linked topic pages. Single-file mode embeds resources in each page.'**
  String get exportSitePackagingNote;

  /// No description provided for @exportInvalidGeometry.
  ///
  /// In en, this message translates to:
  /// **'Leave at least 20 mm of content width and height after margins.'**
  String get exportInvalidGeometry;

  /// No description provided for @exportInvalidColor.
  ///
  /// In en, this message translates to:
  /// **'Enter a color as #RRGGBB.'**
  String get exportInvalidColor;

  /// No description provided for @exportInvalidCss.
  ///
  /// In en, this message translates to:
  /// **'Choose a readable UTF-8 .css file up to 256 KiB, without imports, resource URLs, HTML, or executable or escaped CSS.'**
  String get exportInvalidCss;

  /// No description provided for @clipboardHistory.
  ///
  /// In en, this message translates to:
  /// **'Clipboard History'**
  String get clipboardHistory;

  /// No description provided for @clipboardHistoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Open the session-local clipboard history.'**
  String get clipboardHistoryDescription;

  /// No description provided for @clipboardCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current clipboard'**
  String get clipboardCurrent;

  /// No description provided for @clipboardCurrentExternal.
  ///
  /// In en, this message translates to:
  /// **'Current clipboard from another application'**
  String get clipboardCurrentExternal;

  /// No description provided for @clipboardDestination.
  ///
  /// In en, this message translates to:
  /// **'Paste into {name}'**
  String clipboardDestination(String name);

  /// No description provided for @clipboardSessionOnly.
  ///
  /// In en, this message translates to:
  /// **'Stored for this BusyMark session only.'**
  String get clipboardSessionOnly;

  /// No description provided for @clipboardNoItems.
  ///
  /// In en, this message translates to:
  /// **'Clipboard history is empty.'**
  String get clipboardNoItems;

  /// No description provided for @clipboardDisabled.
  ///
  /// In en, this message translates to:
  /// **'Clipboard History collection is disabled in Settings.'**
  String get clipboardDisabled;

  /// No description provided for @clipboardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The current clipboard content is unavailable or unsupported.'**
  String get clipboardUnavailable;

  /// No description provided for @clipboardTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This clipboard item is too large to retain.'**
  String get clipboardTooLarge;

  /// No description provided for @clipboardPastePlainText.
  ///
  /// In en, this message translates to:
  /// **'Paste as Plain Text'**
  String get clipboardPastePlainText;

  /// No description provided for @clipboardClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear Clipboard History'**
  String get clipboardClearAll;

  /// No description provided for @clipboardEntryText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get clipboardEntryText;

  /// No description provided for @clipboardEntryRichText.
  ///
  /// In en, this message translates to:
  /// **'Rich text'**
  String get clipboardEntryRichText;

  /// No description provided for @clipboardEntryImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get clipboardEntryImage;

  /// No description provided for @clipboardOrigin.
  ///
  /// In en, this message translates to:
  /// **'Copied from {name}'**
  String clipboardOrigin(String name);

  /// No description provided for @localHistory.
  ///
  /// In en, this message translates to:
  /// **'Local History'**
  String get localHistory;

  /// No description provided for @localHistoryEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Local History…'**
  String get localHistoryEllipsis;

  /// No description provided for @localHistoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Show saved and automatic local revisions for the current document.'**
  String get localHistoryDescription;

  /// No description provided for @findLocalHistoryEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Find in Local History…'**
  String get findLocalHistoryEllipsis;

  /// No description provided for @findLocalHistoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Search Local History documents and revision contents.'**
  String get findLocalHistoryDescription;

  /// No description provided for @localHistoryNoDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents have Local History yet.'**
  String get localHistoryNoDocuments;

  /// No description provided for @localHistoryNoRevisions.
  ///
  /// In en, this message translates to:
  /// **'This document has no Local History revisions.'**
  String get localHistoryNoRevisions;

  /// No description provided for @localHistorySelectedRevision.
  ///
  /// In en, this message translates to:
  /// **'Selected revision'**
  String get localHistorySelectedRevision;

  /// No description provided for @localHistoryCurrentEditor.
  ///
  /// In en, this message translates to:
  /// **'Current editor content'**
  String get localHistoryCurrentEditor;

  /// No description provided for @localHistoryCurrentDisk.
  ///
  /// In en, this message translates to:
  /// **'Current content on disk'**
  String get localHistoryCurrentDisk;

  /// No description provided for @localHistoryMissingFile.
  ///
  /// In en, this message translates to:
  /// **'The original file is missing.'**
  String get localHistoryMissingFile;

  /// No description provided for @localHistoryRestoreRevision.
  ///
  /// In en, this message translates to:
  /// **'Restore Revision'**
  String get localHistoryRestoreRevision;

  /// No description provided for @localHistoryRestoreOriginalLocation.
  ///
  /// In en, this message translates to:
  /// **'Restore to Original Location'**
  String get localHistoryRestoreOriginalLocation;

  /// No description provided for @localHistoryRestoreNewLocation.
  ///
  /// In en, this message translates to:
  /// **'Restore to New Location…'**
  String get localHistoryRestoreNewLocation;

  /// No description provided for @localHistoryRestoreChange.
  ///
  /// In en, this message translates to:
  /// **'Restore Change'**
  String get localHistoryRestoreChange;

  /// No description provided for @markdownMoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not move the file. Check the source and destination and try again.'**
  String get markdownMoveFailed;

  /// No description provided for @localHistoryComparisonFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not compare these versions.'**
  String get localHistoryComparisonFailed;

  /// No description provided for @localHistoryRestoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This change cannot be restored because the comparison is no longer current.'**
  String get localHistoryRestoreUnavailable;

  /// No description provided for @localHistoryComparisonSimplified.
  ///
  /// In en, this message translates to:
  /// **'This large comparison is simplified. Restore individual changes is unavailable.'**
  String get localHistoryComparisonSimplified;

  /// No description provided for @localHistoryOlderChange.
  ///
  /// In en, this message translates to:
  /// **'Older revision change: {text}'**
  String localHistoryOlderChange(String text);

  /// No description provided for @localHistoryCurrentChange.
  ///
  /// In en, this message translates to:
  /// **'Current content change: {text}'**
  String localHistoryCurrentChange(String text);

  /// No description provided for @localHistoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get localHistoryDeleted;

  /// No description provided for @localHistoryUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get localHistoryUntitled;

  /// No description provided for @localHistoryClearDocument.
  ///
  /// In en, this message translates to:
  /// **'Clear This Document’s History'**
  String get localHistoryClearDocument;

  /// No description provided for @localHistoryClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All Local History'**
  String get localHistoryClearAll;

  /// No description provided for @localHistoryClearDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear document history?'**
  String get localHistoryClearDocumentTitle;

  /// No description provided for @localHistoryClearAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all Local History?'**
  String get localHistoryClearAllTitle;

  /// No description provided for @localHistoryClearConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes stored revisions. This action cannot be undone.'**
  String get localHistoryClearConfirmation;

  /// No description provided for @localHistoryWarningIndexRebuilt.
  ///
  /// In en, this message translates to:
  /// **'The Local History index was damaged and rebuilt from intact revisions.'**
  String get localHistoryWarningIndexRebuilt;

  /// No description provided for @localHistoryWarningUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'This Local History store uses unsupported format {version}.'**
  String localHistoryWarningUnsupportedFormat(String version);

  /// No description provided for @localHistoryWarningUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Local History is unavailable: {detail}'**
  String localHistoryWarningUnavailable(String detail);

  /// No description provided for @localHistoryWarningRecordingDisabled.
  ///
  /// In en, this message translates to:
  /// **'Recording is disabled or this path is excluded. Re-enable recording before restoring.'**
  String get localHistoryWarningRecordingDisabled;

  /// No description provided for @localHistoryWarningPathChange.
  ///
  /// In en, this message translates to:
  /// **'Local History could not record the path change: {detail}'**
  String localHistoryWarningPathChange(String detail);

  /// No description provided for @localHistoryWarningDeletedPath.
  ///
  /// In en, this message translates to:
  /// **'Local History could not retain the deleted path: {detail}'**
  String localHistoryWarningDeletedPath(String detail);

  /// No description provided for @localHistoryWarningRevisionMissing.
  ///
  /// In en, this message translates to:
  /// **'The selected revision is missing or damaged.'**
  String get localHistoryWarningRevisionMissing;

  /// No description provided for @localHistoryWarningRevisionRead.
  ///
  /// In en, this message translates to:
  /// **'The selected revision cannot be read: {detail}'**
  String localHistoryWarningRevisionRead(String detail);

  /// No description provided for @localHistoryWarningCapture.
  ///
  /// In en, this message translates to:
  /// **'Local History could not capture this revision: {detail}'**
  String localHistoryWarningCapture(String detail);

  /// No description provided for @localHistoryRevisionAt.
  ///
  /// In en, this message translates to:
  /// **'{reason} · {timestamp}'**
  String localHistoryRevisionAt(String reason, String timestamp);

  /// No description provided for @localHistoryReasonBaseline.
  ///
  /// In en, this message translates to:
  /// **'Baseline'**
  String get localHistoryReasonBaseline;

  /// No description provided for @localHistoryReasonSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get localHistoryReasonSaved;

  /// No description provided for @localHistoryReasonAutomaticCheckpoint.
  ///
  /// In en, this message translates to:
  /// **'Automatic checkpoint'**
  String get localHistoryReasonAutomaticCheckpoint;

  /// No description provided for @localHistoryReasonBeforeReload.
  ///
  /// In en, this message translates to:
  /// **'Before reload'**
  String get localHistoryReasonBeforeReload;

  /// No description provided for @localHistoryReasonBeforeDiscard.
  ///
  /// In en, this message translates to:
  /// **'Before discard'**
  String get localHistoryReasonBeforeDiscard;

  /// No description provided for @localHistoryReasonBeforeRestore.
  ///
  /// In en, this message translates to:
  /// **'Before restore'**
  String get localHistoryReasonBeforeRestore;

  /// No description provided for @localHistoryReasonBeforeDelete.
  ///
  /// In en, this message translates to:
  /// **'Before delete'**
  String get localHistoryReasonBeforeDelete;

  /// No description provided for @localHistoryReasonExternalChange.
  ///
  /// In en, this message translates to:
  /// **'External change'**
  String get localHistoryReasonExternalChange;

  /// No description provided for @settingsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get settingsHistory;

  /// No description provided for @settingsClipboardHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect Clipboard History'**
  String get settingsClipboardHistoryTitle;

  /// No description provided for @settingsClipboardHistoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep copied and successfully pasted content for this BusyMark session only.'**
  String get settingsClipboardHistoryDescription;

  /// No description provided for @settingsLocalHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Local History'**
  String get settingsLocalHistoryTitle;

  /// No description provided for @settingsLocalHistoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Store document revisions on this device for recovery and comparison.'**
  String get settingsLocalHistoryDescription;

  /// No description provided for @settingsHistoryCheckpoint.
  ///
  /// In en, this message translates to:
  /// **'Automatic checkpoint interval'**
  String get settingsHistoryCheckpoint;

  /// No description provided for @settingsHistoryRetention.
  ///
  /// In en, this message translates to:
  /// **'Retention age'**
  String get settingsHistoryRetention;

  /// No description provided for @settingsHistoryStorage.
  ///
  /// In en, this message translates to:
  /// **'Maximum storage'**
  String get settingsHistoryStorage;

  /// No description provided for @settingsHistoryExcludedPaths.
  ///
  /// In en, this message translates to:
  /// **'Excluded paths'**
  String get settingsHistoryExcludedPaths;

  /// No description provided for @settingsHistoryExcludedPathsHint.
  ///
  /// In en, this message translates to:
  /// **'One absolute path per line'**
  String get settingsHistoryExcludedPathsHint;

  /// No description provided for @settingsSecondsValue.
  ///
  /// In en, this message translates to:
  /// **'{value} seconds'**
  String settingsSecondsValue(int value);

  /// No description provided for @settingsDaysValue.
  ///
  /// In en, this message translates to:
  /// **'{value} days'**
  String settingsDaysValue(int value);

  /// No description provided for @settingsMebibytesValue.
  ///
  /// In en, this message translates to:
  /// **'{value} MiB'**
  String settingsMebibytesValue(int value);

  /// No description provided for @spelling.
  ///
  /// In en, this message translates to:
  /// **'Spelling'**
  String get spelling;

  /// No description provided for @automaticSpelling.
  ///
  /// In en, this message translates to:
  /// **'Check spelling automatically'**
  String get automaticSpelling;

  /// No description provided for @defaultSpellingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Default spelling language'**
  String get defaultSpellingLanguage;

  /// No description provided for @projectSpellingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Project spelling language'**
  String get projectSpellingLanguage;

  /// No description provided for @chooseSpellingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose spelling language'**
  String get chooseSpellingLanguage;

  /// Compact document status shown when no spelling language resolves.
  ///
  /// In en, this message translates to:
  /// **'Language…'**
  String get spellingLanguageUnsetStatus;

  /// Compact document status shown when spelling is disabled for the document.
  ///
  /// In en, this message translates to:
  /// **'Spelling Off'**
  String get spellingOffStatus;

  /// No description provided for @checkSpelling.
  ///
  /// In en, this message translates to:
  /// **'Check Spelling'**
  String get checkSpelling;

  /// No description provided for @ignoreSpellingOnce.
  ///
  /// In en, this message translates to:
  /// **'Ignore Once'**
  String get ignoreSpellingOnce;

  /// No description provided for @ignoreSpellingDocument.
  ///
  /// In en, this message translates to:
  /// **'Ignore All in This Document'**
  String get ignoreSpellingDocument;

  /// No description provided for @addPersonalSpellingWord.
  ///
  /// In en, this message translates to:
  /// **'Add to Personal Dictionary'**
  String get addPersonalSpellingWord;

  /// No description provided for @addProjectSpellingWord.
  ///
  /// In en, this message translates to:
  /// **'Add to Project Dictionary'**
  String get addProjectSpellingWord;

  /// No description provided for @inheritSpellingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Use project or application language'**
  String get inheritSpellingLanguage;

  /// No description provided for @disableDocumentSpelling.
  ///
  /// In en, this message translates to:
  /// **'Do not check spelling'**
  String get disableDocumentSpelling;

  /// No description provided for @importSpellingDictionary.
  ///
  /// In en, this message translates to:
  /// **'Import Dictionary'**
  String get importSpellingDictionary;

  /// No description provided for @personalSpellingDictionary.
  ///
  /// In en, this message translates to:
  /// **'Personal Dictionary'**
  String get personalSpellingDictionary;

  /// No description provided for @projectSpellingDictionary.
  ///
  /// In en, this message translates to:
  /// **'Project Dictionary'**
  String get projectSpellingDictionary;

  /// No description provided for @noSpellingErrors.
  ///
  /// In en, this message translates to:
  /// **'No spelling errors'**
  String get noSpellingErrors;

  /// No description provided for @noSpellingSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No spelling suggestions'**
  String get noSpellingSuggestions;

  /// No description provided for @spellingWordCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check this word'**
  String get spellingWordCheckFailed;

  /// No description provided for @spellingCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Spelling check failed'**
  String get spellingCheckFailed;

  /// Settings failure shown when a spelling word store cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Could not load spelling settings'**
  String get spellingSettingsLoadFailed;

  /// Action that deliberately retries failed spelling settings preparation.
  ///
  /// In en, this message translates to:
  /// **'Retry loading spelling settings'**
  String get retrySpellingSettings;

  /// No description provided for @spellingCheckIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Spelling check is incomplete'**
  String get spellingCheckIncomplete;

  /// No description provided for @spellingDictionaryNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Dictionary not installed'**
  String get spellingDictionaryNotInstalled;

  /// No description provided for @spellingDictionaryNotInstalledForLanguage.
  ///
  /// In en, this message translates to:
  /// **'{dictionary} dictionary is not installed'**
  String spellingDictionaryNotInstalledForLanguage(String dictionary);

  /// No description provided for @spellingDictionaryNotInstalledWithSize.
  ///
  /// In en, this message translates to:
  /// **'Not installed · {size}'**
  String spellingDictionaryNotInstalledWithSize(String size);

  /// No description provided for @spellingDictionaryInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get spellingDictionaryInstalled;

  /// No description provided for @installSpellingDictionary.
  ///
  /// In en, this message translates to:
  /// **'Install dictionary'**
  String get installSpellingDictionary;

  /// No description provided for @removeSpellingDictionary.
  ///
  /// In en, this message translates to:
  /// **'Remove dictionary'**
  String get removeSpellingDictionary;

  /// No description provided for @cancelSpellingDictionaryInstall.
  ///
  /// In en, this message translates to:
  /// **'Cancel dictionary download'**
  String get cancelSpellingDictionaryInstall;

  /// No description provided for @retrySpellingDictionaryInstall.
  ///
  /// In en, this message translates to:
  /// **'Retry dictionary installation'**
  String get retrySpellingDictionaryInstall;

  /// No description provided for @spellingDictionaryDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {size}…'**
  String spellingDictionaryDownloading(String size);

  /// No description provided for @spellingDictionaryValidating.
  ///
  /// In en, this message translates to:
  /// **'Validating dictionary…'**
  String get spellingDictionaryValidating;

  /// No description provided for @spellingDictionaryInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Dictionary installation failed — select to retry'**
  String get spellingDictionaryInstallFailed;

  /// No description provided for @spellingDictionaryInstallPrompt.
  ///
  /// In en, this message translates to:
  /// **'Install {dictionary} ({size})? After installation, it remains available offline until you remove it.'**
  String spellingDictionaryInstallPrompt(String dictionary, String size);

  /// No description provided for @spellingDictionaryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Dictionary unavailable'**
  String get spellingDictionaryUnavailable;

  /// No description provided for @spellingChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking spelling…'**
  String get spellingChecking;

  /// Invalid numeric export setting.
  ///
  /// In en, this message translates to:
  /// **'{field}: enter a number between {minimum} and {maximum}.'**
  String exportInvalidRange(String field, String minimum, String maximum);

  /// No description provided for @spellingDictionaryRecoveryConflict.
  ///
  /// In en, this message translates to:
  /// **'The spelling dictionary changed externally. A recovery copy was preserved.'**
  String get spellingDictionaryRecoveryConflict;

  /// Tooltip and accessibility label for minimizing the application window.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get windowMinimize;

  /// Tooltip and accessibility label for maximizing the application window.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get windowMaximize;

  /// Tooltip and accessibility label for restoring a maximized or fullscreen window to its normal size.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get windowRestore;

  /// No description provided for @nextcloudNotes.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud Notes'**
  String get nextcloudNotes;

  /// No description provided for @nextcloudConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get nextcloudConnect;

  /// No description provided for @nextcloudReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get nextcloudReconnect;

  /// No description provided for @nextcloudDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get nextcloudDisconnect;

  /// No description provided for @nextcloudServer.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get nextcloudServer;

  /// No description provided for @nextcloudSignInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Complete sign-in in your browser.'**
  String get nextcloudSignInBrowser;

  /// No description provided for @nextcloudFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get nextcloudFavorites;

  /// No description provided for @nextcloudNewNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get nextcloudNewNote;

  /// No description provided for @nextcloudSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'Saved locally · sync pending'**
  String get nextcloudSavedLocally;

  /// No description provided for @nextcloudSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get nextcloudSyncing;

  /// No description provided for @nextcloudSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get nextcloudSynced;

  /// No description provided for @nextcloudOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get nextcloudOffline;

  /// No description provided for @nextcloudLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked by server'**
  String get nextcloudLocked;

  /// No description provided for @nextcloudReconnectRequired.
  ///
  /// In en, this message translates to:
  /// **'Reconnect required'**
  String get nextcloudReconnectRequired;

  /// No description provided for @nextcloudCreationUncertain.
  ///
  /// In en, this message translates to:
  /// **'Creation outcome uncertain'**
  String get nextcloudCreationUncertain;

  /// No description provided for @nextcloudReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get nextcloudReadOnly;

  /// No description provided for @nextcloudTakeRemote.
  ///
  /// In en, this message translates to:
  /// **'Take remote'**
  String get nextcloudTakeRemote;

  /// No description provided for @nextcloudMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get nextcloudMerge;

  /// No description provided for @nextcloudDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete note?'**
  String get nextcloudDeleteNote;

  /// No description provided for @nextcloudWorkspaceReplaceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Workspace replacement is unavailable for Nextcloud Notes. Replace within each note instead.'**
  String get nextcloudWorkspaceReplaceUnavailable;

  /// No description provided for @nextcloudSaveLocalCopy.
  ///
  /// In en, this message translates to:
  /// **'Save local copy…'**
  String get nextcloudSaveLocalCopy;

  /// No description provided for @nextcloudDisconnectWarning.
  ///
  /// In en, this message translates to:
  /// **'Removing this account deletes its cached notes and pending changes from this device. Synchronize first to retain pending work on the server.'**
  String get nextcloudDisconnectWarning;

  /// No description provided for @nextcloudAttachmentRetryWarning.
  ///
  /// In en, this message translates to:
  /// **'Retrying this attachment can leave an unused attachment on the server if the previous upload succeeded.'**
  String get nextcloudAttachmentRetryWarning;

  /// No description provided for @nextcloudAttachmentReference.
  ///
  /// In en, this message translates to:
  /// **'Attachment reference on server'**
  String get nextcloudAttachmentReference;

  /// No description provided for @nextcloudAddAttachment.
  ///
  /// In en, this message translates to:
  /// **'Add attachment…'**
  String get nextcloudAddAttachment;

  /// No description provided for @nextcloudDeleteAttachmentWarning.
  ///
  /// In en, this message translates to:
  /// **'Deleting this attachment makes its links in the note unavailable. Retained bytes can be recovered through local history.'**
  String get nextcloudDeleteAttachmentWarning;

  /// No description provided for @nextcloudChooseConflictingAttributes.
  ///
  /// In en, this message translates to:
  /// **'Choose each conflicting attribute.'**
  String get nextcloudChooseConflictingAttributes;

  /// No description provided for @nextcloudUseServerNote.
  ///
  /// In en, this message translates to:
  /// **'Use this server note'**
  String get nextcloudUseServerNote;

  /// No description provided for @nextcloudUseServerNoteExplanation.
  ///
  /// In en, this message translates to:
  /// **'Links this draft to the selected server note, then synchronizes retained local changes. A matching request does not confirm who created the note.'**
  String get nextcloudUseServerNoteExplanation;

  /// No description provided for @nextcloudExactCandidate.
  ///
  /// In en, this message translates to:
  /// **'Exact request match; identity is unconfirmed.'**
  String get nextcloudExactCandidate;

  /// No description provided for @nextcloudPossibleCandidate.
  ///
  /// In en, this message translates to:
  /// **'Possible sanitized request match; identity is unconfirmed.'**
  String get nextcloudPossibleCandidate;

  /// No description provided for @nextcloudSelectCandidate.
  ///
  /// In en, this message translates to:
  /// **'Select a server note to review'**
  String get nextcloudSelectCandidate;

  /// No description provided for @nextcloudCreateSeparate.
  ///
  /// In en, this message translates to:
  /// **'Create a separate note'**
  String get nextcloudCreateSeparate;

  /// No description provided for @nextcloudCreateSeparateWarning.
  ///
  /// In en, this message translates to:
  /// **'The first request may already have created a server note. This creates a separate note with your retained local work. No suspected duplicate will be deleted.'**
  String get nextcloudCreateSeparateWarning;

  /// No description provided for @wsSemanticFormats.
  ///
  /// In en, this message translates to:
  /// **'Semantic formatting'**
  String get wsSemanticFormats;

  /// No description provided for @wsUiControl.
  ///
  /// In en, this message translates to:
  /// **'UI Control'**
  String get wsUiControl;

  /// No description provided for @wsFilePath.
  ///
  /// In en, this message translates to:
  /// **'File / Path'**
  String get wsFilePath;

  /// No description provided for @wsUiPath.
  ///
  /// In en, this message translates to:
  /// **'UI Path'**
  String get wsUiPath;

  /// No description provided for @wsDefinitionList.
  ///
  /// In en, this message translates to:
  /// **'Definition List'**
  String get wsDefinitionList;

  /// No description provided for @wsIncludeContent.
  ///
  /// In en, this message translates to:
  /// **'Include Reusable Content'**
  String get wsIncludeContent;

  /// No description provided for @wsVariableReference.
  ///
  /// In en, this message translates to:
  /// **'Variable Reference'**
  String get wsVariableReference;

  /// No description provided for @wsConvertList.
  ///
  /// In en, this message translates to:
  /// **'Convert List to Procedure'**
  String get wsConvertList;

  /// No description provided for @wsElementProperties.
  ///
  /// In en, this message translates to:
  /// **'Element Properties'**
  String get wsElementProperties;

  /// No description provided for @wsTopicProperties.
  ///
  /// In en, this message translates to:
  /// **'Topic Properties'**
  String get wsTopicProperties;

  /// No description provided for @wsCollapsible.
  ///
  /// In en, this message translates to:
  /// **'Collapsible'**
  String get wsCollapsible;

  /// No description provided for @wsPublishedState.
  ///
  /// In en, this message translates to:
  /// **'Published initial state'**
  String get wsPublishedState;

  /// No description provided for @wsExpanded.
  ///
  /// In en, this message translates to:
  /// **'Expanded'**
  String get wsExpanded;

  /// No description provided for @wsCollapsed.
  ///
  /// In en, this message translates to:
  /// **'Collapsed'**
  String get wsCollapsed;

  /// No description provided for @wsCollapsedTitle.
  ///
  /// In en, this message translates to:
  /// **'Collapsed title'**
  String get wsCollapsedTitle;

  /// No description provided for @wsTerm.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get wsTerm;

  /// No description provided for @wsListLayout.
  ///
  /// In en, this message translates to:
  /// **'List layout'**
  String get wsListLayout;

  /// No description provided for @wsSyncGroup.
  ///
  /// In en, this message translates to:
  /// **'Synchronization group'**
  String get wsSyncGroup;

  /// No description provided for @wsTabKey.
  ///
  /// In en, this message translates to:
  /// **'Tab key'**
  String get wsTabKey;

  /// No description provided for @wsSwitcherLabel.
  ///
  /// In en, this message translates to:
  /// **'Switcher label'**
  String get wsSwitcherLabel;

  /// No description provided for @wsNavigationElements.
  ///
  /// In en, this message translates to:
  /// **'Navigation elements'**
  String get wsNavigationElements;

  /// No description provided for @wsNavigationDepth.
  ///
  /// In en, this message translates to:
  /// **'Navigation depth'**
  String get wsNavigationDepth;

  /// No description provided for @wsAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get wsAddItem;

  /// No description provided for @wsStep.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get wsStep;

  /// No description provided for @wsPropertyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid property value'**
  String get wsPropertyInvalid;

  /// No description provided for @wsFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get wsFilter;

  /// No description provided for @wsIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Element ID'**
  String get wsIdentifier;

  /// No description provided for @wsTldr.
  ///
  /// In en, this message translates to:
  /// **'TLDR'**
  String get wsTldr;

  /// No description provided for @wsFullLayout.
  ///
  /// In en, this message translates to:
  /// **'Full width'**
  String get wsFullLayout;

  /// No description provided for @wsMediumLayout.
  ///
  /// In en, this message translates to:
  /// **'Medium (1:2)'**
  String get wsMediumLayout;

  /// No description provided for @wsNarrowLayout.
  ///
  /// In en, this message translates to:
  /// **'Narrow term'**
  String get wsNarrowLayout;

  /// No description provided for @wsTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get wsTitle;

  /// No description provided for @wsSwitcherKey.
  ///
  /// In en, this message translates to:
  /// **'Switcher key'**
  String get wsSwitcherKey;

  /// No description provided for @nextcloudServerSettings.
  ///
  /// In en, this message translates to:
  /// **'Server Notes settings'**
  String get nextcloudServerSettings;

  /// No description provided for @nextcloudNotesPath.
  ///
  /// In en, this message translates to:
  /// **'Notes folder path'**
  String get nextcloudNotesPath;

  /// No description provided for @nextcloudFileSuffix.
  ///
  /// In en, this message translates to:
  /// **'New-note file suffix'**
  String get nextcloudFileSuffix;

  /// No description provided for @nextcloudServerSettingsExplanation.
  ///
  /// In en, this message translates to:
  /// **'These server Notes settings affect other clients. Changing the path does not migrate files; changing the suffix does not rename existing notes.'**
  String get nextcloudServerSettingsExplanation;

  /// No description provided for @nextcloudSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Server settings saved'**
  String get nextcloudSettingsSaved;

  /// No description provided for @nextcloudSettingsNormalized.
  ///
  /// In en, this message translates to:
  /// **'Saved with server-normalized values'**
  String get nextcloudSettingsNormalized;

  /// No description provided for @nextcloudPendingUpload.
  ///
  /// In en, this message translates to:
  /// **'Attachment upload pending'**
  String get nextcloudPendingUpload;

  /// No description provided for @nextcloudServerCheck.
  ///
  /// In en, this message translates to:
  /// **'Last server check: {time}'**
  String nextcloudServerCheck(String time);

  /// Accessible progress label while reading server Notes settings.
  ///
  /// In en, this message translates to:
  /// **'Loading server settings'**
  String get nextcloudSettingsLoading;

  /// Accessible progress label while writing server Notes settings.
  ///
  /// In en, this message translates to:
  /// **'Saving server settings'**
  String get nextcloudSettingsSaving;

  /// Label for the competing accepted local metadata edit, distinct from server state.
  ///
  /// In en, this message translates to:
  /// **'Previous local edit'**
  String get nextcloudPreviousLocalEdit;

  /// Conflict action that keeps the exact previously reviewed local metadata values.
  ///
  /// In en, this message translates to:
  /// **'Use previous edit'**
  String get nextcloudUsePreviousEdit;

  /// No description provided for @quickOpen.
  ///
  /// In en, this message translates to:
  /// **'Quick Open'**
  String get quickOpen;

  /// No description provided for @notesAll.
  ///
  /// In en, this message translates to:
  /// **'All notes'**
  String get notesAll;

  /// No description provided for @notesUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get notesUncategorized;

  /// No description provided for @notesRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get notesRecovery;

  /// No description provided for @notesRecentlyEdited.
  ///
  /// In en, this message translates to:
  /// **'Recently edited'**
  String get notesRecentlyEdited;

  /// No description provided for @notesOldestEdited.
  ///
  /// In en, this message translates to:
  /// **'Oldest edited'**
  String get notesOldestEdited;

  /// No description provided for @notesTitleAscending.
  ///
  /// In en, this message translates to:
  /// **'Title A–Z'**
  String get notesTitleAscending;

  /// No description provided for @notesTitleDescending.
  ///
  /// In en, this message translates to:
  /// **'Title Z–A'**
  String get notesTitleDescending;

  /// No description provided for @notesMove.
  ///
  /// In en, this message translates to:
  /// **'Move to category'**
  String get notesMove;

  /// No description provided for @notesRemoveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove favorite'**
  String get notesRemoveFavorite;

  /// No description provided for @notesOffline.
  ///
  /// In en, this message translates to:
  /// **'Make available offline'**
  String get notesOffline;

  /// No description provided for @notesOfflineRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove offline requirement'**
  String get notesOfflineRemove;

  /// No description provided for @notesIndexing.
  ///
  /// In en, this message translates to:
  /// **'Indexing notes…'**
  String get notesIndexing;

  /// No description provided for @notesSearchHelp.
  ///
  /// In en, this message translates to:
  /// **'Terms use AND. Use \"quoted phrases\", title: and category:.'**
  String get notesSearchHelp;

  /// No description provided for @notesSourceLocation.
  ///
  /// In en, this message translates to:
  /// **'Source location'**
  String get notesSourceLocation;

  /// No description provided for @notesRecoveryHelp.
  ///
  /// In en, this message translates to:
  /// **'Retained local notes and Local History only. Server trash and history are unavailable.'**
  String get notesRecoveryHelp;

  /// No description provided for @notesImport.
  ///
  /// In en, this message translates to:
  /// **'Import notes'**
  String get notesImport;

  /// No description provided for @notesExport.
  ///
  /// In en, this message translates to:
  /// **'Export notes'**
  String get notesExport;

  /// No description provided for @notesImportDistinct.
  ///
  /// In en, this message translates to:
  /// **'Import as a distinct note'**
  String get notesImportDistinct;

  /// No description provided for @notesAvailableOffline.
  ///
  /// In en, this message translates to:
  /// **'Available offline'**
  String get notesAvailableOffline;

  /// No description provided for @notesIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get notesIncomplete;

  /// No description provided for @notesSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected notes'**
  String get notesSelected;

  /// No description provided for @notesNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No retained revisions. History may be disabled, expired or cleared.'**
  String get notesNoHistory;

  /// No description provided for @notesTextAvailable.
  ///
  /// In en, this message translates to:
  /// **'Text available locally'**
  String get notesTextAvailable;

  /// No description provided for @notesLocalVersion.
  ///
  /// In en, this message translates to:
  /// **'Local working version'**
  String get notesLocalVersion;

  /// No description provided for @notesAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get notesAttachments;

  /// No description provided for @notesSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get notesSkipped;

  /// No description provided for @notesFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get notesFailed;

  /// No description provided for @notesCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get notesCompleted;

  /// No description provided for @notesImportNew.
  ///
  /// In en, this message translates to:
  /// **'Start a new import'**
  String get notesImportNew;

  /// No description provided for @notesImportResume.
  ///
  /// In en, this message translates to:
  /// **'Resume interrupted import'**
  String get notesImportResume;

  /// No description provided for @notesImportAlreadyImported.
  ///
  /// In en, this message translates to:
  /// **'Already imported in this operation'**
  String get notesImportAlreadyImported;

  /// No description provided for @references.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get references;

  /// No description provided for @referenceIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get referenceIncoming;

  /// No description provided for @referenceOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get referenceOutgoing;

  /// No description provided for @referenceChooseTarget.
  ///
  /// In en, this message translates to:
  /// **'Choose link target'**
  String get referenceChooseTarget;

  /// No description provided for @referenceWholeDocument.
  ///
  /// In en, this message translates to:
  /// **'Whole document'**
  String get referenceWholeDocument;

  /// No description provided for @referenceSourceLocation.
  ///
  /// In en, this message translates to:
  /// **'Source location'**
  String get referenceSourceLocation;

  /// No description provided for @referenceTargetLocation.
  ///
  /// In en, this message translates to:
  /// **'Target location'**
  String get referenceTargetLocation;

  /// No description provided for @referenceResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get referenceResolved;

  /// No description provided for @referenceMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get referenceMissing;

  /// No description provided for @referenceAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Ambiguous'**
  String get referenceAmbiguous;

  /// No description provided for @referenceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable in this context'**
  String get referenceUnavailable;

  /// No description provided for @referenceUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported'**
  String get referenceUnsupported;

  /// No description provided for @referenceNoPortableId.
  ///
  /// In en, this message translates to:
  /// **'This target has no verified portable note URL.'**
  String get referenceNoPortableId;

  /// No description provided for @wsIncludeLines.
  ///
  /// In en, this message translates to:
  /// **'Include lines'**
  String get wsIncludeLines;

  /// No description provided for @wsIncludeSymbol.
  ///
  /// In en, this message translates to:
  /// **'Include symbol'**
  String get wsIncludeSymbol;

  /// No description provided for @wsEmphasizeLines.
  ///
  /// In en, this message translates to:
  /// **'Emphasize displayed lines'**
  String get wsEmphasizeLines;

  /// No description provided for @wsPropertiesReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Properties are read-only in this view.'**
  String get wsPropertiesReadOnly;

  /// No description provided for @wsPropertiesProtected.
  ///
  /// In en, this message translates to:
  /// **'This element is protected. Edit its source to change properties.'**
  String get wsPropertiesProtected;

  /// No description provided for @wsPropertiesConflict.
  ///
  /// In en, this message translates to:
  /// **'The document or element changed. Revert this draft and inspect the current element.'**
  String get wsPropertiesConflict;

  /// No description provided for @wsPropertiesUnresolved.
  ///
  /// In en, this message translates to:
  /// **'The reference cannot currently be resolved.'**
  String get wsPropertiesUnresolved;

  /// No description provided for @wsUseDefault.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get wsUseDefault;

  /// No description provided for @wsPropertiesSelection.
  ///
  /// In en, this message translates to:
  /// **'Select a single element to inspect its properties.'**
  String get wsPropertiesSelection;

  /// No description provided for @wsImageDisplay.
  ///
  /// In en, this message translates to:
  /// **'Image display'**
  String get wsImageDisplay;

  /// No description provided for @wsImageThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Clickable thumbnail'**
  String get wsImageThumbnail;

  /// No description provided for @wsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get wsEnabled;

  /// No description provided for @wsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get wsDisabled;

  /// No description provided for @wsWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get wsWidth;

  /// No description provided for @wsHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get wsHeight;

  /// No description provided for @wsPropertiesInactive.
  ///
  /// In en, this message translates to:
  /// **'This property has no effect while published collapse is disabled.'**
  String get wsPropertiesInactive;

  /// No description provided for @wsNavigationAll.
  ///
  /// In en, this message translates to:
  /// **'All titled elements'**
  String get wsNavigationAll;

  /// No description provided for @wsNavigationNone.
  ///
  /// In en, this message translates to:
  /// **'No navigation'**
  String get wsNavigationNone;

  /// No description provided for @wsNavigationCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom navigation'**
  String get wsNavigationCustom;

  /// No description provided for @wsTitleOverride.
  ///
  /// In en, this message translates to:
  /// **'Title override'**
  String get wsTitleOverride;

  /// No description provided for @wsCompactLayout.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get wsCompactLayout;

  /// No description provided for @wsWideLayout.
  ///
  /// In en, this message translates to:
  /// **'Wide'**
  String get wsWideLayout;

  /// No description provided for @wsCodeSourceConflict.
  ///
  /// In en, this message translates to:
  /// **'Move or remove the code authored in this block before setting src. Writerside rejects a nonempty code block with a source reference.'**
  String get wsCodeSourceConflict;

  /// No description provided for @wsInherited.
  ///
  /// In en, this message translates to:
  /// **'Inherit from list'**
  String get wsInherited;

  /// No description provided for @wsExternalImageSize.
  ///
  /// In en, this message translates to:
  /// **'Writerside does not reliably size externally hosted images. Existing dimensions can be inspected and removed.'**
  String get wsExternalImageSize;

  /// No description provided for @wsPropertiesNotSerialized.
  ///
  /// In en, this message translates to:
  /// **'This change did not reach the source. The draft has been retained.'**
  String get wsPropertiesNotSerialized;

  /// No description provided for @wsListItem.
  ///
  /// In en, this message translates to:
  /// **'List item'**
  String get wsListItem;

  /// No description provided for @wsSourceFile.
  ///
  /// In en, this message translates to:
  /// **'Source file'**
  String get wsSourceFile;

  /// No description provided for @wsLinkTarget.
  ///
  /// In en, this message translates to:
  /// **'Link target'**
  String get wsLinkTarget;

  /// No description provided for @wsPreviewImage.
  ///
  /// In en, this message translates to:
  /// **'Preview image'**
  String get wsPreviewImage;

  /// No description provided for @wsIncludedElement.
  ///
  /// In en, this message translates to:
  /// **'Included element'**
  String get wsIncludedElement;

  /// No description provided for @wsHelpModule.
  ///
  /// In en, this message translates to:
  /// **'Help module'**
  String get wsHelpModule;

  /// No description provided for @wsActionId.
  ///
  /// In en, this message translates to:
  /// **'Action ID'**
  String get wsActionId;

  /// No description provided for @wsKeymapHelpInstance.
  ///
  /// In en, this message translates to:
  /// **'Keymap help instance'**
  String get wsKeymapHelpInstance;

  /// No description provided for @wsShowInSource.
  ///
  /// In en, this message translates to:
  /// **'Show in Source'**
  String get wsShowInSource;

  /// No description provided for @wsOriginElement.
  ///
  /// In en, this message translates to:
  /// **'element override'**
  String get wsOriginElement;

  /// No description provided for @wsOriginAncestor.
  ///
  /// In en, this message translates to:
  /// **'parent element'**
  String get wsOriginAncestor;

  /// No description provided for @wsOriginModule.
  ///
  /// In en, this message translates to:
  /// **'module default'**
  String get wsOriginModule;

  /// No description provided for @wsOriginBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'built-in default'**
  String get wsOriginBuiltIn;

  /// No description provided for @wsOriginUnresolved.
  ///
  /// In en, this message translates to:
  /// **'unresolved'**
  String get wsOriginUnresolved;

  /// Effective Writerside property value and its localized origin. Attribute names are displayed separately without translation.
  ///
  /// In en, this message translates to:
  /// **'Effective: {value} — {origin}'**
  String wsEffectiveProperty(String value, String origin);

  /// Compact Element Properties control label or supporting value; source ownership and default resolution are unchanged.
  ///
  /// In en, this message translates to:
  /// **'Element'**
  String get wsElementSelector;

  /// Compact Element Properties control label or supporting value; source ownership and default resolution are unchanged.
  ///
  /// In en, this message translates to:
  /// **'Generated: {anchor}'**
  String wsGeneratedAnchorValue(String anchor);

  /// Compact Element Properties control label or supporting value; source ownership and default resolution are unchanged.
  ///
  /// In en, this message translates to:
  /// **'Default: {value}'**
  String wsDefaultProperty(String value);

  /// Compact Element Properties control label or supporting value; source ownership and default resolution are unchanged.
  ///
  /// In en, this message translates to:
  /// **'Default: {value} · {origin}'**
  String wsDefaultPropertyOrigin(String value, String origin);

  /// Compact Element Properties control label or supporting value; source ownership and default resolution are unchanged.
  ///
  /// In en, this message translates to:
  /// **'Resolved: {value}'**
  String wsResolvedProperty(String value);

  /// Compact Element Properties control label or supporting value; source ownership and default resolution are unchanged.
  ///
  /// In en, this message translates to:
  /// **'Unresolved'**
  String get wsPropertyUnresolved;

  /// Compact Element Properties control label or supporting value; source ownership and default resolution are unchanged.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get wsModule;

  /// Compact Element Properties control label or supporting value; source ownership and default resolution are unchanged.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get wsParent;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'List type'**
  String get wsListType;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Starting number'**
  String get wsStartingNumber;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Sorting'**
  String get wsListSorting;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Lettered list'**
  String get wsLetteredList;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Checkbox list'**
  String get wsCheckboxList;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'List without markers'**
  String get wsMarkerlessList;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get wsAscending;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get wsDescending;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'No sorting'**
  String get wsNoSorting;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'As written'**
  String get wsAsWritten;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Sentence case'**
  String get wsSentenceCase;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Title case'**
  String get wsTitleCase;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Lowercase'**
  String get wsLowerCase;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Uppercase'**
  String get wsUpperCase;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Markdown markers'**
  String get wsNativeMarkers;

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Marker start: {number}'**
  String wsListMarkerStart(String number);

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String wsListLevel(String level);

  /// Writerside list ownership or verified capitalization presentation.
  ///
  /// In en, this message translates to:
  /// **'The pinned builder ignores module <caps> rules. Use a local caps override or default-property.'**
  String get wsModuleCapsIgnored;

  /// No description provided for @wsInsertElements.
  ///
  /// In en, this message translates to:
  /// **'Insert elements'**
  String get wsInsertElements;

  /// No description provided for @wsAdmonitionsAndQuotes.
  ///
  /// In en, this message translates to:
  /// **'Admonitions and quotes'**
  String get wsAdmonitionsAndQuotes;

  /// No description provided for @wsSemanticText.
  ///
  /// In en, this message translates to:
  /// **'Semantic text'**
  String get wsSemanticText;

  /// No description provided for @wsPropertiesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The inspected element is unavailable. Inspect an element to continue.'**
  String get wsPropertiesUnavailable;

  /// No description provided for @searchDocumentsCategory.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get searchDocumentsCategory;

  /// No description provided for @searchTopicsCategory.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get searchTopicsCategory;

  /// No description provided for @searchCurrentDocument.
  ///
  /// In en, this message translates to:
  /// **'Current document'**
  String get searchCurrentDocument;

  /// No description provided for @searchCurrentWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Current workspace'**
  String get searchCurrentWorkspace;

  /// No description provided for @browseNotes.
  ///
  /// In en, this message translates to:
  /// **'Browse Nextcloud Notes'**
  String get browseNotes;

  /// No description provided for @searchActionsCommand.
  ///
  /// In en, this message translates to:
  /// **'Search Actions'**
  String get searchActionsCommand;

  /// No description provided for @searchDocumentsCommand.
  ///
  /// In en, this message translates to:
  /// **'Search Documents'**
  String get searchDocumentsCommand;

  /// No description provided for @searchTopicsCommand.
  ///
  /// In en, this message translates to:
  /// **'Search Topics'**
  String get searchTopicsCommand;

  /// No description provided for @searchRecentCommand.
  ///
  /// In en, this message translates to:
  /// **'Search Recent'**
  String get searchRecentCommand;

  /// No description provided for @searchResourceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This resource is unavailable.'**
  String get searchResourceUnavailable;

  /// Command to synchronize the active Nextcloud Notes account.
  ///
  /// In en, this message translates to:
  /// **'Sync notes'**
  String get notesSync;

  /// No description provided for @searchInWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Search in Workspace'**
  String get searchInWorkspace;

  /// No description provided for @searchCategory.
  ///
  /// In en, this message translates to:
  /// **'Search category'**
  String get searchCategory;

  /// No description provided for @clearHistorySearchScope.
  ///
  /// In en, this message translates to:
  /// **'Search history across documents'**
  String get clearHistorySearchScope;

  /// No description provided for @searchInDocument.
  ///
  /// In en, this message translates to:
  /// **'Search in Document'**
  String get searchInDocument;

  /// No description provided for @searchDocumentHint.
  ///
  /// In en, this message translates to:
  /// **'Search this document…'**
  String get searchDocumentHint;

  /// No description provided for @searchWorkspaceHint.
  ///
  /// In en, this message translates to:
  /// **'Search this workspace…'**
  String get searchWorkspaceHint;

  /// No description provided for @searchOutlineHint.
  ///
  /// In en, this message translates to:
  /// **'Search headings…'**
  String get searchOutlineHint;

  /// No description provided for @searchHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Search Local History…'**
  String get searchHistoryHint;

  /// No description provided for @searchEnterText.
  ///
  /// In en, this message translates to:
  /// **'Enter text to search'**
  String get searchEnterText;

  /// No description provided for @searchAccountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Account unavailable'**
  String get searchAccountUnavailable;

  /// No description provided for @searchDocumentsHint.
  ///
  /// In en, this message translates to:
  /// **'Search documents…'**
  String get searchDocumentsHint;

  /// No description provided for @searchTopicsHint.
  ///
  /// In en, this message translates to:
  /// **'Search topics…'**
  String get searchTopicsHint;

  /// No description provided for @searchRecentHint.
  ///
  /// In en, this message translates to:
  /// **'Search recent resources…'**
  String get searchRecentHint;

  /// No description provided for @searchActionsHint.
  ///
  /// In en, this message translates to:
  /// **'Search actions…'**
  String get searchActionsHint;

  /// No description provided for @searchRequiresNotesWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Requires a Notes workspace'**
  String get searchRequiresNotesWorkspace;

  /// Search and keyboard shortcut settings: searchSidebarLabel
  ///
  /// In en, this message translates to:
  /// **'Search:'**
  String get searchSidebarLabel;

  /// Search and keyboard shortcut settings: searchDocumentTextCategory
  ///
  /// In en, this message translates to:
  /// **'Document Text'**
  String get searchDocumentTextCategory;

  /// Search and keyboard shortcut settings: searchWorkspaceTextCategory
  ///
  /// In en, this message translates to:
  /// **'Workspace Text'**
  String get searchWorkspaceTextCategory;

  /// Search and keyboard shortcut settings: searchHeadingsCategory
  ///
  /// In en, this message translates to:
  /// **'Headings'**
  String get searchHeadingsCategory;

  /// Search and keyboard shortcut settings: shortcutUnassigned
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get shortcutUnassigned;

  /// Search and keyboard shortcut settings: shortcutPressKeys
  ///
  /// In en, this message translates to:
  /// **'Press a key combination…'**
  String get shortcutPressKeys;

  /// Search and keyboard shortcut settings: shortcutRecord
  ///
  /// In en, this message translates to:
  /// **'Record shortcut'**
  String get shortcutRecord;

  /// Search and keyboard shortcut settings: shortcutRestoreAll
  ///
  /// In en, this message translates to:
  /// **'Restore all defaults'**
  String get shortcutRestoreAll;

  /// Search and keyboard shortcut settings: shortcutRestoreAllQuestion
  ///
  /// In en, this message translates to:
  /// **'Restore every action’s default shortcut? Custom assignments will be removed.'**
  String get shortcutRestoreAllQuestion;

  /// Shown while changes to local preferences are awaiting a successful retry.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings. Retry to keep your changes after restart.'**
  String get settingsSaveFailed;

  /// Search and keyboard shortcut settings: shortcutSaveFailed
  ///
  /// In en, this message translates to:
  /// **'Shortcuts are active but could not be saved. Retry to keep them after restart.'**
  String get shortcutSaveFailed;

  /// Search and keyboard shortcut settings: shortcutRetry
  ///
  /// In en, this message translates to:
  /// **'Retry saving'**
  String get shortcutRetry;

  /// Search and keyboard shortcut settings: shortcutChanged
  ///
  /// In en, this message translates to:
  /// **'Assignments changed. Review the current shortcuts and try again.'**
  String get shortcutChanged;

  /// Search and keyboard shortcut settings: shortcutInvalid
  ///
  /// In en, this message translates to:
  /// **'This combination cannot be assigned in this context.'**
  String get shortcutInvalid;

  /// Search and keyboard shortcut settings: shortcutSystemWarning
  ///
  /// In en, this message translates to:
  /// **'This combination may be used by your desktop. BusyMark cannot override system shortcuts.'**
  String get shortcutSystemWarning;

  /// Search and keyboard shortcut settings: shortcutConflicts
  ///
  /// In en, this message translates to:
  /// **'This shortcut overlaps these actions:'**
  String get shortcutConflicts;

  /// Search and keyboard shortcut settings: shortcutRemove
  ///
  /// In en, this message translates to:
  /// **'Remove assignment'**
  String get shortcutRemove;

  /// Search and keyboard shortcut settings: shortcutRestoreDefault
  ///
  /// In en, this message translates to:
  /// **'Restore default'**
  String get shortcutRestoreDefault;

  /// Search and keyboard shortcut settings: shortcutAssign
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get shortcutAssign;

  /// Search and keyboard shortcut settings: shortcutReassign
  ///
  /// In en, this message translates to:
  /// **'Reassign'**
  String get shortcutReassign;

  /// Search and keyboard shortcut settings: shortcutContextApplication
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get shortcutContextApplication;

  /// Search and keyboard shortcut settings: shortcutContextDocument
  ///
  /// In en, this message translates to:
  /// **'Document views'**
  String get shortcutContextDocument;

  /// Search and keyboard shortcut settings: shortcutContextEditor
  ///
  /// In en, this message translates to:
  /// **'Editor and Source'**
  String get shortcutContextEditor;

  /// Search and keyboard shortcut settings: shortcutContextWritersideSource
  ///
  /// In en, this message translates to:
  /// **'Writerside Source'**
  String get shortcutContextWritersideSource;

  /// Search and keyboard shortcut settings: shortcutContextWorkspace
  ///
  /// In en, this message translates to:
  /// **'Workspace navigation'**
  String get shortcutContextWorkspace;

  /// Search and keyboard shortcut settings: shortcutContextTree
  ///
  /// In en, this message translates to:
  /// **'Sidebar trees'**
  String get shortcutContextTree;

  /// No description provided for @searchHeadingsCommand.
  ///
  /// In en, this message translates to:
  /// **'Search Headings'**
  String get searchHeadingsCommand;

  /// No description provided for @shortcutFixed.
  ///
  /// In en, this message translates to:
  /// **'Handled by the editor; not configurable.'**
  String get shortcutFixed;

  /// No description provided for @shortcutDefaultConflict.
  ///
  /// In en, this message translates to:
  /// **'Default shortcut conflicts with a custom assignment.'**
  String get shortcutDefaultConflict;

  /// No description provided for @shortcutCurrentBinding.
  ///
  /// In en, this message translates to:
  /// **'Current shortcut'**
  String get shortcutCurrentBinding;

  /// No description provided for @shortcutProposedBinding.
  ///
  /// In en, this message translates to:
  /// **'Proposed shortcut'**
  String get shortcutProposedBinding;

  /// No description provided for @notesActions.
  ///
  /// In en, this message translates to:
  /// **'Notes actions'**
  String get notesActions;

  /// No description provided for @noteActions.
  ///
  /// In en, this message translates to:
  /// **'Note actions'**
  String get noteActions;

  /// No description provided for @noteProperties.
  ///
  /// In en, this message translates to:
  /// **'Note Properties'**
  String get noteProperties;

  /// No description provided for @notesExportAll.
  ///
  /// In en, this message translates to:
  /// **'Export All Notes…'**
  String get notesExportAll;

  /// No description provided for @notesExportCategory.
  ///
  /// In en, this message translates to:
  /// **'Export Category…'**
  String get notesExportCategory;

  /// No description provided for @notesOfflineAll.
  ///
  /// In en, this message translates to:
  /// **'Keep All Notes Available Offline'**
  String get notesOfflineAll;

  /// No description provided for @notesOfflineCategory.
  ///
  /// In en, this message translates to:
  /// **'Keep Category Available Offline'**
  String get notesOfflineCategory;

  /// No description provided for @notesOfflineRemoveAll.
  ///
  /// In en, this message translates to:
  /// **'Remove All Notes Offline Requirement'**
  String get notesOfflineRemoveAll;

  /// No description provided for @notesOfflineRemoveCategory.
  ///
  /// In en, this message translates to:
  /// **'Remove Category Offline Requirement'**
  String get notesOfflineRemoveCategory;

  /// No description provided for @notesOfflinePause.
  ///
  /// In en, this message translates to:
  /// **'Pause Downloads'**
  String get notesOfflinePause;

  /// No description provided for @notesOfflineResume.
  ///
  /// In en, this message translates to:
  /// **'Resume Downloads'**
  String get notesOfflineResume;

  /// No description provided for @notesOfflineKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this note available offline'**
  String get notesOfflineKeep;

  /// No description provided for @notesOfflineRetentionHelp.
  ///
  /// In en, this message translates to:
  /// **'Removing this requirement keeps existing cached content. A category or account requirement may still retain this note.'**
  String get notesOfflineRetentionHelp;

  /// No description provided for @notesOfflineBroader.
  ///
  /// In en, this message translates to:
  /// **'This note is also retained by a category or account requirement.'**
  String get notesOfflineBroader;

  /// No description provided for @notesOfflineExternal.
  ///
  /// In en, this message translates to:
  /// **'External media requires a connection. BusyMark retains note text and supported Notes attachments.'**
  String get notesOfflineExternal;

  /// No description provided for @notesEmptyAll.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. Create a note to get started.'**
  String get notesEmptyAll;

  /// No description provided for @notesEmptyFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorite notes.'**
  String get notesEmptyFavorites;

  /// No description provided for @notesEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'No notes in this category.'**
  String get notesEmptyCategory;

  /// No description provided for @notesEmptyUncategorized.
  ///
  /// In en, this message translates to:
  /// **'No uncategorized notes.'**
  String get notesEmptyUncategorized;

  /// No description provided for @notesEmptyRecovery.
  ///
  /// In en, this message translates to:
  /// **'No retained notes to recover.'**
  String get notesEmptyRecovery;

  /// No description provided for @notesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not load the local Notes store. Retry to open your cached notes.'**
  String get notesLoadFailed;

  /// No description provided for @notesOperationFailed.
  ///
  /// In en, this message translates to:
  /// **'The operation could not finish. Your draft is retained. Review Save and any conflicts, then try again.'**
  String get notesOperationFailed;

  /// No description provided for @notesInspectionFailed.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not inspect attachments. Retry to review availability.'**
  String get notesInspectionFailed;

  /// No description provided for @notesStartingConnection.
  ///
  /// In en, this message translates to:
  /// **'Starting Nextcloud connection…'**
  String get notesStartingConnection;

  /// No description provided for @notesVerifyingConnection.
  ///
  /// In en, this message translates to:
  /// **'Verifying Notes access…'**
  String get notesVerifyingConnection;

  /// No description provided for @notesCancellingConnection.
  ///
  /// In en, this message translates to:
  /// **'Cancelling login and cleaning up…'**
  String get notesCancellingConnection;

  /// No description provided for @notesRemovingConnection.
  ///
  /// In en, this message translates to:
  /// **'Removing the local account…'**
  String get notesRemovingConnection;

  /// No description provided for @notesRemovedWarning.
  ///
  /// In en, this message translates to:
  /// **'The local Nextcloud account was removed. App-password revocation was not confirmed. Remove BusyMark’s app password in Nextcloud Security settings.'**
  String get notesRemovedWarning;

  /// No description provided for @notesBuffersNotSaved.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not save all open notes locally. Review Save, conflicts, or normalization in the workspace before trying again. Pending local changes may still need to synchronize with Nextcloud.'**
  String get notesBuffersNotSaved;

  /// No description provided for @notesSettingsLeave.
  ///
  /// In en, this message translates to:
  /// **'Save changes to Nextcloud settings before leaving?'**
  String get notesSettingsLeave;

  /// No description provided for @notesSettingsLeaveHelp.
  ///
  /// In en, this message translates to:
  /// **'Your Notes folder and suffix changes have not been sent to Nextcloud.'**
  String get notesSettingsLeaveHelp;

  /// No description provided for @notesSettingsReload.
  ///
  /// In en, this message translates to:
  /// **'Reload Server Settings…'**
  String get notesSettingsReload;

  /// No description provided for @notesSettingsReloadHelp.
  ///
  /// In en, this message translates to:
  /// **'Reloading replaces your draft with the current settings on Nextcloud. Discard this draft and reload?'**
  String get notesSettingsReloadHelp;

  /// No description provided for @notesSettingsRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud accepted the settings update, but refreshing notes failed. The displayed settings are the server’s acknowledged values. Retry the refresh from Notes.'**
  String get notesSettingsRefreshFailed;

  /// No description provided for @notesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud is unavailable. Cached notes remain available; local changes are waiting to synchronize.'**
  String get notesUnavailable;

  /// No description provided for @notesStorageFull.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud storage is full. Free space on the server, then retry.'**
  String get notesStorageFull;

  /// No description provided for @notesRejected.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud rejected this change. Review the note and save a local copy before retrying.'**
  String get notesRejected;

  /// No description provided for @notesThrottled.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud asked BusyMark to wait. Synchronization resumes after the retry deadline.'**
  String get notesThrottled;

  /// No description provided for @notesRecoveryRequired.
  ///
  /// In en, this message translates to:
  /// **'This change requires review before synchronization can continue.'**
  String get notesRecoveryRequired;

  /// No description provided for @notesScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning files…'**
  String get notesScanning;

  /// No description provided for @notesCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling… Waiting for the current operation to settle.'**
  String get notesCancelling;

  /// No description provided for @notesCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get notesCancelled;

  /// No description provided for @notesPartial.
  ///
  /// In en, this message translates to:
  /// **'Partially completed'**
  String get notesPartial;

  /// No description provided for @notesTransferFailed.
  ///
  /// In en, this message translates to:
  /// **'Transfer failed. Review the outcome before retrying.'**
  String get notesTransferFailed;

  /// No description provided for @notesImportPartialHelp.
  ///
  /// In en, this message translates to:
  /// **'Earlier items may already be saved locally. Resume this import to continue without duplicating them.'**
  String get notesImportPartialHelp;

  /// No description provided for @notesNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get notesNotStarted;

  /// No description provided for @notesCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get notesCreated;

  /// No description provided for @notesRemoteDeleteUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This server does not support deleting remote attachments.'**
  String get notesRemoteDeleteUnavailable;

  /// No description provided for @notesCurrentText.
  ///
  /// In en, this message translates to:
  /// **'Current retained text'**
  String get notesCurrentText;

  /// No description provided for @notesRecovering.
  ///
  /// In en, this message translates to:
  /// **'Recovering as a new note…'**
  String get notesRecovering;

  /// No description provided for @notesReadOnlyHelp.
  ///
  /// In en, this message translates to:
  /// **'This note is read-only. You can change its favorite status or save a local copy.'**
  String get notesReadOnlyHelp;

  /// No description provided for @notesSort.
  ///
  /// In en, this message translates to:
  /// **'Sort notes'**
  String get notesSort;

  /// No description provided for @notesPathRelative.
  ///
  /// In en, this message translates to:
  /// **'The Notes folder path is relative to your Nextcloud storage.'**
  String get notesPathRelative;

  /// No description provided for @notesSettingsStale.
  ///
  /// In en, this message translates to:
  /// **'The settings changed on Nextcloud. Reload and review the server values before replacing your draft.'**
  String get notesSettingsStale;

  /// No description provided for @notesDownloadsPaused.
  ///
  /// In en, this message translates to:
  /// **'Downloads paused'**
  String get notesDownloadsPaused;

  /// No description provided for @notesExportNotPublished.
  ///
  /// In en, this message translates to:
  /// **'No export was published.'**
  String get notesExportNotPublished;

  /// No description provided for @notesKeyringUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unlock the desktop keyring and try again.'**
  String get notesKeyringUnavailable;

  /// No description provided for @notesConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to Nextcloud Notes. Check the server address and try again.'**
  String get notesConnectFailed;

  /// No description provided for @notesAccountMismatch.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the same Nextcloud account. Remove this account first to connect a different one.'**
  String get notesAccountMismatch;

  /// No description provided for @notesLocalRemovalFailed.
  ///
  /// In en, this message translates to:
  /// **'Local account cleanup failed. The account is retained so you can retry removal.'**
  String get notesLocalRemovalFailed;

  /// No description provided for @notesTransferring.
  ///
  /// In en, this message translates to:
  /// **'Transferring notes…'**
  String get notesTransferring;

  /// No description provided for @notesTechnicalDetails.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get notesTechnicalDetails;

  /// No description provided for @notesPauseRequirement.
  ///
  /// In en, this message translates to:
  /// **'Pause Offline Requirement'**
  String get notesPauseRequirement;

  /// No description provided for @notesResumeRequirement.
  ///
  /// In en, this message translates to:
  /// **'Resume Offline Requirement'**
  String get notesResumeRequirement;

  /// Return from the shared Git review surface to the authoring document.
  ///
  /// In en, this message translates to:
  /// **'Return to document'**
  String get gitReturnToDocument;

  /// Read-only historical document label.
  ///
  /// In en, this message translates to:
  /// **'Read-only snapshot · {revision} · {path}'**
  String gitSnapshotLabel(String revision, String path);

  /// Explain a byte-preserving Git filename that the authoring editor cannot open.
  ///
  /// In en, this message translates to:
  /// **'This filename contains non-UTF-8 bytes. Git review and staging remain available; the document editor requires a UTF-8 filename.'**
  String get gitNonUtf8FilenameMessage;

  /// Shared Git interface: Merge in progress
  ///
  /// In en, this message translates to:
  /// **'Merge in progress'**
  String get gitUiMergeInProgress;

  /// Shared Git interface: Rebase in progress
  ///
  /// In en, this message translates to:
  /// **'Rebase in progress'**
  String get gitUiRebaseInProgress;

  /// Shared Git interface: Cherry-pick in progress
  ///
  /// In en, this message translates to:
  /// **'Cherry-pick in progress'**
  String get gitUiCherryPickInProgress;

  /// Shared Git interface: Revert in progress
  ///
  /// In en, this message translates to:
  /// **'Revert in progress'**
  String get gitUiRevertInProgress;

  /// Shared Git interface: Patch application in progress
  ///
  /// In en, this message translates to:
  /// **'Patch application in progress'**
  String get gitUiPatchApplicationInProgress;

  /// Shared Git interface: Squash merge result awaiting commit
  ///
  /// In en, this message translates to:
  /// **'Squash merge result awaiting commit'**
  String get gitUiSquashMergeResultAwaitingCommit;

  /// Shared Git interface: Unresolved index conflicts
  ///
  /// In en, this message translates to:
  /// **'Unresolved index conflicts'**
  String get gitUiUnresolvedIndexConflicts;

  /// Shared Git interface:  · unresolved conflicts
  ///
  /// In en, this message translates to:
  /// **' · unresolved conflicts'**
  String get gitUiUnresolvedConflicts;

  /// Shared Git interface: Review operation
  ///
  /// In en, this message translates to:
  /// **'Review operation'**
  String get gitUiReviewOperation;

  /// Shared Git interface: Refresh
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get gitUiRefresh;

  /// Shared Git interface: Create named stash
  ///
  /// In en, this message translates to:
  /// **'Create named stash'**
  String get gitUiCreateNamedStash;

  /// Shared Git interface: Create stash…
  ///
  /// In en, this message translates to:
  /// **'Create stash…'**
  String get gitUiCreateStash;

  /// Shared Git interface: No stashes
  ///
  /// In en, this message translates to:
  /// **'No stashes'**
  String get gitUiNoStashes;

  /// Shared Git interface: Select a stash to inspect its changes
  ///
  /// In en, this message translates to:
  /// **'Select a stash to inspect its changes'**
  String get gitUiSelectAStashToInspectItsChanges;

  /// Shared Git interface: Stashed untracked files
  ///
  /// In en, this message translates to:
  /// **'Stashed untracked files'**
  String get gitUiStashedUntrackedFiles;

  /// Shared Git interface: Inspect stashed untracked files…
  ///
  /// In en, this message translates to:
  /// **'Inspect stashed untracked files…'**
  String get gitUiInspectStashedUntrackedFiles;

  /// Shared Git interface: Reinstate the stash’s staged/index state when applying
  ///
  /// In en, this message translates to:
  /// **'Reinstate the stash’s staged/index state when applying'**
  String get gitUiReinstateTheStashSStagedIndexStateWhenApplying;

  /// Shared Git interface: Apply and retain
  ///
  /// In en, this message translates to:
  /// **'Apply and retain'**
  String get gitUiApplyAndRetain;

  /// Shared Git interface: Pop…
  ///
  /// In en, this message translates to:
  /// **'Pop…'**
  String get gitUiPop;

  /// Shared Git interface: Create branch…
  ///
  /// In en, this message translates to:
  /// **'Create branch…'**
  String get gitUiCreateBranch;

  /// Shared Git interface: Drop stash…
  ///
  /// In en, this message translates to:
  /// **'Drop stash…'**
  String get gitUiDropStash;

  /// Shared Git interface: Branch from stash
  ///
  /// In en, this message translates to:
  /// **'Branch from stash'**
  String get gitUiBranchFromStash;

  /// Shared Git interface: Create/switch to a branch at the stash’s original base, then apply it. The original stash is retained for explicit later deletion.
  ///
  /// In en, this message translates to:
  /// **'Create/switch to a branch at the stash’s original base, then apply it. The original stash is retained for explicit later deletion.'**
  String get gitUiCreateSwitchToABranchAtTheStashSOriginal;

  /// Shared Git interface: {arg0} this stash?
  ///
  /// In en, this message translates to:
  /// **'{arg0} this stash?'**
  String gitUiArg0ThisStash(String arg0);

  /// Shared Git interface: The original stash is retained if applying conflicts.
  ///
  /// In en, this message translates to:
  /// **'The original stash is retained if applying conflicts.'**
  String get gitUiTheOriginalStashIsRetainedIfApplyingConflicts;

  /// Shared Git interface: Deletes this stash entry. Its changes are not applied.
  ///
  /// In en, this message translates to:
  /// **'Deletes this stash entry. Its changes are not applied.'**
  String get gitUiDeletesThisStashEntryItsChangesAreNotApplied;

  /// Shared Git interface: Resolve the unmerged files. Git has no stash continue or abort command; the original stash remains.
  ///
  /// In en, this message translates to:
  /// **'Resolve the unmerged files. Git has no stash continue or abort command; the original stash remains.'**
  String get gitUiResolveTheUnmergedFilesGitHasNoStashContinueOr;

  /// Shared Git interface: Stash name/message
  ///
  /// In en, this message translates to:
  /// **'Stash name/message'**
  String get gitUiStashNameMessage;

  /// Shared Git interface: Stash content and resulting index
  ///
  /// In en, this message translates to:
  /// **'Stash content and resulting index'**
  String get gitUiStashContentAndResultingIndex;

  /// Shared Git interface: Stash tracked working and staged changes
  ///
  /// In en, this message translates to:
  /// **'Stash tracked working and staged changes'**
  String get gitUiStashTrackedWorkingAndStagedChanges;

  /// Shared Git interface: Stash changes, leave staged changes in place (--keep-index)
  ///
  /// In en, this message translates to:
  /// **'Stash changes, leave staged changes in place (--keep-index)'**
  String get gitUiStashChangesLeaveStagedChangesInPlaceKeepIndex;

  /// Shared Git interface: Stash only staged changes (--staged)
  ///
  /// In en, this message translates to:
  /// **'Stash only staged changes (--staged)'**
  String get gitUiStashOnlyStagedChangesStaged;

  /// Shared Git interface: Include untracked files
  ///
  /// In en, this message translates to:
  /// **'Include untracked files'**
  String get gitUiIncludeUntrackedFiles;

  /// Shared Git interface: All eligible paths in this repository
  ///
  /// In en, this message translates to:
  /// **'All eligible paths in this repository'**
  String get gitUiAllEligiblePathsInThisRepository;

  /// Shared Git interface: No eligible changes for these stash options.
  ///
  /// In en, this message translates to:
  /// **'No eligible changes for these stash options.'**
  String get gitUiNoEligibleChangesForTheseStashOptions;

  /// Shared Git interface: Select at least one eligible path.
  ///
  /// In en, this message translates to:
  /// **'Select at least one eligible path.'**
  String get gitUiSelectAtLeastOneEligiblePath;

  /// Shared Git interface: Create stash
  ///
  /// In en, this message translates to:
  /// **'Create stash'**
  String get gitUiCreateStash2;

  /// Shared Git interface: Create worktree…
  ///
  /// In en, this message translates to:
  /// **'Create worktree…'**
  String get gitUiCreateWorktree;

  /// Shared Git interface: Create a commit before creating a worktree at HEAD.
  ///
  /// In en, this message translates to:
  /// **'Create a commit before creating a worktree at HEAD.'**
  String get gitUiCreateACommitBeforeCreatingAWorktreeAtHEAD;

  /// Shared Git interface: detached HEAD
  ///
  /// In en, this message translates to:
  /// **'detached HEAD'**
  String get gitUiDetachedHEAD;

  /// Shared Git interface: Current ·
  ///
  /// In en, this message translates to:
  /// **'Current · '**
  String get gitUiCurrent;

  /// Shared Git interface: Locked ·
  ///
  /// In en, this message translates to:
  /// **'Locked · '**
  String get gitUiLocked;

  /// Shared Git interface: Open in BusyStack ·
  ///
  /// In en, this message translates to:
  /// **'Open in BusyStack · '**
  String get gitUiOpenInBusyStack;

  /// Shared Git interface: Status not inspected
  ///
  /// In en, this message translates to:
  /// **'Status not inspected'**
  String get gitUiStatusNotInspected;

  /// Shared Git interface: Dirty
  ///
  /// In en, this message translates to:
  /// **'Dirty'**
  String get gitUiDirty;

  /// Shared Git interface: Clean
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get gitUiClean;

  /// Shared Git interface: Open working folder
  ///
  /// In en, this message translates to:
  /// **'Open working folder'**
  String get gitUiOpenWorkingFolder;

  /// Shared Git interface: Move worktree…
  ///
  /// In en, this message translates to:
  /// **'Move worktree…'**
  String get gitUiMoveWorktree;

  /// Shared Git interface: Unlock
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get gitUiUnlock;

  /// Shared Git interface: Lock
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get gitUiLock;

  /// Shared Git interface: Remove clean worktree…
  ///
  /// In en, this message translates to:
  /// **'Remove clean worktree…'**
  String get gitUiRemoveCleanWorktree;

  /// Shared Git interface: Review removal including local changes…
  ///
  /// In en, this message translates to:
  /// **'Review removal including local changes…'**
  String get gitUiReviewRemovalIncludingLocalChanges;

  /// Shared Git interface: New worktree folder name
  ///
  /// In en, this message translates to:
  /// **'New worktree folder name'**
  String get gitUiNewWorktreeFolderName;

  /// Shared Git interface: New worktree branch
  ///
  /// In en, this message translates to:
  /// **'New worktree branch'**
  String get gitUiNewWorktreeBranch;

  /// Shared Git interface: Create {arg0}/{arg1} with a new local branch at {arg2} ({arg3}).
  ///
  /// In en, this message translates to:
  /// **'Create {arg0}/{arg1} with a new local branch at {arg2} ({arg3}).'**
  String gitUiCreateArg0Arg1WithANewLocalBranchAtArg2(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  );

  /// Shared Git interface: Destination folder name
  ///
  /// In en, this message translates to:
  /// **'Destination folder name'**
  String get gitUiDestinationFolderName;

  /// Shared Git interface: Remove worktree?
  ///
  /// In en, this message translates to:
  /// **'Remove worktree?'**
  String get gitUiRemoveWorktree;

  /// Shared Git interface: Explicitly discard all local tracked/untracked changes in this worktree. Locked/in-use worktrees remain protected.
  ///
  /// In en, this message translates to:
  /// **'Explicitly discard all local tracked/untracked changes in this worktree. Locked/in-use worktrees remain protected.'**
  String
  get gitUiExplicitlyDiscardAllLocalTrackedUntrackedChangesInThisWorktree;

  /// Shared Git interface: Git refuses removal if there are local changes, untracked files, or a lock.
  ///
  /// In en, this message translates to:
  /// **'Git refuses removal if there are local changes, untracked files, or a lock.'**
  String get gitUiGitRefusesRemovalIfThereAreLocalChangesUntrackedFiles;

  /// Shared Git interface: Discard local worktree contents and remove
  ///
  /// In en, this message translates to:
  /// **'Discard local worktree contents and remove'**
  String get gitUiDiscardLocalWorktreeContentsAndRemove;

  /// Shared Git interface: Remove clean worktree
  ///
  /// In en, this message translates to:
  /// **'Remove clean worktree'**
  String get gitUiRemoveCleanWorktree2;

  /// Shared Git interface: Explicitly recurse into nested submodules for updates/synchronization
  ///
  /// In en, this message translates to:
  /// **'Explicitly recurse into nested submodules for updates/synchronization'**
  String
  get gitUiExplicitlyRecurseIntoNestedSubmodulesForUpdatesSynchronization;

  /// Shared Git interface: No recorded submodules
  ///
  /// In en, this message translates to:
  /// **'No recorded submodules'**
  String get gitUiNoRecordedSubmodules;

  /// Shared Git interface: not initialized
  ///
  /// In en, this message translates to:
  /// **'not initialized'**
  String get gitUiNotInitialized;

  /// Shared Git interface: Parent gitlink: {arg0}
  ///
  /// In en, this message translates to:
  /// **'Parent gitlink: {arg0}\nChecked out: {arg1}\n'**
  String gitUiParentGitlinkArg0CheckedOutArg1(String arg0, String arg1);

  /// Shared Git interface: Dirty nested repository
  ///
  /// In en, this message translates to:
  /// **'Dirty nested repository'**
  String get gitUiDirtyNestedRepository;

  /// Shared Git interface: Clean nested repository
  ///
  /// In en, this message translates to:
  /// **'Clean nested repository'**
  String get gitUiCleanNestedRepository;

  /// Shared Git interface: Nested status unavailable
  ///
  /// In en, this message translates to:
  /// **'Nested status unavailable'**
  String get gitUiNestedStatusUnavailable;

  /// Shared Git interface: Enter nested repository
  ///
  /// In en, this message translates to:
  /// **'Enter nested repository'**
  String get gitUiEnterNestedRepository;

  /// Shared Git interface: Initialize configuration
  ///
  /// In en, this message translates to:
  /// **'Initialize configuration'**
  String get gitUiInitializeConfiguration;

  /// Shared Git interface: Update to parent’s recorded commit…
  ///
  /// In en, this message translates to:
  /// **'Update to parent’s recorded commit…'**
  String get gitUiUpdateToParentSRecordedCommit;

  /// Shared Git interface: Follow configured remote branch…
  ///
  /// In en, this message translates to:
  /// **'Follow configured remote branch…'**
  String get gitUiFollowConfiguredRemoteBranch;

  /// Shared Git interface: Synchronize configured URLs…
  ///
  /// In en, this message translates to:
  /// **'Synchronize configured URLs…'**
  String get gitUiSynchronizeConfiguredURLs;

  /// Shared Git interface: Stage current submodule pointer in parent
  ///
  /// In en, this message translates to:
  /// **'Stage current submodule pointer in parent'**
  String get gitUiStageCurrentSubmodulePointerInParent;

  /// Shared Git interface: Parent and submodule commits, pushes, and dirty state remain separate. Browsing does not initialize or update them.
  ///
  /// In en, this message translates to:
  /// **'Parent and submodule commits, pushes, and dirty state remain separate. Browsing does not initialize or update them.'**
  String get gitUiParentAndSubmoduleCommitsPushesAndDirtyStateRemainSeparate;

  /// Shared Git interface: Fetch and check out the configured remote branch’s commit. This differs from the parent’s recorded gitlink. Recursive: {arg0}.
  ///
  /// In en, this message translates to:
  /// **'Fetch and check out the configured remote branch’s commit. This differs from the parent’s recorded gitlink. Recursive: {arg0}.'**
  String gitUiFetchAndCheckOutTheConfiguredRemoteBranchSCommit(String arg0);

  /// Shared Git interface: Initialize as needed and check out exactly {arg0}. Recursive: {arg1}.
  ///
  /// In en, this message translates to:
  /// **'Initialize as needed and check out exactly {arg0}. Recursive: {arg1}.'**
  String gitUiInitializeAsNeededAndCheckOutExactlyArg0RecursiveArg1(
    String arg0,
    String arg1,
  );

  /// Shared Git interface: Apply the reviewed submodule configuration operation. Recursive: {arg0}.
  ///
  /// In en, this message translates to:
  /// **'Apply the reviewed submodule configuration operation. Recursive: {arg0}.'**
  String gitUiApplyTheReviewedSubmoduleConfigurationOperationRecursiveArg0(
    String arg0,
  );

  /// Shared Git interface: Apply submodule operation
  ///
  /// In en, this message translates to:
  /// **'Apply submodule operation'**
  String get gitUiApplySubmoduleOperation;

  /// Shared Git interface: Inspect a recorded revision or create a recovery branch. Reflog does not recover arbitrary unsaved or untracked content.
  ///
  /// In en, this message translates to:
  /// **'Inspect a recorded revision or create a recovery branch. Reflog does not recover arbitrary unsaved or untracked content.'**
  String get gitUiInspectARecordedRevisionOrCreateARecoveryBranchReflog;

  /// Shared Git interface: Select a reflog entry
  ///
  /// In en, this message translates to:
  /// **'Select a reflog entry'**
  String get gitUiSelectAReflogEntry;

  /// Shared Git interface: Previous page
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get gitUiPreviousPage;

  /// Shared Git interface: Next page
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get gitUiNextPage;

  /// Shared Git interface: Recovery branch name
  ///
  /// In en, this message translates to:
  /// **'Recovery branch name'**
  String get gitUiRecoveryBranchName;

  /// Shared Git interface: Creates a branch at {arg0}; working files and the current branch are unchanged.
  ///
  /// In en, this message translates to:
  /// **'Creates a branch at {arg0}; working files and the current branch are unchanged.'**
  String gitUiCreatesABranchAtArg0WorkingFilesAndTheCurrent(String arg0);

  /// Shared Git interface: Create recovery branch…
  ///
  /// In en, this message translates to:
  /// **'Create recovery branch…'**
  String get gitUiCreateRecoveryBranch;

  /// Shared Git interface: Read-only recovery snapshot
  ///
  /// In en, this message translates to:
  /// **'Read-only recovery snapshot'**
  String get gitUiReadOnlyRecoverySnapshot;

  /// Shared Git interface: Inspect snapshot…
  ///
  /// In en, this message translates to:
  /// **'Inspect snapshot…'**
  String get gitUiInspectSnapshot;

  /// Shared Git interface: Review reset…
  ///
  /// In en, this message translates to:
  /// **'Review reset…'**
  String get gitUiReviewReset;

  /// Shared Git interface: Page {arg0}
  ///
  /// In en, this message translates to:
  /// **'Page {arg0}'**
  String gitUiPageArg0(String arg0);

  /// Shared Git interface: A Git text history must own its editable field.
  ///
  /// In en, this message translates to:
  /// **'A Git text history must own its editable field.'**
  String get gitUiAGitTextHistoryMustOwnItsEditableField;

  /// Shared Git interface: Edit HEAD | Index | Working Tree…
  ///
  /// In en, this message translates to:
  /// **'Edit HEAD | Index | Working Tree…'**
  String get gitUiEditHEADIndexWorkingTree;

  /// Shared Git interface: The reviewed index or working content changed. Refresh this comparison before staging.
  ///
  /// In en, this message translates to:
  /// **'The reviewed index or working content changed. Refresh this comparison before staging.'**
  String get gitUiTheReviewedIndexOrWorkingContentChangedRefreshThisComparison;

  /// Shared Git interface: Refresh comparison
  ///
  /// In en, this message translates to:
  /// **'Refresh comparison'**
  String get gitUiRefreshComparison;

  /// Shared Git interface: Previous changed file
  ///
  /// In en, this message translates to:
  /// **'Previous changed file'**
  String get gitUiPreviousChangedFile;

  /// Shared Git interface: Next changed file
  ///
  /// In en, this message translates to:
  /// **'Next changed file'**
  String get gitUiNextChangedFile;

  /// Shared Git interface: Previous difference
  ///
  /// In en, this message translates to:
  /// **'Previous difference'**
  String get gitUiPreviousDifference;

  /// Shared Git interface: Next difference
  ///
  /// In en, this message translates to:
  /// **'Next difference'**
  String get gitUiNextDifference;

  /// Shared Git interface: Comparison mode
  ///
  /// In en, this message translates to:
  /// **'Comparison mode'**
  String get gitUiComparisonMode;

  /// Shared Git interface: Side by side
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get gitUiSideBySide;

  /// Shared Git interface: Unified
  ///
  /// In en, this message translates to:
  /// **'Unified'**
  String get gitUiUnified;

  /// Shared Git interface: Diff display options
  ///
  /// In en, this message translates to:
  /// **'Diff display options'**
  String get gitUiDiffDisplayOptions;

  /// Shared Git interface: Wrap
  ///
  /// In en, this message translates to:
  /// **'Wrap'**
  String get gitUiWrap;

  /// Shared Git interface: Words
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get gitUiWords;

  /// Shared Git interface: Collapse context
  ///
  /// In en, this message translates to:
  /// **'Collapse context'**
  String get gitUiCollapseContext;

  /// Shared Git interface: Ignore whitespace
  ///
  /// In en, this message translates to:
  /// **'Ignore whitespace'**
  String get gitUiIgnoreWhitespace;

  /// Shared Git interface: Search comparison
  ///
  /// In en, this message translates to:
  /// **'Search comparison'**
  String get gitUiSearchComparison;

  /// Shared Git interface: Search
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get gitUiSearch;

  /// Shared Git interface: Close search
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get gitUiCloseSearch;

  /// Shared Git interface: Staging actions
  ///
  /// In en, this message translates to:
  /// **'Staging actions'**
  String get gitUiStagingActions;

  /// Shared Git interface: Staging actions…
  ///
  /// In en, this message translates to:
  /// **'Staging actions…'**
  String get gitUiStagingActions2;

  /// Shared Git interface: Unstage selected changed lines
  ///
  /// In en, this message translates to:
  /// **'Unstage selected changed lines'**
  String get gitUiUnstageSelectedChangedLines;

  /// Shared Git interface: Stage selected changed lines
  ///
  /// In en, this message translates to:
  /// **'Stage selected changed lines'**
  String get gitUiStageSelectedChangedLines;

  /// Shared Git interface: Unstage whole file
  ///
  /// In en, this message translates to:
  /// **'Unstage whole file'**
  String get gitUiUnstageWholeFile;

  /// Shared Git interface: Stage whole file
  ///
  /// In en, this message translates to:
  /// **'Stage whole file'**
  String get gitUiStageWholeFile;

  /// Shared Git interface: {arg0} whitespace-only changed lines hidden · Show exact changes
  ///
  /// In en, this message translates to:
  /// **'{arg0} whitespace-only changed lines hidden · Show exact changes'**
  String gitUiArg0WhitespaceOnlyChangedLinesHiddenShowExactChanges(String arg0);

  /// Shared Git interface: {arg0} changed lines selected.
  ///
  /// In en, this message translates to:
  /// **'{arg0} changed lines selected.'**
  String gitUiArg0ChangedLinesSelectedDisplaySettingsNeverAlterTheStaged(
    String arg0,
  );

  /// Shared Git interface: Read-only comparison · Copy text or adjust display settings.
  ///
  /// In en, this message translates to:
  /// **'Read-only comparison · Copy text or adjust display settings.'**
  String get gitUiReadOnlyComparisonCopyTextOrAdjustDisplaySettings;

  /// Shared Git interface:  · no final newline
  ///
  /// In en, this message translates to:
  /// **' · no final newline'**
  String get gitUiNoFinalNewline;

  /// Shared Git interface: {arg0} · {arg1} · {arg2} bytes{arg3}
  ///
  /// In en, this message translates to:
  /// **'{arg0} · {arg1} · {arg2} bytes{arg3}'**
  String gitUiArg0Arg1Arg2BytesArg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  );

  /// Shared Git interface: Text comparison is unavailable for these contents.
  ///
  /// In en, this message translates to:
  /// **'Text comparison is unavailable for these contents.'**
  String get gitUiTextComparisonIsUnavailableForTheseContents;

  /// Shared Git interface: This comparison exceeds the bounded text review limit. The contents have not been declared identical.
  ///
  /// In en, this message translates to:
  /// **'This comparison exceeds the bounded text review limit. The contents have not been declared identical.'**
  String get gitUiThisComparisonExceedsTheBoundedTextReviewLimitTheContents;

  /// Shared Git interface: The compared contents are identical.
  ///
  /// In en, this message translates to:
  /// **'The compared contents are identical.'**
  String get gitUiTheComparedContentsAreIdentical;

  /// Shared Git interface: Unstage
  ///
  /// In en, this message translates to:
  /// **'Unstage'**
  String get gitUiUnstage;

  /// Shared Git interface: Stage
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get gitUiStage;

  /// Shared Git interface: {arg0} changed line
  ///
  /// In en, this message translates to:
  /// **'{arg0} changed line'**
  String gitUiArg0ChangedLine(String arg0);

  /// Shared Git interface: Context
  ///
  /// In en, this message translates to:
  /// **'Context'**
  String get gitUiContext;

  /// Shared Git interface: Expand unchanged context
  ///
  /// In en, this message translates to:
  /// **'Expand unchanged context'**
  String get gitUiExpandUnchangedContext;

  /// Shared Git interface: Unstage this hunk
  ///
  /// In en, this message translates to:
  /// **'Unstage this hunk'**
  String get gitUiUnstageThisHunk;

  /// Shared Git interface: Stage this hunk
  ///
  /// In en, this message translates to:
  /// **'Stage this hunk'**
  String get gitUiStageThisHunk;

  /// Shared Git interface: Edit staged content · {arg0}
  ///
  /// In en, this message translates to:
  /// **'Edit staged content · {arg0}'**
  String gitUiEditStagedContentArg0(String arg0);

  /// Shared Git interface: Writing reviewed index result
  ///
  /// In en, this message translates to:
  /// **'Writing reviewed index result'**
  String get gitUiWritingReviewedIndexResult;

  /// Shared Git interface: HEAD
  ///
  /// In en, this message translates to:
  /// **'HEAD'**
  String get gitUiHead;

  /// Shared Git interface: Index
  ///
  /// In en, this message translates to:
  /// **'Index'**
  String get gitUiIndex;

  /// Shared Git interface: Working Tree
  ///
  /// In en, this message translates to:
  /// **'Working Tree'**
  String get gitUiWorkingTree;

  /// Shared Git interface: HEAD · {arg0}
  ///
  /// In en, this message translates to:
  /// **'HEAD · {arg0}'**
  String gitUiHeadArg0(String arg0);

  /// Shared Git interface: Index · editable UTF-8 blob
  ///
  /// In en, this message translates to:
  /// **'Index · editable UTF-8 blob'**
  String get gitUiIndexEditableUTF8Blob;

  /// Shared Git interface: Undo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get gitUiUndo;

  /// Shared Git interface: Redo
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get gitUiRedo;

  /// Shared Git interface: Reload index review?
  ///
  /// In en, this message translates to:
  /// **'Reload index review?'**
  String get gitUiReloadIndexReview;

  /// Shared Git interface: Reload the current HEAD, index and working versions. This replaces the unsaved index editor draft.
  ///
  /// In en, this message translates to:
  /// **'Reload the current HEAD, index and working versions. This replaces the unsaved index editor draft.'**
  String get gitUiReloadTheCurrentHEADIndexAndWorkingVersionsThisReplaces;

  /// Shared Git interface: Replace draft and reload
  ///
  /// In en, this message translates to:
  /// **'Replace draft and reload'**
  String get gitUiReplaceDraftAndReload;

  /// Shared Git interface: Reload versions…
  ///
  /// In en, this message translates to:
  /// **'Reload versions…'**
  String get gitUiReloadVersions;

  /// Shared Git interface: Write edited result to this index entry
  ///
  /// In en, this message translates to:
  /// **'Write edited result to this index entry'**
  String get gitUiWriteEditedResultToThisIndexEntry;

  /// Shared Git interface: Working files remain on disk. Review the edited index before applying.
  ///
  /// In en, this message translates to:
  /// **'Working files remain on disk. Review the edited index before applying.'**
  String get gitUiWorkingFilesRemainOnDiskReviewTheEditedIndexBefore;

  /// Shared Git interface: Review index text format changes
  ///
  /// In en, this message translates to:
  /// **'Review index text format changes'**
  String get gitUiReviewIndexTextFormatChanges;

  /// Shared Git interface: Update only the reviewed index entry for {arg0}.
  ///
  /// In en, this message translates to:
  /// **'Update only the reviewed index entry for {arg0}.\n\n{arg1}'**
  String gitUiUpdateOnlyTheReviewedIndexEntryForArg0Arg1(
    String arg0,
    String arg1,
  );

  /// Shared Git interface: Write reviewed index result
  ///
  /// In en, this message translates to:
  /// **'Write reviewed index result'**
  String get gitUiWriteReviewedIndexResult;

  /// Shared Git interface: The edited result changed during format review. Review it again.
  ///
  /// In en, this message translates to:
  /// **'The edited result changed during format review. Review it again.'**
  String get gitUiTheEditedResultChangedDuringFormatReviewReviewItAgain;

  /// Shared Git interface: Synchronize scrolling
  ///
  /// In en, this message translates to:
  /// **'Synchronize scrolling'**
  String get gitUiSynchronizeScrolling;

  /// Shared Git interface: Read-only revision content
  ///
  /// In en, this message translates to:
  /// **'Read-only revision content'**
  String get gitUiReadOnlyRevisionContent;

  /// Shared Git interface: Editable index content
  ///
  /// In en, this message translates to:
  /// **'Editable index content'**
  String get gitUiEditableIndexContent;

  /// Shared Git interface: The requested revision is outside the current filters. Reset filters to reveal it.
  ///
  /// In en, this message translates to:
  /// **'The requested revision is outside the current filters. Reset filters to reveal it.'**
  String get gitUiTheRequestedRevisionIsOutsideTheCurrentFiltersResetFilters;

  /// Shared Git interface: Filter Log
  ///
  /// In en, this message translates to:
  /// **'Filter Log'**
  String get gitUiFilterLog;

  /// Shared Git interface: Filters…
  ///
  /// In en, this message translates to:
  /// **'Filters…'**
  String get gitUiFilters;

  /// Shared Git interface: Filters ({count})…
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})…'**
  String gitUiFiltersCount(String count);

  /// Shared Git interface: Message…
  ///
  /// In en, this message translates to:
  /// **'Message…'**
  String get gitUiMessage;

  /// Shared Git interface: Author…
  ///
  /// In en, this message translates to:
  /// **'Author…'**
  String get gitUiAuthor;

  /// Shared Git interface: Path…
  ///
  /// In en, this message translates to:
  /// **'Path…'**
  String get gitUiPath;

  /// Shared Git interface: Date…
  ///
  /// In en, this message translates to:
  /// **'Date…'**
  String get gitUiDate;

  /// Shared Git interface: Message filter
  ///
  /// In en, this message translates to:
  /// **'Message filter'**
  String get gitUiMessageFilter;

  /// Shared Git interface: Author filter
  ///
  /// In en, this message translates to:
  /// **'Author filter'**
  String get gitUiAuthorFilter;

  /// Shared Git interface: Path filter
  ///
  /// In en, this message translates to:
  /// **'Path filter'**
  String get gitUiPathFilter;

  /// Shared Git interface: Message
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get gitUiMessage2;

  /// Shared Git interface: Author
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get gitUiAuthor2;

  /// Shared Git interface: Path
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get gitUiPath2;

  /// Shared Git interface: Date filter…
  ///
  /// In en, this message translates to:
  /// **'Date filter…'**
  String get gitUiDateFilter;

  /// Shared Git interface: Reset filters
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get gitUiResetFilters;

  /// Shared Git interface: Refresh Log
  ///
  /// In en, this message translates to:
  /// **'Refresh Log'**
  String get gitUiRefreshLog;

  /// Shared Git interface: Go to commit/reference…
  ///
  /// In en, this message translates to:
  /// **'Go to commit/reference…'**
  String get gitUiGoToCommitReference;

  /// Shared Git interface: Back to HEAD
  ///
  /// In en, this message translates to:
  /// **'Back to HEAD'**
  String get gitUiBackToHEAD;

  /// Shared Git interface: Ordered cherry-pick
  ///
  /// In en, this message translates to:
  /// **'Ordered cherry-pick'**
  String get gitUiOrderedCherryPick;

  /// Shared Git interface: Review cherry-pick ({arg0})…
  ///
  /// In en, this message translates to:
  /// **'Review cherry-pick ({arg0})…'**
  String gitUiReviewCherryPickArg0(String arg0);

  /// Shared Git interface: Compare two selected revisions…
  ///
  /// In en, this message translates to:
  /// **'Compare two selected revisions…'**
  String get gitUiCompareTwoSelectedRevisions;

  /// Shared Git interface: Toggle branches pane
  ///
  /// In en, this message translates to:
  /// **'Toggle branches pane'**
  String get gitUiToggleBranchesPane;

  /// Shared Git interface: Filter branches and tags
  ///
  /// In en, this message translates to:
  /// **'Filter branches and tags'**
  String get gitUiFilterBranchesAndTags;

  /// Shared Git interface: Commit {arg0}
  ///
  /// In en, this message translates to:
  /// **'Commit {arg0}'**
  String gitUiCommitArg0(String arg0);

  /// Shared Git interface: Commit details
  ///
  /// In en, this message translates to:
  /// **'Commit details'**
  String get gitUiCommitDetails;

  /// Shared Git interface: Reference: {arg0}
  ///
  /// In en, this message translates to:
  /// **'Reference: {arg0}'**
  String gitUiReferenceArg0(String arg0);

  /// Shared Git interface: Select this commit
  ///
  /// In en, this message translates to:
  /// **'Select this commit'**
  String get gitUiSelectThisCommit;

  /// Shared Git interface: Branch or tag
  ///
  /// In en, this message translates to:
  /// **'Branch or tag'**
  String get gitUiBranchOrTag;

  /// Shared Git interface: All references
  ///
  /// In en, this message translates to:
  /// **'All references'**
  String get gitUiAllReferences;

  /// Shared Git interface: Local
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get gitUiLocal;

  /// Shared Git interface: Remote
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get gitUiRemote;

  /// Shared Git interface: Tags
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get gitUiTags;

  /// Shared Git interface: No commits match the current filters.
  ///
  /// In en, this message translates to:
  /// **'No commits match the current filters.'**
  String get gitUiNoCommitsMatchTheCurrentFilters;

  /// Shared Git interface: Object ID
  ///
  /// In en, this message translates to:
  /// **'Object ID'**
  String get gitUiObjectID;

  /// Shared Git interface: Subject / references
  ///
  /// In en, this message translates to:
  /// **'Subject / references'**
  String get gitUiSubjectReferences;

  /// Shared Git interface: Date
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get gitUiDate2;

  /// Shared Git interface: Git commits
  ///
  /// In en, this message translates to:
  /// **'Git commits'**
  String get gitUiGitCommits;

  /// Shared Git interface: Parents
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get gitUiParents;

  /// Shared Git interface: {arg0} parents
  ///
  /// In en, this message translates to:
  /// **'{arg0} parents'**
  String gitUiArg0Parents(String arg0);

  /// Shared Git interface: Load more commits
  ///
  /// In en, this message translates to:
  /// **'Load more commits'**
  String get gitUiLoadMoreCommits;

  /// Shared Git interface: Loading changed files
  ///
  /// In en, this message translates to:
  /// **'Loading changed files'**
  String get gitUiLoadingChangedFiles;

  /// Shared Git interface: No changed files
  ///
  /// In en, this message translates to:
  /// **'No changed files'**
  String get gitUiNoChangedFiles;

  /// Shared Git interface: Select a commit
  ///
  /// In en, this message translates to:
  /// **'Select a commit'**
  String get gitUiSelectACommit;

  /// Shared Git interface: Compare parent {arg0}: {arg1}
  ///
  /// In en, this message translates to:
  /// **'Compare parent {arg0}: {arg1}'**
  String gitUiCompareParentArg0Arg1(String arg0, String arg1);

  /// Shared Git interface: Changed files
  ///
  /// In en, this message translates to:
  /// **'Changed files'**
  String get gitUiChangedFiles;

  /// Shared Git interface: Author: {arg0} <{arg1}>
  ///
  /// In en, this message translates to:
  /// **'Author: {arg0} <{arg1}>\n{arg2}'**
  String gitUiAuthorArg0Arg1Arg2(String arg0, String arg1, String arg2);

  /// Shared Git interface: Committer: {arg0} <{arg1}>
  ///
  /// In en, this message translates to:
  /// **'Committer: {arg0} <{arg1}>\n{arg2}'**
  String gitUiCommitterArg0Arg1Arg2(String arg0, String arg1, String arg2);

  /// Shared Git interface: Shallow/partial boundary: a parent object is unavailable.
  ///
  /// In en, this message translates to:
  /// **'Shallow/partial boundary: a parent object is unavailable.'**
  String get gitUiShallowPartialBoundaryAParentObjectIsUnavailable;

  /// Shared Git interface: Parent is outside this page or a shallow boundary.
  ///
  /// In en, this message translates to:
  /// **'Parent is outside this page or a shallow boundary.'**
  String get gitUiParentIsOutsideThisPageOrAShallowBoundary;

  /// Shared Git interface: Parent {arg0}
  ///
  /// In en, this message translates to:
  /// **'Parent {arg0}'**
  String gitUiParentArg0(String arg0);

  /// Shared Git interface: Commit actions…
  ///
  /// In en, this message translates to:
  /// **'Commit actions…'**
  String get gitUiCommitActions;

  /// Shared Git interface: empty tree
  ///
  /// In en, this message translates to:
  /// **'empty tree'**
  String get gitUiEmptyTree;

  /// Shared Git interface: Create branch
  ///
  /// In en, this message translates to:
  /// **'Create branch'**
  String get gitUiCreateBranch2;

  /// Shared Git interface: Create tag
  ///
  /// In en, this message translates to:
  /// **'Create tag'**
  String get gitUiCreateTag;

  /// Shared Git interface: Compare revisions
  ///
  /// In en, this message translates to:
  /// **'Compare revisions'**
  String get gitUiCompareRevisions;

  /// Shared Git interface: Open snapshot
  ///
  /// In en, this message translates to:
  /// **'Open snapshot'**
  String get gitUiOpenSnapshot;

  /// Shared Git interface: Revert commit
  ///
  /// In en, this message translates to:
  /// **'Revert commit'**
  String get gitUiRevertCommit;

  /// Shared Git interface: Interactive rebase after this boundary
  ///
  /// In en, this message translates to:
  /// **'Interactive rebase after this boundary'**
  String get gitUiInteractiveRebaseAfterThisBoundary;

  /// Shared Git interface: Reset current branch
  ///
  /// In en, this message translates to:
  /// **'Reset current branch'**
  String get gitUiResetCurrentBranch;

  /// Shared Git interface: Go to commit/reference
  ///
  /// In en, this message translates to:
  /// **'Go to commit/reference'**
  String get gitUiGoToCommitReference2;

  /// Shared Git interface: Enter a commit ID or reference to reveal in Log.
  ///
  /// In en, this message translates to:
  /// **'Enter a commit ID or reference to reveal in Log.'**
  String get gitUiEnterACommitIDOrReferenceToRevealInLog;

  /// Shared Git interface: The requested revision is unavailable.
  ///
  /// In en, this message translates to:
  /// **'The requested revision is unavailable.'**
  String get gitUiTheRequestedRevisionIsUnavailable;

  /// Shared Git interface: Repository metadata is read-only. Branch inspection and comparison remain available.
  ///
  /// In en, this message translates to:
  /// **'Repository metadata is read-only. Branch inspection and comparison remain available.'**
  String
  get gitUiRepositoryMetadataIsReadOnlyBranchInspectionAndComparisonRemain;

  /// Shared Git interface: Working files are unavailable or read-only. Branch switching and merging are unavailable.
  ///
  /// In en, this message translates to:
  /// **'Working files are unavailable or read-only. Branch switching and merging are unavailable.'**
  String get gitUiWorkingFilesAreUnavailableOrReadOnlyBranchSwitchingAnd;

  /// Shared Git interface: Search branches and tags
  ///
  /// In en, this message translates to:
  /// **'Search branches and tags'**
  String get gitUiSearchBranchesAndTags;

  /// Shared Git interface: New branch…
  ///
  /// In en, this message translates to:
  /// **'New branch…'**
  String get gitUiNewBranch;

  /// Shared Git interface: Local branches
  ///
  /// In en, this message translates to:
  /// **'Local branches'**
  String get gitUiLocalBranches;

  /// Shared Git interface: Remote branches
  ///
  /// In en, this message translates to:
  /// **'Remote branches'**
  String get gitUiRemoteBranches;

  /// Shared Git interface: Tracks {arg0}
  ///
  /// In en, this message translates to:
  /// **'Tracks {arg0}'**
  String gitUiTracksArg0(String arg0);

  /// Shared Git interface: Checked out at {arg0}
  ///
  /// In en, this message translates to:
  /// **'Checked out at {arg0}'**
  String gitUiCheckedOutAtArg0(String arg0);

  /// Shared Git interface: Refreshing branch metadata
  ///
  /// In en, this message translates to:
  /// **'Refreshing branch metadata'**
  String get gitUiRefreshingBranchMetadata;

  /// Shared Git interface: Switch to {arg0}
  ///
  /// In en, this message translates to:
  /// **'Switch to {arg0}'**
  String gitUiSwitchToArg0(String arg0);

  /// Shared Git interface: Open occupied worktree
  ///
  /// In en, this message translates to:
  /// **'Open occupied worktree'**
  String get gitUiOpenOccupiedWorktree;

  /// Shared Git interface: Create local tracking branch…
  ///
  /// In en, this message translates to:
  /// **'Create local tracking branch…'**
  String get gitUiCreateLocalTrackingBranch;

  /// Shared Git interface: Compare to current HEAD
  ///
  /// In en, this message translates to:
  /// **'Compare to current HEAD'**
  String get gitUiCompareToCurrentHEAD;

  /// Shared Git interface: Merge into current branch…
  ///
  /// In en, this message translates to:
  /// **'Merge into current branch…'**
  String get gitUiMergeIntoCurrentBranch;

  /// Shared Git interface: Rename…
  ///
  /// In en, this message translates to:
  /// **'Rename…'**
  String get gitUiRename;

  /// Shared Git interface: Change upstream…
  ///
  /// In en, this message translates to:
  /// **'Change upstream…'**
  String get gitUiChangeUpstream;

  /// Shared Git interface: Delete…
  ///
  /// In en, this message translates to:
  /// **'Delete…'**
  String get gitUiDelete;

  /// Shared Git interface: Delete from remote…
  ///
  /// In en, this message translates to:
  /// **'Delete from remote…'**
  String get gitUiDeleteFromRemote;

  /// Shared Git interface: Actions for {arg0}
  ///
  /// In en, this message translates to:
  /// **'Actions for {arg0}'**
  String gitUiActionsForArg0(String arg0);

  /// Shared Git interface: Local branch name
  ///
  /// In en, this message translates to:
  /// **'Local branch name'**
  String get gitUiLocalBranchName;

  /// Shared Git interface: Create at {arg0}. The new branch will be checked out.
  ///
  /// In en, this message translates to:
  /// **'Create at {arg0}. The new branch will be checked out.'**
  String gitUiCreateAtArg0TheNewBranchWillBeCheckedOut(String arg0);

  /// Shared Git interface: The local branch will track {arg0} and be checked out.
  ///
  /// In en, this message translates to:
  /// **'The local branch will track {arg0} and be checked out.'**
  String gitUiTheLocalBranchWillTrackArg0AndBeCheckedOut(String arg0);

  /// Shared Git interface: Choose remote for deletion
  ///
  /// In en, this message translates to:
  /// **'Choose remote for deletion'**
  String get gitUiChooseRemoteForDeletion;

  /// Shared Git interface: Delete remote reference
  ///
  /// In en, this message translates to:
  /// **'Delete remote reference'**
  String get gitUiDeleteRemoteReference;

  /// Shared Git interface: Merge {arg0} into {arg1}
  ///
  /// In en, this message translates to:
  /// **'Merge {arg0} into {arg1}'**
  String gitUiMergeArg0IntoArg1(String arg0, String arg1);

  /// Shared Git interface: Rename {arg0}
  ///
  /// In en, this message translates to:
  /// **'Rename {arg0}'**
  String gitUiRenameArg0(String arg0);

  /// Shared Git interface: Upstream for {arg0}
  ///
  /// In en, this message translates to:
  /// **'Upstream for {arg0}'**
  String gitUiUpstreamForArg0(String arg0);

  /// Shared Git interface: No upstream
  ///
  /// In en, this message translates to:
  /// **'No upstream'**
  String get gitUiNoUpstream;

  /// Shared Git interface: Delete {arg0}?
  ///
  /// In en, this message translates to:
  /// **'Delete {arg0}?'**
  String gitUiDeleteArg0(String arg0);

  /// Shared Git interface: {arg0}
  ///
  /// In en, this message translates to:
  /// **'{arg0}\nTarget {arg1}\nLocal deletion only. An unmerged branch is refused.'**
  String gitUiArg0TargetArg1LocalDeletionOnlyAnUnmergedBranchIs(
    String arg0,
    String arg1,
  );

  /// Shared Git interface: Delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get gitUiDelete2;

  /// Shared Git interface: Delete unmerged branch {arg0}?
  ///
  /// In en, this message translates to:
  /// **'Delete unmerged branch {arg0}?'**
  String gitUiDeleteUnmergedBranchArg0(String arg0);

  /// Shared Git interface: {arg0}
  ///
  /// In en, this message translates to:
  /// **'{arg0}\nGit reports this branch is not fully merged. Explicitly delete the local reference after reviewing its commits; remote copies are unchanged.'**
  String gitUiArg0GitReportsThisBranchIsNotFullyMergedExplicitly(String arg0);

  /// Shared Git interface: Delete unmerged local branch
  ///
  /// In en, this message translates to:
  /// **'Delete unmerged local branch'**
  String get gitUiDeleteUnmergedLocalBranch;

  /// Shared Git interface: Destination: {arg0} · {arg1}
  ///
  /// In en, this message translates to:
  /// **'Destination: {arg0} · {arg1}'**
  String gitUiDestinationArg0Arg1(String arg0, String arg1);

  /// Shared Git interface: Source branch or tag
  ///
  /// In en, this message translates to:
  /// **'Source branch or tag'**
  String get gitUiSourceBranchOrTag;

  /// Shared Git interface: Merge policy
  ///
  /// In en, this message translates to:
  /// **'Merge policy'**
  String get gitUiMergePolicy;

  /// Shared Git interface: Fast-forward when possible
  ///
  /// In en, this message translates to:
  /// **'Fast-forward when possible'**
  String get gitUiFastForwardWhenPossible;

  /// Shared Git interface: Always create a merge commit
  ///
  /// In en, this message translates to:
  /// **'Always create a merge commit'**
  String get gitUiAlwaysCreateAMergeCommit;

  /// Shared Git interface: Fast-forward only
  ///
  /// In en, this message translates to:
  /// **'Fast-forward only'**
  String get gitUiFastForwardOnly;

  /// Shared Git interface: Squash into staged changes
  ///
  /// In en, this message translates to:
  /// **'Squash into staged changes'**
  String get gitUiSquashIntoStagedChanges;

  /// Shared Git interface: Stop before creating the merge commit
  ///
  /// In en, this message translates to:
  /// **'Stop before creating the merge commit'**
  String get gitUiStopBeforeCreatingTheMergeCommit;

  /// Shared Git interface: Fast-forward is disabled so HEAD cannot move before review.
  ///
  /// In en, this message translates to:
  /// **'Fast-forward is disabled so HEAD cannot move before review.'**
  String get gitUiFastForwardIsDisabledSoHEADCannotMoveBeforeReview;

  /// Shared Git interface: Leaves staged changes for a separate commit; this is not a continuing merge.
  ///
  /// In en, this message translates to:
  /// **'Leaves staged changes for a separate commit; this is not a continuing merge.'**
  String get gitUiLeavesStagedChangesForASeparateCommitThisIsNot;

  /// Shared Git interface: Conflicts remain available in the shared resolution workspace.
  ///
  /// In en, this message translates to:
  /// **'Conflicts remain available in the shared resolution workspace.'**
  String get gitUiConflictsRemainAvailableInTheSharedResolutionWorkspace;

  /// Shared Git interface: Add remote…
  ///
  /// In en, this message translates to:
  /// **'Add remote…'**
  String get gitUiAddRemote;

  /// Shared Git interface: Fetch: {arg0}
  ///
  /// In en, this message translates to:
  /// **'Fetch: {arg0}\nPush: {arg1}'**
  String gitUiFetchArg0PushArg1(String arg0, String arg1);

  /// Shared Git interface: Remove remote…
  ///
  /// In en, this message translates to:
  /// **'Remove remote…'**
  String get gitUiRemoveRemote;

  /// Shared Git interface: Change fetch URL…
  ///
  /// In en, this message translates to:
  /// **'Change fetch URL…'**
  String get gitUiChangeFetchURL;

  /// Shared Git interface: Add push destination…
  ///
  /// In en, this message translates to:
  /// **'Add push destination…'**
  String get gitUiAddPushDestination;

  /// Shared Git interface: Remove push destination…
  ///
  /// In en, this message translates to:
  /// **'Remove push destination…'**
  String get gitUiRemovePushDestination;

  /// Shared Git interface: Manage {arg0}
  ///
  /// In en, this message translates to:
  /// **'Manage {arg0}'**
  String gitUiManageArg0(String arg0);

  /// Shared Git interface: Remote name
  ///
  /// In en, this message translates to:
  /// **'Remote name'**
  String get gitUiRemoteName;

  /// Shared Git interface: New remote name
  ///
  /// In en, this message translates to:
  /// **'New remote name'**
  String get gitUiNewRemoteName;

  /// Shared Git interface: Repository URL or local source
  ///
  /// In en, this message translates to:
  /// **'Repository URL or local source'**
  String get gitUiRepositoryURLOrLocalSource;

  /// Shared Git interface: Enter the exact reviewed destination to remove.
  ///
  /// In en, this message translates to:
  /// **'Enter the exact reviewed destination to remove.'**
  String get gitUiEnterTheExactReviewedDestinationToRemove;

  /// Shared Git interface: Credentials are supplied by configured helpers or a private prompt.
  ///
  /// In en, this message translates to:
  /// **'Credentials are supplied by configured helpers or a private prompt.'**
  String get gitUiCredentialsAreSuppliedByConfiguredHelpersOrAPrivatePrompt;

  /// Shared Git interface: Remove remote {arg0}?
  ///
  /// In en, this message translates to:
  /// **'Remove remote {arg0}?'**
  String gitUiRemoveRemoteArg0(String arg0);

  /// Shared Git interface: Removes local remote configuration and tracking references. It does not delete the server repository.
  ///
  /// In en, this message translates to:
  /// **'Removes local remote configuration and tracking references. It does not delete the server repository.'**
  String get gitUiRemovesLocalRemoteConfigurationAndTrackingReferencesItDoesNot;

  /// Shared Git interface: Remove remote
  ///
  /// In en, this message translates to:
  /// **'Remove remote'**
  String get gitUiRemoveRemote2;

  /// Shared Git interface: Commit scope: entire repository
  ///
  /// In en, this message translates to:
  /// **'Commit scope: entire repository'**
  String get gitUiCommitScopeEntireRepository;

  /// Shared Git interface: Cached tracking
  ///
  /// In en, this message translates to:
  /// **'Cached tracking'**
  String get gitUiCachedTracking;

  /// Shared Git interface: Amend last commit
  ///
  /// In en, this message translates to:
  /// **'Amend last commit'**
  String get gitUiAmendLastCommit;

  /// Shared Git interface: Configured hooks and signing are respected.
  ///
  /// In en, this message translates to:
  /// **'Configured hooks and signing are respected.'**
  String get gitUiConfiguredHooksAndSigningAreRespected;

  /// Shared Git interface: Rewrites the selected HEAD commit. Remote tracking cannot prove it is unpublished.
  ///
  /// In en, this message translates to:
  /// **'Rewrites the selected HEAD commit. Remote tracking cannot prove it is unpublished.'**
  String get gitUiRewritesTheSelectedHEADCommitRemoteTrackingCannotProveIt;

  /// Shared Git interface: Repository
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get gitUiRepository;

  /// Shared Git interface: Detached {arg0}
  ///
  /// In en, this message translates to:
  /// **'Detached {arg0}'**
  String gitUiDetachedArg0(String arg0);

  /// Shared Git interface: Log
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get gitUiLog;

  /// Shared Git interface: Repository actions
  ///
  /// In en, this message translates to:
  /// **'Repository actions'**
  String get gitUiRepositoryActions;

  /// Shared Git interface: Cached tracking · {upstream} · {ahead} ahead · {behind} behind
  ///
  /// In en, this message translates to:
  /// **'Cached tracking · {upstream} · {ahead} ahead · {behind} behind'**
  String gitUiCachedTrackingUpstreamAheadAheadBehindBehind(
    String upstream,
    String ahead,
    String behind,
  );

  /// Shared Git interface: Bare repository · no working tree. Open Log to inspect its history.
  ///
  /// In en, this message translates to:
  /// **'Bare repository · no working tree. Open Log to inspect its history.'**
  String get gitUiBareRepositoryNoWorkingTreeOpenLogToInspectIts;

  /// Shared Git interface: Read-only repository · staging and commits are unavailable.
  ///
  /// In en, this message translates to:
  /// **'Read-only repository · staging and commits are unavailable.'**
  String get gitUiReadOnlyRepositoryStagingAndCommitsAreUnavailable;

  /// Shared Git interface: Repository status unavailable
  ///
  /// In en, this message translates to:
  /// **'Repository status unavailable'**
  String get gitUiRepositoryStatusUnavailable;

  /// Shared Git interface: Amend {revision}
  ///
  /// In en, this message translates to:
  /// **'Amend {revision}'**
  String gitUiAmendRevision(String revision);

  /// Shared Git interface: Add sign-off trailer
  ///
  /// In en, this message translates to:
  /// **'Add sign-off trailer'**
  String get gitUiAddSignOffTrailer;

  /// Shared Git interface: Use configured signing policy
  ///
  /// In en, this message translates to:
  /// **'Use configured signing policy'**
  String get gitUiUseConfiguredSigningPolicy;

  /// Shared Git interface: Cryptographically sign this commit
  ///
  /// In en, this message translates to:
  /// **'Cryptographically sign this commit'**
  String get gitUiCryptographicallySignThisCommit;

  /// Shared Git interface: Do not sign this commit
  ///
  /// In en, this message translates to:
  /// **'Do not sign this commit'**
  String get gitUiDoNotSignThisCommit;

  /// Shared Git interface: Recent commit messages…
  ///
  /// In en, this message translates to:
  /// **'Recent commit messages…'**
  String get gitUiRecentCommitMessages;

  /// Shared Git interface: Use configured commit template…
  ///
  /// In en, this message translates to:
  /// **'Use configured commit template…'**
  String get gitUiUseConfiguredCommitTemplate;

  /// Shared Git interface: Author identity and configured hooks…
  ///
  /// In en, this message translates to:
  /// **'Author identity and configured hooks…'**
  String get gitUiAuthorIdentityAndConfiguredHooks;

  /// Shared Git interface: Draft message…
  ///
  /// In en, this message translates to:
  /// **'Draft message…'**
  String get gitUiDraftMessage;

  /// Shared Git interface: Commit options
  ///
  /// In en, this message translates to:
  /// **'Commit options'**
  String get gitUiCommitOptions;

  /// Shared Git interface: Draft retained in memory; saving it failed. {arg0}
  ///
  /// In en, this message translates to:
  /// **'Draft retained in memory; saving it failed. {arg0}'**
  String gitUiDraftRetainedInMemorySavingItFailedArg0(String arg0);

  /// Shared Git interface: Commit message
  ///
  /// In en, this message translates to:
  /// **'Commit message'**
  String get gitUiCommitMessage;

  /// Shared Git interface: Git operation in progress
  ///
  /// In en, this message translates to:
  /// **'Git operation in progress'**
  String get gitUiGitOperationInProgress;

  /// Shared Git interface: Cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get gitUiCancel;

  /// Shared Git interface: Amend staged
  ///
  /// In en, this message translates to:
  /// **'Amend staged'**
  String get gitUiAmendStaged;

  /// Shared Git interface: Commit staged ({count})
  ///
  /// In en, this message translates to:
  /// **'Commit staged ({count})'**
  String gitUiCommitStagedCount(String count);

  /// Shared Git interface: Commit and Push
  ///
  /// In en, this message translates to:
  /// **'Commit and Push'**
  String get gitUiCommitAndPush;

  /// Shared Git interface: No readable commit template is configured.
  ///
  /// In en, this message translates to:
  /// **'No readable commit template is configured.'**
  String get gitUiNoReadableCommitTemplateIsConfigured;

  /// Shared Git interface: Commit identity and hooks
  ///
  /// In en, this message translates to:
  /// **'Commit identity and hooks'**
  String get gitUiCommitIdentityAndHooks;

  /// Shared Git interface: Recent messages
  ///
  /// In en, this message translates to:
  /// **'Recent messages'**
  String get gitUiRecentMessages;

  /// Shared Git interface: Replace message draft?
  ///
  /// In en, this message translates to:
  /// **'Replace message draft?'**
  String get gitUiReplaceMessageDraft;

  /// Shared Git interface: Replace the existing commit message with the selected message?
  ///
  /// In en, this message translates to:
  /// **'Replace the existing commit message with the selected message?'**
  String get gitUiReplaceTheExistingCommitMessageWithTheSelectedMessage;

  /// Shared Git interface: Replace draft
  ///
  /// In en, this message translates to:
  /// **'Replace draft'**
  String get gitUiReplaceDraft;

  /// Shared Git interface: Local commit {arg0} exists.
  ///
  /// In en, this message translates to:
  /// **'Local commit {arg0} exists.'**
  String gitUiLocalCommitArg0Exists(String arg0);

  /// Shared Git interface: Local commit {arg0} exists. Review Log before attempting another commit. The message draft has been retained.
  ///
  /// In en, this message translates to:
  /// **'Local commit {arg0} exists. Review Log before attempting another commit. The message draft has been retained.'**
  String gitUiLocalCommitArg0ExistsReviewLogBeforeAttemptingAnotherCommit(
    String arg0,
  );

  /// Shared Git interface: Commit author name
  ///
  /// In en, this message translates to:
  /// **'Commit author name'**
  String get gitUiCommitAuthorName;

  /// Shared Git interface: Commit author email
  ///
  /// In en, this message translates to:
  /// **'Commit author email'**
  String get gitUiCommitAuthorEmail;

  /// Shared Git interface: configured default
  ///
  /// In en, this message translates to:
  /// **'configured default'**
  String get gitUiConfiguredDefault;

  /// Shared Git interface: OpenPGP
  ///
  /// In en, this message translates to:
  /// **'OpenPGP'**
  String get gitUiOpenpgp;

  /// Shared Git interface: Signing: {arg0} · {arg1}
  ///
  /// In en, this message translates to:
  /// **'Signing: {arg0} · {arg1}'**
  String gitUiSigningArg0Arg1(String arg0, String arg1);

  /// Shared Git interface: Configured hooks: {arg0}
  ///
  /// In en, this message translates to:
  /// **'Configured hooks: {arg0}'**
  String gitUiConfiguredHooksArg0(String arg0);

  /// Shared Git interface: A sign-off trailer is a statement in the message. It is separate from a cryptographic signature. Saving identity changes repository-local configuration only; your draft is retained.
  ///
  /// In en, this message translates to:
  /// **'A sign-off trailer is a statement in the message. It is separate from a cryptographic signature. Saving identity changes repository-local configuration only; your draft is retained.'**
  String get gitUiASignOffTrailerIsAStatementInTheMessage;

  /// Shared Git interface: Save repository identity
  ///
  /// In en, this message translates to:
  /// **'Save repository identity'**
  String get gitUiSaveRepositoryIdentity;

  /// Shared Git interface: Staged
  ///
  /// In en, this message translates to:
  /// **'Staged'**
  String get gitUiStaged;

  /// Shared Git interface: Untracked
  ///
  /// In en, this message translates to:
  /// **'Untracked'**
  String get gitUiUntracked;

  /// Shared Git interface: Unstaged
  ///
  /// In en, this message translates to:
  /// **'Unstaged'**
  String get gitUiUnstaged;

  /// Shared Git interface: Conflicts
  ///
  /// In en, this message translates to:
  /// **'Conflicts'**
  String get gitUiConflicts;

  /// Shared Git interface: No changes
  ///
  /// In en, this message translates to:
  /// **'No changes'**
  String get gitUiNoChanges;

  /// Shared Git interface: Repository change tree
  ///
  /// In en, this message translates to:
  /// **'Repository change tree'**
  String get gitUiRepositoryChangeTree;

  /// Shared Git interface: Changes
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get gitUiChanges;

  /// Shared Git interface: {group} ({count})
  ///
  /// In en, this message translates to:
  /// **'{group} ({count})'**
  String gitUiGroupCount(String group, String count);

  /// Shared Git interface: Expand
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get gitUiExpand;

  /// Shared Git interface: Collapse
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get gitUiCollapse;

  /// Shared Git interface: Unstage file
  ///
  /// In en, this message translates to:
  /// **'Unstage file'**
  String get gitUiUnstageFile;

  /// Shared Git interface: Stage file
  ///
  /// In en, this message translates to:
  /// **'Stage file'**
  String get gitUiStageFile;

  /// Shared Git interface: Expand group
  ///
  /// In en, this message translates to:
  /// **'Expand group'**
  String get gitUiExpandGroup;

  /// Shared Git interface: Collapse group
  ///
  /// In en, this message translates to:
  /// **'Collapse group'**
  String get gitUiCollapseGroup;

  /// Shared Git interface: Review difference
  ///
  /// In en, this message translates to:
  /// **'Review difference'**
  String get gitUiReviewDifference;

  /// Shared Git interface: Unstage selected files
  ///
  /// In en, this message translates to:
  /// **'Unstage selected files'**
  String get gitUiUnstageSelectedFiles;

  /// Shared Git interface: Stage selected files
  ///
  /// In en, this message translates to:
  /// **'Stage selected files'**
  String get gitUiStageSelectedFiles;

  /// Shared Git interface: File history and blame…
  ///
  /// In en, this message translates to:
  /// **'File history and blame…'**
  String get gitUiFileHistoryAndBlame;

  /// Shared Git interface: Delete untracked file…
  ///
  /// In en, this message translates to:
  /// **'Delete untracked file…'**
  String get gitUiDeleteUntrackedFile;

  /// Shared Git interface: Discard unstaged change…
  ///
  /// In en, this message translates to:
  /// **'Discard unstaged change…'**
  String get gitUiDiscardUnstagedChange;

  /// Shared Git interface: File history
  ///
  /// In en, this message translates to:
  /// **'File history'**
  String get gitUiFileHistory;

  /// Shared Git interface: Discard unstaged {arg0}?
  ///
  /// In en, this message translates to:
  /// **'Discard unstaged {arg0}?'**
  String gitUiDiscardUnstagedArg0(String arg0);

  /// Shared Git interface: {arg0} bytes · {arg1}
  ///
  /// In en, this message translates to:
  /// **'{arg0} bytes · {arg1}\nReplaces working content with the index, or deletes this untracked file. Staged content is retained. Unsaved host documents must be reviewed first.'**
  String gitUiArg0BytesArg1ReplacesWorkingContentWithTheIndexOr(
    String arg0,
    String arg1,
  );

  /// Shared Git interface: Delete untracked file
  ///
  /// In en, this message translates to:
  /// **'Delete untracked file'**
  String get gitUiDeleteUntrackedFile2;

  /// Shared Git interface: Discard working change
  ///
  /// In en, this message translates to:
  /// **'Discard working change'**
  String get gitUiDiscardWorkingChange;

  /// Shared Git interface: Delete REMOTE reference {arg0}
  ///
  /// In en, this message translates to:
  /// **'Delete REMOTE reference {arg0}'**
  String gitUiDeleteREMOTEReferenceArg0(String arg0);

  /// Shared Git interface: This removes the reference on every actual push destination listed below. Local branches/tags are retained. The expected tips are fixed by this review.
  ///
  /// In en, this message translates to:
  /// **'This removes the reference on every actual push destination listed below. Local branches/tags are retained. The expected tips are fixed by this review.'**
  String get gitUiThisRemovesTheReferenceOnEveryActualPushDestinationListed;

  /// Shared Git interface: reference does not exist
  ///
  /// In en, this message translates to:
  /// **'reference does not exist'**
  String get gitUiReferenceDoesNotExist;

  /// Shared Git interface: {arg0}
  ///
  /// In en, this message translates to:
  /// **'{arg0}\nExpected tip: {arg1}'**
  String gitUiArg0ExpectedTipArg1(String arg0, String arg1);

  /// Shared Git interface: Remote deletion completed.
  ///
  /// In en, this message translates to:
  /// **'Remote deletion completed.'**
  String get gitUiRemoteDeletionCompleted;

  /// Shared Git interface: Delete {arg0} from the remote?
  ///
  /// In en, this message translates to:
  /// **'Delete {arg0} from the remote?'**
  String gitUiDeleteArg0FromTheRemote(String arg0);

  /// Shared Git interface: The exact destination tips shown above will be removed. Any changed remote tip stops the operation for another review.
  ///
  /// In en, this message translates to:
  /// **'The exact destination tips shown above will be removed. Any changed remote tip stops the operation for another review.'**
  String get gitUiTheExactDestinationTipsShownAboveWillBeRemovedAny;

  /// Shared Git interface: Review and delete from remote…
  ///
  /// In en, this message translates to:
  /// **'Review and delete from remote…'**
  String get gitUiReviewAndDeleteFromRemote;

  /// Shared Git interface: Destination reference
  ///
  /// In en, this message translates to:
  /// **'Destination reference'**
  String get gitUiDestinationReference;

  /// Shared Git interface: Review destinations
  ///
  /// In en, this message translates to:
  /// **'Review destinations'**
  String get gitUiReviewDestinations;

  /// Shared Git interface: new remote branch
  ///
  /// In en, this message translates to:
  /// **'new remote branch'**
  String get gitUiNewRemoteBranch;

  /// Shared Git interface: {arg0}
  ///
  /// In en, this message translates to:
  /// **'{arg0}\n{arg1} · expected {arg2}'**
  String gitUiArg0Arg1ExpectedArg2(String arg0, String arg1, String arg2);

  /// Shared Git interface: A destination has commits that are unavailable locally. Fetch that reviewed destination before reviewing outgoing history.
  ///
  /// In en, this message translates to:
  /// **'A destination has commits that are unavailable locally. Fetch that reviewed destination before reviewing outgoing history.'**
  String get gitUiADestinationHasCommitsThatAreUnavailableLocallyFetchThat;

  /// Shared Git interface: Fetch reviewed destination
  ///
  /// In en, this message translates to:
  /// **'Fetch reviewed destination'**
  String get gitUiFetchReviewedDestination;

  /// Shared Git interface: Choose a destination and review the outgoing commits.
  ///
  /// In en, this message translates to:
  /// **'Choose a destination and review the outgoing commits.'**
  String get gitUiChooseADestinationAndReviewTheOutgoingCommits;

  /// Shared Git interface: No outgoing commits
  ///
  /// In en, this message translates to:
  /// **'No outgoing commits'**
  String get gitUiNoOutgoingCommits;

  /// Shared Git interface: Select an outgoing commit
  ///
  /// In en, this message translates to:
  /// **'Select an outgoing commit'**
  String get gitUiSelectAnOutgoingCommit;

  /// Shared Git interface: Load more outgoing commits
  ///
  /// In en, this message translates to:
  /// **'Load more outgoing commits'**
  String get gitUiLoadMoreOutgoingCommits;

  /// Shared Git interface: Set this destination as upstream
  ///
  /// In en, this message translates to:
  /// **'Set this destination as upstream'**
  String get gitUiSetThisDestinationAsUpstream;

  /// Shared Git interface: Choose exact tags to publish
  ///
  /// In en, this message translates to:
  /// **'Choose exact tags to publish'**
  String get gitUiChooseExactTagsToPublish;

  /// Shared Git interface: Tags: none
  ///
  /// In en, this message translates to:
  /// **'Tags: none'**
  String get gitUiTagsNone;

  /// Shared Git interface: Tags: {arg0} selected
  ///
  /// In en, this message translates to:
  /// **'Tags: {arg0} selected'**
  String gitUiTagsArg0Selected(String arg0);

  /// Shared Git interface: Publish exactly: {arg0}
  ///
  /// In en, this message translates to:
  /// **'Publish exactly: {arg0}'**
  String gitUiPublishExactlyArg0(String arg0);

  /// Shared Git interface: Push completed. The local commit remains available in Log.
  ///
  /// In en, this message translates to:
  /// **'Push completed. The local commit remains available in Log.'**
  String get gitUiPushCompletedTheLocalCommitRemainsAvailableInLog;

  /// Shared Git interface: Force requires the exact destination tips shown in this review.
  ///
  /// In en, this message translates to:
  /// **'Force requires the exact destination tips shown in this review.'**
  String get gitUiForceRequiresTheExactDestinationTipsShownInThisReview;

  /// Shared Git interface: Force with reviewed lease…
  ///
  /// In en, this message translates to:
  /// **'Force with reviewed lease…'**
  String get gitUiForceWithReviewedLease;

  /// Shared Git interface: Push
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get gitUiPush;

  /// Shared Git interface: Force push with reviewed leases?
  ///
  /// In en, this message translates to:
  /// **'Force push with reviewed leases?'**
  String get gitUiForcePushWithReviewedLeases;

  /// Shared Git interface: Rewrite {arg0} only if every remote destination still has the exact tip shown above.
  ///
  /// In en, this message translates to:
  /// **'Rewrite {arg0} only if every remote destination still has the exact tip shown above.\n'**
  String gitUiRewriteArg0OnlyIfEveryRemoteDestinationStillHasThe(String arg0);

  /// Shared Git interface: Other people may already use this history. A background fetch will not renew this lease.
  ///
  /// In en, this message translates to:
  /// **'Other people may already use this history. A background fetch will not renew this lease.'**
  String get gitUiOtherPeopleMayAlreadyUseThisHistoryABackgroundFetch;

  /// Shared Git interface: Force with lease
  ///
  /// In en, this message translates to:
  /// **'Force with lease'**
  String get gitUiForceWithLease;

  /// Shared Git interface: The remote outcome is uncertain. Review destinations again before another push.
  ///
  /// In en, this message translates to:
  /// **'The remote outcome is uncertain. Review destinations again before another push.'**
  String
  get gitUiTheRemoteOutcomeIsUncertainReviewDestinationsAgainBeforeAnother;

  /// Shared Git interface: Parent {arg0} · {arg1}
  ///
  /// In en, this message translates to:
  /// **'Parent {arg0} · {arg1}'**
  String gitUiParentArg0Arg1(String arg0, String arg1);

  /// Shared Git interface: Remote to fetch
  ///
  /// In en, this message translates to:
  /// **'Remote to fetch'**
  String get gitUiRemoteToFetch;

  /// Shared Git interface: Prune deleted remote-tracking branches
  ///
  /// In en, this message translates to:
  /// **'Prune deleted remote-tracking branches'**
  String get gitUiPruneDeletedRemoteTrackingBranches;

  /// Shared Git interface: Fetch updates remote-tracking information without replacing working files.
  ///
  /// In en, this message translates to:
  /// **'Fetch updates remote-tracking information without replacing working files.'**
  String
  get gitUiFetchUpdatesRemoteTrackingInformationWithoutReplacingWorkingFiles;

  /// Shared Git interface: Fetch
  ///
  /// In en, this message translates to:
  /// **'Fetch'**
  String get gitUiFetch;

  /// Shared Git interface: Source remote
  ///
  /// In en, this message translates to:
  /// **'Source remote'**
  String get gitUiSourceRemote;

  /// Shared Git interface: Source branch
  ///
  /// In en, this message translates to:
  /// **'Source branch'**
  String get gitUiSourceBranch;

  /// Shared Git interface: Reviewed strategy
  ///
  /// In en, this message translates to:
  /// **'Reviewed strategy'**
  String get gitUiReviewedStrategy;

  /// Shared Git interface: Merge
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get gitUiMerge;

  /// Shared Git interface: Rebase
  ///
  /// In en, this message translates to:
  /// **'Rebase'**
  String get gitUiRebase;

  /// Shared Git interface: Stop if the destination cannot fast-forward; never merge or rebase.
  ///
  /// In en, this message translates to:
  /// **'Stop if the destination cannot fast-forward; never merge or rebase.'**
  String get gitUiStopIfTheDestinationCannotFastForwardNeverMergeOr;

  /// Shared Git interface: Merge with a merge commit, including when fast-forward is possible.
  ///
  /// In en, this message translates to:
  /// **'Merge with a merge commit, including when fast-forward is possible.'**
  String get gitUiMergeWithAMergeCommitIncludingWhenFastForwardIs;

  /// Shared Git interface: Merge; allow fast-forward when possible.
  ///
  /// In en, this message translates to:
  /// **'Merge; allow fast-forward when possible.'**
  String get gitUiMergeAllowFastForwardWhenPossible;

  /// Shared Git interface: Rebase local history while preserving local merge commits.
  ///
  /// In en, this message translates to:
  /// **'Rebase local history while preserving local merge commits.'**
  String get gitUiRebaseLocalHistoryWhilePreservingLocalMergeCommits;

  /// Shared Git interface: Rebase local commits as a linear history.
  ///
  /// In en, this message translates to:
  /// **'Rebase local commits as a linear history.'**
  String get gitUiRebaseLocalCommitsAsALinearHistory;

  /// Shared Git interface: Git is configured for interactive rebase. Select a pull strategy explicitly here, or fetch and open Rebase… to review a plan.
  ///
  /// In en, this message translates to:
  /// **'Git is configured for interactive rebase. Select a pull strategy explicitly here, or fetch and open Rebase… to review a plan.'**
  String get gitUiGitIsConfiguredForInteractiveRebaseSelectAPullStrategy;

  /// Shared Git interface: Use reviewed ordinary rebase for this pull
  ///
  /// In en, this message translates to:
  /// **'Use reviewed ordinary rebase for this pull'**
  String get gitUiUseReviewedOrdinaryRebaseForThisPull;

  /// Shared Git interface: Options
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get gitUiOptions;

  /// Shared Git interface: Always create a merge commit (no fast-forward)
  ///
  /// In en, this message translates to:
  /// **'Always create a merge commit (no fast-forward)'**
  String get gitUiAlwaysCreateAMergeCommitNoFastForward;

  /// Shared Git interface: Preserve local merge commits
  ///
  /// In en, this message translates to:
  /// **'Preserve local merge commits'**
  String get gitUiPreserveLocalMergeCommits;

  /// Shared Git interface: Local changes may prevent pull. Review/commit them or explicitly create a stash.
  ///
  /// In en, this message translates to:
  /// **'Local changes may prevent pull. Review/commit them or explicitly create a stash.'**
  String get gitUiLocalChangesMayPreventPullReviewCommitThemOrExplicitly;

  /// Shared Git interface: Stashes
  ///
  /// In en, this message translates to:
  /// **'Stashes'**
  String get gitUiStashes;

  /// Shared Git interface: Create or review stash…
  ///
  /// In en, this message translates to:
  /// **'Create or review stash…'**
  String get gitUiCreateOrReviewStash;

  /// Shared Git interface: Pull with selected strategy
  ///
  /// In en, this message translates to:
  /// **'Pull with selected strategy'**
  String get gitUiPullWithSelectedStrategy;

  /// Shared Git interface: Repository URL or local Git source
  ///
  /// In en, this message translates to:
  /// **'Repository URL or local Git source'**
  String get gitUiRepositoryURLOrLocalGitSource;

  /// Shared Git interface: HTTPS, SSH, or local path
  ///
  /// In en, this message translates to:
  /// **'HTTPS, SSH, or local path'**
  String get gitUiHttpsSSHOrLocalPath;

  /// Shared Git interface: Folder to initialize
  ///
  /// In en, this message translates to:
  /// **'Folder to initialize'**
  String get gitUiFolderToInitialize;

  /// Shared Git interface: Final clone destination
  ///
  /// In en, this message translates to:
  /// **'Final clone destination'**
  String get gitUiFinalCloneDestination;

  /// Shared Git interface: Choose…
  ///
  /// In en, this message translates to:
  /// **'Choose…'**
  String get gitUiChoose;

  /// Shared Git interface: Creates Git metadata only. Existing files are not staged or committed.
  ///
  /// In en, this message translates to:
  /// **'Creates Git metadata only. Existing files are not staged or committed.'**
  String get gitUiCreatesGitMetadataOnlyExistingFilesAreNotStagedOr;

  /// Shared Git interface: The final destination must be absent or empty. Existing user data is never overwritten.
  ///
  /// In en, this message translates to:
  /// **'The final destination must be absent or empty. Existing user data is never overwritten.'**
  String get gitUiTheFinalDestinationMustBeAbsentOrEmptyExistingUser;

  /// Shared Git interface: Initial branch · blank uses effective Git policy
  ///
  /// In en, this message translates to:
  /// **'Initial branch · blank uses effective Git policy'**
  String get gitUiInitialBranchBlankUsesEffectiveGitPolicy;

  /// Shared Git interface: Selected branch · optional
  ///
  /// In en, this message translates to:
  /// **'Selected branch · optional'**
  String get gitUiSelectedBranchOptional;

  /// Shared Git interface: Explicitly initialize/update submodules recursively
  ///
  /// In en, this message translates to:
  /// **'Explicitly initialize/update submodules recursively'**
  String get gitUiExplicitlyInitializeUpdateSubmodulesRecursively;

  /// Shared Git interface: Preparing Git operation…
  ///
  /// In en, this message translates to:
  /// **'Preparing Git operation…'**
  String get gitUiPreparingGitOperation;

  /// Shared Git interface: This attempt created
  ///
  /// In en, this message translates to:
  /// **'This attempt created'**
  String get gitUiThisAttemptCreated;

  /// Shared Git interface: The destination existed before this attempt:
  ///
  /// In en, this message translates to:
  /// **'The destination existed before this attempt:'**
  String get gitUiTheDestinationExistedBeforeThisAttempt;

  /// Shared Git interface: The directory remains for inspection. Review it before another clone attempt.
  ///
  /// In en, this message translates to:
  /// **'The directory remains for inspection. Review it before another clone attempt.'**
  String get gitUiTheDirectoryRemainsForInspectionReviewItBeforeAnotherClone;

  /// Shared Git interface: No destination directory remains.
  ///
  /// In en, this message translates to:
  /// **'No destination directory remains.'**
  String get gitUiNoDestinationDirectoryRemains;

  /// Shared Git interface: Cancel process
  ///
  /// In en, this message translates to:
  /// **'Cancel process'**
  String get gitUiCancelProcess;

  /// Shared Git interface: Initialize
  ///
  /// In en, this message translates to:
  /// **'Initialize'**
  String get gitUiInitialize;

  /// Shared Git interface: Clone
  ///
  /// In en, this message translates to:
  /// **'Clone'**
  String get gitUiClone;

  /// Shared Git interface: Choose new base
  ///
  /// In en, this message translates to:
  /// **'Choose new base'**
  String get gitUiChooseNewBase;

  /// Shared Git interface: Choose upstream boundary
  ///
  /// In en, this message translates to:
  /// **'Choose upstream boundary'**
  String get gitUiChooseUpstreamBoundary;

  /// Shared Git interface: New base
  ///
  /// In en, this message translates to:
  /// **'New base'**
  String get gitUiNewBase;

  /// Shared Git interface: Upstream boundary · excluded
  ///
  /// In en, this message translates to:
  /// **'Upstream boundary · excluded'**
  String get gitUiUpstreamBoundaryExcluded;

  /// Shared Git interface: Same as upstream boundary
  ///
  /// In en, this message translates to:
  /// **'Same as upstream boundary'**
  String get gitUiSameAsUpstreamBoundary;

  /// Shared Git interface: Choose branch, tag or commit…
  ///
  /// In en, this message translates to:
  /// **'Choose branch, tag or commit…'**
  String get gitUiChooseBranchTagOrCommit;

  /// Shared Git interface: Use upstream as new base
  ///
  /// In en, this message translates to:
  /// **'Use upstream as new base'**
  String get gitUiUseUpstreamAsNewBase;

  /// Shared Git interface: Choose a valid branch, tag or commit from Log.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid branch, tag or commit from Log.'**
  String get gitUiChooseAValidBranchTagOrCommitFromLog;

  /// Shared Git interface: The first retained commit in a branch block cannot squash or fixup: it has no preceding target.
  ///
  /// In en, this message translates to:
  /// **'The first retained commit in a branch block cannot squash or fixup: it has no preceding target.'**
  String get gitUiTheFirstRetainedCommitInABranchBlockCannotSquash;

  /// Shared Git interface: Branch block {arg0}
  ///
  /// In en, this message translates to:
  /// **'Branch block {arg0}\n'**
  String gitUiBranchBlockArg0(String arg0);

  /// Shared Git interface: [Reword will request a new message]
  ///
  /// In en, this message translates to:
  /// **'[Reword will request a new message]\n'**
  String get gitUiRewordWillRequestANewMessage;

  /// Shared Git interface: Planned commit messages
  ///
  /// In en, this message translates to:
  /// **'Planned commit messages'**
  String get gitUiPlannedCommitMessages;

  /// Shared Git interface: Original/combined message preview · Git requests the final reword/squash messages
  ///
  /// In en, this message translates to:
  /// **'Original/combined message preview · Git requests the final reword/squash messages'**
  String get gitUiOriginalCombinedMessagePreviewGitRequestsTheFinalRewordSquash;

  /// Shared Git interface: Result {arg0}
  ///
  /// In en, this message translates to:
  /// **'Result {arg0}\n{arg1}'**
  String gitUiResultArg0Arg1(String arg0, String arg1);

  /// Shared Git interface: Current branch: {branch}
  ///
  /// In en, this message translates to:
  /// **'Current branch: {branch}'**
  String gitUiCurrentBranchBranch(String branch);

  /// Shared Git interface: Detached HEAD
  ///
  /// In en, this message translates to:
  /// **'Detached HEAD'**
  String get gitUiDetachedHEAD2;

  /// Shared Git interface: Rebase rewrites commit identities. Remote-tracking information cannot prove history has never been published.
  ///
  /// In en, this message translates to:
  /// **'Rebase rewrites commit identities. Remote-tracking information cannot prove history has never been published.'**
  String
  get gitUiRebaseRewritesCommitIdentitiesRemoteTrackingInformationCannotProveHistory;

  /// Shared Git interface: Include root commits
  ///
  /// In en, this message translates to:
  /// **'Include root commits'**
  String get gitUiIncludeRootCommits;

  /// Shared Git interface: Merge commits
  ///
  /// In en, this message translates to:
  /// **'Merge commits'**
  String get gitUiMergeCommits;

  /// Shared Git interface: Flatten history
  ///
  /// In en, this message translates to:
  /// **'Flatten history'**
  String get gitUiFlattenHistory;

  /// Shared Git interface: Preserve branch structure
  ///
  /// In en, this message translates to:
  /// **'Preserve branch structure'**
  String get gitUiPreserveBranchStructure;

  /// Shared Git interface: Autosquash
  ///
  /// In en, this message translates to:
  /// **'Autosquash'**
  String get gitUiAutosquash;

  /// Shared Git interface: Prepare Git plan
  ///
  /// In en, this message translates to:
  /// **'Prepare Git plan'**
  String get gitUiPrepareGitPlan;

  /// Shared Git interface: Commits to replay: {count}
  ///
  /// In en, this message translates to:
  /// **'Commits to replay: {count}'**
  String gitUiCommitsToReplayCount(String count);

  /// Shared Git interface: Includes all root commits reachable from this branch.
  ///
  /// In en, this message translates to:
  /// **'Includes all root commits reachable from this branch.'**
  String get gitUiIncludesAllRootCommitsReachableFromThisBranch;

  /// Shared Git interface: Commits after {boundary} will be replayed onto {base}; the boundary itself is excluded.
  ///
  /// In en, this message translates to:
  /// **'Commits after {boundary} will be replayed onto {base}; the boundary itself is excluded.'**
  String gitUiCommitsAfterBoundaryWillBeReplayedOntoBaseTheBoundary(
    String boundary,
    String base,
  );

  /// Shared Git interface: Root
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get gitUiRoot;

  /// Shared Git interface: Git branch/label/reset/merge structure
  ///
  /// In en, this message translates to:
  /// **'Git branch/label/reset/merge structure'**
  String get gitUiGitBranchLabelResetMergeStructure;

  /// Shared Git interface: Choose an explicit old boundary or root mode, then prepare the plan.
  ///
  /// In en, this message translates to:
  /// **'Choose an explicit old boundary or root mode, then prepare the plan.'**
  String get gitUiChooseAnExplicitOldBoundaryOrRootModeThenPrepare;

  /// Shared Git interface: Move up
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get gitUiMoveUp;

  /// Shared Git interface: Move down
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get gitUiMoveDown;

  /// Shared Git interface: Reset plan
  ///
  /// In en, this message translates to:
  /// **'Reset plan'**
  String get gitUiResetPlan;

  /// Shared Git interface:  · branch block {arg0}
  ///
  /// In en, this message translates to:
  /// **' · branch block {arg0}'**
  String gitUiBranchBlockArg02(String arg0);

  /// Shared Git interface: Select commit to view changes
  ///
  /// In en, this message translates to:
  /// **'Select commit to view changes'**
  String get gitUiSelectACommitForDetailsAndChangedFiles;

  /// Shared Git interface: Preview combined commit messages…
  ///
  /// In en, this message translates to:
  /// **'Preview combined commit messages…'**
  String get gitUiPreviewCombinedCommitMessages;

  /// Shared Git interface: Alt+↑/↓ moves the selected commit. Unrelated branch references will not be updated automatically.
  ///
  /// In en, this message translates to:
  /// **'Alt+↑/↓ moves the selected commit. Unrelated branch references will not be updated automatically.'**
  String get gitUiAltMovesTheSelectedCommitUnrelatedBranchReferencesWillNot;

  /// Shared Git interface: Cancel plan
  ///
  /// In en, this message translates to:
  /// **'Cancel plan'**
  String get gitUiCancelPlan;

  /// Shared Git interface: Start reviewed rebase?
  ///
  /// In en, this message translates to:
  /// **'Start reviewed rebase?'**
  String get gitUiStartReviewedRebase;

  /// Shared Git interface: Rewrite {arg0} planned commits on {arg1}. Dropped commits remain visibly marked in this plan until you start.
  ///
  /// In en, this message translates to:
  /// **'Rewrite {arg0} planned commits on {arg1}. Dropped commits remain visibly marked in this plan until you start.'**
  String gitUiRewriteArg0PlannedCommitsOnArg1DroppedCommitsRemainVisibly(
    String arg0,
    String arg1,
  );

  /// Shared Git interface: Start rebase
  ///
  /// In en, this message translates to:
  /// **'Start rebase'**
  String get gitUiStartRebase;

  /// Shared Git interface: No continuing Git operation
  ///
  /// In en, this message translates to:
  /// **'No continuing Git operation'**
  String get gitUiNoContinuingGitOperation;

  /// Shared Git interface:  · stopped for editing/amend
  ///
  /// In en, this message translates to:
  /// **' · stopped for editing/amend'**
  String get gitUiStoppedForEditingAmend;

  /// Shared Git interface: These are unmerged index entries, possibly from a stash application. Git has no stash continue or abort command.
  ///
  /// In en, this message translates to:
  /// **'These are unmerged index entries, possibly from a stash application. Git has no stash continue or abort command.'**
  String get gitUiTheseAreUnmergedIndexEntriesPossiblyFromAStashApplication;

  /// Shared Git interface: Edit the working files, stage and amend the current commit, then continue this rebase.
  ///
  /// In en, this message translates to:
  /// **'Edit the working files, stage and amend the current commit, then continue this rebase.'**
  String get gitUiEditTheWorkingFilesStageAndAmendTheCurrentCommit;

  /// Shared Git interface: {arg0}{arg1} · unmerged stages {arg2}
  ///
  /// In en, this message translates to:
  /// **'{arg0}{arg1} · unmerged stages {arg2}'**
  String gitUiArg0Arg1UnmergedStagesArg2(String arg0, String arg1, String arg2);

  /// Shared Git interface: The index has no unresolved entries.
  ///
  /// In en, this message translates to:
  /// **'The index has no unresolved entries.'**
  String get gitUiTheIndexHasNoUnresolvedEntries;

  /// Shared Git interface: Keep the current commit as an empty commit
  ///
  /// In en, this message translates to:
  /// **'Keep the current commit as an empty commit'**
  String get gitUiKeepTheCurrentCommitAsAnEmptyCommit;

  /// Shared Git interface: The real index has no staged changes. Create an explicit empty commit, then continue the sequencer if it remains active.
  ///
  /// In en, this message translates to:
  /// **'The real index has no staged changes. Create an explicit empty commit, then continue the sequencer if it remains active.'**
  String get gitUiTheRealIndexHasNoStagedChangesCreateAnExplicit;

  /// Shared Git interface: Keep empty commit…
  ///
  /// In en, this message translates to:
  /// **'Keep empty commit…'**
  String get gitUiKeepEmptyCommit;

  /// Shared Git interface: Git will try to return to the operation’s starting point. Pre-existing unstaged, untracked and unsaved contents are not guaranteed to be recovered.
  ///
  /// In en, this message translates to:
  /// **'Git will try to return to the operation’s starting point. Pre-existing unstaged, untracked and unsaved contents are not guaranteed to be recovered.'**
  String get gitUiGitWillTryToReturnToTheOperationSStarting;

  /// Shared Git interface: Skip the current commit and continue with the next planned commit.
  ///
  /// In en, this message translates to:
  /// **'Skip the current commit and continue with the next planned commit.'**
  String get gitUiSkipTheCurrentCommitAndContinueWithTheNextPlanned;

  /// Shared Git interface: Forget this operation’s bookkeeping while retaining the current files and index.
  ///
  /// In en, this message translates to:
  /// **'Forget this operation’s bookkeeping while retaining the current files and index.'**
  String get gitUiForgetThisOperationSBookkeepingWhileRetainingTheCurrentFiles;

  /// Shared Git interface: Continue {arg0}
  ///
  /// In en, this message translates to:
  /// **'Continue {arg0}'**
  String gitUiContinueArg0(String arg0);

  /// Shared Git interface: Reload conflict versions?
  ///
  /// In en, this message translates to:
  /// **'Reload conflict versions?'**
  String get gitUiReloadConflictVersions;

  /// Shared Git interface: Replace the unsaved Result draft with the current working file. Saved working content is retained.
  ///
  /// In en, this message translates to:
  /// **'Replace the unsaved Result draft with the current working file. Saved working content is retained.'**
  String get gitUiReplaceTheUnsavedResultDraftWithTheCurrentWorkingFile;

  /// Shared Git interface: Loading conflict versions…
  ///
  /// In en, this message translates to:
  /// **'Loading conflict versions…'**
  String get gitUiLoadingConflictVersions;

  /// Shared Git interface: Loading conflict
  ///
  /// In en, this message translates to:
  /// **'Loading conflict'**
  String get gitUiLoadingConflict;

  /// Shared Git interface: Base → left
  ///
  /// In en, this message translates to:
  /// **'Base → left'**
  String get gitUiBaseLeft;

  /// Shared Git interface: Base → right
  ///
  /// In en, this message translates to:
  /// **'Base → right'**
  String get gitUiBaseRight;

  /// Shared Git interface: No base entry for this conflict
  ///
  /// In en, this message translates to:
  /// **'No base entry for this conflict'**
  String get gitUiNoBaseEntryForThisConflict;

  /// Shared Git interface: Accept entire left file…
  ///
  /// In en, this message translates to:
  /// **'Accept entire left file…'**
  String get gitUiAcceptEntireLeftFile;

  /// Shared Git interface: Accept entire right file…
  ///
  /// In en, this message translates to:
  /// **'Accept entire right file…'**
  String get gitUiAcceptEntireRightFile;

  /// Shared Git interface: Previous conflict region
  ///
  /// In en, this message translates to:
  /// **'Previous conflict region'**
  String get gitUiPreviousConflictRegion;

  /// Shared Git interface: Next conflict region
  ///
  /// In en, this message translates to:
  /// **'Next conflict region'**
  String get gitUiNextConflictRegion;

  /// Shared Git interface: Manual resolution
  ///
  /// In en, this message translates to:
  /// **'Manual resolution'**
  String get gitUiManualResolution;

  /// Shared Git interface: Region {arg0}/{arg1} · {arg2} reviewed
  ///
  /// In en, this message translates to:
  /// **'Region {arg0}/{arg1} · {arg2} reviewed'**
  String gitUiRegionArg0Arg1Arg2Reviewed(String arg0, String arg1, String arg2);

  /// Shared Git interface: Source alignment exceeded the text comparison limit; source panes remain available for manual review.
  ///
  /// In en, this message translates to:
  /// **'Source alignment exceeded the text comparison limit; source panes remain available for manual review.'**
  String
  get gitUiSourceAlignmentExceededTheTextComparisonLimitSourcePanesRemain;

  /// Shared Git interface: Accept left region
  ///
  /// In en, this message translates to:
  /// **'Accept left region'**
  String get gitUiAcceptLeftRegion;

  /// Shared Git interface: Accept right region
  ///
  /// In en, this message translates to:
  /// **'Accept right region'**
  String get gitUiAcceptRightRegion;

  /// Shared Git interface: Keep manual result for region
  ///
  /// In en, this message translates to:
  /// **'Keep manual result for region'**
  String get gitUiKeepManualResultForRegion;

  /// Shared Git interface: Apply Git’s non-conflicting changes?
  ///
  /// In en, this message translates to:
  /// **'Apply Git’s non-conflicting changes?'**
  String get gitUiApplyGitSNonConflictingChanges;

  /// Shared Git interface: Replace the current result draft with Git’s merge preview. This discards unsaved manual result edits; the working file is unchanged until Save.
  ///
  /// In en, this message translates to:
  /// **'Replace the current result draft with Git’s merge preview. This discards unsaved manual result edits; the working file is unchanged until Save.'**
  String get gitUiReplaceTheCurrentResultDraftWithGitSMergePreview;

  /// Shared Git interface: Use merge preview
  ///
  /// In en, this message translates to:
  /// **'Use merge preview'**
  String get gitUiUseMergePreview;

  /// Shared Git interface: Apply non-conflicting changes…
  ///
  /// In en, this message translates to:
  /// **'Apply non-conflicting changes…'**
  String get gitUiApplyNonConflictingChanges;

  /// Shared Git interface: Left source
  ///
  /// In en, this message translates to:
  /// **'Left source'**
  String get gitUiLeftSource;

  /// Shared Git interface: Result
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get gitUiResult;

  /// Shared Git interface: Right source
  ///
  /// In en, this message translates to:
  /// **'Right source'**
  String get gitUiRightSource;

  /// Shared Git interface: Stage 2
  ///
  /// In en, this message translates to:
  /// **'Stage 2'**
  String get gitUiStage2;

  /// Shared Git interface: Stage 3
  ///
  /// In en, this message translates to:
  /// **'Stage 3'**
  String get gitUiStage3;

  /// Shared Git interface: Conflict versions are unavailable. Refresh to review their current state.
  ///
  /// In en, this message translates to:
  /// **'Conflict versions are unavailable. Refresh to review their current state.'**
  String
  get gitUiConflictVersionsAreUnavailableRefreshToReviewTheirCurrentState;

  /// Shared Git interface: Result saved to disk. The index still determines whether this file is resolved.
  ///
  /// In en, this message translates to:
  /// **'Result saved to disk. The index still determines whether this file is resolved.'**
  String get gitUiResultSavedToDiskTheIndexStillDeterminesWhetherThis;

  /// Shared Git interface: Save result draft
  ///
  /// In en, this message translates to:
  /// **'Save result draft'**
  String get gitUiSaveResultDraft;

  /// Shared Git interface: Apply result and stage resolution
  ///
  /// In en, this message translates to:
  /// **'Apply result and stage resolution'**
  String get gitUiApplyResultAndStageResolution;

  /// Shared Git interface: Result · editable UTF-8 working content
  ///
  /// In en, this message translates to:
  /// **'Result · editable UTF-8 working content'**
  String get gitUiResultEditableUTF8WorkingContent;

  /// Shared Git interface: Editable conflict result
  ///
  /// In en, this message translates to:
  /// **'Editable conflict result'**
  String get gitUiEditableConflictResult;

  /// Shared Git interface: Left: {arg0} · {arg1}
  ///
  /// In en, this message translates to:
  /// **'Left: {arg0} · {arg1}\nRight: {arg2} · {arg3}'**
  String gitUiLeftArg0Arg1RightArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  );

  /// Shared Git interface: Choose content, deletion, or a submodule commit explicitly. No binary data is decoded as editable text.
  ///
  /// In en, this message translates to:
  /// **'Choose content, deletion, or a submodule commit explicitly. No binary data is decoded as editable text.'**
  String get gitUiChooseContentDeletionOrASubmoduleCommitExplicitlyNoBinary;

  /// Shared Git interface: Use entire left content…
  ///
  /// In en, this message translates to:
  /// **'Use entire left content…'**
  String get gitUiUseEntireLeftContent;

  /// Shared Git interface: Use entire right content…
  ///
  /// In en, this message translates to:
  /// **'Use entire right content…'**
  String get gitUiUseEntireRightContent;

  /// Shared Git interface: Delete this path…
  ///
  /// In en, this message translates to:
  /// **'Delete this path…'**
  String get gitUiDeleteThisPath;

  /// Shared Git interface: Resolved submodule commit
  ///
  /// In en, this message translates to:
  /// **'Resolved submodule commit'**
  String get gitUiResolvedSubmoduleCommit;

  /// Shared Git interface: Stage this exact gitlink in the parent. This does not check out or commit the submodule.
  ///
  /// In en, this message translates to:
  /// **'Stage this exact gitlink in the parent. This does not check out or commit the submodule.'**
  String get gitUiStageThisExactGitlinkInTheParentThisDoesNot;

  /// Shared Git interface: Set resolved gitlink…
  ///
  /// In en, this message translates to:
  /// **'Set resolved gitlink…'**
  String get gitUiSetResolvedGitlink;

  /// Shared Git interface: Base → stage {arg0}
  ///
  /// In en, this message translates to:
  /// **'Base → stage {arg0}'**
  String gitUiBaseStageArg0(String arg0);

  /// Shared Git interface: The result was edited. Keep the manual result or select another unchanged region.
  ///
  /// In en, this message translates to:
  /// **'The result was edited. Keep the manual result or select another unchanged region.'**
  String get gitUiTheResultWasEditedKeepTheManualResultOrSelect;

  /// Shared Git interface: Apply {arg0} resolution?
  ///
  /// In en, this message translates to:
  /// **'Apply {arg0} resolution?'**
  String gitUiApplyArg0Resolution(String arg0);

  /// Shared Git interface: Stage the chosen gitlink commit in the parent. The submodule checkout and its files are not replaced.
  ///
  /// In en, this message translates to:
  /// **'Stage the chosen gitlink commit in the parent. The submodule checkout and its files are not replaced.'**
  String get gitUiStageTheChosenGitlinkCommitInTheParentTheSubmodule;

  /// Shared Git interface: Replaces the entire working path {arg0} and stages the decision. Current working content and any unsaved result draft will be discarded.
  ///
  /// In en, this message translates to:
  /// **'Replaces the entire working path {arg0} and stages the decision. Current working content and any unsaved result draft will be discarded.'**
  String gitUiReplacesTheEntireWorkingPathArg0AndStagesTheDecision(String arg0);

  /// Shared Git interface: Apply entire file decision
  ///
  /// In en, this message translates to:
  /// **'Apply entire file decision'**
  String get gitUiApplyEntireFileDecision;

  /// Shared Git interface: Stage this conflict resolution?
  ///
  /// In en, this message translates to:
  /// **'Stage this conflict resolution?'**
  String get gitUiStageThisConflictResolution;

  /// Shared Git interface: Use the entire edited Result as {arg0}. Git records the path resolved when it is staged. Review all intended content first.{arg1}
  ///
  /// In en, this message translates to:
  /// **'Use the entire edited Result as {arg0}. Git records the path resolved when it is staged. Review all intended content first.{arg1}'**
  String gitUiUseTheEntireEditedResultAsArg0GitRecordsThe(
    String arg0,
    String arg1,
  );

  /// Shared Git interface: Apply and stage
  ///
  /// In en, this message translates to:
  /// **'Apply and stage'**
  String get gitUiApplyAndStage;

  /// Shared Git interface: Review result text format changes
  ///
  /// In en, this message translates to:
  /// **'Review result text format changes'**
  String get gitUiReviewResultTextFormatChanges;

  /// Shared Git interface: Save reviewed result
  ///
  /// In en, this message translates to:
  /// **'Save reviewed result'**
  String get gitUiSaveReviewedResult;

  /// Shared Git interface: Native Git table accessibility is unavailable. Retry after reconnecting the application.
  ///
  /// In en, this message translates to:
  /// **'Native Git table accessibility is unavailable. Retry after reconnecting the application.'**
  String
  get gitUiNativeGitTableAccessibilityIsUnavailableRetryAfterReconnectingThe;

  /// Shared Git interface: Sans
  ///
  /// In en, this message translates to:
  /// **'Sans'**
  String get gitUiSans;

  /// Shared Git interface: Select
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get gitUiSelect;

  /// Shared Git interface: Context menu
  ///
  /// In en, this message translates to:
  /// **'Context menu'**
  String get gitUiContextMenu;

  /// Shared Git interface: Copy text
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get gitUiCopyText;

  /// Shared Git interface: Loading row
  ///
  /// In en, this message translates to:
  /// **'Loading row'**
  String get gitUiLoadingRow;

  /// Shared Git interface: Retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get gitUiRetry;

  /// Shared Git interface: Git message
  ///
  /// In en, this message translates to:
  /// **'Git message'**
  String get gitUiGitMessage;

  /// Shared Git interface: Cancel prompt
  ///
  /// In en, this message translates to:
  /// **'Cancel prompt'**
  String get gitUiCancelPrompt;

  /// Shared Git interface: Use message and continue
  ///
  /// In en, this message translates to:
  /// **'Use message and continue'**
  String get gitUiUseMessageAndContinue;

  /// Shared Git interface: Respond privately
  ///
  /// In en, this message translates to:
  /// **'Respond privately'**
  String get gitUiRespondPrivately;

  /// Shared Git interface: View preferences could not be saved: {arg0}
  ///
  /// In en, this message translates to:
  /// **'View preferences could not be saved: {arg0}'**
  String gitUiViewPreferencesCouldNotBeSavedArg0(String arg0);

  /// Shared Git interface: Commit draft storage: {arg0}
  ///
  /// In en, this message translates to:
  /// **'Commit draft storage: {arg0}'**
  String gitUiCommitDraftStorageArg0(String arg0);

  /// Shared Git interface: View preferences could not be read: {arg0}
  ///
  /// In en, this message translates to:
  /// **'View preferences could not be read: {arg0}'**
  String gitUiViewPreferencesCouldNotBeReadArg0(String arg0);

  /// Shared Git interface: Commit draft was retained in memory but could not be saved: {arg0}
  ///
  /// In en, this message translates to:
  /// **'Commit draft was retained in memory but could not be saved: {arg0}'**
  String gitUiCommitDraftWasRetainedInMemoryButCouldNotBe(String arg0);

  /// Shared Git interface: The reviewed repository is read-only for this operation. History and content inspection remain available.
  ///
  /// In en, this message translates to:
  /// **'The reviewed repository is read-only for this operation. History and content inspection remain available.'**
  String get gitUiTheReviewedRepositoryIsReadOnlyForThisOperationHistory;

  /// Shared Git interface: Git returned {arg0}. The application could not refresh its documents: {arg1}
  ///
  /// In en, this message translates to:
  /// **'Git returned {arg0}. The application could not refresh its documents: {arg1}'**
  String gitUiGitReturnedArg0TheApplicationCouldNotRefreshItsDocuments(
    String arg0,
    String arg1,
  );

  /// Shared Git interface: Select commit in Log…
  ///
  /// In en, this message translates to:
  /// **'Select commit in Log…'**
  String get gitUiSelectCommitInLog;

  /// Shared Git interface: Current branch
  ///
  /// In en, this message translates to:
  /// **'Current branch'**
  String get gitUiCurrentBranch;

  /// Shared Git interface: No matching branches or tags. Select a commit in Log.
  ///
  /// In en, this message translates to:
  /// **'No matching branches or tags. Select a commit in Log.'**
  String get gitUiNoMatchingBranchesOrTagsSelectACommitInLog;

  /// Shared Git interface: Branches
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get gitUiBranches;

  /// Shared Git interface: Push commits
  ///
  /// In en, this message translates to:
  /// **'Push commits'**
  String get gitUiPushCommits;

  /// Shared Git interface: Pull into {arg0}
  ///
  /// In en, this message translates to:
  /// **'Pull into {arg0}'**
  String gitUiPullIntoArg0(String arg0);

  /// Shared Git interface: Resolve {arg0}
  ///
  /// In en, this message translates to:
  /// **'Resolve {arg0}'**
  String gitUiResolveArg0(String arg0);

  /// Shared Git interface: Current operation
  ///
  /// In en, this message translates to:
  /// **'Current operation'**
  String get gitUiCurrentOperation;

  /// Shared Git interface: Rebase commits
  ///
  /// In en, this message translates to:
  /// **'Rebase commits'**
  String get gitUiRebaseCommits;

  /// Shared Git interface: Fetch…
  ///
  /// In en, this message translates to:
  /// **'Fetch…'**
  String get gitUiFetch2;

  /// Shared Git interface: Pull…
  ///
  /// In en, this message translates to:
  /// **'Pull…'**
  String get gitUiPull;

  /// Shared Git interface: Push…
  ///
  /// In en, this message translates to:
  /// **'Push…'**
  String get gitUiPush2;

  /// Shared Git interface: Branches…
  ///
  /// In en, this message translates to:
  /// **'Branches…'**
  String get gitUiBranches2;

  /// Shared Git interface: Manage remotes…
  ///
  /// In en, this message translates to:
  /// **'Manage remotes…'**
  String get gitUiManageRemotes;

  /// Shared Git interface: Merge into {arg0}…
  ///
  /// In en, this message translates to:
  /// **'Merge into {arg0}…'**
  String gitUiMergeIntoArg0(String arg0);

  /// Shared Git interface: Rebase…
  ///
  /// In en, this message translates to:
  /// **'Rebase…'**
  String get gitUiRebase2;

  /// Shared Git interface: Conflicts and current operation…
  ///
  /// In en, this message translates to:
  /// **'Conflicts and current operation…'**
  String get gitUiConflictsAndCurrentOperation;

  /// Shared Git interface: Stashes…
  ///
  /// In en, this message translates to:
  /// **'Stashes…'**
  String get gitUiStashes2;

  /// Shared Git interface: Worktrees…
  ///
  /// In en, this message translates to:
  /// **'Worktrees…'**
  String get gitUiWorktrees;

  /// Shared Git interface: Submodules…
  ///
  /// In en, this message translates to:
  /// **'Submodules…'**
  String get gitUiSubmodules;

  /// Shared Git interface: Reflog and recovery…
  ///
  /// In en, this message translates to:
  /// **'Reflog and recovery…'**
  String get gitUiReflogAndRecovery;

  /// Shared Git interface: Clone repository…
  ///
  /// In en, this message translates to:
  /// **'Clone repository…'**
  String get gitUiCloneRepository;

  /// Shared Git interface: Revoke repository trust
  ///
  /// In en, this message translates to:
  /// **'Revoke repository trust'**
  String get gitUiRevokeRepositoryTrust;

  /// Shared Git interface: Waiting for repository status
  ///
  /// In en, this message translates to:
  /// **'Waiting for repository status'**
  String get gitUiWaitingForRepositoryStatus;

  /// Shared Git interface: Repository status unavailable; refresh
  ///
  /// In en, this message translates to:
  /// **'Repository status unavailable; refresh'**
  String get gitUiRepositoryStatusUnavailableRefresh;

  /// Shared Git interface: Manage remotes
  ///
  /// In en, this message translates to:
  /// **'Manage remotes'**
  String get gitUiManageRemotes2;

  /// Shared Git interface: Merge into {arg0}
  ///
  /// In en, this message translates to:
  /// **'Merge into {arg0}'**
  String gitUiMergeIntoArg02(String arg0);

  /// Shared Git interface: Worktrees
  ///
  /// In en, this message translates to:
  /// **'Worktrees'**
  String get gitUiWorktrees2;

  /// Shared Git interface: Submodules
  ///
  /// In en, this message translates to:
  /// **'Submodules'**
  String get gitUiSubmodules2;

  /// Shared Git interface: Reflog and recovery
  ///
  /// In en, this message translates to:
  /// **'Reflog and recovery'**
  String get gitUiReflogAndRecovery2;

  /// Shared Git interface: Clone repository · {arg0}
  ///
  /// In en, this message translates to:
  /// **'Clone repository · {arg0}'**
  String gitUiCloneRepositoryArg0(String arg0);

  /// Shared Git interface: Apply
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get gitUiApply;

  /// Shared Git interface: Resize Git panes
  ///
  /// In en, this message translates to:
  /// **'Resize Git panes'**
  String get gitUiResizeGitPanes;

  /// Shared Git interface: {arg0} percent
  ///
  /// In en, this message translates to:
  /// **'{arg0} percent'**
  String gitUiArg0Percent(String arg0);

  /// Shared Git interface: Exit status: {status}
  ///
  /// In en, this message translates to:
  /// **'Exit status: {status}'**
  String gitUiExitStatusStatus(String status);

  /// Shared Git interface: Repository changed. Refresh and review before trying again.
  ///
  /// In en, this message translates to:
  /// **'Repository changed. Refresh and review before trying again.'**
  String get gitUiRepositoryChangedRefreshAndReviewBeforeTryingAgain;

  /// Shared Git interface: Another operation holds the repository or index lock. Wait, then refresh.
  ///
  /// In en, this message translates to:
  /// **'Another operation holds the repository or index lock. Wait, then refresh.'**
  String get gitUiAnotherOperationHoldsTheRepositoryOrIndexLockWaitThen;

  /// Shared Git interface: Repository trust is required for this operation.
  ///
  /// In en, this message translates to:
  /// **'Repository trust is required for this operation.'**
  String get gitUiRepositoryTrustIsRequiredForThisOperation;

  /// Shared Git interface: The Git service disconnected. Reconnect and reconcile the repository.
  ///
  /// In en, this message translates to:
  /// **'The Git service disconnected. Reconnect and reconcile the repository.'**
  String get gitUiTheGitServiceDisconnectedReconnectAndReconcileTheRepository;

  /// Shared Git interface: The installed Git executable cannot support this operation. Review its runtime requirements below.
  ///
  /// In en, this message translates to:
  /// **'The installed Git executable cannot support this operation. Review its runtime requirements below.'**
  String get gitUiTheInstalledGitExecutableCannotSupportThisOperationReviewIts;

  /// Shared Git interface: This repository is read-only for the requested operation. Review and history remain available.
  ///
  /// In en, this message translates to:
  /// **'This repository is read-only for the requested operation. Review and history remain available.'**
  String get gitUiThisRepositoryIsReadOnlyForTheRequestedOperationReview;

  /// Shared Git interface: The operation needs reconciliation. Review the resulting repository or remote state before repeating it.
  ///
  /// In en, this message translates to:
  /// **'The operation needs reconciliation. Review the resulting repository or remote state before repeating it.'**
  String
  get gitUiTheOperationNeedsReconciliationReviewTheResultingRepositoryOrRemote;

  /// Shared Git interface: Git authentication failed. Review the credential helper or unlock the configured keyring.
  ///
  /// In en, this message translates to:
  /// **'Git authentication failed. Review the credential helper or unlock the configured keyring.'**
  String get gitUiGitAuthenticationFailedReviewTheCredentialHelperOrUnlockThe;

  /// Shared Git interface: SSH host verification failed. Review the host identity through your configured SSH tools.
  ///
  /// In en, this message translates to:
  /// **'SSH host verification failed. Review the host identity through your configured SSH tools.'**
  String get gitUiSshHostVerificationFailedReviewTheHostIdentityThroughYour;

  /// Shared Git interface: Commit signing failed or was cancelled. Review the signing key, agent and configured signing tool.
  ///
  /// In en, this message translates to:
  /// **'Commit signing failed or was cancelled. Review the signing key, agent and configured signing tool.'**
  String get gitUiCommitSigningFailedOrWasCancelledReviewTheSigningKey;

  /// Shared Git interface: Set a repository author name and email, then return to the preserved message draft.
  ///
  /// In en, this message translates to:
  /// **'Set a repository author name and email, then return to the preserved message draft.'**
  String get gitUiSetARepositoryAuthorNameAndEmailThenReturnTo;

  /// Shared Git interface: Git rejected the reviewed update. Refresh and review the actual destination before trying again.
  ///
  /// In en, this message translates to:
  /// **'Git rejected the reviewed update. Refresh and review the actual destination before trying again.'**
  String get gitUiGitRejectedTheReviewedUpdateRefreshAndReviewTheActual;

  /// Shared Git interface: Working or staged changes prevent this operation. Review, commit or explicitly stash them.
  ///
  /// In en, this message translates to:
  /// **'Working or staged changes prevent this operation. Review, commit or explicitly stash them.'**
  String get gitUiWorkingOrStagedChangesPreventThisOperationReviewCommitOr;

  /// Shared Git interface: A required Git object is unavailable. Review shallow or partial-repository boundaries and fetch explicitly if needed.
  ///
  /// In en, this message translates to:
  /// **'A required Git object is unavailable. Review shallow or partial-repository boundaries and fetch explicitly if needed.'**
  String get gitUiARequiredGitObjectIsUnavailableReviewShallowOrPartial;

  /// Shared Git interface: Git operation failed: {arg0}
  ///
  /// In en, this message translates to:
  /// **'Git operation failed: {arg0}'**
  String gitUiGitOperationFailedArg0(String arg0);

  /// Shared Git interface: Diagnostics
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get gitUiDiagnostics;

  /// Shared Git interface: Authorize Git inspection…
  ///
  /// In en, this message translates to:
  /// **'Authorize Git inspection…'**
  String get gitUiAuthorizeGitInspection;

  /// Shared Git interface: Copy diagnostics
  ///
  /// In en, this message translates to:
  /// **'Copy diagnostics'**
  String get gitUiCopyDiagnostics;

  /// Shared Git interface: Actions
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get gitUiActions;

  /// Shared Git interface: Branch at {arg0}
  ///
  /// In en, this message translates to:
  /// **'Branch at {arg0}'**
  String gitUiBranchAtArg0(String arg0);

  /// Shared Git interface: Creates a local branch without checking it out.
  ///
  /// In en, this message translates to:
  /// **'Creates a local branch without checking it out.'**
  String get gitUiCreatesALocalBranchWithoutCheckingItOut;

  /// Shared Git interface: Tag {arg0}
  ///
  /// In en, this message translates to:
  /// **'Tag {arg0}'**
  String gitUiTagArg0(String arg0);

  /// Shared Git interface: Read-only snapshot · {arg0}
  ///
  /// In en, this message translates to:
  /// **'Read-only snapshot · {arg0}'**
  String gitUiReadOnlySnapshotArg0(String arg0);

  /// Shared Git interface: Cherry-pick commits
  ///
  /// In en, this message translates to:
  /// **'Cherry-pick commits'**
  String get gitUiCherryPickCommits;

  /// Shared Git interface: Revert commits
  ///
  /// In en, this message translates to:
  /// **'Revert commits'**
  String get gitUiRevertCommits;

  /// Shared Git interface: Compare to full revision ID
  ///
  /// In en, this message translates to:
  /// **'Compare to full revision ID'**
  String get gitUiCompareToFullRevisionID;

  /// Shared Git interface: Tree comparison direction: {arg0} → the revision entered here.
  ///
  /// In en, this message translates to:
  /// **'Tree comparison direction: {arg0} → the revision entered here.'**
  String gitUiTreeComparisonDirectionArg0TheRevisionEnteredHere(String arg0);

  /// Shared Git interface: Enter a full valid object ID.
  ///
  /// In en, this message translates to:
  /// **'Enter a full valid object ID.'**
  String get gitUiEnterAFullValidObjectID;

  /// Shared Git interface: {arg0} → {arg1} · tree comparison
  ///
  /// In en, this message translates to:
  /// **'{arg0} → {arg1} · tree comparison'**
  String gitUiArg0Arg1TreeComparison(String arg0, String arg1);

  /// Shared Git interface: Reset {arg0} to {arg1}
  ///
  /// In en, this message translates to:
  /// **'Reset {arg0} to {arg1}'**
  String gitUiResetArg0ToArg1(String arg0, String arg1);

  /// Shared Git interface: Moves HEAD/current branch. Reflog does not recover arbitrary untracked or unsaved content.
  ///
  /// In en, this message translates to:
  /// **'Moves HEAD/current branch. Reflog does not recover arbitrary untracked or unsaved content.'**
  String get gitUiMovesHEADCurrentBranchReflogDoesNotRecoverArbitraryUntracked;

  /// Shared Git interface: Move HEAD; keep index and working files.
  ///
  /// In en, this message translates to:
  /// **'Move HEAD; keep index and working files.'**
  String get gitUiMoveHEADKeepIndexAndWorkingFiles;

  /// Shared Git interface: Move HEAD and replace index; keep working files.
  ///
  /// In en, this message translates to:
  /// **'Move HEAD and replace index; keep working files.'**
  String get gitUiMoveHEADAndReplaceIndexKeepWorkingFiles;

  /// Shared Git interface: Replace HEAD, index and tracked working files; may overwrite obstructing untracked files.
  ///
  /// In en, this message translates to:
  /// **'Replace HEAD, index and tracked working files; may overwrite obstructing untracked files.'**
  String get gitUiReplaceHEADIndexAndTrackedWorkingFilesMayOverwriteObstructing;

  /// Shared Git interface: Replace HEAD/index and eligible files; refuse if local changes would be lost.
  ///
  /// In en, this message translates to:
  /// **'Replace HEAD/index and eligible files; refuse if local changes would be lost.'**
  String get gitUiReplaceHEADIndexAndEligibleFilesRefuseIfLocalChanges;

  /// Shared Git interface: Reset with {arg0}?
  ///
  /// In en, this message translates to:
  /// **'Reset with {arg0}?'**
  String gitUiResetWithArg0(String arg0);

  /// Shared Git interface: {arg0} → {arg1}
  ///
  /// In en, this message translates to:
  /// **'{arg0} → {arg1}\nReview the selected mode’s effects before applying.'**
  String gitUiArg0Arg1ReviewTheSelectedModeSEffectsBeforeApplying(
    String arg0,
    String arg1,
  );

  /// Shared Git interface: Reset {arg0}
  ///
  /// In en, this message translates to:
  /// **'Reset {arg0}'**
  String gitUiResetArg0(String arg0);

  /// Shared Git interface: Target {arg0}
  ///
  /// In en, this message translates to:
  /// **'Target {arg0}'**
  String gitUiTargetArg0(String arg0);

  /// Shared Git interface: Tag name
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get gitUiTagName;

  /// Shared Git interface: Annotated tag
  ///
  /// In en, this message translates to:
  /// **'Annotated tag'**
  String get gitUiAnnotatedTag;

  /// Shared Git interface: Cryptographic signing
  ///
  /// In en, this message translates to:
  /// **'Cryptographic signing'**
  String get gitUiCryptographicSigning;

  /// Shared Git interface: Configured policy
  ///
  /// In en, this message translates to:
  /// **'Configured policy'**
  String get gitUiConfiguredPolicy;

  /// Shared Git interface: Sign this tag
  ///
  /// In en, this message translates to:
  /// **'Sign this tag'**
  String get gitUiSignThisTag;

  /// Shared Git interface: Do not sign
  ///
  /// In en, this message translates to:
  /// **'Do not sign'**
  String get gitUiDoNotSign;

  /// Shared Git interface: Tag message
  ///
  /// In en, this message translates to:
  /// **'Tag message'**
  String get gitUiTagMessage;

  /// Shared Git interface: Creates the tag locally. Publish selected tags explicitly in Push review.
  ///
  /// In en, this message translates to:
  /// **'Creates the tag locally. Publish selected tags explicitly in Push review.'**
  String get gitUiCreatesTheTagLocallyPublishSelectedTagsExplicitlyInPush;

  /// Shared Git interface: Complete trees: {arg0} → {arg1}
  ///
  /// In en, this message translates to:
  /// **'Complete trees: {arg0} → {arg1}'**
  String gitUiCompleteTreesArg0Arg1(String arg0, String arg1);

  /// Shared Git interface: Next changed-file page
  ///
  /// In en, this message translates to:
  /// **'Next changed-file page'**
  String get gitUiNextChangedFilePage;

  /// Shared Git interface: Read-only repository snapshot. Opening a file never checks out this revision.
  ///
  /// In en, this message translates to:
  /// **'Read-only repository snapshot. Opening a file never checks out this revision.'**
  String get gitUiReadOnlyRepositorySnapshotOpeningAFileNeverChecksOut;

  /// Shared Git interface: Open read-only version
  ///
  /// In en, this message translates to:
  /// **'Open read-only version'**
  String get gitUiOpenReadOnlyVersion;

  /// Shared Git interface: Restore this path… · Waiting for repository status
  ///
  /// In en, this message translates to:
  /// **'Restore this path… · Waiting for repository status'**
  String get gitUiRestoreThisPathWaitingForRepositoryStatus;

  /// Shared Git interface: Restore this path…
  ///
  /// In en, this message translates to:
  /// **'Restore this path…'**
  String get gitUiRestoreThisPath;

  /// Shared Git interface: History · {arg0}
  ///
  /// In en, this message translates to:
  /// **'History · {arg0}'**
  String gitUiHistoryArg0(String arg0);

  /// Shared Git interface: Restore {arg0}?
  ///
  /// In en, this message translates to:
  /// **'Restore {arg0}?'**
  String gitUiRestoreArg0(String arg0);

  /// Shared Git interface: Replace this working path with revision {arg0}. Existing staged content is retained.
  ///
  /// In en, this message translates to:
  /// **'Replace this working path with revision {arg0}. Existing staged content is retained.'**
  String gitUiReplaceThisWorkingPathWithRevisionArg0ExistingStagedContent(
    String arg0,
  );

  /// Shared Git interface: Restore working file
  ///
  /// In en, this message translates to:
  /// **'Restore working file'**
  String get gitUiRestoreWorkingFile;

  /// Shared Git interface: File history follows renames · {arg0}
  ///
  /// In en, this message translates to:
  /// **'File history follows renames · {arg0}'**
  String gitUiFileHistoryFollowsRenamesArg0(String arg0);

  /// Shared Git interface: Blame · committed content
  ///
  /// In en, this message translates to:
  /// **'Blame · committed content'**
  String get gitUiBlameCommittedContent;

  /// Shared Git interface: Blame…
  ///
  /// In en, this message translates to:
  /// **'Blame…'**
  String get gitUiBlame;

  /// Shared Git interface: {arg0} → Working Tree
  ///
  /// In en, this message translates to:
  /// **'{arg0} → Working Tree'**
  String gitUiArg0WorkingTree(String arg0);

  /// Shared Git interface: Open read-only historical file
  ///
  /// In en, this message translates to:
  /// **'Open read-only historical file'**
  String get gitUiOpenReadOnlyHistoricalFile;

  /// Shared Git interface: Compare to current file
  ///
  /// In en, this message translates to:
  /// **'Compare to current file'**
  String get gitUiCompareToCurrentFile;

  /// Shared Git interface: Compare to parent…
  ///
  /// In en, this message translates to:
  /// **'Compare to parent…'**
  String get gitUiCompareToParent;

  /// Shared Git interface: Committed {arg0} · unsaved editor content is not part of these annotations
  ///
  /// In en, this message translates to:
  /// **'Committed {arg0} · unsaved editor content is not part of these annotations'**
  String gitUiCommittedArg0UnsavedEditorContentIsNotPartOfThese(String arg0);

  /// Shared Git interface: History from {arg0}
  ///
  /// In en, this message translates to:
  /// **'History from {arg0}'**
  String gitUiHistoryFromArg0(String arg0);

  /// Shared Git interface:  · boundary
  ///
  /// In en, this message translates to:
  /// **' · boundary'**
  String get gitUiBoundary;

  /// Shared Git interface: {arg0}  {arg1}
  ///
  /// In en, this message translates to:
  /// **'{arg0}  {arg1}\nOriginal line {arg2}{arg3}'**
  String gitUiArg0Arg1OriginalLineArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  );

  /// Shared Git interface: Previous lines
  ///
  /// In en, this message translates to:
  /// **'Previous lines'**
  String get gitUiPreviousLines;

  /// Shared Git interface: Next lines
  ///
  /// In en, this message translates to:
  /// **'Next lines'**
  String get gitUiNextLines;

  /// Shared Git interface: Explicit application order · destination {arg0}
  ///
  /// In en, this message translates to:
  /// **'Explicit application order · destination {arg0}'**
  String gitUiExplicitApplicationOrderDestinationArg0(String arg0);

  /// Shared Git interface: Add full commit object ID
  ///
  /// In en, this message translates to:
  /// **'Add full commit object ID'**
  String get gitUiAddFullCommitObjectID;

  /// Shared Git interface: Add reviewed commit…
  ///
  /// In en, this message translates to:
  /// **'Add reviewed commit…'**
  String get gitUiAddReviewedCommit;

  /// Shared Git interface: Move earlier
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get gitUiMoveEarlier;

  /// Shared Git interface: Move later
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get gitUiMoveLater;

  /// Shared Git interface: Remove from reviewed sequence
  ///
  /// In en, this message translates to:
  /// **'Remove from reviewed sequence'**
  String get gitUiRemoveFromReviewedSequence;

  /// Shared Git interface: Apply changes without creating commits
  ///
  /// In en, this message translates to:
  /// **'Apply changes without creating commits'**
  String get gitUiApplyChangesWithoutCreatingCommits;

  /// Shared Git interface: Use this explicit mainline parent for merge commits
  ///
  /// In en, this message translates to:
  /// **'Use this explicit mainline parent for merge commits'**
  String get gitUiUseThisExplicitMainlineParentForMergeCommits;

  /// Shared Git interface: Empty or already-applied commits may stop Git for an explicit skip or continuation decision.
  ///
  /// In en, this message translates to:
  /// **'Empty or already-applied commits may stop Git for an explicit skip or continuation decision.'**
  String get gitUiEmptyOrAlreadyAppliedCommitsMayStopGitForAn;

  /// Shared Git interface: Revert in reviewed order
  ///
  /// In en, this message translates to:
  /// **'Revert in reviewed order'**
  String get gitUiRevertInReviewedOrder;

  /// Shared Git interface: Cherry-pick in reviewed order
  ///
  /// In en, this message translates to:
  /// **'Cherry-pick in reviewed order'**
  String get gitUiCherryPickInReviewedOrder;

  /// Shared Git interface: Return to Files
  ///
  /// In en, this message translates to:
  /// **'Return to Files'**
  String get gitUiReturnToFiles;

  /// Shared Git interface: Git
  ///
  /// In en, this message translates to:
  /// **'Git'**
  String get gitUiGit;

  /// Shared Git interface: Commit
  ///
  /// In en, this message translates to:
  /// **'Commit'**
  String get gitUiCommit;

  /// Shared Git interface: Back to Commit
  ///
  /// In en, this message translates to:
  /// **'Back to Commit'**
  String get gitUiBackToCommit;

  /// Shared Git interface: Select a change to review
  ///
  /// In en, this message translates to:
  /// **'Select a change to review'**
  String get gitUiSelectAChangeToReview;

  /// Shared Git interface: Loading branch…
  ///
  /// In en, this message translates to:
  /// **'Loading branch…'**
  String get gitUiLoadingBranch;

  /// Shared Git interface: Branch unavailable
  ///
  /// In en, this message translates to:
  /// **'Branch unavailable'**
  String get gitUiBranchUnavailable;

  /// Shared Git interface: Unborn HEAD
  ///
  /// In en, this message translates to:
  /// **'Unborn HEAD'**
  String get gitUiUnbornHEAD;

  /// Shared Git interface: Detached HEAD · {revision}
  ///
  /// In en, this message translates to:
  /// **'Detached HEAD · {revision}'**
  String gitUiDetachedHEADRevision(String revision);

  /// Shared Git interface: Continue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get gitUiContinueAction;

  /// Shared Git interface: Pick
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get gitUiPick;

  /// Shared Git interface: Reword
  ///
  /// In en, this message translates to:
  /// **'Reword'**
  String get gitUiReword;

  /// Shared Git interface: Edit
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get gitUiEdit;

  /// Shared Git interface: Squash
  ///
  /// In en, this message translates to:
  /// **'Squash'**
  String get gitUiSquash;

  /// Shared Git interface: Fixup
  ///
  /// In en, this message translates to:
  /// **'Fixup'**
  String get gitUiFixup;

  /// Shared Git interface: Drop
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get gitUiDrop;

  /// Shared Git interface: Abort
  ///
  /// In en, this message translates to:
  /// **'Abort'**
  String get gitUiAbort;

  /// Shared Git interface: Skip
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get gitUiSkip;

  /// Shared Git interface: Quit operation
  ///
  /// In en, this message translates to:
  /// **'Quit operation'**
  String get gitUiQuit;

  /// Shared Git interface: Soft
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get gitUiSoft;

  /// Shared Git interface: Mixed
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get gitUiMixed;

  /// Shared Git interface: Hard
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get gitUiHard;

  /// Shared Git interface: Keep
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get gitUiKeep;

  /// Shared Git interface: Create
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get gitUiCreate;

  /// Shared Git interface: Apply stash
  ///
  /// In en, this message translates to:
  /// **'Apply stash'**
  String get gitUiApplyStash;

  /// Shared Git interface: Pop stash
  ///
  /// In en, this message translates to:
  /// **'Pop stash'**
  String get gitUiPopStash;

  /// Shared Git interface: Drop stash
  ///
  /// In en, this message translates to:
  /// **'Drop stash'**
  String get gitUiDropStashAction;

  /// Shared Git interface: Edited result
  ///
  /// In en, this message translates to:
  /// **'Edited result'**
  String get gitUiEditedResult;

  /// Shared Git interface: Left content
  ///
  /// In en, this message translates to:
  /// **'Left content'**
  String get gitUiLeftContent;

  /// Shared Git interface: Right content
  ///
  /// In en, this message translates to:
  /// **'Right content'**
  String get gitUiRightContent;

  /// Shared Git interface: Delete path
  ///
  /// In en, this message translates to:
  /// **'Delete path'**
  String get gitUiDeletePath;

  /// Shared Git interface: Submodule commit
  ///
  /// In en, this message translates to:
  /// **'Submodule commit'**
  String get gitUiSubmoduleCommit;

  /// Shared Git interface: Available content
  ///
  /// In en, this message translates to:
  /// **'Available content'**
  String get gitUiPresentContent;

  /// Shared Git interface: Absent
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get gitUiAbsentContent;

  /// Shared Git interface: Binary content
  ///
  /// In en, this message translates to:
  /// **'Binary content'**
  String get gitUiBinaryContent;

  /// Shared Git interface: Content exceeds the display limit
  ///
  /// In en, this message translates to:
  /// **'Content exceeds the display limit'**
  String get gitUiTooLargeContent;

  /// Shared Git interface: Unavailable content
  ///
  /// In en, this message translates to:
  /// **'Unavailable content'**
  String get gitUiUnavailableContent;

  /// Shared Git interface: Submodule pointer
  ///
  /// In en, this message translates to:
  /// **'Submodule pointer'**
  String get gitUiGitlinkContent;

  /// Shared Git interface: Symbolic link
  ///
  /// In en, this message translates to:
  /// **'Symbolic link'**
  String get gitUiSymlinkContent;

  /// Shared Git interface: No operation
  ///
  /// In en, this message translates to:
  /// **'No operation'**
  String get gitUiNoOperation;

  /// Shared Git interface: Cherry-pick
  ///
  /// In en, this message translates to:
  /// **'Cherry-pick'**
  String get gitUiCherryPickOperation;

  /// Shared Git interface: Revert
  ///
  /// In en, this message translates to:
  /// **'Revert'**
  String get gitUiRevertOperation;

  /// Shared Git interface: Apply patches
  ///
  /// In en, this message translates to:
  /// **'Apply patches'**
  String get gitUiApplyMailboxOperation;

  /// Shared Git interface: Squash merge
  ///
  /// In en, this message translates to:
  /// **'Squash merge'**
  String get gitUiSquashOperation;

  /// Shared Git interface: Unmerged index
  ///
  /// In en, this message translates to:
  /// **'Unmerged index'**
  String get gitUiUnmergedOperation;

  /// Shared Git interface: Waiting for your response
  ///
  /// In en, this message translates to:
  /// **'Waiting for your response'**
  String get gitUiWaitingForPromptPhase;

  /// Shared Git interface: Stopped for review
  ///
  /// In en, this message translates to:
  /// **'Stopped for review'**
  String get gitUiStoppedPhase;

  /// Shared Git interface: Completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get gitUiCompletedPhase;

  /// Shared Git interface: Failed
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get gitUiFailedPhase;

  /// Shared Git interface: Cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get gitUiCancelledPhase;

  /// Shared Git interface: Outcome requires reconciliation
  ///
  /// In en, this message translates to:
  /// **'Outcome requires reconciliation'**
  String get gitUiUncertainPhase;

  /// Shared Git interface: Conflict stage {stage}
  ///
  /// In en, this message translates to:
  /// **'Conflict stage {stage}'**
  String gitUiStageVersion(String stage);

  /// Shared Git interface: Git merge preview
  ///
  /// In en, this message translates to:
  /// **'Git merge preview'**
  String get gitUiGitMergePreview;

  /// Shared Git interface: Working Tree · Git normalized
  ///
  /// In en, this message translates to:
  /// **'Working Tree · Git normalized'**
  String get gitUiNormalizedWorking;

  /// Shared Git interface: {value} percent
  ///
  /// In en, this message translates to:
  /// **'{value} percent'**
  String gitUiPercentValue(String value);

  /// Shared Git interface: {action} {operation}?
  ///
  /// In en, this message translates to:
  /// **'{action} {operation}?'**
  String gitUiOperationActionQuestion(String action, String operation);

  /// Shared Git interface: {action}…
  ///
  /// In en, this message translates to:
  /// **'{action}…'**
  String gitUiOperationActionEllipsis(String action);

  /// Shared Git interface: {position}, {action}, {subject}
  ///
  /// In en, this message translates to:
  /// **'{position}, {action}, {subject}'**
  String gitUiRebaseStepSemantics(
    String position,
    String action,
    String subject,
  );

  /// Shared Git interface: UTF-8 with byte-order mark (BOM)
  ///
  /// In en, this message translates to:
  /// **'UTF-8 with byte-order mark (BOM)'**
  String get gitUiUtf8Bom;

  /// Shared Git interface: UTF-8 without byte-order mark (BOM)
  ///
  /// In en, this message translates to:
  /// **'UTF-8 without byte-order mark (BOM)'**
  String get gitUiUtf8NoBom;

  /// Shared Git interface: This edit adds a UTF-8 byte-order mark (BOM) at the start of the file.
  ///
  /// In en, this message translates to:
  /// **'This edit adds a UTF-8 byte-order mark (BOM) at the start of the file.'**
  String get gitUiAddsBom;

  /// Shared Git interface: This edit removes the UTF-8 byte-order mark (BOM) from the start of the file.
  ///
  /// In en, this message translates to:
  /// **'This edit removes the UTF-8 byte-order mark (BOM) from the start of the file.'**
  String get gitUiRemovesBom;

  /// Shared Git interface: No line terminators
  ///
  /// In en, this message translates to:
  /// **'No line terminators'**
  String get gitUiNoLineTerminators;

  /// Shared Git interface: {format} line endings
  ///
  /// In en, this message translates to:
  /// **'{format} line endings'**
  String gitUiLineEndings(String format);

  /// Shared Git interface: Mixed line endings ({formats})
  ///
  /// In en, this message translates to:
  /// **'Mixed line endings ({formats})'**
  String gitUiMixedLineEndings(String formats);

  /// Shared Git interface: {format} · no final LF
  ///
  /// In en, this message translates to:
  /// **'{format} · no final LF'**
  String gitUiNoFinalLf(String format);

  /// Shared Git interface: Line ending format changes from {before} to {after}. Clipboard text can use different line endings from the original file.
  ///
  /// In en, this message translates to:
  /// **'Line ending format changes from {before} to {after}. Clipboard text can use different line endings from the original file.'**
  String gitUiLineEndingChange(String before, String after);

  /// Shared Git interface: Git operation failed. Review the diagnostics below.
  ///
  /// In en, this message translates to:
  /// **'Git operation failed. Review the diagnostics below.'**
  String get gitUiGitFailure;

  /// Shared Git interface: abort
  ///
  /// In en, this message translates to:
  /// **'abort'**
  String get gitUiAbortInline;

  /// Shared Git interface: skip
  ///
  /// In en, this message translates to:
  /// **'skip'**
  String get gitUiSkipInline;

  /// Shared Git interface: quit
  ///
  /// In en, this message translates to:
  /// **'quit'**
  String get gitUiQuitInline;

  /// Shared Git interface: merge
  ///
  /// In en, this message translates to:
  /// **'merge'**
  String get gitUiMergeInline;

  /// Shared Git interface: rebase
  ///
  /// In en, this message translates to:
  /// **'rebase'**
  String get gitUiRebaseInline;

  /// Shared Git interface: cherry-pick
  ///
  /// In en, this message translates to:
  /// **'cherry-pick'**
  String get gitUiCherryPickInline;

  /// Shared Git interface: revert
  ///
  /// In en, this message translates to:
  /// **'revert'**
  String get gitUiRevertInline;

  /// Shared Git interface: applyMailbox
  ///
  /// In en, this message translates to:
  /// **'applyMailbox'**
  String get gitUiApplyMailboxInline;

  /// Shared Git interface: squash
  ///
  /// In en, this message translates to:
  /// **'squash'**
  String get gitUiSquashInline;

  /// Shared Git interface: unmerged
  ///
  /// In en, this message translates to:
  /// **'unmerged'**
  String get gitUiUnmergedInline;

  /// Application Git integration: Fetch
  ///
  /// In en, this message translates to:
  /// **'Fetch'**
  String get gitHostFetch;

  /// Application Git integration: Refresh Git status
  ///
  /// In en, this message translates to:
  /// **'Refresh Git status'**
  String get gitHostRefreshGitStatus;

  /// Application Git integration: Commit staged
  ///
  /// In en, this message translates to:
  /// **'Commit staged'**
  String get gitHostCommitStaged;

  /// Application Git integration: Git branches
  ///
  /// In en, this message translates to:
  /// **'Git branches'**
  String get gitHostGitBranches;

  /// Application Git integration: Review push
  ///
  /// In en, this message translates to:
  /// **'Review push'**
  String get gitHostReviewPush;

  /// Application Git integration: Git
  ///
  /// In en, this message translates to:
  /// **'Git'**
  String get gitHostGit;

  /// Application Git integration: Git operations apply to this entire repository and may execute its configured hooks, filters, credential and signing tools.
  ///
  /// In en, this message translates to:
  /// **'Git operations apply to this entire repository and may execute its configured hooks, filters, credential and signing tools.'**
  String get gitHostGitOperationsApplyToThisEntireRepositoryAndMay;

  /// Application Git integration: Content unavailable
  ///
  /// In en, this message translates to:
  /// **'Content unavailable'**
  String get gitHostContentUnavailable;

  /// Application Git integration: Initialize repository
  ///
  /// In en, this message translates to:
  /// **'Initialize repository'**
  String get gitHostInitializeRepository;

  /// Application Git integration: Clone repository
  ///
  /// In en, this message translates to:
  /// **'Clone repository'**
  String get gitHostCloneRepository;

  /// Application Git integration: Initialize here…
  ///
  /// In en, this message translates to:
  /// **'Initialize here…'**
  String get gitHostInitializeHere;

  /// Application Git integration: Clone repository…
  ///
  /// In en, this message translates to:
  /// **'Clone repository…'**
  String get gitHostCloneRepository2;

  /// Application Git integration: Git Log
  ///
  /// In en, this message translates to:
  /// **'Git Log'**
  String get gitHostGitLog;

  /// Shared Git interface: (absent)
  ///
  /// In en, this message translates to:
  /// **'(absent)'**
  String get gitUiAbsentPlaceholder;

  /// Shared Git interface: unborn
  ///
  /// In en, this message translates to:
  /// **'unborn'**
  String get gitUiUnborn;

  /// Shared Git interface: Rebased history · {revision}
  ///
  /// In en, this message translates to:
  /// **'Rebased history · {revision}'**
  String gitUiRebasedHistoryRevision(String revision);

  /// Shared Git interface: Current history · {revision}
  ///
  /// In en, this message translates to:
  /// **'Current history · {revision}'**
  String gitUiCurrentHistoryRevision(String revision);

  /// Shared Git interface: Replayed commit · {revision}
  ///
  /// In en, this message translates to:
  /// **'Replayed commit · {revision}'**
  String gitUiReplayedCommitRevision(String revision);

  /// Shared Git interface: Incoming content · {revision}
  ///
  /// In en, this message translates to:
  /// **'Incoming content · {revision}'**
  String gitUiIncomingContentRevision(String revision);

  /// Shared Git interface: Content conflict
  ///
  /// In en, this message translates to:
  /// **'Content conflict'**
  String get gitUiContentConflict;

  /// Shared Git interface: Submodule conflict
  ///
  /// In en, this message translates to:
  /// **'Submodule conflict'**
  String get gitUiSubmoduleConflict;

  /// Shared Git interface: Symbolic-link conflict
  ///
  /// In en, this message translates to:
  /// **'Symbolic-link conflict'**
  String get gitUiSymlinkConflict;

  /// Shared Git interface: Added on both sides
  ///
  /// In en, this message translates to:
  /// **'Added on both sides'**
  String get gitUiAddAddConflict;

  /// Shared Git interface: Modified/deleted or renamed/deleted
  ///
  /// In en, this message translates to:
  /// **'Modified/deleted or renamed/deleted'**
  String get gitUiModifyDeleteConflict;

  /// Shared Git interface: {path} · {kind}
  ///
  /// In en, this message translates to:
  /// **'{path} · {kind}'**
  String gitUiConflictIdentity(String path, String kind);

  /// Shared Git interface: Discard unsaved index draft?
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved index draft?'**
  String get gitUiDiscardUnsavedIndexDraft;

  /// Shared Git interface: Closing the index editor discards only its draft. The index and working file remain unchanged.
  ///
  /// In en, this message translates to:
  /// **'Closing the index editor discards only its draft. The index and working file remain unchanged.'**
  String get gitUiClosingTheIndexEditorDiscardsOnlyItsDraft;

  /// Shared Git interface: Discard index draft
  ///
  /// In en, this message translates to:
  /// **'Discard index draft'**
  String get gitUiDiscardIndexDraft;

  /// Shared Git interface: Discard unsaved conflict result?
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved conflict result?'**
  String get gitUiDiscardUnsavedConflictDraft;

  /// Shared Git interface: Closing the conflict editor discards only its unsaved result draft. Saved working content and the index remain unchanged.
  ///
  /// In en, this message translates to:
  /// **'Closing the conflict editor discards only its unsaved result draft. Saved working content and the index remain unchanged.'**
  String get gitUiClosingTheConflictEditorDiscardsOnlyItsDraft;

  /// Shared Git interface: Discard conflict draft
  ///
  /// In en, this message translates to:
  /// **'Discard conflict draft'**
  String get gitUiDiscardConflictDraft;

  /// Shared Git interface: Open current file
  ///
  /// In en, this message translates to:
  /// **'Open current file'**
  String get gitUiOpenCurrentFile;

  /// Shared Git interface: Previous search match
  ///
  /// In en, this message translates to:
  /// **'Previous search match'**
  String get gitUiPreviousSearchMatch;

  /// Shared Git interface: Next search match
  ///
  /// In en, this message translates to:
  /// **'Next search match'**
  String get gitUiNextSearchMatch;

  /// Shared Git interface: {current} of {count} matches
  ///
  /// In en, this message translates to:
  /// **'{current} of {count} matches'**
  String gitUiSearchMatchPosition(String current, String count);

  /// Shared Git interface: Showing the first {count} matches. Refine the search to review more.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {count} matches. Refine the search to review more.'**
  String gitUiSearchResultsLimited(String count);

  /// Shared Git interface: Reveal revision without filters
  ///
  /// In en, this message translates to:
  /// **'Reveal revision without filters'**
  String get gitUiRevealRevisionWithoutFilters;

  /// Shared Git interface: Restore history filters
  ///
  /// In en, this message translates to:
  /// **'Restore history filters'**
  String get gitUiRestoreHistoryFilters;

  /// Shared Git interface: Show All Affected Files
  ///
  /// In en, this message translates to:
  /// **'Show All Affected Files'**
  String get gitUiShowAllAffectedFiles;

  /// Shared Git interface: Graph lanes
  ///
  /// In en, this message translates to:
  /// **'Graph lanes'**
  String get gitUiGraphLanes;

  /// Shared Git interface: Rebase {arg0} onto {arg1}
  ///
  /// In en, this message translates to:
  /// **'Rebase {arg0} onto {arg1}'**
  String gitUiRebaseArg0OntoArg1(String arg0, String arg1);

  /// Shared Git interface: Changed line
  ///
  /// In en, this message translates to:
  /// **'Changed line'**
  String get gitUiChangedLine;

  /// Shared Git interface: Copy HEAD region into index draft
  ///
  /// In en, this message translates to:
  /// **'Copy HEAD region into index draft'**
  String get gitUiCopyHeadRegionIntoIndexDraft;

  /// Shared Git interface: Copy working region into index draft
  ///
  /// In en, this message translates to:
  /// **'Copy working region into index draft'**
  String get gitUiCopyWorkingRegionIntoIndexDraft;

  /// Shared Git interface: Updating conflict regions
  ///
  /// In en, this message translates to:
  /// **'Updating conflict regions'**
  String get gitUiUpdatingConflictRegions;

  /// Shared Git interface: Result regions with conflict markers: {count}
  ///
  /// In en, this message translates to:
  /// **'Result regions with conflict markers: {count}'**
  String gitUiRemainingConflictMarkers(String count);

  /// Shared Git interface: Ignore left suggestion
  ///
  /// In en, this message translates to:
  /// **'Ignore left suggestion'**
  String get gitUiIgnoreLeftRegion;

  /// Shared Git interface: Ignore right suggestion
  ///
  /// In en, this message translates to:
  /// **'Ignore right suggestion'**
  String get gitUiIgnoreRightRegion;

  /// Shared Git interface: The submitted draft was written to the index. Newer text is still in this editor. Reload and review the current versions before applying it.
  ///
  /// In en, this message translates to:
  /// **'The submitted draft was written to the index. Newer text is still in this editor. Reload and review the current versions before applying it.'**
  String get gitUiIndexAppliedNewerDraftPreserved;

  /// Shared Git interface: The submitted result was saved. Your newer result draft is still unsaved.
  ///
  /// In en, this message translates to:
  /// **'The submitted result was saved. Your newer result draft is still unsaved.'**
  String get gitUiNewerConflictDraftRetained;

  /// Shared Git interface: No file history is available for this path and revision.
  ///
  /// In en, this message translates to:
  /// **'No file history is available for this path and revision.'**
  String get gitUiNoFileHistoryForThisPathAndRevision;

  /// Shared Git interface: Review saved index and keep draft
  ///
  /// In en, this message translates to:
  /// **'Review saved index and keep draft'**
  String get gitUiReviewSavedIndexAndKeepDraft;

  /// Shared Git interface: The saved index or its sources changed. The newer draft is retained; review those changes separately before applying it.
  ///
  /// In en, this message translates to:
  /// **'The saved index or its sources changed. The newer draft is retained; review those changes separately before applying it.'**
  String get gitUiIndexSourcesChangedSinceApply;

  /// Shared Git interface: Review saved message
  ///
  /// In en, this message translates to:
  /// **'Review saved message'**
  String get gitUiReviewSavedMessage;

  /// Shared Git interface: Saved message
  ///
  /// In en, this message translates to:
  /// **'Saved message'**
  String get gitUiSavedMessage;

  /// Shared Git interface: Keep this message
  ///
  /// In en, this message translates to:
  /// **'Keep this message'**
  String get gitUiKeepThisMessage;

  /// Shared Git interface: Use saved message
  ///
  /// In en, this message translates to:
  /// **'Use saved message'**
  String get gitUiUseSavedMessage;

  /// Shared Git interface: This message changed in another window. Review the saved message before replacing it.
  ///
  /// In en, this message translates to:
  /// **'This message changed in another window. Review the saved message before replacing it.'**
  String get gitUiCommitDraftChangedInAnotherWindow;

  /// Shared Git interface: Discard unsaved commit messages?
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved commit messages?'**
  String get gitUiDiscardUnsavedCommitMessages;

  /// Shared Git interface: Messages that could not be saved are still in this window. Discarding leaves the saved versions unchanged.
  ///
  /// In en, this message translates to:
  /// **'Messages that could not be saved are still in this window. Discarding leaves the saved versions unchanged.'**
  String get gitUiMessagesCouldNotBeSavedStayInThisWindow;

  /// Shared Git interface: Discard messages
  ///
  /// In en, this message translates to:
  /// **'Discard messages'**
  String get gitUiDiscardCommitMessages;

  /// Shared Git interface: Remove filter
  ///
  /// In en, this message translates to:
  /// **'Remove filter'**
  String get gitUiRemoveFilter;

  /// Shared Git interface: No commits yet
  ///
  /// In en, this message translates to:
  /// **'No commits yet'**
  String get gitUiNoCommitsYet;

  /// Shared Git interface: The native menu service is unavailable. Try again.
  ///
  /// In en, this message translates to:
  /// **'The native menu service is unavailable. Try again.'**
  String get gitUiNativeMenuUnavailable;

  /// BusyMark only attaches Git at the opened working-tree root.
  ///
  /// In en, this message translates to:
  /// **'Open the repository’s working-tree root to use Git in this workspace.'**
  String get gitWorkspaceRootRequired;

  /// Accessible explanation of locally cached tracking; never implies an automatic fetch.
  ///
  /// In en, this message translates to:
  /// **'{upstream} · {ahead} ahead, {behind} behind. Locally known remote-tracking information; not a live server check.'**
  String gitLocalTrackingDescription(
    String upstream,
    String ahead,
    String behind,
  );

  /// Shared Git interface: Committer
  ///
  /// In en, this message translates to:
  /// **'Committer'**
  String get gitUiCommitter;

  /// Shared Git interface: Stage selected lines
  ///
  /// In en, this message translates to:
  /// **'Stage selected lines'**
  String get gitUiStageSelectedLines;

  /// Shared Git interface: Unstage selected lines
  ///
  /// In en, this message translates to:
  /// **'Unstage selected lines'**
  String get gitUiUnstageSelectedLines;

  /// Shared Git interface: Edit Index in Three-Way View…
  ///
  /// In en, this message translates to:
  /// **'Edit Index in Three-Way View…'**
  String get gitUiEditIndexInThreeWayView;

  /// Shared Git interface: View commit details…
  ///
  /// In en, this message translates to:
  /// **'View commit details…'**
  String get gitUiViewCommitDetails;

  /// Shared Git interface: Copy commit hash
  ///
  /// In en, this message translates to:
  /// **'Copy commit hash'**
  String get gitUiCopyCommitHash;

  /// Shared Git interface: Commit hash
  ///
  /// In en, this message translates to:
  /// **'Commit hash'**
  String get gitUiCommitHash;

  /// Shared Git interface: References
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get gitUiCommitReferences;

  /// Shared Git interface: Copy commit message
  ///
  /// In en, this message translates to:
  /// **'Copy commit message'**
  String get gitUiCopyCommitMessage;

  /// Shared Git interface: Select commit
  ///
  /// In en, this message translates to:
  /// **'Select commit'**
  String get gitUiSelectAnotherCommit;

  /// Shared Git interface: Git Log
  ///
  /// In en, this message translates to:
  /// **'Git Log'**
  String get gitUiGitLog;

  /// Shared Git interface: Git operations require workspace trust.
  ///
  /// In en, this message translates to:
  /// **'Git operations require workspace trust.'**
  String get gitUiOperationsRequireTrust;

  /// Shared Git interface: Trust workspace
  ///
  /// In en, this message translates to:
  /// **'Trust workspace'**
  String get gitUiTrustWorkspace;

  /// Shared Git interface: Close other tabs
  ///
  /// In en, this message translates to:
  /// **'Close other tabs'**
  String get gitUiCloseOtherTabs;

  /// Shared Git interface: Close all tabs
  ///
  /// In en, this message translates to:
  /// **'Close all tabs'**
  String get gitUiCloseAllTabs;

  /// Shared Git interface: Unchanged
  ///
  /// In en, this message translates to:
  /// **'Unchanged'**
  String get gitUiFileUnchanged;

  /// Shared Git interface: Added
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get gitUiFileAdded;

  /// Shared Git interface: Modified
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get gitUiFileModified;

  /// Shared Git interface: Deleted
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get gitUiFileDeleted;

  /// Shared Git interface: Renamed
  ///
  /// In en, this message translates to:
  /// **'Renamed'**
  String get gitUiFileRenamed;

  /// Shared Git interface: Copied
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get gitUiFileCopied;

  /// Shared Git interface: Conflicted
  ///
  /// In en, this message translates to:
  /// **'Conflicted'**
  String get gitUiFileConflicted;

  /// Shared Git interface: Ignored
  ///
  /// In en, this message translates to:
  /// **'Ignored'**
  String get gitUiFileIgnored;

  /// Shared Git interface: Type changed
  ///
  /// In en, this message translates to:
  /// **'Type changed'**
  String get gitUiFileTypeChanged;

  /// Shared Git interface: {status}, staged
  ///
  /// In en, this message translates to:
  /// **'{status}, staged'**
  String gitUiFileStatusStaged(String status);

  /// Shared Git interface: {status}, unstaged
  ///
  /// In en, this message translates to:
  /// **'{status}, unstaged'**
  String gitUiFileStatusUnstaged(String status);

  /// Shared Git interface: {status} in this commit
  ///
  /// In en, this message translates to:
  /// **'{status} in this commit'**
  String gitUiFileStatusHistorical(String status);

  /// Shared Git interface: Select branch
  ///
  /// In en, this message translates to:
  /// **'Select branch'**
  String get gitUiSelectAnotherBranch;

  /// Native sidebar presentation: Select instance
  ///
  /// In en, this message translates to:
  /// **'Select instance'**
  String get selectInstance;

  /// Native sidebar presentation: Scope
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get referenceScope;

  /// Native sidebar presentation: No active document
  ///
  /// In en, this message translates to:
  /// **'No active document'**
  String get referenceNoActiveDocument;

  /// Native sidebar presentation: No references found
  ///
  /// In en, this message translates to:
  /// **'No references found'**
  String get referenceNoResults;

  /// Shared Git interface: Git changes: {immediate} directly in this directory, {descendant} in nested directories; {deleted} deleted. Review paths in Git Changes.
  ///
  /// In en, this message translates to:
  /// **'Git changes: {immediate} directly in this directory, {descendant} in nested directories; {deleted} deleted. Review paths in Git Changes.'**
  String gitUiDirectoryChanges(
    String immediate,
    String descendant,
    String deleted,
  );

  /// Shared Git interface: Hide sidebar panel
  ///
  /// In en, this message translates to:
  /// **'Hide sidebar panel'**
  String get gitUiHideSidebarPanel;

  /// Shared Git interface: Show sidebar panel
  ///
  /// In en, this message translates to:
  /// **'Show sidebar panel'**
  String get gitUiShowSidebarPanel;

  /// No description provided for @audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audio;

  /// No description provided for @audioRemotePermission.
  ///
  /// In en, this message translates to:
  /// **'Allow remote audio?'**
  String get audioRemotePermission;

  /// No description provided for @audioAllowForDocument.
  ///
  /// In en, this message translates to:
  /// **'Allow in this document'**
  String get audioAllowForDocument;

  /// No description provided for @audioRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry audio'**
  String get audioRetry;

  /// No description provided for @audioPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get audioPause;

  /// No description provided for @audioPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get audioPlay;

  /// No description provided for @audioPlaybackFailure.
  ///
  /// In en, this message translates to:
  /// **'Audio could not be played. Check the file, connection, or codec and retry.'**
  String get audioPlaybackFailure;

  /// No description provided for @audioPosition.
  ///
  /// In en, this message translates to:
  /// **'Playback position'**
  String get audioPosition;

  /// No description provided for @audioUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get audioUnmute;

  /// No description provided for @audioMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get audioMute;

  /// No description provided for @audioVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get audioVolume;

  /// No description provided for @audioPlaybackRate.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get audioPlaybackRate;

  /// No description provided for @audioLoop.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get audioLoop;

  /// No description provided for @insertAudio.
  ///
  /// In en, this message translates to:
  /// **'Insert audio'**
  String get insertAudio;

  /// No description provided for @audioFile.
  ///
  /// In en, this message translates to:
  /// **'Choose audio file'**
  String get audioFile;

  /// No description provided for @audioUrl.
  ///
  /// In en, this message translates to:
  /// **'HTTPS audio URL'**
  String get audioUrl;

  /// No description provided for @audioStaleTarget.
  ///
  /// In en, this message translates to:
  /// **'The original document changed. The audio was not inserted.'**
  String get audioStaleTarget;

  /// No description provided for @audioMarkup.
  ///
  /// In en, this message translates to:
  /// **'HTML audio markup'**
  String get audioMarkup;

  /// No description provided for @speech.
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get speech;

  /// No description provided for @readAloud.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get readAloud;

  /// No description provided for @speechProvider.
  ///
  /// In en, this message translates to:
  /// **'Speech provider'**
  String get speechProvider;

  /// No description provided for @speechSystem.
  ///
  /// In en, this message translates to:
  /// **'System speech'**
  String get speechSystem;

  /// No description provided for @speechModel.
  ///
  /// In en, this message translates to:
  /// **'Speech model'**
  String get speechModel;

  /// No description provided for @speechVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get speechVoice;

  /// No description provided for @speechLanguage.
  ///
  /// In en, this message translates to:
  /// **'Speech language'**
  String get speechLanguage;

  /// No description provided for @speechSpeed.
  ///
  /// In en, this message translates to:
  /// **'Synthesis speed'**
  String get speechSpeed;

  /// No description provided for @speechPitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get speechPitch;

  /// No description provided for @speechRefresh.
  ///
  /// In en, this message translates to:
  /// **'Discover engines and voices'**
  String get speechRefresh;

  /// No description provided for @speechCredentialStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not access the secure credential service.'**
  String get speechCredentialStoreUnavailable;

  /// No description provided for @speechCredentialKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid speech API key.'**
  String get speechCredentialKeyInvalid;

  /// No description provided for @speechCredentialKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'Save a valid provider API key in Speech Settings before requesting speech.'**
  String get speechCredentialKeyRequired;

  /// No description provided for @speechScope.
  ///
  /// In en, this message translates to:
  /// **'Narration scope'**
  String get speechScope;

  /// No description provided for @speechSelection.
  ///
  /// In en, this message translates to:
  /// **'Selection'**
  String get speechSelection;

  /// No description provided for @speechBlock.
  ///
  /// In en, this message translates to:
  /// **'Current block'**
  String get speechBlock;

  /// No description provided for @speechSection.
  ///
  /// In en, this message translates to:
  /// **'Current section'**
  String get speechSection;

  /// No description provided for @speechDocument.
  ///
  /// In en, this message translates to:
  /// **'Whole document'**
  String get speechDocument;

  /// No description provided for @speechOmissions.
  ///
  /// In en, this message translates to:
  /// **'Omitted content'**
  String get speechOmissions;

  /// No description provided for @speechNoText.
  ///
  /// In en, this message translates to:
  /// **'There is no narratable text in this scope.'**
  String get speechNoText;

  /// No description provided for @speechCloudConsent.
  ///
  /// In en, this message translates to:
  /// **'The displayed text is sent to the selected cloud provider. Charges may apply even if you cancel.'**
  String get speechCloudConsent;

  /// No description provided for @speechSample.
  ///
  /// In en, this message translates to:
  /// **'Generate voice sample'**
  String get speechSample;

  /// No description provided for @speechSampleText.
  ///
  /// In en, this message translates to:
  /// **'This is a short BusyMark voice sample. The reading speed and voice come from the selected speech settings.'**
  String get speechSampleText;

  /// No description provided for @speechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The selected speech engine is unavailable.'**
  String get speechUnavailable;

  /// No description provided for @speechSynthesizing.
  ///
  /// In en, this message translates to:
  /// **'Synthesizing audio'**
  String get speechSynthesizing;

  /// No description provided for @speechSaveAudio.
  ///
  /// In en, this message translates to:
  /// **'Save audio'**
  String get speechSaveAudio;

  /// No description provided for @speechGenerated.
  ///
  /// In en, this message translates to:
  /// **'Synthesized narration'**
  String get speechGenerated;

  /// No description provided for @speechHeadings.
  ///
  /// In en, this message translates to:
  /// **'Read headings'**
  String get speechHeadings;

  /// No description provided for @speechCodeBlocks.
  ///
  /// In en, this message translates to:
  /// **'Read code blocks'**
  String get speechCodeBlocks;

  /// No description provided for @speechInlineCode.
  ///
  /// In en, this message translates to:
  /// **'Read inline code'**
  String get speechInlineCode;

  /// No description provided for @speechTables.
  ///
  /// In en, this message translates to:
  /// **'Read tables'**
  String get speechTables;

  /// No description provided for @speechQuotes.
  ///
  /// In en, this message translates to:
  /// **'Read quotations'**
  String get speechQuotes;

  /// No description provided for @speechImages.
  ///
  /// In en, this message translates to:
  /// **'Read image descriptions'**
  String get speechImages;

  /// No description provided for @speechFootnotes.
  ///
  /// In en, this message translates to:
  /// **'Read footnotes'**
  String get speechFootnotes;

  /// No description provided for @speechLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get speechLinks;

  /// No description provided for @speechLinksLabel.
  ///
  /// In en, this message translates to:
  /// **'Read labels'**
  String get speechLinksLabel;

  /// No description provided for @speechLinksUrl.
  ///
  /// In en, this message translates to:
  /// **'Read labels and URLs'**
  String get speechLinksUrl;

  /// No description provided for @speechLinksSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip links'**
  String get speechLinksSkip;

  /// No description provided for @speechBlockPause.
  ///
  /// In en, this message translates to:
  /// **'Paragraph pause in milliseconds'**
  String get speechBlockPause;

  /// No description provided for @speechSectionPause.
  ///
  /// In en, this message translates to:
  /// **'Heading pause in milliseconds'**
  String get speechSectionPause;

  /// No description provided for @speechFilename.
  ///
  /// In en, this message translates to:
  /// **'Generated audio filename'**
  String get speechFilename;

  /// No description provided for @speechWav.
  ///
  /// In en, this message translates to:
  /// **'WAV audio'**
  String get speechWav;

  /// No description provided for @speechCancelJob.
  ///
  /// In en, this message translates to:
  /// **'Cancel synthesis'**
  String get speechCancelJob;

  /// No description provided for @speechStop.
  ///
  /// In en, this message translates to:
  /// **'Stop narration'**
  String get speechStop;

  /// No description provided for @speechUnknownLocality.
  ///
  /// In en, this message translates to:
  /// **'The selected system voice may use a network service. Allow it to read the displayed text?'**
  String get speechUnknownLocality;

  /// No description provided for @speechLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Local speech'**
  String get speechLocalOnly;

  /// No description provided for @speechCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud speech'**
  String get speechCloud;

  /// No description provided for @speechStyle.
  ///
  /// In en, this message translates to:
  /// **'Voice style'**
  String get speechStyle;

  /// No description provided for @speechPiperModel.
  ///
  /// In en, this message translates to:
  /// **'Piper voice model (.onnx)'**
  String get speechPiperModel;

  /// No description provided for @speechPiperImport.
  ///
  /// In en, this message translates to:
  /// **'Choose Piper model'**
  String get speechPiperImport;

  /// No description provided for @speechAudioReady.
  ///
  /// In en, this message translates to:
  /// **'Audio is ready for playback or saving.'**
  String get speechAudioReady;

  /// No description provided for @speechReadComplete.
  ///
  /// In en, this message translates to:
  /// **'Narration finished.'**
  String get speechReadComplete;

  /// No description provided for @speechProgress.
  ///
  /// In en, this message translates to:
  /// **'Synthesis progress'**
  String get speechProgress;

  /// No description provided for @speechTaskDone.
  ///
  /// In en, this message translates to:
  /// **'Completed task.'**
  String get speechTaskDone;

  /// No description provided for @speechTaskOpen.
  ///
  /// In en, this message translates to:
  /// **'Incomplete task.'**
  String get speechTaskOpen;

  /// No description provided for @speechMathOmitted.
  ///
  /// In en, this message translates to:
  /// **'Mathematics'**
  String get speechMathOmitted;

  /// No description provided for @speechMediaOmitted.
  ///
  /// In en, this message translates to:
  /// **'Existing media'**
  String get speechMediaOmitted;

  /// No description provided for @speechHiddenOmitted.
  ///
  /// In en, this message translates to:
  /// **'Hidden or unsupported content'**
  String get speechHiddenOmitted;

  /// No description provided for @speechSelectionUnmapped.
  ///
  /// In en, this message translates to:
  /// **'Some selected text could not be mapped safely.'**
  String get speechSelectionUnmapped;

  /// No description provided for @resourceInstalledSize.
  ///
  /// In en, this message translates to:
  /// **'Installed · {size}'**
  String resourceInstalledSize(String size);

  /// No description provided for @resourceUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get resourceUpdate;

  /// No description provided for @resourceRepair.
  ///
  /// In en, this message translates to:
  /// **'Reinstall'**
  String get resourceRepair;

  /// No description provided for @resourceIncompatible.
  ///
  /// In en, this message translates to:
  /// **'Invalid or incompatible installation'**
  String get resourceIncompatible;

  /// No description provided for @resourceLicenseAndSource.
  ///
  /// In en, this message translates to:
  /// **'License and source'**
  String get resourceLicenseAndSource;

  /// No description provided for @speechPiperInstall.
  ///
  /// In en, this message translates to:
  /// **'Install a Piper voice'**
  String get speechPiperInstall;

  /// No description provided for @speechPreviousSegment.
  ///
  /// In en, this message translates to:
  /// **'Previous segment'**
  String get speechPreviousSegment;

  /// No description provided for @speechNextSegment.
  ///
  /// In en, this message translates to:
  /// **'Next segment'**
  String get speechNextSegment;

  /// No description provided for @diagnosticMarkdownAudioInvalidStructure.
  ///
  /// In en, this message translates to:
  /// **'Check that the audio tag has a closing tag and that each source is a direct child of audio.'**
  String get diagnosticMarkdownAudioInvalidStructure;

  /// No description provided for @diagnosticMarkdownAudioInvalidAttribute.
  ///
  /// In en, this message translates to:
  /// **'Check the audio attribute value. Preload accepts none, metadata or auto. Crossorigin accepts anonymous or use-credentials.'**
  String get diagnosticMarkdownAudioInvalidAttribute;

  /// No description provided for @diagnosticWritersideAudioUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Writerside does not support interactive audio markup. Put the recording in the resources directory and add a resource link.'**
  String get diagnosticWritersideAudioUnsupported;

  /// No description provided for @audioChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose Audio File'**
  String get audioChooseFile;

  /// No description provided for @audioNoteAttachment.
  ///
  /// In en, this message translates to:
  /// **'The audio file will be added as a note attachment.'**
  String get audioNoteAttachment;

  /// No description provided for @audioFilePermission.
  ///
  /// In en, this message translates to:
  /// **'Allow access to this audio file'**
  String get audioFilePermission;

  /// No description provided for @audioInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid HTTPS URL without credentials.'**
  String get audioInvalidUrl;

  /// No description provided for @audioInvalidMarkup.
  ///
  /// In en, this message translates to:
  /// **'Enter one complete HTML audio element.'**
  String get audioInvalidMarkup;

  /// No description provided for @audioCannotResolve.
  ///
  /// In en, this message translates to:
  /// **'This audio file is outside the document’s allowed folder or is unavailable.'**
  String get audioCannotResolve;

  /// No description provided for @audioExternalOpen.
  ///
  /// In en, this message translates to:
  /// **'Open audio externally'**
  String get audioExternalOpen;

  /// No description provided for @audioShowFolder.
  ///
  /// In en, this message translates to:
  /// **'Show in Folder'**
  String get audioShowFolder;

  /// No description provided for @audioRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove audio'**
  String get audioRemove;

  /// No description provided for @speechProviderPricing.
  ///
  /// In en, this message translates to:
  /// **'Provider pricing'**
  String get speechProviderPricing;

  /// No description provided for @speechBillingUncertain.
  ///
  /// In en, this message translates to:
  /// **'The previous request may have incurred charges. Check provider usage before deciding whether to retry.'**
  String get speechBillingUncertain;

  /// No description provided for @speechNoUsage.
  ///
  /// In en, this message translates to:
  /// **'The provider supplied no complete usage count.'**
  String get speechNoUsage;

  /// No description provided for @speechReportedUsage.
  ///
  /// In en, this message translates to:
  /// **'Provider-reported usage'**
  String get speechReportedUsage;

  /// No description provided for @speechInputCharacters.
  ///
  /// In en, this message translates to:
  /// **'{count} input characters'**
  String speechInputCharacters(int count);

  /// No description provided for @speechInputTokens.
  ///
  /// In en, this message translates to:
  /// **'{count} input tokens'**
  String speechInputTokens(int count);

  /// No description provided for @speechOutputTokens.
  ///
  /// In en, this message translates to:
  /// **'{count} output tokens'**
  String speechOutputTokens(int count);

  /// No description provided for @audioOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get audioOptions;

  /// No description provided for @apiKeyChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking API key…'**
  String get apiKeyChecking;

  /// No description provided for @apiKeyNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'API key not configured'**
  String get apiKeyNotConfigured;

  /// No description provided for @apiKeyConfigured.
  ///
  /// In en, this message translates to:
  /// **'API key configured'**
  String get apiKeyConfigured;

  /// No description provided for @apiKeyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to access saved API key'**
  String get apiKeyUnavailable;

  /// No description provided for @apiKeyShared.
  ///
  /// In en, this message translates to:
  /// **'AI and Speech use this same API key.'**
  String get apiKeyShared;

  /// No description provided for @apiKeySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not save the API key securely.'**
  String get apiKeySaveFailed;

  /// No description provided for @apiKeyRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'BusyMark could not remove the saved API key.'**
  String get apiKeyRemoveFailed;

  /// No description provided for @aiOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open AI Settings'**
  String get aiOpenSettings;

  /// No description provided for @aiSharedContentPreview.
  ///
  /// In en, this message translates to:
  /// **'Content to modify and share with AI'**
  String get aiSharedContentPreview;

  /// No description provided for @aiInstructionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use no more than {max} characters for the instruction.'**
  String aiInstructionTooLong(int max);

  /// No description provided for @speechNarrationPreview.
  ///
  /// In en, this message translates to:
  /// **'Narration preview'**
  String get speechNarrationPreview;

  /// No description provided for @speechProviderNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This speech provider is not configured.'**
  String get speechProviderNotConfigured;

  /// No description provided for @openSpeechSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Speech Settings'**
  String get openSpeechSettings;

  /// No description provided for @speechModelDiscoveryIssue.
  ///
  /// In en, this message translates to:
  /// **'Model discovery failed: {reason}'**
  String speechModelDiscoveryIssue(String reason);

  /// No description provided for @speechVoiceDiscoveryIssue.
  ///
  /// In en, this message translates to:
  /// **'Voice discovery failed: {reason}'**
  String speechVoiceDiscoveryIssue(String reason);

  /// No description provided for @speechDiscoveryNoModels.
  ///
  /// In en, this message translates to:
  /// **'No compatible speech models were found.'**
  String get speechDiscoveryNoModels;

  /// No description provided for @speechDiscoveryNoVoices.
  ///
  /// In en, this message translates to:
  /// **'No voices are available.'**
  String get speechDiscoveryNoVoices;

  /// No description provided for @speechDiscoveryInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The provider returned an invalid discovery response.'**
  String get speechDiscoveryInvalidResponse;

  /// No description provided for @speechDiscoveryPagination.
  ///
  /// In en, this message translates to:
  /// **'The provider returned invalid pagination information.'**
  String get speechDiscoveryPagination;

  /// No description provided for @speechDiscoveryTimeout.
  ///
  /// In en, this message translates to:
  /// **'Discovery timed out.'**
  String get speechDiscoveryTimeout;

  /// No description provided for @speechDiscoveryCredentialRejected.
  ///
  /// In en, this message translates to:
  /// **'The provider rejected the API key.'**
  String get speechDiscoveryCredentialRejected;

  /// No description provided for @speechDiscoveryRateLimit.
  ///
  /// In en, this message translates to:
  /// **'The provider rate limit or quota was reached.'**
  String get speechDiscoveryRateLimit;

  /// No description provided for @speechDiscoveryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The provider is currently unavailable.'**
  String get speechDiscoveryUnavailable;

  /// No description provided for @speechDiscoveryResponseTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The discovery response exceeded the size limit.'**
  String get speechDiscoveryResponseTooLarge;

  /// No description provided for @speechProviderChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking speech provider…'**
  String get speechProviderChecking;

  /// No description provided for @speechProviderUnverified.
  ///
  /// In en, this message translates to:
  /// **'Provider has not been verified.'**
  String get speechProviderUnverified;

  /// No description provided for @speechDiscoveryComplete.
  ///
  /// In en, this message translates to:
  /// **'Speech capabilities discovered.'**
  String get speechDiscoveryComplete;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'et',
    'fa',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'nb',
    'nl',
    'pl',
    'pt',
    'ru',
    'tr',
    'uk',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'CN':
            return AppLocalizationsZhCn();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'et':
      return AppLocalizationsEt();
    case 'fa':
      return AppLocalizationsFa();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
