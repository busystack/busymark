import '../speech/speech_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../preferences/export_options.dart';
import '../core/debug_log.dart';
import '../core/state_file_lock.dart';
import '../preferences/spelling_language.dart';
import 'app_locale.dart';
import 'shortcut_binding.dart';

enum ClipboardInsertionPosition { beginning, end }

enum BusyMarkThemeModePreference { system, light, dark }

enum DocumentViewModePreference {
  editor,
  source,
  preview,
  split;

  DocumentViewModePreference get forNewDocument =>
      this == preview ? editor : this;
}

enum SidebarView {
  notes,
  files,
  toc,
  outline,
  git,
  gitLog,
  localHistory,
  clipboard,
  references,
  recent,
  bookmarks,
}

enum SidebarContext {
  home,
  standalone,
  markdownFolder,
  writerside,
  nextcloudNotes;

  // The first entry is the default. Git discovery starts on selection.
  List<SidebarView> get views => switch (this) {
    home => const [
      SidebarView.recent,
      SidebarView.clipboard,
      SidebarView.bookmarks,
    ],
    standalone => const [SidebarView.outline, ..._common],
    markdownFolder => const [SidebarView.files, ..._project],
    writerside => const [SidebarView.files, SidebarView.toc, ..._project],
    nextcloudNotes => const [
      SidebarView.notes,
      SidebarView.outline,
      ..._common,
    ],
  };

  static const _project = [
    SidebarView.outline,
    SidebarView.git,
    SidebarView.gitLog,
    ..._common,
  ];
  static const _common = [
    SidebarView.localHistory,
    SidebarView.clipboard,
    SidebarView.references,
    SidebarView.recent,
    SidebarView.bookmarks,
  ];

  bool available(SidebarView view, {required bool hasDocument}) =>
      views.contains(view) && (view != SidebarView.outline || hasDocument);

  SidebarView resolve(SidebarView? preferred, {required bool hasDocument}) {
    if (preferred != null && available(preferred, hasDocument: hasDocument)) {
      return preferred;
    }
    return available(views.first, hasDocument: hasDocument)
        ? views.first
        : SidebarView.recent;
  }
}

enum AiProviderPreference { disabled, ollamaLocal, openAi, gemini }

enum AiModelRoutingPreference { automatic, fixed }

enum EditorToolbarPlacement { topLeft, topRight, bottomLeft, bottomRight }

enum EditorToolbarDirection { horizontal, vertical }

enum WritersideInstanceIconColor {
  automatic,
  blue,
  green,
  orange,
  purple,
  red,
  teal,
  yellow,
}

const Object _unset = Object();

extension BusyMarkThemeModePreferenceX on BusyMarkThemeModePreference {
  ThemeMode get themeMode {
    return switch (this) {
      BusyMarkThemeModePreference.system => ThemeMode.system,
      BusyMarkThemeModePreference.light => ThemeMode.light,
      BusyMarkThemeModePreference.dark => ThemeMode.dark,
    };
  }
}

class RecentResource {
  const RecentResource({
    required this.path,
    required this.kind,
    required this.lastOpenedAt,
    this.accountId,
    this.accountLabel,
    this.localId,
    this.ownerRoot,
    this.title,
    this.document = false,
  });

