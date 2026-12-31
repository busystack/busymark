import 'package:busymark/src/shell/bookmarks_panel.dart';
import 'package:busymark/src/shell/bookmark_indicators.dart';
import 'package:busymark/src/bookmarks/bookmark.dart';
import 'package:busymark/src/bookmarks/bookmark_store.dart';
import 'package:busymark/src/shell/bookmark_dialogs.dart';
import 'package:busymark/src/shell/search/match_navigation.dart';
import 'package:busymark/src/nextcloud_notes/application/nextcloud_connection.dart';
import '../support/workspace_providers.dart';
import '../support/controlled_image_http_client.dart';
import '../support/document_history_harness.dart';
import 'package:busymark/src/core/save_destination.dart';
import 'package:busymark/src/app/linux/linux_page_frame.dart';
import 'package:busymark/src/shell/workspace/workspace_screen.dart';
import 'package:busymark/src/preview/visualization_card.dart';
import 'package:busymark/src/references/reference_controller.dart';
import 'package:busymark/src/git/application/shared_git_presentation.dart';
import '../support/native_menu_probe.dart';
import 'package:busymark/src/spellcheck/spelling_catalog.dart';
import 'package:busymark/src/shell/workspace/welcome_screen.dart';
import 'package:busymark/src/shell/workspace/settings_screen.dart';
import 'package:busymark/src/app/keymap_controller.dart';
import 'package:busymark/src/app/keyboard_shortcut_badge.dart';
import 'package:busymark/src/app/shortcut_binding.dart';
import 'package:busymark/src/app/shortcut_capture.dart';
import 'package:busymark/src/shell/workspace/keyboard_shortcuts_settings.dart';
import 'package:busymark/src/search/search_session.dart';
import 'package:busymark/src/core/path_utils.dart';
import 'package:busymark/src/platform/native_writerside_dialog_service.dart';
import 'dart:async';
import 'package:busymark/src/editor/wysiwyg/writerside_properties.dart';
import 'package:busymark/src/editor/wysiwyg/writerside_property_session.dart';
import 'dart:convert';
import 'dart:io';
import 'package:yaml/yaml.dart';

import 'package:busymark/src/app/localization.dart';
import 'package:busymark/l10n/generated/app_localizations_ar.dart';
import 'package:busymark/l10n/generated/app_localizations_de.dart';
import 'package:busymark/l10n/generated/app_localizations_en.dart';
import 'package:busymark/l10n/generated/app_localizations_fa.dart';
import 'package:busymark/l10n/generated/app_localizations_fr.dart';
import 'package:busymark/src/app/app_metadata.dart';
import 'package:busymark/src/bootstrap/app_router.dart';
import 'package:busymark/src/app/app_settings.dart';
import 'package:busymark/src/bootstrap/busymark_app.dart';
import 'package:busymark/src/app/command_registry.dart';
import 'package:busymark/src/app/busymark_dialog_identity.dart';
import 'package:busymark/src/app/busymark_dialogs.dart';
import 'package:busymark/src/app/busymark_design.dart';
import 'package:busymark/src/app/busymark_glyphs.dart';
import 'package:busymark/src/app/busymark_shortcuts.dart';
import 'package:busymark/src/app/linux/linux_header_style.dart';
import 'package:busymark/src/app/startup_path.dart';
import 'package:busymark/src/app/system_accent.dart';
import 'package:busymark/src/app/window_control_service.dart';
import 'package:busymark/src/app/git_dismissal.dart';
import 'package:busymark/src/core/busymark_exception.dart';
import 'package:busymark/src/core/diagnostic.dart';
import 'package:busymark/src/core/local_image_resolver.dart';
import 'package:busymark/src/core/source_span.dart';
import 'package:busymark/src/clipboard/clipboard_history_controller.dart';
import 'package:busymark/src/clipboard/clipboard_history_panel.dart';
import 'package:busymark/src/clipboard/clipboard_insertion.dart';
import 'package:busymark/src/clipboard/clipboard_models.dart';
import 'package:busymark/src/editor/document_callout.dart';
import 'package:busymark/src/editor/document_code_block.dart';
import 'package:busymark/src/editor/document_layout.dart';
import 'package:busymark/src/editor/document_list_marker.dart';
import 'package:busymark/src/editor/document_text_geometry.dart';
import 'package:busymark/src/editor/document_thematic_break.dart';
import 'package:busymark/src/editor/markdown_image_view.dart';
import 'package:busymark/src/editor/markdown_image_permission_scope.dart';
import 'package:busymark/src/editor/source/source_editor.dart';
import 'package:busymark/src/editor/source/source_gutter.dart';
import 'package:busymark/src/editor/source_highlighter.dart'
    show BusyMarkSourceEditingController;
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_html.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_editor.dart';
import 'package:busymark/src/document/wysiwyg_session_state.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_inline_controller.dart';
import 'package:busymark/src/markup/busymark_document.dart';
import 'package:busymark/src/feedback/presentation/feedback_dialog.dart';
import 'package:busymark/src/export/export_options_editor.dart';
import 'package:busymark/src/git/application/git_workspace_status.dart';
import 'package:busymark/src/git/application/shared_git_integration.dart';
import 'package:busystack_git_flutter/busystack_git_flutter.dart' as shared;
import 'package:busymark/src/local_history/local_history_controller.dart';
import 'package:busymark/src/local_history/local_history_state.dart';
import 'package:busymark/src/shell/history/local_history_panel.dart';
import 'package:busymark/src/local_history/local_history_store.dart';
import 'package:busymark/src/local_history/local_history_models.dart';
import 'package:busymark/src/shell/history/local_history_comparison_view.dart';
import 'package:busymark/src/preview/preview_model.dart';
import 'package:busymark/src/markup/markdown_model.dart';
import 'package:busymark/src/markdown/markdown_parser.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_clipboard_fragment.dart';
import 'package:busymark/src/editor/wysiwyg/wysiwyg_document_controller.dart'
    show BusyWysiwygStyledBlock;
