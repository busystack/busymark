const settingsRoutePath = '/settings';
const _settingsReturnTargetParameter = 'returnTo';

enum SettingsReturnTarget {
  welcome('/'),
  workspace('/workspace');

  const SettingsReturnTarget(this.location);

  final String location;

  static SettingsReturnTarget fromSettingsUri(Uri uri) {
    final encodedTarget = uri.queryParameters[_settingsReturnTargetParameter];
    return SettingsReturnTarget.values.firstWhere(
      (target) => target.name == encodedTarget,
      orElse: () => SettingsReturnTarget.welcome,
    );
  }
}

String settingsLocation(SettingsReturnTarget returnTarget) {
  return Uri(
    path: settingsRoutePath,
    queryParameters: {_settingsReturnTargetParameter: returnTarget.name},
  ).toString();
}

SettingsReturnTarget settingsReturnTargetForUri(Uri currentUri) {
  return switch (currentUri.path) {
    settingsRoutePath => SettingsReturnTarget.fromSettingsUri(currentUri),
    '/workspace' => SettingsReturnTarget.workspace,
    _ => SettingsReturnTarget.welcome,
  };
}

String settingsLocationForUri(Uri currentUri) {
  return settingsLocation(settingsReturnTargetForUri(currentUri));
}

enum SettingsPage {
  appearance,
  editor,
  spellingDictionaries,
  keyboardShortcuts,
  validation,
  history,
  ai,
  speech,
  nextcloudNotes,
  privacy,
}

SettingsPage settingsPageFromRouteValue(String? value) {
  return switch (value) {
    'keyboardShortcuts' => SettingsPage.keyboardShortcuts,
    'editor' => SettingsPage.editor,
    'spellingDictionaries' => SettingsPage.spellingDictionaries,
    'validation' => SettingsPage.validation,
    'history' => SettingsPage.history,
    'nextcloudNotes' => SettingsPage.nextcloudNotes,
    'ai' => SettingsPage.ai,
    'speech' => SettingsPage.speech,
    // Preserve links to the former Window settings page.
    'window' => SettingsPage.history,
    'privacy' => SettingsPage.privacy,
    // Preserve links to the former Advanced settings page.
    'advanced' => SettingsPage.history,
    _ => SettingsPage.appearance,
  };
}

String settingsPageRouteValue(SettingsPage page) => page.name;