  factory RecentResource.fromJson(Map<String, Object?> json) {
    return RecentResource(
      path: json['path']?.toString() ?? '',
      accountId: json['accountId'] as String?,
      accountLabel: json['accountLabel'] as String?,
      localId: json['localId'] as String?,
      ownerRoot: json['ownerRoot'] as String?,
      title: json['title'] as String?,
      document: json['document'] as bool? ?? json['kind'] == 'singleMarkdown',
      kind: json['kind']?.toString() ?? 'unknown',
      lastOpenedAt:
          DateTime.tryParse(json['lastOpenedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  final String path;
  final String kind;
  final DateTime lastOpenedAt;
  final String? accountId, accountLabel, localId, ownerRoot, title;
  final bool document;
  bool get isDocument => document || kind == 'singleMarkdown';
  String get identity => accountId == null
      ? p.normalize(p.absolute(path))
      : '$accountId:${localId ?? 'workspace'}';

  Map<String, Object?> toJson() => {
    'path': path,
    'kind': kind,
    if (accountId != null) 'accountId': accountId,
    if (accountLabel != null) 'accountLabel': accountLabel,
    if (localId != null) 'localId': localId,
    if (ownerRoot != null) 'ownerRoot': ownerRoot,
    if (title != null) 'title': title,
    'document': isDocument,
    'lastOpenedAt': lastOpenedAt.toIso8601String(),
  };
}

// Keep the existing JSON representation and key; resource type never affects
// retention. Stable identities are deduplicated after timestamp ordering.
List<RecentResource> _normalizeRecent(Iterable<RecentResource> resources) {
  final ordered = resources.toList()
    ..sort((a, b) => b.lastOpenedAt.compareTo(a.lastOpenedAt));
  final seen = <String>{};
  return ordered.where((r) => seen.add(r.identity)).take(12).toList();
}

class AppSettings {
  const AppSettings({
    required this.themeModePreference,
    required this.localeTag,
    required this.sidebarVisible,
    this.elementPropertiesVisible = false,
    this.elementPropertiesWidth = 320,
    this.sidebarViews = const {},
    required this.documentViewMode,
    required this.editorFontSize,
    required this.wordWrap,
    required this.editorToolbarPlacement,
    required this.editorToolbarDirection,
    required this.autoSave,
    required this.validateOnEdit,
    required this.automaticSpelling,
    required this.defaultSpellingLanguage,
    required this.clipboardHistoryEnabled,
    this.clipboardInsertionPosition = ClipboardInsertionPosition.end,
    required this.localHistoryRecordingEnabled,
    required this.localHistoryCheckpointSeconds,
    required this.localHistoryRetentionDays,
    required this.localHistoryMaximumStorageMiB,
    required this.localHistoryExcludedPaths,
    this.speech = const SpeechPreferences(),
    required this.aiProviderPreference,
    required this.aiOllamaEndpoint,
    required this.aiOllamaModel,
    required this.aiOpenAiModel,
    required this.aiGeminiModel,
    required this.aiModelRoutingPreference,
    required this.aiCloudProviderConsentIds,
    required this.allowRemoteImages,
    required this.remoteImageAllowedWorkspacePaths,
    this.remoteImageAllowedWorkspaceIds = const [],
    required this.trustedGitWorkspacePaths,
    this.pdfExportOptions = const PdfExportOptions(),
    this.htmlExportOptions = const HtmlExportOptions(),
    required this.selectedWritersideInstanceIds,
    required this.writersideInstanceIconColors,
    required this.reopenPreviousWorkspaceOnStartup,
    required this.confirmCloseWithUnsavedChanges,
    required this.recentWorkspaces,
    this.lastOpenedPath,
    this.shortcutOverrides = const {},
  });

  factory AppSettings.defaults() {
    return const AppSettings(
      themeModePreference: BusyMarkThemeModePreference.system,
      localeTag: null,
      sidebarVisible: true,
      documentViewMode: DocumentViewModePreference.editor,
      editorFontSize: 14,
      wordWrap: true,
      editorToolbarPlacement: EditorToolbarPlacement.topLeft,
      editorToolbarDirection: EditorToolbarDirection.horizontal,
      autoSave: true,
      validateOnEdit: true,
      automaticSpelling: true,
      defaultSpellingLanguage: null,
      clipboardHistoryEnabled: true,
      localHistoryRecordingEnabled: true,
      localHistoryCheckpointSeconds: 60,
      localHistoryRetentionDays: 30,
      localHistoryMaximumStorageMiB: 512,
      localHistoryExcludedPaths: [],
      aiProviderPreference: AiProviderPreference.disabled,
      aiOllamaEndpoint: 'http://127.0.0.1:11434',
      aiOllamaModel: '',
      aiOpenAiModel: 'gpt-5.6-terra',
      aiGeminiModel: 'gemini-3.6-flash',
      aiModelRoutingPreference: AiModelRoutingPreference.automatic,
      aiCloudProviderConsentIds: [],
      allowRemoteImages: false,
      remoteImageAllowedWorkspacePaths: [],
      trustedGitWorkspacePaths: [],
      selectedWritersideInstanceIds: {},
      writersideInstanceIconColors: {},
      reopenPreviousWorkspaceOnStartup: false,
      confirmCloseWithUnsavedChanges: true,
      recentWorkspaces: [],
    );
  }

  factory AppSettings.fromJson(Map<String, Object?> json) {
    final defaults = AppSettings.defaults();
    final recent = json['recentWorkspaces'];
    final storedPreviewVisible = json['previewVisible'];
    final sidebarViews = json['sidebarViews'];
    final documentViewMode = _enumFromName(
      DocumentViewModePreference.values,
      json['documentViewMode'],
      storedPreviewVisible == false
          ? DocumentViewModePreference.source
          : defaults.documentViewMode,
    );
    return AppSettings(
      themeModePreference: _enumFromName(
        BusyMarkThemeModePreference.values,
        json['themeModePreference'],
        defaults.themeModePreference,
      ),
      localeTag: normalizeBusyMarkLocaleTag(json['localeTag']?.toString()),
      elementPropertiesVisible:
          json['elementPropertiesVisible'] as bool? ??
          defaults.elementPropertiesVisible,
      elementPropertiesWidth:
          (json['elementPropertiesWidth'] as num?)?.toDouble().clamp(
            260,
            600,
          ) ??
          defaults.elementPropertiesWidth,
      sidebarVisible:
          json['sidebarVisible'] as bool? ?? defaults.sidebarVisible,
      sidebarViews: Map.unmodifiable({
        if (sidebarViews is Map)
          for (final context in SidebarContext.values)
            if (context.views
                    .where((view) => view.name == sidebarViews[context.name])
                    .firstOrNull
                case final view?)
              context: view,
      }),
      documentViewMode: documentViewMode,
      editorFontSize:
          (json['editorFontSize'] as num?)?.toDouble() ??
          defaults.editorFontSize,
      wordWrap: json['wordWrap'] as bool? ?? defaults.wordWrap,
      editorToolbarPlacement: _enumFromName(
        EditorToolbarPlacement.values,
        json['editorToolbarPlacement'],
        defaults.editorToolbarPlacement,
      ),
      editorToolbarDirection: _enumFromName(
        EditorToolbarDirection.values,
        json['editorToolbarDirection'],
        defaults.editorToolbarDirection,
      ),
      autoSave: json['autoSave'] as bool? ?? defaults.autoSave,
      validateOnEdit:
          json['validateOnEdit'] as bool? ?? defaults.validateOnEdit,
      automaticSpelling:
          json['automaticSpelling'] as bool? ?? defaults.automaticSpelling,
      defaultSpellingLanguage: normalizeSpellingLanguageId(
        json['defaultSpellingLanguage'],
      ),
      clipboardInsertionPosition:
          json['clipboardInsertionPosition'] == 'beginning'
          ? ClipboardInsertionPosition.beginning
          : ClipboardInsertionPosition.end,
      clipboardHistoryEnabled:
          json['clipboardHistoryEnabled'] as bool? ??
          defaults.clipboardHistoryEnabled,
      localHistoryRecordingEnabled:
          json['localHistoryRecordingEnabled'] as bool? ??
          defaults.localHistoryRecordingEnabled,
      localHistoryCheckpointSeconds: _boundedInt(
        json['localHistoryCheckpointSeconds'],
        defaults.localHistoryCheckpointSeconds,
        10,
        3600,
      ),
      localHistoryRetentionDays: _boundedInt(
        json['localHistoryRetentionDays'],
        defaults.localHistoryRetentionDays,
        1,
        3650,
      ),
      localHistoryMaximumStorageMiB: _boundedInt(
        json['localHistoryMaximumStorageMiB'],
        defaults.localHistoryMaximumStorageMiB,
        16,
        4096,
      ),
      localHistoryExcludedPaths: _historyExclusionPathListFromJson(
        json['localHistoryExcludedPaths'],
      ),
      speech: SpeechPreferences.fromJson(json['speech']),
      aiProviderPreference: _enumFromName(
        AiProviderPreference.values,
        json['aiProviderPreference'],
        defaults.aiProviderPreference,
      ),
      aiOllamaEndpoint:
          json['aiOllamaEndpoint']?.toString() ?? defaults.aiOllamaEndpoint,
      aiOllamaModel:
          json['aiOllamaModel']?.toString() ?? defaults.aiOllamaModel,
      aiOpenAiModel:
          json['aiOpenAiModel']?.toString() ?? defaults.aiOpenAiModel,
      aiGeminiModel:
          json['aiGeminiModel']?.toString() ?? defaults.aiGeminiModel,
      aiModelRoutingPreference: _enumFromName(
        AiModelRoutingPreference.values,
        json['aiModelRoutingPreference'],
        defaults.aiModelRoutingPreference,
      ),
      aiCloudProviderConsentIds: _stringListFromJson(
        json['aiCloudProviderConsentIds'],
      ),
      allowRemoteImages:
          json['allowRemoteImages'] as bool? ?? defaults.allowRemoteImages,
      remoteImageAllowedWorkspaceIds: _stringListFromJson(
        json['remoteImageAllowedWorkspaceIds'],
      ),
      remoteImageAllowedWorkspacePaths: _workspacePathListFromJson(
        json['remoteImageAllowedWorkspacePaths'],
      ),
      trustedGitWorkspacePaths: _gitWorkspacePathListFromJson(
        json['trustedGitWorkspacePaths'],
      ),
      pdfExportOptions: PdfExportOptions.fromJson(json['pdfExportOptions']),
      htmlExportOptions: HtmlExportOptions.fromJson(json['htmlExportOptions']),
      selectedWritersideInstanceIds: _stringMapFromJson(
        json['selectedWritersideInstanceIds'],
      ),
      writersideInstanceIconColors: _stringMapFromJson(
        json['writersideInstanceIconColors'],
      ),
      reopenPreviousWorkspaceOnStartup:
          json['reopenPreviousWorkspaceOnStartup'] as bool? ??
          defaults.reopenPreviousWorkspaceOnStartup,
      confirmCloseWithUnsavedChanges:
          json['confirmCloseWithUnsavedChanges'] as bool? ??
          defaults.confirmCloseWithUnsavedChanges,
      shortcutOverrides: readShortcutOverrides(json['shortcutOverrides']),
      lastOpenedPath: json['lastOpenedPath']?.toString(),
      recentWorkspaces: recent is List
          ? _normalizeRecent(
              recent
                  .whereType<Map>()
                  .map((item) => item.cast<String, Object?>())
                  .map(RecentResource.fromJson)
                  .where(
                    (item) => item.path.isNotEmpty || item.accountId != null,
                  ),
            )
          : defaults.recentWorkspaces,
    );
  }

  final BusyMarkThemeModePreference themeModePreference;
  final String? localeTag;
  final bool sidebarVisible;
  final bool elementPropertiesVisible;
  final double elementPropertiesWidth;
  final Map<SidebarContext, SidebarView> sidebarViews;

  // Compatibility with settings written before the four content views.
  bool get previewVisible =>
      documentViewMode != DocumentViewModePreference.source;
  final DocumentViewModePreference documentViewMode;
  final double editorFontSize;
  final bool wordWrap;
  final EditorToolbarPlacement editorToolbarPlacement;
  final EditorToolbarDirection editorToolbarDirection;
  final bool autoSave;
  final bool validateOnEdit;
  final bool automaticSpelling;
  final String? defaultSpellingLanguage;
  final ClipboardInsertionPosition clipboardInsertionPosition;
  final bool clipboardHistoryEnabled;
  final bool localHistoryRecordingEnabled;
  final int localHistoryCheckpointSeconds;
  final int localHistoryRetentionDays;
  final int localHistoryMaximumStorageMiB;
  final List<String> localHistoryExcludedPaths;
  final SpeechPreferences speech;
  final AiProviderPreference aiProviderPreference;
  final String aiOllamaEndpoint;
  final String aiOllamaModel;
  final String aiOpenAiModel;
  final String aiGeminiModel;
  final AiModelRoutingPreference aiModelRoutingPreference;
  final List<String> aiCloudProviderConsentIds;
  final bool allowRemoteImages;
  final List<String> remoteImageAllowedWorkspacePaths;
  final List<String> remoteImageAllowedWorkspaceIds;
  final List<String> trustedGitWorkspacePaths;
  final PdfExportOptions pdfExportOptions;
  final HtmlExportOptions htmlExportOptions;
  final Map<String, String> selectedWritersideInstanceIds;
  final Map<String, String> writersideInstanceIconColors;
  final bool reopenPreviousWorkspaceOnStartup;
  final bool confirmCloseWithUnsavedChanges;
  final String? lastOpenedPath;
  final Map<String, BusyMarkKeyBinding?> shortcutOverrides;
  final List<RecentResource> recentWorkspaces;

  ThemeMode get themeMode => themeModePreference.themeMode;

  Locale? get locale => busyMarkLocaleFromTag(localeTag);

  Map<String, Object?> toJson() => {
    'shortcutOverrides': {
      for (final e in shortcutOverrides.entries) e.key: e.value?.toJson(),
    },
    'themeModePreference': themeModePreference.name,
    'localeTag': localeTag,
    'sidebarVisible': sidebarVisible,
    'elementPropertiesVisible': elementPropertiesVisible,
    'elementPropertiesWidth': elementPropertiesWidth,
    'sidebarViews': {
      for (final entry in sidebarViews.entries)
        entry.key.name: entry.value.name,
    },
    'previewVisible': previewVisible,
    'documentViewMode': documentViewMode.name,
    'editorFontSize': editorFontSize,
    'wordWrap': wordWrap,
    'editorToolbarPlacement': editorToolbarPlacement.name,
    'editorToolbarDirection': editorToolbarDirection.name,
    'autoSave': autoSave,
    'validateOnEdit': validateOnEdit,
    'automaticSpelling': automaticSpelling,
    'defaultSpellingLanguage': defaultSpellingLanguage,
    'clipboardInsertionPosition': clipboardInsertionPosition.name,
    'clipboardHistoryEnabled': clipboardHistoryEnabled,
    'localHistoryRecordingEnabled': localHistoryRecordingEnabled,
    'localHistoryCheckpointSeconds': localHistoryCheckpointSeconds,
    'localHistoryRetentionDays': localHistoryRetentionDays,
    'localHistoryMaximumStorageMiB': localHistoryMaximumStorageMiB,
    'localHistoryExcludedPaths': localHistoryExcludedPaths,
    'speech': speech.toJson(),
    'aiProviderPreference': aiProviderPreference.name,
    'aiOllamaEndpoint': aiOllamaEndpoint,
    'aiOllamaModel': aiOllamaModel,
    'aiOpenAiModel': aiOpenAiModel,
    'aiGeminiModel': aiGeminiModel,
    'aiModelRoutingPreference': aiModelRoutingPreference.name,
    'aiCloudProviderConsentIds': aiCloudProviderConsentIds,
    'allowRemoteImages': allowRemoteImages,
    'remoteImageAllowedWorkspacePaths': remoteImageAllowedWorkspacePaths,
    'remoteImageAllowedWorkspaceIds': remoteImageAllowedWorkspaceIds,
    'trustedGitWorkspacePaths': trustedGitWorkspacePaths,
    'pdfExportOptions': pdfExportOptions.toJson(),
    'htmlExportOptions': htmlExportOptions.toJson(),
    'selectedWritersideInstanceIds': selectedWritersideInstanceIds,
    'writersideInstanceIconColors': writersideInstanceIconColors,
    'reopenPreviousWorkspaceOnStartup': reopenPreviousWorkspaceOnStartup,
    'confirmCloseWithUnsavedChanges': confirmCloseWithUnsavedChanges,
    'lastOpenedPath': lastOpenedPath,
    'recentWorkspaces': recentWorkspaces.map((item) => item.toJson()).toList(),
  };

  bool allowsRemoteImagesForWorkspace(String? workspacePath) {
    if (allowRemoteImages) {
      return true;
    }
    final key = _normalizedWorkspacePath(workspacePath);
    return key != null && remoteImageAllowedWorkspacePaths.contains(key);
  }

  bool trustsGitWorkspace(String? workspacePath) {
    return trustedGitWorkspacePath(workspacePath) != null;
  }

  String? selectedWritersideInstanceId(String workspacePath) {
    return selectedWritersideInstanceIds[_normalizedWorkspacePath(
      workspacePath,
    )];
  }

  WritersideInstanceIconColor writersideInstanceIconColor(
    String workspacePath,
    String instanceId,
  ) {
    final workspace = _normalizedWorkspacePath(workspacePath);
    if (workspace == null) {
      return WritersideInstanceIconColor.automatic;
    }
    return _enumFromName(
      WritersideInstanceIconColor.values,
      writersideInstanceIconColors['$workspace::$instanceId'],
      WritersideInstanceIconColor.automatic,
    );
  }

  /// Returns the canonical, trusted path that is safe to pass to Git.
  ///
  /// Callers should use this returned value for command execution instead of
  /// resolving [workspacePath] again after the trust check.
  String? trustedGitWorkspacePath(String? workspacePath) {
    final key = _normalizedGitWorkspacePath(workspacePath);
    return key != null && trustedGitWorkspacePaths.contains(key) ? key : null;
  }

  AppSettings copyWith({
    Map<String, BusyMarkKeyBinding?>? shortcutOverrides,
    BusyMarkThemeModePreference? themeModePreference,
    Object? localeTag = _unset,
    bool? sidebarVisible,
    bool? elementPropertiesVisible,
    double? elementPropertiesWidth,
    Map<SidebarContext, SidebarView>? sidebarViews,
    DocumentViewModePreference? documentViewMode,
    double? editorFontSize,
    bool? wordWrap,
    EditorToolbarPlacement? editorToolbarPlacement,
    EditorToolbarDirection? editorToolbarDirection,
    bool? autoSave,
    bool? validateOnEdit,
    bool? automaticSpelling,
    Object? defaultSpellingLanguage = _unset,
    ClipboardInsertionPosition? clipboardInsertionPosition,
    bool? clipboardHistoryEnabled,
    bool? localHistoryRecordingEnabled,
    int? localHistoryCheckpointSeconds,
    int? localHistoryRetentionDays,
    int? localHistoryMaximumStorageMiB,
    List<String>? localHistoryExcludedPaths,
    SpeechPreferences? speech,
    AiProviderPreference? aiProviderPreference,
    String? aiOllamaEndpoint,
    String? aiOllamaModel,
    String? aiOpenAiModel,
    String? aiGeminiModel,
    AiModelRoutingPreference? aiModelRoutingPreference,
    List<String>? aiCloudProviderConsentIds,
    bool? allowRemoteImages,
    List<String>? remoteImageAllowedWorkspacePaths,
    List<String>? remoteImageAllowedWorkspaceIds,
    List<String>? trustedGitWorkspacePaths,
    PdfExportOptions? pdfExportOptions,
    HtmlExportOptions? htmlExportOptions,
    Map<String, String>? selectedWritersideInstanceIds,
    Map<String, String>? writersideInstanceIconColors,
    bool? reopenPreviousWorkspaceOnStartup,
    bool? confirmCloseWithUnsavedChanges,
    String? lastOpenedPath,
    List<RecentResource>? recentWorkspaces,
  }) {
    return AppSettings(
      shortcutOverrides: shortcutOverrides ?? this.shortcutOverrides,
      themeModePreference: themeModePreference ?? this.themeModePreference,
      localeTag: identical(localeTag, _unset)
          ? this.localeTag
          : normalizeBusyMarkLocaleTag(localeTag as String?),
      sidebarVisible: sidebarVisible ?? this.sidebarVisible,
      elementPropertiesVisible:
          elementPropertiesVisible ?? this.elementPropertiesVisible,
      elementPropertiesWidth:
          elementPropertiesWidth ?? this.elementPropertiesWidth,
      sidebarViews: sidebarViews ?? this.sidebarViews,
      documentViewMode: documentViewMode ?? this.documentViewMode,
      editorFontSize: editorFontSize ?? this.editorFontSize,
      wordWrap: wordWrap ?? this.wordWrap,
      editorToolbarPlacement:
          editorToolbarPlacement ?? this.editorToolbarPlacement,
      editorToolbarDirection:
          editorToolbarDirection ?? this.editorToolbarDirection,
      autoSave: autoSave ?? this.autoSave,
      validateOnEdit: validateOnEdit ?? this.validateOnEdit,
      automaticSpelling: automaticSpelling ?? this.automaticSpelling,
      defaultSpellingLanguage: identical(defaultSpellingLanguage, _unset)
          ? this.defaultSpellingLanguage
          : normalizeSpellingLanguageId(defaultSpellingLanguage),
      clipboardHistoryEnabled:
          clipboardHistoryEnabled ?? this.clipboardHistoryEnabled,
      clipboardInsertionPosition:
          clipboardInsertionPosition ?? this.clipboardInsertionPosition,
      localHistoryRecordingEnabled:
          localHistoryRecordingEnabled ?? this.localHistoryRecordingEnabled,
      localHistoryCheckpointSeconds:
          localHistoryCheckpointSeconds ?? this.localHistoryCheckpointSeconds,
      localHistoryRetentionDays:
          localHistoryRetentionDays ?? this.localHistoryRetentionDays,
      localHistoryMaximumStorageMiB:
          localHistoryMaximumStorageMiB ?? this.localHistoryMaximumStorageMiB,
      localHistoryExcludedPaths:
          localHistoryExcludedPaths ?? this.localHistoryExcludedPaths,
      speech: speech ?? this.speech,
      aiProviderPreference: aiProviderPreference ?? this.aiProviderPreference,
      aiOllamaEndpoint: aiOllamaEndpoint ?? this.aiOllamaEndpoint,
      aiOllamaModel: aiOllamaModel ?? this.aiOllamaModel,
      aiOpenAiModel: aiOpenAiModel ?? this.aiOpenAiModel,
      aiGeminiModel: aiGeminiModel ?? this.aiGeminiModel,
      aiModelRoutingPreference:
          aiModelRoutingPreference ?? this.aiModelRoutingPreference,
      aiCloudProviderConsentIds:
          aiCloudProviderConsentIds ?? this.aiCloudProviderConsentIds,
      allowRemoteImages: allowRemoteImages ?? this.allowRemoteImages,
      remoteImageAllowedWorkspaceIds:
          remoteImageAllowedWorkspaceIds ?? this.remoteImageAllowedWorkspaceIds,
      remoteImageAllowedWorkspacePaths:
          remoteImageAllowedWorkspacePaths ??
          this.remoteImageAllowedWorkspacePaths,
      trustedGitWorkspacePaths:
          trustedGitWorkspacePaths ?? this.trustedGitWorkspacePaths,
      pdfExportOptions: pdfExportOptions ?? this.pdfExportOptions,
      htmlExportOptions: htmlExportOptions ?? this.htmlExportOptions,
      selectedWritersideInstanceIds:
          selectedWritersideInstanceIds ?? this.selectedWritersideInstanceIds,
      writersideInstanceIconColors:
          writersideInstanceIconColors ?? this.writersideInstanceIconColors,
      reopenPreviousWorkspaceOnStartup:
          reopenPreviousWorkspaceOnStartup ??
          this.reopenPreviousWorkspaceOnStartup,
      confirmCloseWithUnsavedChanges:
          confirmCloseWithUnsavedChanges ?? this.confirmCloseWithUnsavedChanges,
      lastOpenedPath: lastOpenedPath ?? this.lastOpenedPath,
      recentWorkspaces: recentWorkspaces == null
          ? this.recentWorkspaces
          : _normalizeRecent(recentWorkspaces),
    );
  }
}

typedef ShortcutOverrides = Map<String, BusyMarkKeyBinding?>;

enum SettingsSaveResult { saved, failed, shortcutsChanged }

class _ShortcutAssignmentsChanged implements Exception {
  const _ShortcutAssignmentsChanged();
}

typedef _SettingsMutation = AppSettings Function(AppSettings);

abstract class LocalSettingsStore {
  Future<Map<String, Object?>> load();
  Future<void> save(Map<String, Object?> json);
}

/// One-use handoff of local preferences read before the first application frame.
/// Bound to the store that acknowledged them; later controller initialization
/// reads the store again instead of reusing a startup snapshot.
class StartupAppSettings {
  StartupAppSettings._(this._store, this._snapshot);

  final LocalSettingsStore _store;
  ({AppSettings settings, String? acknowledgedJson})? _snapshot;

  static Future<StartupAppSettings> load(LocalSettingsStore store) async {
    AppSettings settings;
    String? acknowledgedJson;
    try {
      settings = AppSettings.fromJson(await store.load());
      acknowledgedJson = _canonicalSettingsJson(settings.toJson());
    } on Object {
      // Match the controller's existing failed-load policy. Defaults are usable
      // but are not an acknowledged disk snapshot for write reconciliation.
      settings = AppSettings.defaults();
    }
    return StartupAppSettings._(store, (
      settings: settings,
      acknowledgedJson: acknowledgedJson,
    ));
  }

  ({AppSettings settings, String? acknowledgedJson})? _take(
    LocalSettingsStore store,
  ) {
    final snapshot = _snapshot;
    _snapshot = null;
    return identical(store, _store) ? snapshot : null;
  }
}

class JsonFileLocalSettingsStore implements LocalSettingsStore {
  const JsonFileLocalSettingsStore({
    String? settingsFilePathOverride,
    Future<void> Function(File stagedFile, File targetFile)? beforePublish,
  }) : _settingsFilePathOverride = settingsFilePathOverride,
       _beforePublish = beforePublish;

  final String? _settingsFilePathOverride;
  final Future<void> Function(File stagedFile, File targetFile)? _beforePublish;

  @override
  Future<Map<String, Object?>> load() async => _read(await _settingsFile());

  Future<Map<String, Object?>> _read(File file) async {
    busyMarkViewSelectorTrace('settings-file', {'path': file.path});
    final type = await FileSystemEntity.type(file.path);
    if (type != FileSystemEntityType.file &&
        type != FileSystemEntityType.notFound) {
      throw FileSystemException(
        'Settings path is not a regular file',
        file.path,
      );
    }
    // Other read failures must leave the controller's acknowledged snapshot
    // unset. A notFound type can also mean that the path is inaccessible.
    final String content;
    try {
      content = await file.readAsString();
    } on FileSystemException catch (error) {
      final code = error.osError?.errorCode;
      if (code == 2 || Platform.isWindows && code == 3) {
        return <String, Object?>{};
      }
      rethrow;
    }
    if (content.trim().isEmpty) {
      return <String, Object?>{};
    }
    final settings = (jsonDecode(content) as Map).cast<String, Object?>();
    if (debugBusyMarkLogging) {
      final overrides = settings['shortcutOverrides'];
      busyMarkViewSelectorTrace('settings-overrides', {
        for (final id in ['view.sidebarSelector', 'view.contentSelector'])
          id: overrides is Map && overrides.containsKey(id)
              ? overrides[id] == null
                    ? 'unassigned'
                    : 'custom'
              : 'absent',
      });
    }
    return settings;
  }

  @override
  Future<void> save(Map<String, Object?> json) async {
    final file = await _settingsFile();
    await withStateFileLock(file, () => _publish(file, json));
  }

  Future<void> update(AppSettings Function(AppSettings) change) async {
    final file = await _settingsFile();
    await withStateFileLock(file, () async {
      final latest = await _read(file);
      final current = AppSettings.fromJson(latest);
      final before = current.toJson();
      final updated = change(current);
      if (identical(current, updated)) return;
      final after = updated.toJson();
      // Leave unrelated values intact even if this version would normalize
      // them on load (for example, an unknown enum value).
      await _publish(file, {
        ...latest,
        for (final entry in after.entries)
          if (!latest.containsKey(entry.key) ||
              jsonEncode(before[entry.key]) != jsonEncode(entry.value))
            entry.key: entry.value,
      });
    });
  }

  Future<void> _publish(File file, Map<String, Object?> json) async {
    final content = const JsonEncoder.withIndent('  ').convert(json);
    // Keep staging on the target filesystem so publication is one atomic
    // directory-entry replacement after the complete JSON has been flushed.
    final stagingDirectory = await file.parent.createTemp(
      '.busymark-settings-',
    );
    final stagedFile = File(p.join(stagingDirectory.path, 'settings.json'));
    try {
      await stagedFile.writeAsString(content, flush: true);
      await _beforePublish?.call(stagedFile, file);
      await stagedFile.rename(file.path);
    } finally {
      try {
        if (await stagedFile.exists()) {
          await stagedFile.delete();
        }
      } on Object {
        // Cleanup must not hide the original save result or error.
      }
      try {
        if (await stagingDirectory.exists()) {
          await stagingDirectory.delete(recursive: true);
        }
      } on Object {
        // Cleanup must not turn a successful atomic replacement into a failure.
      }
    }
  }

  Future<File> _settingsFile() async {
    final override = _settingsFilePathOverride;
    if (override != null) {
      return File(override);
    }
    final directory = await getApplicationSupportDirectory();
    return File(p.join(directory.path, 'settings.json'));
  }
}

class AppSettingsController extends Notifier<AppSettings> {
  AppSettingsController({StartupAppSettings? startupSettings})
    : _startupSettings = startupSettings;

  final StartupAppSettings? _startupSettings;
  bool Function()? processPendingProperties;
  Future<void> setElementPropertiesVisible(bool value) {
    if (!value && processPendingProperties?.call() == false) {
      return Future.value();
    }
    return _mutate((s) => s.copyWith(elementPropertiesVisible: value));
  }

  Future<void> setElementPropertiesWidth(double value) =>
      _mutate((s) => s.copyWith(elementPropertiesWidth: value.clamp(260, 600)));
  late LocalSettingsStore _store;
  Future<SettingsSaveResult>? _lastSave;
  String? _persistedSettingsJson;
  final _pendingInitialMutations = <_SettingsMutation>[];
  final _unpublishedMutations = <_SettingsMutation>[];
  final _pendingInitialPersistence = <Completer<void>>[];
  var _loaded = false;
  late Future<void> _loadFuture;

  @override
  AppSettings build() {
    _store = ref.read(localSettingsStoreProvider);
    final startup = _startupSettings?._take(_store);
    if (startup != null) {
      _loaded = true;
      _persistedSettingsJson = startup.acknowledgedJson;
      _loadFuture = Future<void>.value();
      return startup.settings.copyWith(elementPropertiesVisible: false);
    }
    _loaded = false;
    _persistedSettingsJson = null;
    _loadFuture = _load();
    unawaited(_loadFuture);
    return AppSettings.defaults();
  }

  Future<void> waitUntilLoaded() => _loadFuture;

  /// Wait for all admitted writes, including changes made during hydration.
  /// Ordinary UI setters remain safe to dispatch without awaiting them.
  Future<SettingsSaveResult> flushPersistence() async {
    await waitUntilLoaded();
    while (true) {
      final pending = _lastSave;
      final result = await pending;
      if (identical(pending, _lastSave)) {
        return result ?? SettingsSaveResult.saved;
      }
    }
  }

  Future<SettingsSaveResult> retryPersistence() async {
    await waitUntilLoaded();
    if (!ref.mounted) return SettingsSaveResult.failed;
    return _save(state, const [], reusePersisted: true);
  }

  /// Whole-map replacement requires the reviewed assignments to still match.
  Future<bool> saveShortcutOverrides(ShortcutOverrides overrides) async {
    final snapshot = Map<String, BusyMarkKeyBinding?>.unmodifiable(overrides);
    if (!_loaded) await waitUntilLoaded();
    if (!ref.mounted) return false;
    final expected = state.shortcutOverrides;
    final result = await editShortcutOverrides(
      (latest) => mapEquals(expected, latest) ? snapshot : null,
      reusePersisted: _store is! JsonFileLocalSettingsStore,
    );
    return result == SettingsSaveResult.saved;
  }

  /// Apply the same edit optimistically and under the settings file lock.
  /// A null result rejects a stale edit without retrying it on a future save.
  Future<SettingsSaveResult> editShortcutOverrides(
    ShortcutOverrides? Function(ShortcutOverrides) edit, {
    bool reusePersisted = false,
  }) async {
    if (!_loaded) await waitUntilLoaded();
    if (!ref.mounted) return SettingsSaveResult.failed;
    final optimistic = edit(state.shortcutOverrides);
    if (optimistic == null) return SettingsSaveResult.shortcutsChanged;

    // If a different preference in this batch fails to publish, the next
    // retry must still report the conflict and must never revive this edit.
    var rejected = false;
    AppSettings change(AppSettings current) {
      final overrides = rejected ? null : edit(current.shortcutOverrides);
      if (overrides == null) {
        rejected = true;
        throw const _ShortcutAssignmentsChanged();
      }
      return current.copyWith(shortcutOverrides: Map.unmodifiable(overrides));
    }

    return _save(
      state.copyWith(shortcutOverrides: Map.unmodifiable(optimistic)),
      [change],
      reusePersisted: reusePersisted,
    );
  }

  Future<void> setPdfExportOptions(PdfExportOptions options) {
    options.validateOrThrow();
    return _mutate((settings) => settings.copyWith(pdfExportOptions: options));
  }

  Future<void> setHtmlExportOptions(HtmlExportOptions options) {
    options.validateOrThrow();
    return _mutate((settings) => settings.copyWith(htmlExportOptions: options));
  }

  Future<void> setThemeModePreference(BusyMarkThemeModePreference preference) {
    return _mutate(
      (settings) => settings.copyWith(themeModePreference: preference),
    );
  }

  Future<void> setLocaleTag(String? localeTag) {
    return _mutate(
      (settings) =>
          settings.copyWith(localeTag: normalizeBusyMarkLocaleTag(localeTag)),
    );
  }

  Future<void> setEditorFontSize(double size) {
    return _mutate(
      (settings) => settings.copyWith(editorFontSize: size.clamp(11, 24)),
    );
  }

  Future<void> setWordWrap(bool enabled) {
    return _mutate((settings) => settings.copyWith(wordWrap: enabled));
  }

  Future<void> setEditorToolbarPlacement(EditorToolbarPlacement placement) {
    return _mutate(
      (settings) => settings.copyWith(editorToolbarPlacement: placement),
    );
  }

  Future<void> setEditorToolbarDirection(EditorToolbarDirection direction) {
    return _mutate(
      (settings) => settings.copyWith(editorToolbarDirection: direction),
    );
  }

  Future<void> setAutoSave(bool enabled) {
    return _mutate((settings) => settings.copyWith(autoSave: enabled));
  }

  // Another window may have changed the preference since this one loaded.
  // Recheck explicit choices under the file lock, even for a reselection.
  Future<void> setDocumentViewMode(DocumentViewModePreference mode) => _mutate(
    (settings) => settings.documentViewMode == mode
        ? settings
        : settings.copyWith(documentViewMode: mode),
    reusePersisted: _store is! JsonFileLocalSettingsStore,
  );

  Future<void> setSidebarView(SidebarContext context, SidebarView view) {
    if (!context.views.contains(view)) return Future.value();
    return _mutate(
      (settings) => settings.sidebarViews[context] == view
          ? settings
          : settings.copyWith(
              sidebarViews: Map.unmodifiable({
                ...settings.sidebarViews,
                context: view,
              }),
            ),
      reusePersisted: _store is! JsonFileLocalSettingsStore,
    );
  }

  Future<void> setSidebarVisible(bool enabled, {bool animate = true}) {
    if (animate && state.sidebarVisible != enabled) {
      ref.read(sidebarTransitionGenerationProvider.notifier).increment();
    }
    return _mutate((settings) => settings.copyWith(sidebarVisible: enabled));
  }

  Future<void> setValidateOnEdit(bool enabled) {
    return _mutate((settings) => settings.copyWith(validateOnEdit: enabled));
  }

  Future<void> setAutomaticSpelling(bool enabled) {
    return _mutate((settings) => settings.copyWith(automaticSpelling: enabled));
  }

  Future<void> setDefaultSpellingLanguage(String? languageId) {
    return _mutate(
      (settings) => settings.copyWith(
        defaultSpellingLanguage: normalizeSpellingLanguageId(languageId),
      ),
    );
  }

  Future<void> setClipboardInsertionPosition(
    ClipboardInsertionPosition position,
  ) => _mutate(
    (settings) => settings.copyWith(clipboardInsertionPosition: position),
  );

  Future<void> setClipboardHistoryEnabled(bool enabled) {
    return _mutate(
      (settings) => settings.copyWith(clipboardHistoryEnabled: enabled),
    );
  }

  Future<void> setLocalHistoryRecordingEnabled(bool enabled) {
    return _mutate(
      (settings) => settings.copyWith(localHistoryRecordingEnabled: enabled),
    );
  }

  Future<void> setLocalHistoryCheckpointSeconds(int seconds) {
    return _mutate(
      (settings) => settings.copyWith(
        localHistoryCheckpointSeconds: seconds.clamp(10, 3600),
      ),
    );
  }

  Future<void> setLocalHistoryRetentionDays(int days) {
    return _mutate(
      (settings) =>
          settings.copyWith(localHistoryRetentionDays: days.clamp(1, 3650)),
    );
  }

  Future<void> setLocalHistoryMaximumStorageMiB(int mebibytes) {
    return _mutate(
      (settings) => settings.copyWith(
        localHistoryMaximumStorageMiB: mebibytes.clamp(16, 4096),
      ),
    );
  }

  Future<void> setLocalHistoryExcludedPaths(Iterable<String> paths) {
    final normalized = {
      for (final path in paths)
        if (_normalizedHistoryExclusionPath(path) case final value?) value,
    }.toList()..sort();
    return _mutate(
      (settings) => settings.copyWith(localHistoryExcludedPaths: normalized),
    );
  }

  Future<void> setSpeechPreferences(SpeechPreferences preferences) =>
      _mutate((settings) => settings.copyWith(speech: preferences));

  Future<void> setAiProviderPreference(AiProviderPreference preference) {
    return _mutate(
      (settings) => settings.copyWith(aiProviderPreference: preference),
    );
  }

  Future<void> setAiOllamaEndpoint(String endpoint) {
    return _mutate(
      (settings) => settings.copyWith(aiOllamaEndpoint: endpoint.trim()),
    );
  }

  Future<void> setAiOllamaModel(String model) {
    return _mutate(
      (settings) => settings.copyWith(aiOllamaModel: model.trim()),
    );
  }

  Future<void> setAiOpenAiModel(String model) {
    return _mutate(
      (settings) => settings.copyWith(aiOpenAiModel: model.trim()),
    );
  }

  Future<void> setAiGeminiModel(String model) {
    return _mutate(
      (settings) => settings.copyWith(aiGeminiModel: model.trim()),
    );
  }

  Future<void> setAiModelRoutingPreference(
    AiModelRoutingPreference preference,
  ) {
    return _mutate(
      (settings) => settings.copyWith(aiModelRoutingPreference: preference),
    );
  }

  Future<void> grantAiCloudProviderConsent(String providerId) {
    final normalized = providerId.trim();
    if (normalized.isEmpty) {
      return Future<void>.value();
    }
    return _mutate((settings) {
      final ids = {normalized, ...settings.aiCloudProviderConsentIds}.toList()
        ..sort();
      return settings.copyWith(aiCloudProviderConsentIds: ids);
    });
  }

  Future<void> setAllowRemoteImages(bool enabled) {
    return _mutate((settings) => settings.copyWith(allowRemoteImages: enabled));
  }

  Future<void> allowRemoteImagesForWorkspace(String workspacePath) {
    final key = _normalizedWorkspacePath(workspacePath);
    if (key == null) {
      return Future<void>.value();
    }
    return _mutate((settings) {
      final allowed = {
        key,
        ...settings.remoteImageAllowedWorkspacePaths,
      }.toList()..sort();
      return settings.copyWith(remoteImageAllowedWorkspacePaths: allowed);
    });
  }

  Future<void> allowRemoteImagesForWorkspaceId(String id) {
    return _mutate((settings) {
      final allowed = {id, ...settings.remoteImageAllowedWorkspaceIds}.toList()
        ..sort();
      return settings.copyWith(remoteImageAllowedWorkspaceIds: allowed);
    });
  }

  Future<void> clearRemoteImageWorkspacePermissions() {
    return _mutate(
      (settings) => settings.copyWith(
        remoteImageAllowedWorkspacePaths: [],
        remoteImageAllowedWorkspaceIds: [],
      ),
    );
  }

  Future<void> trustGitWorkspace(String workspacePath) {
    final key = _normalizedGitWorkspacePath(workspacePath);
    if (key == null) {
      return Future<void>.value();
    }
    return _mutate((settings) {
      final trusted = {key, ...settings.trustedGitWorkspacePaths}.toList()
        ..sort();
      return settings.copyWith(trustedGitWorkspacePaths: trusted);
    });
  }

  Future<void> clearTrustedGitWorkspaces() {
    return _mutate(
      (settings) => settings.copyWith(trustedGitWorkspacePaths: []),
    );
  }

  Future<void> revokeGitWorkspaceTrust(String workspacePath) {
    final key = _normalizedGitWorkspacePath(workspacePath);
    return _mutate(
      (settings) => settings.copyWith(
        trustedGitWorkspacePaths: settings.trustedGitWorkspacePaths
            .where((path) => path != key)
            .toList(),
      ),
    );
  }

  Future<void> selectWritersideInstance(
    String workspacePath,
    String instanceId,
  ) {
    final workspace = _normalizedWorkspacePath(workspacePath);
    final id = instanceId.trim();
    if (workspace == null || id.isEmpty) {
      return Future<void>.value();
    }
    return _mutate((settings) {
      final selected = Map<String, String>.of(
        settings.selectedWritersideInstanceIds,
      )..[workspace] = id;
      return settings.copyWith(selectedWritersideInstanceIds: selected);
    });
  }

  Future<void> setWritersideInstanceIconColor(
    String workspacePath,
    String instanceId,
    WritersideInstanceIconColor color,
  ) {
    final workspace = _normalizedWorkspacePath(workspacePath);
    final id = instanceId.trim();
    if (workspace == null || id.isEmpty) {
      return Future<void>.value();
    }
    return _mutate((settings) {
      final colors = Map<String, String>.of(
        settings.writersideInstanceIconColors,
      );
      final key = '$workspace::$id';
      if (color == WritersideInstanceIconColor.automatic) {
        colors.remove(key);
      } else {
        colors[key] = color.name;
      }
      return settings.copyWith(writersideInstanceIconColors: colors);
    });
  }

  Future<void> renameWritersideInstancePreferences(
    String workspacePath,
    String oldId,
    String newId,
  ) {
    final workspace = _normalizedWorkspacePath(workspacePath);
    if (workspace == null || oldId == newId) {
      return Future<void>.value();
    }
    return _mutate((settings) {
      final selected = Map<String, String>.of(
        settings.selectedWritersideInstanceIds,
      );
      if (selected[workspace] == oldId) {
        selected[workspace] = newId;
      }
      final colors = Map<String, String>.of(
        settings.writersideInstanceIconColors,
      );
      final oldKey = '$workspace::$oldId';
      final color = colors.remove(oldKey);
      if (color != null) {
        colors['$workspace::$newId'] = color;
      }
      return settings.copyWith(
        selectedWritersideInstanceIds: selected,
        writersideInstanceIconColors: colors,
      );
    });
  }

  Future<void> setConfirmCloseWithUnsavedChanges(bool enabled) {
    return _mutate(
      (settings) => settings.copyWith(confirmCloseWithUnsavedChanges: enabled),
    );
  }

  Future<void> setReopenPreviousWorkspaceOnStartup(bool enabled) {
    return _mutate(
      (settings) =>
          settings.copyWith(reopenPreviousWorkspaceOnStartup: enabled),
    );
  }

  Future<void> recordOpenedWorkspace({
    required String path,
    required String kind,
    String? accountId,
    String? title,
  }) {
    return recordRecent(
      RecentResource(
        path: accountId == null ? p.normalize(p.absolute(path)) : '',
        kind: kind,
        accountId: accountId,
        title: title,
        document: kind == 'singleMarkdown',
        lastOpenedAt: DateTime.now(),
      ),
      updateLastOpenedPath: accountId == null,
    );
  }

  Future<void> recordRecent(
    RecentResource resource, {
    bool updateLastOpenedPath = false,
  }) => _mutate((settings) {
    final ordered = [
      resource,
      ...settings.recentWorkspaces.where(
        (r) => r.identity != resource.identity,
      ),
    ];
    final retained = _normalizeRecent(ordered);
    return settings.copyWith(
      recentWorkspaces: retained,
      lastOpenedPath: updateLastOpenedPath
          ? resource.path
          : settings.lastOpenedPath,
    );
  }, propagateFailure: true);

  Future<void> clearRecentWorkspaces() =>
      _mutate((settings) => settings.copyWith(recentWorkspaces: []));

  Future<void> removeRecentWorkspace(String path) => _mutate(
    (settings) => settings.copyWith(
      recentWorkspaces: settings.recentWorkspaces
          .where(
            (r) =>
                r.identity != path &&
                !(r.accountId == null && p.equals(r.path, path)),
          )
          .toList(),
    ),
  );

  Future<void> updateRecentNoteTitles(Map<(String, String), String> titles) {
    if (!state.recentWorkspaces.any(
      (r) =>
          r.accountId != null &&
          r.localId != null &&
          titles[(r.accountId!, r.localId!)] != null &&
          titles[(r.accountId!, r.localId!)] != r.title,
    )) {
      return Future.value();
    }
    return _mutate(
      (settings) => settings.copyWith(
        recentWorkspaces: [
          for (final r in settings.recentWorkspaces)
            if (r.accountId != null &&
                r.localId != null &&
                titles[(r.accountId!, r.localId!)] != null)
              RecentResource(
                path: r.path,
                kind: r.kind,
                lastOpenedAt: r.lastOpenedAt,
                document: r.isDocument,
                accountId: r.accountId,
                accountLabel: r.accountLabel,
                localId: r.localId,
                title: titles[(r.accountId!, r.localId!)],
                ownerRoot: r.ownerRoot,
              )
            else
              r,
        ],
      ),
    );
  }

  Future<void> removeRecentAccount(String accountId) => _mutate(
    (settings) => settings.copyWith(
      recentWorkspaces: settings.recentWorkspaces
          .where((r) => r.accountId != accountId)
          .toList(),
    ),
  );

  Future<void> moveRecentPath(String from, String to) => _mutate(
    (settings) => settings.copyWith(
      recentWorkspaces: [
        for (final r in settings.recentWorkspaces)
          if (r.accountId == null &&
              (p.equals(r.path, from) || p.isWithin(from, r.path)))
            RecentResource(
              path: p.equals(r.path, from)
                  ? to
                  : p.join(to, p.relative(r.path, from: from)),
              kind: r.kind,
              lastOpenedAt: r.lastOpenedAt,
              document: r.isDocument,
              ownerRoot: r.ownerRoot == null
                  ? null
                  : p.equals(r.ownerRoot!, from)
                  ? to
                  : p.isWithin(from, r.ownerRoot!)
                  ? p.join(to, p.relative(r.ownerRoot!, from: from))
                  : r.ownerRoot,
              title: r.title,
            )
          else
            r,
      ],
    ),
  );

  Future<void> _load() async {
    AppSettings loaded;
    try {
      loaded = AppSettings.fromJson(await _store.load());
      _persistedSettingsJson = _canonicalSettingsJson(loaded.toJson());
    } on Object {
      loaded = AppSettings.defaults();
    }
    if (!ref.mounted) {
      for (final completion in _pendingInitialPersistence) {
        completion.completeError(StateError('Settings controller disposed'));
      }
      _pendingInitialPersistence.clear();
      _pendingInitialMutations.clear();
      return;
    }
    // Visibility belongs to this run; retain the preferred inspector width.
    // Explicit requests made during hydration are applied below.
    loaded = loaded.copyWith(elementPropertiesVisible: false);
    final initialMutations = List.of(_pendingInitialMutations);
    for (final mutation in initialMutations) {
      loaded = mutation(loaded);
    }
    _pendingInitialMutations.clear();
    final completions = List<Completer<void>>.of(_pendingInitialPersistence);
    _pendingInitialPersistence.clear();
    _loaded = true;
    state = loaded;
    if (initialMutations.isNotEmpty) {
      try {
        // Initial actions share one publication, but opening callers retain
        // its authoritative completion/error instead of a dispatch future.
        await _save(
          loaded,
          initialMutations,
          propagateFailure: completions.isNotEmpty,
        );
        for (final completion in completions) {
          completion.complete();
        }
      } on Object catch (error, stack) {
        for (final completion in completions) {
          completion.completeError(error, stack);
        }
      }
    }
  }

  Future<void> _mutate(
    _SettingsMutation mutation, {
    bool propagateFailure = false,
    bool reusePersisted = false,
  }) {
    if (!_loaded) {
      _pendingInitialMutations.add(mutation);
      state = mutation(state);
      if (propagateFailure) {
        final completion = Completer<void>();
        _pendingInitialPersistence.add(completion);
        return completion.future;
      }
      return Future<void>.value();
    }
    return _save(
      mutation(state),
      [mutation],
      propagateFailure: propagateFailure,
      reusePersisted: reusePersisted,
    );
  }

  Future<SettingsSaveResult> _save(
    AppSettings next,
    List<_SettingsMutation> mutations, {
    bool propagateFailure = false,
    bool reusePersisted = false,
  }) async {
    if (!ref.mounted) return SettingsSaveResult.failed;
    state = next;
    final json = next.toJson();
    final encoded = _canonicalSettingsJson(json);
    final previousSave = _lastSave;
    Object? failure;
    StackTrace? failureStack;
    final save = () async {
      final previous = await previousSave;
      try {
        if (reusePersisted &&
            previous != SettingsSaveResult.failed &&
            encoded == _persistedSettingsJson) {
          return SettingsSaveResult.saved;
        }
        final store = _store;
        var result = SettingsSaveResult.saved;
        if (store is JsonFileLocalSettingsStore) {
          // Replay unacknowledged actions on the latest locked snapshot.
          // Retain I/O failures, but never replay a rejected shortcut edit.
          _unpublishedMutations.addAll(mutations);
          ShortcutOverrides? merged;
          await store.update((current) {
            for (final change in _unpublishedMutations) {
              try {
                current = change(current);
              } on _ShortcutAssignmentsChanged {
                result = SettingsSaveResult.shortcutsChanged;
              }
            }
            merged = current.shortcutOverrides;
            return current;
          });
          _unpublishedMutations.clear();
          // A newer local shortcut edit owns its optimistic state until its
          // own turn in the queue. Never roll that edit back on completion.
          if (ref.mounted &&
              identical(state.shortcutOverrides, next.shortcutOverrides) &&
              !mapEquals(state.shortcutOverrides, merged)) {
            state = state.copyWith(shortcutOverrides: merged);
          }
          _persistedSettingsJson = mapEquals(next.shortcutOverrides, merged)
              ? encoded
              : _canonicalSettingsJson(
                  next.copyWith(shortcutOverrides: merged).toJson(),
                );
        } else {
          await store.save(json);
          _persistedSettingsJson = encoded;
        }
        return result;
      } on Object catch (error, stack) {
        busyMarkDebugLogError('Settings publication failed', error, stack);
        failure = error;
        failureStack = stack;
        return SettingsSaveResult.failed;
      }
    }();
    // Each queue entry resolves to an outcome, so failure never blocks retry.
    _lastSave = save;
    final result = await save;
    if (ref.mounted) {
      ref.read(settingsPersistenceOutcomeProvider.notifier).complete(result);
    }
    if (propagateFailure && failure != null) {
      Error.throwWithStackTrace(failure!, failureStack!);
    }
    return result;
  }
}

class SettingsPersistenceOutcome extends Notifier<SettingsSaveResult?> {
  @override
  SettingsSaveResult? build() => null;
  void complete(SettingsSaveResult result) => state = result;
  void dismissShortcutChange() {
    if (state == SettingsSaveResult.shortcutsChanged) state = null;
  }
}

final settingsPersistenceOutcomeProvider =
    NotifierProvider<SettingsPersistenceOutcome, SettingsSaveResult?>(
      SettingsPersistenceOutcome.new,
    );

final localSettingsStoreProvider = Provider<LocalSettingsStore>(
  (ref) => const JsonFileLocalSettingsStore(),
);

final sidebarTransitionGenerationProvider =
    NotifierProvider<SidebarTransitionGeneration, int>(
      SidebarTransitionGeneration.new,
    );

class SidebarTransitionGeneration extends Notifier<int> {
  @override
  int build() => 0;
  void increment() => state++;
}

final appSettingsControllerProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

T _enumFromName<T extends Enum>(List<T> values, Object? name, T fallback) {
  if (name == null) {
    return fallback;
  }
  for (final value in values) {
    if (value.name == name.toString()) {
      return value;
    }
  }
  return fallback;
}

List<String> _workspacePathListFromJson(Object? value) {
  if (value is! List) {
    return const [];
  }
  final paths = {
    for (final item in value)
      if (_normalizedWorkspacePath(item?.toString()) case final path?) path,
  }.toList()..sort();
  return paths;
}

int _boundedInt(Object? value, int fallback, int minimum, int maximum) {
  final parsed = value is num ? value.toInt() : int.tryParse('$value');
  return (parsed ?? fallback).clamp(minimum, maximum);
}

List<String> _historyExclusionPathListFromJson(Object? value) {
  if (value is! List) return const [];
  final paths = {
    for (final item in value)
      if (_normalizedHistoryExclusionPath(item?.toString()) case final path?)
        path,
  }.toList()..sort();
  return paths;
}

String? _normalizedHistoryExclusionPath(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  if (!p.isAbsolute(trimmed)) return null;
  return p.normalize(trimmed);
}

List<String> _gitWorkspacePathListFromJson(Object? value) {
  if (value is! List) {
    return const [];
  }
  final paths = {
    for (final item in value)
      if (_normalizedStoredGitWorkspacePath(item?.toString()) case final path?)
        path,
  }.toList()..sort();
  return paths;
}

Map<String, String> _stringMapFromJson(Object? value) {
  if (value is! Map) {
    return const {};
  }
  return Map.unmodifiable({
    for (final entry in value.entries)
      if (entry.key.toString().trim().isNotEmpty &&
          entry.value.toString().trim().isNotEmpty)
        entry.key.toString(): entry.value.toString(),
  });
}

List<String> _stringListFromJson(Object? value) {
  if (value is! List) {
    return const [];
  }
  final values = {
    for (final item in value)
      if ((item?.toString().trim() ?? '').isNotEmpty) item.toString().trim(),
  }.toList()..sort();
  return values;
}

String? _normalizedWorkspacePath(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  return p.normalize(trimmed);
}

String? _normalizedGitWorkspacePath(String? value) {
  final absolute = _normalizedStoredGitWorkspacePath(value);
  if (absolute == null) {
    return null;
  }
  try {
    final type = FileSystemEntity.typeSync(absolute, followLinks: false);
    final entity = switch (type) {
      FileSystemEntityType.directory => Directory(absolute),
      FileSystemEntityType.link => Link(absolute),
      FileSystemEntityType.file => File(absolute),
      _ => null,
    };
    return entity == null
        ? absolute
        : p.normalize(entity.resolveSymbolicLinksSync());
  } on FileSystemException {
    return absolute;
  }
}

String? _normalizedStoredGitWorkspacePath(String? value) {
  if (value == null || value.isEmpty) {
    return null;
  }
  return p.normalize(p.absolute(value));
}

// Map insertion order is not a preference change. Lists retain their order,
// including the release target's qualified Recent resources.
String _canonicalSettingsJson(Map<String, Object?> json) =>
    jsonEncode(_canonicalSettingsValue(json));

Object? _canonicalSettingsValue(Object? value) {
  if (value is Map) {
    final keys = value.keys.cast<String>().toList()..sort();
    return {for (final key in keys) key: _canonicalSettingsValue(value[key])};
  }
  if (value is List) return value.map(_canonicalSettingsValue).toList();
  return value;
}