import 'package:busymark/src/platform/linux_gtk_accent_service.dart';
import 'package:busymark/src/app/linux/gtk_header_icon_service.dart';
import 'package:busymark/src/clipboard/rich_clipboard_service.dart';
import 'package:busymark/src/spellcheck/spelling_dictionary_downloader.dart';
import 'package:busymark/src/spellcheck/spelling_session_controller.dart';
import 'package:busymark/src/speech/speech_pcm.dart';
import 'package:busymark/src/speech/speech_preferences.dart';
import 'package:busymark/src/speech/speech_provider.dart';
import 'package:xml/xml.dart' as xml;
import 'package:busymark/src/writerside/writerside_model.dart';
import 'package:busymark/src/writerside/writerside_project.dart';
import 'package:busymark/src/writerside/writerside_toc_editor.dart';
import 'package:busymark/src/writerside/writerside_topic_creator.dart';
import 'package:busymark/src/writerside/writerside_topic_file_editor.dart';
import 'package:busymark/src/writerside/writerside_topic_removal_service.dart';
import 'package:busymark/src/document/document_buffer.dart';
import 'package:busymark/src/workspace/outline_navigation.dart';
import 'package:busymark/src/workspace/recovery_persistence.dart';
import 'package:busymark/src/workspace/session_persistence.dart';
import 'package:busymark/src/workspace/workspace_controller.dart';
import 'package:busymark/src/workspace/workspace_file_monitor.dart';
import 'package:busymark/src/document/workspace_message.dart';
import 'package:busymark/src/document/workspace_model.dart';
import 'package:busymark/src/workspace/workspace_service.dart';
import 'package:busymark/src/document/text_format_metadata.dart';

import '../support/clipboard_fixtures.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:window_manager/window_manager.dart';

import '../support/spelling_test_bundle.dart';
import '../support/widget_async.dart';
import '../support/shared_git_read_fixture.dart';

part 'app_smoke/bookmarks.dart';
part 'app_smoke/media_playback.dart';
part 'app_smoke/keyboard_shortcuts.dart';
part 'app_smoke/startup_and_commands.dart';
part 'app_smoke/settings.dart';
part 'app_smoke/spelling.dart';
part 'app_smoke/locales_and_dialogs.dart';
part 'app_smoke/new_documents.dart';
part 'app_smoke/writerside_topics.dart';
part 'app_smoke/git_workspace.dart';
part 'app_smoke/document_tabs.dart';
part 'app_smoke/file_history.dart';
part 'app_smoke/sidebar_commands.dart';
part 'app_smoke/writerside_sidebar.dart';
part 'app_smoke/files_and_clipboard.dart';
part 'app_smoke/topic_creation.dart';
part 'app_smoke/editing_history.dart';
part 'app_smoke/formatting.dart';
part 'app_smoke/editor_and_preview.dart';
part 'app_smoke/editor_input.dart';
part 'app_smoke/window_close.dart';
part 'app_smoke/outline.dart';
part 'app_smoke/preview_links.dart';
part 'app_smoke/images_and_document_switching.dart';
part 'app_smoke/search_and_history.dart';
part 'app_smoke/unified_search.dart';
part 'app_smoke/preview_rendering.dart';
part 'app_smoke/save.dart';
part 'app_smoke/fixtures.dart';

// Flutter's byTooltip only checks the SDK Tooltip when semantics are excluded.
Finder _findExcludedTooltip(String message) => find.byWidgetPredicate(
  (widget) =>
      widget is Tooltip &&
      widget.excludeFromSemantics == true &&
      widget.message == message,
  description: 'Tooltip with excluded semantics and message "$message"',
);

void main() {
  final l10n = AppLocalizationsEn();

  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.defaultRouteNameTestValue = '/';
    for (final channelName in ['yaru_window', 'yaru_window/events']) {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannel(channelName),
        (call) async => call.method == 'state' ? <String, Object?>{} : null,
      );
    }
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel(nativeWritersideDialogChannelName),
      (_) async => throw MissingPluginException(),
    );
  });

  _registerBookmarks(l10n);
  _registerMediaPlayback(l10n);
  _registerKeyboardShortcuts(l10n);
  _registerStartupAndCommands(l10n);
  _registerSettings(l10n);
  _registerSpelling(l10n);
  _registerLocalesAndDialogs(l10n);
  _registerNewDocuments(l10n);
  _registerWritersideTopics(l10n);
  _registerGitWorkspace(l10n);
  _registerDocumentTabs(l10n);
  _registerFileHistory(l10n);
  _registerSidebarCommands(l10n);
  _registerWritersideSidebar(l10n);
  _registerFilesAndClipboard(l10n);
  _registerTopicCreation(l10n);
  _registerEditingHistory(l10n);
  _registerFormatting(l10n);
  _registerEditorAndPreview(l10n);
  _registerEditorInput(l10n);
  _registerWindowClose(l10n);
  _registerOutline(l10n);
  _registerPreviewLinks(l10n);
  _registerImagesAndDocumentSwitching(l10n);
  _registerSearchAndHistory(l10n);
  _registerUnifiedSearch(l10n);
  _registerPreviewRendering();
  _registerSave(l10n);
}
