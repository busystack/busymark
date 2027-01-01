// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment, deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get addBookmark => 'Add Bookmark';

  @override
  String get bookmarkListNew => 'New Bookmark List';

  @override
  String get bookmarkEdit => 'Edit Bookmark';

  @override
  String get bookmarkList => 'Bookmark list';

  @override
  String get bookmarkDefault => 'Default bookmark list';

  @override
  String get bookmarkGeneral => 'General';

  @override
  String get bookmarkDescription => 'Description (optional)';

  @override
  String get addAction => 'Add';

  @override
  String get bookmarkNameConflict => 'A list with this name already exists.';

  @override
  String bookmarkLine(int line) {
    return 'Line $line';
  }

  @override
  String get resourceName => 'Name';

  @override
  String get refreshAction => 'Refresh';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get unresolved => 'Unresolved';

  @override
  String get bookmarkPosition => 'Bookmark Position';

  @override
  String get bookmarkSetDefault => 'Set as Default';

  @override
  String get bookmarkGoTo => 'Go to Bookmark';

  @override
  String get bookmarkDetails => 'Bookmark Details';

  @override
  String get bookmarkCreated => 'Created';

  @override
  String get bookmarkUpdated => 'Updated';

  @override
  String get bookmarkDateUnknown => 'Not recorded';

  @override
  String get bookmarkTarget => 'Target';

  @override
  String get editAction => 'Edit';

  @override
  String get bookmarkChange => 'Change Target';

  @override
  String get bookmarkRemove => 'Remove Bookmark';

  @override
  String get bookmarkRemoveMissing => 'Remove Missing Bookmarks';

  @override
  String get bookmarkUnavailable => 'Unavailable';

  @override
  String get bookmarkCopy => 'Copy to List';

  @override
  String get bookmarkFailure => 'Could not update bookmarks.';

  @override
  String get bookmarkAdded => 'Bookmark added';

  @override
  String get bookmarkSearch => 'Search Bookmarks';

  @override
  String get clipboardView => 'View';

  @override
  String get clipboardAddExisting => 'Add to Existing';

  @override
  String get clipboardMarkdownFile => 'Markdown File';

  @override
  String get clipboardNote => 'Nextcloud Note';

  @override
  String get clipboardTopic => 'Writerside Topic';

  @override
  String get clipboardProject => 'Writerside Project';

  @override
  String get clipboardCopy => 'Copy to Clipboard';

  @override
  String get clipboardRemove => 'Remove from History';

  @override
  String get clipboardPosition => 'Insertion position';

  @override
  String get clipboardBeginning => 'Beginning';

  @override
  String get clipboardEnd => 'End';

  @override
  String get clipboardBrowse => 'Browse…';

  @override
  String get searchClipboard => 'Search Clipboard History';

  @override
  String get saveAsEllipsis => 'Save As…';

  @override
  String get shortcutSaveAsDescription =>
      'Save the current Markdown document to a new location';

  @override
  String get documentSaved => 'Saved';

  @override
  String get documentModified => 'Modified';

  @override
  String get documentSaving => 'Saving…';

  @override
  String get documentNotSaved => 'Not saved';

  @override
  String get documentSaveFailed => 'Save failed';

  @override
  String get documentSaveConflict => 'Conflict';

  @override
  String get documentFileMissing => 'File missing';

  @override
  String get documentSaveUnverified => 'File status unknown';

  @override
  String get documentSavedLocally => 'Saved locally';

  @override
  String get documentSyncPending => 'Sync pending';

  @override
  String get documentSyncFailed => 'Sync failed';

  @override
  String get saveAsSeparateMarkdown =>
      'Choose a separate Markdown file that is not already open.';

  @override
  String get notesNewFromRetainedText => 'New note from retained text';

  @override
  String get notesAccountThrottled =>
      'Nextcloud requested a pause. Wait before starting sign-in again.';

  @override
  String get notesSettingsRefreshing =>
      'Refreshing Notes after the acknowledged settings update';

  @override
  String get notesExportOperationFailed =>
      'The export failed before publication. Check the source and destination, then export again.';

  @override
  String get notesRecoveryCreatedNotOpened =>
      'The recovered note was saved. Opening it failed. Resolve pending editor or property changes, then open this existing note.';

  @override
  String get notesSettingsPendingNotes =>
      'Pending notes, conflicts, or uncertain creations block this collection change. Open Notes and synchronize or review them, then retry this retained settings draft.';

  @override
  String get notesSettingsPendingAttachments =>
      'Pending attachment operations block this collection change. Open Notes and review the attachments, then retry this retained settings draft.';

  @override
  String get notesAccountServerAddress =>
      'Use the canonical HTTPS address of your Nextcloud server, then start sign-in again. The address or redirect could not be verified.';

  @override
  String get notesAccountUnsupported =>
      'Notes is unavailable or its API is unsupported. Enable Nextcloud Notes with API major version 1, minor version 4 or later.';

  @override
  String get notesAccountAuthorizeAgain =>
      'Nextcloud rejected the credentials. Authorize this account again or reconnect.';

  @override
  String get notesAccountCheckForbidden =>
      'Nextcloud denied the Notes capability check. Ask the server administrator to allow it, then try again.';

  @override
  String get notesAccountMalformed =>
      'The Nextcloud response could not be verified. Check the server installation, then start sign-in again.';

  @override
  String get notesAccountTimedOut =>
      'Sign-in timed out. Start sign-in again and complete authorization in your browser.';

  @override
  String get notesAccountBrowserUnavailable =>
      'The system browser could not open. Check your default browser, then start sign-in again.';

  @override
  String get notesAccountNetwork =>
      'BusyMark could not reach Nextcloud. Check your connection and the server, then try signing in again.';

  @override
  String get notesAccountRejected =>
      'Nextcloud rejected the capability request. Check server access with your administrator, then try again.';

  @override
  String get notesAccountFailed =>
      'BusyMark could not complete account setup. Try signing in again.';

  @override
  String get notesTransferSourceChanged =>
      'The source changed after review. Review the current file or capture a new snapshot before retrying.';

  @override
  String get notesTransferUnreadable =>
      'The source could not be read. Check access to the file or folder, then review it again.';

  @override
  String get notesTransferInvalidSnapshot =>
      'The snapshot is invalid or unsupported. Choose a valid BusyMark Notes snapshot or Markdown source.';

  @override
  String get notesTransferMediaLimit =>
      'Media exceeds the import size limit. Reduce the affected item\'s media before reviewing it again.';

  @override
  String get notesTransferUnsafeSource =>
      'The source contains an unsafe path. Choose files within the selected source folder and review again.';

  @override
  String get notesTransferDestination =>
      'The export could not be written. Check access and free space at the destination, then export again.';

  @override
  String get notesTransferOperationFailed =>
      'The transfer could not finish. Review the affected items and try again. Earlier imported items remain saved.';

  @override
  String get notesExportPublishedWithOmissions =>
      'Export available with omissions';

  @override
  String get notesBatchUnchanged => 'The requested values were already set.';

  @override
  String get notesBatchReadOnly =>
      'This note is read-only. Protected properties cannot change; Favorite is still permitted.';

  @override
  String get notesBatchReviewChanged =>
      'This note changed after review. Review its current state before applying this action again.';

  @override
  String get notesBatchMissing =>
      'This note is no longer available. Refresh the list and review the targets again.';

  @override
  String get notesBatchStorage =>
      'The local save failed. Check local storage and retry this item; successful items remain saved.';

  @override
  String get notesBatchDeleteHelp =>
      'BusyMark checks and deletes each note individually. Existing server notes require a connection.';

  @override
  String get notesBatchDeleteHistoryFailed =>
      'BusyMark could not capture Local History. The note was kept.';

  @override
  String get notesBatchDeleteUncertain =>
      'Nextcloud did not confirm deletion. Refresh and review this note before trying again.';

  @override
  String get notesRemoteReviewChanged =>
      'The server note changed. Your merge draft is retained. Review the updated comparison and choose how to resolve it again.';

  @override
  String get notesReviewRemote => 'I have reviewed the current server version';

  @override
  String get wsModuleCapsNotPublished =>
      'Module capitalization is not published.';

  @override
  String get wsTitleOverridesAction => 'Instance and TOC titles…';

  @override
  String get wsHeadingNotPublished => 'Not published by this builder.';

  @override
  String get wsMarkdownInstanceTitleLimitation =>
      'The pinned builder does not publish instance title overrides in Markdown topics. Existing markup is preserved; inspect it in Source.';

  @override
  String get wsTopicIdentity => 'Topic ID';

  @override
  String get wsElementAnchor => 'Element anchor';

  @override
  String get wsHeadingText => 'Heading text';

  @override
  String get wsDefaultTitle => 'Default title';

  @override
  String get wsTopicNavigation => 'Topic navigation';

  @override
  String get wsHeadingOptions => 'Heading attributes';

  @override
  String get wsDocumentOptions => 'Document settings';

  @override
  String get wsSettingsPresent => 'Authored settings present';

  @override
  String get wsTitleOverrideExplanation =>
      'Overrides the published heading title; the heading text remains unchanged.';

  @override
  String get wsIgnoreVariables => 'Treat variable text literally';

  @override
  String get wsIgnoreVariablesExplanation =>
      'When enabled, variable-looking text is not substituted.';

  @override
  String get wsInstanceSelection => 'Help instances';

  @override
  String get wsInstanceExplanation =>
      'Select help outputs with names, groups, lists, exclusions, or expressions.';

  @override
  String get wsFilterExplanation =>
      'Filter reusable content by criteria; this does not select a help instance.';

  @override
  String get wsContextHelp => 'Context help ID';

  @override
  String get wsCapitalization => 'Capitalization';

  @override
  String get wsLibraryTopic => 'Library topic';

  @override
  String get wsLastModified => 'Last modified';

  @override
  String get wsMissingTopicHeading =>
      'No topic H1 is authored. Add the topic heading in Source.';

  @override
  String get wsMultipleTopicHeadings =>
      'The first H1 owns the topic title. Later H1s are separate headings.';

  @override
  String get wsTopicIdentityMismatch =>
      'The authored root id differs from the filename-derived Topic ID. Use Rename topic file or inspect Source.';

  @override
  String get wsUnsupportedProperties =>
      'Unsupported authored attributes are preserved. Inspect them in Source.';

  @override
  String get wsGeneratedAnchor =>
      'Generated anchor; setting a value authors an override.';

  @override
  String get wsHeadingBuilderLimitation =>
      'The pinned builder does not publish topic H1 attributes: inline attributes render literally and separate-line attributes are ignored. These belong to the heading, not the XML root.';

  @override
  String get closeOtherTabs => 'Close other tabs';

  @override
  String get tocTopicFromTemplate => 'Topic from Template...';

  @override
  String get tocSaveAsTemplate => 'Save as Template';

  @override
  String get tocTemplateDialog => 'Create Topic from Template';

  @override
  String get tocTemplatesEditor => 'File and Code Templates';

  @override
  String get tocEditTemplates => 'Edit templates...';

  @override
  String get tocCreateCustomTemplate => 'Create custom template...';

  @override
  String get tocTemplateCreated => 'Template created';

  @override
  String get tocTemplateDefault => 'Default';

  @override
  String get tocTemplateCustom => 'Custom';

  @override
  String get tocTemplateFilename => 'Filename:';

  @override
  String get tocTemplateMarkdown => 'Markdown (.md)';

  @override
  String get tocTemplateXml => 'XML (.topic)';

  @override
  String get tocTemplatesInternal => 'Internal';

  @override
  String get tocTemplateUnnamed => 'Unnamed';

  @override
  String get tocTemplateNew => 'New template...';

  @override
  String get tocTemplateName => 'Name:';

  @override
  String get tocTemplateExtension => 'Extension:';

  @override
  String get tocTemplateLoadError =>
      'Could not load templates. Existing templates have not been changed.';

  @override
  String get tocTemplateSaveError =>
      'Could not save templates. Your edits are still available here.';

  @override
  String get tocTemplateConflict =>
      'Templates changed in another window. Cancel and reopen the editor before editing again.';

  @override
  String get tocTemplateDuplicateName =>
      'A template with this name and extension already exists.';

  @override
  String get tocTemplateFormat => 'Format:';

  @override
  String get tocTemplateReset => 'Reset';

  @override
  String get tocTemplateRetry => 'Retry';

  @override
  String tocRemoveElementsDialog(int count) {
    return 'Remove $count TOC Elements';
  }

  @override
  String get tocRemoveElementsRetainFiles =>
      'The source files associated with these TOC elements won\'t be deleted.';

  @override
  String get tocOk => 'OK';

  @override
  String get tocSelectExistingTopic =>
      'Select Topic to Add to the Current Instance';

  @override
  String get tocGroupName => 'Group Name';

  @override
  String get tocMoveLineUp => 'Move Line Up';

  @override
  String get tocMoveLineDown => 'Move Line Down';

  @override
  String get tocEmptyMdTopic => 'Empty MD Topic';

  @override
  String get tocEmptyXmlTopic => 'Empty XML Topic';

  @override
  String get tocCopySpecial => 'Copy Special';

  @override
  String tocCopyFileName(String name) {
    return 'Topic File Name \'$name\'';
  }

  @override
  String get tocCopyFilePath => 'Topic File Path';

  @override
  String tocCopyTopicTitle(String title) {
    return 'Topic Title \'$title\'';
  }

  @override
  String tocCopyElementId(String id) {
    return 'TOC Element ID \'$id\'';
  }

  @override
  String get tocCopyFileNameUnavailable => 'Topic File Name';

  @override
  String get tocCopyTopicTitleUnavailable => 'Topic Title';

  @override
  String get tocCopyElementIdUnavailable => 'TOC Element ID';

  @override
  String get tocEditTitleAction => 'Edit Title...';

  @override
  String get tocEditTitleDialog => 'Edit Title';

  @override
  String get tocRemoveElementAction => 'Remove TOC Element';

  @override
  String get tocSetHomePage => 'Set as Home Page';

  @override
  String tocGoToElement(String fileName) {
    return 'Go to TOC Element in \'$fileName\'';
  }

  @override
  String get tocSynchronize => 'Synchronize TOC and Editor';

  @override
  String get tocEmptyGroupAction => 'Empty Group';

  @override
  String get tocNewEmptyGroup => 'New Empty Group';

  @override
  String get tocGroupAction => 'Group';

  @override
  String get tocNewGroup => 'New Group';

  @override
  String get tocSortChildren => 'Sort Child Topics Alphabetically';

  @override
  String get tocLinkTopicFiles => 'Link Topic Files to TOC...';

  @override
  String get addLocalMarkdownFiles => 'Add Local Markdown Files';

  @override
  String get tocTitleField => 'TOC title:';

  @override
  String get tocTopicTitleField => 'Topic title:';

  @override
  String get tocAdvancedSettings => 'Advanced Settings';

  @override
  String tocInstanceTitleField(String instanceId) {
    return 'Title for \'$instanceId\':';
  }

  @override
  String get tocOnlyTitleField => 'TOC-only title:';

  @override
  String get tocInstanceTitleExplanation =>
      'Used for the current instance only. By default, inherited from topic title.';

  @override
  String get tocOnlyTitleExplanation =>
      'Used in TOC only. By default, inherited from the topic title or instance-specific title if set. Titles are explained';

  @override
  String get tocTitleDocumentationLink => 'here';

  @override
  String get tocFindUsages => 'Find';

  @override
  String get tocRefactorMenu => 'Refactor';

  @override
  String get tocSafeDelete => 'Safe Delete';

  @override
  String get tocDuplicate => 'Duplicate';

  @override
  String get tocDuplicateFilename => 'Topic Filename:';

  @override
  String get tocDuplicateDialog => 'Duplicate Topic';

  @override
  String get pdfTitlePage => 'Title page';

  @override
  String get pdfIncludeTitlePage => 'Include title page';

  @override
  String get pdfTitlePageNote =>
      'This page has no running header, footer, or visible page number.';

  @override
  String get pdfTitlePageTitle => 'Title';

  @override
  String get pdfTitlePageSubtitle => 'Subtitle';

  @override
  String get pdfTitlePageAuthor => 'Author';

  @override
  String get pdfTitlePageOrganization => 'Organization';

  @override
  String get pdfTitlePageVersion => 'Version';

  @override
  String get pdfTitlePageDate => 'Date';

  @override
  String get pdfTitlePageTitleRequired => 'Enter a title for the title page.';

  @override
  String get pdfTocSectionNote =>
      'Starts on a separate page and may span multiple pages.';

  @override
  String get appTitle => 'BusyMark';

  @override
  String get appSubtitle =>
      'Editor for Markdown files and Writerside-compatible documentation projects.';

  @override
  String get aboutBusyMark => 'About BusyMark';

  @override
  String get aboutTagline =>
      'Workspace for Markdown documents, Nextcloud Notes, and Writerside projects.';

  @override
  String get aboutAppInformation => 'App information';

  @override
  String get aboutLicenseLabel => 'License';

  @override
  String get aboutLicenseName => 'Apache License 2.0';

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutSourceCode => 'Source Code';

  @override
  String get reportIssue => 'Report an issue';

  @override
  String get feedbackCategory => 'Category';

  @override
  String get feedbackChooseCategory => 'Choose a category';

  @override
  String get feedbackCategoryProblem => 'Problem or bug';

  @override
  String get feedbackCategoryFeature => 'Feature request';

  @override
  String get feedbackCategoryPrivacySecurity => 'Privacy or security concern';

  @override
  String get feedbackCategoryUsability => 'Usability concern';

  @override
  String get feedbackCategoryOther => 'Other';

  @override
  String get feedbackSubject => 'Subject';

  @override
  String get feedbackMessage => 'Detailed message';

  @override
  String get feedbackReplyEmail => 'Email address for replies (optional)';

  @override
  String get feedbackIncludeTechnicalDetails => 'Include technical details';

  @override
  String get feedbackTechnicalDetailsDisclosure =>
      'When enabled, this adds only your Linux operating-system version and BusyMark application locale. No logs, files, account data, or other diagnostics are attached.';

  @override
  String get feedbackSubmit => 'Submit';

  @override
  String get feedbackSubmitting => 'Submitting…';

  @override
  String get feedbackCategoryRequired => 'Choose a category.';

  @override
  String get feedbackSubjectLength =>
      'Subject must be between 3 and 120 characters.';

  @override
  String get feedbackMessageLength =>
      'Message must be between 10 and 5,000 characters.';

  @override
  String get feedbackReplyEmailInvalid =>
      'Enter a valid email address or leave this field empty.';

  @override
  String get feedbackConnectionFailure =>
      'BusyMark could not connect. Check your internet connection and try again.';

  @override
  String get feedbackTimeoutFailure => 'The request timed out. Try again.';

  @override
  String get feedbackRateLimitedFailure =>
      'Too many reports were sent from this connection. Wait and try again.';

  @override
  String get feedbackRejectedFailure =>
      'The server rejected this report. Check the form fields and try again.';

  @override
  String get feedbackServerFailure =>
      'The server could not accept the report. Try again later.';

  @override
  String feedbackSuccess(String id) {
    return 'Feedback sent. Reference ID: $id';
  }

  @override
  String get advanced => 'Advanced';

  @override
  String get addToGit => 'Add to Git';

  @override
  String get appearance => 'Appearance';

  @override
  String get apply => 'Apply';

  @override
  String get back => 'Back';

  @override
  String get bottomLeft => 'Bottom left';

  @override
  String get bottomRight => 'Bottom right';

  @override
  String get cancel => 'Cancel';

  @override
  String get choose => 'Choose';

  @override
  String get chooseLocation => 'Choose location';

  @override
  String get copy => 'Copy';

  @override
  String get copyPlainText => 'Copy Plain Text';

  @override
  String get clipboardCopyFailed =>
      'Could not copy the selection to the clipboard.';

  @override
  String get copyName => 'Copy name';

  @override
  String get copyFileName => 'Copy File Name';

  @override
  String get copyPath => 'Copy path';

  @override
  String get create => 'Create';

  @override
  String get creating => 'Creating...';

  @override
  String get cut => 'Cut';

  @override
  String get promoteSection => 'Promote section';

  @override
  String get demoteSection => 'Demote section';

  @override
  String get moveSectionUp => 'Move section up';

  @override
  String get moveSectionDown => 'Move section down';

  @override
  String get confirmDeleteSectionTitle => 'Delete section?';

  @override
  String confirmDeleteSectionMessage(String name) {
    return 'Delete “$name” and all content in its section? This cannot be undone.';
  }

  @override
  String get darkTheme => 'Dark';

  @override
  String get delete => 'Delete';

  @override
  String get discard => 'Discard';

  @override
  String get editor => 'Editor';

  @override
  String get file => 'File';

  @override
  String get fileHistory => 'File History';

  @override
  String get folder => 'Folder';

  @override
  String get insert => 'Insert';

  @override
  String get keyboardShortcuts => 'Keyboard Shortcuts';

  @override
  String get commandUnavailableInContext =>
      'Unavailable in the current editor context';

  @override
  String get lightTheme => 'Light';

  @override
  String get mainMenu => 'Main menu';

  @override
  String get fullScreen => 'Full Screen';

  @override
  String get markdown => 'Markdown';

  @override
  String get newResource => 'New';

  @override
  String get open => 'Open';

  @override
  String get openInFiles => 'Open in Files';

  @override
  String get pathActions => 'Path actions';

  @override
  String get outline => 'Outline';

  @override
  String get overwrite => 'Overwrite';

  @override
  String get paste => 'Paste';

  @override
  String get reading => 'Reading';

  @override
  String get removeFromRecent => 'Remove from Recent';

  @override
  String get recent => 'Recent';

  @override
  String get redo => 'Redo';

  @override
  String get save => 'Save';

  @override
  String get search => 'Search';

  @override
  String get selectAll => 'Select all';

  @override
  String get settings => 'Settings';

  @override
  String get source => 'Source';

  @override
  String get split => 'Dual';

  @override
  String get systemTheme => 'System';

  @override
  String get theme => 'Theme';

  @override
  String get appLanguage => 'Language';

  @override
  String get systemLanguage => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageDutch => 'Nederlands';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageNorwegian => 'Norsk bokmål';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageUkrainian => 'Українська';

  @override
  String get languagePolish => 'Polski';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEstonian => 'Eesti';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get toggleSidebar => 'Sidebar panel';

  @override
  String get topLeft => 'Top left';

  @override
  String get topRight => 'Top right';

  @override
  String get undo => 'Undo';

  @override
  String get validate => 'Validate';

  @override
  String get validation => 'Validation';

  @override
  String get viewMode => 'View mode';

  @override
  String get welcome => 'Welcome';

  @override
  String get writerside => 'Writerside';

  @override
  String get xml => 'XML';

  @override
  String get fileTypeMarkdown => 'Markdown';

  @override
  String get fileTypeImages => 'Images';

  @override
  String get openMarkdownFile => 'Open Markdown File';

  @override
  String get markdownFileExtensions => '.md or .markdown';

  @override
  String get openFolderOrWritersideProject =>
      'Open Folder or Writerside Project';

  @override
  String get markdownFolderOrWritersideProject =>
      'Markdown folder or Writerside-compatible project';

  @override
  String get noOpenFile => 'No open file';

  @override
  String get shortcutDeleteTreeItemDescription =>
      'Delete the selected Files item, or remove the selected topic from the table of contents';

  @override
  String get shortcutGroupGeneral => 'General';

  @override
  String get home => 'Home';

  @override
  String get openMenu => 'Open Menu';

  @override
  String get newNextcloudNote => 'New Nextcloud Note';

  @override
  String get shortcutNewDocument => 'New Menu';

  @override
  String get shortcutNewDocumentDescription =>
      'Show the menu for creating resources';

  @override
  String get shortcutOpenDescription => 'Show the menu for opening resources';

  @override
  String get shortcutSaveDescription => 'Save the current document';

  @override
  String get shortcutSearchDescription => 'Search the current workspace';

  @override
  String get shortcutKeyboardShortcutsDescription =>
      'Customize application keyboard shortcuts';

  @override
  String get shortcutSyntaxReferenceDescription => 'Open the Syntax Reference';

  @override
  String get shortcutSettingsDescription => 'Open BusyMark settings';

  @override
  String get shortcutNextTab => 'Next tab';

  @override
  String get shortcutNextTabDescription => 'Move to the next open tab';

  @override
  String get shortcutPreviousTab => 'Previous tab';

  @override
  String get shortcutPreviousTabDescription => 'Move to the previous open tab';

  @override
  String get shortcutCloseTab => 'Close tab';

  @override
  String get shortcutCloseTabDescription => 'Close the active tab';

  @override
  String get shortcutCloseAllTabs => 'Close all tabs';

  @override
  String get shortcutCloseAllTabsDescription => 'Close all open tabs';

  @override
  String get shortcutGroupTextEditing => 'Text Editing';

  @override
  String get shortcutSelectAllDescription =>
      'In Source mode, select all text; in Editor mode, press twice to select every block';

  @override
  String get shortcutCutDescription => 'Cut the selected text';

  @override
  String get shortcutCopyDescription => 'Copy the selected text';

  @override
  String get shortcutPasteDescription => 'Paste from the clipboard';

  @override
  String get shortcutPastePlainTextDescription =>
      'Paste clipboard text without formatting';

  @override
  String get shortcutUndoDescription => 'Undo the last edit';

  @override
  String get shortcutRedoDescription => 'Redo the last undone edit';

  @override
  String get shortcutInsertIndentation => 'Insert indentation';

  @override
  String get shortcutInsertIndentationDescription =>
      'Insert indentation at the cursor';

  @override
  String get shortcutOutdentSource => 'Outdent source';

  @override
  String get shortcutOutdentSourceDescription =>
      'Remove one indentation level in Source mode';

  @override
  String get shortcutEscape => 'Close search or clear block selection';

  @override
  String get shortcutEscapeDescription =>
      'Close workspace search or clear a block selection in Editor mode';

  @override
  String get shortcutGroupFormatting => 'Formatting';

  @override
  String get shortcutBoldDescription => 'Toggle bold on the selected text';

  @override
  String get shortcutItalicDescription => 'Toggle italic on the selected text';

  @override
  String get shortcutUnderlineDescription =>
      'Toggle underline on the selected text';

  @override
  String get shortcutLinkDescription => 'Insert or edit a link';

  @override
  String get shortcutInlineCodeDescription =>
      'Toggle inline code on the selected text';

  @override
  String get shortcutStrikethroughDescription =>
      'Toggle strikethrough on the selected text';

  @override
  String get shortcutGroupBlocks => 'Blocks';

  @override
  String get shortcutParagraphDescription =>
      'Set the current block to paragraph';

  @override
  String get shortcutHeading1Description =>
      'Set the current block to Heading 1';

  @override
  String get shortcutHeading2Description =>
      'Set the current block to Heading 2';

  @override
  String get shortcutHeading3Description =>
      'Set the current block to Heading 3';

  @override
  String get shortcutHeading4Description =>
      'Set the current block to Heading 4';

  @override
  String get shortcutHeading5Description =>
      'Set the current block to Heading 5';

  @override
  String get shortcutHeading6Description =>
      'Set the current block to Heading 6';

  @override
  String get shortcutGroupLists => 'Lists';

  @override
  String get numberedList => 'Numbered list';

  @override
  String get shortcutNumberedListDescription =>
      'Toggle numbered list formatting';

  @override
  String get bulletedList => 'Bulleted list';

  @override
  String get shortcutBulletedListDescription =>
      'Toggle bulleted list formatting';

  @override
  String get checklist => 'Checklist';

  @override
  String get shortcutChecklistDescription => 'Toggle checklist formatting';

  @override
  String get shortcutGroupSidebar => 'Sidebar';

  @override
  String get contentViewMenu => 'Content view';

  @override
  String get sidebarViewMenu => 'Sidebar view';

  @override
  String get createMarkdownFile => 'New Markdown File';

  @override
  String get createMarkdownFileDescription =>
      'Start an unsaved local Markdown document';

  @override
  String get createWritersideProject => 'New Writerside Project';

  @override
  String get createWritersideProjectDescription =>
      'Start a local Writerside-compatible project';

  @override
  String get defaultProjectName => 'Documentation';

  @override
  String get defaultInstanceName => 'User Guide';

  @override
  String get defaultStartTopicTitle => 'Getting started';

  @override
  String get projectName => 'Project name';

  @override
  String get directoryName => 'Directory name';

  @override
  String get instanceName => 'Instance name';

  @override
  String get instanceId => 'Instance ID';

  @override
  String get startTopicTitle => 'Start topic title';

  @override
  String get location => 'Location';

  @override
  String get projectNameRequired => 'Project name is required.';

  @override
  String get directoryNameRequired => 'Directory name is required.';

  @override
  String get useSingleSafeDirectoryName => 'Use a single safe directory name.';

  @override
  String get useLowercaseIdentifier =>
      'Use a lowercase identifier with letters, numbers, underscores, or hyphens.';

  @override
  String get startTopicTitleRequired => 'Start topic title is required.';

  @override
  String get createWritersideProjectFailed =>
      'Could not create Writerside project.';

  @override
  String get settingsTitle => 'BusyMark Settings';

  @override
  String get autoSave => 'Auto Save';

  @override
  String get autoSaveDescription =>
      'Save file changes automatically after a short idle delay.';

  @override
  String get wordWrap => 'Word wrap';

  @override
  String get wordWrapDescription =>
      'Wrap long lines to fit the editor width instead of scrolling horizontally.';

  @override
  String get editorFontSize => 'Editor font size';

  @override
  String get validateOnEdit => 'Validate on edit';

  @override
  String get clearRecentWorkspaces => 'Clear recent history';

  @override
  String get editingButtonsPosition => 'Editing buttons position';

  @override
  String get editingButtonsPositionDescription =>
      'Choose where the floating WYSIWYG editing buttons appear.';

  @override
  String get editingButtonsDirection => 'Editing buttons direction';

  @override
  String get editingButtonsDirectionDescription =>
      'Choose whether the floating WYSIWYG editing buttons are arranged horizontally or vertically.';

  @override
  String get horizontal => 'Horizontal';

  @override
  String get vertical => 'Vertical';

  @override
  String get privacy => 'Privacy';

  @override
  String get allowRemoteImages => 'Load remote images';

  @override
  String get allowRemoteImagesDescription =>
      'Allow Markdown preview and editor images to load from http and https URLs.';

  @override
  String get clearRemoteImagePermissions => 'Clear workspace image permissions';

  @override
  String get clearRemoteImagePermissionsDescription =>
      'Forget all workspace permissions for remote images.';

  @override
  String get clearGitWorkspaceTrust => 'Clear trusted Git workspaces';

  @override
  String get clearGitWorkspaceTrustDescription =>
      'Ask before enabling Git features for previously trusted workspaces.';

  @override
  String get settingsEditingButtonsSectionTitle => 'Editing buttons';

  @override
  String get spellingDictionaries => 'Spelling Dictionaries';

  @override
  String get spellingDictionariesDescription =>
      'Install and manage spelling dictionaries';

  @override
  String get settingsDictionariesSectionTitle => 'Dictionaries';

  @override
  String get availableSpellingDictionaries => 'Available Dictionaries';

  @override
  String get customSpellingDictionaries => 'Custom Dictionaries';

  @override
  String get spellingDictionaryProblems => 'Dictionary Problems';

  @override
  String get settingsWindowSectionTitle => 'Window';

  @override
  String get settingsReopenWorkspaceOnStartupTitle =>
      'Reopen previous workspace on startup';

  @override
  String get settingsReopenWorkspaceOnStartupDescription =>
      'Open the workspace and tabs from the previous session when BusyMark starts.';

  @override
  String get settingsConfirmCloseWithUnsavedChangesTitle =>
      'Confirm before closing with unsaved changes';

  @override
  String get settingsConfirmCloseWithUnsavedChangesDescription =>
      'Ask before closing BusyMark when documents have unsaved changes.';

  @override
  String get closeUnsavedChangesTitle => 'Unsaved changes';

  @override
  String get closeUnsavedChangesSingleMessage =>
      'This document has unsaved changes. Save changes before closing BusyMark?';

  @override
  String closeUnsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count documents have unsaved changes. Save changes before closing BusyMark?',
      one:
          '1 document has unsaved changes. Save changes before closing BusyMark?',
      zero: 'Save changes before closing BusyMark?',
    );
    return '$_temp0';
  }

  @override
  String get closeUnsavedChangesCancel => 'Cancel';

  @override
  String get closeUnsavedChangesDiscard => 'Discard';

  @override
  String get closeUnsavedChangesSave => 'Save';

  @override
  String get currentFile => 'current file';

  @override
  String get unsavedChanges => 'Unsaved changes';

  @override
  String unsavedChangesMessage(String fileName) {
    return 'You have unsaved changes in $fileName. Save them before continuing?';
  }

  @override
  String unsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count documents have unsaved changes. Save them before continuing?',
      one: '1 document has unsaved changes. Save it before continuing?',
    );
    return '$_temp0';
  }

  @override
  String get fileChangedOnDisk => 'File changed on disk';

  @override
  String get fileChangedOnDiskMessage =>
      'This file changed on disk since you opened it. Overwrite it?';

  @override
  String get untitledMarkdownFileName => 'Untitled.md';

  @override
  String get unorderedList => 'Unordered list';

  @override
  String get orderedList => 'Ordered list';

  @override
  String get taskList => 'Task list';

  @override
  String get toggleTaskChecked => 'Toggle task checked';

  @override
  String get indentListItem => 'Indent list item';

  @override
  String get outdentListItem => 'Outdent list item';

  @override
  String get blockquote => 'Blockquote';

  @override
  String get codeBlock => 'Code block';

  @override
  String get codeBlockLanguage => 'Code block language';

  @override
  String get image => 'Image';

  @override
  String get video => 'Video';

  @override
  String get openVideo => 'Play video';

  @override
  String get pauseVideo => 'Pause video';

  @override
  String get videoUnavailable => 'Video unavailable';

  @override
  String get videoPreview => 'Video preview';

  @override
  String get diagnosticWritersideVideoMissingSource =>
      'Video is missing its src attribute.';

  @override
  String diagnosticWritersideVideoUnsupportedSource(String source) {
    return 'Unsupported video source: $source';
  }

  @override
  String diagnosticWritersideVideoMissingFile(String source) {
    return 'Video file does not exist: $source';
  }

  @override
  String diagnosticWritersideVideoMissingPreview(String preview) {
    return 'Video preview image does not exist: $preview';
  }

  @override
  String get inlineImage => 'Inline image';

  @override
  String get table => 'Table';

  @override
  String get htmlBlock => 'HTML block';

  @override
  String get htmlContentDefault => 'HTML content';

  @override
  String get shortcutHtmlBlockDescription => 'Insert or edit an HTML block';

  @override
  String get renderedHtml => 'Rendered HTML';

  @override
  String get editHtml => 'Edit HTML';

  @override
  String get htmlSource => 'HTML source';

  @override
  String get thematicBreak => 'Thematic break';

  @override
  String get bold => 'Bold';

  @override
  String get italic => 'Italic';

  @override
  String get underline => 'Underline';

  @override
  String get strikethrough => 'Strikethrough';

  @override
  String get inlineCode => 'Inline code';

  @override
  String get link => 'Link';

  @override
  String get hardLineBreak => 'Hard line break';

  @override
  String get insertBlankLine => 'Insert blank line';

  @override
  String get textStyle => 'Text style';

  @override
  String get paragraph => 'Paragraph';

  @override
  String get heading1 => 'Heading 1';

  @override
  String get heading2 => 'Heading 2';

  @override
  String get heading3 => 'Heading 3';

  @override
  String get heading4 => 'Heading 4';

  @override
  String get heading5 => 'Heading 5';

  @override
  String get heading6 => 'Heading 6';

  @override
  String headingLevelAbbreviation(int level) {
    return 'H$level';
  }

  @override
  String get deleteTable => 'Delete table';

  @override
  String tableColumnNumber(int columnNumber) {
    return 'Column $columnNumber';
  }

  @override
  String get insertColumnLeft => 'Insert column left';

  @override
  String get insertColumnRight => 'Insert column right';

  @override
  String get deleteColumn => 'Delete column';

  @override
  String get tableAlignmentUnspecified => 'Alignment: Unspecified';

  @override
  String get tableAlignmentLeft => 'Alignment: Left';

  @override
  String get tableAlignmentCenter => 'Alignment: Center';

  @override
  String get tableAlignmentRight => 'Alignment: Right';

  @override
  String tableRowNumber(int rowNumber) {
    return 'Row $rowNumber';
  }

  @override
  String get insertRowAbove => 'Insert row above';

  @override
  String get insertRowBelow => 'Insert row below';

  @override
  String get deleteRow => 'Delete row';

  @override
  String get tableHeaderHint => 'Header';

  @override
  String get tableCellHint => 'Cell';

  @override
  String get language => 'Language';

  @override
  String get hideEditingButtons => 'Hide editing buttons';

  @override
  String get showEditingButtons => 'Show editing buttons';

  @override
  String get altText => 'Alt text';

  @override
  String get editorPlaceholderText => 'text';

  @override
  String get editorPlaceholderCode => 'code';

  @override
  String get editorPlaceholderAltText => 'alt text';

  @override
  String get describeTheImage => 'Describe the image';

  @override
  String get columns => 'Columns';

  @override
  String get rows => 'Rows';

  @override
  String tableHeaderNumber(int columnNumber) {
    return 'Header $columnNumber';
  }

  @override
  String get tableCellDefault => 'Cell';

  @override
  String get noImageSource => 'No image source';

  @override
  String get remoteImageBlocked => 'Remote image blocked';

  @override
  String get remoteImageBlockedTooltip =>
      'Remote image blocked. Click for loading options.';

  @override
  String get remoteImagesBlockedTitle => 'Remote images are blocked';

  @override
  String get remoteImagesBlockedMessage =>
      'This document references images from the internet. Loading them can reveal network information to the image host.';

  @override
  String get loadThisRemoteImage => 'Load this image';

  @override
  String get remoteImageMoreOptions => 'More options…';

  @override
  String get remoteImageMoreOptionsTitle => 'Remote image permissions';

  @override
  String get loadRemoteImagesInDocument => 'Load images in this document';

  @override
  String get remoteImageUntilClose => 'Until this document closes.';

  @override
  String remoteImageWorkspacePermissionDetail(String workspace) {
    return 'Allows remote images in $workspace until you clear workspace permissions in Privacy settings.';
  }

  @override
  String get remoteImageGlobalPermissionDetail =>
      'Allows remote images throughout BusyMark until you turn this off in Privacy settings.';

  @override
  String get remoteImageGlobalSettingsDetail =>
      'Allow remote images throughout BusyMark. Workspace permissions are managed separately.';

  @override
  String get loadRemoteImagesForWorkspace => 'Always allow in this workspace';

  @override
  String get alwaysLoadRemoteImages => 'Always load remote images';

  @override
  String get hideSidebar => 'Hide sidebar';

  @override
  String get showSidebar => 'Show sidebar';

  @override
  String get showPreview => 'Show preview';

  @override
  String get hidePreview => 'Hide preview';

  @override
  String get workspaceKindUnsavedMarkdown => 'Unsaved Markdown file';

  @override
  String get workspaceKindSingleMarkdown => 'Single Markdown file';

  @override
  String get workspaceKindMarkdownFolder => 'Markdown folder';

  @override
  String get workspaceKindWritersideModule => 'Writerside module';

  @override
  String get problems => 'Problems';

  @override
  String diagnosticCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diagnostics',
      one: '1 diagnostic',
      zero: 'No diagnostics',
    );
    return '$_temp0';
  }

  @override
  String get files => 'Files';

  @override
  String get toc => 'Table of Contents';

  @override
  String get tocActions => 'TOC actions';

  @override
  String get markdownUnsaved => 'Markdown - unsaved';

  @override
  String workspaceDetail(String kind, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$kind - $_temp0';
  }

  @override
  String get noFiles => 'No files';

  @override
  String get newFile => 'New file';

  @override
  String get noWritersideToc => 'No Writerside TOC';

  @override
  String get tocSection => 'TOC section';

  @override
  String get newTopic => 'New Topic';

  @override
  String get newChildTopic => 'New Child Topic';

  @override
  String get newSiblingTopic => 'New Topic';

  @override
  String get renameTopicFile => 'Rename Topic File';

  @override
  String get topicPlacement => 'TOC placement';

  @override
  String get tocRoot => 'At TOC root';

  @override
  String get afterSelectedTopic => 'After selected topic';

  @override
  String get insideSelectedTopic => 'Inside selected topic';

  @override
  String get pasteAfterTopic => 'Paste After';

  @override
  String get pasteAsChildTopic => 'Paste as Child';

  @override
  String get removeFromToc => 'Remove from TOC';

  @override
  String get confirmRemoveFromTocTitle => 'Remove from TOC?';

  @override
  String confirmRemoveFromTocMessage(String name) {
    return 'Remove $name from this table of contents? The topic file will be kept.';
  }

  @override
  String get confirmDeleteTopicTitle => 'Delete topic file?';

  @override
  String confirmDeleteTopicMessage(String name) {
    return 'Delete $name and remove it from every table of contents? This cannot be undone.';
  }

  @override
  String get safeDeleteTopicFile => 'Safe Delete Topic File…';

  @override
  String get removeTocElement => 'Remove TOC Element';

  @override
  String get removeTocElements => 'Remove TOC Elements';

  @override
  String get reviewUsages => 'Review Usages';

  @override
  String get deleteTopicFile => 'Delete Topic File';

  @override
  String get removeAction => 'Remove';

  @override
  String topicRemovalSummary(String topic) {
    return 'Remove TOC element \'$topic\'? The source file associated with the TOC won\'t be deleted.';
  }

  @override
  String safeDeleteTopicSummary(String topic) {
    return 'Delete “$topic” and safely update its references throughout this Writerside project.';
  }

  @override
  String childTopicsPromoted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count child topics will move up one level.',
      one: '1 child topic will move up one level.',
    );
    return '$_temp0';
  }

  @override
  String get topicIsHomePageRemovalWarning =>
      'This topic is the Home Page for this instance. Choose another Home Page before removing it from the TOC.';

  @override
  String get newHomePage => 'New Home Page';

  @override
  String get chooseHomePage => 'Choose a Home Page';

  @override
  String get noHomePageReplacement =>
      'Add or link another eligible topic to this instance before removing its Home Page.';

  @override
  String get topicIsStartPageRemovalWarning =>
      'This topic is a Home Page for an instance. Assign another Home Page before deleting its source file.';

  @override
  String topicUsagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count usages found.',
      one: '$count usage found.',
    );
    return '$_temp0';
  }

  @override
  String get noBreakingTopicUsages =>
      'No references that would be broken were found.';

  @override
  String get topicUsagesFound =>
      'BusyMark found the following references to this topic.';

  @override
  String get topicUsageTocElements => 'TOC elements';

  @override
  String get topicUsageStartPages => 'Home Pages';

  @override
  String get topicUsageTopicLinks => 'Topic links';

  @override
  String get topicUsageIncludes => 'Includes';

  @override
  String usageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count usages',
      one: '1 usage',
    );
    return '$_temp0';
  }

  @override
  String get refactoringOptions => 'Refactoring options';

  @override
  String get updateUsagesAutomatically => 'Update usages automatically';

  @override
  String get updateUsagesAutomaticallyDescription =>
      'Remove TOC references and includes, and preserve link text.';

  @override
  String get manualUsageUpdatesRequired =>
      'Some usages require manual changes before this refactoring.';

  @override
  String get setRedirectTo => 'Set redirect to:';

  @override
  String get noRedirectDescription => 'Do not redirect the old published page.';

  @override
  String get redirectTarget => 'Redirect target';

  @override
  String get remainingUsagesBlockRemoval =>
      'Review and update the remaining usages before continuing, or enable automatic updates when available.';

  @override
  String usagesOfTopic(String topic) {
    return 'Usages of $topic';
  }

  @override
  String get noUsagesFound => 'No usages found';

  @override
  String get outsideSelectedInstance => 'outside selected instance';

  @override
  String get doRefactor => 'Do Refactor';

  @override
  String get preview => 'Preview';

  @override
  String get topicRenamePreviewTitle => 'Rename Preview';

  @override
  String topicRenamePathChange(String oldPath, String newPath) {
    return '$oldPath → $newPath';
  }

  @override
  String topicRenameIdChange(String oldId, String newId) {
    return 'Topic ID: $oldId → $newId';
  }

  @override
  String topicRenameUrlChange(String instance, String oldName, String newName) {
    return '$instance: $oldName → $newName';
  }

  @override
  String get topicRenameAffectedFiles => 'Affected files';

  @override
  String get orphanTopicTitle => 'Topic file is no longer used';

  @override
  String get keepTopicFile => 'Keep Topic File';

  @override
  String orphanTopicMessage(String topic) {
    return '“$topic” is no longer used anywhere in this Writerside project. Delete the file, or keep it for use in another instance.';
  }

  @override
  String get defaultNewTopicTitle => 'New topic';

  @override
  String get topicTitle => 'Topic title';

  @override
  String get fileName => 'File name';

  @override
  String get topicTitleRequired => 'Topic title is required.';

  @override
  String get fileNameRequired => 'File name is required.';

  @override
  String get rename => 'Rename';

  @override
  String get confirmDeleteFileTitle => 'Delete file?';

  @override
  String get confirmDeleteFolderTitle => 'Delete folder?';

  @override
  String confirmDeleteFileMessage(String name) {
    return 'Delete $name? This cannot be undone.';
  }

  @override
  String confirmDeleteFolderMessage(String name) {
    return 'Delete $name and all files inside it? This cannot be undone.';
  }

  @override
  String get useSingleSafeFileName => 'Use a single safe file name.';

  @override
  String useExpectedExtension(String extension) {
    return 'Use the $extension extension for the selected format.';
  }

  @override
  String get useIdentifierCharacters =>
      'Use letters, numbers, underscores, or hyphens before the extension.';

  @override
  String get topicIdAlreadyExists => 'Topic ID already exists.';

  @override
  String get createWritersideTopicFailed =>
      'Could not create Writerside topic.';

  @override
  String get noOutline => 'No outline';

  @override
  String expandKind(String kind) {
    return 'Expand $kind';
  }

  @override
  String collapseKind(String kind) {
    return 'Collapse $kind';
  }

  @override
  String get foldKindSection => 'section';

  @override
  String get foldKindList => 'list';

  @override
  String get foldKindQuote => 'quote';

  @override
  String get foldKindTag => 'tag';

  @override
  String get sourceSearchPreviousMatch => 'Previous match';

  @override
  String get sourceSearchNextMatch => 'Next match';

  @override
  String get sourceSearchReplacement => 'Replace with';

  @override
  String get sourceSearchReplaceCurrent => 'Replace current match';

  @override
  String get sourceSearchReplaceAndFindNext => 'Replace and find next';

  @override
  String get sourceSearchReplaceAll => 'Replace all';

  @override
  String get workspaceReplace => 'Replace in Workspace';

  @override
  String get reviewReplacements => 'Review replacements';

  @override
  String get applyReplacements => 'Apply replacements';

  @override
  String get skippedFiles => 'Skipped files';

  @override
  String get workspaceReplaceDirtyBuffer => 'Unsaved editor content';

  @override
  String get workspaceReplaceDiskContent => 'Saved disk content';

  @override
  String selectFileMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Select all $count matches',
      one: 'Select 1 match',
    );
    return '$_temp0';
  }

  @override
  String workspaceReplaceApplied(int matches, int files, int skipped) {
    return 'Replaced $matches matches in $files files; skipped $skipped.';
  }

  @override
  String documentFormatWithFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · Final newline';
  }

  @override
  String documentFormatWithoutFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · No final newline';
  }

  @override
  String get normalizeLineEndings => 'Normalize line endings';

  @override
  String get mixedLineEndingsSavePrompt =>
      'This document contains mixed line endings. Choose a format.';

  @override
  String workspaceReplaceMixedLineEndings(String fileName) {
    return '$fileName uses mixed line endings. Choose the format to use before replacing.';
  }

  @override
  String get workspaceReplaceIssueOversized => 'Skipped an oversized file.';

  @override
  String get workspaceReplaceIssueUnreadable =>
      'Skipped a file that could not be read.';

  @override
  String get workspaceReplaceIssueInvalidUtf8 =>
      'Skipped a file that is not valid UTF-8.';

  @override
  String get workspaceReplaceIssueTruncated =>
      'The replacement preview was truncated.';

  @override
  String get workspaceReplaceIssueFileChanged =>
      'Skipped a file that changed after the preview.';

  @override
  String get workspaceReplaceIssueBufferChanged =>
      'Skipped an editor buffer that changed after the preview.';

  @override
  String get workspaceReplaceIssueNormalizationRequired =>
      'Choose LF or CRLF normalization before replacing.';

  @override
  String get workspaceReplaceIssuePartialConflict =>
      'Rollback stopped because the file changed concurrently. Some replacements may remain; displaced content was preserved at the path below.';

  @override
  String get workspaceReplaceIssueApplyFailed =>
      'The reviewed replacement could not be committed; no files were changed.';

  @override
  String externalChangesTitle(String fileName) {
    return 'External changes — $fileName';
  }

  @override
  String get externalFileDeleted => 'This file was deleted on disk.';

  @override
  String get externalFileChanged =>
      'This file changed on disk while you have unsaved edits.';

  @override
  String recoveredDocumentReview(String fileName) {
    return 'Recovered unsaved content for $fileName. Inspect it, then save, save as, or discard it.';
  }

  @override
  String get compare => 'Compare';

  @override
  String get reloadFromDisk => 'Reload from Disk';

  @override
  String get keepMine => 'Keep Mine';

  @override
  String get saveAs => 'Save As';

  @override
  String get workspaceSearchIncomplete =>
      'Only some results are shown. Show more or narrow your search.';

  @override
  String get workspaceSearchShowMore => 'Show more results';

  @override
  String get workspaceSearchSkippedFiles =>
      'Search is incomplete. These files exceeded 1 MiB or could not be read:';

  @override
  String get sourceLargeFileFeaturesPaused =>
      'Large file: highlighting and folding are paused';

  @override
  String get nothingToRead => 'Nothing to read';

  @override
  String get admonition => 'Admonition';

  @override
  String get quote => 'Quote';

  @override
  String get note => 'Note';

  @override
  String get tip => 'Tip';

  @override
  String get warning => 'Warning';

  @override
  String get tabs => 'Tabs';

  @override
  String get tab => 'Tab';

  @override
  String get procedure => 'Procedure';

  @override
  String get step => 'Step';

  @override
  String get topic => 'Topic';

  @override
  String get chapter => 'Chapter';

  @override
  String couldNotOpenTarget(String target) {
    return 'Could not open $target';
  }

  @override
  String linkTargetNotFound(String targetPath) {
    return 'Link target not found: $targetPath';
  }

  @override
  String get cannotOpenFileTypeInEditor =>
      'Cannot open this file type in editor';

  @override
  String anchorNotFound(String anchor) {
    return 'Anchor not found: $anchor';
  }

  @override
  String get noProblemsFound => 'No problems found';

  @override
  String get noResults => 'No results';

  @override
  String searchResultLine(String relativePath, int lineNumber) {
    return '$relativePath - Line $lineNumber';
  }

  @override
  String get untitledResult => 'Untitled result';

  @override
  String get documentKindMarkdownFile => 'Markdown file';

  @override
  String get documentKindWritersideMarkdownTopic => 'Writerside Markdown topic';

  @override
  String get documentKindWritersideXmlTopic => 'Writerside XML topic';

  @override
  String get documentKindWritersideTree => 'Writerside tree';

  @override
  String get documentKindConfigurationFile => 'Configuration file';

  @override
  String get documentKindVariablesFile => 'Variables file';

  @override
  String get documentKindCategoriesFile => 'Categories file';

  @override
  String get documentKindResourceFile => 'Resource file';

  @override
  String workspaceErrorRecentWorkspaceUpdateFailed(String error) {
    return 'Could not update Recent items: $error.';
  }

  @override
  String workspaceErrorOpenFailed(String error) {
    return 'Open failed: $error';
  }

  @override
  String workspaceErrorCreateWritersideProjectFailed(String error) {
    return 'Could not create Writerside project: $error';
  }

  @override
  String workspaceErrorCreateWritersideTopicFailed(String error) {
    return 'Could not create Writerside topic: $error';
  }

  @override
  String workspaceErrorCouldNotOpenFile(String error) {
    return 'Could not open file: $error';
  }

  @override
  String get workspaceErrorChooseWhereToSaveMarkdown =>
      'Choose where to save this Markdown file.';

  @override
  String get workspaceErrorSaveBlockedFileChangedOnDisk =>
      'Save blocked: file changed on disk.';

  @override
  String workspaceErrorSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String workspaceErrorFileOperationFailed(String error) {
    return 'File operation failed: $error';
  }

  @override
  String workspaceErrorValidationFailed(String error) {
    return 'Validation failed: $error';
  }

  @override
  String workspaceRecoveryRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Recovered $count unsaved documents. Review each one before saving or discarding it.',
      one:
          'Recovered 1 unsaved document. Review it before saving or discarding it.',
    );
    return '$_temp0';
  }

  @override
  String get workspaceRecoveryWriteFailed =>
      'Could not save recovery data. Recent changes may be lost if BusyMark closes unexpectedly.';

  @override
  String get workspaceRecoveryRetry => 'Retry';

  @override
  String workspaceRecoveryDamaged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count damaged recovery records could not be restored. Valid recovery records remain available.',
      one:
          'One damaged recovery record could not be restored. The original recovery file was preserved for inspection.',
    );
    return '$_temp0';
  }

  @override
  String errorPathDoesNotExist(String path) {
    return 'Path does not exist: $path';
  }

  @override
  String errorTargetDirectoryNotEmpty(String path) {
    return 'Target directory already exists and is not empty: $path';
  }

  @override
  String errorTargetPathNotDirectory(String path) {
    return 'Target path already exists and is not a directory: $path';
  }

  @override
  String errorGeneratedFileAlreadyExists(String path) {
    return 'Generated file already exists: $path';
  }

  @override
  String get errorParentDirectoryRequired => 'Parent directory is required.';

  @override
  String errorParentDirectoryMissing(String path) {
    return 'Parent directory does not exist: $path';
  }

  @override
  String errorDirectoryMissing(String path) {
    return 'Directory does not exist: $path';
  }

  @override
  String errorPathAlreadyExists(String path) {
    return 'Path already exists: $path';
  }

  @override
  String get errorFileNameRequired => 'File name is required.';

  @override
  String get errorFileNameUnsafe =>
      'File name must be a single safe path segment.';

  @override
  String get errorFileOperationInvalidTarget =>
      'Cannot move a folder into itself.';

  @override
  String get errorFileOperationOutsideRoot =>
      'File operation must stay inside the workspace.';

  @override
  String get errorFileOperationRoot =>
      'The workspace root cannot be changed from the file tree.';

  @override
  String get errorProjectNameRequired => 'Project name is required.';

  @override
  String get errorDirectoryNameRequired => 'Directory name is required.';

  @override
  String get errorDirectoryNameUnsafe =>
      'Directory name must be a single safe path segment.';

  @override
  String get errorInstanceIdInvalid =>
      'Instance ID must start with a lowercase letter and contain only lowercase letters, numbers, underscores, and hyphens.';

  @override
  String get errorTopicFileInvalid =>
      'Topic file name must be a Markdown file name without path separators.';

  @override
  String get errorTopicTitleRequired => 'Topic title is required.';

  @override
  String errorWritersideModuleRootMissing(String path) {
    return 'Writerside module root does not exist: $path';
  }

  @override
  String get errorWritersideModuleNotOpen =>
      'A Writerside module must be open to create a topic.';

  @override
  String get errorWritersideInstanceTreeMissing =>
      'The Writerside module has no instance tree.';

  @override
  String errorWritersideTreeFileMissing(String path) {
    return 'Writerside tree file does not exist: $path';
  }

  @override
  String errorTopicIdAlreadyExists(String topicId) {
    return 'Topic ID \"$topicId\" already exists in this help module.';
  }

  @override
  String errorTopicFileAlreadyExists(String path) {
    return 'Topic file already exists: $path';
  }

  @override
  String errorReferenceTopicMissing(String topic) {
    return 'Reference topic is not present in the selected tree: $topic';
  }

  @override
  String get errorWritersideTocNodeMissing =>
      'The selected TOC entry no longer exists.';

  @override
  String get errorWritersideTocInvalidMove =>
      'A TOC entry cannot be moved into itself or one of its children.';

  @override
  String errorWritersideStartTopicDelete(String topic) {
    return 'The Home Page $topic cannot be deleted. Choose another Home Page first.';
  }

  @override
  String get errorWritersideSafeDeleteRequired =>
      'Use Safe Delete for Writerside topic files.';

  @override
  String get errorWritersideTopicUsageScanFailed =>
      'Could not complete the topic usage scan. No files were changed.';

  @override
  String get errorWritersideTopicUsagesRemain =>
      'Some topic usages still require attention. Review them before continuing.';

  @override
  String get errorWritersideRedirectInvalid =>
      'The selected redirect target is no longer valid. Choose it again.';

  @override
  String errorWritersideRollbackFailed(String paths) {
    return 'Topic removal could not be fully rolled back. Review these paths before continuing: $paths';
  }

  @override
  String errorWritersideTopicRenameIncompleteProjectIndex(
    String module,
    String count,
    String paths,
  ) {
    return 'Rename cannot safely update every project reference because $count topic file(s) in module $module were not parsed: $paths';
  }

  @override
  String get errorWritersideTopicRenameProjectBuffersDirty =>
      'Writerside project files have unsaved changes. Resolve them and prepare a new rename preview.';

  @override
  String get errorWritersideTopicRenameProjectInventoryChanged =>
      'The Writerside project module set changed. Prepare a new rename preview before refactoring.';

  @override
  String get errorTopicsRootUnsafe =>
      'Topics root must be a safe relative directory.';

  @override
  String get errorTopicFileNameUnsafe =>
      'Topic file name must be a single safe path segment.';

  @override
  String errorTopicFileExtensionMismatch(String extension) {
    return 'Topic file extension must match the selected format ($extension).';
  }

  @override
  String get errorTopicFileNameInvalid =>
      'Topic file name must contain only letters, numbers, underscores, and hyphens.';

  @override
  String errorUnknown(String code) {
    return 'Unknown error: $code';
  }

  @override
  String diagnosticWorkspaceFileStatFailed(String error) {
    return 'Could not read file metadata: $error';
  }

  @override
  String get diagnosticWorkspaceScanSkipped =>
      'Large workspace detected. Some files were skipped to keep the app responsive.';

  @override
  String diagnosticWorkspaceScanInspectFailed(String error) {
    return 'Could not inspect workspace entry: $error';
  }

  @override
  String get diagnosticWorkspaceFileTooLarge =>
      'File is larger than the beta auto-parse limit.';

  @override
  String diagnosticWorkspaceFileReadFailed(String error) {
    return 'Could not read Markdown file: $error';
  }

  @override
  String get diagnosticMarkdownAttributeMalformed =>
      'Malformed Writerside heading attribute block.';

  @override
  String diagnosticMarkdownHeadingDuplicateId(String id) {
    return 'Duplicate heading ID \"$id\".';
  }

  @override
  String get diagnosticWritersideTopicH1ConvertedToChapter =>
      'Additional top-level H1 headings are treated as chapters.';

  @override
  String get diagnosticWritersideMarkdownTopicMissingTitle =>
      'Writerside Markdown topic has no H1 or front matter title.';

  @override
  String get diagnosticWritersideXmlTopicMissingTitle =>
      'XML topic is missing title.';

  @override
  String diagnosticWritersideTopicFileMissingTitle(String fileName) {
    return 'Topic \"$fileName\" is missing a title.';
  }

  @override
  String get diagnosticMarkdownFrontMatterMalformed =>
      'Front matter is not closed.';

  @override
  String get diagnosticMarkdownRawHtmlUnsafe => 'Unsafe HTML element.';

  @override
  String diagnosticMarkdownLinkUnresolvedTarget(String targetPath) {
    return 'Link target does not exist: $targetPath';
  }

  @override
  String diagnosticMarkdownLinkUnresolvedAnchor(String anchor) {
    return 'Anchor \"$anchor\" does not exist.';
  }

  @override
  String diagnosticMarkdownImageMissingAlt(String destination) {
    return 'Image \"$destination\" is missing alt text.';
  }

  @override
  String diagnosticMarkdownImageMissingFile(String destination) {
    return 'Image does not exist: $destination';
  }

  @override
  String diagnosticInvalidXml(String message) {
    return 'Invalid XML: $message';
  }

  @override
  String get diagnosticWritersideConfigInvalidRoot =>
      'writerside.cfg root must be <ihp>.';

  @override
  String get diagnosticWritersideConfigMissingSnippetsSrc =>
      'snippets declaration is missing src.';

  @override
  String get diagnosticWritersideConfigMissingInstanceGroupsSrc =>
      'instance-groups declaration is missing src.';

  @override
  String diagnosticWritersideConfigInvalidKeymapsMode(String mode) {
    return 'Unsupported keymaps mode: $mode';
  }

  @override
  String get diagnosticWritersideConfigMissingInstanceSrc =>
      'Instance declaration is missing src.';

  @override
  String get diagnosticWritersideConfigMissingInstance =>
      'writerside.cfg does not register an instance.';

  @override
  String get diagnosticWritersideTreeInvalidRoot =>
      '.tree root must be <instance-profile>.';

  @override
  String get diagnosticWritersideTreeMissingId =>
      'Instance profile is missing id.';

  @override
  String diagnosticWritersideTreeIdMismatch(String id) {
    return 'Tree file stem does not match instance id \"$id\".';
  }

  @override
  String get diagnosticWritersideTreeMissingStartPage =>
      'Non-library instance is missing start-page.';

  @override
  String diagnosticWritersideStartPageMissing(String startPage) {
    return 'Start page \"$startPage\" does not exist.';
  }

  @override
  String diagnosticWritersideTreeDuplicateTopic(String topic) {
    return 'Topic \"$topic\" appears more than once in this instance TOC.';
  }

  @override
  String get diagnosticWritersideVariableMalformedDeclaration =>
      'Variable declaration must have name and value.';

  @override
  String diagnosticWritersideVariableDuplicateName(String name) {
    return 'Variable \"$name\" is declared more than once.';
  }

  @override
  String get diagnosticWritersideCategoryMissingId => 'Category is missing id.';

  @override
  String diagnosticWritersideCategoryDuplicateId(String id) {
    return 'Category \"$id\" is declared more than once.';
  }

  @override
  String diagnosticWritersideCategoryDuplicateOrder(String order) {
    return 'Category order \"$order\" is declared more than once.';
  }

  @override
  String get diagnosticWritersideTopicInvalidRoot =>
      '.topic root must be <topic>.';

  @override
  String get diagnosticWritersideTopicMissingRootId =>
      'XML topic is missing root id.';

  @override
  String diagnosticWritersideTopicRootIdMismatch(String id, String expectedId) {
    return 'XML topic root id \"$id\" must match filename \"$expectedId\".';
  }

  @override
  String diagnosticWritersideTopicDuplicateElementId(String elementId) {
    return 'Element id \"$elementId\" appears more than once.';
  }

  @override
  String get diagnosticWritersideTopicAnchorMissingHref =>
      '<a> is missing href.';

  @override
  String get diagnosticWritersideConfigMissing =>
      'Writerside mode requires writerside.cfg.';

  @override
  String diagnosticWritersideConfigMissingBuildConfigDirectory(
    String relativePath,
  ) {
    return 'Configured build config directory is missing: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingApiSpecificationsDirectory(
    String relativePath,
  ) {
    return 'Configured API specifications directory is missing: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingSnippetsDirectory(
    String relativePath,
  ) {
    return 'Configured snippets directory is missing: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingVarsFile(String relativePath) {
    return 'Configured variables file is missing: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingCategoriesFile(String relativePath) {
    return 'Configured categories file is missing: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceGroupsFile(
    String relativePath,
  ) {
    return 'Configured instance groups file is missing: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceTree(String source) {
    return 'Registered instance tree \"$source\" does not exist.';
  }

  @override
  String diagnosticWritersideTopicReadFailed(String error) {
    return 'Could not read topic file: $error';
  }

  @override
  String diagnosticWritersideDefaultTopicsDirectoryMissing(
    String relativePath,
  ) {
    return 'Default topics directory is missing: $relativePath';
  }

  @override
  String diagnosticWritersideTopicsDirectoryMissing(String relativePath) {
    return 'Configured topics directory is missing: $relativePath';
  }

  @override
  String diagnosticWritersideImagesDirectoryMissing(String relativePath) {
    return 'Configured images directory is missing: $relativePath';
  }

  @override
  String diagnosticWritersideTopicDuplicateId(String id) {
    return 'Element id \"$id\" appears more than once.';
  }

  @override
  String diagnosticWritersideWebFileNameInvalid(
    String instanceId,
    String webFileName,
    String topic,
  ) {
    return 'Instance \"$instanceId\" publishes invalid web filename \"$webFileName\" for topic \"$topic\".';
  }

  @override
  String diagnosticWritersideWebFileNameCollision(
    String instanceId,
    String webFileName,
    String firstTopic,
    String secondTopic,
  ) {
    return 'Instance \"$instanceId\" publishes both \"$firstTopic\" and \"$secondTopic\" as \"$webFileName\".';
  }

  @override
  String diagnosticWritersideTreeMissingTopic(String topic) {
    return 'TOC references missing topic \"$topic\".';
  }

  @override
  String diagnosticWritersideTreeInvalidHref(String href) {
    return 'External href \"$href\" is invalid.';
  }

  @override
  String diagnosticWritersideVariableUnresolved(String name) {
    return 'Variable \"%$name%\" is not declared.';
  }

  @override
  String diagnosticWritersideTopicLinkUnresolved(String destination) {
    return 'Topic link \"$destination\" does not resolve.';
  }

  @override
  String diagnosticWritersideAnchorUnresolved(
    String anchor,
    String targetName,
  ) {
    return 'Anchor \"$anchor\" does not exist in \"$targetName\".';
  }

  @override
  String get diagnosticWritersideIncludeMissingFrom =>
      '<include> is missing the from attribute.';

  @override
  String diagnosticWritersideIncludeSourceMissing(String from) {
    return 'Include source \"$from\" does not exist.';
  }

  @override
  String diagnosticWritersideIncludeElementMissing(
    String elementId,
    String from,
  ) {
    return 'Include element \"$elementId\" does not exist in \"$from\".';
  }

  @override
  String diagnosticWritersideCategoryUnresolved(String ref) {
    return 'Seealso category \"$ref\" is not declared.';
  }

  @override
  String diagnosticWritersideTopicAmbiguousReference(String reference) {
    return 'Topic reference \"$reference\" is ambiguous.';
  }

  @override
  String diagnosticUnknown(String code) {
    return 'Unknown diagnostic: $code';
  }

  @override
  String get close => 'Close';

  @override
  String get git => 'Git';

  @override
  String get gitDiff => 'Git diff';

  @override
  String get gitShowDiff => 'Show diff';

  @override
  String gitDiffHunkRange(String oldRange, String newRange) {
    return 'old $oldRange → new $newRange';
  }

  @override
  String get gitDiffNoLines => 'no lines';

  @override
  String get gitUnavailableTitle => 'Git is unavailable';

  @override
  String gitUnavailableMessage(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'other':
          'Install Git or configure BusyMark to use an available Git executable. $reason',
    });
    return '$_temp0';
  }

  @override
  String get gitOperationsRequireTrust =>
      'Git operations require workspace trust.';

  @override
  String get gitManageBranches => 'Manage branches';

  @override
  String get gitTrustRequiredTitle => 'Trust this workspace for Git?';

  @override
  String get gitTrustRequiredMessage =>
      'BusyMark can inspect limited repository metadata without trust. Granting trust enables Git operations for this repository that may execute configured hooks, filters, credential helpers, and signing tools.';

  @override
  String get gitTrustWorkspace => 'Trust workspace';

  @override
  String get gitNotRepositoryTitle => 'Not a Git repository';

  @override
  String get gitNotRepositoryMessage =>
      'This workspace is not inside a Git repository.';

  @override
  String get gitInitializeRepository => 'Initialize repository';

  @override
  String get gitDetachedHead => 'Detached HEAD';

  @override
  String gitDetachedHeadAt(String commit) {
    return 'Detached at $commit';
  }

  @override
  String get gitNoUpstream => 'No upstream';

  @override
  String gitAheadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unpushed commits',
      one: '1 unpushed commit',
    );
    return '$_temp0';
  }

  @override
  String gitBehindCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commits to pull',
      one: '1 commit to pull',
    );
    return '$_temp0';
  }

  @override
  String get gitClean => 'Clean';

  @override
  String get gitConflicts => 'Conflicts';

  @override
  String get gitChanges => 'Changes';

  @override
  String get gitStaged => 'Staged';

  @override
  String get gitUnstaged => 'Unstaged';

  @override
  String get gitHistory => 'History';

  @override
  String get gitBranches => 'Branches';

  @override
  String get gitActions => 'Git actions';

  @override
  String get gitPull => 'Pull';

  @override
  String get gitFetch => 'Fetch';

  @override
  String get gitPush => 'Push';

  @override
  String get gitCommit => 'Commit';

  @override
  String get gitSelectForCommit => 'Stage file';

  @override
  String get gitRemoveFromCommit => 'Unstage file';

  @override
  String get gitDiscard => 'Rollback';

  @override
  String get gitOpenFile => 'Open file';

  @override
  String get gitMarkResolved => 'Mark resolved';

  @override
  String get gitUntracked => 'Untracked';

  @override
  String get gitCommitMessage => 'Commit message';

  @override
  String get gitCommitSelectedFiles => 'Selected files';

  @override
  String get gitCommitNoSelectedFiles =>
      'Stage at least one file before committing.';

  @override
  String gitStagedFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staged files',
      one: '1 staged file',
    );
    return '$_temp0';
  }

  @override
  String get gitOutsideWorkspace => 'Outside workspace';

  @override
  String get gitCommitMessageRequired => 'Enter a commit message.';

  @override
  String get gitCreateBranch => 'Create branch';

  @override
  String get gitNewBranch => 'New Branch';

  @override
  String get gitBranchName => 'Branch name';

  @override
  String get gitSwitchBranch => 'Switch';

  @override
  String get gitNoChanges => 'No changes';

  @override
  String get gitNoHistory => 'No history';

  @override
  String get gitNoBranches => 'No branches';

  @override
  String get gitNoDiff => 'No diff to show';

  @override
  String get gitBinaryFile =>
      'Binary file. BusyMark does not render binary patches.';

  @override
  String gitBinaryFileInfo(int size) {
    return 'Binary file ($size bytes). BusyMark does not render binary patches.';
  }

  @override
  String get gitUnsavedChangesBanner =>
      'Unsaved editor changes are not included until saved.';

  @override
  String get gitConfirmDiscardTitle => 'Discard Git changes?';

  @override
  String gitConfirmDiscardTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'All staged and unstaged changes in the selected tracked files will be restored to HEAD.',
      one:
          'All staged and unstaged changes in the selected tracked file will be restored to HEAD.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardUntracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The selected untracked files will be deleted.',
      one: 'The selected untracked file will be deleted.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardMixed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The selected files will be restored or deleted based on their Git status.',
      one:
          'The selected file will be restored or deleted based on its Git status.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmSwitchBranchTitle(String branch) {
    return 'Switch to $branch?';
  }

  @override
  String get gitConfirmSwitchBranchMessage =>
      'BusyMark will reload the workspace from disk after Git switches branches.';

  @override
  String get gitConfirmPushSetUpstreamTitle => 'Set upstream branch?';

  @override
  String gitConfirmPushSetUpstreamMessage(String branch) {
    return 'This branch has no upstream. BusyMark can push $branch and set its upstream when exactly one remote is configured.';
  }

  @override
  String get gitProjectHistory => 'Project History';

  @override
  String get gitFileHistory => 'File History';

  @override
  String get gitFileHistoryRequiresOpenFile =>
      'File History requires an open Markdown file.';

  @override
  String get gitLoadMore => 'Load More';

  @override
  String get gitChangesInCommit => 'Changes in this commit';

  @override
  String get gitCompareWithCurrent => 'Compare with current';

  @override
  String get gitRestoreVersion => 'Restore this version';

  @override
  String get gitConfirmRestoreTitle => 'Restore this file version?';

  @override
  String get gitConfirmRestoreMessage =>
      'BusyMark will replace the current working-tree file with the selected committed version. The restored file will remain unstaged.';

  @override
  String get gitCommitActions => 'Commit actions';

  @override
  String get gitResetCurrentBranchToHere => 'Reset current branch to here…';

  @override
  String gitResetCurrentBranchTitle(String branch, String commit) {
    return 'Reset $branch to $commit?';
  }

  @override
  String gitResetCurrentBranchMessage(String branch, String commit) {
    return 'This moves branch $branch to commit $commit. Choose how Git updates the index and working tree.';
  }

  @override
  String get gitReset => 'Reset';

  @override
  String get gitResetModeSoft => 'Soft';

  @override
  String get gitResetModeSoftDescription =>
      'Move the branch only. Keep the index and working tree unchanged; differences from the selected commit remain staged.';

  @override
  String get gitResetModeMixed => 'Mixed';

  @override
  String get gitResetModeMixedDescription =>
      'Move the branch and reset the index. Keep the working tree unchanged, leaving differences unstaged.';

  @override
  String get gitResetModeHard => 'Hard';

  @override
  String get gitResetModeHardDescription =>
      'Move the branch and reset the index and working tree. Tracked changes are discarded; obstructing untracked files may be deleted.';

  @override
  String get gitResetModeKeep => 'Keep';

  @override
  String get gitResetModeKeepDescription =>
      'Move the branch and reset tracked files while preserving local changes. Git aborts if those changes conflict with the reset.';

  @override
  String gitAdditionsDeletions(int additions, int deletions) {
    return '+$additions -$deletions';
  }

  @override
  String get fileActions => 'File actions';

  @override
  String get actions => 'Actions';

  @override
  String get gitStatusAdded => 'Added';

  @override
  String get gitStatusDeleted => 'Deleted';

  @override
  String get gitStatusRenamed => 'Renamed';

  @override
  String get gitStatusCopied => 'Copied';

  @override
  String get gitStatusUntracked => 'Untracked';

  @override
  String get gitStatusConflicted => 'Conflicted';

  @override
  String get gitStatusIgnored => 'Ignored';

  @override
  String get gitStatusTypeChanged => 'Type changed';

  @override
  String get gitStatusModified => 'Modified';

  @override
  String get gitStatusUnknown => 'Unknown';

  @override
  String get gitErrorUnavailable => 'Git is unavailable.';

  @override
  String get gitErrorNotRepository => 'This workspace is not a Git repository.';

  @override
  String get gitErrorUnsafePath => 'BusyMark blocked an unsafe Git path.';

  @override
  String get gitErrorInvalidBranchName => 'Enter a valid branch name.';

  @override
  String get gitErrorNoRemote => 'No Git remote is configured.';

  @override
  String get gitErrorNoUpstream => 'No upstream branch is configured.';

  @override
  String get gitErrorMultipleRemotes =>
      'Multiple remotes are configured. Choose an upstream outside this BusyMark version.';

  @override
  String get gitErrorDirtyWorkspace =>
      'Save or discard BusyMark editor changes before switching branches.';

  @override
  String get gitErrorResetDirtyWorkspace =>
      'Save or discard BusyMark editor changes before resetting the current branch.';

  @override
  String get gitErrorRestoreStagedFile =>
      'Unstage this file before restoring a historical version.';

  @override
  String get gitErrorResetDetachedHead =>
      'Check out a branch before resetting it.';

  @override
  String get gitErrorDiverged =>
      'Branch has diverged. Resolve merge or rebase outside this BusyMark version.';

  @override
  String get gitErrorAuthorIdentity =>
      'Git needs an author name and email address before it can commit.';

  @override
  String get gitAuthorIdentityTitle => 'Git Author Identity';

  @override
  String get gitAuthorIdentityMessage =>
      'Enter the identity Git should record on commits. BusyMark will save it and retry this commit.';

  @override
  String get gitAuthorName => 'Name';

  @override
  String get gitAuthorEmail => 'Email';

  @override
  String get gitAuthorIdentityGlobal => 'Use for all repositories';

  @override
  String get gitAuthorIdentityGlobalDescription =>
      'When installed as a Snap, this applies to repositories opened in BusyMark.';

  @override
  String get gitSaveIdentityAndCommit => 'Save and Commit';

  @override
  String get gitErrorAuthentication => 'Git authentication failed.';

  @override
  String get gitErrorNetwork => 'Git network operation failed.';

  @override
  String get gitErrorConflict => 'Git reported unresolved conflicts.';

  @override
  String get gitErrorCommandFailed => 'Git command failed.';

  @override
  String get syntaxReference => 'Syntax Reference';

  @override
  String get syntaxReferenceMarkdownBlocks => 'Markdown Blocks';

  @override
  String get syntaxReferenceMarkdownBlocksDescription =>
      'Block structures supported in Markdown source and preview.';

  @override
  String get syntaxReferenceInlineFormatting => 'Inline Markdown';

  @override
  String get syntaxReferenceInlineFormattingDescription =>
      'Formatting that can appear inside paragraphs, list items, and table cells.';

  @override
  String get syntaxReferenceRawHtmlBlocks => 'Raw HTML Blocks';

  @override
  String get syntaxReferenceRawHtmlBlocksDescription =>
      'Safe block-level HTML tags rendered through BusyMark preview widgets.';

  @override
  String get syntaxReferenceRawHtmlInline => 'Raw HTML Inline Tags';

  @override
  String get syntaxReferenceRawHtmlInlineDescription =>
      'Safe inline HTML tags rendered without showing literal tags.';

  @override
  String get syntaxReferenceHeadings => 'Headings';

  @override
  String get syntaxReferenceParagraphs => 'Paragraphs';

  @override
  String get syntaxReferenceLists => 'Lists';

  @override
  String get syntaxReferenceHtmlContainers => 'Containers';

  @override
  String get syntaxReferenceHtmlTextBlocks => 'Text blocks';

  @override
  String get syntaxReferenceHtmlFigures => 'Figures and images';

  @override
  String get syntaxReferenceHtmlPreformatted => 'Preformatted code';

  @override
  String get syntaxReferenceHtmlDisclosure => 'Disclosure blocks';

  @override
  String get syntaxReferenceHtmlDescriptionLists => 'Description lists';

  @override
  String get syntaxReferenceHtmlFormattingTags => 'Formatting tags';

  @override
  String get syntaxReferenceHtmlInlineCodeTags => 'Inline code tags';

  @override
  String get syntaxReferenceHtmlNeutralInlineTags => 'Semantic text tags';

  @override
  String get syntaxReferenceSanitizedPreviewDescription =>
      'Allowed HTML is converted to BusyMark preview blocks, not rendered in a browser.';

  @override
  String get syntaxReferenceSourcePreservedDescription =>
      'Unedited raw HTML is saved back exactly as source text.';

  @override
  String get syntaxReferenceMarkdownInsideHtmlDescription =>
      'Markdown markers inside raw HTML render as literal text.';

  @override
  String get syntaxReferenceBlockedContentDescription =>
      'Scripts, styles, frames, forms, SVG, MathML, events, and unsafe attributes are blocked.';

  @override
  String get syntaxReferenceSafeUrlsDescription =>
      'Links allow http, https, mailto, tel, relative, and fragment URLs; unsafe schemes are blocked.';

  @override
  String get syntaxReferenceCategory => 'Category';

  @override
  String get syntaxReferenceCategoryHtml => 'HTML';

  @override
  String get syntaxReferenceCategoryDiagramsAndApi => 'Diagrams and API';

  @override
  String get syntaxReferenceCategoryMathematics => 'Mathematics';

  @override
  String get syntaxReferenceExample => 'Example';

  @override
  String get syntaxReferenceIdentifiers => 'Identifiers and aliases';

  @override
  String get syntaxReferenceScope => 'Scope';

  @override
  String get syntaxReferenceLimitation => 'BusyMark limitation';

  @override
  String get syntaxReferenceOfficialDocumentation => 'Official documentation';

  @override
  String get syntaxReferenceScopeWritersideMarkdown =>
      'Writerside Markdown only';

  @override
  String get syntaxReferenceScopeWritersideMarkdownAndXml =>
      'Writerside Markdown and Writerside XML only';

  @override
  String get syntaxReferenceMarkdownDescription =>
      'The core Markdown forms BusyMark can author and preview.';

  @override
  String get syntaxReferenceParagraphExample => 'A paragraph of text.';

  @override
  String get syntaxReferenceTableLimitation =>
      'Tables use GitHub Flavored Markdown pipe syntax.';

  @override
  String get syntaxReferenceHardBreakIdentifiers =>
      'two trailing spaces, \\, <br>';

  @override
  String get syntaxReferenceHtmlDescription =>
      'BusyMark accepts a focused safe subset of raw HTML in Markdown source.';

  @override
  String get syntaxReferenceDiagramsDescription =>
      'Fenced Mermaid, PlantUML, D2, and OpenAPI work in Markdown source. Fence identifiers are case-insensitive, and BusyMark preserves their original spelling.';

  @override
  String get syntaxReferenceMermaid => 'Mermaid';

  @override
  String get syntaxReferencePlantUml => 'PlantUML';

  @override
  String get syntaxReferenceD2 => 'D2';

  @override
  String get syntaxReferenceOpenApi => 'OpenAPI';

  @override
  String get syntaxReferenceOpenApiLimitation =>
      'Use fenced YAML or JSON content. BusyMark does not treat an arbitrary whole-file YAML or JSON document as an OpenAPI reference.';

  @override
  String get syntaxReferenceSemanticDiagramBlocks =>
      'Semantic diagram code blocks';

  @override
  String get syntaxReferenceSemanticDiagramLimitation =>
      'Semantic code-block and src forms support Mermaid, PlantUML, and D2, not OpenAPI, and only inside Writerside projects.';

  @override
  String get syntaxReferenceReferencedDiagramSource =>
      'Referenced diagram source';

  @override
  String get syntaxReferenceReferencedDiagramLimitation =>
      'Paths must be relative and remain inside the opened Writerside project; the fence-plus-src form is Writerside Markdown only.';

  @override
  String get syntaxReferenceMathematicsDescription =>
      'BusyMark supports TeX expressions, not complete TeX or LaTeX documents.';

  @override
  String get syntaxReferenceInlineMath => 'Inline math';

  @override
  String get syntaxReferenceGithubMath => 'GitHub dollar/backtick math';

  @override
  String get syntaxReferenceDisplayMath => 'Display math';

  @override
  String get syntaxReferenceMathFence => 'math fence';

  @override
  String get syntaxReferenceTexFence => 'tex fence';

  @override
  String get syntaxReferenceMathDelimitersLimitation =>
      'BusyMark does not recognize \\(...\\) or \\[...\\] as Markdown math delimiters.';

  @override
  String get syntaxReferenceTexFenceLimitation =>
      'Outside Writerside mode, a tex fence remains an ordinary code block.';

  @override
  String get syntaxReferenceWritersideMathElement => 'Writerside math element';

  @override
  String get syntaxReferenceWritersideMathElementLimitation =>
      'The math element is semantic Writerside syntax, not permitted raw HTML MathML.';

  @override
  String get syntaxReferenceSemanticTexBlock => 'Semantic TeX code block';

  @override
  String get syntaxReferenceWritersideDescription =>
      'These focused extensions are interpreted only inside opened Writerside projects.';

  @override
  String get syntaxReferenceAdmonitionBlockquote => 'Admonition blockquote';

  @override
  String get syntaxReferenceAdmonitionLimitation =>
      'A plain blockquote is a tip in Writerside Markdown; it remains an ordinary quote in ordinary Markdown.';

  @override
  String get syntaxReferenceSemanticAdmonitions => 'Semantic admonitions';

  @override
  String get syntaxReferenceSemanticMarkupLimitation =>
      'Ordinary Markdown does not interpret these Writerside semantic elements.';

  @override
  String get syntaxReferenceCollapsibleHeading => 'Collapsible heading';

  @override
  String get syntaxReferenceCollapsibleCode => 'Collapsible code fence';

  @override
  String get syntaxReferenceSemanticCollapsibles =>
      'Semantic collapsible content';

  @override
  String get syntaxReferenceSemanticCollapsiblesLimitation =>
      'BusyMark supports collapsible chapter, procedure, code-block, and definition-list forms, not the full Writerside catalog.';

  @override
  String get syntaxReferenceSemanticCodeBlocks =>
      'Semantic code blocks for math and diagrams';

  @override
  String get syntaxReferenceVideo => 'Writerside video';

  @override
  String get syntaxReferenceVideoLimitation =>
      'Local video uses a local preview-src image; hosted video sources must be supported HTTPS YouTube or Vimeo URLs.';

  @override
  String get exportAsPdf => 'Export as PDF';

  @override
  String get pdfExportDescription =>
      'Choose the page layout for a polished, self-contained PDF.';

  @override
  String get pdfRemoteImagesNote =>
      'Remote images are not downloaded during export. Local images are included when available.';

  @override
  String get pdfPageSize => 'Page size';

  @override
  String get pdfPageSizeA4 => 'A4';

  @override
  String get pdfPageSizeLetter => 'Letter';

  @override
  String get pdfOrientation => 'Orientation';

  @override
  String get pdfPortrait => 'Portrait';

  @override
  String get pdfLandscape => 'Landscape';

  @override
  String get pdfMargins => 'Margins';

  @override
  String get pdfMarginNarrow => 'Narrow';

  @override
  String get pdfMarginNormal => 'Normal';

  @override
  String get pdfMarginWide => 'Wide';

  @override
  String get pdfIncludePageNumbers => 'Include page numbers';

  @override
  String get export => 'Export';

  @override
  String get exportFormat => 'Output format';

  @override
  String get exportingPdf => 'Exporting PDF…';

  @override
  String get fileTypePdf => 'PDF document';

  @override
  String pdfExported(String fileName) {
    return '$fileName was exported.';
  }

  @override
  String pdfExportedWithWarnings(String fileName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$fileName was exported with $_temp0.';
  }

  @override
  String get pdfExportUnavailable =>
      'The PDF export component is missing. Reinstall BusyMark and try again.';

  @override
  String get pdfExportTimedOut => 'PDF export took too long and was stopped.';

  @override
  String get pdfExportFailed =>
      'BusyMark could not export this document as PDF.';

  @override
  String get visualizationRendering => 'Rendering…';

  @override
  String get visualizationStale => 'Showing the last valid render';

  @override
  String get visualizationShowSource => 'Show source';

  @override
  String get visualizationShowRender => 'Show render';

  @override
  String get visualizationFitWidth => 'Fit to width';

  @override
  String get visualizationSaveImage => 'Save image';

  @override
  String get visualizationCopyImage => 'Copy image';

  @override
  String get visualizationImageCopied => 'Image copied';

  @override
  String get visualizationOpenApiReference => 'Open API Reference';

  @override
  String get visualizationValid => 'Valid';

  @override
  String get visualizationInvalid => 'Invalid';

  @override
  String get visualizationServers => 'Servers';

  @override
  String get visualizationPaths => 'Paths';

  @override
  String get visualizationOperations => 'Operations';

  @override
  String get visualizationTags => 'Tags';

  @override
  String get visualizationNoOperations => 'No matching operations';

  @override
  String get visualizationSearchOperations => 'Search operations';

  @override
  String get visualizationRenderFailed =>
      'This visualization could not be rendered.';

  @override
  String get visualizationRetry => 'Retry';

  @override
  String visualizationSaved(String fileName) {
    return 'Saved $fileName';
  }

  @override
  String get shortcutExportPdfDescription =>
      'Export the active document or Writerside module as a PDF.';

  @override
  String get instances => 'Instances';

  @override
  String get newInstance => 'New instance';

  @override
  String get newTocLibrary => 'New TOC library';

  @override
  String get editInstance => 'Edit instance';

  @override
  String get openTocFile => 'Open TOC File';

  @override
  String get createInstance => 'Create instance';

  @override
  String get createTocLibrary => 'Create TOC library';

  @override
  String get instanceContent => 'Content';

  @override
  String get instanceContentSource => 'Create from';

  @override
  String get emptyInstance => 'Empty instance';

  @override
  String get markdownFiles => 'Local Markdown files';

  @override
  String get chooseMarkdownFolder => 'Choose Markdown folder';

  @override
  String get errorWritersideInstanceImportSourceRequired =>
      'Choose a folder containing Markdown files.';

  @override
  String get instanceAppearance => 'Appearance';

  @override
  String get instanceColor => 'Icon color';

  @override
  String get instanceVersion => 'Version';

  @override
  String instanceVersionInherited(String version) {
    return 'The project version is $version when this field is empty.';
  }

  @override
  String get instanceWebPath => 'Web path';

  @override
  String get instanceStatus => 'Status';

  @override
  String get instanceStatusRelease => 'Release';

  @override
  String get instanceStatusEap => 'Early access';

  @override
  String get instanceStatusDeprecated => 'Deprecated';

  @override
  String get allowSearchEngineIndexing => 'Allow search engine indexing';

  @override
  String get allowSearchEngineIndexingDescription =>
      'Allow external search engines to index this output.';

  @override
  String get offlineArtifact => 'Offline artifact';

  @override
  String get offlineArtifactDescription =>
      'Bundle resources so the built documentation is self-contained.';

  @override
  String get instanceOutputSettings => 'Output settings';

  @override
  String get markdownImportSource => 'Markdown source';

  @override
  String get markdownImportFiles => 'Markdown files';

  @override
  String get selectNone => 'Select none';

  @override
  String markdownFilesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Markdown files found',
      one: '1 Markdown file found',
    );
    return '$_temp0';
  }

  @override
  String get noMarkdownFilesFound =>
      'No Markdown files were found in this directory.';

  @override
  String get copyReferencedMedia => 'Copy referenced media';

  @override
  String get copyReferencedMediaDescription =>
      'Copy local images and video referenced by the selected files while preserving relative paths.';

  @override
  String get instanceIdRenameWarningTitle => 'Rename instance ID?';

  @override
  String instanceIdRenameWarning(String oldId, String newId) {
    return 'BusyMark will rename the .tree file and update Writerside project references from “$oldId” to “$newId”. Publication scripts are not changed and must be updated separately.';
  }

  @override
  String get renameAndUpdateReferences => 'Rename and update references';

  @override
  String get tocLibraryDescription =>
      'A TOC library stores reusable sections and does not produce its own output.';

  @override
  String get defaultTocLibraryName => 'Shared TOC';

  @override
  String get instanceColorAutomatic => 'Automatic';

  @override
  String get instanceColorBlue => 'Blue';

  @override
  String get instanceColorGreen => 'Green';

  @override
  String get instanceColorOrange => 'Orange';

  @override
  String get instanceColorPurple => 'Purple';

  @override
  String get instanceColorRed => 'Red';

  @override
  String get instanceColorTeal => 'Teal';

  @override
  String get instanceColorYellow => 'Yellow';

  @override
  String get errorWritersideInstanceNameRequired => 'Enter an instance name.';

  @override
  String errorWritersideInstanceIdExists(String id) {
    return 'An instance with ID “$id” already exists.';
  }

  @override
  String errorWritersideInstanceTreeExists(String path) {
    return 'The instance tree already exists: $path';
  }

  @override
  String errorWritersideInstanceImportSourceMissing(String path) {
    return 'The Markdown source directory does not exist: $path';
  }

  @override
  String get errorWritersideInstanceImportSelectionRequired =>
      'Select at least one Markdown file to import.';

  @override
  String errorWritersideInstanceImportFileInvalid(String path) {
    return 'This is not a readable Markdown file inside the selected source: $path';
  }

  @override
  String errorWritersideInstanceImportTargetExists(String path) {
    return 'Import would overwrite an existing project file: $path';
  }

  @override
  String get errorWritersideInstanceFilesChanged =>
      'Instance files changed on disk. Review them and try again.';

  @override
  String errorWritersideInstanceRollbackFailed(String paths) {
    return 'BusyMark could not completely roll back the instance change. Review these files before continuing: $paths';
  }

  @override
  String get errorWritersideInstanceLibraryImport =>
      'A TOC library cannot import Markdown topics.';

  @override
  String get errorWritersideInstanceWebPathInvalid =>
      'The web path must be a single line.';

  @override
  String get errorWritersideInstanceConfigurationInvalid =>
      'The Writerside instance configuration is invalid. Correct its diagnostics and try again.';

  @override
  String get errorWritersideInstanceTemporaryFile =>
      'BusyMark could not stage the instance changes safely.';

  @override
  String diagnosticWritersideTreeInvalidStatus(String status) {
    return 'Unknown instance status “$status”. Use release, eap, or deprecated.';
  }

  @override
  String diagnosticWritersideDuplicateInstanceId(String id) {
    return 'The instance ID “$id” is used by more than one tree file.';
  }

  @override
  String get diagnosticWritersideBuildProfilesInvalidRoot =>
      'buildprofiles.xml must have a <buildprofiles> root element.';

  @override
  String diagnosticWritersideBuildProfilesInvalidBoolean(
    String name,
    String value,
  ) {
    return 'The $name value “$value” must be true or false.';
  }

  @override
  String get diagnosticWritersideBuildProfileMissingInstance =>
      'A <build-profile> element must specify an instance ID.';

  @override
  String get diagnosticWritersideTreeInvalidInclude =>
      'A tree <include> must specify both from and element-id.';

  @override
  String get diagnosticWritersideTreeMissingSnippetId =>
      'A tree <snippet> must specify an id.';

  @override
  String get diagnosticWritersideTreeInvalidCrossInstanceReference =>
      'A cross-instance TOC reference must specify both ref and in.';

  @override
  String get diagnosticWritersideTreeConflictingTargets =>
      'A TOC element cannot target more than one topic, reference, link, or redirect.';

  @override
  String diagnosticWritersideTreeDuplicateElementId(String id) {
    return 'Tree element ID “$id” is declared more than once.';
  }

  @override
  String get diagnosticWritersideInstanceGroupsInvalidRoot =>
      'The instance groups file must have an <instance-groups> root element.';

  @override
  String get diagnosticWritersideInstanceGroupInvalid =>
      'An instance group must specify a non-empty id and instances list.';

  @override
  String diagnosticWritersideInstanceGroupDuplicateId(String id) {
    return 'Instance group ID “$id” is declared more than once.';
  }

  @override
  String diagnosticWritersideExternalTreeInclude(
    String source,
    String id,
    String origin,
  ) {
    return 'TOC include “$source#$id” belongs to external module “$origin” and cannot be expanded in this workspace.';
  }

  @override
  String diagnosticWritersideTreeIncludeElementMissing(
    String source,
    String id,
  ) {
    return 'Tree element “$id” does not exist in registered tree “$source”.';
  }

  @override
  String diagnosticWritersideTreeCircularInclude(String source, String id) {
    return 'Tree include “$source#$id” creates a cycle.';
  }

  @override
  String diagnosticWritersideUnknownInstanceGroup(String group) {
    return 'Instance condition references unknown group “@$group”.';
  }

  @override
  String diagnosticWritersideReferenceInstanceMissing(String instance) {
    return 'Cross-instance reference targets unknown instance “$instance”.';
  }

  @override
  String diagnosticWritersideReferenceTopicMissing(
    String topic,
    String instance,
  ) {
    return 'Topic “$topic” is not in referenced instance “$instance”.';
  }

  @override
  String get download => 'Download';

  @override
  String get exportWritersideAsPdf => 'Export Writerside as PDF';

  @override
  String get writersidePdfContent => 'Export content';

  @override
  String get writersidePdfPage => 'Page';

  @override
  String get exportingWritersidePdf => 'Exporting Writerside PDF…';

  @override
  String get ai => 'AI';

  @override
  String get aiLocalOllama => 'Local Ollama';

  @override
  String get aiDisabled => 'Disabled';

  @override
  String get aiExplicitEditingDescription =>
      'AI editing is explicit. BusyMark sends only the context shown for the selected provider and never applies a proposal without review.';

  @override
  String get aiProvider => 'AI provider';

  @override
  String get aiDefaultProvider => 'Default provider';

  @override
  String get aiConfigureProvider => 'Configure provider';

  @override
  String get aiChooseProvider => 'Choose AI provider';

  @override
  String get aiOllamaEndpoint => 'Ollama endpoint';

  @override
  String get aiOllamaModel => 'Ollama model';

  @override
  String get aiTestConnection => 'Test connection';

  @override
  String get aiTestingConnection => 'Testing…';

  @override
  String aiConnectionReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count installed models found',
      one: '1 installed model found',
    );
    return 'Connected. $_temp0.';
  }

  @override
  String get aiNoModels => 'No model selected.';

  @override
  String get aiConnectionFailed =>
      'BusyMark could not verify AI text generation.';

  @override
  String get aiConfigureFirst =>
      'Enable an AI provider and verify a model in Settings → AI.';

  @override
  String get aiEditWithAi => 'Edit with AI';

  @override
  String get aiRefineWithAi => 'Refine with AI';

  @override
  String get aiInstruction => 'Instruction';

  @override
  String get aiChangeTarget => 'Content to modify';

  @override
  String get aiSharedContext => 'Context shared';

  @override
  String get aiTargetSelection => 'Selected content';

  @override
  String get aiTargetInsertAfterBlock => 'Insert after current block';

  @override
  String get aiTargetCurrentBlock => 'Current block';

  @override
  String get aiTargetCurrentSection => 'Current section';

  @override
  String get aiTargetCompleteDocument => 'Complete document';

  @override
  String get aiContextNone => 'No document context';

  @override
  String get aiContextSelection => 'Selected content';

  @override
  String get aiContextCurrentBlock => 'Current block';

  @override
  String get aiContextCurrentSection => 'Current section';

  @override
  String get aiContextCompleteDocument => 'Complete document';

  @override
  String get aiGenerating => 'Generating proposal…';

  @override
  String get aiProposal => 'AI proposal';

  @override
  String get aiGenerateProposal => 'Generate proposal';

  @override
  String aiContextDisclosure(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters',
      one: '1 character',
    );
    return 'The selected provider will receive $_temp0 from the displayed context.';
  }

  @override
  String get aiOriginal => 'Original';

  @override
  String get aiSuggested => 'Suggested';

  @override
  String get aiApplyProposal => 'Apply proposal';

  @override
  String aiTokenUsage(int input, int output) {
    return '$input input tokens · $output output tokens';
  }

  @override
  String get aiStaleProposal =>
      'The document changed while this proposal was generated. Run the action again.';

  @override
  String get gitAiStagedChangesChanged =>
      'The staged changes changed while this commit message was generated. Run the action again.';

  @override
  String get aiViewContext => 'View context sent';

  @override
  String get aiReviewExactContent => 'Review exact content';

  @override
  String get aiContentToChange => 'Content to change';

  @override
  String get aiContentSentToAi => 'Content sent to AI';

  @override
  String get aiApiKey => 'API key';

  @override
  String get aiApiKeyEnterHint => 'Enter a provider API key';

  @override
  String get aiReplaceApiKey => 'Replace API key';

  @override
  String get aiSaveApiKey => 'Add API key';

  @override
  String get aiRemoveApiKey => 'Remove API key';

  @override
  String get aiCredentialSaved =>
      'API key saved in the system credential store.';

  @override
  String get aiCredentialRemoved => 'The saved API key was removed.';

  @override
  String get aiModelRouting => 'Model routing';

  @override
  String get aiAutomaticRouting => 'Automatic by task';

  @override
  String get aiFixedModelRouting => 'Use selected model';

  @override
  String get aiPreferredModel => 'Preferred model';

  @override
  String get aiModel => 'Model';

  @override
  String aiUsageThisMonth(int requests, int input, int output) {
    return '$requests requests · $input input tokens · $output output tokens';
  }

  @override
  String aiCloudConsentTitle(String provider) {
    return 'Send content to $provider?';
  }

  @override
  String aiCloudConsentEnable(String provider) {
    return 'Enable $provider';
  }

  @override
  String get aiCloudConsentMessage =>
      'Only content shown in each AI review dialog is sent. Requests are stateless, proposals require review, and the API key is stored in the Linux system credential store.';

  @override
  String aiCloudConsentRequired(String provider) {
    return 'Confirm $provider data sharing in Settings → AI first.';
  }

  @override
  String aiGenerationVerified(String model, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count compatible models available',
      one: '1 compatible model available',
    );
    return 'Generation verified with $model. $_temp0.';
  }

  @override
  String get aiColdStartObserved => 'A local model cold start was observed.';

  @override
  String get aiNoCompatibleModels =>
      'No compatible text-generation model is available.';

  @override
  String get aiEnableProvider => 'Enable an AI provider first.';

  @override
  String get aiDraftCommitMessage => 'Draft commit message';

  @override
  String get aiDrafting => 'Drafting…';

  @override
  String get aiDraftWithAi => 'Draft with AI';

  @override
  String diagnosticMarkdownHeadingSkippedLevel(int level, int previousLevel) {
    return 'Heading level $level follows level $previousLevel; review the section nesting.';
  }

  @override
  String get diagnosticMarkdownLinkEmptyText =>
      'Link text is empty; provide an accessible name that describes its purpose.';

  @override
  String diagnosticMarkdownLinkReviewText(String text) {
    return 'Review whether the link text “$text” describes its purpose in context.';
  }

  @override
  String get diagnosticMarkdownTableEmptyHeader =>
      'Table header cells must identify their columns; complete each empty header.';

  @override
  String get mathRenderFailed =>
      'The mathematical expression could not be rendered.';

  @override
  String get inlineMath => 'Inline math';

  @override
  String get displayMath => 'Display math';

  @override
  String get goToDeclaration => 'Go to Declaration';

  @override
  String get findUsages => 'Find Usages';

  @override
  String get cannotRenameSymbol =>
      'The symbol cannot be renamed safely. Check the name and refresh the reference before trying again.';

  @override
  String get renameTopicFileInstead =>
      'Topic IDs come from their filenames. Use Rename Topic File in the Table of Contents or Files sidebar.';

  @override
  String get keyboardLayout => 'Keyboard layout';

  @override
  String get diagnosticWritersideUnsupported =>
      'Unsupported or malformed content is displayed as source.';

  @override
  String diagnosticWritersideSource(String reference, String reason) {
    return 'Cannot resolve source “$reference”: $reason';
  }

  @override
  String diagnosticWritersideLink(String destination) {
    return 'Link target is unavailable in this instance: $destination';
  }

  @override
  String diagnosticWritersideSchema(
    String element,
    String attribute,
    String reason,
  ) {
    return 'Invalid Writerside markup: $element, $attribute. $reason';
  }

  @override
  String get diagnosticWritersideLlmsTxt =>
      'Use <llms-txt>true</llms-txt> or <llms-txt>false</llms-txt>; single-file is no longer supported.';

  @override
  String diagnosticWritersideReference(String kind, String reference) {
    return 'Cannot resolve $kind: $reference';
  }

  @override
  String get exportAsHtml => 'Export as HTML…';

  @override
  String get fileTypeHtml => 'HTML document';

  @override
  String get exportingHtml => 'Exporting HTML…';

  @override
  String get htmlExported => 'HTML export complete';

  @override
  String get htmlExportFailed => 'HTML export failed';

  @override
  String get htmlKeepAssetsTogether =>
      'Keep the HTML file and its companion assets directory together when copying this export.';

  @override
  String get htmlInstanceDescription =>
      'Export one instance as linked offline pages. Choose a name for a dedicated output directory.';

  @override
  String get htmlInstance => 'Instance';

  @override
  String get htmlOwnedDirectoryOnly =>
      'Only a directory created by BusyMark HTML export can be replaced. Modified or unrelated files will be preserved.';

  @override
  String get showInFolder => 'Show in Folder';

  @override
  String sortTableColumn(String column) {
    return 'Sort $column';
  }

  @override
  String get exportReset => 'Reset to defaults';

  @override
  String get exportToc => 'Include table of contents';

  @override
  String get exportTocDepth => 'TOC depth';

  @override
  String get exportNumberHeadings => 'Number headings';

  @override
  String get exportLegal => 'US Legal';

  @override
  String get exportCustom => 'Custom';

  @override
  String get exportPageWidth => 'Page width (mm)';

  @override
  String get exportPageHeight => 'Page height (mm)';

  @override
  String get exportMarginTop => 'Top margin (mm)';

  @override
  String get exportMarginRight => 'Right margin (mm)';

  @override
  String get exportMarginBottom => 'Bottom margin (mm)';

  @override
  String get exportMarginLeft => 'Left margin (mm)';

  @override
  String get exportTypography => 'Typography';

  @override
  String get exportSans => 'Sans-serif';

  @override
  String get exportSerif => 'Serif';

  @override
  String get exportBodySize => 'Body font size';

  @override
  String get exportCodeSize => 'Code font size';

  @override
  String get exportRunningText => 'Header & Footer';

  @override
  String get exportHeader => 'Header';

  @override
  String get exportFooter => 'Footer';

  @override
  String get exportNone => 'None';

  @override
  String get exportDocumentTitle => 'Document title';

  @override
  String get exportBottomLeft => 'Bottom left';

  @override
  String get exportBottomCenter => 'Bottom center';

  @override
  String get exportBottomRight => 'Bottom right';

  @override
  String get exportFirstPage => 'Show header and footer on first page';

  @override
  String get exportAccent => 'Accent / link color';

  @override
  String get exportTheme => 'Theme';

  @override
  String get exportAutomatic => 'Automatic';

  @override
  String get exportLayout => 'Layout';

  @override
  String get exportContentWidth => 'Maximum content width';

  @override
  String get exportOutput => 'Output';

  @override
  String get exportPackaging => 'Packaging';

  @override
  String get exportSingleFile => 'Single HTML file';

  @override
  String get exportAssetsDirectory => 'HTML + assets directory';

  @override
  String get exportRemoteAudioPlayback => 'Allow external HTTPS audio playback';

  @override
  String get exportRemoteAudioPlaybackNote =>
      'External audio requires a network connection. Offline exports keep links to those recordings.';

  @override
  String get exportCustomCss => 'Custom stylesheet…';

  @override
  String get exportRemoveCss => 'Remove custom stylesheet';

  @override
  String get exportCssNote =>
      'Select an optional UTF-8 CSS file (up to 256 KiB). Imports, resource URLs, and executable or escaped CSS are not accepted. Styles are applied after BusyMark’s stylesheet. Remote resources are never fetched.';

  @override
  String get exportSitePackagingNote =>
      'Writerside keeps separate linked topic pages. Single-file mode embeds resources in each page.';

  @override
  String get exportInvalidGeometry =>
      'Leave at least 20 mm of content width and height after margins.';

  @override
  String get exportInvalidColor => 'Enter a color as #RRGGBB.';

  @override
  String get exportInvalidCss =>
      'Choose a readable UTF-8 .css file up to 256 KiB, without imports, resource URLs, HTML, or executable or escaped CSS.';

  @override
  String get clipboardHistory => 'Clipboard History';

  @override
  String get clipboardHistoryDescription =>
      'Open the session-local clipboard history.';

  @override
  String get clipboardCurrent => 'Current clipboard';

  @override
  String get clipboardCurrentExternal =>
      'Current clipboard from another application';

  @override
  String clipboardDestination(String name) {
    return 'Paste into $name';
  }

  @override
  String get clipboardSessionOnly => 'Stored for this BusyMark session only.';

  @override
  String get clipboardNoItems => 'Clipboard history is empty.';

  @override
  String get clipboardDisabled =>
      'Clipboard History collection is disabled in Settings.';

  @override
  String get clipboardUnavailable =>
      'The current clipboard content is unavailable or unsupported.';

  @override
  String get clipboardTooLarge => 'This clipboard item is too large to retain.';

  @override
  String get clipboardPastePlainText => 'Paste as Plain Text';

  @override
  String get clipboardClearAll => 'Clear Clipboard History';

  @override
  String get clipboardEntryText => 'Text';

  @override
  String get clipboardEntryRichText => 'Rich text';

  @override
  String get clipboardEntryImage => 'Image';

  @override
  String clipboardOrigin(String name) {
    return 'Copied from $name';
  }

  @override
  String get localHistory => 'Local History';

  @override
  String get localHistoryEllipsis => 'Local History…';

  @override
  String get localHistoryDescription =>
      'Show saved and automatic local revisions for the current document.';

  @override
  String get findLocalHistoryEllipsis => 'Find in Local History…';

  @override
  String get findLocalHistoryDescription =>
      'Search Local History documents and revision contents.';

  @override
  String get localHistoryNoDocuments => 'No documents have Local History yet.';

  @override
  String get localHistoryNoRevisions =>
      'This document has no Local History revisions.';

  @override
  String get localHistorySelectedRevision => 'Selected revision';

  @override
  String get localHistoryCurrentEditor => 'Current editor content';

  @override
  String get localHistoryCurrentDisk => 'Current content on disk';

  @override
  String get localHistoryMissingFile => 'The original file is missing.';

  @override
  String get localHistoryRestoreRevision => 'Restore Revision';

  @override
  String get localHistoryRestoreOriginalLocation =>
      'Restore to Original Location';

  @override
  String get localHistoryRestoreNewLocation => 'Restore to New Location…';

  @override
  String get localHistoryRestoreChange => 'Restore Change';

  @override
  String get markdownMoveFailed =>
      'Could not move the file. Check the source and destination and try again.';

  @override
  String get localHistoryComparisonFailed =>
      'Could not compare these versions.';

  @override
  String get localHistoryRestoreUnavailable =>
      'This change cannot be restored because the comparison is no longer current.';

  @override
  String get localHistoryComparisonSimplified =>
      'This large comparison is simplified. Restore individual changes is unavailable.';

  @override
  String localHistoryOlderChange(String text) {
    return 'Older revision change: $text';
  }

  @override
  String localHistoryCurrentChange(String text) {
    return 'Current content change: $text';
  }

  @override
  String get localHistoryDeleted => 'Deleted';

  @override
  String get localHistoryUntitled => 'Untitled';

  @override
  String get localHistoryClearDocument => 'Clear This Document’s History';

  @override
  String get localHistoryClearAll => 'Clear All Local History';

  @override
  String get localHistoryClearDocumentTitle => 'Clear document history?';

  @override
  String get localHistoryClearAllTitle => 'Clear all Local History?';

  @override
  String get localHistoryClearConfirmation =>
      'This permanently removes stored revisions. This action cannot be undone.';

  @override
  String get localHistoryWarningIndexRebuilt =>
      'The Local History index was damaged and rebuilt from intact revisions.';

  @override
  String localHistoryWarningUnsupportedFormat(String version) {
    return 'This Local History store uses unsupported format $version.';
  }

  @override
  String localHistoryWarningUnavailable(String detail) {
    return 'Local History is unavailable: $detail';
  }

  @override
  String get localHistoryWarningRecordingDisabled =>
      'Recording is disabled or this path is excluded. Re-enable recording before restoring.';

  @override
  String localHistoryWarningPathChange(String detail) {
    return 'Local History could not record the path change: $detail';
  }

  @override
  String localHistoryWarningDeletedPath(String detail) {
    return 'Local History could not retain the deleted path: $detail';
  }

  @override
  String get localHistoryWarningRevisionMissing =>
      'The selected revision is missing or damaged.';

  @override
  String localHistoryWarningRevisionRead(String detail) {
    return 'The selected revision cannot be read: $detail';
  }

  @override
  String localHistoryWarningCapture(String detail) {
    return 'Local History could not capture this revision: $detail';
  }

  @override
  String localHistoryRevisionAt(String reason, String timestamp) {
    return '$reason · $timestamp';
  }

  @override
  String get localHistoryReasonBaseline => 'Baseline';

  @override
  String get localHistoryReasonSaved => 'Saved';

  @override
  String get localHistoryReasonAutomaticCheckpoint => 'Automatic checkpoint';

  @override
  String get localHistoryReasonBeforeReload => 'Before reload';

  @override
  String get localHistoryReasonBeforeDiscard => 'Before discard';

  @override
  String get localHistoryReasonBeforeRestore => 'Before restore';

  @override
  String get localHistoryReasonBeforeDelete => 'Before delete';

  @override
  String get localHistoryReasonExternalChange => 'External change';

  @override
  String get settingsHistory => 'History';

  @override
  String get settingsClipboardHistoryTitle => 'Collect Clipboard History';

  @override
  String get settingsClipboardHistoryDescription =>
      'Keep copied and successfully pasted content for this BusyMark session only.';

  @override
  String get settingsLocalHistoryTitle => 'Record Local History';

  @override
  String get settingsLocalHistoryDescription =>
      'Store document revisions on this device for recovery and comparison.';

  @override
  String get settingsHistoryCheckpoint => 'Automatic checkpoint interval';

  @override
  String get settingsHistoryRetention => 'Retention age';

  @override
  String get settingsHistoryStorage => 'Maximum storage';

  @override
  String get settingsHistoryExcludedPaths => 'Excluded paths';

  @override
  String get settingsHistoryExcludedPathsHint => 'One absolute path per line';

  @override
  String settingsSecondsValue(int value) {
    return '$value seconds';
  }

  @override
  String settingsDaysValue(int value) {
    return '$value days';
  }

  @override
  String settingsMebibytesValue(int value) {
    return '$value MiB';
  }

  @override
  String get spelling => 'Spelling';

  @override
  String get automaticSpelling => 'Check spelling automatically';

  @override
  String get defaultSpellingLanguage => 'Default spelling language';

  @override
  String get projectSpellingLanguage => 'Project spelling language';

  @override
  String get chooseSpellingLanguage => 'Choose spelling language';

  @override
  String get spellingLanguageUnsetStatus => 'Language…';

  @override
  String get spellingOffStatus => 'Spelling Off';

  @override
  String get checkSpelling => 'Check Spelling';

  @override
  String get ignoreSpellingOnce => 'Ignore Once';

  @override
  String get ignoreSpellingDocument => 'Ignore All in This Document';

  @override
  String get addPersonalSpellingWord => 'Add to Personal Dictionary';

  @override
  String get addProjectSpellingWord => 'Add to Project Dictionary';

  @override
  String get inheritSpellingLanguage => 'Use project or application language';

  @override
  String get disableDocumentSpelling => 'Do not check spelling';

  @override
  String get importSpellingDictionary => 'Import Dictionary';

  @override
  String get personalSpellingDictionary => 'Personal Dictionary';

  @override
  String get projectSpellingDictionary => 'Project Dictionary';

  @override
  String get noSpellingErrors => 'No spelling errors';

  @override
  String get noSpellingSuggestions => 'No spelling suggestions';

  @override
  String get spellingWordCheckFailed => 'Could not check this word';

  @override
  String get spellingCheckFailed => 'Spelling check failed';

  @override
  String get spellingSettingsLoadFailed => 'Could not load spelling settings';

  @override
  String get retrySpellingSettings => 'Retry loading spelling settings';

  @override
  String get spellingCheckIncomplete => 'Spelling check is incomplete';

  @override
  String get spellingDictionaryNotInstalled => 'Dictionary not installed';

  @override
  String spellingDictionaryNotInstalledForLanguage(String dictionary) {
    return '$dictionary dictionary is not installed';
  }

  @override
  String spellingDictionaryNotInstalledWithSize(String size) {
    return 'Not installed · $size';
  }

  @override
  String get spellingDictionaryInstalled => 'Installed';

  @override
  String get installSpellingDictionary => 'Install dictionary';

  @override
  String get removeSpellingDictionary => 'Remove dictionary';

  @override
  String get cancelSpellingDictionaryInstall => 'Cancel dictionary download';

  @override
  String get retrySpellingDictionaryInstall => 'Retry dictionary installation';

  @override
  String spellingDictionaryDownloading(String size) {
    return 'Downloading $size…';
  }

  @override
  String get spellingDictionaryValidating => 'Validating dictionary…';

  @override
  String get spellingDictionaryInstallFailed =>
      'Dictionary installation failed — select to retry';

  @override
  String spellingDictionaryInstallPrompt(String dictionary, String size) {
    return 'Install $dictionary ($size)? After installation, it remains available offline until you remove it.';
  }

  @override
  String get spellingDictionaryUnavailable => 'Dictionary unavailable';

  @override
  String get spellingChecking => 'Checking spelling…';

  @override
  String exportInvalidRange(String field, String minimum, String maximum) {
    return '$field: enter a number between $minimum and $maximum.';
  }

  @override
  String get spellingDictionaryRecoveryConflict =>
      'The spelling dictionary changed externally. A recovery copy was preserved.';

  @override
  String get windowMinimize => 'Minimize';

  @override
  String get windowMaximize => 'Maximize';

  @override
  String get windowRestore => 'Restore';

  @override
  String get nextcloudNotes => 'Nextcloud Notes';

  @override
  String get nextcloudConnect => 'Connect';

  @override
  String get nextcloudReconnect => 'Reconnect';

  @override
  String get nextcloudDisconnect => 'Disconnect';

  @override
  String get nextcloudServer => 'Server URL';

  @override
  String get nextcloudSignInBrowser => 'Complete sign-in in your browser.';

  @override
  String get nextcloudFavorites => 'Favorites';

  @override
  String get nextcloudNewNote => 'New note';

  @override
  String get nextcloudSavedLocally => 'Saved locally · sync pending';

  @override
  String get nextcloudSyncing => 'Syncing';

  @override
  String get nextcloudSynced => 'Synced';

  @override
  String get nextcloudOffline => 'Offline';

  @override
  String get nextcloudLocked => 'Locked by server';

  @override
  String get nextcloudReconnectRequired => 'Reconnect required';

  @override
  String get nextcloudCreationUncertain => 'Creation outcome uncertain';

  @override
  String get nextcloudReadOnly => 'Read only';

  @override
  String get nextcloudTakeRemote => 'Take remote';

  @override
  String get nextcloudMerge => 'Merge';

  @override
  String get nextcloudDeleteNote => 'Delete note?';

  @override
  String get nextcloudWorkspaceReplaceUnavailable =>
      'Workspace replacement is unavailable for Nextcloud Notes. Replace within each note instead.';

  @override
  String get nextcloudSaveLocalCopy => 'Save local copy…';

  @override
  String get nextcloudDisconnectWarning =>
      'Removing this account deletes its cached notes and pending changes from this device. Synchronize first to retain pending work on the server.';

  @override
  String get nextcloudAttachmentRetryWarning =>
      'Retrying this attachment can leave an unused attachment on the server if the previous upload succeeded.';

  @override
  String get nextcloudAttachmentReference => 'Attachment reference on server';

  @override
  String get nextcloudAddAttachment => 'Add attachment…';

  @override
  String get nextcloudDeleteAttachmentWarning =>
      'Deleting this attachment makes its links in the note unavailable. Retained bytes can be recovered through local history.';

  @override
  String get nextcloudChooseConflictingAttributes =>
      'Choose each conflicting attribute.';

  @override
  String get nextcloudUseServerNote => 'Use this server note';

  @override
  String get nextcloudUseServerNoteExplanation =>
      'Links this draft to the selected server note, then synchronizes retained local changes. A matching request does not confirm who created the note.';

  @override
  String get nextcloudExactCandidate =>
      'Exact request match; identity is unconfirmed.';

  @override
  String get nextcloudPossibleCandidate =>
      'Possible sanitized request match; identity is unconfirmed.';

  @override
  String get nextcloudSelectCandidate => 'Select a server note to review';

  @override
  String get nextcloudCreateSeparate => 'Create a separate note';

  @override
  String get nextcloudCreateSeparateWarning =>
      'The first request may already have created a server note. This creates a separate note with your retained local work. No suspected duplicate will be deleted.';

  @override
  String get wsSemanticFormats => 'Semantic formatting';

  @override
  String get wsUiControl => 'UI Control';

  @override
  String get wsFilePath => 'File / Path';

  @override
  String get wsUiPath => 'UI Path';

  @override
  String get wsDefinitionList => 'Definition List';

  @override
  String get wsIncludeContent => 'Include Reusable Content';

  @override
  String get wsVariableReference => 'Variable Reference';

  @override
  String get wsConvertList => 'Convert List to Procedure';

  @override
  String get wsElementProperties => 'Element Properties';

  @override
  String get wsTopicProperties => 'Topic Properties';

  @override
  String get wsCollapsible => 'Collapsible';

  @override
  String get wsPublishedState => 'Published initial state';

  @override
  String get wsExpanded => 'Expanded';

  @override
  String get wsCollapsed => 'Collapsed';

  @override
  String get wsCollapsedTitle => 'Collapsed title';

  @override
  String get wsTerm => 'Term';

  @override
  String get wsListLayout => 'List layout';

  @override
  String get wsSyncGroup => 'Synchronization group';

  @override
  String get wsTabKey => 'Tab key';

  @override
  String get wsSwitcherLabel => 'Switcher label';

  @override
  String get wsNavigationElements => 'Navigation elements';

  @override
  String get wsNavigationDepth => 'Navigation depth';

  @override
  String get wsAddItem => 'Add item';

  @override
  String get wsStep => 'Step';

  @override
  String get wsPropertyInvalid => 'Invalid property value';

  @override
  String get wsFilter => 'Filter';

  @override
  String get wsIdentifier => 'Element ID';

  @override
  String get wsTldr => 'TLDR';

  @override
  String get wsFullLayout => 'Full width';

  @override
  String get wsMediumLayout => 'Medium (1:2)';

  @override
  String get wsNarrowLayout => 'Narrow term';

  @override
  String get wsTitle => 'Title';

  @override
  String get wsSwitcherKey => 'Switcher key';

  @override
  String get nextcloudServerSettings => 'Server Notes settings';

  @override
  String get nextcloudNotesPath => 'Notes folder path';

  @override
  String get nextcloudFileSuffix => 'New-note file suffix';

  @override
  String get nextcloudServerSettingsExplanation =>
      'These server Notes settings affect other clients. Changing the path does not migrate files; changing the suffix does not rename existing notes.';

  @override
  String get nextcloudSettingsSaved => 'Server settings saved';

  @override
  String get nextcloudSettingsNormalized =>
      'Saved with server-normalized values';

  @override
  String get nextcloudPendingUpload => 'Attachment upload pending';

  @override
  String nextcloudServerCheck(String time) {
    return 'Last server check: $time';
  }

  @override
  String get nextcloudSettingsLoading => 'Loading server settings';

  @override
  String get nextcloudSettingsSaving => 'Saving server settings';

  @override
  String get nextcloudPreviousLocalEdit => 'Previous local edit';

  @override
  String get nextcloudUsePreviousEdit => 'Use previous edit';

  @override
  String get quickOpen => 'Quick Open';

  @override
  String get notesAll => 'All notes';

  @override
  String get notesUncategorized => 'Uncategorized';

  @override
  String get notesRecovery => 'Recovery';

  @override
  String get notesRecentlyEdited => 'Recently edited';

  @override
  String get notesOldestEdited => 'Oldest edited';

  @override
  String get notesTitleAscending => 'Title A–Z';

  @override
  String get notesTitleDescending => 'Title Z–A';

  @override
  String get notesMove => 'Move to category';

  @override
  String get notesRemoveFavorite => 'Remove favorite';

  @override
  String get notesOffline => 'Make available offline';

  @override
  String get notesOfflineRemove => 'Remove offline requirement';

  @override
  String get notesIndexing => 'Indexing notes…';

  @override
  String get notesSearchHelp =>
      'Terms use AND. Use \"quoted phrases\", title: and category:.';

  @override
  String get notesSourceLocation => 'Source location';

  @override
  String get notesRecoveryHelp =>
      'Retained local notes and Local History only. Server trash and history are unavailable.';

  @override
  String get notesImport => 'Import notes';

  @override
  String get notesExport => 'Export notes';

  @override
  String get notesImportDistinct => 'Import as a distinct note';

  @override
  String get notesAvailableOffline => 'Available offline';

  @override
  String get notesIncomplete => 'Incomplete';

  @override
  String get notesSelected => 'Selected notes';

  @override
  String get notesNoHistory =>
      'No retained revisions. History may be disabled, expired or cleared.';

  @override
  String get notesTextAvailable => 'Text available locally';

  @override
  String get notesLocalVersion => 'Local working version';

  @override
  String get notesAttachments => 'Attachments';

  @override
  String get notesSkipped => 'Skipped';

  @override
  String get notesFailed => 'Failed';

  @override
  String get notesCompleted => 'Completed';

  @override
  String get notesImportNew => 'Start a new import';

  @override
  String get notesImportResume => 'Resume interrupted import';

  @override
  String get notesImportAlreadyImported => 'Already imported in this operation';

  @override
  String get references => 'References';

  @override
  String get referenceIncoming => 'Incoming';

  @override
  String get referenceOutgoing => 'Outgoing';

  @override
  String get referenceChooseTarget => 'Choose link target';

  @override
  String get referenceWholeDocument => 'Whole document';

  @override
  String get referenceSourceLocation => 'Source location';

  @override
  String get referenceTargetLocation => 'Target location';

  @override
  String get referenceResolved => 'Resolved';

  @override
  String get referenceMissing => 'Missing';

  @override
  String get referenceAmbiguous => 'Ambiguous';

  @override
  String get referenceUnavailable => 'Unavailable in this context';

  @override
  String get referenceUnsupported => 'Unsupported';

  @override
  String get referenceNoPortableId =>
      'This target has no verified portable note URL.';

  @override
  String get wsIncludeLines => 'Include lines';

  @override
  String get wsIncludeSymbol => 'Include symbol';

  @override
  String get wsEmphasizeLines => 'Emphasize displayed lines';

  @override
  String get wsPropertiesReadOnly => 'Properties are read-only in this view.';

  @override
  String get wsPropertiesProtected =>
      'This element is protected. Edit its source to change properties.';

  @override
  String get wsPropertiesConflict =>
      'The document or element changed. Revert this draft and inspect the current element.';

  @override
  String get wsPropertiesUnresolved =>
      'The reference cannot currently be resolved.';

  @override
  String get wsUseDefault => 'Use default';

  @override
  String get wsPropertiesSelection =>
      'Select a single element to inspect its properties.';

  @override
  String get wsImageDisplay => 'Image display';

  @override
  String get wsImageThumbnail => 'Clickable thumbnail';

  @override
  String get wsEnabled => 'Enabled';

  @override
  String get wsDisabled => 'Disabled';

  @override
  String get wsWidth => 'Width';

  @override
  String get wsHeight => 'Height';

  @override
  String get wsPropertiesInactive =>
      'This property has no effect while published collapse is disabled.';

  @override
  String get wsNavigationAll => 'All titled elements';

  @override
  String get wsNavigationNone => 'No navigation';

  @override
  String get wsNavigationCustom => 'Custom navigation';

  @override
  String get wsTitleOverride => 'Title override';

  @override
  String get wsCompactLayout => 'Compact';

  @override
  String get wsWideLayout => 'Wide';

  @override
  String get wsCodeSourceConflict =>
      'Move or remove the code authored in this block before setting src. Writerside rejects a nonempty code block with a source reference.';

  @override
  String get wsInherited => 'Inherit from list';

  @override
  String get wsExternalImageSize =>
      'Writerside does not reliably size externally hosted images. Existing dimensions can be inspected and removed.';

  @override
  String get wsPropertiesNotSerialized =>
      'This change did not reach the source. The draft has been retained.';

  @override
  String get wsListItem => 'List item';

  @override
  String get wsSourceFile => 'Source file';

  @override
  String get wsLinkTarget => 'Link target';

  @override
  String get wsPreviewImage => 'Preview image';

  @override
  String get wsIncludedElement => 'Included element';

  @override
  String get wsHelpModule => 'Help module';

  @override
  String get wsActionId => 'Action ID';

  @override
  String get wsKeymapHelpInstance => 'Keymap help instance';

  @override
  String get wsShowInSource => 'Show in Source';

  @override
  String get wsOriginElement => 'element override';

  @override
  String get wsOriginAncestor => 'parent element';

  @override
  String get wsOriginModule => 'module default';

  @override
  String get wsOriginBuiltIn => 'built-in default';

  @override
  String get wsOriginUnresolved => 'unresolved';

  @override
  String wsEffectiveProperty(String value, String origin) {
    return 'Effective: $value — $origin';
  }

  @override
  String get wsElementSelector => 'Element';

  @override
  String wsGeneratedAnchorValue(String anchor) {
    return 'Generated: $anchor';
  }

  @override
  String wsDefaultProperty(String value) {
    return 'Default: $value';
  }

  @override
  String wsDefaultPropertyOrigin(String value, String origin) {
    return 'Default: $value · $origin';
  }

  @override
  String wsResolvedProperty(String value) {
    return 'Resolved: $value';
  }

  @override
  String get wsPropertyUnresolved => 'Unresolved';

  @override
  String get wsModule => 'Module';

  @override
  String get wsParent => 'Parent';

  @override
  String get wsListType => 'List type';

  @override
  String get wsStartingNumber => 'Starting number';

  @override
  String get wsListSorting => 'Sorting';

  @override
  String get wsLetteredList => 'Lettered list';

  @override
  String get wsCheckboxList => 'Checkbox list';

  @override
  String get wsMarkerlessList => 'List without markers';

  @override
  String get wsAscending => 'Ascending';

  @override
  String get wsDescending => 'Descending';

  @override
  String get wsNoSorting => 'No sorting';

  @override
  String get wsAsWritten => 'As written';

  @override
  String get wsSentenceCase => 'Sentence case';

  @override
  String get wsTitleCase => 'Title case';

  @override
  String get wsLowerCase => 'Lowercase';

  @override
  String get wsUpperCase => 'Uppercase';

  @override
  String get wsNativeMarkers => 'Markdown markers';

  @override
  String wsListMarkerStart(String number) {
    return 'Marker start: $number';
  }

  @override
  String wsListLevel(String level) {
    return 'Level $level';
  }

  @override
  String get wsModuleCapsIgnored =>
      'The pinned builder ignores module <caps> rules. Use a local caps override or default-property.';

  @override
  String get wsInsertElements => 'Insert elements';

  @override
  String get wsAdmonitionsAndQuotes => 'Admonitions and quotes';

  @override
  String get wsSemanticText => 'Semantic text';

  @override
  String get wsPropertiesUnavailable =>
      'The inspected element is unavailable. Inspect an element to continue.';

  @override
  String get searchDocumentsCategory => 'Documents';

  @override
  String get searchTopicsCategory => 'Topics';

  @override
  String get searchCurrentDocument => 'Current document';

  @override
  String get searchCurrentWorkspace => 'Current workspace';

  @override
  String get browseNotes => 'Browse Nextcloud Notes';

  @override
  String get searchActionsCommand => 'Search Actions';

  @override
  String get searchDocumentsCommand => 'Search Documents';

  @override
  String get searchTopicsCommand => 'Search Topics';

  @override
  String get searchRecentCommand => 'Search Recent';

  @override
  String get searchResourceUnavailable => 'This resource is unavailable.';

  @override
  String get notesSync => 'Sync notes';

  @override
  String get searchInWorkspace => 'Search in Workspace';

  @override
  String get searchCategory => 'Search category';

  @override
  String get clearHistorySearchScope => 'Search history across documents';

  @override
  String get searchInDocument => 'Search in Document';

  @override
  String get searchDocumentHint => 'Search this document…';

  @override
  String get searchWorkspaceHint => 'Search this workspace…';

  @override
  String get searchOutlineHint => 'Search headings…';

  @override
  String get searchHistoryHint => 'Search Local History…';

  @override
  String get searchEnterText => 'Enter text to search';

  @override
  String get searchAccountUnavailable => 'Account unavailable';

  @override
  String get searchDocumentsHint => 'Search documents…';

  @override
  String get searchTopicsHint => 'Search topics…';

  @override
  String get searchRecentHint => 'Search recent resources…';

  @override
  String get searchActionsHint => 'Search actions…';

  @override
  String get searchRequiresNotesWorkspace => 'Requires a Notes workspace';

  @override
  String get searchSidebarLabel => 'Search:';

  @override
  String get searchDocumentTextCategory => 'Document Text';

  @override
  String get searchWorkspaceTextCategory => 'Workspace Text';

  @override
  String get searchHeadingsCategory => 'Headings';

  @override
  String get shortcutUnassigned => 'Unassigned';

  @override
  String get shortcutPressKeys => 'Press a key combination…';

  @override
  String get shortcutRecord => 'Record shortcut';

  @override
  String get shortcutRestoreAll => 'Restore all defaults';

  @override
  String get shortcutRestoreAllQuestion =>
      'Restore every action’s default shortcut? Custom assignments will be removed.';

  @override
  String get settingsSaveFailed =>
      'Could not save settings. Retry to keep your changes after restart.';

  @override
  String get shortcutSaveFailed =>
      'Shortcuts are active but could not be saved. Retry to keep them after restart.';

  @override
  String get shortcutRetry => 'Retry saving';

  @override
  String get shortcutChanged =>
      'Assignments changed. Review the current shortcuts and try again.';

  @override
  String get shortcutInvalid =>
      'This combination cannot be assigned in this context.';

  @override
  String get shortcutSystemWarning =>
      'This combination may be used by your desktop. BusyMark cannot override system shortcuts.';

  @override
  String get shortcutConflicts => 'This shortcut overlaps these actions:';

  @override
  String get shortcutRemove => 'Remove assignment';

  @override
  String get shortcutRestoreDefault => 'Restore default';

  @override
  String get shortcutAssign => 'Assign';

  @override
  String get shortcutReassign => 'Reassign';

  @override
  String get shortcutContextApplication => 'Application';

  @override
  String get shortcutContextDocument => 'Document views';

  @override
  String get shortcutContextEditor => 'Editor and Source';

  @override
  String get shortcutContextWritersideSource => 'Writerside Source';

  @override
  String get shortcutContextWorkspace => 'Workspace navigation';

  @override
  String get shortcutContextTree => 'Sidebar trees';

  @override
  String get searchHeadingsCommand => 'Search Headings';

  @override
  String get shortcutFixed => 'Handled by the editor; not configurable.';

  @override
  String get shortcutDefaultConflict =>
      'Default shortcut conflicts with a custom assignment.';

  @override
  String get shortcutCurrentBinding => 'Current shortcut';

  @override
  String get shortcutProposedBinding => 'Proposed shortcut';

  @override
  String get notesActions => 'Notes actions';

  @override
  String get noteActions => 'Note actions';

  @override
  String get noteProperties => 'Note Properties';

  @override
  String get notesExportAll => 'Export All Notes…';

  @override
  String get notesExportCategory => 'Export Category…';

  @override
  String get notesOfflineAll => 'Keep All Notes Available Offline';

  @override
  String get notesOfflineCategory => 'Keep Category Available Offline';

  @override
  String get notesOfflineRemoveAll => 'Remove All Notes Offline Requirement';

  @override
  String get notesOfflineRemoveCategory =>
      'Remove Category Offline Requirement';

  @override
  String get notesOfflinePause => 'Pause Downloads';

  @override
  String get notesOfflineResume => 'Resume Downloads';

  @override
  String get notesOfflineKeep => 'Keep this note available offline';

  @override
  String get notesOfflineRetentionHelp =>
      'Removing this requirement keeps existing cached content. A category or account requirement may still retain this note.';

  @override
  String get notesOfflineBroader =>
      'This note is also retained by a category or account requirement.';

  @override
  String get notesOfflineExternal =>
      'External media requires a connection. BusyMark retains note text and supported Notes attachments.';

  @override
  String get notesEmptyAll => 'No notes yet. Create a note to get started.';

  @override
  String get notesEmptyFavorites => 'No favorite notes.';

  @override
  String get notesEmptyCategory => 'No notes in this category.';

  @override
  String get notesEmptyUncategorized => 'No uncategorized notes.';

  @override
  String get notesEmptyRecovery => 'No retained notes to recover.';

  @override
  String get notesLoadFailed =>
      'BusyMark could not load the local Notes store. Retry to open your cached notes.';

  @override
  String get notesOperationFailed =>
      'The operation could not finish. Your draft is retained. Review Save and any conflicts, then try again.';

  @override
  String get notesInspectionFailed =>
      'BusyMark could not inspect attachments. Retry to review availability.';

  @override
  String get notesStartingConnection => 'Starting Nextcloud connection…';

  @override
  String get notesVerifyingConnection => 'Verifying Notes access…';

  @override
  String get notesCancellingConnection => 'Cancelling login and cleaning up…';

  @override
  String get notesRemovingConnection => 'Removing the local account…';

  @override
  String get notesRemovedWarning =>
      'The local Nextcloud account was removed. App-password revocation was not confirmed. Remove BusyMark’s app password in Nextcloud Security settings.';

  @override
  String get notesBuffersNotSaved =>
      'BusyMark could not save all open notes locally. Review Save, conflicts, or normalization in the workspace before trying again. Pending local changes may still need to synchronize with Nextcloud.';

  @override
  String get notesSettingsLeave =>
      'Save changes to Nextcloud settings before leaving?';

  @override
  String get notesSettingsLeaveHelp =>
      'Your Notes folder and suffix changes have not been sent to Nextcloud.';

  @override
  String get notesSettingsReload => 'Reload Server Settings…';

  @override
  String get notesSettingsReloadHelp =>
      'Reloading replaces your draft with the current settings on Nextcloud. Discard this draft and reload?';

  @override
  String get notesSettingsRefreshFailed =>
      'Nextcloud accepted the settings update, but refreshing notes failed. The displayed settings are the server’s acknowledged values. Retry the refresh from Notes.';

  @override
  String get notesUnavailable =>
      'Nextcloud is unavailable. Cached notes remain available; local changes are waiting to synchronize.';

  @override
  String get notesStorageFull =>
      'Nextcloud storage is full. Free space on the server, then retry.';

  @override
  String get notesRejected =>
      'Nextcloud rejected this change. Review the note and save a local copy before retrying.';

  @override
  String get notesThrottled =>
      'Nextcloud asked BusyMark to wait. Synchronization resumes after the retry deadline.';

  @override
  String get notesRecoveryRequired =>
      'This change requires review before synchronization can continue.';

  @override
  String get notesScanning => 'Scanning files…';

  @override
  String get notesCancelling =>
      'Cancelling… Waiting for the current operation to settle.';

  @override
  String get notesCancelled => 'Cancelled';

  @override
  String get notesPartial => 'Partially completed';

  @override
  String get notesTransferFailed =>
      'Transfer failed. Review the outcome before retrying.';

  @override
  String get notesImportPartialHelp =>
      'Earlier items may already be saved locally. Resume this import to continue without duplicating them.';

  @override
  String get notesNotStarted => 'Not started';

  @override
  String get notesCreated => 'Created';

  @override
  String get notesRemoteDeleteUnavailable =>
      'This server does not support deleting remote attachments.';

  @override
  String get notesCurrentText => 'Current retained text';

  @override
  String get notesRecovering => 'Recovering as a new note…';

  @override
  String get notesReadOnlyHelp =>
      'This note is read-only. You can change its favorite status or save a local copy.';

  @override
  String get notesSort => 'Sort notes';

  @override
  String get notesPathRelative =>
      'The Notes folder path is relative to your Nextcloud storage.';

  @override
  String get notesSettingsStale =>
      'The settings changed on Nextcloud. Reload and review the server values before replacing your draft.';

  @override
  String get notesDownloadsPaused => 'Downloads paused';

  @override
  String get notesExportNotPublished => 'No export was published.';

  @override
  String get notesKeyringUnavailable =>
      'Unlock the desktop keyring and try again.';

  @override
  String get notesConnectFailed =>
      'Could not connect to Nextcloud Notes. Check the server address and try again.';

  @override
  String get notesAccountMismatch =>
      'Sign in to the same Nextcloud account. Remove this account first to connect a different one.';

  @override
  String get notesLocalRemovalFailed =>
      'Local account cleanup failed. The account is retained so you can retry removal.';

  @override
  String get notesTransferring => 'Transferring notes…';

  @override
  String get notesTechnicalDetails => 'Technical details';

  @override
  String get notesPauseRequirement => 'Pause Offline Requirement';

  @override
  String get notesResumeRequirement => 'Resume Offline Requirement';

  @override
  String get gitReturnToDocument => 'Return to document';

  @override
  String gitSnapshotLabel(String revision, String path) {
    return 'Read-only snapshot · $revision · $path';
  }

  @override
  String get gitNonUtf8FilenameMessage =>
      'This filename contains non-UTF-8 bytes. Git review and staging remain available; the document editor requires a UTF-8 filename.';

  @override
  String get gitUiMergeInProgress => 'Merge in progress';

  @override
  String get gitUiRebaseInProgress => 'Rebase in progress';

  @override
  String get gitUiCherryPickInProgress => 'Cherry-pick in progress';

  @override
  String get gitUiRevertInProgress => 'Revert in progress';

  @override
  String get gitUiPatchApplicationInProgress => 'Patch application in progress';

  @override
  String get gitUiSquashMergeResultAwaitingCommit =>
      'Squash merge result awaiting commit';

  @override
  String get gitUiUnresolvedIndexConflicts => 'Unresolved index conflicts';

  @override
  String get gitUiUnresolvedConflicts => ' · unresolved conflicts';

  @override
  String get gitUiReviewOperation => 'Review operation';

  @override
  String get gitUiRefresh => 'Refresh';

  @override
  String get gitUiCreateNamedStash => 'Create named stash';

  @override
  String get gitUiCreateStash => 'Create stash…';

  @override
  String get gitUiNoStashes => 'No stashes';

  @override
  String get gitUiSelectAStashToInspectItsChanges =>
      'Select a stash to inspect its changes';

  @override
  String get gitUiStashedUntrackedFiles => 'Stashed untracked files';

  @override
  String get gitUiInspectStashedUntrackedFiles =>
      'Inspect stashed untracked files…';

  @override
  String get gitUiReinstateTheStashSStagedIndexStateWhenApplying =>
      'Reinstate the stash’s staged/index state when applying';

  @override
  String get gitUiApplyAndRetain => 'Apply and retain';

  @override
  String get gitUiPop => 'Pop…';

  @override
  String get gitUiCreateBranch => 'Create branch…';

  @override
  String get gitUiDropStash => 'Drop stash…';

  @override
  String get gitUiBranchFromStash => 'Branch from stash';

  @override
  String get gitUiCreateSwitchToABranchAtTheStashSOriginal =>
      'Create/switch to a branch at the stash’s original base, then apply it. The original stash is retained for explicit later deletion.';

  @override
  String gitUiArg0ThisStash(String arg0) {
    return '$arg0 this stash?';
  }

  @override
  String get gitUiTheOriginalStashIsRetainedIfApplyingConflicts =>
      'The original stash is retained if applying conflicts.';

  @override
  String get gitUiDeletesThisStashEntryItsChangesAreNotApplied =>
      'Deletes this stash entry. Its changes are not applied.';

  @override
  String get gitUiResolveTheUnmergedFilesGitHasNoStashContinueOr =>
      'Resolve the unmerged files. Git has no stash continue or abort command; the original stash remains.';

  @override
  String get gitUiStashNameMessage => 'Stash name/message';

  @override
  String get gitUiStashContentAndResultingIndex =>
      'Stash content and resulting index';

  @override
  String get gitUiStashTrackedWorkingAndStagedChanges =>
      'Stash tracked working and staged changes';

  @override
  String get gitUiStashChangesLeaveStagedChangesInPlaceKeepIndex =>
      'Stash changes, leave staged changes in place (--keep-index)';

  @override
  String get gitUiStashOnlyStagedChangesStaged =>
      'Stash only staged changes (--staged)';

  @override
  String get gitUiIncludeUntrackedFiles => 'Include untracked files';

  @override
  String get gitUiAllEligiblePathsInThisRepository =>
      'All eligible paths in this repository';

  @override
  String get gitUiNoEligibleChangesForTheseStashOptions =>
      'No eligible changes for these stash options.';

  @override
  String get gitUiSelectAtLeastOneEligiblePath =>
      'Select at least one eligible path.';

  @override
  String get gitUiCreateStash2 => 'Create stash';

  @override
  String get gitUiCreateWorktree => 'Create worktree…';

  @override
  String get gitUiCreateACommitBeforeCreatingAWorktreeAtHEAD =>
      'Create a commit before creating a worktree at HEAD.';

  @override
  String get gitUiDetachedHEAD => 'detached HEAD';

  @override
  String get gitUiCurrent => 'Current · ';

  @override
  String get gitUiLocked => 'Locked · ';

  @override
  String get gitUiOpenInBusyStack => 'Open in BusyStack · ';

  @override
  String get gitUiStatusNotInspected => 'Status not inspected';

  @override
  String get gitUiDirty => 'Dirty';

  @override
  String get gitUiClean => 'Clean';

  @override
  String get gitUiOpenWorkingFolder => 'Open working folder';

  @override
  String get gitUiMoveWorktree => 'Move worktree…';

  @override
  String get gitUiUnlock => 'Unlock';

  @override
  String get gitUiLock => 'Lock';

  @override
  String get gitUiRemoveCleanWorktree => 'Remove clean worktree…';

  @override
  String get gitUiReviewRemovalIncludingLocalChanges =>
      'Review removal including local changes…';

  @override
  String get gitUiNewWorktreeFolderName => 'New worktree folder name';

  @override
  String get gitUiNewWorktreeBranch => 'New worktree branch';

  @override
  String gitUiCreateArg0Arg1WithANewLocalBranchAtArg2(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'Create $arg0/$arg1 with a new local branch at $arg2 ($arg3).';
  }

  @override
  String get gitUiDestinationFolderName => 'Destination folder name';

  @override
  String get gitUiRemoveWorktree => 'Remove worktree?';

  @override
  String
  get gitUiExplicitlyDiscardAllLocalTrackedUntrackedChangesInThisWorktree =>
      'Explicitly discard all local tracked/untracked changes in this worktree. Locked/in-use worktrees remain protected.';

  @override
  String get gitUiGitRefusesRemovalIfThereAreLocalChangesUntrackedFiles =>
      'Git refuses removal if there are local changes, untracked files, or a lock.';

  @override
  String get gitUiDiscardLocalWorktreeContentsAndRemove =>
      'Discard local worktree contents and remove';

  @override
  String get gitUiRemoveCleanWorktree2 => 'Remove clean worktree';

  @override
  String
  get gitUiExplicitlyRecurseIntoNestedSubmodulesForUpdatesSynchronization =>
      'Explicitly recurse into nested submodules for updates/synchronization';

  @override
  String get gitUiNoRecordedSubmodules => 'No recorded submodules';

  @override
  String get gitUiNotInitialized => 'not initialized';

  @override
  String gitUiParentGitlinkArg0CheckedOutArg1(String arg0, String arg1) {
    return 'Parent gitlink: $arg0\nChecked out: $arg1\n';
  }

  @override
  String get gitUiDirtyNestedRepository => 'Dirty nested repository';

  @override
  String get gitUiCleanNestedRepository => 'Clean nested repository';

  @override
  String get gitUiNestedStatusUnavailable => 'Nested status unavailable';

  @override
  String get gitUiEnterNestedRepository => 'Enter nested repository';

  @override
  String get gitUiInitializeConfiguration => 'Initialize configuration';

  @override
  String get gitUiUpdateToParentSRecordedCommit =>
      'Update to parent’s recorded commit…';

  @override
  String get gitUiFollowConfiguredRemoteBranch =>
      'Follow configured remote branch…';

  @override
  String get gitUiSynchronizeConfiguredURLs => 'Synchronize configured URLs…';

  @override
  String get gitUiStageCurrentSubmodulePointerInParent =>
      'Stage current submodule pointer in parent';

  @override
  String get gitUiParentAndSubmoduleCommitsPushesAndDirtyStateRemainSeparate =>
      'Parent and submodule commits, pushes, and dirty state remain separate. Browsing does not initialize or update them.';

  @override
  String gitUiFetchAndCheckOutTheConfiguredRemoteBranchSCommit(String arg0) {
    return 'Fetch and check out the configured remote branch’s commit. This differs from the parent’s recorded gitlink. Recursive: $arg0.';
  }

  @override
  String gitUiInitializeAsNeededAndCheckOutExactlyArg0RecursiveArg1(
    String arg0,
    String arg1,
  ) {
    return 'Initialize as needed and check out exactly $arg0. Recursive: $arg1.';
  }

  @override
  String gitUiApplyTheReviewedSubmoduleConfigurationOperationRecursiveArg0(
    String arg0,
  ) {
    return 'Apply the reviewed submodule configuration operation. Recursive: $arg0.';
  }

  @override
  String get gitUiApplySubmoduleOperation => 'Apply submodule operation';

  @override
  String get gitUiInspectARecordedRevisionOrCreateARecoveryBranchReflog =>
      'Inspect a recorded revision or create a recovery branch. Reflog does not recover arbitrary unsaved or untracked content.';

  @override
  String get gitUiSelectAReflogEntry => 'Select a reflog entry';

  @override
  String get gitUiPreviousPage => 'Previous page';

  @override
  String get gitUiNextPage => 'Next page';

  @override
  String get gitUiRecoveryBranchName => 'Recovery branch name';

  @override
  String gitUiCreatesABranchAtArg0WorkingFilesAndTheCurrent(String arg0) {
    return 'Creates a branch at $arg0; working files and the current branch are unchanged.';
  }

  @override
  String get gitUiCreateRecoveryBranch => 'Create recovery branch…';

  @override
  String get gitUiReadOnlyRecoverySnapshot => 'Read-only recovery snapshot';

  @override
  String get gitUiInspectSnapshot => 'Inspect snapshot…';

  @override
  String get gitUiReviewReset => 'Review reset…';

  @override
  String gitUiPageArg0(String arg0) {
    return 'Page $arg0';
  }

  @override
  String get gitUiAGitTextHistoryMustOwnItsEditableField =>
      'A Git text history must own its editable field.';

  @override
  String get gitUiEditHEADIndexWorkingTree =>
      'Edit HEAD | Index | Working Tree…';

  @override
  String
  get gitUiTheReviewedIndexOrWorkingContentChangedRefreshThisComparison =>
      'The reviewed index or working content changed. Refresh this comparison before staging.';

  @override
  String get gitUiRefreshComparison => 'Refresh comparison';

  @override
  String get gitUiPreviousChangedFile => 'Previous changed file';

  @override
  String get gitUiNextChangedFile => 'Next changed file';

  @override
  String get gitUiPreviousDifference => 'Previous difference';

  @override
  String get gitUiNextDifference => 'Next difference';

  @override
  String get gitUiComparisonMode => 'Comparison mode';

  @override
  String get gitUiSideBySide => 'Side by side';

  @override
  String get gitUiUnified => 'Unified';

  @override
  String get gitUiDiffDisplayOptions => 'Diff display options';

  @override
  String get gitUiWrap => 'Wrap';

  @override
  String get gitUiWords => 'Words';

  @override
  String get gitUiCollapseContext => 'Collapse context';

  @override
  String get gitUiIgnoreWhitespace => 'Ignore whitespace';

  @override
  String get gitUiSearchComparison => 'Search comparison';

  @override
  String get gitUiSearch => 'Search';

  @override
  String get gitUiCloseSearch => 'Close search';

  @override
  String get gitUiStagingActions => 'Staging actions';

  @override
  String get gitUiStagingActions2 => 'Staging actions…';

  @override
  String get gitUiUnstageSelectedChangedLines =>
      'Unstage selected changed lines';

  @override
  String get gitUiStageSelectedChangedLines => 'Stage selected changed lines';

  @override
  String get gitUiUnstageWholeFile => 'Unstage whole file';

  @override
  String get gitUiStageWholeFile => 'Stage whole file';

  @override
  String gitUiArg0WhitespaceOnlyChangedLinesHiddenShowExactChanges(
    String arg0,
  ) {
    return '$arg0 whitespace-only changed lines hidden · Show exact changes';
  }

  @override
  String gitUiArg0ChangedLinesSelectedDisplaySettingsNeverAlterTheStaged(
    String arg0,
  ) {
    return '$arg0 changed lines selected.';
  }

  @override
  String get gitUiReadOnlyComparisonCopyTextOrAdjustDisplaySettings =>
      'Read-only comparison · Copy text or adjust display settings.';

  @override
  String get gitUiNoFinalNewline => ' · no final newline';

  @override
  String gitUiArg0Arg1Arg2BytesArg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0 · $arg1 · $arg2 bytes$arg3';
  }

  @override
  String get gitUiTextComparisonIsUnavailableForTheseContents =>
      'Text comparison is unavailable for these contents.';

  @override
  String get gitUiThisComparisonExceedsTheBoundedTextReviewLimitTheContents =>
      'This comparison exceeds the bounded text review limit. The contents have not been declared identical.';

  @override
  String get gitUiTheComparedContentsAreIdentical =>
      'The compared contents are identical.';

  @override
  String get gitUiUnstage => 'Unstage';

  @override
  String get gitUiStage => 'Stage';

  @override
  String gitUiArg0ChangedLine(String arg0) {
    return '$arg0 changed line';
  }

  @override
  String get gitUiContext => 'Context';

  @override
  String get gitUiExpandUnchangedContext => 'Expand unchanged context';

  @override
  String get gitUiUnstageThisHunk => 'Unstage this hunk';

  @override
  String get gitUiStageThisHunk => 'Stage this hunk';

  @override
  String gitUiEditStagedContentArg0(String arg0) {
    return 'Edit staged content · $arg0';
  }

  @override
  String get gitUiWritingReviewedIndexResult => 'Writing reviewed index result';

  @override
  String get gitUiHead => 'HEAD';

  @override
  String get gitUiIndex => 'Index';

  @override
  String get gitUiWorkingTree => 'Working Tree';

  @override
  String gitUiHeadArg0(String arg0) {
    return 'HEAD · $arg0';
  }

  @override
  String get gitUiIndexEditableUTF8Blob => 'Index · editable UTF-8 blob';

  @override
  String get gitUiUndo => 'Undo';

  @override
  String get gitUiRedo => 'Redo';

  @override
  String get gitUiReloadIndexReview => 'Reload index review?';

  @override
  String get gitUiReloadTheCurrentHEADIndexAndWorkingVersionsThisReplaces =>
      'Reload the current HEAD, index and working versions. This replaces the unsaved index editor draft.';

  @override
  String get gitUiReplaceDraftAndReload => 'Replace draft and reload';

  @override
  String get gitUiReloadVersions => 'Reload versions…';

  @override
  String get gitUiWriteEditedResultToThisIndexEntry =>
      'Write edited result to this index entry';

  @override
  String get gitUiWorkingFilesRemainOnDiskReviewTheEditedIndexBefore =>
      'Working files remain on disk. Review the edited index before applying.';

  @override
  String get gitUiReviewIndexTextFormatChanges =>
      'Review index text format changes';

  @override
  String gitUiUpdateOnlyTheReviewedIndexEntryForArg0Arg1(
    String arg0,
    String arg1,
  ) {
    return 'Update only the reviewed index entry for $arg0.\n\n$arg1';
  }

  @override
  String get gitUiWriteReviewedIndexResult => 'Write reviewed index result';

  @override
  String get gitUiTheEditedResultChangedDuringFormatReviewReviewItAgain =>
      'The edited result changed during format review. Review it again.';

  @override
  String get gitUiSynchronizeScrolling => 'Synchronize scrolling';

  @override
  String get gitUiReadOnlyRevisionContent => 'Read-only revision content';

  @override
  String get gitUiEditableIndexContent => 'Editable index content';

  @override
  String get gitUiTheRequestedRevisionIsOutsideTheCurrentFiltersResetFilters =>
      'The requested revision is outside the current filters. Reset filters to reveal it.';

  @override
  String get gitUiFilterLog => 'Filter Log';

  @override
  String get gitUiFilters => 'Filters…';

  @override
  String gitUiFiltersCount(String count) {
    return 'Filters ($count)…';
  }

  @override
  String get gitUiMessage => 'Message…';

  @override
  String get gitUiAuthor => 'Author…';

  @override
  String get gitUiPath => 'Path…';

  @override
  String get gitUiDate => 'Date…';

  @override
  String get gitUiMessageFilter => 'Message filter';

  @override
  String get gitUiAuthorFilter => 'Author filter';

  @override
  String get gitUiPathFilter => 'Path filter';

  @override
  String get gitUiMessage2 => 'Message';

  @override
  String get gitUiAuthor2 => 'Author';

  @override
  String get gitUiPath2 => 'Path';

  @override
  String get gitUiDateFilter => 'Date filter…';

  @override
  String get gitUiResetFilters => 'Reset filters';

  @override
  String get gitUiRefreshLog => 'Refresh Log';

  @override
  String get gitUiGoToCommitReference => 'Go to commit/reference…';

  @override
  String get gitUiBackToHEAD => 'Back to HEAD';

  @override
  String get gitUiOrderedCherryPick => 'Ordered cherry-pick';

  @override
  String gitUiReviewCherryPickArg0(String arg0) {
    return 'Review cherry-pick ($arg0)…';
  }

  @override
  String get gitUiCompareTwoSelectedRevisions =>
      'Compare two selected revisions…';

  @override
  String get gitUiToggleBranchesPane => 'Toggle branches pane';

  @override
  String get gitUiFilterBranchesAndTags => 'Filter branches and tags';

  @override
  String gitUiCommitArg0(String arg0) {
    return 'Commit $arg0';
  }

  @override
  String get gitUiCommitDetails => 'Commit details';

  @override
  String gitUiReferenceArg0(String arg0) {
    return 'Reference: $arg0';
  }

  @override
  String get gitUiSelectThisCommit => 'Select this commit';

  @override
  String get gitUiBranchOrTag => 'Branch or tag';

  @override
  String get gitUiAllReferences => 'All references';

  @override
  String get gitUiLocal => 'Local';

  @override
  String get gitUiRemote => 'Remote';

  @override
  String get gitUiTags => 'Tags';

  @override
  String get gitUiNoCommitsMatchTheCurrentFilters =>
      'No commits match the current filters.';

  @override
  String get gitUiObjectID => 'Object ID';

  @override
  String get gitUiSubjectReferences => 'Subject / references';

  @override
  String get gitUiDate2 => 'Date';

  @override
  String get gitUiGitCommits => 'Git commits';

  @override
  String get gitUiParents => 'Parents';

  @override
  String gitUiArg0Parents(String arg0) {
    return '$arg0 parents';
  }

  @override
  String get gitUiLoadMoreCommits => 'Load more commits';

  @override
  String get gitUiLoadingChangedFiles => 'Loading changed files';

  @override
  String get gitUiNoChangedFiles => 'No changed files';

  @override
  String get gitUiSelectACommit => 'Select a commit';

  @override
  String gitUiCompareParentArg0Arg1(String arg0, String arg1) {
    return 'Compare parent $arg0: $arg1';
  }

  @override
  String get gitUiChangedFiles => 'Changed files';

  @override
  String gitUiAuthorArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'Author: $arg0 <$arg1>\n$arg2';
  }

  @override
  String gitUiCommitterArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'Committer: $arg0 <$arg1>\n$arg2';
  }

  @override
  String get gitUiShallowPartialBoundaryAParentObjectIsUnavailable =>
      'Shallow/partial boundary: a parent object is unavailable.';

  @override
  String get gitUiParentIsOutsideThisPageOrAShallowBoundary =>
      'Parent is outside this page or a shallow boundary.';

  @override
  String gitUiParentArg0(String arg0) {
    return 'Parent $arg0';
  }

  @override
  String get gitUiCommitActions => 'Commit actions…';

  @override
  String get gitUiEmptyTree => 'empty tree';

  @override
  String get gitUiCreateBranch2 => 'Create branch';

  @override
  String get gitUiCreateTag => 'Create tag';

  @override
  String get gitUiCompareRevisions => 'Compare revisions';

  @override
  String get gitUiOpenSnapshot => 'Open snapshot';

  @override
  String get gitUiRevertCommit => 'Revert commit';

  @override
  String get gitUiInteractiveRebaseAfterThisBoundary =>
      'Interactive rebase after this boundary';

  @override
  String get gitUiResetCurrentBranch => 'Reset current branch';

  @override
  String get gitUiGoToCommitReference2 => 'Go to commit/reference';

  @override
  String get gitUiEnterACommitIDOrReferenceToRevealInLog =>
      'Enter a commit ID or reference to reveal in Log.';

  @override
  String get gitUiTheRequestedRevisionIsUnavailable =>
      'The requested revision is unavailable.';

  @override
  String
  get gitUiRepositoryMetadataIsReadOnlyBranchInspectionAndComparisonRemain =>
      'Repository metadata is read-only. Branch inspection and comparison remain available.';

  @override
  String get gitUiWorkingFilesAreUnavailableOrReadOnlyBranchSwitchingAnd =>
      'Working files are unavailable or read-only. Branch switching and merging are unavailable.';

  @override
  String get gitUiSearchBranchesAndTags => 'Search branches and tags';

  @override
  String get gitUiNewBranch => 'New branch…';

  @override
  String get gitUiLocalBranches => 'Local branches';

  @override
  String get gitUiRemoteBranches => 'Remote branches';

  @override
  String gitUiTracksArg0(String arg0) {
    return 'Tracks $arg0';
  }

  @override
  String gitUiCheckedOutAtArg0(String arg0) {
    return 'Checked out at $arg0';
  }

  @override
  String get gitUiRefreshingBranchMetadata => 'Refreshing branch metadata';

  @override
  String gitUiSwitchToArg0(String arg0) {
    return 'Switch to $arg0';
  }

  @override
  String get gitUiOpenOccupiedWorktree => 'Open occupied worktree';

  @override
  String get gitUiCreateLocalTrackingBranch => 'Create local tracking branch…';

  @override
  String get gitUiCompareToCurrentHEAD => 'Compare to current HEAD';

  @override
  String get gitUiMergeIntoCurrentBranch => 'Merge into current branch…';

  @override
  String get gitUiRename => 'Rename…';

  @override
  String get gitUiChangeUpstream => 'Change upstream…';

  @override
  String get gitUiDelete => 'Delete…';

  @override
  String get gitUiDeleteFromRemote => 'Delete from remote…';

  @override
  String gitUiActionsForArg0(String arg0) {
    return 'Actions for $arg0';
  }

  @override
  String get gitUiLocalBranchName => 'Local branch name';

  @override
  String gitUiCreateAtArg0TheNewBranchWillBeCheckedOut(String arg0) {
    return 'Create at $arg0. The new branch will be checked out.';
  }

  @override
  String gitUiTheLocalBranchWillTrackArg0AndBeCheckedOut(String arg0) {
    return 'The local branch will track $arg0 and be checked out.';
  }

  @override
  String get gitUiChooseRemoteForDeletion => 'Choose remote for deletion';

  @override
  String get gitUiDeleteRemoteReference => 'Delete remote reference';

  @override
  String gitUiMergeArg0IntoArg1(String arg0, String arg1) {
    return 'Merge $arg0 into $arg1';
  }

  @override
  String gitUiRenameArg0(String arg0) {
    return 'Rename $arg0';
  }

  @override
  String gitUiUpstreamForArg0(String arg0) {
    return 'Upstream for $arg0';
  }

  @override
  String get gitUiNoUpstream => 'No upstream';

  @override
  String gitUiDeleteArg0(String arg0) {
    return 'Delete $arg0?';
  }

  @override
  String gitUiArg0TargetArg1LocalDeletionOnlyAnUnmergedBranchIs(
    String arg0,
    String arg1,
  ) {
    return '$arg0\nTarget $arg1\nLocal deletion only. An unmerged branch is refused.';
  }

  @override
  String get gitUiDelete2 => 'Delete';

  @override
  String gitUiDeleteUnmergedBranchArg0(String arg0) {
    return 'Delete unmerged branch $arg0?';
  }

  @override
  String gitUiArg0GitReportsThisBranchIsNotFullyMergedExplicitly(String arg0) {
    return '$arg0\nGit reports this branch is not fully merged. Explicitly delete the local reference after reviewing its commits; remote copies are unchanged.';
  }

  @override
  String get gitUiDeleteUnmergedLocalBranch => 'Delete unmerged local branch';

  @override
  String gitUiDestinationArg0Arg1(String arg0, String arg1) {
    return 'Destination: $arg0 · $arg1';
  }

  @override
  String get gitUiSourceBranchOrTag => 'Source branch or tag';

  @override
  String get gitUiMergePolicy => 'Merge policy';

  @override
  String get gitUiFastForwardWhenPossible => 'Fast-forward when possible';

  @override
  String get gitUiAlwaysCreateAMergeCommit => 'Always create a merge commit';

  @override
  String get gitUiFastForwardOnly => 'Fast-forward only';

  @override
  String get gitUiSquashIntoStagedChanges => 'Squash into staged changes';

  @override
  String get gitUiStopBeforeCreatingTheMergeCommit =>
      'Stop before creating the merge commit';

  @override
  String get gitUiFastForwardIsDisabledSoHEADCannotMoveBeforeReview =>
      'Fast-forward is disabled so HEAD cannot move before review.';

  @override
  String get gitUiLeavesStagedChangesForASeparateCommitThisIsNot =>
      'Leaves staged changes for a separate commit; this is not a continuing merge.';

  @override
  String get gitUiConflictsRemainAvailableInTheSharedResolutionWorkspace =>
      'Conflicts remain available in the shared resolution workspace.';

  @override
  String get gitUiAddRemote => 'Add remote…';

  @override
  String gitUiFetchArg0PushArg1(String arg0, String arg1) {
    return 'Fetch: $arg0\nPush: $arg1';
  }

  @override
  String get gitUiRemoveRemote => 'Remove remote…';

  @override
  String get gitUiChangeFetchURL => 'Change fetch URL…';

  @override
  String get gitUiAddPushDestination => 'Add push destination…';

  @override
  String get gitUiRemovePushDestination => 'Remove push destination…';

  @override
  String gitUiManageArg0(String arg0) {
    return 'Manage $arg0';
  }

  @override
  String get gitUiRemoteName => 'Remote name';

  @override
  String get gitUiNewRemoteName => 'New remote name';

  @override
  String get gitUiRepositoryURLOrLocalSource =>
      'Repository URL or local source';

  @override
  String get gitUiEnterTheExactReviewedDestinationToRemove =>
      'Enter the exact reviewed destination to remove.';

  @override
  String get gitUiCredentialsAreSuppliedByConfiguredHelpersOrAPrivatePrompt =>
      'Credentials are supplied by configured helpers or a private prompt.';

  @override
  String gitUiRemoveRemoteArg0(String arg0) {
    return 'Remove remote $arg0?';
  }

  @override
  String
  get gitUiRemovesLocalRemoteConfigurationAndTrackingReferencesItDoesNot =>
      'Removes local remote configuration and tracking references. It does not delete the server repository.';

  @override
  String get gitUiRemoveRemote2 => 'Remove remote';

  @override
  String get gitUiCommitScopeEntireRepository =>
      'Commit scope: entire repository';

  @override
  String get gitUiCachedTracking => 'Cached tracking';

  @override
  String get gitUiAmendLastCommit => 'Amend last commit';

  @override
  String get gitUiConfiguredHooksAndSigningAreRespected =>
      'Configured hooks and signing are respected.';

  @override
  String get gitUiRewritesTheSelectedHEADCommitRemoteTrackingCannotProveIt =>
      'Rewrites the selected HEAD commit. Remote tracking cannot prove it is unpublished.';

  @override
  String get gitUiRepository => 'Repository';

  @override
  String gitUiDetachedArg0(String arg0) {
    return 'Detached $arg0';
  }

  @override
  String get gitUiLog => 'Log';

  @override
  String get gitUiRepositoryActions => 'Repository actions';

  @override
  String gitUiCachedTrackingUpstreamAheadAheadBehindBehind(
    String upstream,
    String ahead,
    String behind,
  ) {
    return 'Cached tracking · $upstream · $ahead ahead · $behind behind';
  }

  @override
  String get gitUiBareRepositoryNoWorkingTreeOpenLogToInspectIts =>
      'Bare repository · no working tree. Open Log to inspect its history.';

  @override
  String get gitUiReadOnlyRepositoryStagingAndCommitsAreUnavailable =>
      'Read-only repository · staging and commits are unavailable.';

  @override
  String get gitUiRepositoryStatusUnavailable =>
      'Repository status unavailable';

  @override
  String gitUiAmendRevision(String revision) {
    return 'Amend $revision';
  }

  @override
  String get gitUiAddSignOffTrailer => 'Add sign-off trailer';

  @override
  String get gitUiUseConfiguredSigningPolicy => 'Use configured signing policy';

  @override
  String get gitUiCryptographicallySignThisCommit =>
      'Cryptographically sign this commit';

  @override
  String get gitUiDoNotSignThisCommit => 'Do not sign this commit';

  @override
  String get gitUiRecentCommitMessages => 'Recent commit messages…';

  @override
  String get gitUiUseConfiguredCommitTemplate =>
      'Use configured commit template…';

  @override
  String get gitUiAuthorIdentityAndConfiguredHooks =>
      'Author identity and configured hooks…';

  @override
  String get gitUiDraftMessage => 'Draft message…';

  @override
  String get gitUiCommitOptions => 'Commit options';

  @override
  String gitUiDraftRetainedInMemorySavingItFailedArg0(String arg0) {
    return 'Draft retained in memory; saving it failed. $arg0';
  }

  @override
  String get gitUiCommitMessage => 'Commit message';

  @override
  String get gitUiGitOperationInProgress => 'Git operation in progress';

  @override
  String get gitUiCancel => 'Cancel';

  @override
  String get gitUiAmendStaged => 'Amend staged';

  @override
  String gitUiCommitStagedCount(String count) {
    return 'Commit staged ($count)';
  }

  @override
  String get gitUiCommitAndPush => 'Commit and Push';

  @override
  String get gitUiNoReadableCommitTemplateIsConfigured =>
      'No readable commit template is configured.';

  @override
  String get gitUiCommitIdentityAndHooks => 'Commit identity and hooks';

  @override
  String get gitUiRecentMessages => 'Recent messages';

  @override
  String get gitUiReplaceMessageDraft => 'Replace message draft?';

  @override
  String get gitUiReplaceTheExistingCommitMessageWithTheSelectedMessage =>
      'Replace the existing commit message with the selected message?';

  @override
  String get gitUiReplaceDraft => 'Replace draft';

  @override
  String gitUiLocalCommitArg0Exists(String arg0) {
    return 'Local commit $arg0 exists.';
  }

  @override
  String gitUiLocalCommitArg0ExistsReviewLogBeforeAttemptingAnotherCommit(
    String arg0,
  ) {
    return 'Local commit $arg0 exists. Review Log before attempting another commit. The message draft has been retained.';
  }

  @override
  String get gitUiCommitAuthorName => 'Commit author name';

  @override
  String get gitUiCommitAuthorEmail => 'Commit author email';

  @override
  String get gitUiConfiguredDefault => 'configured default';

  @override
  String get gitUiOpenpgp => 'OpenPGP';

  @override
  String gitUiSigningArg0Arg1(String arg0, String arg1) {
    return 'Signing: $arg0 · $arg1';
  }

  @override
  String gitUiConfiguredHooksArg0(String arg0) {
    return 'Configured hooks: $arg0';
  }

  @override
  String get gitUiASignOffTrailerIsAStatementInTheMessage =>
      'A sign-off trailer is a statement in the message. It is separate from a cryptographic signature. Saving identity changes repository-local configuration only; your draft is retained.';

  @override
  String get gitUiSaveRepositoryIdentity => 'Save repository identity';

  @override
  String get gitUiStaged => 'Staged';

  @override
  String get gitUiUntracked => 'Untracked';

  @override
  String get gitUiUnstaged => 'Unstaged';

  @override
  String get gitUiConflicts => 'Conflicts';

  @override
  String get gitUiNoChanges => 'No changes';

  @override
  String get gitUiRepositoryChangeTree => 'Repository change tree';

  @override
  String get gitUiChanges => 'Changes';

  @override
  String gitUiGroupCount(String group, String count) {
    return '$group ($count)';
  }

  @override
  String get gitUiExpand => 'Expand';

  @override
  String get gitUiCollapse => 'Collapse';

  @override
  String get gitUiUnstageFile => 'Unstage file';

  @override
  String get gitUiStageFile => 'Stage file';

  @override
  String get gitUiExpandGroup => 'Expand group';

  @override
  String get gitUiCollapseGroup => 'Collapse group';

  @override
  String get gitUiReviewDifference => 'Review difference';

  @override
  String get gitUiUnstageSelectedFiles => 'Unstage selected files';

  @override
  String get gitUiStageSelectedFiles => 'Stage selected files';

  @override
  String get gitUiFileHistoryAndBlame => 'File history and blame…';

  @override
  String get gitUiDeleteUntrackedFile => 'Delete untracked file…';

  @override
  String get gitUiDiscardUnstagedChange => 'Discard unstaged change…';

  @override
  String get gitUiFileHistory => 'File history';

  @override
  String gitUiDiscardUnstagedArg0(String arg0) {
    return 'Discard unstaged $arg0?';
  }

  @override
  String gitUiArg0BytesArg1ReplacesWorkingContentWithTheIndexOr(
    String arg0,
    String arg1,
  ) {
    return '$arg0 bytes · $arg1\nReplaces working content with the index, or deletes this untracked file. Staged content is retained. Unsaved host documents must be reviewed first.';
  }

  @override
  String get gitUiDeleteUntrackedFile2 => 'Delete untracked file';

  @override
  String get gitUiDiscardWorkingChange => 'Discard working change';

  @override
  String gitUiDeleteREMOTEReferenceArg0(String arg0) {
    return 'Delete REMOTE reference $arg0';
  }

  @override
  String get gitUiThisRemovesTheReferenceOnEveryActualPushDestinationListed =>
      'This removes the reference on every actual push destination listed below. Local branches/tags are retained. The expected tips are fixed by this review.';

  @override
  String get gitUiReferenceDoesNotExist => 'reference does not exist';

  @override
  String gitUiArg0ExpectedTipArg1(String arg0, String arg1) {
    return '$arg0\nExpected tip: $arg1';
  }

  @override
  String get gitUiRemoteDeletionCompleted => 'Remote deletion completed.';

  @override
  String gitUiDeleteArg0FromTheRemote(String arg0) {
    return 'Delete $arg0 from the remote?';
  }

  @override
  String get gitUiTheExactDestinationTipsShownAboveWillBeRemovedAny =>
      'The exact destination tips shown above will be removed. Any changed remote tip stops the operation for another review.';

  @override
  String get gitUiReviewAndDeleteFromRemote => 'Review and delete from remote…';

  @override
  String get gitUiDestinationReference => 'Destination reference';

  @override
  String get gitUiReviewDestinations => 'Review destinations';

  @override
  String get gitUiNewRemoteBranch => 'new remote branch';

  @override
  String gitUiArg0Arg1ExpectedArg2(String arg0, String arg1, String arg2) {
    return '$arg0\n$arg1 · expected $arg2';
  }

  @override
  String get gitUiADestinationHasCommitsThatAreUnavailableLocallyFetchThat =>
      'A destination has commits that are unavailable locally. Fetch that reviewed destination before reviewing outgoing history.';

  @override
  String get gitUiFetchReviewedDestination => 'Fetch reviewed destination';

  @override
  String get gitUiChooseADestinationAndReviewTheOutgoingCommits =>
      'Choose a destination and review the outgoing commits.';

  @override
  String get gitUiNoOutgoingCommits => 'No outgoing commits';

  @override
  String get gitUiSelectAnOutgoingCommit => 'Select an outgoing commit';

  @override
  String get gitUiLoadMoreOutgoingCommits => 'Load more outgoing commits';

  @override
  String get gitUiSetThisDestinationAsUpstream =>
      'Set this destination as upstream';

  @override
  String get gitUiChooseExactTagsToPublish => 'Choose exact tags to publish';

  @override
  String get gitUiTagsNone => 'Tags: none';

  @override
  String gitUiTagsArg0Selected(String arg0) {
    return 'Tags: $arg0 selected';
  }

  @override
  String gitUiPublishExactlyArg0(String arg0) {
    return 'Publish exactly: $arg0';
  }

  @override
  String get gitUiPushCompletedTheLocalCommitRemainsAvailableInLog =>
      'Push completed. The local commit remains available in Log.';

  @override
  String get gitUiForceRequiresTheExactDestinationTipsShownInThisReview =>
      'Force requires the exact destination tips shown in this review.';

  @override
  String get gitUiForceWithReviewedLease => 'Force with reviewed lease…';

  @override
  String get gitUiPush => 'Push';

  @override
  String get gitUiForcePushWithReviewedLeases =>
      'Force push with reviewed leases?';

  @override
  String gitUiRewriteArg0OnlyIfEveryRemoteDestinationStillHasThe(String arg0) {
    return 'Rewrite $arg0 only if every remote destination still has the exact tip shown above.\n';
  }

  @override
  String get gitUiOtherPeopleMayAlreadyUseThisHistoryABackgroundFetch =>
      'Other people may already use this history. A background fetch will not renew this lease.';

  @override
  String get gitUiForceWithLease => 'Force with lease';

  @override
  String
  get gitUiTheRemoteOutcomeIsUncertainReviewDestinationsAgainBeforeAnother =>
      'The remote outcome is uncertain. Review destinations again before another push.';

  @override
  String gitUiParentArg0Arg1(String arg0, String arg1) {
    return 'Parent $arg0 · $arg1';
  }

  @override
  String get gitUiRemoteToFetch => 'Remote to fetch';

  @override
  String get gitUiPruneDeletedRemoteTrackingBranches =>
      'Prune deleted remote-tracking branches';

  @override
  String
  get gitUiFetchUpdatesRemoteTrackingInformationWithoutReplacingWorkingFiles =>
      'Fetch updates remote-tracking information without replacing working files.';

  @override
  String get gitUiFetch => 'Fetch';

  @override
  String get gitUiSourceRemote => 'Source remote';

  @override
  String get gitUiSourceBranch => 'Source branch';

  @override
  String get gitUiReviewedStrategy => 'Reviewed strategy';

  @override
  String get gitUiMerge => 'Merge';

  @override
  String get gitUiRebase => 'Rebase';

  @override
  String get gitUiStopIfTheDestinationCannotFastForwardNeverMergeOr =>
      'Stop if the destination cannot fast-forward; never merge or rebase.';

  @override
  String get gitUiMergeWithAMergeCommitIncludingWhenFastForwardIs =>
      'Merge with a merge commit, including when fast-forward is possible.';

  @override
  String get gitUiMergeAllowFastForwardWhenPossible =>
      'Merge; allow fast-forward when possible.';

  @override
  String get gitUiRebaseLocalHistoryWhilePreservingLocalMergeCommits =>
      'Rebase local history while preserving local merge commits.';

  @override
  String get gitUiRebaseLocalCommitsAsALinearHistory =>
      'Rebase local commits as a linear history.';

  @override
  String get gitUiGitIsConfiguredForInteractiveRebaseSelectAPullStrategy =>
      'Git is configured for interactive rebase. Select a pull strategy explicitly here, or fetch and open Rebase… to review a plan.';

  @override
  String get gitUiUseReviewedOrdinaryRebaseForThisPull =>
      'Use reviewed ordinary rebase for this pull';

  @override
  String get gitUiOptions => 'Options';

  @override
  String get gitUiAlwaysCreateAMergeCommitNoFastForward =>
      'Always create a merge commit (no fast-forward)';

  @override
  String get gitUiPreserveLocalMergeCommits => 'Preserve local merge commits';

  @override
  String get gitUiLocalChangesMayPreventPullReviewCommitThemOrExplicitly =>
      'Local changes may prevent pull. Review/commit them or explicitly create a stash.';

  @override
  String get gitUiStashes => 'Stashes';

  @override
  String get gitUiCreateOrReviewStash => 'Create or review stash…';

  @override
  String get gitUiPullWithSelectedStrategy => 'Pull with selected strategy';

  @override
  String get gitUiRepositoryURLOrLocalGitSource =>
      'Repository URL or local Git source';

  @override
  String get gitUiHttpsSSHOrLocalPath => 'HTTPS, SSH, or local path';

  @override
  String get gitUiFolderToInitialize => 'Folder to initialize';

  @override
  String get gitUiFinalCloneDestination => 'Final clone destination';

  @override
  String get gitUiChoose => 'Choose…';

  @override
  String get gitUiCreatesGitMetadataOnlyExistingFilesAreNotStagedOr =>
      'Creates Git metadata only. Existing files are not staged or committed.';

  @override
  String get gitUiTheFinalDestinationMustBeAbsentOrEmptyExistingUser =>
      'The final destination must be absent or empty. Existing user data is never overwritten.';

  @override
  String get gitUiInitialBranchBlankUsesEffectiveGitPolicy =>
      'Initial branch · blank uses effective Git policy';

  @override
  String get gitUiSelectedBranchOptional => 'Selected branch · optional';

  @override
  String get gitUiExplicitlyInitializeUpdateSubmodulesRecursively =>
      'Explicitly initialize/update submodules recursively';

  @override
  String get gitUiPreparingGitOperation => 'Preparing Git operation…';

  @override
  String get gitUiThisAttemptCreated => 'This attempt created';

  @override
  String get gitUiTheDestinationExistedBeforeThisAttempt =>
      'The destination existed before this attempt:';

  @override
  String get gitUiTheDirectoryRemainsForInspectionReviewItBeforeAnotherClone =>
      'The directory remains for inspection. Review it before another clone attempt.';

  @override
  String get gitUiNoDestinationDirectoryRemains =>
      'No destination directory remains.';

  @override
  String get gitUiCancelProcess => 'Cancel process';

  @override
  String get gitUiInitialize => 'Initialize';

  @override
  String get gitUiClone => 'Clone';

  @override
  String get gitUiChooseNewBase => 'Choose new base';

  @override
  String get gitUiChooseUpstreamBoundary => 'Choose upstream boundary';

  @override
  String get gitUiNewBase => 'New base';

  @override
  String get gitUiUpstreamBoundaryExcluded => 'Upstream boundary · excluded';

  @override
  String get gitUiSameAsUpstreamBoundary => 'Same as upstream boundary';

  @override
  String get gitUiChooseBranchTagOrCommit => 'Choose branch, tag or commit…';

  @override
  String get gitUiUseUpstreamAsNewBase => 'Use upstream as new base';

  @override
  String get gitUiChooseAValidBranchTagOrCommitFromLog =>
      'Choose a valid branch, tag or commit from Log.';

  @override
  String get gitUiTheFirstRetainedCommitInABranchBlockCannotSquash =>
      'The first retained commit in a branch block cannot squash or fixup: it has no preceding target.';

  @override
  String gitUiBranchBlockArg0(String arg0) {
    return 'Branch block $arg0\n';
  }

  @override
  String get gitUiRewordWillRequestANewMessage =>
      '[Reword will request a new message]\n';

  @override
  String get gitUiPlannedCommitMessages => 'Planned commit messages';

  @override
  String
  get gitUiOriginalCombinedMessagePreviewGitRequestsTheFinalRewordSquash =>
      'Original/combined message preview · Git requests the final reword/squash messages';

  @override
  String gitUiResultArg0Arg1(String arg0, String arg1) {
    return 'Result $arg0\n$arg1';
  }

  @override
  String gitUiCurrentBranchBranch(String branch) {
    return 'Current branch: $branch';
  }

  @override
  String get gitUiDetachedHEAD2 => 'Detached HEAD';

  @override
  String
  get gitUiRebaseRewritesCommitIdentitiesRemoteTrackingInformationCannotProveHistory =>
      'Rebase rewrites commit identities. Remote-tracking information cannot prove history has never been published.';

  @override
  String get gitUiIncludeRootCommits => 'Include root commits';

  @override
  String get gitUiMergeCommits => 'Merge commits';

  @override
  String get gitUiFlattenHistory => 'Flatten history';

  @override
  String get gitUiPreserveBranchStructure => 'Preserve branch structure';

  @override
  String get gitUiAutosquash => 'Autosquash';

  @override
  String get gitUiPrepareGitPlan => 'Prepare Git plan';

  @override
  String gitUiCommitsToReplayCount(String count) {
    return 'Commits to replay: $count';
  }

  @override
  String get gitUiIncludesAllRootCommitsReachableFromThisBranch =>
      'Includes all root commits reachable from this branch.';

  @override
  String gitUiCommitsAfterBoundaryWillBeReplayedOntoBaseTheBoundary(
    String boundary,
    String base,
  ) {
    return 'Commits after $boundary will be replayed onto $base; the boundary itself is excluded.';
  }

  @override
  String get gitUiRoot => 'Root';

  @override
  String get gitUiGitBranchLabelResetMergeStructure =>
      'Git branch/label/reset/merge structure';

  @override
  String get gitUiChooseAnExplicitOldBoundaryOrRootModeThenPrepare =>
      'Choose an explicit old boundary or root mode, then prepare the plan.';

  @override
  String get gitUiMoveUp => 'Move up';

  @override
  String get gitUiMoveDown => 'Move down';

  @override
  String get gitUiResetPlan => 'Reset plan';

  @override
  String gitUiBranchBlockArg02(String arg0) {
    return ' · branch block $arg0';
  }

  @override
  String get gitUiSelectACommitForDetailsAndChangedFiles =>
      'Select commit to view changes';

  @override
  String get gitUiPreviewCombinedCommitMessages =>
      'Preview combined commit messages…';

  @override
  String get gitUiAltMovesTheSelectedCommitUnrelatedBranchReferencesWillNot =>
      'Alt+↑/↓ moves the selected commit. Unrelated branch references will not be updated automatically.';

  @override
  String get gitUiCancelPlan => 'Cancel plan';

  @override
  String get gitUiStartReviewedRebase => 'Start reviewed rebase?';

  @override
  String gitUiRewriteArg0PlannedCommitsOnArg1DroppedCommitsRemainVisibly(
    String arg0,
    String arg1,
  ) {
    return 'Rewrite $arg0 planned commits on $arg1. Dropped commits remain visibly marked in this plan until you start.';
  }

  @override
  String get gitUiStartRebase => 'Start rebase';

  @override
  String get gitUiNoContinuingGitOperation => 'No continuing Git operation';

  @override
  String get gitUiStoppedForEditingAmend => ' · stopped for editing/amend';

  @override
  String get gitUiTheseAreUnmergedIndexEntriesPossiblyFromAStashApplication =>
      'These are unmerged index entries, possibly from a stash application. Git has no stash continue or abort command.';

  @override
  String get gitUiEditTheWorkingFilesStageAndAmendTheCurrentCommit =>
      'Edit the working files, stage and amend the current commit, then continue this rebase.';

  @override
  String gitUiArg0Arg1UnmergedStagesArg2(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return '$arg0$arg1 · unmerged stages $arg2';
  }

  @override
  String get gitUiTheIndexHasNoUnresolvedEntries =>
      'The index has no unresolved entries.';

  @override
  String get gitUiKeepTheCurrentCommitAsAnEmptyCommit =>
      'Keep the current commit as an empty commit';

  @override
  String get gitUiTheRealIndexHasNoStagedChangesCreateAnExplicit =>
      'The real index has no staged changes. Create an explicit empty commit, then continue the sequencer if it remains active.';

  @override
  String get gitUiKeepEmptyCommit => 'Keep empty commit…';

  @override
  String get gitUiGitWillTryToReturnToTheOperationSStarting =>
      'Git will try to return to the operation’s starting point. Pre-existing unstaged, untracked and unsaved contents are not guaranteed to be recovered.';

  @override
  String get gitUiSkipTheCurrentCommitAndContinueWithTheNextPlanned =>
      'Skip the current commit and continue with the next planned commit.';

  @override
  String
  get gitUiForgetThisOperationSBookkeepingWhileRetainingTheCurrentFiles =>
      'Forget this operation’s bookkeeping while retaining the current files and index.';

  @override
  String gitUiContinueArg0(String arg0) {
    return 'Continue $arg0';
  }

  @override
  String get gitUiReloadConflictVersions => 'Reload conflict versions?';

  @override
  String get gitUiReplaceTheUnsavedResultDraftWithTheCurrentWorkingFile =>
      'Replace the unsaved Result draft with the current working file. Saved working content is retained.';

  @override
  String get gitUiLoadingConflictVersions => 'Loading conflict versions…';

  @override
  String get gitUiLoadingConflict => 'Loading conflict';

  @override
  String get gitUiBaseLeft => 'Base → left';

  @override
  String get gitUiBaseRight => 'Base → right';

  @override
  String get gitUiNoBaseEntryForThisConflict =>
      'No base entry for this conflict';

  @override
  String get gitUiAcceptEntireLeftFile => 'Accept entire left file…';

  @override
  String get gitUiAcceptEntireRightFile => 'Accept entire right file…';

  @override
  String get gitUiPreviousConflictRegion => 'Previous conflict region';

  @override
  String get gitUiNextConflictRegion => 'Next conflict region';

  @override
  String get gitUiManualResolution => 'Manual resolution';

  @override
  String gitUiRegionArg0Arg1Arg2Reviewed(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return 'Region $arg0/$arg1 · $arg2 reviewed';
  }

  @override
  String
  get gitUiSourceAlignmentExceededTheTextComparisonLimitSourcePanesRemain =>
      'Source alignment exceeded the text comparison limit; source panes remain available for manual review.';

  @override
  String get gitUiAcceptLeftRegion => 'Accept left region';

  @override
  String get gitUiAcceptRightRegion => 'Accept right region';

  @override
  String get gitUiKeepManualResultForRegion => 'Keep manual result for region';

  @override
  String get gitUiApplyGitSNonConflictingChanges =>
      'Apply Git’s non-conflicting changes?';

  @override
  String get gitUiReplaceTheCurrentResultDraftWithGitSMergePreview =>
      'Replace the current result draft with Git’s merge preview. This discards unsaved manual result edits; the working file is unchanged until Save.';

  @override
  String get gitUiUseMergePreview => 'Use merge preview';

  @override
  String get gitUiApplyNonConflictingChanges =>
      'Apply non-conflicting changes…';

  @override
  String get gitUiLeftSource => 'Left source';

  @override
  String get gitUiResult => 'Result';

  @override
  String get gitUiRightSource => 'Right source';

  @override
  String get gitUiStage2 => 'Stage 2';

  @override
  String get gitUiStage3 => 'Stage 3';

  @override
  String
  get gitUiConflictVersionsAreUnavailableRefreshToReviewTheirCurrentState =>
      'Conflict versions are unavailable. Refresh to review their current state.';

  @override
  String get gitUiResultSavedToDiskTheIndexStillDeterminesWhetherThis =>
      'Result saved to disk. The index still determines whether this file is resolved.';

  @override
  String get gitUiSaveResultDraft => 'Save result draft';

  @override
  String get gitUiApplyResultAndStageResolution =>
      'Apply result and stage resolution';

  @override
  String get gitUiResultEditableUTF8WorkingContent =>
      'Result · editable UTF-8 working content';

  @override
  String get gitUiEditableConflictResult => 'Editable conflict result';

  @override
  String gitUiLeftArg0Arg1RightArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'Left: $arg0 · $arg1\nRight: $arg2 · $arg3';
  }

  @override
  String get gitUiChooseContentDeletionOrASubmoduleCommitExplicitlyNoBinary =>
      'Choose content, deletion, or a submodule commit explicitly. No binary data is decoded as editable text.';

  @override
  String get gitUiUseEntireLeftContent => 'Use entire left content…';

  @override
  String get gitUiUseEntireRightContent => 'Use entire right content…';

  @override
  String get gitUiDeleteThisPath => 'Delete this path…';

  @override
  String get gitUiResolvedSubmoduleCommit => 'Resolved submodule commit';

  @override
  String get gitUiStageThisExactGitlinkInTheParentThisDoesNot =>
      'Stage this exact gitlink in the parent. This does not check out or commit the submodule.';

  @override
  String get gitUiSetResolvedGitlink => 'Set resolved gitlink…';

  @override
  String gitUiBaseStageArg0(String arg0) {
    return 'Base → stage $arg0';
  }

  @override
  String get gitUiTheResultWasEditedKeepTheManualResultOrSelect =>
      'The result was edited. Keep the manual result or select another unchanged region.';

  @override
  String gitUiApplyArg0Resolution(String arg0) {
    return 'Apply $arg0 resolution?';
  }

  @override
  String get gitUiStageTheChosenGitlinkCommitInTheParentTheSubmodule =>
      'Stage the chosen gitlink commit in the parent. The submodule checkout and its files are not replaced.';

  @override
  String gitUiReplacesTheEntireWorkingPathArg0AndStagesTheDecision(
    String arg0,
  ) {
    return 'Replaces the entire working path $arg0 and stages the decision. Current working content and any unsaved result draft will be discarded.';
  }

  @override
  String get gitUiApplyEntireFileDecision => 'Apply entire file decision';

  @override
  String get gitUiStageThisConflictResolution =>
      'Stage this conflict resolution?';

  @override
  String gitUiUseTheEntireEditedResultAsArg0GitRecordsThe(
    String arg0,
    String arg1,
  ) {
    return 'Use the entire edited Result as $arg0. Git records the path resolved when it is staged. Review all intended content first.$arg1';
  }

  @override
  String get gitUiApplyAndStage => 'Apply and stage';

  @override
  String get gitUiReviewResultTextFormatChanges =>
      'Review result text format changes';

  @override
  String get gitUiSaveReviewedResult => 'Save reviewed result';

  @override
  String
  get gitUiNativeGitTableAccessibilityIsUnavailableRetryAfterReconnectingThe =>
      'Native Git table accessibility is unavailable. Retry after reconnecting the application.';

  @override
  String get gitUiSans => 'Sans';

  @override
  String get gitUiSelect => 'Select';

  @override
  String get gitUiContextMenu => 'Context menu';

  @override
  String get gitUiCopyText => 'Copy text';

  @override
  String get gitUiLoadingRow => 'Loading row';

  @override
  String get gitUiRetry => 'Retry';

  @override
  String get gitUiGitMessage => 'Git message';

  @override
  String get gitUiCancelPrompt => 'Cancel prompt';

  @override
  String get gitUiUseMessageAndContinue => 'Use message and continue';

  @override
  String get gitUiRespondPrivately => 'Respond privately';

  @override
  String gitUiViewPreferencesCouldNotBeSavedArg0(String arg0) {
    return 'View preferences could not be saved: $arg0';
  }

  @override
  String gitUiCommitDraftStorageArg0(String arg0) {
    return 'Commit draft storage: $arg0';
  }

  @override
  String gitUiViewPreferencesCouldNotBeReadArg0(String arg0) {
    return 'View preferences could not be read: $arg0';
  }

  @override
  String gitUiCommitDraftWasRetainedInMemoryButCouldNotBe(String arg0) {
    return 'Commit draft was retained in memory but could not be saved: $arg0';
  }

  @override
  String get gitUiTheReviewedRepositoryIsReadOnlyForThisOperationHistory =>
      'The reviewed repository is read-only for this operation. History and content inspection remain available.';

  @override
  String gitUiGitReturnedArg0TheApplicationCouldNotRefreshItsDocuments(
    String arg0,
    String arg1,
  ) {
    return 'Git returned $arg0. The application could not refresh its documents: $arg1';
  }

  @override
  String get gitUiSelectCommitInLog => 'Select commit in Log…';

  @override
  String get gitUiCurrentBranch => 'Current branch';

  @override
  String get gitUiNoMatchingBranchesOrTagsSelectACommitInLog =>
      'No matching branches or tags. Select a commit in Log.';

  @override
  String get gitUiBranches => 'Branches';

  @override
  String get gitUiPushCommits => 'Push commits';

  @override
  String gitUiPullIntoArg0(String arg0) {
    return 'Pull into $arg0';
  }

  @override
  String gitUiResolveArg0(String arg0) {
    return 'Resolve $arg0';
  }

  @override
  String get gitUiCurrentOperation => 'Current operation';

  @override
  String get gitUiRebaseCommits => 'Rebase commits';

  @override
  String get gitUiFetch2 => 'Fetch…';

  @override
  String get gitUiPull => 'Pull…';

  @override
  String get gitUiPush2 => 'Push…';

  @override
  String get gitUiBranches2 => 'Branches…';

  @override
  String get gitUiManageRemotes => 'Manage remotes…';

  @override
  String gitUiMergeIntoArg0(String arg0) {
    return 'Merge into $arg0…';
  }

  @override
  String get gitUiRebase2 => 'Rebase…';

  @override
  String get gitUiConflictsAndCurrentOperation =>
      'Conflicts and current operation…';

  @override
  String get gitUiStashes2 => 'Stashes…';

  @override
  String get gitUiWorktrees => 'Worktrees…';

  @override
  String get gitUiSubmodules => 'Submodules…';

  @override
  String get gitUiReflogAndRecovery => 'Reflog and recovery…';

  @override
  String get gitUiCloneRepository => 'Clone repository…';

  @override
  String get gitUiRevokeRepositoryTrust => 'Revoke repository trust';

  @override
  String get gitUiWaitingForRepositoryStatus => 'Waiting for repository status';

  @override
  String get gitUiRepositoryStatusUnavailableRefresh =>
      'Repository status unavailable; refresh';

  @override
  String get gitUiManageRemotes2 => 'Manage remotes';

  @override
  String gitUiMergeIntoArg02(String arg0) {
    return 'Merge into $arg0';
  }

  @override
  String get gitUiWorktrees2 => 'Worktrees';

  @override
  String get gitUiSubmodules2 => 'Submodules';

  @override
  String get gitUiReflogAndRecovery2 => 'Reflog and recovery';

  @override
  String gitUiCloneRepositoryArg0(String arg0) {
    return 'Clone repository · $arg0';
  }

  @override
  String get gitUiApply => 'Apply';

  @override
  String get gitUiResizeGitPanes => 'Resize Git panes';

  @override
  String gitUiArg0Percent(String arg0) {
    return '$arg0 percent';
  }

  @override
  String gitUiExitStatusStatus(String status) {
    return 'Exit status: $status';
  }

  @override
  String get gitUiRepositoryChangedRefreshAndReviewBeforeTryingAgain =>
      'Repository changed. Refresh and review before trying again.';

  @override
  String get gitUiAnotherOperationHoldsTheRepositoryOrIndexLockWaitThen =>
      'Another operation holds the repository or index lock. Wait, then refresh.';

  @override
  String get gitUiRepositoryTrustIsRequiredForThisOperation =>
      'Repository trust is required for this operation.';

  @override
  String get gitUiTheGitServiceDisconnectedReconnectAndReconcileTheRepository =>
      'The Git service disconnected. Reconnect and reconcile the repository.';

  @override
  String
  get gitUiTheInstalledGitExecutableCannotSupportThisOperationReviewIts =>
      'The installed Git executable cannot support this operation. Review its runtime requirements below.';

  @override
  String get gitUiThisRepositoryIsReadOnlyForTheRequestedOperationReview =>
      'This repository is read-only for the requested operation. Review and history remain available.';

  @override
  String
  get gitUiTheOperationNeedsReconciliationReviewTheResultingRepositoryOrRemote =>
      'The operation needs reconciliation. Review the resulting repository or remote state before repeating it.';

  @override
  String get gitUiGitAuthenticationFailedReviewTheCredentialHelperOrUnlockThe =>
      'Git authentication failed. Review the credential helper or unlock the configured keyring.';

  @override
  String get gitUiSshHostVerificationFailedReviewTheHostIdentityThroughYour =>
      'SSH host verification failed. Review the host identity through your configured SSH tools.';

  @override
  String get gitUiCommitSigningFailedOrWasCancelledReviewTheSigningKey =>
      'Commit signing failed or was cancelled. Review the signing key, agent and configured signing tool.';

  @override
  String get gitUiSetARepositoryAuthorNameAndEmailThenReturnTo =>
      'Set a repository author name and email, then return to the preserved message draft.';

  @override
  String get gitUiGitRejectedTheReviewedUpdateRefreshAndReviewTheActual =>
      'Git rejected the reviewed update. Refresh and review the actual destination before trying again.';

  @override
  String get gitUiWorkingOrStagedChangesPreventThisOperationReviewCommitOr =>
      'Working or staged changes prevent this operation. Review, commit or explicitly stash them.';

  @override
  String get gitUiARequiredGitObjectIsUnavailableReviewShallowOrPartial =>
      'A required Git object is unavailable. Review shallow or partial-repository boundaries and fetch explicitly if needed.';

  @override
  String gitUiGitOperationFailedArg0(String arg0) {
    return 'Git operation failed: $arg0';
  }

  @override
  String get gitUiDiagnostics => 'Diagnostics';

  @override
  String get gitUiAuthorizeGitInspection => 'Authorize Git inspection…';

  @override
  String get gitUiCopyDiagnostics => 'Copy diagnostics';

  @override
  String get gitUiActions => 'Actions';

  @override
  String gitUiBranchAtArg0(String arg0) {
    return 'Branch at $arg0';
  }

  @override
  String get gitUiCreatesALocalBranchWithoutCheckingItOut =>
      'Creates a local branch without checking it out.';

  @override
  String gitUiTagArg0(String arg0) {
    return 'Tag $arg0';
  }

  @override
  String gitUiReadOnlySnapshotArg0(String arg0) {
    return 'Read-only snapshot · $arg0';
  }

  @override
  String get gitUiCherryPickCommits => 'Cherry-pick commits';

  @override
  String get gitUiRevertCommits => 'Revert commits';

  @override
  String get gitUiCompareToFullRevisionID => 'Compare to full revision ID';

  @override
  String gitUiTreeComparisonDirectionArg0TheRevisionEnteredHere(String arg0) {
    return 'Tree comparison direction: $arg0 → the revision entered here.';
  }

  @override
  String get gitUiEnterAFullValidObjectID => 'Enter a full valid object ID.';

  @override
  String gitUiArg0Arg1TreeComparison(String arg0, String arg1) {
    return '$arg0 → $arg1 · tree comparison';
  }

  @override
  String gitUiResetArg0ToArg1(String arg0, String arg1) {
    return 'Reset $arg0 to $arg1';
  }

  @override
  String
  get gitUiMovesHEADCurrentBranchReflogDoesNotRecoverArbitraryUntracked =>
      'Moves HEAD/current branch. Reflog does not recover arbitrary untracked or unsaved content.';

  @override
  String get gitUiMoveHEADKeepIndexAndWorkingFiles =>
      'Move HEAD; keep index and working files.';

  @override
  String get gitUiMoveHEADAndReplaceIndexKeepWorkingFiles =>
      'Move HEAD and replace index; keep working files.';

  @override
  String
  get gitUiReplaceHEADIndexAndTrackedWorkingFilesMayOverwriteObstructing =>
      'Replace HEAD, index and tracked working files; may overwrite obstructing untracked files.';

  @override
  String get gitUiReplaceHEADIndexAndEligibleFilesRefuseIfLocalChanges =>
      'Replace HEAD/index and eligible files; refuse if local changes would be lost.';

  @override
  String gitUiResetWithArg0(String arg0) {
    return 'Reset with $arg0?';
  }

  @override
  String gitUiArg0Arg1ReviewTheSelectedModeSEffectsBeforeApplying(
    String arg0,
    String arg1,
  ) {
    return '$arg0 → $arg1\nReview the selected mode’s effects before applying.';
  }

  @override
  String gitUiResetArg0(String arg0) {
    return 'Reset $arg0';
  }

  @override
  String gitUiTargetArg0(String arg0) {
    return 'Target $arg0';
  }

  @override
  String get gitUiTagName => 'Tag name';

  @override
  String get gitUiAnnotatedTag => 'Annotated tag';

  @override
  String get gitUiCryptographicSigning => 'Cryptographic signing';

  @override
  String get gitUiConfiguredPolicy => 'Configured policy';

  @override
  String get gitUiSignThisTag => 'Sign this tag';

  @override
  String get gitUiDoNotSign => 'Do not sign';

  @override
  String get gitUiTagMessage => 'Tag message';

  @override
  String get gitUiCreatesTheTagLocallyPublishSelectedTagsExplicitlyInPush =>
      'Creates the tag locally. Publish selected tags explicitly in Push review.';

  @override
  String gitUiCompleteTreesArg0Arg1(String arg0, String arg1) {
    return 'Complete trees: $arg0 → $arg1';
  }

  @override
  String get gitUiNextChangedFilePage => 'Next changed-file page';

  @override
  String get gitUiReadOnlyRepositorySnapshotOpeningAFileNeverChecksOut =>
      'Read-only repository snapshot. Opening a file never checks out this revision.';

  @override
  String get gitUiOpenReadOnlyVersion => 'Open read-only version';

  @override
  String get gitUiRestoreThisPathWaitingForRepositoryStatus =>
      'Restore this path… · Waiting for repository status';

  @override
  String get gitUiRestoreThisPath => 'Restore this path…';

  @override
  String gitUiHistoryArg0(String arg0) {
    return 'History · $arg0';
  }

  @override
  String gitUiRestoreArg0(String arg0) {
    return 'Restore $arg0?';
  }

  @override
  String gitUiReplaceThisWorkingPathWithRevisionArg0ExistingStagedContent(
    String arg0,
  ) {
    return 'Replace this working path with revision $arg0. Existing staged content is retained.';
  }

  @override
  String get gitUiRestoreWorkingFile => 'Restore working file';

  @override
  String gitUiFileHistoryFollowsRenamesArg0(String arg0) {
    return 'File history follows renames · $arg0';
  }

  @override
  String get gitUiBlameCommittedContent => 'Blame · committed content';

  @override
  String get gitUiBlame => 'Blame…';

  @override
  String gitUiArg0WorkingTree(String arg0) {
    return '$arg0 → Working Tree';
  }

  @override
  String get gitUiOpenReadOnlyHistoricalFile =>
      'Open read-only historical file';

  @override
  String get gitUiCompareToCurrentFile => 'Compare to current file';

  @override
  String get gitUiCompareToParent => 'Compare to parent…';

  @override
  String gitUiCommittedArg0UnsavedEditorContentIsNotPartOfThese(String arg0) {
    return 'Committed $arg0 · unsaved editor content is not part of these annotations';
  }

  @override
  String gitUiHistoryFromArg0(String arg0) {
    return 'History from $arg0';
  }

  @override
  String get gitUiBoundary => ' · boundary';

  @override
  String gitUiArg0Arg1OriginalLineArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0  $arg1\nOriginal line $arg2$arg3';
  }

  @override
  String get gitUiPreviousLines => 'Previous lines';

  @override
  String get gitUiNextLines => 'Next lines';

  @override
  String gitUiExplicitApplicationOrderDestinationArg0(String arg0) {
    return 'Explicit application order · destination $arg0';
  }

  @override
  String get gitUiAddFullCommitObjectID => 'Add full commit object ID';

  @override
  String get gitUiAddReviewedCommit => 'Add reviewed commit…';

  @override
  String get gitUiMoveEarlier => 'Move earlier';

  @override
  String get gitUiMoveLater => 'Move later';

  @override
  String get gitUiRemoveFromReviewedSequence => 'Remove from reviewed sequence';

  @override
  String get gitUiApplyChangesWithoutCreatingCommits =>
      'Apply changes without creating commits';

  @override
  String get gitUiUseThisExplicitMainlineParentForMergeCommits =>
      'Use this explicit mainline parent for merge commits';

  @override
  String get gitUiEmptyOrAlreadyAppliedCommitsMayStopGitForAn =>
      'Empty or already-applied commits may stop Git for an explicit skip or continuation decision.';

  @override
  String get gitUiRevertInReviewedOrder => 'Revert in reviewed order';

  @override
  String get gitUiCherryPickInReviewedOrder => 'Cherry-pick in reviewed order';

  @override
  String get gitUiReturnToFiles => 'Return to Files';

  @override
  String get gitUiGit => 'Git';

  @override
  String get gitUiCommit => 'Commit';

  @override
  String get gitUiBackToCommit => 'Back to Commit';

  @override
  String get gitUiSelectAChangeToReview => 'Select a change to review';

  @override
  String get gitUiLoadingBranch => 'Loading branch…';

  @override
  String get gitUiBranchUnavailable => 'Branch unavailable';

  @override
  String get gitUiUnbornHEAD => 'Unborn HEAD';

  @override
  String gitUiDetachedHEADRevision(String revision) {
    return 'Detached HEAD · $revision';
  }

  @override
  String get gitUiContinueAction => 'Continue';

  @override
  String get gitUiPick => 'Pick';

  @override
  String get gitUiReword => 'Reword';

  @override
  String get gitUiEdit => 'Edit';

  @override
  String get gitUiSquash => 'Squash';

  @override
  String get gitUiFixup => 'Fixup';

  @override
  String get gitUiDrop => 'Drop';

  @override
  String get gitUiAbort => 'Abort';

  @override
  String get gitUiSkip => 'Skip';

  @override
  String get gitUiQuit => 'Quit operation';

  @override
  String get gitUiSoft => 'Soft';

  @override
  String get gitUiMixed => 'Mixed';

  @override
  String get gitUiHard => 'Hard';

  @override
  String get gitUiKeep => 'Keep';

  @override
  String get gitUiCreate => 'Create';

  @override
  String get gitUiApplyStash => 'Apply stash';

  @override
  String get gitUiPopStash => 'Pop stash';

  @override
  String get gitUiDropStashAction => 'Drop stash';

  @override
  String get gitUiEditedResult => 'Edited result';

  @override
  String get gitUiLeftContent => 'Left content';

  @override
  String get gitUiRightContent => 'Right content';

  @override
  String get gitUiDeletePath => 'Delete path';

  @override
  String get gitUiSubmoduleCommit => 'Submodule commit';

  @override
  String get gitUiPresentContent => 'Available content';

  @override
  String get gitUiAbsentContent => 'Absent';

  @override
  String get gitUiBinaryContent => 'Binary content';

  @override
  String get gitUiTooLargeContent => 'Content exceeds the display limit';

  @override
  String get gitUiUnavailableContent => 'Unavailable content';

  @override
  String get gitUiGitlinkContent => 'Submodule pointer';

  @override
  String get gitUiSymlinkContent => 'Symbolic link';

  @override
  String get gitUiNoOperation => 'No operation';

  @override
  String get gitUiCherryPickOperation => 'Cherry-pick';

  @override
  String get gitUiRevertOperation => 'Revert';

  @override
  String get gitUiApplyMailboxOperation => 'Apply patches';

  @override
  String get gitUiSquashOperation => 'Squash merge';

  @override
  String get gitUiUnmergedOperation => 'Unmerged index';

  @override
  String get gitUiWaitingForPromptPhase => 'Waiting for your response';

  @override
  String get gitUiStoppedPhase => 'Stopped for review';

  @override
  String get gitUiCompletedPhase => 'Completed';

  @override
  String get gitUiFailedPhase => 'Failed';

  @override
  String get gitUiCancelledPhase => 'Cancelled';

  @override
  String get gitUiUncertainPhase => 'Outcome requires reconciliation';

  @override
  String gitUiStageVersion(String stage) {
    return 'Conflict stage $stage';
  }

  @override
  String get gitUiGitMergePreview => 'Git merge preview';

  @override
  String get gitUiNormalizedWorking => 'Working Tree · Git normalized';

  @override
  String gitUiPercentValue(String value) {
    return '$value percent';
  }

  @override
  String gitUiOperationActionQuestion(String action, String operation) {
    return '$action $operation?';
  }

  @override
  String gitUiOperationActionEllipsis(String action) {
    return '$action…';
  }

  @override
  String gitUiRebaseStepSemantics(
    String position,
    String action,
    String subject,
  ) {
    return '$position, $action, $subject';
  }

  @override
  String get gitUiUtf8Bom => 'UTF-8 with byte-order mark (BOM)';

  @override
  String get gitUiUtf8NoBom => 'UTF-8 without byte-order mark (BOM)';

  @override
  String get gitUiAddsBom =>
      'This edit adds a UTF-8 byte-order mark (BOM) at the start of the file.';

  @override
  String get gitUiRemovesBom =>
      'This edit removes the UTF-8 byte-order mark (BOM) from the start of the file.';

  @override
  String get gitUiNoLineTerminators => 'No line terminators';

  @override
  String gitUiLineEndings(String format) {
    return '$format line endings';
  }

  @override
  String gitUiMixedLineEndings(String formats) {
    return 'Mixed line endings ($formats)';
  }

  @override
  String gitUiNoFinalLf(String format) {
    return '$format · no final LF';
  }

  @override
  String gitUiLineEndingChange(String before, String after) {
    return 'Line ending format changes from $before to $after. Clipboard text can use different line endings from the original file.';
  }

  @override
  String get gitUiGitFailure =>
      'Git operation failed. Review the diagnostics below.';

  @override
  String get gitUiAbortInline => 'abort';

  @override
  String get gitUiSkipInline => 'skip';

  @override
  String get gitUiQuitInline => 'quit';

  @override
  String get gitUiMergeInline => 'merge';

  @override
  String get gitUiRebaseInline => 'rebase';

  @override
  String get gitUiCherryPickInline => 'cherry-pick';

  @override
  String get gitUiRevertInline => 'revert';

  @override
  String get gitUiApplyMailboxInline => 'applyMailbox';

  @override
  String get gitUiSquashInline => 'squash';

  @override
  String get gitUiUnmergedInline => 'unmerged';

  @override
  String get gitHostFetch => 'Fetch';

  @override
  String get gitHostRefreshGitStatus => 'Refresh Git status';

  @override
  String get gitHostCommitStaged => 'Commit staged';

  @override
  String get gitHostGitBranches => 'Git branches';

  @override
  String get gitHostReviewPush => 'Review push';

  @override
  String get gitHostGit => 'Git';

  @override
  String get gitHostGitOperationsApplyToThisEntireRepositoryAndMay =>
      'Git operations apply to this entire repository and may execute its configured hooks, filters, credential and signing tools.';

  @override
  String get gitHostContentUnavailable => 'Content unavailable';

  @override
  String get gitHostInitializeRepository => 'Initialize repository';

  @override
  String get gitHostCloneRepository => 'Clone repository';

  @override
  String get gitHostInitializeHere => 'Initialize here…';

  @override
  String get gitHostCloneRepository2 => 'Clone repository…';

  @override
  String get gitHostGitLog => 'Git Log';

  @override
  String get gitUiAbsentPlaceholder => '(absent)';

  @override
  String get gitUiUnborn => 'unborn';

  @override
  String gitUiRebasedHistoryRevision(String revision) {
    return 'Rebased history · $revision';
  }

  @override
  String gitUiCurrentHistoryRevision(String revision) {
    return 'Current history · $revision';
  }

  @override
  String gitUiReplayedCommitRevision(String revision) {
    return 'Replayed commit · $revision';
  }

  @override
  String gitUiIncomingContentRevision(String revision) {
    return 'Incoming content · $revision';
  }

  @override
  String get gitUiContentConflict => 'Content conflict';

  @override
  String get gitUiSubmoduleConflict => 'Submodule conflict';

  @override
  String get gitUiSymlinkConflict => 'Symbolic-link conflict';

  @override
  String get gitUiAddAddConflict => 'Added on both sides';

  @override
  String get gitUiModifyDeleteConflict => 'Modified/deleted or renamed/deleted';

  @override
  String gitUiConflictIdentity(String path, String kind) {
    return '$path · $kind';
  }

  @override
  String get gitUiDiscardUnsavedIndexDraft => 'Discard unsaved index draft?';

  @override
  String get gitUiClosingTheIndexEditorDiscardsOnlyItsDraft =>
      'Closing the index editor discards only its draft. The index and working file remain unchanged.';

  @override
  String get gitUiDiscardIndexDraft => 'Discard index draft';

  @override
  String get gitUiDiscardUnsavedConflictDraft =>
      'Discard unsaved conflict result?';

  @override
  String get gitUiClosingTheConflictEditorDiscardsOnlyItsDraft =>
      'Closing the conflict editor discards only its unsaved result draft. Saved working content and the index remain unchanged.';

  @override
  String get gitUiDiscardConflictDraft => 'Discard conflict draft';

  @override
  String get gitUiOpenCurrentFile => 'Open current file';

  @override
  String get gitUiPreviousSearchMatch => 'Previous search match';

  @override
  String get gitUiNextSearchMatch => 'Next search match';

  @override
  String gitUiSearchMatchPosition(String current, String count) {
    return '$current of $count matches';
  }

  @override
  String gitUiSearchResultsLimited(String count) {
    return 'Showing the first $count matches. Refine the search to review more.';
  }

  @override
  String get gitUiRevealRevisionWithoutFilters =>
      'Reveal revision without filters';

  @override
  String get gitUiRestoreHistoryFilters => 'Restore history filters';

  @override
  String get gitUiShowAllAffectedFiles => 'Show All Affected Files';

  @override
  String get gitUiGraphLanes => 'Graph lanes';

  @override
  String gitUiRebaseArg0OntoArg1(String arg0, String arg1) {
    return 'Rebase $arg0 onto $arg1';
  }

  @override
  String get gitUiChangedLine => 'Changed line';

  @override
  String get gitUiCopyHeadRegionIntoIndexDraft =>
      'Copy HEAD region into index draft';

  @override
  String get gitUiCopyWorkingRegionIntoIndexDraft =>
      'Copy working region into index draft';

  @override
  String get gitUiUpdatingConflictRegions => 'Updating conflict regions';

  @override
  String gitUiRemainingConflictMarkers(String count) {
    return 'Result regions with conflict markers: $count';
  }

  @override
  String get gitUiIgnoreLeftRegion => 'Ignore left suggestion';

  @override
  String get gitUiIgnoreRightRegion => 'Ignore right suggestion';

  @override
  String get gitUiIndexAppliedNewerDraftPreserved =>
      'The submitted draft was written to the index. Newer text is still in this editor. Reload and review the current versions before applying it.';

  @override
  String get gitUiNewerConflictDraftRetained =>
      'The submitted result was saved. Your newer result draft is still unsaved.';

  @override
  String get gitUiNoFileHistoryForThisPathAndRevision =>
      'No file history is available for this path and revision.';

  @override
  String get gitUiReviewSavedIndexAndKeepDraft =>
      'Review saved index and keep draft';

  @override
  String get gitUiIndexSourcesChangedSinceApply =>
      'The saved index or its sources changed. The newer draft is retained; review those changes separately before applying it.';

  @override
  String get gitUiReviewSavedMessage => 'Review saved message';

  @override
  String get gitUiSavedMessage => 'Saved message';

  @override
  String get gitUiKeepThisMessage => 'Keep this message';

  @override
  String get gitUiUseSavedMessage => 'Use saved message';

  @override
  String get gitUiCommitDraftChangedInAnotherWindow =>
      'This message changed in another window. Review the saved message before replacing it.';

  @override
  String get gitUiDiscardUnsavedCommitMessages =>
      'Discard unsaved commit messages?';

  @override
  String get gitUiMessagesCouldNotBeSavedStayInThisWindow =>
      'Messages that could not be saved are still in this window. Discarding leaves the saved versions unchanged.';

  @override
  String get gitUiDiscardCommitMessages => 'Discard messages';

  @override
  String get gitUiRemoveFilter => 'Remove filter';

  @override
  String get gitUiNoCommitsYet => 'No commits yet';

  @override
  String get gitUiNativeMenuUnavailable =>
      'The native menu service is unavailable. Try again.';

  @override
  String get gitWorkspaceRootRequired =>
      'Open the repository’s working-tree root to use Git in this workspace.';

  @override
  String gitLocalTrackingDescription(
    String upstream,
    String ahead,
    String behind,
  ) {
    return '$upstream · $ahead ahead, $behind behind. Locally known remote-tracking information; not a live server check.';
  }

  @override
  String get gitUiCommitter => 'Committer';

  @override
  String get gitUiStageSelectedLines => 'Stage selected lines';

  @override
  String get gitUiUnstageSelectedLines => 'Unstage selected lines';

  @override
  String get gitUiEditIndexInThreeWayView => 'Edit Index in Three-Way View…';

  @override
  String get gitUiViewCommitDetails => 'View commit details…';

  @override
  String get gitUiCopyCommitHash => 'Copy commit hash';

  @override
  String get gitUiCommitHash => 'Commit hash';

  @override
  String get gitUiCommitReferences => 'References';

  @override
  String get gitUiCopyCommitMessage => 'Copy commit message';

  @override
  String get gitUiSelectAnotherCommit => 'Select commit';

  @override
  String get gitUiGitLog => 'Git Log';

  @override
  String get gitUiOperationsRequireTrust =>
      'Git operations require workspace trust.';

  @override
  String get gitUiTrustWorkspace => 'Trust workspace';

  @override
  String get gitUiCloseOtherTabs => 'Close other tabs';

  @override
  String get gitUiCloseAllTabs => 'Close all tabs';

  @override
  String get gitUiFileUnchanged => 'Unchanged';

  @override
  String get gitUiFileAdded => 'Added';

  @override
  String get gitUiFileModified => 'Modified';

  @override
  String get gitUiFileDeleted => 'Deleted';

  @override
  String get gitUiFileRenamed => 'Renamed';

  @override
  String get gitUiFileCopied => 'Copied';

  @override
  String get gitUiFileConflicted => 'Conflicted';

  @override
  String get gitUiFileIgnored => 'Ignored';

  @override
  String get gitUiFileTypeChanged => 'Type changed';

  @override
  String gitUiFileStatusStaged(String status) {
    return '$status, staged';
  }

  @override
  String gitUiFileStatusUnstaged(String status) {
    return '$status, unstaged';
  }

  @override
  String gitUiFileStatusHistorical(String status) {
    return '$status in this commit';
  }

  @override
  String get gitUiSelectAnotherBranch => 'Select branch';

  @override
  String get selectInstance => 'Select instance';

  @override
  String get referenceScope => 'Scope';

  @override
  String get referenceNoActiveDocument => 'No active document';

  @override
  String get referenceNoResults => 'No references found';

  @override
  String gitUiDirectoryChanges(
    String immediate,
    String descendant,
    String deleted,
  ) {
    return 'Git changes: $immediate directly in this directory, $descendant in nested directories; $deleted deleted. Review paths in Git Changes.';
  }

  @override
  String get gitUiHideSidebarPanel => 'Hide sidebar panel';

  @override
  String get gitUiShowSidebarPanel => 'Show sidebar panel';

  @override
  String get audio => 'Audio';

  @override
  String get audioRemotePermission => 'Allow remote audio?';

  @override
  String get audioAllowForDocument => 'Allow in this document';

  @override
  String get audioRetry => 'Retry audio';

  @override
  String get audioPause => 'Pause';

  @override
  String get audioPlay => 'Play';

  @override
  String get audioPlaybackFailure =>
      'Audio could not be played. Check the file, connection, or codec and retry.';

  @override
  String get audioPosition => 'Playback position';

  @override
  String get audioUnmute => 'Unmute';

  @override
  String get audioMute => 'Mute';

  @override
  String get audioVolume => 'Volume';

  @override
  String get audioPlaybackRate => 'Playback speed';

  @override
  String get audioLoop => 'Loop';

  @override
  String get insertAudio => 'Insert audio';

  @override
  String get audioFile => 'Choose audio file';

  @override
  String get audioUrl => 'HTTPS audio URL';

  @override
  String get audioStaleTarget =>
      'The original document changed. The audio was not inserted.';

  @override
  String get audioMarkup => 'HTML audio markup';

  @override
  String get speech => 'Speech';

  @override
  String get readAloud => 'Read aloud';

  @override
  String get speechProvider => 'Speech provider';

  @override
  String get speechSystem => 'System speech';

  @override
  String get speechModel => 'Speech model';

  @override
  String get speechVoice => 'Voice';

  @override
  String get speechLanguage => 'Speech language';

  @override
  String get speechSpeed => 'Synthesis speed';

  @override
  String get speechPitch => 'Pitch';

  @override
  String get speechRefresh => 'Discover engines and voices';

  @override
  String get speechCredentialStoreUnavailable =>
      'BusyMark could not access the secure credential service.';

  @override
  String get speechCredentialKeyInvalid => 'Enter a valid speech API key.';

  @override
  String get speechCredentialKeyRequired =>
      'Save a valid provider API key in Speech Settings before requesting speech.';

  @override
  String get speechScope => 'Narration scope';

  @override
  String get speechSelection => 'Selection';

  @override
  String get speechBlock => 'Current block';

  @override
  String get speechSection => 'Current section';

  @override
  String get speechDocument => 'Whole document';

  @override
  String get speechOmissions => 'Omitted content';

  @override
  String get speechNoText => 'There is no narratable text in this scope.';

  @override
  String get speechCloudConsent =>
      'The displayed text is sent to the selected cloud provider. Charges may apply even if you cancel.';

  @override
  String get speechSample => 'Generate voice sample';

  @override
  String get speechSampleText =>
      'This is a short BusyMark voice sample. The reading speed and voice come from the selected speech settings.';

  @override
  String get speechUnavailable => 'The selected speech engine is unavailable.';

  @override
  String get speechSynthesizing => 'Synthesizing audio';

  @override
  String get speechSaveAudio => 'Save audio';

  @override
  String get speechGenerated => 'Synthesized narration';

  @override
  String get speechHeadings => 'Read headings';

  @override
  String get speechCodeBlocks => 'Read code blocks';

  @override
  String get speechInlineCode => 'Read inline code';

  @override
  String get speechTables => 'Read tables';

  @override
  String get speechQuotes => 'Read quotations';

  @override
  String get speechImages => 'Read image descriptions';

  @override
  String get speechFootnotes => 'Read footnotes';

  @override
  String get speechLinks => 'Links';

  @override
  String get speechLinksLabel => 'Read labels';

  @override
  String get speechLinksUrl => 'Read labels and URLs';

  @override
  String get speechLinksSkip => 'Skip links';

  @override
  String get speechBlockPause => 'Paragraph pause in milliseconds';

  @override
  String get speechSectionPause => 'Heading pause in milliseconds';

  @override
  String get speechFilename => 'Generated audio filename';

  @override
  String get speechWav => 'WAV audio';

  @override
  String get speechCancelJob => 'Cancel synthesis';

  @override
  String get speechStop => 'Stop narration';

  @override
  String get speechUnknownLocality =>
      'The selected system voice may use a network service. Allow it to read the displayed text?';

  @override
  String get speechLocalOnly => 'Local speech';

  @override
  String get speechCloud => 'Cloud speech';

  @override
  String get speechStyle => 'Voice style';

  @override
  String get speechPiperModel => 'Piper voice model (.onnx)';

  @override
  String get speechPiperImport => 'Choose Piper model';

  @override
  String get speechAudioReady => 'Audio is ready for playback or saving.';

  @override
  String get speechReadComplete => 'Narration finished.';

  @override
  String get speechProgress => 'Synthesis progress';

  @override
  String get speechTaskDone => 'Completed task.';

  @override
  String get speechTaskOpen => 'Incomplete task.';

  @override
  String get speechMathOmitted => 'Mathematics';

  @override
  String get speechMediaOmitted => 'Existing media';

  @override
  String get speechHiddenOmitted => 'Hidden or unsupported content';

  @override
  String get speechSelectionUnmapped =>
      'Some selected text could not be mapped safely.';

  @override
  String resourceInstalledSize(String size) {
    return 'Installed · $size';
  }

  @override
  String get resourceUpdate => 'Update';

  @override
  String get resourceRepair => 'Reinstall';

  @override
  String get resourceIncompatible => 'Invalid or incompatible installation';

  @override
  String get resourceLicenseAndSource => 'License and source';

  @override
  String get speechPiperInstall => 'Install a Piper voice';

  @override
  String get speechPreviousSegment => 'Previous segment';

  @override
  String get speechNextSegment => 'Next segment';

  @override
  String get diagnosticMarkdownAudioInvalidStructure =>
      'Check that the audio tag has a closing tag and that each source is a direct child of audio.';

  @override
  String get diagnosticMarkdownAudioInvalidAttribute =>
      'Check the audio attribute value. Preload accepts none, metadata or auto. Crossorigin accepts anonymous or use-credentials.';

  @override
  String get diagnosticWritersideAudioUnsupported =>
      'Writerside does not support interactive audio markup. Put the recording in the resources directory and add a resource link.';

  @override
  String get audioChooseFile => 'Choose Audio File';

  @override
  String get audioNoteAttachment =>
      'The audio file will be added as a note attachment.';

  @override
  String get audioFilePermission => 'Allow access to this audio file';

  @override
  String get audioInvalidUrl => 'Enter a valid HTTPS URL without credentials.';

  @override
  String get audioInvalidMarkup => 'Enter one complete HTML audio element.';

  @override
  String get audioCannotResolve =>
      'This audio file is outside the document’s allowed folder or is unavailable.';

  @override
  String get audioExternalOpen => 'Open audio externally';

  @override
  String get audioShowFolder => 'Show in Folder';

  @override
  String get audioRemove => 'Remove audio';

  @override
  String get speechProviderPricing => 'Provider pricing';

  @override
  String get speechBillingUncertain =>
      'The previous request may have incurred charges. Check provider usage before deciding whether to retry.';

  @override
  String get speechNoUsage => 'The provider supplied no complete usage count.';

  @override
  String get speechReportedUsage => 'Provider-reported usage';

  @override
  String speechInputCharacters(int count) {
    return '$count input characters';
  }

  @override
  String speechInputTokens(int count) {
    return '$count input tokens';
  }

  @override
  String speechOutputTokens(int count) {
    return '$count output tokens';
  }

  @override
  String get audioOptions => 'Options';

  @override
  String get apiKeyChecking => 'Checking API key…';

  @override
  String get apiKeyNotConfigured => 'API key not configured';

  @override
  String get apiKeyConfigured => 'API key configured';

  @override
  String get apiKeyUnavailable => 'Unable to access saved API key';

  @override
  String get apiKeyShared => 'AI and Speech use this same API key.';

  @override
  String get apiKeySaveFailed =>
      'BusyMark could not save the API key securely.';

  @override
  String get apiKeyRemoveFailed =>
      'BusyMark could not remove the saved API key.';

  @override
  String get aiOpenSettings => 'Open AI Settings';

  @override
  String get aiSharedContentPreview => 'Content to modify and share with AI';

  @override
  String aiInstructionTooLong(int max) {
    return 'Use no more than $max characters for the instruction.';
  }

  @override
  String get speechNarrationPreview => 'Narration preview';

  @override
  String get speechProviderNotConfigured =>
      'This speech provider is not configured.';

  @override
  String get openSpeechSettings => 'Open Speech Settings';

  @override
  String speechModelDiscoveryIssue(String reason) {
    return 'Model discovery failed: $reason';
  }

  @override
  String speechVoiceDiscoveryIssue(String reason) {
    return 'Voice discovery failed: $reason';
  }

  @override
  String get speechDiscoveryNoModels =>
      'No compatible speech models were found.';

  @override
  String get speechDiscoveryNoVoices => 'No voices are available.';

  @override
  String get speechDiscoveryInvalidResponse =>
      'The provider returned an invalid discovery response.';

  @override
  String get speechDiscoveryPagination =>
      'The provider returned invalid pagination information.';

  @override
  String get speechDiscoveryTimeout => 'Discovery timed out.';

  @override
  String get speechDiscoveryCredentialRejected =>
      'The provider rejected the API key.';

  @override
  String get speechDiscoveryRateLimit =>
      'The provider rate limit or quota was reached.';

  @override
  String get speechDiscoveryUnavailable =>
      'The provider is currently unavailable.';

  @override
  String get speechDiscoveryResponseTooLarge =>
      'The discovery response exceeded the size limit.';

  @override
  String get speechProviderChecking => 'Checking speech provider…';

  @override
  String get speechProviderUnverified => 'Provider has not been verified.';

  @override
  String get speechDiscoveryComplete => 'Speech capabilities discovered.';
}
