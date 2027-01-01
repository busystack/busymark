// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment, deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get bookmarks => 'ブックマーク';

  @override
  String get addBookmark => 'ブックマークを追加';

  @override
  String get bookmarkListNew => '新しいブックマークリスト';

  @override
  String get bookmarkEdit => 'ブックマークを編集';

  @override
  String get bookmarkList => 'ブックマークリスト';

  @override
  String get bookmarkDefault => '既定のブックマークリスト';

  @override
  String get bookmarkGeneral => '一般';

  @override
  String get bookmarkDescription => '説明（任意）';

  @override
  String get addAction => '追加';

  @override
  String get bookmarkNameConflict => 'この名前のリストはすでに存在します。';

  @override
  String bookmarkLine(int line) {
    return '$line 行目';
  }

  @override
  String get resourceName => '名前';

  @override
  String get refreshAction => '更新';

  @override
  String get moveUp => '上へ移動';

  @override
  String get moveDown => '下へ移動';

  @override
  String get unresolved => '未解決';

  @override
  String get bookmarkPosition => '位置をブックマーク';

  @override
  String get bookmarkSetDefault => 'デフォルトに設定';

  @override
  String get bookmarkGoTo => 'ブックマークに移動';

  @override
  String get bookmarkDetails => 'ブックマークの詳細';

  @override
  String get bookmarkCreated => '作成日時';

  @override
  String get bookmarkUpdated => '更新日時';

  @override
  String get bookmarkDateUnknown => '記録なし';

  @override
  String get bookmarkTarget => '対象';

  @override
  String get editAction => '編集';

  @override
  String get bookmarkChange => '対象を変更';

  @override
  String get bookmarkRemove => 'ブックマークを削除';

  @override
  String get bookmarkRemoveMissing => '対象が見つからないブックマークを削除';

  @override
  String get bookmarkUnavailable => '利用不可';

  @override
  String get bookmarkCopy => 'リストにコピー';

  @override
  String get bookmarkFailure => 'ブックマークを更新できませんでした。';

  @override
  String get bookmarkAdded => 'ブックマークを追加しました';

  @override
  String get bookmarkSearch => 'ブックマークを検索';

  @override
  String get clipboardView => '表示';

  @override
  String get clipboardAddExisting => '既存の項目に追加';

  @override
  String get clipboardMarkdownFile => 'Markdown ファイル';

  @override
  String get clipboardNote => 'Nextcloud ノート';

  @override
  String get clipboardTopic => 'Writerside トピック';

  @override
  String get clipboardProject => 'Writerside プロジェクト';

  @override
  String get clipboardCopy => 'クリップボードにコピー';

  @override
  String get clipboardRemove => '履歴から削除';

  @override
  String get clipboardPosition => '挿入位置';

  @override
  String get clipboardBeginning => '先頭';

  @override
  String get clipboardEnd => '末尾';

  @override
  String get clipboardBrowse => '参照…';

  @override
  String get searchClipboard => 'クリップボード履歴を検索';

  @override
  String get saveAsEllipsis => '名前を付けて保存…';

  @override
  String get shortcutSaveAsDescription => '現在のMarkdown文書を別の場所に保存';

  @override
  String get documentSaved => '保存済み';

  @override
  String get documentModified => '変更あり';

  @override
  String get documentSaving => '保存中…';

  @override
  String get documentNotSaved => '未保存';

  @override
  String get documentSaveFailed => '保存に失敗';

  @override
  String get documentSaveConflict => '競合';

  @override
  String get documentFileMissing => 'ファイルが見つかりません';

  @override
  String get documentSaveUnverified => 'ファイルの状態が不明';

  @override
  String get documentSavedLocally => 'ローカルに保存済み';

  @override
  String get documentSyncPending => '同期保留中';

  @override
  String get documentSyncFailed => '同期に失敗';

  @override
  String get saveAsSeparateMarkdown => '開いていない別のMarkdownファイルを選択してください。';

  @override
  String get notesNewFromRetainedText => '保持されたテキストから新規ノートを作成';

  @override
  String get notesAccountThrottled =>
      'Nextcloud が待機を求めています。しばらく待ってから再度ログインしてください。';

  @override
  String get notesSettingsRefreshing => '確認済みの設定に基づいて Notes を更新中';

  @override
  String get notesExportOperationFailed =>
      '公開前にエクスポートが失敗しました。元と保存先を確認して再実行してください。';

  @override
  String get notesRecoveryCreatedNotOpened =>
      '復旧したノートは保存済みですが、開けませんでした。未処理の編集やプロパティ変更を解決し、この既存ノートを開いてください。';

  @override
  String get notesSettingsPendingNotes =>
      '未処理のノート、競合、作成結果の不確定なノートが変更を妨げています。Notes で同期または確認し、保持された設定の下書きを再保存してください。';

  @override
  String get notesSettingsPendingAttachments =>
      '未処理の添付操作が変更を妨げています。Notes で添付を確認し、保持された設定の下書きを再保存してください。';

  @override
  String get notesAccountServerAddress =>
      'Nextcloud の正規の HTTPS アドレスでログインをやり直してください。アドレスまたはリダイレクトを確認できませんでした。';

  @override
  String get notesAccountUnsupported =>
      'Notes が利用できないか API が未対応です。API メジャーバージョン 1、マイナーバージョン 4 以降の Nextcloud Notes を有効にしてください。';

  @override
  String get notesAccountAuthorizeAgain =>
      'Nextcloud が認証情報を拒否しました。再認証または再接続してください。';

  @override
  String get notesAccountCheckForbidden =>
      'Nextcloud が Notes の機能確認を拒否しました。管理者に許可を依頼して再試行してください。';

  @override
  String get notesAccountMalformed =>
      'Nextcloud の応答を検証できませんでした。サーバーの設定を確認し、再度ログインしてください。';

  @override
  String get notesAccountTimedOut => 'ログインがタイムアウトしました。やり直してブラウザーで認証を完了してください。';

  @override
  String get notesAccountBrowserUnavailable =>
      'システムのブラウザーを開けませんでした。既定のブラウザーを確認して再度ログインしてください。';

  @override
  String get notesAccountNetwork =>
      'Nextcloud に接続できませんでした。接続とサーバーを確認して再度ログインしてください。';

  @override
  String get notesAccountRejected =>
      'Nextcloud が機能リクエストを拒否しました。管理者とアクセス権を確認して再試行してください。';

  @override
  String get notesAccountFailed => 'アカウント設定を完了できませんでした。再度ログインしてください。';

  @override
  String get notesTransferSourceChanged =>
      '確認後に元の内容が変わりました。現在のファイルを再確認するか、新しいスナップショットを作成してください。';

  @override
  String get notesTransferUnreadable =>
      '元の内容を読めませんでした。ファイルやフォルダーのアクセス権を確認して再確認してください。';

  @override
  String get notesTransferInvalidSnapshot =>
      '無効または未対応のスナップショットです。有効な BusyMark Notes スナップショットか Markdown を選んでください。';

  @override
  String get notesTransferMediaLimit =>
      'メディアがインポートのサイズ制限を超えています。該当項目のメディアを小さくして再確認してください。';

  @override
  String get notesTransferUnsafeSource =>
      '元の内容に安全でないパスがあります。元のフォルダー内のファイルを選び、再確認してください。';

  @override
  String get notesTransferDestination =>
      'エクスポートを書き込めませんでした。保存先のアクセス権と空き容量を確認して再実行してください。';

  @override
  String get notesTransferOperationFailed =>
      '転送を完了できませんでした。該当項目を確認して再試行してください。すでにインポートした項目は保存されています。';

  @override
  String get notesExportPublishedWithOmissions => '一部を除いてエクスポート済み';

  @override
  String get notesBatchUnchanged => '要求された値はすでに設定されています。';

  @override
  String get notesBatchReadOnly =>
      'このノートは読み取り専用です。保護されたプロパティは変更できませんが、お気に入りは変更できます。';

  @override
  String get notesBatchReviewChanged =>
      '確認後にノートが変わりました。現在の状態を確認してから操作をやり直してください。';

  @override
  String get notesBatchMissing => 'このノートは利用できなくなりました。一覧を更新して対象を再確認してください。';

  @override
  String get notesBatchStorage =>
      'ローカル保存に失敗しました。保存領域を確認してこの項目を再試行してください。成功した項目は保存済みです。';

  @override
  String get notesBatchDeleteHelp =>
      'BusyMark はノートを一件ずつ確認して削除します。サーバー上のノートを削除するには接続が必要です。';

  @override
  String get notesBatchDeleteHistoryFailed =>
      'BusyMark はノートをローカル履歴に保存できませんでした。ノートは保持されました。';

  @override
  String get notesBatchDeleteUncertain =>
      'Nextcloud から削除の確認が届きませんでした。再試行する前に、ノートを更新して内容を確認してください。';

  @override
  String get notesRemoteReviewChanged =>
      'サーバーのノートが変わりました。マージの下書きは保持されています。更新された比較を確認し、解決方法を再度選んでください。';

  @override
  String get notesReviewRemote => '現在のサーバーバージョンを確認しました';

  @override
  String get wsModuleCapsNotPublished => 'モジュールの大文字・小文字設定は公開されません。';

  @override
  String get wsTitleOverridesAction => 'インスタンスと目次のタイトル…';

  @override
  String get wsHeadingNotPublished => 'このビルダーでは公開されません。';

  @override
  String get wsMarkdownInstanceTitleLimitation =>
      '固定バージョンのビルダーは Markdown トピックのインスタンス別タイトルを公開しません。既存のマークアップは保持されます。ソースで確認してください。';

  @override
  String get wsTopicIdentity => 'トピック ID';

  @override
  String get wsElementAnchor => '要素アンカー';

  @override
  String get wsHeadingText => '見出しテキスト';

  @override
  String get wsDefaultTitle => '既定のタイトル';

  @override
  String get wsTopicNavigation => 'トピックナビゲーション';

  @override
  String get wsHeadingOptions => '見出しの属性';

  @override
  String get wsDocumentOptions => '文書設定';

  @override
  String get wsSettingsPresent => '明示的な設定あり';

  @override
  String get wsTitleOverrideExplanation => '公開タイトルを上書きします。見出しテキストは変わりません。';

  @override
  String get wsIgnoreVariables => '変数をリテラルテキストとして扱う';

  @override
  String get wsIgnoreVariablesExplanation => '有効にすると、変数のようなテキストは置換されません。';

  @override
  String get wsInstanceSelection => 'ヘルプインスタンス';

  @override
  String get wsInstanceExplanation => '名前、グループ、リスト、除外、式でヘルプ出力を選択します。';

  @override
  String get wsFilterExplanation => '再利用する内容を条件で絞り込みます。ヘルプインスタンスの選択ではありません。';

  @override
  String get wsContextHelp => 'コンテキストヘルプ ID';

  @override
  String get wsCapitalization => '大文字・小文字';

  @override
  String get wsLibraryTopic => 'ライブラリトピック';

  @override
  String get wsLastModified => '最終更新';

  @override
  String get wsMissingTopicHeading => 'トピックの H1 がありません。ソースで追加してください。';

  @override
  String get wsMultipleTopicHeadings => '最初の H1 がトピックタイトルです。後続の H1 は別の見出しです。';

  @override
  String get wsTopicIdentityMismatch =>
      'ルート id がファイル名によるトピック ID と異なります。トピックファイルの名前変更かソースを使用してください。';

  @override
  String get wsUnsupportedProperties => '未対応の属性は保持されます。ソースで確認してください。';

  @override
  String get wsGeneratedAnchor => '自動生成アンカー。値の入力で上書きします。';

  @override
  String get wsHeadingBuilderLimitation =>
      '固定バージョンのビルダーは H1 属性を公開しません。属性の所有者は見出しであり、XML ルートではありません。';

  @override
  String get closeOtherTabs => '他のタブを閉じる';

  @override
  String get tocTopicFromTemplate => 'テンプレートからトピック...';

  @override
  String get tocSaveAsTemplate => 'テンプレートとして保存';

  @override
  String get tocTemplateDialog => 'テンプレートからトピックを作成';

  @override
  String get tocTemplatesEditor => 'ファイルおよびコードテンプレート';

  @override
  String get tocEditTemplates => 'テンプレートを編集...';

  @override
  String get tocCreateCustomTemplate => 'カスタムテンプレートを作成...';

  @override
  String get tocTemplateCreated => 'テンプレートを作成しました';

  @override
  String get tocTemplateDefault => 'デフォルト';

  @override
  String get tocTemplateCustom => 'カスタム';

  @override
  String get tocTemplateFilename => 'ファイル名:';

  @override
  String get tocTemplateMarkdown => 'Markdown (.md)';

  @override
  String get tocTemplateXml => 'XML (.topic)';

  @override
  String get tocTemplatesInternal => '内部';

  @override
  String get tocTemplateUnnamed => '無題';

  @override
  String get tocTemplateNew => '新規テンプレート...';

  @override
  String get tocTemplateName => '名前:';

  @override
  String get tocTemplateExtension => '拡張子:';

  @override
  String get tocTemplateLoadError => 'テンプレートを読み込めませんでした。既存のテンプレートは変更されていません。';

  @override
  String get tocTemplateSaveError => 'テンプレートを保存できませんでした。編集内容はここに保持されています。';

  @override
  String get tocTemplateConflict =>
      '別のウィンドウでテンプレートが変更されました。キャンセルしてエディターを開き直してください。';

  @override
  String get tocTemplateDuplicateName => 'この名前と拡張子のテンプレートは既に存在します。';

  @override
  String get tocTemplateFormat => '形式:';

  @override
  String get tocTemplateReset => 'リセット';

  @override
  String get tocTemplateRetry => '再試行';

  @override
  String tocRemoveElementsDialog(int count) {
    return '目次要素 $count 個を削除';
  }

  @override
  String get tocRemoveElementsRetainFiles => 'これらの目次要素に関連付けられたソースファイルは削除されません。';

  @override
  String get tocOk => 'OK';

  @override
  String get tocSelectExistingTopic => '現在のインスタンスに追加するトピックを選択';

  @override
  String get tocGroupName => 'グループ名';

  @override
  String get tocMoveLineUp => '行を上に移動';

  @override
  String get tocMoveLineDown => '行を下に移動';

  @override
  String get tocEmptyMdTopic => '空の MD トピック';

  @override
  String get tocEmptyXmlTopic => '空の XML トピック';

  @override
  String get tocCopySpecial => '特殊コピー';

  @override
  String tocCopyFileName(String name) {
    return 'トピックのファイル名 \'$name\'';
  }

  @override
  String get tocCopyFilePath => 'トピックのファイルパス';

  @override
  String tocCopyTopicTitle(String title) {
    return 'トピックのタイトル \'$title\'';
  }

  @override
  String tocCopyElementId(String id) {
    return '目次要素 ID \'$id\'';
  }

  @override
  String get tocCopyFileNameUnavailable => 'トピックのファイル名';

  @override
  String get tocCopyTopicTitleUnavailable => 'トピックのタイトル';

  @override
  String get tocCopyElementIdUnavailable => '目次要素 ID';

  @override
  String get tocEditTitleAction => 'タイトルを編集...';

  @override
  String get tocEditTitleDialog => 'タイトルを編集';

  @override
  String get tocRemoveElementAction => '目次要素を削除...';

  @override
  String get tocSetHomePage => 'ホームページに設定';

  @override
  String tocGoToElement(String fileName) {
    return '「$fileName」の目次要素に移動';
  }

  @override
  String get tocSynchronize => '目次とエディターを同期';

  @override
  String get tocEmptyGroupAction => '空のグループ';

  @override
  String get tocNewEmptyGroup => '新しい空のグループ';

  @override
  String get tocGroupAction => 'グループ化';

  @override
  String get tocNewGroup => '新しいグループ';

  @override
  String get tocSortChildren => '子トピックをアルファベット順に並べ替え';

  @override
  String get tocLinkTopicFiles => 'トピックファイルを目次にリンク...';

  @override
  String get addLocalMarkdownFiles => 'ローカル Markdown ファイルを追加';

  @override
  String get tocTitleField => '目次タイトル:';

  @override
  String get tocTopicTitleField => 'トピックのタイトル:';

  @override
  String get tocAdvancedSettings => '詳細設定';

  @override
  String tocInstanceTitleField(String instanceId) {
    return '「$instanceId」のタイトル:';
  }

  @override
  String get tocOnlyTitleField => '目次専用タイトル:';

  @override
  String get tocInstanceTitleExplanation =>
      '現在のインスタンスにのみ使用されます。既定ではトピックのタイトルを継承します。';

  @override
  String get tocOnlyTitleExplanation =>
      '目次にのみ使用されます。既定ではトピックのタイトル、または設定されている場合はインスタンス固有のタイトルを継承します。タイトルの説明は';

  @override
  String get tocTitleDocumentationLink => 'こちら';

  @override
  String get tocFindUsages => '検索';

  @override
  String get tocRefactorMenu => 'リファクタリング';

  @override
  String get tocSafeDelete => '安全な削除';

  @override
  String get tocDuplicate => '複製';

  @override
  String get tocDuplicateFilename => 'トピックのファイル名:';

  @override
  String get tocDuplicateDialog => 'トピックを複製';

  @override
  String get pdfTitlePage => 'タイトルページ';

  @override
  String get pdfIncludeTitlePage => 'タイトルページを含める';

  @override
  String get pdfTitlePageNote => 'このページにはヘッダー、フッター、ページ番号は表示されません。';

  @override
  String get pdfTitlePageTitle => 'タイトル';

  @override
  String get pdfTitlePageSubtitle => 'サブタイトル';

  @override
  String get pdfTitlePageAuthor => '著者';

  @override
  String get pdfTitlePageOrganization => '組織';

  @override
  String get pdfTitlePageVersion => 'バージョン';

  @override
  String get pdfTitlePageDate => '日付';

  @override
  String get pdfTitlePageTitleRequired => 'タイトルページのタイトルを入力してください。';

  @override
  String get pdfTocSectionNote => '別のページから始まり、複数ページにわたる場合があります。';

  @override
  String get appTitle => 'BusyMark';

  @override
  String get appSubtitle =>
      'Markdown ファイルおよび Writerside 互換のドキュメントプロジェクト用エディター。';

  @override
  String get aboutBusyMark => 'BusyMark について';

  @override
  String get aboutTagline =>
      'Markdown ドキュメント、Nextcloud Notes、Writerside プロジェクトを扱うワークスペース。';

  @override
  String get aboutAppInformation => 'アプリ情報';

  @override
  String get aboutLicenseLabel => 'ライセンス';

  @override
  String get aboutLicenseName => 'Apache License 2.0';

  @override
  String get aboutWebsite => 'ウェブサイト';

  @override
  String get aboutSourceCode => 'ソースコード';

  @override
  String get reportIssue => '問題を報告';

  @override
  String get feedbackCategory => 'カテゴリ';

  @override
  String get feedbackChooseCategory => 'カテゴリを選択';

  @override
  String get feedbackCategoryProblem => '問題またはバグ';

  @override
  String get feedbackCategoryFeature => '機能リクエスト';

  @override
  String get feedbackCategoryPrivacySecurity => 'プライバシーまたはセキュリティに関する懸念';

  @override
  String get feedbackCategoryUsability => '使いやすさに関する懸念';

  @override
  String get feedbackCategoryOther => 'その他';

  @override
  String get feedbackSubject => '件名';

  @override
  String get feedbackMessage => '詳細なメッセージ';

  @override
  String get feedbackReplyEmail => '返信用メールアドレス（任意）';

  @override
  String get feedbackIncludeTechnicalDetails => '技術的な詳細を含める';

  @override
  String get feedbackTechnicalDetailsDisclosure =>
      '有効にすると、Linux のオペレーティングシステムのバージョンと BusyMark のアプリケーション言語のみが追加されます。ログ、ファイル、アカウントデータ、その他の診断情報は添付されません。';

  @override
  String get feedbackSubmit => '送信';

  @override
  String get feedbackSubmitting => '送信中…';

  @override
  String get feedbackCategoryRequired => 'カテゴリを選択してください。';

  @override
  String get feedbackSubjectLength => '件名は 3～120 文字で入力してください。';

  @override
  String get feedbackMessageLength => 'メッセージは 10～5,000 文字で入力してください。';

  @override
  String get feedbackReplyEmailInvalid => '有効なメールアドレスを入力するか、この項目を空欄にしてください。';

  @override
  String get feedbackConnectionFailure =>
      'BusyMark は接続できませんでした。インターネット接続を確認して、もう一度お試しください。';

  @override
  String get feedbackTimeoutFailure => 'リクエストがタイムアウトしました。もう一度お試しください。';

  @override
  String get feedbackRateLimitedFailure =>
      'この接続から送信されたレポートが多すぎます。しばらく待ってから、もう一度お試しください。';

  @override
  String get feedbackRejectedFailure =>
      'サーバーがこのレポートを拒否しました。フォームの項目を確認して、もう一度お試しください。';

  @override
  String get feedbackServerFailure => 'サーバーがレポートを受け付けられませんでした。後でもう一度お試しください。';

  @override
  String feedbackSuccess(String id) {
    return 'フィードバックを送信しました。参照 ID：$id';
  }

  @override
  String get advanced => '詳細設定';

  @override
  String get addToGit => 'Git に追加';

  @override
  String get appearance => '外観';

  @override
  String get apply => '適用';

  @override
  String get back => '戻る';

  @override
  String get bottomLeft => '左下';

  @override
  String get bottomRight => '右下';

  @override
  String get cancel => 'キャンセル';

  @override
  String get choose => '選択';

  @override
  String get chooseLocation => '場所を選択';

  @override
  String get copy => 'コピー';

  @override
  String get copyPlainText => 'プレーンテキストとしてコピー';

  @override
  String get clipboardCopyFailed => '選択内容をクリップボードにコピーできませんでした。';

  @override
  String get copyName => '名前をコピー';

  @override
  String get copyFileName => 'ファイル名をコピー';

  @override
  String get copyPath => 'パスをコピー';

  @override
  String get create => '作成';

  @override
  String get creating => '作成中…';

  @override
  String get cut => '切り取り';

  @override
  String get promoteSection => 'セクションのレベルを上げる';

  @override
  String get demoteSection => 'セクションのレベルを下げる';

  @override
  String get moveSectionUp => 'セクションを上へ移動';

  @override
  String get moveSectionDown => 'セクションを下へ移動';

  @override
  String get confirmDeleteSectionTitle => 'このセクションを削除しますか？';

  @override
  String confirmDeleteSectionMessage(String name) {
    return '「$name」と、そのセクション内のすべての内容を削除しますか？この操作は取り消せません。';
  }

  @override
  String get darkTheme => 'ダーク';

  @override
  String get delete => '削除';

  @override
  String get discard => '破棄';

  @override
  String get editor => 'エディター';

  @override
  String get file => 'ファイル';

  @override
  String get fileHistory => 'ファイル履歴';

  @override
  String get folder => 'フォルダー';

  @override
  String get insert => '挿入';

  @override
  String get keyboardShortcuts => 'キーボードショートカット';

  @override
  String get commandUnavailableInContext => '現在のエディターのコンテキストでは利用できません';

  @override
  String get lightTheme => 'ライト';

  @override
  String get mainMenu => 'メインメニュー';

  @override
  String get fullScreen => '全画面';

  @override
  String get markdown => 'Markdown';

  @override
  String get newResource => '新規作成';

  @override
  String get open => '開く';

  @override
  String get openInFiles => 'ファイルで開く';

  @override
  String get pathActions => 'パスの操作';

  @override
  String get outline => 'アウトライン';

  @override
  String get overwrite => '上書き';

  @override
  String get paste => '貼り付け';

  @override
  String get reading => '閲覧';

  @override
  String get removeFromRecent => '最近使った項目から削除';

  @override
  String get recent => '最近使った項目';

  @override
  String get redo => 'やり直し';

  @override
  String get save => '保存';

  @override
  String get search => '検索';

  @override
  String get selectAll => 'すべて選択';

  @override
  String get settings => '設定';

  @override
  String get source => 'ソース';

  @override
  String get split => 'デュアル';

  @override
  String get systemTheme => 'システム';

  @override
  String get theme => 'テーマ';

  @override
  String get appLanguage => '言語';

  @override
  String get systemLanguage => 'システム';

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
  String get toggleSidebar => 'サイドバーパネル';

  @override
  String get topLeft => '左上';

  @override
  String get topRight => '右上';

  @override
  String get undo => '元に戻す';

  @override
  String get validate => '検証';

  @override
  String get validation => '検証';

  @override
  String get viewMode => '表示モード';

  @override
  String get welcome => 'ようこそ';

  @override
  String get writerside => 'Writerside';

  @override
  String get xml => 'XML';

  @override
  String get fileTypeMarkdown => 'Markdown';

  @override
  String get fileTypeImages => '画像';

  @override
  String get openMarkdownFile => 'Markdown ファイルを開く';

  @override
  String get markdownFileExtensions => '.md または .markdown';

  @override
  String get openFolderOrWritersideProject => 'フォルダーまたは Writerside プロジェクトを開く';

  @override
  String get markdownFolderOrWritersideProject =>
      'Markdown フォルダーまたは Writerside 互換プロジェクト';

  @override
  String get noOpenFile => '開いているファイルはありません';

  @override
  String get shortcutDeleteTreeItemDescription =>
      '選択したファイル項目を削除するか、選択したトピックを目次から削除';

  @override
  String get shortcutGroupGeneral => '全般';

  @override
  String get home => 'ホーム';

  @override
  String get openMenu => '開くメニュー';

  @override
  String get newNextcloudNote => '新しい Nextcloud ノート';

  @override
  String get shortcutNewDocument => '新規作成メニュー';

  @override
  String get shortcutNewDocumentDescription => 'リソースを作成するメニューを表示';

  @override
  String get shortcutOpenDescription => 'リソースを開くメニューを表示';

  @override
  String get shortcutSaveDescription => '現在のドキュメントを保存';

  @override
  String get shortcutSearchDescription => '現在のワークスペースを検索';

  @override
  String get shortcutKeyboardShortcutsDescription => 'アプリケーションのキーボードショートカットを設定';

  @override
  String get shortcutSyntaxReferenceDescription => '構文リファレンスを開く';

  @override
  String get shortcutSettingsDescription => 'BusyMark の設定を開く';

  @override
  String get shortcutNextTab => '次のタブ';

  @override
  String get shortcutNextTabDescription => '次に開いているタブへ移動';

  @override
  String get shortcutPreviousTab => '前のタブ';

  @override
  String get shortcutPreviousTabDescription => '前に開いているタブへ移動';

  @override
  String get shortcutCloseTab => 'タブを閉じる';

  @override
  String get shortcutCloseTabDescription => 'アクティブなタブを閉じる';

  @override
  String get shortcutCloseAllTabs => 'すべてのタブを閉じる';

  @override
  String get shortcutCloseAllTabsDescription => '開いているすべてのタブを閉じる';

  @override
  String get shortcutGroupTextEditing => 'テキスト編集';

  @override
  String get shortcutSelectAllDescription =>
      'ソースモードではすべてのテキストを選択し、エディターモードでは 2 回押すとすべてのブロックを選択';

  @override
  String get shortcutCutDescription => '選択したテキストを切り取り';

  @override
  String get shortcutCopyDescription => '選択したテキストをコピー';

  @override
  String get shortcutPasteDescription => 'クリップボードから貼り付け';

  @override
  String get shortcutPastePlainTextDescription => '書式なしのクリップボードテキストを貼り付け';

  @override
  String get shortcutUndoDescription => '直前の編集を元に戻す';

  @override
  String get shortcutRedoDescription => '直前に元に戻した編集をやり直す';

  @override
  String get shortcutInsertIndentation => 'インデントを挿入';

  @override
  String get shortcutInsertIndentationDescription => 'カーソル位置にインデントを挿入';

  @override
  String get shortcutOutdentSource => 'ソースのインデントを減らす';

  @override
  String get shortcutOutdentSourceDescription => 'ソースモードでインデントを 1 レベル減らす';

  @override
  String get shortcutEscape => '検索を閉じるか、ブロックの選択を解除';

  @override
  String get shortcutEscapeDescription => 'ワークスペース検索を閉じるか、エディターモードでブロックの選択を解除';

  @override
  String get shortcutGroupFormatting => '書式設定';

  @override
  String get shortcutBoldDescription => '選択したテキストの太字を切り替え';

  @override
  String get shortcutItalicDescription => '選択したテキストの斜体を切り替え';

  @override
  String get shortcutUnderlineDescription => '選択したテキストの下線を切り替え';

  @override
  String get shortcutLinkDescription => 'リンクを挿入または編集';

  @override
  String get shortcutInlineCodeDescription => '選択したテキストのインラインコードを切り替え';

  @override
  String get shortcutStrikethroughDescription => '選択したテキストの取り消し線を切り替え';

  @override
  String get shortcutGroupBlocks => 'ブロック';

  @override
  String get shortcutParagraphDescription => '現在のブロックを段落に設定';

  @override
  String get shortcutHeading1Description => '現在のブロックを見出し 1 に設定';

  @override
  String get shortcutHeading2Description => '現在のブロックを見出し 2 に設定';

  @override
  String get shortcutHeading3Description => '現在のブロックを見出し 3 に設定';

  @override
  String get shortcutHeading4Description => '現在のブロックを見出し 4 に設定';

  @override
  String get shortcutHeading5Description => '現在のブロックを見出し 5 に設定';

  @override
  String get shortcutHeading6Description => '現在のブロックを見出し 6 に設定';

  @override
  String get shortcutGroupLists => 'リスト';

  @override
  String get numberedList => '番号付きリスト';

  @override
  String get shortcutNumberedListDescription => '番号付きリストの書式を切り替え';

  @override
  String get bulletedList => '箇条書きリスト';

  @override
  String get shortcutBulletedListDescription => '箇条書きリストの書式を切り替え';

  @override
  String get checklist => 'チェックリスト';

  @override
  String get shortcutChecklistDescription => 'チェックリストの書式を切り替え';

  @override
  String get shortcutGroupSidebar => 'サイドバー';

  @override
  String get contentViewMenu => 'コンテンツ表示';

  @override
  String get sidebarViewMenu => 'サイドバー表示';

  @override
  String get createMarkdownFile => 'Markdown ファイルを作成';

  @override
  String get createMarkdownFileDescription => '未保存のローカル Markdown ドキュメントの作成を開始';

  @override
  String get createWritersideProject => 'Writerside プロジェクトを作成';

  @override
  String get createWritersideProjectDescription =>
      'ローカルの Writerside 互換プロジェクトの作成を開始';

  @override
  String get defaultProjectName => 'ドキュメント';

  @override
  String get defaultInstanceName => 'ユーザーガイド';

  @override
  String get defaultStartTopicTitle => 'はじめに';

  @override
  String get projectName => 'プロジェクト名';

  @override
  String get directoryName => 'ディレクトリ名';

  @override
  String get instanceName => 'インスタンス名';

  @override
  String get instanceId => 'インスタンス ID';

  @override
  String get startTopicTitle => '開始トピックのタイトル';

  @override
  String get location => '場所';

  @override
  String get projectNameRequired => 'プロジェクト名は必須です。';

  @override
  String get directoryNameRequired => 'ディレクトリ名は必須です。';

  @override
  String get useSingleSafeDirectoryName => '安全な単一のディレクトリ名を使用してください。';

  @override
  String get useLowercaseIdentifier =>
      '小文字、数字、アンダースコア、ハイフンのみを含む小文字の識別子を使用してください。';

  @override
  String get startTopicTitleRequired => '開始トピックのタイトルは必須です。';

  @override
  String get createWritersideProjectFailed => 'Writerside プロジェクトを作成できませんでした。';

  @override
  String get settingsTitle => 'BusyMark の設定';

  @override
  String get autoSave => '自動保存';

  @override
  String get autoSaveDescription => '短時間操作がないときにファイルの変更を自動保存';

  @override
  String get wordWrap => '折り返し';

  @override
  String get wordWrapDescription => '長い行を横方向にスクロールせず、エディターの幅に合わせて折り返します。';

  @override
  String get editorFontSize => 'エディターのフォントサイズ';

  @override
  String get validateOnEdit => '編集時に検証';

  @override
  String get clearRecentWorkspaces => '最近の履歴を消去';

  @override
  String get editingButtonsPosition => '編集ボタンの位置';

  @override
  String get editingButtonsPositionDescription =>
      'フローティング WYSIWYG 編集ボタンを表示する位置を選択';

  @override
  String get editingButtonsDirection => '編集ボタンの方向';

  @override
  String get editingButtonsDirectionDescription =>
      'フローティング WYSIWYG 編集ボタンを水平または垂直に配置するか選択';

  @override
  String get horizontal => '水平';

  @override
  String get vertical => '垂直';

  @override
  String get privacy => 'プライバシー';

  @override
  String get allowRemoteImages => 'リモート画像を読み込む';

  @override
  String get allowRemoteImagesDescription =>
      'Markdown のプレビューとエディターで http および https URL の画像を読み込めるようにする';

  @override
  String get clearRemoteImagePermissions => 'ワークスペースの画像の許可を消去';

  @override
  String get clearRemoteImagePermissionsDescription =>
      'すべてのワークスペースのリモート画像の許可を消去します。';

  @override
  String get clearGitWorkspaceTrust => '信頼済み Git ワークスペースを消去';

  @override
  String get clearGitWorkspaceTrustDescription =>
      '以前信頼したワークスペースで Git 機能を有効にする前に確認する';

  @override
  String get settingsEditingButtonsSectionTitle => '編集ボタン';

  @override
  String get spellingDictionaries => 'スペルチェック辞書';

  @override
  String get spellingDictionariesDescription => 'スペルチェック辞書をインストールして管理';

  @override
  String get settingsDictionariesSectionTitle => '辞書';

  @override
  String get availableSpellingDictionaries => '利用可能な辞書';

  @override
  String get customSpellingDictionaries => 'カスタム辞書';

  @override
  String get spellingDictionaryProblems => '辞書の問題';

  @override
  String get settingsWindowSectionTitle => 'ウィンドウ';

  @override
  String get settingsReopenWorkspaceOnStartupTitle => '起動時に前回のワークスペースを再び開く';

  @override
  String get settingsReopenWorkspaceOnStartupDescription =>
      'BusyMark の起動時に前回のセッションのワークスペースとタブを開く';

  @override
  String get settingsConfirmCloseWithUnsavedChangesTitle =>
      '未保存の変更がある場合は閉じる前に確認';

  @override
  String get settingsConfirmCloseWithUnsavedChangesDescription =>
      'ドキュメントに未保存の変更がある場合、BusyMark を閉じる前に確認する';

  @override
  String get closeUnsavedChangesTitle => '未保存の変更';

  @override
  String get closeUnsavedChangesSingleMessage =>
      'このドキュメントには未保存の変更があります。BusyMark を閉じる前に変更を保存しますか？';

  @override
  String closeUnsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未保存の変更があるドキュメントが $count 件あります。BusyMark を閉じる前に変更を保存しますか？',
      one: '未保存の変更があるドキュメントが 1 件あります。BusyMark を閉じる前に変更を保存しますか？',
      zero: 'BusyMark を閉じる前に変更を保存しますか？',
    );
    return '$_temp0';
  }

  @override
  String get closeUnsavedChangesCancel => 'キャンセル';

  @override
  String get closeUnsavedChangesDiscard => '破棄';

  @override
  String get closeUnsavedChangesSave => '保存';

  @override
  String get currentFile => '現在のファイル';

  @override
  String get unsavedChanges => '未保存の変更';

  @override
  String unsavedChangesMessage(String fileName) {
    return '$fileName に未保存の変更があります。続行する前に保存しますか？';
  }

  @override
  String unsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未保存の変更があるドキュメントが $count 件あります。続行する前に保存しますか？',
      one: '未保存の変更があるドキュメントが 1 件あります。続行する前に保存しますか？',
    );
    return '$_temp0';
  }

  @override
  String get fileChangedOnDisk => 'ディスク上でファイルが変更されました';

  @override
  String get fileChangedOnDiskMessage => 'このファイルは開いた後にディスク上で変更されています。上書きしますか？';

  @override
  String get untitledMarkdownFileName => '無題.md';

  @override
  String get unorderedList => '箇条書きリスト';

  @override
  String get orderedList => '番号付きリスト';

  @override
  String get taskList => 'タスクリスト';

  @override
  String get toggleTaskChecked => 'タスクの完了状態を切り替え';

  @override
  String get indentListItem => 'リスト項目をインデント';

  @override
  String get outdentListItem => 'リスト項目のインデントを減らす';

  @override
  String get blockquote => '引用ブロック';

  @override
  String get codeBlock => 'コードブロック';

  @override
  String get codeBlockLanguage => 'コードブロックの言語';

  @override
  String get image => '画像';

  @override
  String get video => '動画';

  @override
  String get openVideo => '動画を再生';

  @override
  String get pauseVideo => '動画を一時停止';

  @override
  String get videoUnavailable => '動画を利用できません';

  @override
  String get videoPreview => '動画のプレビュー';

  @override
  String get diagnosticWritersideVideoMissingSource => '動画に src 属性がありません。';

  @override
  String diagnosticWritersideVideoUnsupportedSource(String source) {
    return 'サポートされていない動画ソース：$source';
  }

  @override
  String diagnosticWritersideVideoMissingFile(String source) {
    return '動画ファイルが存在しません：$source';
  }

  @override
  String diagnosticWritersideVideoMissingPreview(String preview) {
    return '動画のプレビュー画像が存在しません：$preview';
  }

  @override
  String get inlineImage => 'インライン画像';

  @override
  String get table => '表';

  @override
  String get htmlBlock => 'HTML ブロック';

  @override
  String get htmlContentDefault => 'HTML コンテンツ';

  @override
  String get shortcutHtmlBlockDescription => 'HTML ブロックを挿入または編集';

  @override
  String get renderedHtml => 'レンダリングされた HTML';

  @override
  String get editHtml => 'HTML を編集';

  @override
  String get htmlSource => 'HTML ソース';

  @override
  String get thematicBreak => '水平線';

  @override
  String get bold => '太字';

  @override
  String get italic => '斜体';

  @override
  String get underline => '下線';

  @override
  String get strikethrough => '取り消し線';

  @override
  String get inlineCode => 'インラインコード';

  @override
  String get link => 'リンク';

  @override
  String get hardLineBreak => '強制改行';

  @override
  String get insertBlankLine => '空行を挿入';

  @override
  String get textStyle => 'テキストスタイル';

  @override
  String get paragraph => '段落';

  @override
  String get heading1 => '見出し 1';

  @override
  String get heading2 => '見出し 2';

  @override
  String get heading3 => '見出し 3';

  @override
  String get heading4 => '見出し 4';

  @override
  String get heading5 => '見出し 5';

  @override
  String get heading6 => '見出し 6';

  @override
  String headingLevelAbbreviation(int level) {
    return 'H$level';
  }

  @override
  String get deleteTable => '表を削除';

  @override
  String tableColumnNumber(int columnNumber) {
    return '列 $columnNumber';
  }

  @override
  String get insertColumnLeft => '左に列を挿入';

  @override
  String get insertColumnRight => '右に列を挿入';

  @override
  String get deleteColumn => '列を削除';

  @override
  String get tableAlignmentUnspecified => '配置：未指定';

  @override
  String get tableAlignmentLeft => '配置：左';

  @override
  String get tableAlignmentCenter => '配置：中央';

  @override
  String get tableAlignmentRight => '配置：右';

  @override
  String tableRowNumber(int rowNumber) {
    return '行 $rowNumber';
  }

  @override
  String get insertRowAbove => '上に行を挿入';

  @override
  String get insertRowBelow => '下に行を挿入';

  @override
  String get deleteRow => '行を削除';

  @override
  String get tableHeaderHint => 'ヘッダー';

  @override
  String get tableCellHint => 'セル';

  @override
  String get language => '言語';

  @override
  String get hideEditingButtons => '編集ボタンを非表示';

  @override
  String get showEditingButtons => '編集ボタンを表示';

  @override
  String get altText => '代替テキスト';

  @override
  String get editorPlaceholderText => 'テキスト';

  @override
  String get editorPlaceholderCode => 'コード';

  @override
  String get editorPlaceholderAltText => '代替テキスト';

  @override
  String get describeTheImage => '画像を説明';

  @override
  String get columns => '列';

  @override
  String get rows => '行';

  @override
  String tableHeaderNumber(int columnNumber) {
    return 'ヘッダー $columnNumber';
  }

  @override
  String get tableCellDefault => 'セル';

  @override
  String get noImageSource => '画像ソースがありません';

  @override
  String get remoteImageBlocked => 'リモート画像がブロックされています';

  @override
  String get remoteImageBlockedTooltip =>
      'リモート画像をブロックしました。クリックして読み込みオプションを表示します。';

  @override
  String get remoteImagesBlockedTitle => 'リモート画像がブロックされています';

  @override
  String get remoteImagesBlockedMessage =>
      'このドキュメントはインターネット上の画像を参照しています。読み込むと、画像ホストにネットワーク情報が公開される可能性があります。';

  @override
  String get loadThisRemoteImage => 'この画像を読み込む';

  @override
  String get remoteImageMoreOptions => 'その他のオプション…';

  @override
  String get remoteImageMoreOptionsTitle => 'リモート画像の許可';

  @override
  String get loadRemoteImagesInDocument => 'この文書の画像を読み込む';

  @override
  String get remoteImageUntilClose => 'この文書を閉じるまで有効です。';

  @override
  String remoteImageWorkspacePermissionDetail(String workspace) {
    return 'プライバシー設定でワークスペースの許可を消去するまで、$workspace のリモート画像を許可します。';
  }

  @override
  String get remoteImageGlobalPermissionDetail =>
      'プライバシー設定でこのオプションをオフにするまで、BusyMark 全体でリモート画像を許可します。';

  @override
  String get remoteImageGlobalSettingsDetail =>
      'BusyMark 全体でリモート画像を許可します。ワークスペースの許可は個別に管理されます。';

  @override
  String get loadRemoteImagesForWorkspace => 'このワークスペースでは常に許可する';

  @override
  String get alwaysLoadRemoteImages => '常にリモート画像を読み込む';

  @override
  String get hideSidebar => 'サイドバーを隠す';

  @override
  String get showSidebar => 'サイドバーを表示';

  @override
  String get showPreview => 'プレビューを表示';

  @override
  String get hidePreview => 'プレビューを非表示';

  @override
  String get workspaceKindUnsavedMarkdown => '未保存の Markdown ファイル';

  @override
  String get workspaceKindSingleMarkdown => '単一の Markdown ファイル';

  @override
  String get workspaceKindMarkdownFolder => 'Markdown フォルダー';

  @override
  String get workspaceKindWritersideModule => 'Writerside モジュール';

  @override
  String get problems => '問題';

  @override
  String diagnosticCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '診断情報 $count 件',
      one: '診断情報 1 件',
      zero: '診断情報はありません',
    );
    return '$_temp0';
  }

  @override
  String get files => 'ファイル';

  @override
  String get toc => '目次';

  @override
  String get tocActions => '目次の操作';

  @override
  String get markdownUnsaved => 'Markdown - 未保存';

  @override
  String workspaceDetail(String kind, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ファイル $count 件',
      one: 'ファイル 1 件',
    );
    return '$kind - $_temp0';
  }

  @override
  String get noFiles => 'ファイルはありません';

  @override
  String get newFile => '新しいファイル';

  @override
  String get noWritersideToc => 'Writerside の目次はありません';

  @override
  String get tocSection => '目次セクション';

  @override
  String get newTopic => '新しいトピック';

  @override
  String get newChildTopic => '新しい子トピック';

  @override
  String get newSiblingTopic => '新しいトピック';

  @override
  String get renameTopicFile => 'トピックファイルの名前を変更';

  @override
  String get topicPlacement => '目次内の位置';

  @override
  String get tocRoot => '目次のルート';

  @override
  String get afterSelectedTopic => '選択したトピックの後';

  @override
  String get insideSelectedTopic => '選択したトピック内';

  @override
  String get pasteAfterTopic => '後に貼り付け';

  @override
  String get pasteAsChildTopic => '子として貼り付け';

  @override
  String get removeFromToc => '目次から削除';

  @override
  String get confirmRemoveFromTocTitle => '目次から削除しますか？';

  @override
  String confirmRemoveFromTocMessage(String name) {
    return '$name をこの目次から削除しますか？トピックファイルは保持されます。';
  }

  @override
  String get confirmDeleteTopicTitle => 'トピックファイルを削除しますか？';

  @override
  String confirmDeleteTopicMessage(String name) {
    return '$name を削除し、すべての目次から削除しますか？この操作は取り消せません。';
  }

  @override
  String get safeDeleteTopicFile => 'トピックファイルを安全に削除…';

  @override
  String get removeTocElement => '目次要素を削除';

  @override
  String get removeTocElements => '目次要素を削除';

  @override
  String get reviewUsages => '使用箇所を確認';

  @override
  String get deleteTopicFile => 'トピックファイルを削除';

  @override
  String get removeAction => '削除';

  @override
  String topicRemovalSummary(String topic) {
    return '目次要素「$topic」を削除しますか？目次に関連付けられたソースファイルは削除されません。';
  }

  @override
  String safeDeleteTopicSummary(String topic) {
    return '「$topic」を削除し、この Writerside プロジェクト全体の参照を安全に更新します。';
  }

  @override
  String childTopicsPromoted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '子トピック $count 件を 1 レベル上へ移動します。',
      one: '子トピック 1 件を 1 レベル上へ移動します。',
    );
    return '$_temp0';
  }

  @override
  String get topicIsHomePageRemovalWarning =>
      'このトピックはこのインスタンスのホームページです。目次から削除する前に、別のホームページを選択してください。';

  @override
  String get newHomePage => '新しいホームページ';

  @override
  String get chooseHomePage => 'ホームページを選択';

  @override
  String get noHomePageReplacement =>
      'ホームページを削除する前に、このインスタンスに別の適切なトピックを追加またはリンクしてください。';

  @override
  String get topicIsStartPageRemovalWarning =>
      'このトピックはインスタンスのホームページです。ソースファイルを削除する前に、別のホームページを設定してください。';

  @override
  String topicUsagesCount(int count) {
    return '$count 件の使用箇所が見つかりました。';
  }

  @override
  String get noBreakingTopicUsages => 'リンク切れになる参照は見つかりませんでした。';

  @override
  String get topicUsagesFound => 'BusyMark はこのトピックへの次の参照を見つけました。';

  @override
  String get topicUsageTocElements => '目次要素';

  @override
  String get topicUsageStartPages => 'ホームページ';

  @override
  String get topicUsageTopicLinks => 'トピックリンク';

  @override
  String get topicUsageIncludes => 'インクルード';

  @override
  String usageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '使用箇所 $count 件',
      one: '使用箇所 1 件',
    );
    return '$_temp0';
  }

  @override
  String get refactoringOptions => 'リファクタリングのオプション';

  @override
  String get updateUsagesAutomatically => '使用箇所を自動的に更新';

  @override
  String get updateUsagesAutomaticallyDescription =>
      '目次の参照とインクルードを削除し、リンクテキストを保持';

  @override
  String get manualUsageUpdatesRequired => 'このリファクタリングの前に手動で変更が必要な使用箇所があります。';

  @override
  String get setRedirectTo => 'リダイレクト先を設定：';

  @override
  String get noRedirectDescription => '以前公開されたページをリダイレクトしない';

  @override
  String get redirectTarget => 'リダイレクト先';

  @override
  String get remainingUsagesBlockRemoval =>
      '続行する前に残りの使用箇所を確認して更新するか、利用可能な場合は自動更新を有効にしてください。';

  @override
  String usagesOfTopic(String topic) {
    return '$topic の使用箇所';
  }

  @override
  String get noUsagesFound => '使用箇所は見つかりませんでした';

  @override
  String get outsideSelectedInstance => '選択したインスタンスの外部';

  @override
  String get doRefactor => 'リファクタリングを実行';

  @override
  String get preview => 'プレビュー';

  @override
  String get topicRenamePreviewTitle => '名前変更のプレビュー';

  @override
  String topicRenamePathChange(String oldPath, String newPath) {
    return 'パス: $oldPath → $newPath';
  }

  @override
  String topicRenameIdChange(String oldId, String newId) {
    return 'トピック ID: $oldId → $newId';
  }

  @override
  String topicRenameUrlChange(String instance, String oldName, String newName) {
    return 'インスタンス $instance: $oldName → $newName';
  }

  @override
  String get topicRenameAffectedFiles => '影響を受けるファイル';

  @override
  String get orphanTopicTitle => 'トピックファイルは使用されていません';

  @override
  String get keepTopicFile => 'トピックファイルを保持';

  @override
  String orphanTopicMessage(String topic) {
    return '「$topic」はこの Writerside プロジェクト内で使用されていません。ファイルを削除するか、別のインスタンスで使用するために保持してください。';
  }

  @override
  String get defaultNewTopicTitle => '新しいトピック';

  @override
  String get topicTitle => 'トピックのタイトル';

  @override
  String get fileName => 'ファイル名';

  @override
  String get topicTitleRequired => 'トピックのタイトルは必須です。';

  @override
  String get fileNameRequired => 'ファイル名は必須です。';

  @override
  String get rename => '名前を変更';

  @override
  String get confirmDeleteFileTitle => 'ファイルを削除しますか？';

  @override
  String get confirmDeleteFolderTitle => 'フォルダーを削除しますか？';

  @override
  String confirmDeleteFileMessage(String name) {
    return '$name を削除しますか？この操作は取り消せません。';
  }

  @override
  String confirmDeleteFolderMessage(String name) {
    return '$name と、その中のすべてのファイルを削除しますか？この操作は取り消せません。';
  }

  @override
  String get useSingleSafeFileName => '安全な単一のファイル名を使用してください。';

  @override
  String useExpectedExtension(String extension) {
    return '選択した形式の拡張子 $extension を使用してください。';
  }

  @override
  String get useIdentifierCharacters =>
      '拡張子の前には、文字、数字、アンダースコア、ハイフンのみを使用してください。';

  @override
  String get topicIdAlreadyExists => 'トピック ID はすでに存在します。';

  @override
  String get createWritersideTopicFailed => 'Writerside トピックを作成できませんでした。';

  @override
  String get noOutline => 'アウトラインはありません';

  @override
  String expandKind(String kind) {
    return '$kind を展開';
  }

  @override
  String collapseKind(String kind) {
    return '$kind を折りたたむ';
  }

  @override
  String get foldKindSection => 'セクション';

  @override
  String get foldKindList => 'リスト';

  @override
  String get foldKindQuote => '引用';

  @override
  String get foldKindTag => 'タグ';

  @override
  String get sourceSearchPreviousMatch => '前の一致';

  @override
  String get sourceSearchNextMatch => '次の一致';

  @override
  String get sourceSearchReplacement => '置換後';

  @override
  String get sourceSearchReplaceCurrent => '現在の一致を置換';

  @override
  String get sourceSearchReplaceAndFindNext => '置換して次を検索';

  @override
  String get sourceSearchReplaceAll => 'すべて置換';

  @override
  String get workspaceReplace => 'ワークスペースで置換';

  @override
  String get reviewReplacements => '置換内容を確認';

  @override
  String get applyReplacements => '置換を適用';

  @override
  String get skippedFiles => 'スキップしたファイル';

  @override
  String get workspaceReplaceDirtyBuffer => '未保存のエディター内容';

  @override
  String get workspaceReplaceDiskContent => 'ディスク上の保存済み内容';

  @override
  String selectFileMatches(int count) {
    return '$count 件の一致をすべて選択';
  }

  @override
  String workspaceReplaceApplied(int matches, int files, int skipped) {
    return '$files 個のファイルで $matches 件の一致を置換しました。$skipped 件をスキップしました。';
  }

  @override
  String documentFormatWithFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · 末尾に改行あり';
  }

  @override
  String documentFormatWithoutFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · 末尾に改行なし';
  }

  @override
  String get normalizeLineEndings => '行末を正規化';

  @override
  String get mixedLineEndingsSavePrompt => 'このドキュメントには混在した行末があります。形式を選択してください。';

  @override
  String workspaceReplaceMixedLineEndings(String fileName) {
    return '$fileName には混在した行末があります。置換前に使用する形式を選択してください。';
  }

  @override
  String get workspaceReplaceIssueOversized => 'サイズが大きすぎるファイルをスキップしました。';

  @override
  String get workspaceReplaceIssueUnreadable => '読み取れないファイルをスキップしました。';

  @override
  String get workspaceReplaceIssueInvalidUtf8 => '有効な UTF-8 ではないファイルをスキップしました。';

  @override
  String get workspaceReplaceIssueTruncated => '置換プレビューは途中で切り詰められました。';

  @override
  String get workspaceReplaceIssueFileChanged => 'プレビュー後に変更されたファイルをスキップしました。';

  @override
  String get workspaceReplaceIssueBufferChanged =>
      'プレビュー後に変更されたエディターバッファーをスキップしました。';

  @override
  String get workspaceReplaceIssueNormalizationRequired =>
      '置換前に LF または CRLF の正規化を選択してください。';

  @override
  String get workspaceReplaceIssuePartialConflict =>
      'ファイルが同時に変更されたため、ロールバックを停止しました。一部の置換が残っている可能性があります。置き換えられた内容は下記のパスに保存されています。';

  @override
  String get workspaceReplaceIssueApplyFailed =>
      '確認済みの置換をコミットできませんでした。ファイルは変更されていません。';

  @override
  String externalChangesTitle(String fileName) {
    return '外部変更 — $fileName';
  }

  @override
  String get externalFileDeleted => 'このファイルはディスク上で削除されました。';

  @override
  String get externalFileChanged => '未保存の編集を行っている間に、このファイルがディスク上で変更されました。';

  @override
  String recoveredDocumentReview(String fileName) {
    return '$fileName の未保存の内容を復元しました。確認してから保存、名前を付けて保存、または破棄してください。';
  }

  @override
  String get compare => '比較';

  @override
  String get reloadFromDisk => 'ディスクから再読み込み';

  @override
  String get keepMine => '自分の変更を保持';

  @override
  String get saveAs => '名前を付けて保存';

  @override
  String get workspaceSearchIncomplete =>
      '一部の結果のみ表示しています。さらに表示するか、検索を絞り込んでください。';

  @override
  String get workspaceSearchShowMore => 'さらに結果を表示';

  @override
  String get workspaceSearchSkippedFiles =>
      '検索は未完了です。次のファイルは 1 MiB を超えているか、読み取れませんでした:';

  @override
  String get sourceLargeFileFeaturesPaused => '大きなファイル：ハイライトと折りたたみを一時停止しています';

  @override
  String get nothingToRead => '読み取るものはありません';

  @override
  String get admonition => '注記';

  @override
  String get quote => '引用';

  @override
  String get note => '注記';

  @override
  String get tip => 'ヒント';

  @override
  String get warning => '警告';

  @override
  String get tabs => 'タブ';

  @override
  String get tab => 'タブ';

  @override
  String get procedure => '手順';

  @override
  String get step => 'ステップ';

  @override
  String get topic => 'トピック';

  @override
  String get chapter => '章';

  @override
  String couldNotOpenTarget(String target) {
    return '$target を開けませんでした';
  }

  @override
  String linkTargetNotFound(String targetPath) {
    return 'リンク先が見つかりません：$targetPath';
  }

  @override
  String get cannotOpenFileTypeInEditor => 'このファイル形式はエディターで開けません';

  @override
  String anchorNotFound(String anchor) {
    return 'アンカーが見つかりません：$anchor';
  }

  @override
  String get noProblemsFound => '問題は見つかりませんでした';

  @override
  String get noResults => '結果はありません';

  @override
  String searchResultLine(String relativePath, int lineNumber) {
    return '$relativePath - $lineNumber 行目';
  }

  @override
  String get untitledResult => '無題の結果';

  @override
  String get documentKindMarkdownFile => 'Markdown ファイル';

  @override
  String get documentKindWritersideMarkdownTopic => 'Writerside Markdown トピック';

  @override
  String get documentKindWritersideXmlTopic => 'Writerside XML トピック';

  @override
  String get documentKindWritersideTree => 'Writerside ツリー';

  @override
  String get documentKindConfigurationFile => '構成ファイル';

  @override
  String get documentKindVariablesFile => '変数ファイル';

  @override
  String get documentKindCategoriesFile => 'カテゴリファイル';

  @override
  String get documentKindResourceFile => 'リソースファイル';

  @override
  String workspaceErrorRecentWorkspaceUpdateFailed(String error) {
    return '最近使った項目を更新できませんでした: $error。';
  }

  @override
  String workspaceErrorOpenFailed(String error) {
    return '開くことができませんでした：$error';
  }

  @override
  String workspaceErrorCreateWritersideProjectFailed(String error) {
    return 'Writerside プロジェクトを作成できませんでした：$error';
  }

  @override
  String workspaceErrorCreateWritersideTopicFailed(String error) {
    return 'Writerside トピックを作成できませんでした：$error';
  }

  @override
  String workspaceErrorCouldNotOpenFile(String error) {
    return 'ファイルを開けませんでした：$error';
  }

  @override
  String get workspaceErrorChooseWhereToSaveMarkdown =>
      'この Markdown ファイルの保存場所を選択してください。';

  @override
  String get workspaceErrorSaveBlockedFileChangedOnDisk =>
      '保存できません：ファイルがディスク上で変更されました。';

  @override
  String workspaceErrorSaveFailed(String error) {
    return '保存に失敗しました：$error';
  }

  @override
  String workspaceErrorFileOperationFailed(String error) {
    return 'ファイル操作に失敗しました：$error';
  }

  @override
  String workspaceErrorValidationFailed(String error) {
    return '検証に失敗しました：$error';
  }

  @override
  String workspaceRecoveryRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未保存のドキュメント $count 件を復元しました。保存または破棄する前にそれぞれ確認してください。',
      one: '未保存のドキュメント 1 件を復元しました。保存または破棄する前に確認してください。',
    );
    return '$_temp0';
  }

  @override
  String get workspaceRecoveryWriteFailed =>
      '復元用データを保存できませんでした。BusyMark が予期せず終了すると、最近の変更が失われる可能性があります。';

  @override
  String get workspaceRecoveryRetry => '再試行';

  @override
  String workspaceRecoveryDamaged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '破損した復元レコード $count 件を復元できませんでした。有効な復元レコードは引き続き利用できます。',
      one: '破損した復元レコード 1 件を復元できませんでした。元の復元ファイルは確認用に保持されています。',
    );
    return '$_temp0';
  }

  @override
  String errorPathDoesNotExist(String path) {
    return 'パスが存在しません：$path';
  }

  @override
  String errorTargetDirectoryNotEmpty(String path) {
    return '対象ディレクトリはすでに存在し、空ではありません：$path';
  }

  @override
  String errorTargetPathNotDirectory(String path) {
    return '対象パスはすでに存在しますが、ディレクトリではありません：$path';
  }

  @override
  String errorGeneratedFileAlreadyExists(String path) {
    return '生成されたファイルはすでに存在します：$path';
  }

  @override
  String get errorParentDirectoryRequired => '親ディレクトリは必須です。';

  @override
  String errorParentDirectoryMissing(String path) {
    return '親ディレクトリが存在しません：$path';
  }

  @override
  String errorDirectoryMissing(String path) {
    return 'ディレクトリが存在しません：$path';
  }

  @override
  String errorPathAlreadyExists(String path) {
    return 'パスはすでに存在します：$path';
  }

  @override
  String get errorFileNameRequired => 'ファイル名は必須です。';

  @override
  String get errorFileNameUnsafe => 'ファイル名は安全な単一のパスセグメントである必要があります。';

  @override
  String get errorFileOperationInvalidTarget => 'フォルダーをその中へ移動することはできません。';

  @override
  String get errorFileOperationOutsideRoot => 'ファイル操作はワークスペース内で行う必要があります。';

  @override
  String get errorFileOperationRoot => 'ファイルツリーからワークスペースのルートを変更することはできません。';

  @override
  String get errorProjectNameRequired => 'プロジェクト名は必須です。';

  @override
  String get errorDirectoryNameRequired => 'ディレクトリ名は必須です。';

  @override
  String get errorDirectoryNameUnsafe => 'ディレクトリ名は安全な単一のパスセグメントである必要があります。';

  @override
  String get errorInstanceIdInvalid =>
      'インスタンス ID は小文字で始まり、小文字、数字、アンダースコア、ハイフンのみを含む必要があります。';

  @override
  String get errorTopicFileInvalid =>
      'トピックファイル名は、パス区切り文字を含まない Markdown ファイル名である必要があります。';

  @override
  String get errorTopicTitleRequired => 'トピックのタイトルは必須です。';

  @override
  String errorWritersideModuleRootMissing(String path) {
    return 'Writerside モジュールのルートが存在しません：$path';
  }

  @override
  String get errorWritersideModuleNotOpen =>
      'トピックを作成するには Writerside モジュールを開く必要があります。';

  @override
  String get errorWritersideInstanceTreeMissing =>
      'Writerside モジュールにインスタンスツリーがありません。';

  @override
  String errorWritersideTreeFileMissing(String path) {
    return 'Writerside ツリーファイルが存在しません：$path';
  }

  @override
  String errorTopicIdAlreadyExists(String topicId) {
    return 'トピック ID「$topicId」はこのヘルプモジュールにすでに存在します。';
  }

  @override
  String errorTopicFileAlreadyExists(String path) {
    return 'トピックファイルはすでに存在します：$path';
  }

  @override
  String errorReferenceTopicMissing(String topic) {
    return '選択したツリーに参照トピックがありません：$topic';
  }

  @override
  String get errorWritersideTocNodeMissing => '選択した目次エントリはすでに存在しません。';

  @override
  String get errorWritersideTocInvalidMove =>
      '目次エントリを自分自身またはその子の中へ移動することはできません。';

  @override
  String errorWritersideStartTopicDelete(String topic) {
    return 'ホームページ $topic は削除できません。先に別のホームページを選択してください。';
  }

  @override
  String get errorWritersideSafeDeleteRequired =>
      'Writerside トピックファイルには「安全な削除」を使用してください。';

  @override
  String get errorWritersideTopicUsageScanFailed =>
      'トピックの使用箇所をスキャンできませんでした。ファイルは変更されていません。';

  @override
  String get errorWritersideTopicUsagesRemain =>
      '一部のトピックの使用箇所には引き続き対応が必要です。続行する前に確認してください。';

  @override
  String get errorWritersideRedirectInvalid =>
      '選択したリダイレクト先は無効になっています。もう一度選択してください。';

  @override
  String errorWritersideRollbackFailed(String paths) {
    return 'トピックの削除を完全にはロールバックできませんでした。続行する前に次のパスを確認してください：$paths';
  }

  @override
  String errorWritersideTopicRenameIncompleteProjectIndex(
    String module,
    String count,
    String paths,
  ) {
    return 'モジュール $module の $count 個のトピックファイルが解析されていないため、名前変更ですべてのプロジェクト参照を安全に更新できません: $paths';
  }

  @override
  String get errorWritersideTopicRenameProjectBuffersDirty =>
      'Writerside プロジェクトファイルに未保存の変更があります。変更を解決して、新しい名前変更プレビューを準備してください。';

  @override
  String get errorWritersideTopicRenameProjectInventoryChanged =>
      'Writerside プロジェクトのモジュール構成が変更されました。リファクタリングの前に新しい名前変更プレビューを準備してください。';

  @override
  String get errorTopicsRootUnsafe => 'トピックのルートは安全な相対ディレクトリである必要があります。';

  @override
  String get errorTopicFileNameUnsafe => 'トピックファイル名は安全な単一のパスセグメントである必要があります。';

  @override
  String errorTopicFileExtensionMismatch(String extension) {
    return 'トピックファイルの拡張子は、選択した形式（$extension）と一致する必要があります。';
  }

  @override
  String get errorTopicFileNameInvalid =>
      'トピックファイル名には、文字、数字、アンダースコア、ハイフンのみを使用できます。';

  @override
  String errorUnknown(String code) {
    return '不明なエラー：$code';
  }

  @override
  String diagnosticWorkspaceFileStatFailed(String error) {
    return 'ファイルのメタデータを読み取れませんでした：$error';
  }

  @override
  String get diagnosticWorkspaceScanSkipped =>
      '大きなワークスペースが検出されました。アプリの応答性を保つため、一部のファイルをスキップしました。';

  @override
  String diagnosticWorkspaceScanInspectFailed(String error) {
    return 'ワークスペース項目を検査できませんでした：$error';
  }

  @override
  String get diagnosticWorkspaceFileTooLarge => 'ファイルがベータ版自動解析の上限を超えています。';

  @override
  String diagnosticWorkspaceFileReadFailed(String error) {
    return 'Markdown ファイルを読み取れませんでした：$error';
  }

  @override
  String get diagnosticMarkdownAttributeMalformed =>
      'Writerside の見出し属性ブロックの形式が正しくありません。';

  @override
  String diagnosticMarkdownHeadingDuplicateId(String id) {
    return '見出し ID「$id」が重複しています。';
  }

  @override
  String get diagnosticWritersideTopicH1ConvertedToChapter =>
      '追加のトップレベル H1 見出しは章として扱われます。';

  @override
  String get diagnosticWritersideMarkdownTopicMissingTitle =>
      'Writerside Markdown トピックに H1 または front matter のタイトルがありません。';

  @override
  String get diagnosticWritersideXmlTopicMissingTitle => 'XML トピックにタイトルがありません。';

  @override
  String diagnosticWritersideTopicFileMissingTitle(String fileName) {
    return 'トピック「$fileName」にタイトルがありません。';
  }

  @override
  String get diagnosticMarkdownFrontMatterMalformed =>
      'front matter が閉じられていません。';

  @override
  String get diagnosticMarkdownRawHtmlUnsafe => '安全でない HTML 要素です。';

  @override
  String diagnosticMarkdownLinkUnresolvedTarget(String targetPath) {
    return 'リンク先が存在しません：$targetPath';
  }

  @override
  String diagnosticMarkdownLinkUnresolvedAnchor(String anchor) {
    return 'アンカー「$anchor」が存在しません。';
  }

  @override
  String diagnosticMarkdownImageMissingAlt(String destination) {
    return '画像「$destination」に代替テキストがありません。';
  }

  @override
  String diagnosticMarkdownImageMissingFile(String destination) {
    return '画像が存在しません：$destination';
  }

  @override
  String diagnosticInvalidXml(String message) {
    return '無効な XML：$message';
  }

  @override
  String get diagnosticWritersideConfigInvalidRoot =>
      'writerside.cfg のルートは <ihp> である必要があります。';

  @override
  String get diagnosticWritersideConfigMissingSnippetsSrc =>
      'snippets 宣言に src がありません。';

  @override
  String get diagnosticWritersideConfigMissingInstanceGroupsSrc =>
      'instance-groups 宣言に src がありません。';

  @override
  String diagnosticWritersideConfigInvalidKeymapsMode(String mode) {
    return 'サポートされていない keymaps モード：$mode';
  }

  @override
  String get diagnosticWritersideConfigMissingInstanceSrc =>
      'instance 宣言に src がありません。';

  @override
  String get diagnosticWritersideConfigMissingInstance =>
      'writerside.cfg にインスタンスが登録されていません。';

  @override
  String get diagnosticWritersideTreeInvalidRoot =>
      '.tree のルートは <instance-profile> である必要があります。';

  @override
  String get diagnosticWritersideTreeMissingId => 'インスタンスプロファイルに id がありません。';

  @override
  String diagnosticWritersideTreeIdMismatch(String id) {
    return 'ツリーファイルの拡張子を除いた名前がインスタンス ID「$id」と一致しません。';
  }

  @override
  String get diagnosticWritersideTreeMissingStartPage =>
      'ライブラリ以外のインスタンスに start-page がありません。';

  @override
  String diagnosticWritersideStartPageMissing(String startPage) {
    return '開始ページ「$startPage」が存在しません。';
  }

  @override
  String diagnosticWritersideTreeDuplicateTopic(String topic) {
    return 'トピック「$topic」がこのインスタンスの目次に複数回登場します。';
  }

  @override
  String get diagnosticWritersideVariableMalformedDeclaration =>
      '変数宣言には名前と値が必要です。';

  @override
  String diagnosticWritersideVariableDuplicateName(String name) {
    return '変数「$name」が複数回宣言されています。';
  }

  @override
  String get diagnosticWritersideCategoryMissingId => 'カテゴリに id がありません。';

  @override
  String diagnosticWritersideCategoryDuplicateId(String id) {
    return 'カテゴリ「$id」が複数回宣言されています。';
  }

  @override
  String diagnosticWritersideCategoryDuplicateOrder(String order) {
    return 'カテゴリの順序「$order」が複数回宣言されています。';
  }

  @override
  String get diagnosticWritersideTopicInvalidRoot =>
      '.topic のルートは <topic> である必要があります。';

  @override
  String get diagnosticWritersideTopicMissingRootId =>
      'XML トピックにルート id がありません。';

  @override
  String diagnosticWritersideTopicRootIdMismatch(String id, String expectedId) {
    return 'XML トピックのルート ID「$id」はファイル名「$expectedId」と一致する必要があります。';
  }

  @override
  String diagnosticWritersideTopicDuplicateElementId(String elementId) {
    return '要素 ID「$elementId」が複数回登場します。';
  }

  @override
  String get diagnosticWritersideTopicAnchorMissingHref => '<a> に href がありません。';

  @override
  String get diagnosticWritersideConfigMissing =>
      'Writerside モードには writerside.cfg が必要です。';

  @override
  String diagnosticWritersideConfigMissingBuildConfigDirectory(
    String relativePath,
  ) {
    return '設定されたビルド構成ディレクトリがありません：$relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingApiSpecificationsDirectory(
    String relativePath,
  ) {
    return '設定された API 仕様ディレクトリがありません：$relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingSnippetsDirectory(
    String relativePath,
  ) {
    return '設定された snippets ディレクトリがありません：$relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingVarsFile(String relativePath) {
    return '設定された変数ファイルがありません：$relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingCategoriesFile(String relativePath) {
    return '設定されたカテゴリファイルがありません：$relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceGroupsFile(
    String relativePath,
  ) {
    return '設定されたインスタンスグループファイルがありません：$relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceTree(String source) {
    return '登録されたインスタンスツリー「$source」が存在しません。';
  }

  @override
  String diagnosticWritersideTopicReadFailed(String error) {
    return 'トピックファイルを読み取れませんでした：$error';
  }

  @override
  String diagnosticWritersideDefaultTopicsDirectoryMissing(
    String relativePath,
  ) {
    return 'デフォルトのトピックディレクトリがありません：$relativePath';
  }

  @override
  String diagnosticWritersideTopicsDirectoryMissing(String relativePath) {
    return '設定されたトピックディレクトリがありません：$relativePath';
  }

  @override
  String diagnosticWritersideImagesDirectoryMissing(String relativePath) {
    return '設定された画像ディレクトリがありません：$relativePath';
  }

  @override
  String diagnosticWritersideTopicDuplicateId(String id) {
    return '要素 ID「$id」が複数回登場します。';
  }

  @override
  String diagnosticWritersideWebFileNameInvalid(
    String instanceId,
    String webFileName,
    String topic,
  ) {
    return 'インスタンス \"$instanceId\" はトピック \"$topic\" に無効な Web ファイル名 \"$webFileName\" を使用しています。';
  }

  @override
  String diagnosticWritersideWebFileNameCollision(
    String instanceId,
    String webFileName,
    String firstTopic,
    String secondTopic,
  ) {
    return 'インスタンス \"$instanceId\" は \"$firstTopic\" と \"$secondTopic\" の両方を \"$webFileName\" として公開します。';
  }

  @override
  String diagnosticWritersideTreeMissingTopic(String topic) {
    return '目次が存在しないトピック「$topic」を参照しています。';
  }

  @override
  String diagnosticWritersideTreeInvalidHref(String href) {
    return '外部 href「$href」が無効です。';
  }

  @override
  String diagnosticWritersideVariableUnresolved(String name) {
    return '変数「%$name%」が宣言されていません。';
  }

  @override
  String diagnosticWritersideTopicLinkUnresolved(String destination) {
    return 'トピックリンク「$destination」を解決できません。';
  }

  @override
  String diagnosticWritersideAnchorUnresolved(
    String anchor,
    String targetName,
  ) {
    return '「$targetName」にアンカー「$anchor」が存在しません。';
  }

  @override
  String get diagnosticWritersideIncludeMissingFrom =>
      '<include> に from がありません。';

  @override
  String diagnosticWritersideIncludeSourceMissing(String from) {
    return 'インクルードソース「$from」が存在しません。';
  }

  @override
  String diagnosticWritersideIncludeElementMissing(
    String elementId,
    String from,
  ) {
    return '「$from」にインクルード要素「$elementId」が存在しません。';
  }

  @override
  String diagnosticWritersideCategoryUnresolved(String ref) {
    return 'seealso カテゴリ「$ref」が宣言されていません。';
  }

  @override
  String diagnosticWritersideTopicAmbiguousReference(String reference) {
    return 'トピック参照「$reference」があいまいです。';
  }

  @override
  String diagnosticUnknown(String code) {
    return '不明な診断情報：$code';
  }

  @override
  String get close => '閉じる';

  @override
  String get git => 'Git';

  @override
  String get gitDiff => 'Git の差分';

  @override
  String get gitShowDiff => '差分を表示';

  @override
  String gitDiffHunkRange(String oldRange, String newRange) {
    return '旧 $oldRange → 新 $newRange';
  }

  @override
  String get gitDiffNoLines => '行はありません';

  @override
  String get gitUnavailableTitle => 'Git を利用できません';

  @override
  String gitUnavailableMessage(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'other':
          'Git をインストールするか、利用可能な Git 実行ファイルを使用するよう BusyMark を設定してください。$reason',
    });
    return '$_temp0';
  }

  @override
  String get gitOperationsRequireTrust => 'Git 操作にはワークスペースの信頼が必要です。';

  @override
  String get gitManageBranches => 'ブランチを管理';

  @override
  String get gitTrustRequiredTitle => 'このワークスペースを信頼して Git を使用しますか？';

  @override
  String get gitTrustRequiredMessage =>
      '信頼していなくても、BusyMark はリポジトリの限定的なメタデータを確認できます。信頼を許可すると、このリポジトリで Git 操作が有効になり、設定されたフック、フィルター、認証情報ヘルパー、署名ツールが実行される場合があります。';

  @override
  String get gitTrustWorkspace => 'ワークスペースを信頼';

  @override
  String get gitNotRepositoryTitle => 'Git リポジトリではありません';

  @override
  String get gitNotRepositoryMessage => 'このワークスペースは Git リポジトリ内にありません。';

  @override
  String get gitInitializeRepository => 'リポジトリを初期化';

  @override
  String get gitDetachedHead => '分離した HEAD';

  @override
  String gitDetachedHeadAt(String commit) {
    return 'HEAD は $commit で分離しています';
  }

  @override
  String get gitNoUpstream => 'アップストリームなし';

  @override
  String gitAheadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未プッシュのコミット $count 件',
      one: '未プッシュのコミット 1 件',
    );
    return '$_temp0';
  }

  @override
  String gitBehindCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'プルが必要なコミット $count 件',
      one: 'プルが必要なコミット 1 件',
    );
    return '$_temp0';
  }

  @override
  String get gitClean => 'クリーン';

  @override
  String get gitConflicts => '競合';

  @override
  String get gitChanges => '変更';

  @override
  String get gitStaged => 'ステージ済み';

  @override
  String get gitUnstaged => '未ステージ';

  @override
  String get gitHistory => '履歴';

  @override
  String get gitBranches => 'ブランチ';

  @override
  String get gitActions => 'Git の操作';

  @override
  String get gitPull => 'Pull';

  @override
  String get gitFetch => 'Fetch';

  @override
  String get gitPush => 'Push';

  @override
  String get gitCommit => 'Commit';

  @override
  String get gitSelectForCommit => 'ファイルをステージ';

  @override
  String get gitRemoveFromCommit => 'ファイルをアンステージ';

  @override
  String get gitDiscard => 'ロールバック';

  @override
  String get gitOpenFile => 'ファイルを開く';

  @override
  String get gitMarkResolved => '解決済みとしてマーク';

  @override
  String get gitUntracked => '未追跡';

  @override
  String get gitCommitMessage => 'コミットメッセージ';

  @override
  String get gitCommitSelectedFiles => '選択したファイル';

  @override
  String get gitCommitNoSelectedFiles => 'コミットする前に、少なくとも 1 つのファイルをステージしてください。';

  @override
  String gitStagedFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ステージ済みファイル $count 件',
      one: 'ステージ済みファイル 1 件',
    );
    return '$_temp0';
  }

  @override
  String get gitOutsideWorkspace => 'ワークスペース外';

  @override
  String get gitCommitMessageRequired => 'コミットメッセージを入力してください。';

  @override
  String get gitCreateBranch => 'ブランチを作成';

  @override
  String get gitNewBranch => '新しいブランチ';

  @override
  String get gitBranchName => 'ブランチ名';

  @override
  String get gitSwitchBranch => '切り替え';

  @override
  String get gitNoChanges => '変更はありません';

  @override
  String get gitNoHistory => '履歴はありません';

  @override
  String get gitNoBranches => 'ブランチはありません';

  @override
  String get gitNoDiff => '表示する差分はありません';

  @override
  String get gitBinaryFile => 'バイナリファイルです。BusyMark はバイナリパッチをレンダリングしません。';

  @override
  String gitBinaryFileInfo(int size) {
    return 'バイナリファイル（$size バイト）です。BusyMark はバイナリパッチをレンダリングしません。';
  }

  @override
  String get gitUnsavedChangesBanner => '保存するまで、未保存のエディターの変更は含まれません。';

  @override
  String get gitConfirmDiscardTitle => 'Git の変更を破棄しますか？';

  @override
  String gitConfirmDiscardTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '選択した追跡対象ファイルのステージ済みおよび未ステージの変更をすべて HEAD に復元します。',
      one: '選択した追跡対象ファイルのステージ済みおよび未ステージの変更をすべて HEAD に復元します。',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardUntracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '選択した未追跡ファイルを削除します。',
      one: '選択した未追跡ファイルを削除します。',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardMixed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Git の状態に応じて、選択したファイルを復元または削除します。',
      one: 'Git の状態に応じて、選択したファイルを復元または削除します。',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmSwitchBranchTitle(String branch) {
    return '$branch に切り替えますか？';
  }

  @override
  String get gitConfirmSwitchBranchMessage =>
      'Git がブランチを切り替えた後、BusyMark はディスクからワークスペースを再読み込みします。';

  @override
  String get gitConfirmPushSetUpstreamTitle => 'アップストリームブランチを設定しますか？';

  @override
  String gitConfirmPushSetUpstreamMessage(String branch) {
    return 'このブランチにはアップストリームがありません。リモートが 1 つだけ設定されている場合、BusyMark は $branch をプッシュしてアップストリームを設定できます。';
  }

  @override
  String get gitProjectHistory => 'プロジェクト履歴';

  @override
  String get gitFileHistory => 'ファイル履歴';

  @override
  String get gitFileHistoryRequiresOpenFile =>
      'ファイル履歴を表示するには Markdown ファイルを開く必要があります。';

  @override
  String get gitLoadMore => 'さらに読み込む';

  @override
  String get gitChangesInCommit => 'このコミットの変更';

  @override
  String get gitCompareWithCurrent => '現在の状態と比較';

  @override
  String get gitRestoreVersion => 'このバージョンを復元';

  @override
  String get gitConfirmRestoreTitle => 'このファイルのバージョンを復元しますか？';

  @override
  String get gitConfirmRestoreMessage =>
      'BusyMark は、現在の作業ツリーのファイルを選択したコミット済みバージョンで置き換えます。復元されたファイルは未ステージのままになります。';

  @override
  String get gitCommitActions => 'コミット操作';

  @override
  String get gitResetCurrentBranchToHere => '現在のブランチをここにリセット…';

  @override
  String gitResetCurrentBranchTitle(String branch, String commit) {
    return '$branch を $commit にリセットしますか？';
  }

  @override
  String gitResetCurrentBranchMessage(String branch, String commit) {
    return 'ブランチ $branch をコミット $commit に移動します。Git がインデックスと作業ツリーを更新する方法を選択してください。';
  }

  @override
  String get gitReset => 'リセット';

  @override
  String get gitResetModeSoft => 'ソフト';

  @override
  String get gitResetModeSoftDescription =>
      'ブランチのみを移動します。インデックスと作業ツリーは変更せず、選択したコミットとの差分をステージ済みのままにします。';

  @override
  String get gitResetModeMixed => 'ミックス';

  @override
  String get gitResetModeMixedDescription =>
      'ブランチを移動してインデックスをリセットします。作業ツリーは変更せず、差分を未ステージの状態にします。';

  @override
  String get gitResetModeHard => 'ハード';

  @override
  String get gitResetModeHardDescription =>
      'ブランチを移動してインデックスと作業ツリーをリセットします。追跡対象の変更は破棄され、妨げとなる未追跡ファイルは削除される可能性があります。';

  @override
  String get gitResetModeKeep => '保持';

  @override
  String get gitResetModeKeepDescription =>
      'ローカルの変更を保持しながら、ブランチを移動して追跡対象ファイルをリセットします。変更がリセットと競合する場合、Git は中止します。';

  @override
  String gitAdditionsDeletions(int additions, int deletions) {
    return '+$additions -$deletions';
  }

  @override
  String get fileActions => 'ファイル操作';

  @override
  String get actions => '操作';

  @override
  String get gitStatusAdded => '追加済み';

  @override
  String get gitStatusDeleted => '削除済み';

  @override
  String get gitStatusRenamed => '名前変更済み';

  @override
  String get gitStatusCopied => 'コピー済み';

  @override
  String get gitStatusUntracked => '未追跡';

  @override
  String get gitStatusConflicted => '競合あり';

  @override
  String get gitStatusIgnored => '無視済み';

  @override
  String get gitStatusTypeChanged => '種類を変更済み';

  @override
  String get gitStatusModified => '変更済み';

  @override
  String get gitStatusUnknown => '不明';

  @override
  String get gitErrorUnavailable => 'Git を利用できません。';

  @override
  String get gitErrorNotRepository => 'このワークスペースは Git リポジトリではありません。';

  @override
  String get gitErrorUnsafePath => 'BusyMark は安全でない Git パスをブロックしました。';

  @override
  String get gitErrorInvalidBranchName => '有効なブランチ名を入力してください。';

  @override
  String get gitErrorNoRemote => 'Git のリモートが設定されていません。';

  @override
  String get gitErrorNoUpstream => 'アップストリームブランチが設定されていません。';

  @override
  String get gitErrorMultipleRemotes =>
      '複数のリモートが設定されています。BusyMark の外部でアップストリームを選択してください。';

  @override
  String get gitErrorDirtyWorkspace =>
      'ブランチを切り替える前に、BusyMark エディターの変更を保存または破棄してください。';

  @override
  String get gitErrorResetDirtyWorkspace =>
      '現在のブランチをリセットする前に、BusyMark エディターの変更を保存または破棄してください。';

  @override
  String get gitErrorRestoreStagedFile =>
      '過去のバージョンを復元する前に、このファイルをアンステージしてください。';

  @override
  String get gitErrorResetDetachedHead => 'リセットする前にブランチをチェックアウトしてください。';

  @override
  String get gitErrorDiverged =>
      'ブランチが分岐しています。BusyMark の外部でマージまたはリベースの問題を解決してください。';

  @override
  String get gitErrorAuthorIdentity => 'コミットするには、Git に作成者名とメールアドレスが必要です。';

  @override
  String get gitAuthorIdentityTitle => 'Git の作成者情報';

  @override
  String get gitAuthorIdentityMessage =>
      'コミットに記録する Git の識別情報を入力してください。BusyMark はそれを保存して、このコミットを再試行します。';

  @override
  String get gitAuthorName => '名前';

  @override
  String get gitAuthorEmail => 'メールアドレス';

  @override
  String get gitAuthorIdentityGlobal => 'すべてのリポジトリに使用';

  @override
  String get gitAuthorIdentityGlobalDescription =>
      'Snap としてインストールした場合、BusyMark で開いたリポジトリに適用されます。';

  @override
  String get gitSaveIdentityAndCommit => '保存してコミット';

  @override
  String get gitErrorAuthentication => 'Git の認証に失敗しました。';

  @override
  String get gitErrorNetwork => 'Git のネットワーク操作に失敗しました。';

  @override
  String get gitErrorConflict => 'Git から未解決の競合が報告されました。';

  @override
  String get gitErrorCommandFailed => 'Git コマンドに失敗しました。';

  @override
  String get syntaxReference => '構文リファレンス';

  @override
  String get syntaxReferenceMarkdownBlocks => 'Markdown ブロック';

  @override
  String get syntaxReferenceMarkdownBlocksDescription =>
      'Markdown のソースとプレビューでサポートされるブロック構造';

  @override
  String get syntaxReferenceInlineFormatting => 'インライン Markdown';

  @override
  String get syntaxReferenceInlineFormattingDescription =>
      '段落、リスト項目、表のセル内で使用できる書式';

  @override
  String get syntaxReferenceRawHtmlBlocks => '生 HTML ブロック';

  @override
  String get syntaxReferenceRawHtmlBlocksDescription =>
      'BusyMark のプレビューウィジェットでレンダリングされる安全なブロックレベル HTML タグ';

  @override
  String get syntaxReferenceRawHtmlInline => '生 HTML インラインタグ';

  @override
  String get syntaxReferenceRawHtmlInlineDescription =>
      'リテラルタグを表示せずにレンダリングされる安全なインライン HTML タグ';

  @override
  String get syntaxReferenceHeadings => '見出し';

  @override
  String get syntaxReferenceParagraphs => '段落';

  @override
  String get syntaxReferenceLists => 'リスト';

  @override
  String get syntaxReferenceHtmlContainers => 'コンテナー';

  @override
  String get syntaxReferenceHtmlTextBlocks => 'テキストブロック';

  @override
  String get syntaxReferenceHtmlFigures => '図と画像';

  @override
  String get syntaxReferenceHtmlPreformatted => '整形済みコード';

  @override
  String get syntaxReferenceHtmlDisclosure => '折りたたみブロック';

  @override
  String get syntaxReferenceHtmlDescriptionLists => '説明リスト';

  @override
  String get syntaxReferenceHtmlFormattingTags => '書式タグ';

  @override
  String get syntaxReferenceHtmlInlineCodeTags => 'インラインコードタグ';

  @override
  String get syntaxReferenceHtmlNeutralInlineTags => 'セマンティックテキストタグ';

  @override
  String get syntaxReferenceSanitizedPreviewDescription =>
      '許可された HTML はブラウザーでレンダリングされず、BusyMark のプレビューブロックに変換されます。';

  @override
  String get syntaxReferenceSourcePreservedDescription =>
      '編集されていない生 HTML はソーステキストのまま正確に保存されます。';

  @override
  String get syntaxReferenceMarkdownInsideHtmlDescription =>
      '生 HTML 内の Markdown マーカーはリテラルテキストとしてレンダリングされます。';

  @override
  String get syntaxReferenceBlockedContentDescription =>
      'スクリプト、スタイル、フレーム、フォーム、SVG、MathML、イベント、安全でない属性はブロックされます。';

  @override
  String get syntaxReferenceSafeUrlsDescription =>
      'リンクでは http、https、mailto、tel、相対パス、フラグメント URL が許可されます。安全でないスキームはブロックされます。';

  @override
  String get syntaxReferenceCategory => 'カテゴリ';

  @override
  String get syntaxReferenceCategoryHtml => 'HTML';

  @override
  String get syntaxReferenceCategoryDiagramsAndApi => '図と API';

  @override
  String get syntaxReferenceCategoryMathematics => '数式';

  @override
  String get syntaxReferenceExample => '例';

  @override
  String get syntaxReferenceIdentifiers => '識別子と別名';

  @override
  String get syntaxReferenceScope => '対象';

  @override
  String get syntaxReferenceLimitation => 'BusyMark での制限';

  @override
  String get syntaxReferenceOfficialDocumentation => '公式ドキュメント';

  @override
  String get syntaxReferenceScopeWritersideMarkdown => 'Writerside Markdown のみ';

  @override
  String get syntaxReferenceScopeWritersideMarkdownAndXml =>
      'Writerside Markdown と Writerside XML のみ';

  @override
  String get syntaxReferenceMarkdownDescription =>
      'BusyMark で作成およびプレビューできる主要な Markdown 形式です。';

  @override
  String get syntaxReferenceParagraphExample => 'テキストの段落です。';

  @override
  String get syntaxReferenceTableLimitation =>
      '表では GitHub Flavored Markdown のパイプ構文を使用します。';

  @override
  String get syntaxReferenceHardBreakIdentifiers => '行末の半角スペース 2 個、\\、<br>';

  @override
  String get syntaxReferenceHtmlDescription =>
      'BusyMark は Markdown ソース内の限定された安全な生 HTML のみを受け付けます。';

  @override
  String get syntaxReferenceDiagramsDescription =>
      'Mermaid、PlantUML、D2、OpenAPI のフェンス付きブロックは Markdown ソースで機能します。フェンス識別子では大文字と小文字を区別せず、BusyMark は元の表記を保持します。';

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
      'フェンス内に YAML または JSON を記述してください。BusyMark は任意の YAML または JSON ファイル全体を OpenAPI リファレンスとして扱いません。';

  @override
  String get syntaxReferenceSemanticDiagramBlocks => '図用のセマンティックコードブロック';

  @override
  String get syntaxReferenceSemanticDiagramLimitation =>
      'セマンティックな code-block と src 形式で使用できるのは Mermaid、PlantUML、D2 です。OpenAPI には使用できず、Writerside プロジェクト内でのみ機能します。';

  @override
  String get syntaxReferenceReferencedDiagramSource => '参照する図のソース';

  @override
  String get syntaxReferenceReferencedDiagramLimitation =>
      'パスは相対パスで、開いている Writerside プロジェクト内に収まる必要があります。フェンスと src の形式は Writerside Markdown 専用です。';

  @override
  String get syntaxReferenceMathematicsDescription =>
      'BusyMark が対応するのは TeX 式であり、完全な TeX または LaTeX 文書ではありません。';

  @override
  String get syntaxReferenceInlineMath => 'インライン数式';

  @override
  String get syntaxReferenceGithubMath => 'ドル記号とバッククォートによる GitHub 数式';

  @override
  String get syntaxReferenceDisplayMath => '別行立て数式';

  @override
  String get syntaxReferenceMathFence => 'math フェンス';

  @override
  String get syntaxReferenceTexFence => 'tex フェンス';

  @override
  String get syntaxReferenceMathDelimitersLimitation =>
      'BusyMark は \\(...\\) と \\[...\\] を Markdown の数式区切りとして認識しません。';

  @override
  String get syntaxReferenceTexFenceLimitation =>
      'Writerside モード以外では、tex フェンスは通常のコードブロックのままです。';

  @override
  String get syntaxReferenceWritersideMathElement => 'Writerside の math 要素';

  @override
  String get syntaxReferenceWritersideMathElementLimitation =>
      'math 要素は Writerside のセマンティック構文であり、許可された生 HTML MathML ではありません。';

  @override
  String get syntaxReferenceSemanticTexBlock => 'セマンティック TeX コードブロック';

  @override
  String get syntaxReferenceWritersideDescription =>
      'ここで示す拡張は、開いている Writerside プロジェクト内でのみ解釈されます。';

  @override
  String get syntaxReferenceAdmonitionBlockquote => '注意書きの引用';

  @override
  String get syntaxReferenceAdmonitionLimitation =>
      '通常のブロック引用は Writerside Markdown ではヒントになり、通常の Markdown では通常の引用のままです。';

  @override
  String get syntaxReferenceSemanticAdmonitions => 'セマンティックな注意書き';

  @override
  String get syntaxReferenceSemanticMarkupLimitation =>
      '通常の Markdown は、これらの Writerside セマンティック要素を解釈しません。';

  @override
  String get syntaxReferenceCollapsibleHeading => '折りたたみ可能な見出し';

  @override
  String get syntaxReferenceCollapsibleCode => '折りたたみ可能なコードフェンス';

  @override
  String get syntaxReferenceSemanticCollapsibles => 'セマンティックな折りたたみコンテンツ';

  @override
  String get syntaxReferenceSemanticCollapsiblesLimitation =>
      'BusyMark が対応する折りたたみ形式は chapter、procedure、code-block、定義リストです。Writerside の全カタログには対応しません。';

  @override
  String get syntaxReferenceSemanticCodeBlocks => '数式と図用のセマンティックコードブロック';

  @override
  String get syntaxReferenceVideo => 'Writerside 動画';

  @override
  String get syntaxReferenceVideoLimitation =>
      'ローカル動画にはローカルの preview-src 画像を使用します。ホスト動画は対応する YouTube または Vimeo の HTTPS URL に限られます。';

  @override
  String get exportAsPdf => 'PDF としてエクスポート';

  @override
  String get pdfExportDescription => 'ページレイアウトを選択して、整った自己完結型の PDF を生成';

  @override
  String get pdfRemoteImagesNote =>
      'エクスポート中にリモート画像はダウンロードされません。利用可能な場合はローカル画像が含まれます。';

  @override
  String get pdfPageSize => 'ページサイズ';

  @override
  String get pdfPageSizeA4 => 'A4';

  @override
  String get pdfPageSizeLetter => 'Letter';

  @override
  String get pdfOrientation => '向き';

  @override
  String get pdfPortrait => '縦向き';

  @override
  String get pdfLandscape => '横向き';

  @override
  String get pdfMargins => '余白';

  @override
  String get pdfMarginNarrow => '狭い';

  @override
  String get pdfMarginNormal => '標準';

  @override
  String get pdfMarginWide => '広い';

  @override
  String get pdfIncludePageNumbers => 'ページ番号を含める';

  @override
  String get export => 'エクスポート';

  @override
  String get exportFormat => '出力形式';

  @override
  String get exportingPdf => 'PDF をエクスポート中…';

  @override
  String get fileTypePdf => 'PDF ドキュメント';

  @override
  String pdfExported(String fileName) {
    return '$fileName をエクスポートしました。';
  }

  @override
  String pdfExportedWithWarnings(String fileName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の警告',
      one: '1 件の警告',
    );
    return '$fileName は $_temp0 とともにエクスポートされました。';
  }

  @override
  String get pdfExportUnavailable =>
      'PDF エクスポートコンポーネントがありません。BusyMark を再インストールして、もう一度お試しください。';

  @override
  String get pdfExportTimedOut => 'PDF のエクスポートに時間がかかりすぎたため停止しました。';

  @override
  String get pdfExportFailed => 'BusyMark はこのドキュメントを PDF としてエクスポートできませんでした。';

  @override
  String get visualizationRendering => 'レンダリング中…';

  @override
  String get visualizationStale => '最後に有効だったレンダリング結果を表示中';

  @override
  String get visualizationShowSource => 'ソースを表示';

  @override
  String get visualizationShowRender => 'レンダリング結果を表示';

  @override
  String get visualizationFitWidth => '幅に合わせる';

  @override
  String get visualizationSaveImage => '画像を保存';

  @override
  String get visualizationCopyImage => '画像をコピー';

  @override
  String get visualizationImageCopied => '画像をコピーしました';

  @override
  String get visualizationOpenApiReference => 'API リファレンスを開く';

  @override
  String get visualizationValid => '有効';

  @override
  String get visualizationInvalid => '無効';

  @override
  String get visualizationServers => 'サーバー';

  @override
  String get visualizationPaths => 'パス';

  @override
  String get visualizationOperations => '操作';

  @override
  String get visualizationTags => 'タグ';

  @override
  String get visualizationNoOperations => '一致する操作はありません';

  @override
  String get visualizationSearchOperations => '操作を検索';

  @override
  String get visualizationRenderFailed => 'この可視化をレンダリングできませんでした。';

  @override
  String get visualizationRetry => '再試行';

  @override
  String visualizationSaved(String fileName) {
    return '$fileName を保存しました';
  }

  @override
  String get shortcutExportPdfDescription =>
      '現在のドキュメントまたは Writerside モジュールを PDF としてエクスポート';

  @override
  String get instances => 'インスタンス';

  @override
  String get newInstance => '新しいインスタンス';

  @override
  String get newTocLibrary => '新しい目次ライブラリ';

  @override
  String get editInstance => 'インスタンスを編集';

  @override
  String get openTocFile => '目次ファイルを開く';

  @override
  String get createInstance => 'インスタンスを作成';

  @override
  String get createTocLibrary => '目次ライブラリを作成';

  @override
  String get instanceContent => 'コンテンツ';

  @override
  String get instanceContentSource => '作成元';

  @override
  String get emptyInstance => '空のインスタンス';

  @override
  String get markdownFiles => 'ローカル Markdown ファイル';

  @override
  String get chooseMarkdownFolder => 'Markdown フォルダーを選択';

  @override
  String get errorWritersideInstanceImportSourceRequired =>
      'Markdown ファイルを含むフォルダーを選択してください。';

  @override
  String get instanceAppearance => '外観';

  @override
  String get instanceColor => 'アイコンの色';

  @override
  String get instanceVersion => 'バージョン';

  @override
  String instanceVersionInherited(String version) {
    return 'この項目が空の場合、プロジェクトのバージョンは $version です。';
  }

  @override
  String get instanceWebPath => 'ウェブパス';

  @override
  String get instanceStatus => 'ステータス';

  @override
  String get instanceStatusRelease => 'リリース';

  @override
  String get instanceStatusEap => '早期アクセス';

  @override
  String get instanceStatusDeprecated => '非推奨';

  @override
  String get allowSearchEngineIndexing => '検索エンジンによるインデックス登録を許可';

  @override
  String get allowSearchEngineIndexingDescription =>
      '外部検索エンジンによるこの出力のインデックス登録を許可';

  @override
  String get offlineArtifact => 'オフラインアーティファクト';

  @override
  String get offlineArtifactDescription => '構築したドキュメントを自己完結させるためにリソースをバンドル';

  @override
  String get instanceOutputSettings => '出力設定';

  @override
  String get markdownImportSource => 'Markdown ソース';

  @override
  String get markdownImportFiles => 'Markdown ファイル';

  @override
  String get selectNone => 'すべて選択解除';

  @override
  String markdownFilesFound(int count) {
    return 'Markdown ファイルが $count 件見つかりました';
  }

  @override
  String get noMarkdownFilesFound => 'このディレクトリに Markdown ファイルは見つかりませんでした。';

  @override
  String get copyReferencedMedia => '参照されたメディアをコピー';

  @override
  String get copyReferencedMediaDescription =>
      '選択したファイルから参照されているローカル画像と動画を、相対パスを保持したままコピー';

  @override
  String get instanceIdRenameWarningTitle => 'インスタンス ID の名前を変更しますか？';

  @override
  String instanceIdRenameWarning(String oldId, String newId) {
    return 'BusyMark は .tree ファイルの名前を変更し、Writerside プロジェクトの参照を「$oldId」から「$newId」に更新します。公開スクリプトは変更されないため、別途更新する必要があります。';
  }

  @override
  String get renameAndUpdateReferences => '名前を変更して参照を更新';

  @override
  String get tocLibraryDescription =>
      '目次ライブラリには再利用可能なセクションが保存され、独自の出力は生成されません。';

  @override
  String get defaultTocLibraryName => '共有目次';

  @override
  String get instanceColorAutomatic => '自動';

  @override
  String get instanceColorBlue => '青';

  @override
  String get instanceColorGreen => '緑';

  @override
  String get instanceColorOrange => 'オレンジ';

  @override
  String get instanceColorPurple => '紫';

  @override
  String get instanceColorRed => '赤';

  @override
  String get instanceColorTeal => '青緑';

  @override
  String get instanceColorYellow => '黄';

  @override
  String get errorWritersideInstanceNameRequired => 'インスタンス名を入力してください。';

  @override
  String errorWritersideInstanceIdExists(String id) {
    return 'ID「$id」のインスタンスはすでに存在します。';
  }

  @override
  String errorWritersideInstanceTreeExists(String path) {
    return 'インスタンスツリーはすでに存在します：$path';
  }

  @override
  String errorWritersideInstanceImportSourceMissing(String path) {
    return 'Markdown ソースディレクトリが存在しません：$path';
  }

  @override
  String get errorWritersideInstanceImportSelectionRequired =>
      'インポートする Markdown ファイルを少なくとも 1 つ選択してください。';

  @override
  String errorWritersideInstanceImportFileInvalid(String path) {
    return '選択したソース内に読み取り可能な Markdown ファイルではないものがあります：$path';
  }

  @override
  String errorWritersideInstanceImportTargetExists(String path) {
    return 'インポートすると既存のプロジェクトファイルが上書きされます：$path';
  }

  @override
  String get errorWritersideInstanceFilesChanged =>
      'インスタンスのファイルがディスク上で変更されました。確認して、もう一度お試しください。';

  @override
  String errorWritersideInstanceRollbackFailed(String paths) {
    return 'BusyMark はインスタンスの変更を完全にはロールバックできませんでした。続行する前に次のファイルを確認してください：$paths';
  }

  @override
  String get errorWritersideInstanceLibraryImport =>
      '目次ライブラリに Markdown トピックをインポートすることはできません。';

  @override
  String get errorWritersideInstanceWebPathInvalid => 'ウェブパスは 1 行である必要があります。';

  @override
  String get errorWritersideInstanceConfigurationInvalid =>
      'Writerside インスタンスの構成が無効です。診断情報を修正して、もう一度お試しください。';

  @override
  String get errorWritersideInstanceTemporaryFile =>
      'BusyMark はインスタンスの変更を安全にステージできませんでした。';

  @override
  String diagnosticWritersideTreeInvalidStatus(String status) {
    return '不明なインスタンスステータス「$status」です。release、eap、deprecated のいずれかを使用してください。';
  }

  @override
  String diagnosticWritersideDuplicateInstanceId(String id) {
    return 'インスタンス ID「$id」が複数のツリーファイルで使用されています。';
  }

  @override
  String get diagnosticWritersideBuildProfilesInvalidRoot =>
      'buildprofiles.xml には <buildprofiles> ルート要素が必要です。';

  @override
  String diagnosticWritersideBuildProfilesInvalidBoolean(
    String name,
    String value,
  ) {
    return '$name の値「$value」は true または false である必要があります。';
  }

  @override
  String get diagnosticWritersideBuildProfileMissingInstance =>
      '<build-profile> 要素にはインスタンス ID の指定が必要です。';

  @override
  String get diagnosticWritersideTreeInvalidInclude =>
      'ツリーの <include> には from と element-id の両方を指定する必要があります。';

  @override
  String get diagnosticWritersideTreeMissingSnippetId =>
      'ツリーの <snippet> には id の指定が必要です。';

  @override
  String get diagnosticWritersideTreeInvalidCrossInstanceReference =>
      'インスタンス間の目次参照には ref と in の両方を指定する必要があります。';

  @override
  String get diagnosticWritersideTreeConflictingTargets =>
      '目次要素が複数のトピック、参照、リンク、またはリダイレクトを対象にすることはできません。';

  @override
  String diagnosticWritersideTreeDuplicateElementId(String id) {
    return 'ツリー要素 ID「$id」が複数回宣言されています。';
  }

  @override
  String get diagnosticWritersideInstanceGroupsInvalidRoot =>
      'インスタンスグループファイルには <instance-groups> ルート要素が必要です。';

  @override
  String get diagnosticWritersideInstanceGroupInvalid =>
      'インスタンスグループには空でない id とインスタンスリストの指定が必要です。';

  @override
  String diagnosticWritersideInstanceGroupDuplicateId(String id) {
    return 'インスタンスグループ ID「$id」が複数回宣言されています。';
  }

  @override
  String diagnosticWritersideExternalTreeInclude(
    String source,
    String id,
    String origin,
  ) {
    return '目次のインクルード「$source#$id」は外部モジュール「$origin」に属しているため、このワークスペースでは展開できません。';
  }

  @override
  String diagnosticWritersideTreeIncludeElementMissing(
    String source,
    String id,
  ) {
    return '登録されたツリー「$source」にツリー要素「$id」が存在しません。';
  }

  @override
  String diagnosticWritersideTreeCircularInclude(String source, String id) {
    return 'ツリーのインクルード「$source#$id」が循環を作成しています。';
  }

  @override
  String diagnosticWritersideUnknownInstanceGroup(String group) {
    return 'インスタンス条件が不明なグループ「@$group」を参照しています。';
  }

  @override
  String diagnosticWritersideReferenceInstanceMissing(String instance) {
    return 'インスタンス間参照が不明なインスタンス「$instance」を対象にしています。';
  }

  @override
  String diagnosticWritersideReferenceTopicMissing(
    String topic,
    String instance,
  ) {
    return 'トピック「$topic」は参照先のインスタンス「$instance」にありません。';
  }

  @override
  String get download => 'ダウンロード';

  @override
  String get exportWritersideAsPdf => 'Writerside を PDF としてエクスポート';

  @override
  String get writersidePdfContent => 'エクスポートする内容';

  @override
  String get writersidePdfPage => 'ページ';

  @override
  String get exportingWritersidePdf => 'Writerside PDF をエクスポート中…';

  @override
  String get ai => 'AI';

  @override
  String get aiLocalOllama => 'ローカル Ollama';

  @override
  String get aiDisabled => '無効';

  @override
  String get aiExplicitEditingDescription =>
      'AI による編集は明示的に実行されます。BusyMark は選択したプロバイダーに表示されたコンテキストのみを送信し、確認なしに提案を適用することはありません。';

  @override
  String get aiProvider => 'AI プロバイダー';

  @override
  String get aiDefaultProvider => 'デフォルトのプロバイダー';

  @override
  String get aiConfigureProvider => 'プロバイダーを設定';

  @override
  String get aiChooseProvider => 'AI プロバイダーを選択';

  @override
  String get aiOllamaEndpoint => 'Ollama エンドポイント';

  @override
  String get aiOllamaModel => 'Ollama モデル';

  @override
  String get aiTestConnection => '接続をテスト';

  @override
  String get aiTestingConnection => 'テスト中…';

  @override
  String aiConnectionReady(int count) {
    return '接続しました。インストール済みのモデルが $count 件見つかりました。';
  }

  @override
  String get aiNoModels => 'モデルが選択されていません。';

  @override
  String get aiConnectionFailed => 'BusyMark は AI によるテキスト生成を確認できませんでした。';

  @override
  String get aiConfigureFirst => '設定 → AI で AI プロバイダーを有効にして、モデルを確認してください。';

  @override
  String get aiEditWithAi => 'AI で編集';

  @override
  String get aiRefineWithAi => 'AI で改善';

  @override
  String get aiInstruction => '指示';

  @override
  String get aiChangeTarget => '変更する内容';

  @override
  String get aiSharedContext => '共有するコンテキスト';

  @override
  String get aiTargetSelection => '選択したコンテンツ';

  @override
  String get aiTargetInsertAfterBlock => '現在のブロックの後に挿入';

  @override
  String get aiTargetCurrentBlock => '現在のブロック';

  @override
  String get aiTargetCurrentSection => '現在のセクション';

  @override
  String get aiTargetCompleteDocument => 'ドキュメント全体';

  @override
  String get aiContextNone => 'ドキュメントのコンテキストなし';

  @override
  String get aiContextSelection => '選択したコンテンツ';

  @override
  String get aiContextCurrentBlock => '現在のブロック';

  @override
  String get aiContextCurrentSection => '現在のセクション';

  @override
  String get aiContextCompleteDocument => 'ドキュメント全体';

  @override
  String get aiGenerating => '提案を生成中…';

  @override
  String get aiProposal => 'AI の提案';

  @override
  String get aiGenerateProposal => '提案を生成';

  @override
  String aiContextDisclosure(int count) {
    return '選択したプロバイダーは、表示されたコンテキストから $count 文字を受け取ります。';
  }

  @override
  String get aiOriginal => '元の内容';

  @override
  String get aiSuggested => '提案された内容';

  @override
  String get aiApplyProposal => '提案を適用';

  @override
  String aiTokenUsage(int input, int output) {
    return '入力トークン：$input · 出力トークン：$output';
  }

  @override
  String get aiStaleProposal => 'この提案の生成中にドキュメントが変更されました。操作をもう一度実行してください。';

  @override
  String get gitAiStagedChangesChanged =>
      'コミットメッセージの生成中にステージ済みの変更が変わりました。操作をもう一度実行してください。';

  @override
  String get aiViewContext => '送信されたコンテキストを表示';

  @override
  String get aiReviewExactContent => '正確な内容を確認';

  @override
  String get aiContentToChange => '変更する内容';

  @override
  String get aiContentSentToAi => 'AI に送信された内容';

  @override
  String get aiApiKey => 'API キー';

  @override
  String get aiApiKeyEnterHint => 'プロバイダーの API キーを入力';

  @override
  String get aiReplaceApiKey => 'API キーを置き換え';

  @override
  String get aiSaveApiKey => 'API キーを追加';

  @override
  String get aiRemoveApiKey => 'API キーを削除';

  @override
  String get aiCredentialSaved => 'API キーをシステムの認証情報ストアに保存しました。';

  @override
  String get aiCredentialRemoved => '保存した API キーを削除しました。';

  @override
  String get aiModelRouting => 'モデルのルーティング';

  @override
  String get aiAutomaticRouting => 'タスクに応じて自動選択';

  @override
  String get aiFixedModelRouting => '選択したモデルを使用';

  @override
  String get aiPreferredModel => '優先モデル';

  @override
  String get aiModel => 'モデル';

  @override
  String aiUsageThisMonth(int requests, int input, int output) {
    return '$requests 件のリクエスト · 入力トークン $input · 出力トークン $output';
  }

  @override
  String aiCloudConsentTitle(String provider) {
    return '$provider にコンテンツを送信しますか？';
  }

  @override
  String aiCloudConsentEnable(String provider) {
    return '$provider を有効にする';
  }

  @override
  String get aiCloudConsentMessage =>
      '各 AI レビューダイアログに表示された内容のみが送信されます。リクエストは状態を保持せず、提案には確認が必要です。API キーは Linux のシステム認証情報ストアに保存されます。';

  @override
  String aiCloudConsentRequired(String provider) {
    return '先に設定 → AI で $provider とのデータ共有を確認してください。';
  }

  @override
  String aiGenerationVerified(String model, int count) {
    return '$model で生成機能を確認しました。互換性のあるモデルが $count 件利用できます。';
  }

  @override
  String get aiColdStartObserved => 'ローカルモデルのコールドスタートを検出しました。';

  @override
  String get aiNoCompatibleModels => '互換性のあるテキスト生成モデルがありません。';

  @override
  String get aiEnableProvider => '先に AI プロバイダーを有効にしてください。';

  @override
  String get aiDraftCommitMessage => 'コミットメッセージを下書き';

  @override
  String get aiDrafting => '下書き中…';

  @override
  String get aiDraftWithAi => 'AI で下書き';

  @override
  String diagnosticMarkdownHeadingSkippedLevel(int level, int previousLevel) {
    return '見出しレベル $level はレベル $previousLevel の後に続いています。セクションの入れ子を確認してください。';
  }

  @override
  String get diagnosticMarkdownLinkEmptyText =>
      'リンクテキストが空です。用途を説明するアクセシブルな名前を指定してください。';

  @override
  String diagnosticMarkdownLinkReviewText(String text) {
    return 'リンクテキスト「$text」が文脈内で用途を説明しているか確認してください。';
  }

  @override
  String get diagnosticMarkdownTableEmptyHeader =>
      '表のヘッダーセルは列を識別できる必要があります。空のヘッダーをすべて入力してください。';

  @override
  String get mathRenderFailed => '数式をレンダリングできませんでした。';

  @override
  String get inlineMath => 'インライン数式';

  @override
  String get displayMath => 'ディスプレイ数式';

  @override
  String get goToDeclaration => '宣言へ移動';

  @override
  String get findUsages => '使用箇所を検索';

  @override
  String get cannotRenameSymbol =>
      'シンボル名を安全に変更できません。名前を確認し、参照を更新してから再試行してください。';

  @override
  String get renameTopicFileInstead =>
      'トピック ID はファイル名から生成されます。目次またはファイルサイドバーの「トピックファイルの名前を変更」を使用してください。';

  @override
  String get keyboardLayout => 'キーボード配列';

  @override
  String get diagnosticWritersideUnsupported => '未対応または不正な形式の内容はソースとして表示されます。';

  @override
  String diagnosticWritersideSource(String reference, String reason) {
    return 'ソース「$reference」を解決できません: $reason';
  }

  @override
  String diagnosticWritersideLink(String destination) {
    return 'このインスタンスではリンク先を利用できません: $destination';
  }

  @override
  String diagnosticWritersideSchema(
    String element,
    String attribute,
    String reason,
  ) {
    return '無効な Writerside マークアップ: $element、$attribute。$reason';
  }

  @override
  String get diagnosticWritersideLlmsTxt =>
      '<llms-txt>true</llms-txt> または <llms-txt>false</llms-txt> を使用してください。single-file はサポートされなくなりました。';

  @override
  String diagnosticWritersideReference(String kind, String reference) {
    return '$kind を解決できません: $reference';
  }

  @override
  String get exportAsHtml => 'HTML としてエクスポート…';

  @override
  String get fileTypeHtml => 'HTML ドキュメント';

  @override
  String get exportingHtml => 'HTML をエクスポート中…';

  @override
  String get htmlExported => 'HTML のエクスポートが完了しました';

  @override
  String get htmlExportFailed => 'HTML のエクスポートに失敗しました';

  @override
  String get htmlKeepAssetsTogether =>
      'コピーするときは、HTML ファイルと付属のアセットフォルダーを一緒に移動してください。';

  @override
  String get htmlInstanceDescription =>
      '1 つのインスタンスを、リンクでつながるオフラインページとしてエクスポートします。専用の出力フォルダー名を選んでください。';

  @override
  String get htmlInstance => 'インスタンス';

  @override
  String get htmlOwnedDirectoryOnly =>
      'BusyMark の HTML エクスポートで作成されたフォルダーのみ置き換えられます。変更されたファイルや無関係なファイルは保持されます。';

  @override
  String get showInFolder => 'フォルダーで表示';

  @override
  String sortTableColumn(String column) {
    return '$column を並べ替え';
  }

  @override
  String get exportReset => '既定値に戻す';

  @override
  String get exportToc => '目次を含める';

  @override
  String get exportTocDepth => '目次の深さ';

  @override
  String get exportNumberHeadings => '見出しに番号を付ける';

  @override
  String get exportLegal => 'US Legal';

  @override
  String get exportCustom => 'カスタム';

  @override
  String get exportPageWidth => 'ページ幅 (mm)';

  @override
  String get exportPageHeight => 'ページ高さ (mm)';

  @override
  String get exportMarginTop => '上余白 (mm)';

  @override
  String get exportMarginRight => '右余白 (mm)';

  @override
  String get exportMarginBottom => '下余白 (mm)';

  @override
  String get exportMarginLeft => '左余白 (mm)';

  @override
  String get exportTypography => '書体';

  @override
  String get exportSans => 'サンセリフ';

  @override
  String get exportSerif => 'セリフ';

  @override
  String get exportBodySize => '本文の文字サイズ';

  @override
  String get exportCodeSize => 'コードの文字サイズ';

  @override
  String get exportRunningText => 'ヘッダーとフッター';

  @override
  String get exportHeader => 'ヘッダー';

  @override
  String get exportFooter => 'フッター';

  @override
  String get exportNone => 'なし';

  @override
  String get exportDocumentTitle => '文書タイトル';

  @override
  String get exportBottomLeft => '左下';

  @override
  String get exportBottomCenter => '中央下';

  @override
  String get exportBottomRight => '右下';

  @override
  String get exportFirstPage => '最初のページにもヘッダーとフッターを表示';

  @override
  String get exportAccent => 'アクセント／リンクの色';

  @override
  String get exportTheme => 'テーマ';

  @override
  String get exportAutomatic => '自動';

  @override
  String get exportLayout => 'レイアウト';

  @override
  String get exportContentWidth => 'コンテンツの最大幅';

  @override
  String get exportOutput => '出力';

  @override
  String get exportPackaging => 'パッケージ形式';

  @override
  String get exportSingleFile => '単一の HTML ファイル';

  @override
  String get exportAssetsDirectory => 'HTML + アセットフォルダー';

  @override
  String get exportRemoteAudioPlayback => '外部の HTTPS 音声の再生を許可';

  @override
  String get exportRemoteAudioPlaybackNote =>
      '外部の音声を再生するにはネットワーク接続が必要です。オフライン用のエクスポートには音声へのリンクが残ります。';

  @override
  String get exportCustomCss => 'カスタムスタイルシート…';

  @override
  String get exportRemoveCss => 'カスタムスタイルシートを削除';

  @override
  String get exportCssNote =>
      '任意の UTF-8 CSS ファイルを選択できます（最大 256 KiB）。インポート、リソース URL、実行可能な CSS、エスケープを含む CSS は拒否されます。BusyMark のスタイルの後に適用されます。外部リソースは取得しません。';

  @override
  String get exportSitePackagingNote =>
      'Writerside はリンクされた個別のトピックページを保持します。単一ファイルモードでは各ページにリソースを埋め込みます。';

  @override
  String get exportInvalidGeometry => '余白を除いたコンテンツの幅と高さをそれぞれ 20 mm 以上にしてください。';

  @override
  String get exportInvalidColor => '色を #RRGGBB 形式で入力してください。';

  @override
  String get exportInvalidCss =>
      '読み取り可能な UTF-8 .css ファイル（最大 256 KiB）を選択してください。インポート、リソース URL、HTML、実行可能な CSS、エスケープを含む CSS は使用できません。';

  @override
  String get clipboardHistory => 'コピーボード履歴';

  @override
  String get clipboardHistoryDescription => 'セッション固有のコピーボード履歴を開く。';

  @override
  String get clipboardCurrent => '現在のコピーボード';

  @override
  String get clipboardCurrentExternal => '別のアプリケーションからの現在のコピーボード';

  @override
  String clipboardDestination(String name) {
    return '$name に貼り付け';
  }

  @override
  String get clipboardSessionOnly => 'このBusyMarkセッションのみに保存されます。';

  @override
  String get clipboardNoItems => 'コピーボード履歴は空です。';

  @override
  String get clipboardDisabled => 'コピーボード履歴のコレクションは設定で無効になっています。';

  @override
  String get clipboardUnavailable => '現在のコピーボードの内容は利用できませんまたはサポートされていません。';

  @override
  String get clipboardTooLarge => 'このクリップボードの項目は大きすぎて保持できません。';

  @override
  String get clipboardPastePlainText => 'テキストとして貼り付け';

  @override
  String get clipboardClearAll => 'クリップボードの履歴をクリア';

  @override
  String get clipboardEntryText => 'テキスト';

  @override
  String get clipboardEntryRichText => '豊富なテキスト';

  @override
  String get clipboardEntryImage => '画像';

  @override
  String clipboardOrigin(String name) {
    return '$name からコピー';
  }

  @override
  String get localHistory => 'ローカル履歴';

  @override
  String get localHistoryEllipsis => 'ローカル履歴…';

  @override
  String get localHistoryDescription => '現在のドキュメントの保存されたおよび自動ローカルのバージョンを表示します。';

  @override
  String get findLocalHistoryEllipsis => 'ローカル履歴で検索…';

  @override
  String get findLocalHistoryDescription => 'ローカル履歴のドキュメントとリビジョンの内容を検索します。';

  @override
  String get localHistoryNoDocuments => 'まだローカル履歴を持つドキュメントはありません。';

  @override
  String get localHistoryNoRevisions => 'このドキュメントにはローカル履歴の修正はありません。';

  @override
  String get localHistorySelectedRevision => '選択されたリビジョン';

  @override
  String get localHistoryCurrentEditor => '現在の編集内容';

  @override
  String get localHistoryCurrentDisk => 'ディスク上の現在の内容';

  @override
  String get localHistoryMissingFile => '元のファイルが見つかりません。';

  @override
  String get localHistoryRestoreRevision => '変更を復元';

  @override
  String get localHistoryRestoreOriginalLocation => '元の位置に復元';

  @override
  String get localHistoryRestoreNewLocation => '新しい位置に復元…';

  @override
  String get localHistoryRestoreChange => '変更を復元';

  @override
  String get markdownMoveFailed => 'ファイルを移動できませんでした。移動元と移動先を確認して、もう一度お試しください。';

  @override
  String get localHistoryComparisonFailed => 'これらのバージョンを比較できませんでした。';

  @override
  String get localHistoryRestoreUnavailable => 'この変更は復元できません。比較が最新ではありません。';

  @override
  String get localHistoryComparisonSimplified =>
      'この大きな比較は簡略化されています。個別の変更の復元はできません。';

  @override
  String localHistoryOlderChange(String text) {
    return '以前の変更: $text';
  }

  @override
  String localHistoryCurrentChange(String text) {
    return '現在の変更: $text';
  }

  @override
  String get localHistoryDeleted => '削除';

  @override
  String get localHistoryUntitled => 'タイトルなし';

  @override
  String get localHistoryClearDocument => 'このドキュメントの履歴をクリアする';

  @override
  String get localHistoryClearAll => 'すべてのローカル履歴をクリアする';

  @override
  String get localHistoryClearDocumentTitle => 'ドキュメントの履歴をクリアしますか？';

  @override
  String get localHistoryClearAllTitle => 'すべてのローカル履歴をクリアしますか？';

  @override
  String get localHistoryClearConfirmation =>
      'これにより、保存されたバージョンが完全に削除されます。この操作は取り消せません。';

  @override
  String get localHistoryWarningIndexRebuilt =>
      'ローカル履歴のインデックスが破損し、正常なバージョンから再構築されました。';

  @override
  String localHistoryWarningUnsupportedFormat(String version) {
    return 'このローカル履歴ストアはサポートされていない形式 $version を使用しています。';
  }

  @override
  String localHistoryWarningUnavailable(String detail) {
    return 'ローカル履歴は利用できません: $detail';
  }

  @override
  String get localHistoryWarningRecordingDisabled =>
      '録音が無効になっているか、このパスは除外されています。復元する前に録音を再度有効にしてください。';

  @override
  String localHistoryWarningPathChange(String detail) {
    return 'ローカル履歴がパスの変更を記録できませんでした: $detail';
  }

  @override
  String localHistoryWarningDeletedPath(String detail) {
    return 'ローカル履歴は削除されたパスを保持できません: $detail';
  }

  @override
  String get localHistoryWarningRevisionMissing => '選択されたバージョンが存在しないか破損しています。';

  @override
  String localHistoryWarningRevisionRead(String detail) {
    return '選択されたバージョンを読み取ることができません: $detail';
  }

  @override
  String localHistoryWarningCapture(String detail) {
    return 'ローカル履歴は、このバージョンをキャプチャできません: $detail';
  }

  @override
  String localHistoryRevisionAt(String reason, String timestamp) {
    return '$reason・$timestamp';
  }

  @override
  String get localHistoryReasonBaseline => 'ベースライン';

  @override
  String get localHistoryReasonSaved => '保存';

  @override
  String get localHistoryReasonAutomaticCheckpoint => '自動チェックポイント';

  @override
  String get localHistoryReasonBeforeReload => 'リロード前';

  @override
  String get localHistoryReasonBeforeDiscard => '破棄前';

  @override
  String get localHistoryReasonBeforeRestore => '復元前';

  @override
  String get localHistoryReasonBeforeDelete => '削除前';

  @override
  String get localHistoryReasonExternalChange => '外部からの変更';

  @override
  String get settingsHistory => '履歴';

  @override
  String get settingsClipboardHistoryTitle => 'コピー＆ペースト履歴を収集';

  @override
  String get settingsClipboardHistoryDescription =>
      'このBusyMarkセッションでのコピー＆ペーストされたコンテンツのみを保持。';

  @override
  String get settingsLocalHistoryTitle => 'ローカル履歴を記録';

  @override
  String get settingsLocalHistoryDescription =>
      'このデバイスにドキュメントのバージョンを保存し、復元および比較。';

  @override
  String get settingsHistoryCheckpoint => '自動チェックポイント間隔';

  @override
  String get settingsHistoryRetention => '保管期間';

  @override
  String get settingsHistoryStorage => '最大ストレージ';

  @override
  String get settingsHistoryExcludedPaths => '除外されたパス';

  @override
  String get settingsHistoryExcludedPathsHint => '1行に1つの絶対パス';

  @override
  String settingsSecondsValue(int value) {
    return '$value 秒';
  }

  @override
  String settingsDaysValue(int value) {
    return '$value 日';
  }

  @override
  String settingsMebibytesValue(int value) {
    return '$value MiB';
  }

  @override
  String get spelling => 'スペルチェック';

  @override
  String get automaticSpelling => '自動スペルチェック';

  @override
  String get defaultSpellingLanguage => '既定のスペルチェック言語';

  @override
  String get projectSpellingLanguage => 'プロジェクトのスペルチェック言語';

  @override
  String get chooseSpellingLanguage => 'スペルチェック言語を選択';

  @override
  String get spellingLanguageUnsetStatus => '言語…';

  @override
  String get spellingOffStatus => 'スペルチェック オフ';

  @override
  String get checkSpelling => 'スペルチェック';

  @override
  String get ignoreSpellingOnce => '一度だけ無視';

  @override
  String get ignoreSpellingDocument => 'この文書ですべて無視';

  @override
  String get addPersonalSpellingWord => '個人辞書に追加';

  @override
  String get addProjectSpellingWord => 'プロジェクト辞書に追加';

  @override
  String get inheritSpellingLanguage => 'プロジェクトまたはアプリの言語を使用';

  @override
  String get disableDocumentSpelling => 'スペルチェックしない';

  @override
  String get importSpellingDictionary => '辞書をインポート';

  @override
  String get personalSpellingDictionary => '個人辞書';

  @override
  String get projectSpellingDictionary => 'プロジェクト辞書';

  @override
  String get noSpellingErrors => 'スペルミスはありません';

  @override
  String get noSpellingSuggestions => 'スペル候補はありません';

  @override
  String get spellingWordCheckFailed => 'この単語を確認できませんでした';

  @override
  String get spellingCheckFailed => 'スペルチェックに失敗しました';

  @override
  String get spellingSettingsLoadFailed => 'スペルチェックの設定を読み込めませんでした';

  @override
  String get retrySpellingSettings => 'スペルチェックの設定を再読み込み';

  @override
  String get spellingCheckIncomplete => 'スペルチェックが完了していません';

  @override
  String get spellingDictionaryNotInstalled => '辞書がインストールされていません';

  @override
  String spellingDictionaryNotInstalledForLanguage(String dictionary) {
    return '$dictionary の辞書がインストールされていません';
  }

  @override
  String spellingDictionaryNotInstalledWithSize(String size) {
    return '未インストール · $size';
  }

  @override
  String get spellingDictionaryInstalled => 'インストール済み';

  @override
  String get installSpellingDictionary => '辞書をインストール';

  @override
  String get removeSpellingDictionary => '辞書を削除';

  @override
  String get cancelSpellingDictionaryInstall => '辞書のダウンロードをキャンセル';

  @override
  String get retrySpellingDictionaryInstall => '辞書のインストールを再試行';

  @override
  String spellingDictionaryDownloading(String size) {
    return '$size をダウンロード中…';
  }

  @override
  String get spellingDictionaryValidating => '辞書を検証中…';

  @override
  String get spellingDictionaryInstallFailed => '辞書のインストールに失敗しました — 選択して再試行';

  @override
  String spellingDictionaryInstallPrompt(String dictionary, String size) {
    return '$dictionary（$size）をインストールしますか？インストール後は削除するまでオフラインで利用できます。';
  }

  @override
  String get spellingDictionaryUnavailable => '辞書を利用できません';

  @override
  String get spellingChecking => 'スペルを確認中…';

  @override
  String exportInvalidRange(String field, String minimum, String maximum) {
    return '$field: $minimum から $maximum の数値を入力してください。';
  }

  @override
  String get spellingDictionaryRecoveryConflict =>
      'スペルチェック辞書が外部で変更されました。復旧用コピーを保持しました。';

  @override
  String get windowMinimize => '最小化';

  @override
  String get windowMaximize => '最大化';

  @override
  String get windowRestore => '元に戻す';

  @override
  String get nextcloudNotes => 'Nextcloud Notes';

  @override
  String get nextcloudConnect => '接続';

  @override
  String get nextcloudReconnect => '再接続';

  @override
  String get nextcloudDisconnect => '切断';

  @override
  String get nextcloudServer => 'サーバーURL';

  @override
  String get nextcloudSignInBrowser => 'ブラウザーでログインを完了してください。';

  @override
  String get nextcloudFavorites => 'お気に入り';

  @override
  String get nextcloudNewNote => '新しいメモ';

  @override
  String get nextcloudSavedLocally => 'ローカルに保存済み・同期待ち';

  @override
  String get nextcloudSyncing => '同期中';

  @override
  String get nextcloudSynced => '同期済み';

  @override
  String get nextcloudOffline => 'オフライン';

  @override
  String get nextcloudLocked => 'サーバーでロック中';

  @override
  String get nextcloudReconnectRequired => '再接続が必要';

  @override
  String get nextcloudCreationUncertain => '作成結果が不明';

  @override
  String get nextcloudReadOnly => '読み取り専用';

  @override
  String get nextcloudTakeRemote => 'サーバー版を使用';

  @override
  String get nextcloudMerge => '統合';

  @override
  String get nextcloudDeleteNote => 'メモを削除しますか？';

  @override
  String get nextcloudWorkspaceReplaceUnavailable =>
      'Nextcloud Notesではワークスペース全体の置換は利用できません。各メモ内で置換してください。';

  @override
  String get nextcloudSaveLocalCopy => 'ローカルコピーを保存…';

  @override
  String get nextcloudDisconnectWarning =>
      'このアカウントを削除すると、この端末のキャッシュ済みメモと未同期の変更が削除されます。先に同期してサーバーに作業を保存してください。';

  @override
  String get nextcloudAttachmentRetryWarning =>
      '前回のアップロードが成功していた場合、再試行により未使用の添付ファイルがサーバーに残ることがあります。';

  @override
  String get nextcloudAttachmentReference => 'サーバー上の添付ファイル参照';

  @override
  String get nextcloudAddAttachment => '添付ファイルを追加…';

  @override
  String get nextcloudDeleteAttachmentWarning =>
      'この添付ファイルを削除すると、ノート内のリンクは利用できなくなります。保持されたデータはローカル履歴から復元できます。';

  @override
  String get nextcloudChooseConflictingAttributes => '競合する各属性の値を選択してください。';

  @override
  String get nextcloudUseServerNote => 'このサーバーノートを使用';

  @override
  String get nextcloudUseServerNoteExplanation =>
      'この下書きを選択したサーバーノートにリンクし、保持したローカル変更を同期します。リクエストの一致だけでは作成者を確認できません。';

  @override
  String get nextcloudExactCandidate => 'リクエストと完全一致。識別情報は未確認です。';

  @override
  String get nextcloudPossibleCandidate => '正規化されたリクエストと一致する可能性あり。識別情報は未確認です。';

  @override
  String get nextcloudSelectCandidate => '確認するサーバーノートを選択';

  @override
  String get nextcloudCreateSeparate => '別のノートを作成';

  @override
  String get nextcloudCreateSeparateWarning =>
      '最初のリクエストですでにサーバーノートが作成された可能性があります。保持したローカル作業から別のノートを作成します。重複の疑いがあるノートは削除されません。';

  @override
  String get wsSemanticFormats => '意味に基づく書式';

  @override
  String get wsUiControl => 'UI コントロール';

  @override
  String get wsFilePath => 'ファイル / パス';

  @override
  String get wsUiPath => 'UI パス';

  @override
  String get wsDefinitionList => '定義リスト';

  @override
  String get wsIncludeContent => '再利用可能なコンテンツを含める';

  @override
  String get wsVariableReference => '変数参照';

  @override
  String get wsConvertList => 'リストを手順に変換';

  @override
  String get wsElementProperties => '要素のプロパティ';

  @override
  String get wsTopicProperties => 'トピックのプロパティ';

  @override
  String get wsCollapsible => '折りたたみ可能';

  @override
  String get wsPublishedState => '公開時の初期状態';

  @override
  String get wsExpanded => '展開';

  @override
  String get wsCollapsed => '折りたたみ';

  @override
  String get wsCollapsedTitle => '折りたたみ時のタイトル';

  @override
  String get wsTerm => '用語';

  @override
  String get wsListLayout => 'リストのレイアウト';

  @override
  String get wsSyncGroup => '同期グループ';

  @override
  String get wsTabKey => 'タブのキー';

  @override
  String get wsSwitcherLabel => '切り替えラベル';

  @override
  String get wsNavigationElements => 'ナビゲーション要素';

  @override
  String get wsNavigationDepth => 'ナビゲーションの深さ';

  @override
  String get wsAddItem => '項目を追加';

  @override
  String get wsStep => 'ステップ';

  @override
  String get wsPropertyInvalid => '無効なプロパティ値';

  @override
  String get wsFilter => 'フィルター';

  @override
  String get wsIdentifier => '要素 ID';

  @override
  String get wsTldr => '要約 (TLDR)';

  @override
  String get wsFullLayout => '全幅';

  @override
  String get wsMediumLayout => '中幅 (1:2)';

  @override
  String get wsNarrowLayout => '狭い用語列';

  @override
  String get wsTitle => 'タイトル';

  @override
  String get wsSwitcherKey => '切り替えキー';

  @override
  String get nextcloudServerSettings => 'サーバーのNotes設定';

  @override
  String get nextcloudNotesPath => 'ノートフォルダーのパス';

  @override
  String get nextcloudFileSuffix => '新しいノートの拡張子';

  @override
  String get nextcloudServerSettingsExplanation =>
      'このサーバーのNotes設定は他のクライアントにも影響します。パスを変更してもファイルは移動せず、拡張子を変更しても既存のノートの名前は変わりません。';

  @override
  String get nextcloudSettingsSaved => 'サーバー設定を保存しました';

  @override
  String get nextcloudSettingsNormalized => 'サーバーが正規化した値で保存しました';

  @override
  String get nextcloudPendingUpload => '添付ファイルのアップロード待ち';

  @override
  String nextcloudServerCheck(String time) {
    return '前回のサーバー確認: $time';
  }

  @override
  String get nextcloudSettingsLoading => 'サーバー設定を読み込み中';

  @override
  String get nextcloudSettingsSaving => 'サーバー設定を保存中';

  @override
  String get nextcloudPreviousLocalEdit => '以前のローカル編集';

  @override
  String get nextcloudUsePreviousEdit => '以前の編集を使用';

  @override
  String get quickOpen => 'クイックオープン';

  @override
  String get notesAll => 'すべてのノート';

  @override
  String get notesUncategorized => '未分類';

  @override
  String get notesRecovery => '復元';

  @override
  String get notesRecentlyEdited => '最近編集した順';

  @override
  String get notesOldestEdited => '古い編集順';

  @override
  String get notesTitleAscending => 'タイトル昇順';

  @override
  String get notesTitleDescending => 'タイトル降順';

  @override
  String get notesMove => 'カテゴリに移動';

  @override
  String get notesRemoveFavorite => 'お気に入りを解除';

  @override
  String get notesOffline => 'オフラインで利用可能にする';

  @override
  String get notesOfflineRemove => 'オフライン保持を解除';

  @override
  String get notesIndexing => 'ノートを索引作成中…';

  @override
  String get notesSearchHelp =>
      '語句は AND で結合します。\"引用句\"、title:、category: を使えます。';

  @override
  String get notesSourceLocation => 'ソース位置';

  @override
  String get notesRecoveryHelp => '保持されたローカルノートとローカル履歴のみ。サーバーのごみ箱や履歴は利用できません。';

  @override
  String get notesImport => 'ノートをインポート';

  @override
  String get notesExport => 'ノートをエクスポート';

  @override
  String get notesImportDistinct => '別のノートとしてインポート';

  @override
  String get notesAvailableOffline => 'オフラインで利用可能';

  @override
  String get notesIncomplete => '不完全';

  @override
  String get notesSelected => '選択したノート';

  @override
  String get notesNoHistory => '保持された版がありません。履歴は無効、期限切れ、または消去済みの場合があります。';

  @override
  String get notesTextAvailable => 'テキストはローカルで利用可能';

  @override
  String get notesLocalVersion => 'ローカルの作業版';

  @override
  String get notesAttachments => '添付ファイル';

  @override
  String get notesSkipped => 'スキップ';

  @override
  String get notesFailed => '失敗';

  @override
  String get notesCompleted => '完了';

  @override
  String get notesImportNew => '新しいインポートを開始';

  @override
  String get notesImportResume => '中断したインポートを再開';

  @override
  String get notesImportAlreadyImported => 'この操作ではインポート済み';

  @override
  String get references => '参照';

  @override
  String get referenceIncoming => '被参照';

  @override
  String get referenceOutgoing => '参照先';

  @override
  String get referenceChooseTarget => 'リンク先を選択';

  @override
  String get referenceWholeDocument => '文書全体';

  @override
  String get referenceSourceLocation => '参照元の位置';

  @override
  String get referenceTargetLocation => '参照先の位置';

  @override
  String get referenceResolved => '解決済み';

  @override
  String get referenceMissing => '見つかりません';

  @override
  String get referenceAmbiguous => '曖昧';

  @override
  String get referenceUnavailable => 'このコンテキストでは利用できません';

  @override
  String get referenceUnsupported => '未対応';

  @override
  String get referenceNoPortableId => 'この参照先には確認済みの移植可能なノートURLがありません。';

  @override
  String get wsIncludeLines => '行を含める';

  @override
  String get wsIncludeSymbol => 'シンボルを含める';

  @override
  String get wsEmphasizeLines => '表示された行を強調';

  @override
  String get wsPropertiesReadOnly => 'この表示ではプロパティは読み取り専用です。';

  @override
  String get wsPropertiesProtected => 'この要素は保護されています。ソースを編集してください。';

  @override
  String get wsPropertiesConflict => '文書または要素が変わりました。下書きを戻して再選択してください。';

  @override
  String get wsPropertiesUnresolved => '現在、参照を解決できません。';

  @override
  String get wsUseDefault => '既定値を使用';

  @override
  String get wsPropertiesSelection => '単一の要素を選択してください。';

  @override
  String get wsImageDisplay => '画像の表示';

  @override
  String get wsImageThumbnail => 'クリック可能なサムネイル';

  @override
  String get wsEnabled => '有効';

  @override
  String get wsDisabled => '無効';

  @override
  String get wsWidth => '幅';

  @override
  String get wsHeight => '高さ';

  @override
  String get wsPropertiesInactive => '公開時の折りたたみが無効の場合、このプロパティは作用しません。';

  @override
  String get wsNavigationAll => 'タイトルのあるすべての要素';

  @override
  String get wsNavigationNone => 'ナビゲーションなし';

  @override
  String get wsNavigationCustom => 'カスタムナビゲーション';

  @override
  String get wsTitleOverride => 'タイトルの上書き';

  @override
  String get wsCompactLayout => 'コンパクト';

  @override
  String get wsWideLayout => 'ワイド';

  @override
  String get wsCodeSourceConflict =>
      'src を設定する前に、このブロック内に記述したコードを移動または削除してください。Writerside はソース参照がある空でないコードブロックを拒否します。';

  @override
  String get wsInherited => 'リストから継承';

  @override
  String get wsExternalImageSize =>
      'Writerside は外部画像のサイズを確実には設定できません。既存の寸法は確認して削除できます。';

  @override
  String get wsPropertiesNotSerialized => 'この変更はソースに反映されませんでした。下書きは保持されています。';

  @override
  String get wsListItem => 'リスト項目';

  @override
  String get wsSourceFile => 'ソースファイル';

  @override
  String get wsLinkTarget => 'リンク先';

  @override
  String get wsPreviewImage => 'プレビュー画像';

  @override
  String get wsIncludedElement => 'インクルードする要素';

  @override
  String get wsHelpModule => 'ヘルプモジュール';

  @override
  String get wsActionId => 'アクション ID';

  @override
  String get wsKeymapHelpInstance => 'キーマップのヘルプインスタンス';

  @override
  String get wsShowInSource => 'ソースで表示';

  @override
  String get wsOriginElement => '要素の指定値';

  @override
  String get wsOriginAncestor => '親要素';

  @override
  String get wsOriginModule => 'モジュールの既定値';

  @override
  String get wsOriginBuiltIn => '組み込みの既定値';

  @override
  String get wsOriginUnresolved => '未解決';

  @override
  String wsEffectiveProperty(String value, String origin) {
    return '有効値: $value — $origin';
  }

  @override
  String get wsElementSelector => '要素';

  @override
  String wsGeneratedAnchorValue(String anchor) {
    return '生成値: $anchor';
  }

  @override
  String wsDefaultProperty(String value) {
    return '既定値: $value';
  }

  @override
  String wsDefaultPropertyOrigin(String value, String origin) {
    return '既定値: $value · $origin';
  }

  @override
  String wsResolvedProperty(String value) {
    return '解決値: $value';
  }

  @override
  String get wsPropertyUnresolved => '未解決';

  @override
  String get wsModule => 'モジュール';

  @override
  String get wsParent => '親要素';

  @override
  String get wsListType => 'リストの種類';

  @override
  String get wsStartingNumber => '開始番号';

  @override
  String get wsListSorting => '並べ替え';

  @override
  String get wsLetteredList => '英字リスト';

  @override
  String get wsCheckboxList => 'チェックボックスリスト';

  @override
  String get wsMarkerlessList => 'マーカーなしのリスト';

  @override
  String get wsAscending => '昇順';

  @override
  String get wsDescending => '降順';

  @override
  String get wsNoSorting => '並べ替えなし';

  @override
  String get wsAsWritten => '記述どおり';

  @override
  String get wsSentenceCase => '文頭のみ大文字';

  @override
  String get wsTitleCase => 'タイトル形式';

  @override
  String get wsLowerCase => '小文字';

  @override
  String get wsUpperCase => '大文字';

  @override
  String get wsNativeMarkers => 'Markdown マーカー';

  @override
  String wsListMarkerStart(String number) {
    return '開始マーカー: $number';
  }

  @override
  String wsListLevel(String level) {
    return '階層 $level';
  }

  @override
  String get wsModuleCapsIgnored =>
      '固定されたビルダーはモジュールの <caps> ルールを無視します。ローカルの caps 属性または default-property を使用してください。';

  @override
  String get wsInsertElements => '要素を挿入';

  @override
  String get wsAdmonitionsAndQuotes => '注意書きと引用';

  @override
  String get wsSemanticText => 'セマンティックテキスト';

  @override
  String get wsPropertiesUnavailable => '確認中の要素は利用できません。続行するには要素を確認してください。';

  @override
  String get searchDocumentsCategory => 'ドキュメント';

  @override
  String get searchTopicsCategory => 'トピック';

  @override
  String get searchCurrentDocument => '現在のドキュメント';

  @override
  String get searchCurrentWorkspace => '現在のワークスペース';

  @override
  String get browseNotes => 'Nextcloud ノートを参照';

  @override
  String get searchActionsCommand => 'アクションを検索';

  @override
  String get searchDocumentsCommand => 'ドキュメントを検索';

  @override
  String get searchTopicsCommand => 'トピックを検索';

  @override
  String get searchRecentCommand => '最近の項目を検索';

  @override
  String get searchResourceUnavailable => 'このリソースは利用できません。';

  @override
  String get notesSync => 'ノートを同期';

  @override
  String get searchInWorkspace => 'ワークスペース内検索';

  @override
  String get searchCategory => '検索カテゴリ';

  @override
  String get clearHistorySearchScope => 'すべてのドキュメントの履歴を検索';

  @override
  String get searchInDocument => 'ドキュメント内を検索';

  @override
  String get searchDocumentHint => 'このドキュメントを検索…';

  @override
  String get searchWorkspaceHint => 'このワークスペースを検索…';

  @override
  String get searchOutlineHint => '見出しを検索…';

  @override
  String get searchHistoryHint => 'ローカル履歴を検索…';

  @override
  String get searchEnterText => '検索するテキストを入力';

  @override
  String get searchAccountUnavailable => 'アカウントを利用できません';

  @override
  String get searchDocumentsHint => 'ドキュメントを検索…';

  @override
  String get searchTopicsHint => 'トピックを検索…';

  @override
  String get searchRecentHint => '最近の項目を検索…';

  @override
  String get searchActionsHint => 'アクションを検索…';

  @override
  String get searchRequiresNotesWorkspace => 'ノートのワークスペースが必要です';

  @override
  String get searchSidebarLabel => '検索：';

  @override
  String get searchDocumentTextCategory => '文書のテキスト';

  @override
  String get searchWorkspaceTextCategory => 'ワークスペースのテキスト';

  @override
  String get searchHeadingsCategory => '見出し';

  @override
  String get shortcutUnassigned => '未割り当て';

  @override
  String get shortcutPressKeys => 'キーの組み合わせを押してください…';

  @override
  String get shortcutRecord => 'ショートカットを記録';

  @override
  String get shortcutRestoreAll => 'すべて既定に戻す';

  @override
  String get shortcutRestoreAllQuestion =>
      'すべてのアクションのショートカットを既定に戻しますか？独自の割り当ては削除されます。';

  @override
  String get settingsSaveFailed => '設定を保存できませんでした。再起動後も変更を保持するには、もう一度お試しください。';

  @override
  String get shortcutSaveFailed =>
      'ショートカットは有効ですが保存できませんでした。再起動後も保持するには保存を再試行してください。';

  @override
  String get shortcutRetry => '保存を再試行';

  @override
  String get shortcutChanged => '割り当てが変更されました。現在のショートカットを確認して再試行してください。';

  @override
  String get shortcutInvalid => 'この組み合わせはこのコンテキストでは割り当てられません。';

  @override
  String get shortcutSystemWarning =>
      'この組み合わせはデスクトップで使われている可能性があります。BusyMarkはシステムのショートカットを上書きできません。';

  @override
  String get shortcutConflicts => 'このショートカットは次のアクションと競合します：';

  @override
  String get shortcutRemove => '割り当てを削除';

  @override
  String get shortcutRestoreDefault => '既定に戻す';

  @override
  String get shortcutAssign => '割り当て';

  @override
  String get shortcutReassign => '再割り当て';

  @override
  String get shortcutContextApplication => 'アプリケーション';

  @override
  String get shortcutContextDocument => '文書の表示';

  @override
  String get shortcutContextEditor => 'エディターとソース';

  @override
  String get shortcutContextWritersideSource => 'Writersideのソース';

  @override
  String get shortcutContextWorkspace => 'ワークスペースの移動';

  @override
  String get shortcutContextTree => 'サイドバーのツリー';

  @override
  String get searchHeadingsCommand => '見出しを検索';

  @override
  String get shortcutFixed => 'エディターが管理するため、変更できません。';

  @override
  String get shortcutDefaultConflict => '既定のショートカットがカスタム割り当てと競合しています。';

  @override
  String get shortcutCurrentBinding => '現在のショートカット';

  @override
  String get shortcutProposedBinding => '新しいショートカット';

  @override
  String get notesActions => 'ノートの操作';

  @override
  String get noteActions => 'このノートの操作';

  @override
  String get noteProperties => 'ノートのプロパティ';

  @override
  String get notesExportAll => 'ノートをエクスポート · すべてのノート…';

  @override
  String get notesExportCategory => 'ノートをエクスポート · カテゴリ…';

  @override
  String get notesOfflineAll => 'オフラインで利用可能にする · すべてのノート';

  @override
  String get notesOfflineCategory => 'オフラインで利用可能にする · カテゴリ';

  @override
  String get notesOfflineRemoveAll => 'オフライン保持を解除 · すべてのノート';

  @override
  String get notesOfflineRemoveCategory => 'オフライン保持を解除 · カテゴリ';

  @override
  String get notesOfflinePause => 'ダウンロードを一時停止';

  @override
  String get notesOfflineResume => 'ダウンロードを再開';

  @override
  String get notesOfflineKeep => 'オフラインで利用可能にする';

  @override
  String get notesOfflineRetentionHelp =>
      'この要件を解除しても既存のキャッシュは削除されません。カテゴリやアカウントの要件により保持される場合があります。';

  @override
  String get notesOfflineBroader => 'このノートはカテゴリまたはアカウントの要件によっても保持されています。';

  @override
  String get notesOfflineExternal =>
      '外部メディアには接続が必要です。BusyMark はノート本文と対応する Notes の添付ファイルを保持します。';

  @override
  String get notesEmptyAll => 'ノートはまだありません。新しく作成してください。';

  @override
  String get notesEmptyFavorites => 'お気に入りのノートはありません。';

  @override
  String get notesEmptyCategory => 'このカテゴリにノートはありません。';

  @override
  String get notesEmptyUncategorized => '未分類のノートはありません。';

  @override
  String get notesEmptyRecovery => '復元できる保存済みノートはありません。';

  @override
  String get notesLoadFailed => 'Nextcloud Notes · 失敗. 再試行';

  @override
  String get notesOperationFailed =>
      '処理を完了できませんでした。下書きは保持されています。保存と競合を確認して再試行してください。';

  @override
  String get notesInspectionFailed => '添付ファイル · 失敗. 再試行';

  @override
  String get notesStartingConnection => 'Nextcloud への接続を開始中…';

  @override
  String get notesVerifyingConnection => 'ノートへのアクセスを確認中…';

  @override
  String get notesCancellingConnection => 'サインインをキャンセルして後処理中…';

  @override
  String get notesRemovingConnection => 'ローカルアカウントを削除中…';

  @override
  String get notesRemovedWarning =>
      'ローカルの Nextcloud アカウントを削除しました。アプリパスワードの失効は確認できませんでした。Nextcloud のセキュリティ設定で BusyMark のパスワードを削除してください。';

  @override
  String get notesBuffersNotSaved =>
      '開いているすべてのノートをローカルに保存できませんでした。ワークスペースで保存、競合、正規化を確認してください。ローカルの変更は Nextcloud との同期がまだ必要な場合があります。';

  @override
  String get notesSettingsLeave => '移動する前に Nextcloud 設定の変更を保存しますか？';

  @override
  String get notesSettingsLeaveHelp => 'サーバーのNotes設定 · 未保存の変更';

  @override
  String get notesSettingsReload => 'サーバー設定を再読み込み…';

  @override
  String get notesSettingsReloadHelp =>
      '再読み込みすると下書きが現在の Nextcloud 設定に置き換わります。下書きを破棄して再読み込みしますか？';

  @override
  String get notesSettingsRefreshFailed =>
      'Nextcloud は設定を受理しましたが、ノートの更新に失敗しました。表示値はサーバーが確認した値です。ノートから更新を再試行してください。';

  @override
  String get notesUnavailable => 'オフライン · テキストはローカルで利用可能 · ローカルに保存済み・同期待ち';

  @override
  String get notesStorageFull => 'Nextcloud の空き容量がありません。サーバーの容量を空けて再試行してください。';

  @override
  String get notesRejected =>
      'Nextcloud が変更を拒否しました。ノートを確認してローカルコピーを保存してから再試行してください。';

  @override
  String get notesThrottled => 'Nextcloud が待機を要求しました。指定された再試行時刻を過ぎると同期が再開します。';

  @override
  String get notesRecoveryRequired => '競合 · 比較';

  @override
  String get notesScanning => 'ファイルをスキャン中…';

  @override
  String get notesCancelling => 'キャンセル中… 現在の処理の終了を待っています。';

  @override
  String get notesCancelled => 'キャンセル済み';

  @override
  String get notesPartial => '一部完了';

  @override
  String get notesTransferFailed => '失敗. 再試行';

  @override
  String get notesImportPartialHelp =>
      '以前の項目はすでにローカルに保存されている場合があります。重複を防ぐため、このインポートを再開してください。';

  @override
  String get notesNotStarted => '未開始';

  @override
  String get notesCreated => '作成済み';

  @override
  String get notesRemoteDeleteUnavailable => 'サーバーURL · 未対応 · 削除 · 添付ファイル';

  @override
  String get notesCurrentText => '現在保持されているテキスト';

  @override
  String get notesRecovering => '新しいノートとして復元中…';

  @override
  String get notesReadOnlyHelp => '読み取り専用 · お気に入り · ローカルコピーを保存…';

  @override
  String get notesSort => 'ノートの並べ替え';

  @override
  String get notesPathRelative => 'ノートフォルダーのパスは Nextcloud ストレージからの相対パスです。';

  @override
  String get notesSettingsStale =>
      'Nextcloud の設定が変更されました。サーバーの値を再読み込みして確認してから下書きを置き換えてください。';

  @override
  String get notesDownloadsPaused => 'ダウンロードは一時停止中です';

  @override
  String get notesExportNotPublished => 'エクスポートは公開されませんでした。';

  @override
  String get notesKeyringUnavailable => 'デスクトップのキーリングを解除して再試行してください。';

  @override
  String get notesConnectFailed =>
      'Nextcloud Notes に接続できませんでした。サーバーのアドレスを確認して再試行してください。';

  @override
  String get notesAccountMismatch =>
      '同じ Nextcloud アカウントでサインインしてください。別のアカウントを接続するには現在のアカウントを先に削除してください。';

  @override
  String get notesLocalRemovalFailed =>
      'ローカルアカウントの後処理に失敗しました。削除を再試行できるようアカウントを保持しています。';

  @override
  String get notesTransferring => 'ノートを転送中…';

  @override
  String get notesTechnicalDetails => '技術情報';

  @override
  String get notesPauseRequirement => 'オフライン保持要件を一時停止';

  @override
  String get notesResumeRequirement => 'オフライン保持要件を再開';

  @override
  String get gitReturnToDocument => 'ドキュメントに戻る';

  @override
  String gitSnapshotLabel(String revision, String path) {
    return '読み取り専用スナップショット · $revision · $path';
  }

  @override
  String get gitNonUtf8FilenameMessage =>
      'このファイル名には UTF-8 以外のバイトが含まれています。Git の確認とステージングは利用できますが、ドキュメントエディターには UTF-8 のファイル名が必要です。';

  @override
  String get gitUiMergeInProgress => 'マージ中';

  @override
  String get gitUiRebaseInProgress => 'リベース中';

  @override
  String get gitUiCherryPickInProgress => 'チェリーピック中';

  @override
  String get gitUiRevertInProgress => 'リバート中';

  @override
  String get gitUiPatchApplicationInProgress => 'パッチ適用中';

  @override
  String get gitUiSquashMergeResultAwaitingCommit => 'スカッシュマージの結果はコミット待ちです';

  @override
  String get gitUiUnresolvedIndexConflicts => 'インデックスに未解決の競合があります';

  @override
  String get gitUiUnresolvedConflicts => ' · 未解決の競合';

  @override
  String get gitUiReviewOperation => '操作を確認';

  @override
  String get gitUiRefresh => '更新';

  @override
  String get gitUiCreateNamedStash => '名前付きスタッシュを作成';

  @override
  String get gitUiCreateStash => 'スタッシュを作成…';

  @override
  String get gitUiNoStashes => 'スタッシュはありません';

  @override
  String get gitUiSelectAStashToInspectItsChanges => '変更を確認するスタッシュを選択してください';

  @override
  String get gitUiStashedUntrackedFiles => 'スタッシュ内の未追跡ファイル';

  @override
  String get gitUiInspectStashedUntrackedFiles => 'スタッシュ内の未追跡ファイルを確認…';

  @override
  String get gitUiReinstateTheStashSStagedIndexStateWhenApplying =>
      '適用時にスタッシュのステージ済み・インデックス状態も復元';

  @override
  String get gitUiApplyAndRetain => '適用して保持';

  @override
  String get gitUiPop => '適用して削除…';

  @override
  String get gitUiCreateBranch => 'ブランチを作成…';

  @override
  String get gitUiDropStash => 'スタッシュを削除…';

  @override
  String get gitUiBranchFromStash => 'スタッシュからブランチを作成';

  @override
  String get gitUiCreateSwitchToABranchAtTheStashSOriginal =>
      'スタッシュの元の基点にブランチを作成して切り替え、その後適用します。元のスタッシュは、後で明示的に削除するまで保持されます。';

  @override
  String gitUiArg0ThisStash(String arg0) {
    return 'このスタッシュを$arg0しますか？';
  }

  @override
  String get gitUiTheOriginalStashIsRetainedIfApplyingConflicts =>
      '適用時に競合が発生した場合、元のスタッシュは保持されます。';

  @override
  String get gitUiDeletesThisStashEntryItsChangesAreNotApplied =>
      'このスタッシュ項目を削除します。変更は適用されません。';

  @override
  String get gitUiResolveTheUnmergedFilesGitHasNoStashContinueOr =>
      '未マージのファイルを解決してください。Git の stash に続行や中止のコマンドはなく、元のスタッシュは保持されます。';

  @override
  String get gitUiStashNameMessage => 'スタッシュの名前・メッセージ';

  @override
  String get gitUiStashContentAndResultingIndex => 'スタッシュする内容と適用後のインデックス';

  @override
  String get gitUiStashTrackedWorkingAndStagedChanges =>
      '追跡済みファイルの作業変更とステージ済み変更をスタッシュ';

  @override
  String get gitUiStashChangesLeaveStagedChangesInPlaceKeepIndex =>
      '変更をスタッシュし、ステージ済みの変更は残す (--keep-index)';

  @override
  String get gitUiStashOnlyStagedChangesStaged =>
      'ステージ済みの変更だけをスタッシュ (--staged)';

  @override
  String get gitUiIncludeUntrackedFiles => '未追跡ファイルを含める';

  @override
  String get gitUiAllEligiblePathsInThisRepository => 'このリポジトリ内の対象パスすべて';

  @override
  String get gitUiNoEligibleChangesForTheseStashOptions =>
      'このスタッシュ設定に該当する変更はありません。';

  @override
  String get gitUiSelectAtLeastOneEligiblePath => '対象パスを少なくとも1つ選択してください。';

  @override
  String get gitUiCreateStash2 => 'スタッシュを作成';

  @override
  String get gitUiCreateWorktree => 'ワークツリーを作成…';

  @override
  String get gitUiCreateACommitBeforeCreatingAWorktreeAtHEAD =>
      'HEADにワークツリーを作成する前にコミットしてください。';

  @override
  String get gitUiDetachedHEAD => '切り離された HEAD';

  @override
  String get gitUiCurrent => '現在 · ';

  @override
  String get gitUiLocked => 'ロック中 · ';

  @override
  String get gitUiOpenInBusyStack => 'BusyStackで開いている · ';

  @override
  String get gitUiStatusNotInspected => '状態は未確認です';

  @override
  String get gitUiDirty => '変更あり';

  @override
  String get gitUiClean => '変更なし';

  @override
  String get gitUiOpenWorkingFolder => '作業フォルダーを開く';

  @override
  String get gitUiMoveWorktree => 'ワークツリーを移動…';

  @override
  String get gitUiUnlock => 'ロック解除';

  @override
  String get gitUiLock => 'ロック';

  @override
  String get gitUiRemoveCleanWorktree => '変更のないワークツリーを削除…';

  @override
  String get gitUiReviewRemovalIncludingLocalChanges => 'ローカル変更を含む削除を確認…';

  @override
  String get gitUiNewWorktreeFolderName => '新しいワークツリーのフォルダー名';

  @override
  String get gitUiNewWorktreeBranch => '新しいワークツリーのブランチ';

  @override
  String gitUiCreateArg0Arg1WithANewLocalBranchAtArg2(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg2（$arg3）に新しいローカルブランチを作成し、$arg0/$arg1を作成します。';
  }

  @override
  String get gitUiDestinationFolderName => '移動先フォルダー名';

  @override
  String get gitUiRemoveWorktree => 'ワークツリーを削除しますか？';

  @override
  String
  get gitUiExplicitlyDiscardAllLocalTrackedUntrackedChangesInThisWorktree =>
      'このワークツリーの追跡済み・未追跡のローカル変更をすべて明示的に破棄します。ロック中または使用中のワークツリーは引き続き保護されます。';

  @override
  String get gitUiGitRefusesRemovalIfThereAreLocalChangesUntrackedFiles =>
      'ローカル変更、未追跡ファイル、またはロックがある場合、Gitは削除を拒否します。';

  @override
  String get gitUiDiscardLocalWorktreeContentsAndRemove =>
      'ローカルの内容を破棄してワークツリーを削除';

  @override
  String get gitUiRemoveCleanWorktree2 => '変更のないワークツリーを削除';

  @override
  String
  get gitUiExplicitlyRecurseIntoNestedSubmodulesForUpdatesSynchronization =>
      '更新・同期時にネストしたサブモジュールも明示的に再帰処理';

  @override
  String get gitUiNoRecordedSubmodules => '記録されたサブモジュールはありません';

  @override
  String get gitUiNotInitialized => '未初期化';

  @override
  String gitUiParentGitlinkArg0CheckedOutArg1(String arg0, String arg1) {
    return '親のgitlink: $arg0\nチェックアウト: $arg1\n';
  }

  @override
  String get gitUiDirtyNestedRepository => 'ネストしたリポジトリに変更あり';

  @override
  String get gitUiCleanNestedRepository => 'ネストしたリポジトリに変更なし';

  @override
  String get gitUiNestedStatusUnavailable => 'ネストした状態を取得できません';

  @override
  String get gitUiEnterNestedRepository => 'ネストしたリポジトリを開く';

  @override
  String get gitUiInitializeConfiguration => '設定を初期化';

  @override
  String get gitUiUpdateToParentSRecordedCommit => '親が記録したコミットに更新…';

  @override
  String get gitUiFollowConfiguredRemoteBranch => '設定されたリモートブランチを追跡…';

  @override
  String get gitUiSynchronizeConfiguredURLs => '設定されたURLを同期…';

  @override
  String get gitUiStageCurrentSubmodulePointerInParent => '現在のサブモジュール参照を親でステージ';

  @override
  String get gitUiParentAndSubmoduleCommitsPushesAndDirtyStateRemainSeparate =>
      '親とサブモジュールのコミット、プッシュ、変更状態はそれぞれ独立しています。閲覧だけでは初期化や更新を行いません。';

  @override
  String gitUiFetchAndCheckOutTheConfiguredRemoteBranchSCommit(String arg0) {
    return '設定されたリモートブランチのコミットをフェッチしてチェックアウトします。親が記録したgitlinkとは異なります。再帰: $arg0。';
  }

  @override
  String gitUiInitializeAsNeededAndCheckOutExactlyArg0RecursiveArg1(
    String arg0,
    String arg1,
  ) {
    return '必要に応じて初期化し、$arg0を正確にチェックアウトします。再帰: $arg1。';
  }

  @override
  String gitUiApplyTheReviewedSubmoduleConfigurationOperationRecursiveArg0(
    String arg0,
  ) {
    return '確認済みのサブモジュール設定操作を適用します。再帰: $arg0。';
  }

  @override
  String get gitUiApplySubmoduleOperation => 'サブモジュール操作を適用';

  @override
  String get gitUiInspectARecordedRevisionOrCreateARecoveryBranchReflog =>
      '記録されたリビジョンを確認するか、復旧用ブランチを作成します。reflogは任意の未保存・未追跡の内容を復元できません。';

  @override
  String get gitUiSelectAReflogEntry => 'reflog項目を選択';

  @override
  String get gitUiPreviousPage => '前のページ';

  @override
  String get gitUiNextPage => '次のページ';

  @override
  String get gitUiRecoveryBranchName => '復旧用ブランチ名';

  @override
  String gitUiCreatesABranchAtArg0WorkingFilesAndTheCurrent(String arg0) {
    return '$arg0にブランチを作成します。作業ファイルと現在のブランチは変更しません。';
  }

  @override
  String get gitUiCreateRecoveryBranch => '復旧用ブランチを作成…';

  @override
  String get gitUiReadOnlyRecoverySnapshot => '読み取り専用の復旧スナップショット';

  @override
  String get gitUiInspectSnapshot => 'スナップショットを確認…';

  @override
  String get gitUiReviewReset => 'リセットを確認…';

  @override
  String gitUiPageArg0(String arg0) {
    return 'ページ $arg0';
  }

  @override
  String get gitUiAGitTextHistoryMustOwnItsEditableField =>
      'Gitテキスト履歴には専用の編集フィールドが必要です。';

  @override
  String get gitUiEditHEADIndexWorkingTree => '編集 HEAD | インデックス | 作業ツリー…';

  @override
  String
  get gitUiTheReviewedIndexOrWorkingContentChangedRefreshThisComparison =>
      '確認したインデックスまたは作業内容が変更されました。ステージする前に比較を更新してください。';

  @override
  String get gitUiRefreshComparison => '比較を更新';

  @override
  String get gitUiPreviousChangedFile => '前の変更ファイル';

  @override
  String get gitUiNextChangedFile => '次の変更ファイル';

  @override
  String get gitUiPreviousDifference => '前の差分';

  @override
  String get gitUiNextDifference => '次の差分';

  @override
  String get gitUiComparisonMode => '比較モード';

  @override
  String get gitUiSideBySide => '左右に並べる';

  @override
  String get gitUiUnified => '統合表示';

  @override
  String get gitUiDiffDisplayOptions => '差分表示の設定';

  @override
  String get gitUiWrap => '折り返し';

  @override
  String get gitUiWords => '単語';

  @override
  String get gitUiCollapseContext => '変更のない行を折りたたむ';

  @override
  String get gitUiIgnoreWhitespace => '空白を無視';

  @override
  String get gitUiSearchComparison => '比較を検索';

  @override
  String get gitUiSearch => '検索';

  @override
  String get gitUiCloseSearch => '検索を閉じる';

  @override
  String get gitUiStagingActions => 'ステージ操作';

  @override
  String get gitUiStagingActions2 => 'ステージ操作…';

  @override
  String get gitUiUnstageSelectedChangedLines => '選択した変更行のステージを解除';

  @override
  String get gitUiStageSelectedChangedLines => '選択した変更行をステージ';

  @override
  String get gitUiUnstageWholeFile => 'ファイル全体のステージを解除';

  @override
  String get gitUiStageWholeFile => 'ファイル全体をステージ';

  @override
  String gitUiArg0WhitespaceOnlyChangedLinesHiddenShowExactChanges(
    String arg0,
  ) {
    return '空白のみの変更行 $arg0 行を非表示 · 正確な変更を表示';
  }

  @override
  String gitUiArg0ChangedLinesSelectedDisplaySettingsNeverAlterTheStaged(
    String arg0,
  ) {
    return '変更行 $arg0 行を選択';
  }

  @override
  String get gitUiReadOnlyComparisonCopyTextOrAdjustDisplaySettings =>
      '読み取り専用の比較 · テキストのコピーや表示設定の変更ができます。';

  @override
  String get gitUiNoFinalNewline => ' · 末尾に改行なし';

  @override
  String gitUiArg0Arg1Arg2BytesArg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0 · $arg1 · $arg2 バイト$arg3';
  }

  @override
  String get gitUiTextComparisonIsUnavailableForTheseContents =>
      'この内容はテキスト比較できません。';

  @override
  String get gitUiThisComparisonExceedsTheBoundedTextReviewLimitTheContents =>
      'この比較はテキストレビューの上限を超えています。内容が同一であるとは判定していません。';

  @override
  String get gitUiTheComparedContentsAreIdentical => '比較した内容は同一です。';

  @override
  String get gitUiUnstage => 'ステージ解除';

  @override
  String get gitUiStage => 'ステージ';

  @override
  String gitUiArg0ChangedLine(String arg0) {
    return '変更行 $arg0';
  }

  @override
  String get gitUiContext => '前後の行';

  @override
  String get gitUiExpandUnchangedContext => '変更のない前後の行を展開';

  @override
  String get gitUiUnstageThisHunk => 'このハンクのステージを解除';

  @override
  String get gitUiStageThisHunk => 'このハンクをステージ';

  @override
  String gitUiEditStagedContentArg0(String arg0) {
    return 'ステージ済み内容を編集 · $arg0';
  }

  @override
  String get gitUiWritingReviewedIndexResult => '確認済みインデックス結果を書き込み中';

  @override
  String get gitUiHead => 'HEAD';

  @override
  String get gitUiIndex => 'インデックス';

  @override
  String get gitUiWorkingTree => '作業ツリー';

  @override
  String gitUiHeadArg0(String arg0) {
    return 'HEAD · $arg0';
  }

  @override
  String get gitUiIndexEditableUTF8Blob => 'インデックス · 編集可能なUTF-8 blob';

  @override
  String get gitUiUndo => '元に戻す';

  @override
  String get gitUiRedo => 'やり直し';

  @override
  String get gitUiReloadIndexReview => 'インデックスのレビューを再読み込みしますか？';

  @override
  String get gitUiReloadTheCurrentHEADIndexAndWorkingVersionsThisReplaces =>
      '現在のHEAD、インデックス、作業内容を再読み込みします。未保存のインデックス編集の下書きは置き換えられます。';

  @override
  String get gitUiReplaceDraftAndReload => '下書きを置き換えて再読み込み';

  @override
  String get gitUiReloadVersions => 'バージョンを再読み込み…';

  @override
  String get gitUiWriteEditedResultToThisIndexEntry => '編集結果をこのインデックス項目に書き込む';

  @override
  String get gitUiWorkingFilesRemainOnDiskReviewTheEditedIndexBefore =>
      '作業ファイルはディスク上に残ります。適用する前に編集したインデックスを確認してください。';

  @override
  String get gitUiReviewIndexTextFormatChanges => 'インデックスのテキスト形式変更を確認';

  @override
  String gitUiUpdateOnlyTheReviewedIndexEntryForArg0Arg1(
    String arg0,
    String arg1,
  ) {
    return '確認済みの$arg0のインデックス項目だけを更新します。\n\n$arg1';
  }

  @override
  String get gitUiWriteReviewedIndexResult => '確認済みインデックス結果を書き込む';

  @override
  String get gitUiTheEditedResultChangedDuringFormatReviewReviewItAgain =>
      '形式の確認中に編集結果が変更されました。再度確認してください。';

  @override
  String get gitUiSynchronizeScrolling => 'スクロールを同期';

  @override
  String get gitUiReadOnlyRevisionContent => '読み取り専用のリビジョン内容';

  @override
  String get gitUiEditableIndexContent => '編集可能なインデックス内容';

  @override
  String get gitUiTheRequestedRevisionIsOutsideTheCurrentFiltersResetFilters =>
      '指定したリビジョンは現在のフィルターの対象外です。表示するにはフィルターをリセットしてください。';

  @override
  String get gitUiFilterLog => 'ログを絞り込む';

  @override
  String get gitUiFilters => 'フィルター…';

  @override
  String gitUiFiltersCount(String count) {
    return 'フィルター（$count）…';
  }

  @override
  String get gitUiMessage => 'メッセージ…';

  @override
  String get gitUiAuthor => '作成者…';

  @override
  String get gitUiPath => 'パス…';

  @override
  String get gitUiDate => '日付…';

  @override
  String get gitUiMessageFilter => 'メッセージフィルター';

  @override
  String get gitUiAuthorFilter => '作成者フィルター';

  @override
  String get gitUiPathFilter => 'パスフィルター';

  @override
  String get gitUiMessage2 => 'メッセージ';

  @override
  String get gitUiAuthor2 => '作成者';

  @override
  String get gitUiPath2 => 'パス';

  @override
  String get gitUiDateFilter => '日付フィルター…';

  @override
  String get gitUiResetFilters => 'フィルターをリセット';

  @override
  String get gitUiRefreshLog => 'ログを更新';

  @override
  String get gitUiGoToCommitReference => 'コミット・参照へ移動…';

  @override
  String get gitUiBackToHEAD => 'HEAD に戻る';

  @override
  String get gitUiOrderedCherryPick => '順序付きチェリーピック';

  @override
  String gitUiReviewCherryPickArg0(String arg0) {
    return 'チェリーピックを確認（$arg0）…';
  }

  @override
  String get gitUiCompareTwoSelectedRevisions => '選択した2つのリビジョンを比較…';

  @override
  String get gitUiToggleBranchesPane => 'ブランチペインの表示切り替え';

  @override
  String get gitUiFilterBranchesAndTags => 'ブランチとタグを絞り込む';

  @override
  String gitUiCommitArg0(String arg0) {
    return 'コミット $arg0';
  }

  @override
  String get gitUiCommitDetails => 'コミットの詳細';

  @override
  String gitUiReferenceArg0(String arg0) {
    return '参照: $arg0';
  }

  @override
  String get gitUiSelectThisCommit => 'このコミットを選択';

  @override
  String get gitUiBranchOrTag => 'ブランチまたはタグ';

  @override
  String get gitUiAllReferences => 'すべての参照';

  @override
  String get gitUiLocal => 'ローカル';

  @override
  String get gitUiRemote => 'リモート';

  @override
  String get gitUiTags => 'タグ';

  @override
  String get gitUiNoCommitsMatchTheCurrentFilters => '現在のフィルターに一致するコミットはありません。';

  @override
  String get gitUiObjectID => 'オブジェクトID';

  @override
  String get gitUiSubjectReferences => '件名・参照';

  @override
  String get gitUiDate2 => '日付';

  @override
  String get gitUiGitCommits => 'Gitコミット';

  @override
  String get gitUiParents => '親コミット';

  @override
  String gitUiArg0Parents(String arg0) {
    return '親 $arg0 個';
  }

  @override
  String get gitUiLoadMoreCommits => 'コミットをさらに読み込む';

  @override
  String get gitUiLoadingChangedFiles => '変更ファイルを読み込み中';

  @override
  String get gitUiNoChangedFiles => '変更ファイルはありません';

  @override
  String get gitUiSelectACommit => 'コミットを選択';

  @override
  String gitUiCompareParentArg0Arg1(String arg0, String arg1) {
    return '親 $arg0 と比較: $arg1';
  }

  @override
  String get gitUiChangedFiles => '変更されたファイル';

  @override
  String gitUiAuthorArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return '作成者: $arg0 <$arg1>\n$arg2';
  }

  @override
  String gitUiCommitterArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'コミッター: $arg0 <$arg1>\n$arg2';
  }

  @override
  String get gitUiShallowPartialBoundaryAParentObjectIsUnavailable =>
      '浅い・部分的な履歴の境界: 親オブジェクトを取得できません。';

  @override
  String get gitUiParentIsOutsideThisPageOrAShallowBoundary =>
      '親はこのページの外、または浅い履歴の境界の外にあります。';

  @override
  String gitUiParentArg0(String arg0) {
    return '親コミット $arg0';
  }

  @override
  String get gitUiCommitActions => 'コミット操作…';

  @override
  String get gitUiEmptyTree => '空のツリー';

  @override
  String get gitUiCreateBranch2 => 'ブランチを作成';

  @override
  String get gitUiCreateTag => 'タグを作成';

  @override
  String get gitUiCompareRevisions => 'リビジョンを比較';

  @override
  String get gitUiOpenSnapshot => 'スナップショットを開く';

  @override
  String get gitUiRevertCommit => 'コミットをリバート';

  @override
  String get gitUiInteractiveRebaseAfterThisBoundary => 'この境界より後を対話的にリベース';

  @override
  String get gitUiResetCurrentBranch => '現在のブランチをリセット';

  @override
  String get gitUiGoToCommitReference2 => 'コミット・参照へ移動';

  @override
  String get gitUiEnterACommitIDOrReferenceToRevealInLog =>
      'ログに表示するコミットIDまたは参照を入力してください。';

  @override
  String get gitUiTheRequestedRevisionIsUnavailable => '指定したリビジョンを取得できません。';

  @override
  String
  get gitUiRepositoryMetadataIsReadOnlyBranchInspectionAndComparisonRemain =>
      'リポジトリのメタデータは読み取り専用です。ブランチの確認と比較は利用できます。';

  @override
  String get gitUiWorkingFilesAreUnavailableOrReadOnlyBranchSwitchingAnd =>
      '作業ファイルは取得できないか、読み取り専用です。ブランチの切り替えとマージは利用できません。';

  @override
  String get gitUiSearchBranchesAndTags => 'ブランチとタグを検索';

  @override
  String get gitUiNewBranch => '新しいブランチ…';

  @override
  String get gitUiLocalBranches => 'ローカルブランチ';

  @override
  String get gitUiRemoteBranches => 'リモートブランチ';

  @override
  String gitUiTracksArg0(String arg0) {
    return '追跡先 $arg0';
  }

  @override
  String gitUiCheckedOutAtArg0(String arg0) {
    return 'チェックアウト先 $arg0';
  }

  @override
  String get gitUiRefreshingBranchMetadata => 'ブランチのメタデータを更新中';

  @override
  String gitUiSwitchToArg0(String arg0) {
    return '$arg0に切り替え';
  }

  @override
  String get gitUiOpenOccupiedWorktree => '使用中のワークツリーを開く';

  @override
  String get gitUiCreateLocalTrackingBranch => 'ローカル追跡ブランチを作成…';

  @override
  String get gitUiCompareToCurrentHEAD => '現在の HEAD と比較';

  @override
  String get gitUiMergeIntoCurrentBranch => '現在のブランチにマージ…';

  @override
  String get gitUiRename => '名前を変更…';

  @override
  String get gitUiChangeUpstream => '上流を変更…';

  @override
  String get gitUiDelete => '削除…';

  @override
  String get gitUiDeleteFromRemote => 'リモートから削除…';

  @override
  String gitUiActionsForArg0(String arg0) {
    return '$arg0の操作';
  }

  @override
  String get gitUiLocalBranchName => 'ローカルブランチ名';

  @override
  String gitUiCreateAtArg0TheNewBranchWillBeCheckedOut(String arg0) {
    return '$arg0に作成します。新しいブランチにチェックアウトします。';
  }

  @override
  String gitUiTheLocalBranchWillTrackArg0AndBeCheckedOut(String arg0) {
    return 'ローカルブランチは$arg0を追跡し、そのブランチにチェックアウトします。';
  }

  @override
  String get gitUiChooseRemoteForDeletion => '削除対象のリモートを選択';

  @override
  String get gitUiDeleteRemoteReference => 'リモート参照を削除';

  @override
  String gitUiMergeArg0IntoArg1(String arg0, String arg1) {
    return '$arg0を$arg1にマージ';
  }

  @override
  String gitUiRenameArg0(String arg0) {
    return '$arg0の名前を変更';
  }

  @override
  String gitUiUpstreamForArg0(String arg0) {
    return '$arg0の上流';
  }

  @override
  String get gitUiNoUpstream => '上流ブランチなし';

  @override
  String gitUiDeleteArg0(String arg0) {
    return '$arg0を削除しますか？';
  }

  @override
  String gitUiArg0TargetArg1LocalDeletionOnlyAnUnmergedBranchIs(
    String arg0,
    String arg1,
  ) {
    return '$arg0\n対象 $arg1\nローカルのみの削除です。未マージのブランチは削除できません。';
  }

  @override
  String get gitUiDelete2 => '削除';

  @override
  String gitUiDeleteUnmergedBranchArg0(String arg0) {
    return '未マージのブランチ$arg0を削除しますか？';
  }

  @override
  String gitUiArg0GitReportsThisBranchIsNotFullyMergedExplicitly(String arg0) {
    return '$arg0\nGitによると、このブランチは完全にマージされていません。コミットを確認してからローカル参照を明示的に削除してください。リモートのコピーは変更しません。';
  }

  @override
  String get gitUiDeleteUnmergedLocalBranch => '未マージのローカルブランチを削除';

  @override
  String gitUiDestinationArg0Arg1(String arg0, String arg1) {
    return 'マージ先: $arg0 · $arg1';
  }

  @override
  String get gitUiSourceBranchOrTag => 'マージ元のブランチまたはタグ';

  @override
  String get gitUiMergePolicy => 'マージ方針';

  @override
  String get gitUiFastForwardWhenPossible => '可能な場合は早送り';

  @override
  String get gitUiAlwaysCreateAMergeCommit => '常にマージコミットを作成';

  @override
  String get gitUiFastForwardOnly => '早送りのみ';

  @override
  String get gitUiSquashIntoStagedChanges => 'ステージ済み変更にスカッシュ';

  @override
  String get gitUiStopBeforeCreatingTheMergeCommit => 'マージコミットの作成前に停止';

  @override
  String get gitUiFastForwardIsDisabledSoHEADCannotMoveBeforeReview =>
      '確認前にHEADが移動しないよう、早送りを無効にしています。';

  @override
  String get gitUiLeavesStagedChangesForASeparateCommitThisIsNot =>
      '別途コミットするため、ステージ済み変更を残します。継続中のマージにはなりません。';

  @override
  String get gitUiConflictsRemainAvailableInTheSharedResolutionWorkspace =>
      '競合は共通の競合解決ワークスペースで確認できます。';

  @override
  String get gitUiAddRemote => 'リモートを追加…';

  @override
  String gitUiFetchArg0PushArg1(String arg0, String arg1) {
    return 'フェッチ: $arg0\nプッシュ: $arg1';
  }

  @override
  String get gitUiRemoveRemote => 'リモートを削除…';

  @override
  String get gitUiChangeFetchURL => 'フェッチURLを変更…';

  @override
  String get gitUiAddPushDestination => 'プッシュ先を追加…';

  @override
  String get gitUiRemovePushDestination => 'プッシュ先を削除…';

  @override
  String gitUiManageArg0(String arg0) {
    return '$arg0を管理';
  }

  @override
  String get gitUiRemoteName => 'リモート名';

  @override
  String get gitUiNewRemoteName => '新しいリモート名';

  @override
  String get gitUiRepositoryURLOrLocalSource => 'リポジトリURLまたはローカルの取得元';

  @override
  String get gitUiEnterTheExactReviewedDestinationToRemove =>
      '削除する確認済みの宛先を正確に入力してください。';

  @override
  String get gitUiCredentialsAreSuppliedByConfiguredHelpersOrAPrivatePrompt =>
      '認証情報は設定済みのヘルパーまたは非公開のプロンプトで取得します。';

  @override
  String gitUiRemoveRemoteArg0(String arg0) {
    return 'リモート$arg0を削除しますか？';
  }

  @override
  String
  get gitUiRemovesLocalRemoteConfigurationAndTrackingReferencesItDoesNot =>
      'ローカルのリモート設定と追跡参照を削除します。サーバーのリポジトリは削除しません。';

  @override
  String get gitUiRemoveRemote2 => 'リモートを削除';

  @override
  String get gitUiCommitScopeEntireRepository => 'コミット範囲: リポジトリ全体';

  @override
  String get gitUiCachedTracking => 'キャッシュ済みの追跡情報';

  @override
  String get gitUiAmendLastCommit => '直前のコミットを修正';

  @override
  String get gitUiConfiguredHooksAndSigningAreRespected =>
      '設定されたフックと署名設定に従います。';

  @override
  String get gitUiRewritesTheSelectedHEADCommitRemoteTrackingCannotProveIt =>
      '選択したHEADコミットを書き換えます。リモート追跡情報だけでは未公開とは証明できません。';

  @override
  String get gitUiRepository => 'リポジトリ';

  @override
  String gitUiDetachedArg0(String arg0) {
    return '切り離された$arg0';
  }

  @override
  String get gitUiLog => 'ログ';

  @override
  String get gitUiRepositoryActions => 'リポジトリ操作';

  @override
  String gitUiCachedTrackingUpstreamAheadAheadBehindBehind(
    String upstream,
    String ahead,
    String behind,
  ) {
    return 'キャッシュされた追跡情報 · $upstream · $ahead 先行 · $behind 遅延';
  }

  @override
  String get gitUiBareRepositoryNoWorkingTreeOpenLogToInspectIts =>
      'ベアリポジトリ · 作業ツリーはありません。履歴を確認するにはログを開いてください。';

  @override
  String get gitUiReadOnlyRepositoryStagingAndCommitsAreUnavailable =>
      '読み取り専用リポジトリ · ステージとコミットは利用できません。';

  @override
  String get gitUiRepositoryStatusUnavailable => 'リポジトリの状態を取得できません';

  @override
  String gitUiAmendRevision(String revision) {
    return '$revisionを修正';
  }

  @override
  String get gitUiAddSignOffTrailer => 'サインオフの末尾行を追加';

  @override
  String get gitUiUseConfiguredSigningPolicy => '設定済みの署名方針を使用';

  @override
  String get gitUiCryptographicallySignThisCommit => 'このコミットに暗号署名する';

  @override
  String get gitUiDoNotSignThisCommit => 'このコミットには署名しない';

  @override
  String get gitUiRecentCommitMessages => '最近のコミットメッセージ…';

  @override
  String get gitUiUseConfiguredCommitTemplate => '設定済みのコミットテンプレートを使用…';

  @override
  String get gitUiAuthorIdentityAndConfiguredHooks => '作成者情報と設定済みのフック…';

  @override
  String get gitUiDraftMessage => 'メッセージの下書きを作成…';

  @override
  String get gitUiCommitOptions => 'コミットのオプション';

  @override
  String gitUiDraftRetainedInMemorySavingItFailedArg0(String arg0) {
    return '下書きはメモリに保持されています。保存に失敗しました。$arg0';
  }

  @override
  String get gitUiCommitMessage => 'コミットメッセージ';

  @override
  String get gitUiGitOperationInProgress => 'Git操作の実行中';

  @override
  String get gitUiCancel => 'キャンセル';

  @override
  String get gitUiAmendStaged => 'ステージ済み内容で修正';

  @override
  String gitUiCommitStagedCount(String count) {
    return 'ステージ済み内容をコミット（$count）';
  }

  @override
  String get gitUiCommitAndPush => 'コミットしてプッシュ';

  @override
  String get gitUiNoReadableCommitTemplateIsConfigured =>
      '読み取り可能なコミットテンプレートが設定されていません。';

  @override
  String get gitUiCommitIdentityAndHooks => 'コミット作成者情報とフック';

  @override
  String get gitUiRecentMessages => '最近のメッセージ';

  @override
  String get gitUiReplaceMessageDraft => 'メッセージの下書きを置き換えますか？';

  @override
  String get gitUiReplaceTheExistingCommitMessageWithTheSelectedMessage =>
      '現在のコミットメッセージを選択したメッセージで置き換えますか？';

  @override
  String get gitUiReplaceDraft => '下書きを置き換え';

  @override
  String gitUiLocalCommitArg0Exists(String arg0) {
    return 'ローカルコミット$arg0が存在します。';
  }

  @override
  String gitUiLocalCommitArg0ExistsReviewLogBeforeAttemptingAnotherCommit(
    String arg0,
  ) {
    return 'ローカルコミット$arg0が存在します。再度コミットする前にログを確認してください。メッセージの下書きは保持されています。';
  }

  @override
  String get gitUiCommitAuthorName => 'コミット作成者の名前';

  @override
  String get gitUiCommitAuthorEmail => 'コミット作成者のメールアドレス';

  @override
  String get gitUiConfiguredDefault => '設定済みの既定値';

  @override
  String get gitUiOpenpgp => 'OpenPGP';

  @override
  String gitUiSigningArg0Arg1(String arg0, String arg1) {
    return '署名: $arg0 · $arg1';
  }

  @override
  String gitUiConfiguredHooksArg0(String arg0) {
    return '設定済みのフック: $arg0';
  }

  @override
  String get gitUiASignOffTrailerIsAStatementInTheMessage =>
      'サインオフの末尾行はメッセージ内の表明であり、暗号署名とは別です。作成者情報はこのリポジトリの設定にのみ保存され、下書きは保持されます。';

  @override
  String get gitUiSaveRepositoryIdentity => 'リポジトリの作成者情報を保存';

  @override
  String get gitUiStaged => 'ステージ済み';

  @override
  String get gitUiUntracked => '未追跡';

  @override
  String get gitUiUnstaged => '未ステージ';

  @override
  String get gitUiConflicts => '競合';

  @override
  String get gitUiNoChanges => '変更はありません';

  @override
  String get gitUiRepositoryChangeTree => 'リポジトリ変更ツリー';

  @override
  String get gitUiChanges => '変更';

  @override
  String gitUiGroupCount(String group, String count) {
    return '$group（$count）';
  }

  @override
  String get gitUiExpand => '展開';

  @override
  String get gitUiCollapse => '折りたたむ';

  @override
  String get gitUiUnstageFile => 'ファイルのステージを解除';

  @override
  String get gitUiStageFile => 'ファイルをステージ';

  @override
  String get gitUiExpandGroup => 'グループを展開';

  @override
  String get gitUiCollapseGroup => 'グループを折りたたむ';

  @override
  String get gitUiReviewDifference => '差分を確認';

  @override
  String get gitUiUnstageSelectedFiles => '選択したファイルのステージを解除';

  @override
  String get gitUiStageSelectedFiles => '選択したファイルをステージ';

  @override
  String get gitUiFileHistoryAndBlame => 'ファイル履歴と注釈…';

  @override
  String get gitUiDeleteUntrackedFile => '未追跡ファイルを削除…';

  @override
  String get gitUiDiscardUnstagedChange => '未ステージの変更を破棄…';

  @override
  String get gitUiFileHistory => 'ファイル履歴';

  @override
  String gitUiDiscardUnstagedArg0(String arg0) {
    return '未ステージの$arg0を破棄しますか？';
  }

  @override
  String gitUiArg0BytesArg1ReplacesWorkingContentWithTheIndexOr(
    String arg0,
    String arg1,
  ) {
    return '$arg0 バイト · $arg1\n作業内容をインデックスの内容で置き換えるか、この未追跡ファイルを削除します。ステージ済み内容は保持します。アプリ内の未保存文書を先に確認してください。';
  }

  @override
  String get gitUiDeleteUntrackedFile2 => '未追跡ファイルを削除';

  @override
  String get gitUiDiscardWorkingChange => '作業変更を破棄';

  @override
  String gitUiDeleteREMOTEReferenceArg0(String arg0) {
    return 'リモート参照$arg0を削除';
  }

  @override
  String get gitUiThisRemovesTheReferenceOnEveryActualPushDestinationListed =>
      '以下に示す実際のプッシュ先すべてで参照を削除します。ローカルのブランチとタグは保持されます。想定される先端はこのレビューに固定されます。';

  @override
  String get gitUiReferenceDoesNotExist => '参照が存在しません';

  @override
  String gitUiArg0ExpectedTipArg1(String arg0, String arg1) {
    return '$arg0\n想定される先端: $arg1';
  }

  @override
  String get gitUiRemoteDeletionCompleted => 'リモートからの削除が完了しました。';

  @override
  String gitUiDeleteArg0FromTheRemote(String arg0) {
    return 'リモートから$arg0を削除しますか？';
  }

  @override
  String get gitUiTheExactDestinationTipsShownAboveWillBeRemovedAny =>
      '上に示す宛先の先端を正確に削除します。リモートの先端が変更されていたら停止し、再確認を求めます。';

  @override
  String get gitUiReviewAndDeleteFromRemote => 'リモートからの削除を確認…';

  @override
  String get gitUiDestinationReference => '宛先の参照';

  @override
  String get gitUiReviewDestinations => '宛先を確認';

  @override
  String get gitUiNewRemoteBranch => '新しいリモートブランチ';

  @override
  String gitUiArg0Arg1ExpectedArg2(String arg0, String arg1, String arg2) {
    return '$arg0\n$arg1 · 期待値: $arg2';
  }

  @override
  String get gitUiADestinationHasCommitsThatAreUnavailableLocallyFetchThat =>
      '宛先にローカルで取得できないコミットがあります。送信履歴を確認する前に、確認済みの宛先をフェッチしてください。';

  @override
  String get gitUiFetchReviewedDestination => '確認済みの宛先をフェッチ';

  @override
  String get gitUiChooseADestinationAndReviewTheOutgoingCommits =>
      '宛先を選択し、送信するコミットを確認してください。';

  @override
  String get gitUiNoOutgoingCommits => '送信するコミットはありません';

  @override
  String get gitUiSelectAnOutgoingCommit => '送信するコミットを選択';

  @override
  String get gitUiLoadMoreOutgoingCommits => '送信するコミットをさらに読み込む';

  @override
  String get gitUiSetThisDestinationAsUpstream => 'この宛先を上流に設定';

  @override
  String get gitUiChooseExactTagsToPublish => '公開するタグを個別に選択';

  @override
  String get gitUiTagsNone => 'タグ: なし';

  @override
  String gitUiTagsArg0Selected(String arg0) {
    return 'タグ: $arg0 個を選択';
  }

  @override
  String gitUiPublishExactlyArg0(String arg0) {
    return '公開対象: $arg0';
  }

  @override
  String get gitUiPushCompletedTheLocalCommitRemainsAvailableInLog =>
      'プッシュが完了しました。ローカルコミットはログで引き続き確認できます。';

  @override
  String get gitUiForceRequiresTheExactDestinationTipsShownInThisReview =>
      '強制プッシュには、この確認画面に表示された送信先の先端リビジョンとの完全一致が必要です。';

  @override
  String get gitUiForceWithReviewedLease => '確認済みリース付きで強制プッシュ…';

  @override
  String get gitUiPush => 'プッシュ';

  @override
  String get gitUiForcePushWithReviewedLeases => '確認済みリース付きで強制プッシュしますか？';

  @override
  String gitUiRewriteArg0OnlyIfEveryRemoteDestinationStillHasThe(String arg0) {
    return 'すべてのリモート宛先が上に示す先端のままである場合に限り、$arg0を書き換えます。\n';
  }

  @override
  String get gitUiOtherPeopleMayAlreadyUseThisHistoryABackgroundFetch =>
      '他の人がすでにこの履歴を使っている可能性があります。バックグラウンドのフェッチで、このリース条件が更新されることはありません。';

  @override
  String get gitUiForceWithLease => 'リース付きで強制プッシュ';

  @override
  String
  get gitUiTheRemoteOutcomeIsUncertainReviewDestinationsAgainBeforeAnother =>
      'リモートの結果が不確実です。再度プッシュする前に宛先を確認し直してください。';

  @override
  String gitUiParentArg0Arg1(String arg0, String arg1) {
    return '親 $arg0 · $arg1';
  }

  @override
  String get gitUiRemoteToFetch => 'フェッチするリモート';

  @override
  String get gitUiPruneDeletedRemoteTrackingBranches => '削除済みのリモート追跡ブランチを整理';

  @override
  String
  get gitUiFetchUpdatesRemoteTrackingInformationWithoutReplacingWorkingFiles =>
      'フェッチはリモート追跡情報を更新し、作業ファイルを置き換えません。';

  @override
  String get gitUiFetch => 'フェッチ';

  @override
  String get gitUiSourceRemote => '取得元リモート';

  @override
  String get gitUiSourceBranch => '取得元ブランチ';

  @override
  String get gitUiReviewedStrategy => '確認済みの方式';

  @override
  String get gitUiMerge => 'マージ';

  @override
  String get gitUiRebase => 'リベース';

  @override
  String get gitUiStopIfTheDestinationCannotFastForwardNeverMergeOr =>
      '宛先を早送りできない場合は停止し、マージやリベースは行いません。';

  @override
  String get gitUiMergeWithAMergeCommitIncludingWhenFastForwardIs =>
      '早送りが可能な場合も、マージコミットを作成してマージします。';

  @override
  String get gitUiMergeAllowFastForwardWhenPossible =>
      'マージします。可能な場合は早送りを許可します。';

  @override
  String get gitUiRebaseLocalHistoryWhilePreservingLocalMergeCommits =>
      'ローカルのマージコミットを保持してローカル履歴をリベースします。';

  @override
  String get gitUiRebaseLocalCommitsAsALinearHistory =>
      'ローカルコミットを直線的な履歴としてリベースします。';

  @override
  String get gitUiGitIsConfiguredForInteractiveRebaseSelectAPullStrategy =>
      'Gitは対話的リベースに設定されています。ここでプル方式を明示的に選択するか、フェッチして「リベース…」を開き、計画を確認してください。';

  @override
  String get gitUiUseReviewedOrdinaryRebaseForThisPull =>
      'このプルには確認済みの通常リベースを使用';

  @override
  String get gitUiOptions => 'オプション';

  @override
  String get gitUiAlwaysCreateAMergeCommitNoFastForward =>
      '常にマージコミットを作成（早送りなし）';

  @override
  String get gitUiPreserveLocalMergeCommits => 'ローカルのマージコミットを保持';

  @override
  String get gitUiLocalChangesMayPreventPullReviewCommitThemOrExplicitly =>
      'ローカル変更によりプルできない場合があります。確認・コミットするか、明示的にスタッシュしてください。';

  @override
  String get gitUiStashes => 'スタッシュ';

  @override
  String get gitUiCreateOrReviewStash => 'スタッシュを作成・確認…';

  @override
  String get gitUiPullWithSelectedStrategy => '選択した方式でプル';

  @override
  String get gitUiRepositoryURLOrLocalGitSource => 'リポジトリURLまたはローカルGit取得元';

  @override
  String get gitUiHttpsSSHOrLocalPath => 'HTTPS、SSH、またはローカルパス';

  @override
  String get gitUiFolderToInitialize => '初期化するフォルダー';

  @override
  String get gitUiFinalCloneDestination => '最終的なクローン先';

  @override
  String get gitUiChoose => '選択…';

  @override
  String get gitUiCreatesGitMetadataOnlyExistingFilesAreNotStagedOr =>
      'Gitメタデータのみを作成します。既存のファイルはステージもコミットもしません。';

  @override
  String get gitUiTheFinalDestinationMustBeAbsentOrEmptyExistingUser =>
      '最終的な保存先は、存在しないか空である必要があります。既存のユーザーデータを上書きすることはありません。';

  @override
  String get gitUiInitialBranchBlankUsesEffectiveGitPolicy =>
      '初期ブランチ · 空欄の場合は有効なGit方針を使用';

  @override
  String get gitUiSelectedBranchOptional => '選択ブランチ · 省略可';

  @override
  String get gitUiExplicitlyInitializeUpdateSubmodulesRecursively =>
      'サブモジュールを明示的に再帰初期化・更新';

  @override
  String get gitUiPreparingGitOperation => 'Git操作を準備中…';

  @override
  String get gitUiThisAttemptCreated => 'この試行で作成された項目';

  @override
  String get gitUiTheDestinationExistedBeforeThisAttempt =>
      '宛先はこの試行の前から存在していました:';

  @override
  String get gitUiTheDirectoryRemainsForInspectionReviewItBeforeAnotherClone =>
      '確認のためディレクトリを残しています。再度クローンする前に確認してください。';

  @override
  String get gitUiNoDestinationDirectoryRemains => '宛先ディレクトリは残っていません。';

  @override
  String get gitUiCancelProcess => 'プロセスをキャンセル';

  @override
  String get gitUiInitialize => '初期化';

  @override
  String get gitUiClone => 'クローン';

  @override
  String get gitUiChooseNewBase => '新しいベースを選択';

  @override
  String get gitUiChooseUpstreamBoundary => '上流の境界を選択';

  @override
  String get gitUiNewBase => '新しいベース';

  @override
  String get gitUiUpstreamBoundaryExcluded => '上流の境界 · 含めない';

  @override
  String get gitUiSameAsUpstreamBoundary => '上流の境界と同じ';

  @override
  String get gitUiChooseBranchTagOrCommit => 'ブランチ、タグ、コミットを選択…';

  @override
  String get gitUiUseUpstreamAsNewBase => '上流を新しい基点に使用';

  @override
  String get gitUiChooseAValidBranchTagOrCommitFromLog =>
      '有効なブランチ、タグ、またはログ内のコミットを選択してください。';

  @override
  String get gitUiTheFirstRetainedCommitInABranchBlockCannotSquash =>
      'ブランチブロックで最初に残すコミットには squash や fixup を指定できません。統合先となる前のコミットがありません。';

  @override
  String gitUiBranchBlockArg0(String arg0) {
    return 'ブランチブロック $arg0\n';
  }

  @override
  String get gitUiRewordWillRequestANewMessage =>
      '［メッセージの変更時に新しいメッセージを要求します］\n';

  @override
  String get gitUiPlannedCommitMessages => '予定のコミットメッセージ';

  @override
  String
  get gitUiOriginalCombinedMessagePreviewGitRequestsTheFinalRewordSquash =>
      '元・結合後のメッセージのプレビュー · 最終的なメッセージ変更・スカッシュのメッセージはGitが要求します';

  @override
  String gitUiResultArg0Arg1(String arg0, String arg1) {
    return '結果 $arg0\n$arg1';
  }

  @override
  String gitUiCurrentBranchBranch(String branch) {
    return '現在のブランチ: $branch';
  }

  @override
  String get gitUiDetachedHEAD2 => '切り離された HEAD';

  @override
  String
  get gitUiRebaseRewritesCommitIdentitiesRemoteTrackingInformationCannotProveHistory =>
      'リベースはコミットの識別子を書き換えます。リモート追跡情報だけでは、履歴が一度も公開されていないことを証明できません。';

  @override
  String get gitUiIncludeRootCommits => 'ルートコミットを含める';

  @override
  String get gitUiMergeCommits => 'マージコミット';

  @override
  String get gitUiFlattenHistory => '履歴を線形化';

  @override
  String get gitUiPreserveBranchStructure => 'ブランチ構造を維持';

  @override
  String get gitUiAutosquash => '自動スカッシュ';

  @override
  String get gitUiPrepareGitPlan => 'Git の計画を準備';

  @override
  String gitUiCommitsToReplayCount(String count) {
    return '再適用するコミット数: $count';
  }

  @override
  String get gitUiIncludesAllRootCommitsReachableFromThisBranch =>
      'このブランチから到達可能なすべてのルートコミットを含みます。';

  @override
  String gitUiCommitsAfterBoundaryWillBeReplayedOntoBaseTheBoundary(
    String boundary,
    String base,
  ) {
    return '$boundary より後のコミットを $base の上に再適用します。境界のコミット自体は含みません。';
  }

  @override
  String get gitUiRoot => 'ルート';

  @override
  String get gitUiGitBranchLabelResetMergeStructure =>
      'Gitのブランチ・ラベル・リセット・マージ構造';

  @override
  String get gitUiChooseAnExplicitOldBoundaryOrRootModeThenPrepare =>
      '元の境界またはルートモードを明示的に選択し、計画を準備してください。';

  @override
  String get gitUiMoveUp => '上へ移動';

  @override
  String get gitUiMoveDown => '下へ移動';

  @override
  String get gitUiResetPlan => '計画をリセット';

  @override
  String gitUiBranchBlockArg02(String arg0) {
    return ' · ブランチブロック $arg0';
  }

  @override
  String get gitUiSelectACommitForDetailsAndChangedFiles =>
      '詳細と変更ファイルを表示するコミットを選択';

  @override
  String get gitUiPreviewCombinedCommitMessages => '結合するコミットメッセージをプレビュー…';

  @override
  String get gitUiAltMovesTheSelectedCommitUnrelatedBranchReferencesWillNot =>
      'Alt+↑/↓で選択したコミットを移動します。無関係なブランチ参照は自動更新しません。';

  @override
  String get gitUiCancelPlan => '計画をキャンセル';

  @override
  String get gitUiStartReviewedRebase => '確認済みのリベースを開始しますか？';

  @override
  String gitUiRewriteArg0PlannedCommitsOnArg1DroppedCommitsRemainVisibly(
    String arg0,
    String arg1,
  ) {
    return '$arg1上で計画した$arg0個のコミットを書き換えます。削除予定のコミットは、開始するまで計画内に明示されます。';
  }

  @override
  String get gitUiStartRebase => 'リベースを開始';

  @override
  String get gitUiNoContinuingGitOperation => '継続中のGit操作はありません';

  @override
  String get gitUiStoppedForEditingAmend => ' · 編集・コミット修正のため停止中';

  @override
  String get gitUiTheseAreUnmergedIndexEntriesPossiblyFromAStashApplication =>
      'インデックスに未マージの項目があります。スタッシュの適用に由来する可能性があります。Gitにはスタッシュの継続・中止コマンドはありません。';

  @override
  String get gitUiEditTheWorkingFilesStageAndAmendTheCurrentCommit =>
      '作業ファイルを編集し、ステージして現在のコミットを修正した後、このリベースを継続してください。';

  @override
  String gitUiArg0Arg1UnmergedStagesArg2(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return '$arg0$arg1 · 未マージのインデックスステージ $arg2';
  }

  @override
  String get gitUiTheIndexHasNoUnresolvedEntries => 'インデックスに未解決の項目はありません。';

  @override
  String get gitUiKeepTheCurrentCommitAsAnEmptyCommit => '現在のコミットを空のコミットとして保持';

  @override
  String get gitUiTheRealIndexHasNoStagedChangesCreateAnExplicit =>
      '実際のインデックスにステージ済みの変更がありません。明示的に空のコミットを作成し、シーケンサーが有効な場合は継続してください。';

  @override
  String get gitUiKeepEmptyCommit => '空のコミットを保持…';

  @override
  String get gitUiGitWillTryToReturnToTheOperationSStarting =>
      'Git は操作開始時の状態への復帰を試みます。ただし、操作前からあった未ステージ、未追跡、未保存の内容の復元は保証されません。';

  @override
  String get gitUiSkipTheCurrentCommitAndContinueWithTheNextPlanned =>
      '現在のコミットをスキップし、次の予定のコミットに進みます。';

  @override
  String
  get gitUiForgetThisOperationSBookkeepingWhileRetainingTheCurrentFiles =>
      '現在のファイルとインデックスを保持したまま、この操作の管理情報を破棄します。';

  @override
  String gitUiContinueArg0(String arg0) {
    return '$arg0を継続';
  }

  @override
  String get gitUiReloadConflictVersions => '競合のバージョンを再読み込みしますか？';

  @override
  String get gitUiReplaceTheUnsavedResultDraftWithTheCurrentWorkingFile =>
      '未保存の結果の下書きを現在の作業ファイルで置き換えます。保存済みの作業内容は保持されます。';

  @override
  String get gitUiLoadingConflictVersions => '競合のバージョンを読み込み中…';

  @override
  String get gitUiLoadingConflict => '競合を読み込み中';

  @override
  String get gitUiBaseLeft => '基底 → 左';

  @override
  String get gitUiBaseRight => '基底 → 右';

  @override
  String get gitUiNoBaseEntryForThisConflict => 'この競合には基底の項目がありません';

  @override
  String get gitUiAcceptEntireLeftFile => '左のファイル全体を採用…';

  @override
  String get gitUiAcceptEntireRightFile => '右のファイル全体を採用…';

  @override
  String get gitUiPreviousConflictRegion => '前の競合領域';

  @override
  String get gitUiNextConflictRegion => '次の競合領域';

  @override
  String get gitUiManualResolution => '手動解決';

  @override
  String gitUiRegionArg0Arg1Arg2Reviewed(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return '領域 $arg0/$arg1 · 確認済み $arg2';
  }

  @override
  String
  get gitUiSourceAlignmentExceededTheTextComparisonLimitSourcePanesRemain =>
      'ソースの整列がテキスト比較の上限を超えました。ソースペインで手動確認できます。';

  @override
  String get gitUiAcceptLeftRegion => '左の領域を採用';

  @override
  String get gitUiAcceptRightRegion => '右の領域を採用';

  @override
  String get gitUiKeepManualResultForRegion => '領域の手動編集結果を保持';

  @override
  String get gitUiApplyGitSNonConflictingChanges => '競合しない変更をGitから適用しますか？';

  @override
  String get gitUiReplaceTheCurrentResultDraftWithGitSMergePreview =>
      '現在の結果の下書きをGitのマージプレビューで置き換えます。未保存の手動編集は破棄します。保存するまで作業ファイルは変更しません。';

  @override
  String get gitUiUseMergePreview => 'マージプレビューを使用';

  @override
  String get gitUiApplyNonConflictingChanges => '競合しない変更を適用…';

  @override
  String get gitUiLeftSource => '左のソース';

  @override
  String get gitUiResult => '結果';

  @override
  String get gitUiRightSource => '右のソース';

  @override
  String get gitUiStage2 => 'ステージ2';

  @override
  String get gitUiStage3 => 'ステージ3';

  @override
  String
  get gitUiConflictVersionsAreUnavailableRefreshToReviewTheirCurrentState =>
      '競合バージョンを取得できません。更新して現在の状態を確認してください。';

  @override
  String get gitUiResultSavedToDiskTheIndexStillDeterminesWhetherThis =>
      '結果をディスクに保存しました。ファイルが解決済みかどうかは引き続きインデックスで判断します。';

  @override
  String get gitUiSaveResultDraft => '結果の下書きを保存';

  @override
  String get gitUiApplyResultAndStageResolution => '結果を適用して解決をステージ';

  @override
  String get gitUiResultEditableUTF8WorkingContent => '結果 · 編集可能なUTF-8作業内容';

  @override
  String get gitUiEditableConflictResult => '編集可能な競合結果';

  @override
  String gitUiLeftArg0Arg1RightArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '左: $arg0 · $arg1\n右: $arg2 · $arg3';
  }

  @override
  String get gitUiChooseContentDeletionOrASubmoduleCommitExplicitlyNoBinary =>
      '内容、削除、またはサブモジュールのコミットを明示的に選択してください。バイナリデータを編集可能なテキストとして変換しません。';

  @override
  String get gitUiUseEntireLeftContent => '左の内容全体を使用…';

  @override
  String get gitUiUseEntireRightContent => '右の内容全体を使用…';

  @override
  String get gitUiDeleteThisPath => 'このパスを削除…';

  @override
  String get gitUiResolvedSubmoduleCommit => '解決後のサブモジュールコミット';

  @override
  String get gitUiStageThisExactGitlinkInTheParentThisDoesNot =>
      'この正確なgitlinkを親でステージします。サブモジュールのチェックアウトやコミットは行いません。';

  @override
  String get gitUiSetResolvedGitlink => '解決後のgitlinkを設定…';

  @override
  String gitUiBaseStageArg0(String arg0) {
    return '基底 → ステージ $arg0';
  }

  @override
  String get gitUiTheResultWasEditedKeepTheManualResultOrSelect =>
      '結果は編集済みです。手動編集結果を保持するか、別の未変更領域を選択してください。';

  @override
  String gitUiApplyArg0Resolution(String arg0) {
    return '「$arg0」の解決を適用しますか？';
  }

  @override
  String get gitUiStageTheChosenGitlinkCommitInTheParentTheSubmodule =>
      '選択したgitlinkコミットを親でステージします。サブモジュールのチェックアウトとファイルは置き換えません。';

  @override
  String gitUiReplacesTheEntireWorkingPathArg0AndStagesTheDecision(
    String arg0,
  ) {
    return '作業パス$arg0全体を置き換え、決定内容をステージします。現在の作業内容と未保存の結果の下書きは破棄されます。';
  }

  @override
  String get gitUiApplyEntireFileDecision => 'ファイル全体の決定を適用';

  @override
  String get gitUiStageThisConflictResolution => 'この競合解決をステージしますか？';

  @override
  String gitUiUseTheEntireEditedResultAsArg0GitRecordsThe(
    String arg0,
    String arg1,
  ) {
    return '編集した結果全体を$arg0として使用します。Gitではステージした時にパスを解決済みとして記録します。必要な内容をすべて先に確認してください。$arg1';
  }

  @override
  String get gitUiApplyAndStage => '適用してステージ';

  @override
  String get gitUiReviewResultTextFormatChanges => '結果のテキスト形式変更を確認';

  @override
  String get gitUiSaveReviewedResult => '確認済みの結果を保存';

  @override
  String
  get gitUiNativeGitTableAccessibilityIsUnavailableRetryAfterReconnectingThe =>
      'ネイティブGitテーブルのアクセシビリティを利用できません。アプリを再接続してから再試行してください。';

  @override
  String get gitUiSans => 'サンセリフ';

  @override
  String get gitUiSelect => '選択';

  @override
  String get gitUiContextMenu => 'コンテキストメニュー';

  @override
  String get gitUiCopyText => 'テキストをコピー';

  @override
  String get gitUiLoadingRow => '行を読み込み中';

  @override
  String get gitUiRetry => '再試行';

  @override
  String get gitUiGitMessage => 'Gitメッセージ';

  @override
  String get gitUiCancelPrompt => 'プロンプトをキャンセル';

  @override
  String get gitUiUseMessageAndContinue => 'メッセージを使用して継続';

  @override
  String get gitUiRespondPrivately => '非公開で応答';

  @override
  String gitUiViewPreferencesCouldNotBeSavedArg0(String arg0) {
    return '表示設定を保存できませんでした: $arg0';
  }

  @override
  String gitUiCommitDraftStorageArg0(String arg0) {
    return 'コミット下書きの保存先: $arg0';
  }

  @override
  String gitUiViewPreferencesCouldNotBeReadArg0(String arg0) {
    return '表示設定を読み込めませんでした: $arg0';
  }

  @override
  String gitUiCommitDraftWasRetainedInMemoryButCouldNotBe(String arg0) {
    return 'コミットの下書きはメモリに保持されていますが、保存できませんでした: $arg0';
  }

  @override
  String get gitUiTheReviewedRepositoryIsReadOnlyForThisOperationHistory =>
      '確認したリポジトリはこの操作に対して読み取り専用です。履歴と内容は確認できます。';

  @override
  String gitUiGitReturnedArg0TheApplicationCouldNotRefreshItsDocuments(
    String arg0,
    String arg1,
  ) {
    return 'Gitは$arg0を返しました。アプリは文書を更新できませんでした: $arg1';
  }

  @override
  String get gitUiSelectCommitInLog => 'ログでコミットを選択…';

  @override
  String get gitUiCurrentBranch => '現在のブランチ';

  @override
  String get gitUiNoMatchingBranchesOrTagsSelectACommitInLog =>
      '一致するブランチやタグはありません。ログでコミットを選択してください。';

  @override
  String get gitUiBranches => 'ブランチ';

  @override
  String get gitUiPushCommits => 'コミットをプッシュ';

  @override
  String gitUiPullIntoArg0(String arg0) {
    return '$arg0にプル';
  }

  @override
  String gitUiResolveArg0(String arg0) {
    return '$arg0を解決';
  }

  @override
  String get gitUiCurrentOperation => '現在の操作';

  @override
  String get gitUiRebaseCommits => 'コミットをリベース';

  @override
  String get gitUiFetch2 => 'フェッチ…';

  @override
  String get gitUiPull => 'プル…';

  @override
  String get gitUiPush2 => 'プッシュ…';

  @override
  String get gitUiBranches2 => 'ブランチ…';

  @override
  String get gitUiManageRemotes => 'リモートを管理…';

  @override
  String gitUiMergeIntoArg0(String arg0) {
    return '$arg0にマージ…';
  }

  @override
  String get gitUiRebase2 => 'リベース…';

  @override
  String get gitUiConflictsAndCurrentOperation => '競合と現在の操作…';

  @override
  String get gitUiStashes2 => 'スタッシュ…';

  @override
  String get gitUiWorktrees => '作業ツリー…';

  @override
  String get gitUiSubmodules => 'サブモジュール…';

  @override
  String get gitUiReflogAndRecovery => 'Reflog と復旧…';

  @override
  String get gitUiCloneRepository => 'リポジトリをクローン…';

  @override
  String get gitUiRevokeRepositoryTrust => 'リポジトリの信頼を取り消す';

  @override
  String get gitUiWaitingForRepositoryStatus => 'リポジトリの状態を待機中';

  @override
  String get gitUiRepositoryStatusUnavailableRefresh =>
      'リポジトリの状態を取得できません。更新してください';

  @override
  String get gitUiManageRemotes2 => 'リモートを管理';

  @override
  String gitUiMergeIntoArg02(String arg0) {
    return '$arg0にマージ';
  }

  @override
  String get gitUiWorktrees2 => '作業ツリー';

  @override
  String get gitUiSubmodules2 => 'サブモジュール';

  @override
  String get gitUiReflogAndRecovery2 => 'Reflog と復旧';

  @override
  String gitUiCloneRepositoryArg0(String arg0) {
    return 'リポジトリをクローン · $arg0';
  }

  @override
  String get gitUiApply => '適用';

  @override
  String get gitUiResizeGitPanes => 'Gitペインのサイズを変更';

  @override
  String gitUiArg0Percent(String arg0) {
    return '$arg0 パーセント';
  }

  @override
  String gitUiExitStatusStatus(String status) {
    return '終了ステータス: $status';
  }

  @override
  String get gitUiRepositoryChangedRefreshAndReviewBeforeTryingAgain =>
      'リポジトリが変更されました。再試行する前に更新して確認してください。';

  @override
  String get gitUiAnotherOperationHoldsTheRepositoryOrIndexLockWaitThen =>
      '別の操作がリポジトリまたはインデックスのロックを保持しています。待ってから更新してください。';

  @override
  String get gitUiRepositoryTrustIsRequiredForThisOperation =>
      'この操作にはリポジトリへの信頼が必要です。';

  @override
  String get gitUiTheGitServiceDisconnectedReconnectAndReconcileTheRepository =>
      'Gitサービスが切断されました。再接続してリポジトリの状態を照合してください。';

  @override
  String
  get gitUiTheInstalledGitExecutableCannotSupportThisOperationReviewIts =>
      'インストール済みのGit実行ファイルはこの操作に対応していません。以下の実行環境要件を確認してください。';

  @override
  String get gitUiThisRepositoryIsReadOnlyForTheRequestedOperationReview =>
      'このリポジトリは要求した操作に対して読み取り専用です。レビューと履歴は利用できます。';

  @override
  String
  get gitUiTheOperationNeedsReconciliationReviewTheResultingRepositoryOrRemote =>
      '操作後の状態の照合が必要です。再実行する前にリポジトリまたはリモートの結果を確認してください。';

  @override
  String get gitUiGitAuthenticationFailedReviewTheCredentialHelperOrUnlockThe =>
      'Git認証に失敗しました。認証ヘルパーを確認するか、設定済みのキーリングのロックを解除してください。';

  @override
  String get gitUiSshHostVerificationFailedReviewTheHostIdentityThroughYour =>
      'SSHホストの検証に失敗しました。設定済みのSSHツールでホストの識別情報を確認してください。';

  @override
  String get gitUiCommitSigningFailedOrWasCancelledReviewTheSigningKey =>
      'コミット署名に失敗したか、キャンセルされました。署名鍵、エージェント、設定済みの署名ツールを確認してください。';

  @override
  String get gitUiSetARepositoryAuthorNameAndEmailThenReturnTo =>
      'リポジトリの作成者名とメールアドレスを設定し、保持されたメッセージの下書きに戻ってください。';

  @override
  String get gitUiGitRejectedTheReviewedUpdateRefreshAndReviewTheActual =>
      'Gitが確認済みの更新を拒否しました。再試行する前に更新し、実際の宛先を確認してください。';

  @override
  String get gitUiWorkingOrStagedChangesPreventThisOperationReviewCommitOr =>
      '作業中またはステージ済みの変更がこの操作を妨げています。確認・コミットするか、明示的にスタッシュしてください。';

  @override
  String get gitUiARequiredGitObjectIsUnavailableReviewShallowOrPartial =>
      '必要なGitオブジェクトを取得できません。浅い・部分リポジトリの境界を確認し、必要に応じて明示的にフェッチしてください。';

  @override
  String gitUiGitOperationFailedArg0(String arg0) {
    return 'Git操作に失敗しました: $arg0';
  }

  @override
  String get gitUiDiagnostics => '診断情報';

  @override
  String get gitUiAuthorizeGitInspection => 'Gitの検査を許可…';

  @override
  String get gitUiCopyDiagnostics => '診断情報をコピー';

  @override
  String get gitUiActions => '操作';

  @override
  String gitUiBranchAtArg0(String arg0) {
    return '$arg0にブランチを作成';
  }

  @override
  String get gitUiCreatesALocalBranchWithoutCheckingItOut =>
      'チェックアウトせずにローカルブランチを作成します。';

  @override
  String gitUiTagArg0(String arg0) {
    return '$arg0にタグを作成';
  }

  @override
  String gitUiReadOnlySnapshotArg0(String arg0) {
    return '読み取り専用スナップショット · $arg0';
  }

  @override
  String get gitUiCherryPickCommits => 'コミットをチェリーピック';

  @override
  String get gitUiRevertCommits => 'コミットをリバート';

  @override
  String get gitUiCompareToFullRevisionID => '完全なリビジョンIDと比較';

  @override
  String gitUiTreeComparisonDirectionArg0TheRevisionEnteredHere(String arg0) {
    return 'ツリー比較の方向: $arg0 → ここで入力するリビジョン。';
  }

  @override
  String get gitUiEnterAFullValidObjectID => '有効な完全オブジェクトIDを入力してください。';

  @override
  String gitUiArg0Arg1TreeComparison(String arg0, String arg1) {
    return '$arg0 → $arg1 · ツリー比較';
  }

  @override
  String gitUiResetArg0ToArg1(String arg0, String arg1) {
    return '$arg0を$arg1にリセット';
  }

  @override
  String
  get gitUiMovesHEADCurrentBranchReflogDoesNotRecoverArbitraryUntracked =>
      'HEAD・現在のブランチを移動します。reflogは任意の未追跡・未保存の内容を復元できません。';

  @override
  String get gitUiMoveHEADKeepIndexAndWorkingFiles =>
      'HEAD を移動し、インデックスと作業ファイルを保持します。';

  @override
  String get gitUiMoveHEADAndReplaceIndexKeepWorkingFiles =>
      'HEAD を移動してインデックスを置き換え、作業ファイルは保持します。';

  @override
  String
  get gitUiReplaceHEADIndexAndTrackedWorkingFilesMayOverwriteObstructing =>
      'HEAD、インデックス、追跡済み作業ファイルを置き換えます。妨げになる未追跡ファイルが上書きされる場合があります。';

  @override
  String get gitUiReplaceHEADIndexAndEligibleFilesRefuseIfLocalChanges =>
      'HEAD、インデックス、対象ファイルを置き換えます。ローカルの変更が失われる場合は拒否します。';

  @override
  String gitUiResetWithArg0(String arg0) {
    return '$arg0でリセットしますか？';
  }

  @override
  String gitUiArg0Arg1ReviewTheSelectedModeSEffectsBeforeApplying(
    String arg0,
    String arg1,
  ) {
    return '$arg0 → $arg1\n適用する前に、選択したモードの影響を確認してください。';
  }

  @override
  String gitUiResetArg0(String arg0) {
    return '$arg0をリセット';
  }

  @override
  String gitUiTargetArg0(String arg0) {
    return '対象 $arg0';
  }

  @override
  String get gitUiTagName => 'タグ名';

  @override
  String get gitUiAnnotatedTag => '注釈付きタグ';

  @override
  String get gitUiCryptographicSigning => '暗号署名';

  @override
  String get gitUiConfiguredPolicy => '設定済みの方針';

  @override
  String get gitUiSignThisTag => 'このタグに署名';

  @override
  String get gitUiDoNotSign => '署名しない';

  @override
  String get gitUiTagMessage => 'タグメッセージ';

  @override
  String get gitUiCreatesTheTagLocallyPublishSelectedTagsExplicitlyInPush =>
      'タグをローカルに作成します。選択したタグの公開はプッシュのレビューで明示的に行ってください。';

  @override
  String gitUiCompleteTreesArg0Arg1(String arg0, String arg1) {
    return 'ツリー全体: $arg0 → $arg1';
  }

  @override
  String get gitUiNextChangedFilePage => '変更ファイルの次のページ';

  @override
  String get gitUiReadOnlyRepositorySnapshotOpeningAFileNeverChecksOut =>
      '読み取り専用のリポジトリスナップショットです。ファイルを開いてもこのリビジョンをチェックアウトしません。';

  @override
  String get gitUiOpenReadOnlyVersion => '読み取り専用バージョンを開く';

  @override
  String get gitUiRestoreThisPathWaitingForRepositoryStatus =>
      'このパスを復元… · リポジトリの状態を待機中';

  @override
  String get gitUiRestoreThisPath => 'このパスを復元…';

  @override
  String gitUiHistoryArg0(String arg0) {
    return '履歴 · $arg0';
  }

  @override
  String gitUiRestoreArg0(String arg0) {
    return '$arg0を復元しますか？';
  }

  @override
  String gitUiReplaceThisWorkingPathWithRevisionArg0ExistingStagedContent(
    String arg0,
  ) {
    return 'この作業パスをリビジョン$arg0で置き換えます。既存のステージ済み内容は保持します。';
  }

  @override
  String get gitUiRestoreWorkingFile => '作業ファイルを復元';

  @override
  String gitUiFileHistoryFollowsRenamesArg0(String arg0) {
    return '名前の変更を追跡したファイル履歴 · $arg0';
  }

  @override
  String get gitUiBlameCommittedContent => '行の履歴 · コミット済みの内容';

  @override
  String get gitUiBlame => '行の履歴…';

  @override
  String gitUiArg0WorkingTree(String arg0) {
    return '$arg0 → 作業ツリー';
  }

  @override
  String get gitUiOpenReadOnlyHistoricalFile => '読み取り専用の過去ファイルを開く';

  @override
  String get gitUiCompareToCurrentFile => '現在のファイルと比較';

  @override
  String get gitUiCompareToParent => '親と比較…';

  @override
  String gitUiCommittedArg0UnsavedEditorContentIsNotPartOfThese(String arg0) {
    return 'コミット済み$arg0 · エディター内の未保存の内容はこの注釈には含まれません';
  }

  @override
  String gitUiHistoryFromArg0(String arg0) {
    return '$arg0からの履歴';
  }

  @override
  String get gitUiBoundary => ' · 境界';

  @override
  String gitUiArg0Arg1OriginalLineArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0  $arg1\n元の行 $arg2$arg3';
  }

  @override
  String get gitUiPreviousLines => '前の行';

  @override
  String get gitUiNextLines => '次の行';

  @override
  String gitUiExplicitApplicationOrderDestinationArg0(String arg0) {
    return '明示的な適用順序 · 宛先$arg0';
  }

  @override
  String get gitUiAddFullCommitObjectID => '完全なコミットオブジェクトIDを追加';

  @override
  String get gitUiAddReviewedCommit => '確認済みのコミットを追加…';

  @override
  String get gitUiMoveEarlier => '前に移動';

  @override
  String get gitUiMoveLater => '後に移動';

  @override
  String get gitUiRemoveFromReviewedSequence => '確認済みの順序から削除';

  @override
  String get gitUiApplyChangesWithoutCreatingCommits => 'コミットを作成せずに変更を適用';

  @override
  String get gitUiUseThisExplicitMainlineParentForMergeCommits =>
      'マージコミットにこの明示的な主系統の親を使用';

  @override
  String get gitUiEmptyOrAlreadyAppliedCommitsMayStopGitForAn =>
      '空または適用済みのコミットによりGitが停止し、スキップまたは継続の明示的な判断が必要になる場合があります。';

  @override
  String get gitUiRevertInReviewedOrder => '確認済みの順序でリバート';

  @override
  String get gitUiCherryPickInReviewedOrder => '確認済みの順序でチェリーピック';

  @override
  String get gitUiReturnToFiles => 'ファイルに戻る';

  @override
  String get gitUiGit => 'Git';

  @override
  String get gitUiCommit => 'コミット';

  @override
  String get gitUiBackToCommit => 'コミットに戻る';

  @override
  String get gitUiSelectAChangeToReview => '確認する変更を選択';

  @override
  String get gitUiLoadingBranch => 'ブランチを読み込み中…';

  @override
  String get gitUiBranchUnavailable => 'ブランチを取得できません';

  @override
  String get gitUiUnbornHEAD => 'コミットのない HEAD';

  @override
  String gitUiDetachedHEADRevision(String revision) {
    return '切り離された HEAD · $revision';
  }

  @override
  String get gitUiContinueAction => '続行';

  @override
  String get gitUiPick => '採用';

  @override
  String get gitUiReword => 'メッセージ変更';

  @override
  String get gitUiEdit => '編集';

  @override
  String get gitUiSquash => 'まとめる';

  @override
  String get gitUiFixup => 'メッセージを破棄してまとめる';

  @override
  String get gitUiDrop => '除外';

  @override
  String get gitUiAbort => '中止';

  @override
  String get gitUiSkip => 'スキップ';

  @override
  String get gitUiQuit => '操作の管理を終了';

  @override
  String get gitUiSoft => 'ソフト';

  @override
  String get gitUiMixed => '混合';

  @override
  String get gitUiHard => 'ハード';

  @override
  String get gitUiKeep => '保持';

  @override
  String get gitUiCreate => '作成';

  @override
  String get gitUiApplyStash => 'スタッシュを適用';

  @override
  String get gitUiPopStash => '適用して成功時にスタッシュを削除';

  @override
  String get gitUiDropStashAction => 'スタッシュを削除';

  @override
  String get gitUiEditedResult => '編集した結果';

  @override
  String get gitUiLeftContent => '左の内容';

  @override
  String get gitUiRightContent => '右の内容';

  @override
  String get gitUiDeletePath => 'パスを削除';

  @override
  String get gitUiSubmoduleCommit => 'サブモジュールのコミット';

  @override
  String get gitUiPresentContent => '利用可能な内容';

  @override
  String get gitUiAbsentContent => '存在しない';

  @override
  String get gitUiBinaryContent => 'バイナリの内容';

  @override
  String get gitUiTooLargeContent => '内容が表示上限を超えています';

  @override
  String get gitUiUnavailableContent => '取得できない内容';

  @override
  String get gitUiGitlinkContent => 'サブモジュールの参照先';

  @override
  String get gitUiSymlinkContent => 'シンボリックリンク';

  @override
  String get gitUiNoOperation => '操作なし';

  @override
  String get gitUiCherryPickOperation => 'チェリーピック';

  @override
  String get gitUiRevertOperation => 'リバート';

  @override
  String get gitUiApplyMailboxOperation => 'パッチを適用';

  @override
  String get gitUiSquashOperation => 'スカッシュマージ';

  @override
  String get gitUiUnmergedOperation => '未マージのインデックス';

  @override
  String get gitUiWaitingForPromptPhase => '応答を待機中';

  @override
  String get gitUiStoppedPhase => '確認のため停止中';

  @override
  String get gitUiCompletedPhase => '完了';

  @override
  String get gitUiFailedPhase => '失敗';

  @override
  String get gitUiCancelledPhase => 'キャンセル済み';

  @override
  String get gitUiUncertainPhase => '結果の照合が必要';

  @override
  String gitUiStageVersion(String stage) {
    return '競合ステージ $stage';
  }

  @override
  String get gitUiGitMergePreview => 'Gitマージのプレビュー';

  @override
  String get gitUiNormalizedWorking => '作業ツリー · Gitによる正規化済み';

  @override
  String gitUiPercentValue(String value) {
    return '$value パーセント';
  }

  @override
  String gitUiOperationActionQuestion(String action, String operation) {
    return '$operation · $actionしますか？';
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
    return '$position、$action、$subject';
  }

  @override
  String get gitUiUtf8Bom => 'バイトオーダーマーク（BOM）付きUTF-8';

  @override
  String get gitUiUtf8NoBom => 'バイトオーダーマーク（BOM）なしUTF-8';

  @override
  String get gitUiAddsBom => 'この編集はファイル先頭にUTF-8バイトオーダーマーク（BOM）を追加します。';

  @override
  String get gitUiRemovesBom => 'この編集はファイル先頭のUTF-8バイトオーダーマーク（BOM）を削除します。';

  @override
  String get gitUiNoLineTerminators => '改行文字なし';

  @override
  String gitUiLineEndings(String format) {
    return '$format の改行';
  }

  @override
  String gitUiMixedLineEndings(String formats) {
    return '改行形式の混在（$formats）';
  }

  @override
  String gitUiNoFinalLf(String format) {
    return '$format · 末尾にLFなし';
  }

  @override
  String gitUiLineEndingChange(String before, String after) {
    return '改行形式は$beforeから$afterに変更されます。クリップボードのテキストは元のファイルと異なる改行形式を使用する場合があります。';
  }

  @override
  String get gitUiGitFailure => 'Git操作に失敗しました。以下の診断情報を確認してください。';

  @override
  String get gitUiAbortInline => '中止';

  @override
  String get gitUiSkipInline => 'スキップ';

  @override
  String get gitUiQuitInline => '管理を終了';

  @override
  String get gitUiMergeInline => 'マージ';

  @override
  String get gitUiRebaseInline => 'リベース';

  @override
  String get gitUiCherryPickInline => 'チェリーピック';

  @override
  String get gitUiRevertInline => 'リバート';

  @override
  String get gitUiApplyMailboxInline => 'メールボックスのパッチを適用';

  @override
  String get gitUiSquashInline => 'まとめる';

  @override
  String get gitUiUnmergedInline => '未マージ';

  @override
  String get gitHostFetch => 'フェッチ';

  @override
  String get gitHostRefreshGitStatus => 'Git状態を更新';

  @override
  String get gitHostCommitStaged => 'ステージ済み内容をコミット';

  @override
  String get gitHostGitBranches => 'Gitブランチ';

  @override
  String get gitHostReviewPush => 'プッシュを確認';

  @override
  String get gitHostGit => 'Git';

  @override
  String get gitHostGitOperationsApplyToThisEntireRepositoryAndMay =>
      'Git操作はリポジトリ全体に適用され、設定済みのフック、フィルター、認証・署名ツールを実行することがあります。';

  @override
  String get gitHostContentUnavailable => '内容を取得できません';

  @override
  String get gitHostInitializeRepository => 'リポジトリを初期化';

  @override
  String get gitHostCloneRepository => 'リポジトリをクローン';

  @override
  String get gitHostInitializeHere => 'ここで初期化…';

  @override
  String get gitHostCloneRepository2 => 'リポジトリをクローン…';

  @override
  String get gitHostGitLog => 'Gitログ';

  @override
  String get gitUiAbsentPlaceholder => '（存在しない）';

  @override
  String get gitUiUnborn => '初回コミット前';

  @override
  String gitUiRebasedHistoryRevision(String revision) {
    return 'リベース先の履歴 · $revision';
  }

  @override
  String gitUiCurrentHistoryRevision(String revision) {
    return '現在の履歴 · $revision';
  }

  @override
  String gitUiReplayedCommitRevision(String revision) {
    return '再適用するコミット · $revision';
  }

  @override
  String gitUiIncomingContentRevision(String revision) {
    return '取り込む内容 · $revision';
  }

  @override
  String get gitUiContentConflict => '内容の競合';

  @override
  String get gitUiSubmoduleConflict => 'サブモジュールの競合';

  @override
  String get gitUiSymlinkConflict => 'シンボリックリンクの競合';

  @override
  String get gitUiAddAddConflict => '両側で追加';

  @override
  String get gitUiModifyDeleteConflict => '変更と削除、または名前変更と削除';

  @override
  String gitUiConflictIdentity(String path, String kind) {
    return '$path · $kind';
  }

  @override
  String get gitUiDiscardUnsavedIndexDraft => '未保存のインデックスの下書きを破棄しますか？';

  @override
  String get gitUiClosingTheIndexEditorDiscardsOnlyItsDraft =>
      'インデックスエディターを閉じると、下書きだけが破棄されます。インデックスと作業ファイルは変更されません。';

  @override
  String get gitUiDiscardIndexDraft => 'インデックスの下書きを破棄';

  @override
  String get gitUiDiscardUnsavedConflictDraft => '未保存の競合解決結果を破棄しますか？';

  @override
  String get gitUiClosingTheConflictEditorDiscardsOnlyItsDraft =>
      '競合エディターを閉じると、未保存の結果の下書きのみが破棄されます。保存済みの作業内容とインデックスは変更されません。';

  @override
  String get gitUiDiscardConflictDraft => '競合の下書きを破棄';

  @override
  String get gitUiOpenCurrentFile => '現在のファイルを開く';

  @override
  String get gitUiPreviousSearchMatch => '前の検索結果';

  @override
  String get gitUiNextSearchMatch => '次の検索結果';

  @override
  String gitUiSearchMatchPosition(String current, String count) {
    return '$count 件中 $current 件目';
  }

  @override
  String gitUiSearchResultsLimited(String count) {
    return '最初の $count 件を表示しています。さらに確認するには検索を絞り込んでください。';
  }

  @override
  String get gitUiRevealRevisionWithoutFilters => 'フィルターなしでリビジョンを表示';

  @override
  String get gitUiRestoreHistoryFilters => '履歴フィルターを復元';

  @override
  String get gitUiShowAllAffectedFiles => '影響を受けるすべてのファイルを表示';

  @override
  String get gitUiGraphLanes => 'グラフのレーン';

  @override
  String gitUiRebaseArg0OntoArg1(String arg0, String arg1) {
    return '$arg0 を $arg1 にリベース';
  }

  @override
  String get gitUiChangedLine => '変更された行';

  @override
  String get gitUiCopyHeadRegionIntoIndexDraft => 'HEAD の領域をインデックスの下書きにコピー';

  @override
  String get gitUiCopyWorkingRegionIntoIndexDraft => '作業領域をインデックスの下書きにコピー';

  @override
  String get gitUiUpdatingConflictRegions => '競合領域を更新中';

  @override
  String gitUiRemainingConflictMarkers(String count) {
    return '競合マーカーが残る結果の領域: $count';
  }

  @override
  String get gitUiIgnoreLeftRegion => '左側の提案を無視';

  @override
  String get gitUiIgnoreRightRegion => '右側の提案を無視';

  @override
  String get gitUiIndexAppliedNewerDraftPreserved =>
      '送信した下書きをインデックスに書き込みました。新しいテキストはこのエディターに残っています。適用する前に現在のバージョンを再読み込みして確認してください。';

  @override
  String get gitUiNewerConflictDraftRetained =>
      '送信した結果は保存されました。新しい結果の下書きはまだ保存されていません。';

  @override
  String get gitUiNoFileHistoryForThisPathAndRevision =>
      'このパスとリビジョンのファイル履歴はありません。';

  @override
  String get gitUiReviewSavedIndexAndKeepDraft => '保存したインデックスを確認して下書きを保持';

  @override
  String get gitUiIndexSourcesChangedSinceApply =>
      '保存したインデックスまたはその比較元が変更されています。新しい下書きは保持されています。適用する前に、これらの変更を個別に確認してください。';

  @override
  String get gitUiReviewSavedMessage => '保存済みメッセージを確認';

  @override
  String get gitUiSavedMessage => '保存済みメッセージ';

  @override
  String get gitUiKeepThisMessage => 'このメッセージを保持';

  @override
  String get gitUiUseSavedMessage => '保存済みメッセージを使用';

  @override
  String get gitUiCommitDraftChangedInAnotherWindow =>
      'このメッセージは別のウィンドウで変更されました。置き換える前に保存済みメッセージを確認してください。';

  @override
  String get gitUiDiscardUnsavedCommitMessages => '未保存のコミットメッセージを破棄しますか？';

  @override
  String get gitUiMessagesCouldNotBeSavedStayInThisWindow =>
      '保存できなかったメッセージは、このウィンドウに残っています。破棄しても保存済みの内容は変更されません。';

  @override
  String get gitUiDiscardCommitMessages => 'メッセージを破棄';

  @override
  String get gitUiRemoveFilter => 'フィルターを削除';

  @override
  String get gitUiNoCommitsYet => 'コミットはまだありません';

  @override
  String get gitUiNativeMenuUnavailable => 'ネイティブメニューサービスを利用できません。もう一度お試しください。';

  @override
  String get gitWorkspaceRootRequired =>
      'このワークスペースで Git を使うには、リポジトリの作業ツリーのルートを開いてください。';

  @override
  String gitLocalTrackingDescription(
    String upstream,
    String ahead,
    String behind,
  ) {
    return '$upstream · $ahead 件先行、$behind 件遅延。ローカルで把握しているリモート追跡情報であり、サーバーへのリアルタイム照会ではありません。';
  }

  @override
  String get gitUiCommitter => 'コミッター';

  @override
  String get gitUiStageSelectedLines => '選択した行をステージ';

  @override
  String get gitUiUnstageSelectedLines => '選択した行のステージを解除';

  @override
  String get gitUiEditIndexInThreeWayView => '3方向ビューでインデックスを編集…';

  @override
  String get gitUiViewCommitDetails => 'コミットの詳細を表示…';

  @override
  String get gitUiCopyCommitHash => 'コミットハッシュをコピー';

  @override
  String get gitUiCommitHash => 'コミットハッシュ';

  @override
  String get gitUiCommitReferences => '参照';

  @override
  String get gitUiCopyCommitMessage => 'コミットメッセージをコピー';

  @override
  String get gitUiSelectAnotherCommit => 'コミットを選択';

  @override
  String get gitUiGitLog => 'Gitログ';

  @override
  String get gitUiOperationsRequireTrust => 'Git 操作にはワークスペースの信頼が必要です。';

  @override
  String get gitUiTrustWorkspace => 'ワークスペースを信頼';

  @override
  String get gitUiCloseOtherTabs => '他のタブを閉じる';

  @override
  String get gitUiCloseAllTabs => 'すべてのタブを閉じる';

  @override
  String get gitUiFileUnchanged => '変更なし';

  @override
  String get gitUiFileAdded => '追加';

  @override
  String get gitUiFileModified => '変更';

  @override
  String get gitUiFileDeleted => '削除';

  @override
  String get gitUiFileRenamed => '名前変更';

  @override
  String get gitUiFileCopied => 'コピー';

  @override
  String get gitUiFileConflicted => '競合';

  @override
  String get gitUiFileIgnored => '無視';

  @override
  String get gitUiFileTypeChanged => '種類を変更';

  @override
  String gitUiFileStatusStaged(String status) {
    return '$status、ステージ済み';
  }

  @override
  String gitUiFileStatusUnstaged(String status) {
    return '$status、未ステージ';
  }

  @override
  String gitUiFileStatusHistorical(String status) {
    return 'このコミットで$status';
  }

  @override
  String get gitUiSelectAnotherBranch => 'ブランチを選択';

  @override
  String get selectInstance => 'インスタンスを選択';

  @override
  String get referenceScope => '範囲';

  @override
  String get referenceNoActiveDocument => 'アクティブなドキュメントがありません';

  @override
  String get referenceNoResults => '参照が見つかりません';

  @override
  String gitUiDirectoryChanges(
    String immediate,
    String descendant,
    String deleted,
  ) {
    return 'Git の変更: このディレクトリに直接 $immediate 件、サブディレクトリに $descendant 件、削除 $deleted 件。Git の変更画面でパスを確認できます。';
  }

  @override
  String get gitUiHideSidebarPanel => 'サイドバーパネルを非表示';

  @override
  String get gitUiShowSidebarPanel => 'サイドバーパネルを表示';

  @override
  String get audio => '音声';

  @override
  String get audioRemotePermission => 'リモートの音声を許可しますか？';

  @override
  String get audioAllowForDocument => 'この文書で許可';

  @override
  String get audioRetry => '音声の再生を再試行';

  @override
  String get audioPause => '一時停止';

  @override
  String get audioPlay => '再生';

  @override
  String get audioPlaybackFailure =>
      '音声を再生できませんでした。ファイル、接続、またはコーデックを確認して再試行してください。';

  @override
  String get audioPosition => '再生位置';

  @override
  String get audioUnmute => 'ミュートを解除';

  @override
  String get audioMute => 'ミュート';

  @override
  String get audioVolume => '音量';

  @override
  String get audioPlaybackRate => '再生速度';

  @override
  String get audioLoop => '繰り返す';

  @override
  String get insertAudio => '音声を挿入';

  @override
  String get audioFile => '音声ファイルを選択';

  @override
  String get audioUrl => 'HTTPS 音声の URL';

  @override
  String get audioStaleTarget => '元の文書が変更されたため、音声を挿入できませんでした。';

  @override
  String get audioMarkup => 'HTML の音声マークアップ';

  @override
  String get speech => '音声合成';

  @override
  String get readAloud => '読み上げ';

  @override
  String get speechProvider => '音声合成サービス';

  @override
  String get speechSystem => 'システムの読み上げ';

  @override
  String get speechModel => '音声合成モデル';

  @override
  String get speechVoice => '音声の種類';

  @override
  String get speechLanguage => '読み上げ言語';

  @override
  String get speechSpeed => '合成速度';

  @override
  String get speechPitch => '音の高さ';

  @override
  String get speechRefresh => 'エンジンと音声を検索';

  @override
  String get speechCredentialStoreUnavailable =>
      'BusyMark は安全な認証情報サービスにアクセスできませんでした。';

  @override
  String get speechCredentialKeyInvalid => '音声合成用の有効な API キーを入力してください。';

  @override
  String get speechCredentialKeyRequired =>
      '音声合成をリクエストする前に、音声設定でサービスの有効な API キーを保存してください。';

  @override
  String get speechScope => '読み上げの範囲';

  @override
  String get speechSelection => '選択範囲';

  @override
  String get speechBlock => '現在のブロック';

  @override
  String get speechSection => '現在のセクション';

  @override
  String get speechDocument => '文書全体';

  @override
  String get speechOmissions => '省略された内容';

  @override
  String get speechNoText => 'この範囲には読み上げるテキストがありません。';

  @override
  String get speechCloudConsent =>
      '表示中のテキストは選択したクラウドサービスに送信されます。要求を取り消した場合も料金が発生することがあります。';

  @override
  String get speechSample => '音声サンプルを生成';

  @override
  String get speechSampleText => 'BusyMark の短い音声サンプルです。読み上げの速度と音声は選択した設定に従います。';

  @override
  String get speechUnavailable => '選択した音声合成エンジンは利用できません。';

  @override
  String get speechSynthesizing => '音声を合成中';

  @override
  String get speechSaveAudio => '音声を保存';

  @override
  String get speechGenerated => '合成した読み上げ音声';

  @override
  String get speechHeadings => '見出しを読む';

  @override
  String get speechCodeBlocks => 'コードブロックを読む';

  @override
  String get speechInlineCode => 'インラインコードを読む';

  @override
  String get speechTables => '表を読む';

  @override
  String get speechQuotes => '引用を読む';

  @override
  String get speechImages => '画像の説明を読む';

  @override
  String get speechFootnotes => '脚注を読む';

  @override
  String get speechLinks => 'リンク';

  @override
  String get speechLinksLabel => 'リンクの表示テキストを読む';

  @override
  String get speechLinksUrl => 'リンクの表示テキストと URL を読む';

  @override
  String get speechLinksSkip => 'リンクを読み飛ばす';

  @override
  String get speechBlockPause => '段落の間隔（ミリ秒）';

  @override
  String get speechSectionPause => '見出しの間隔（ミリ秒）';

  @override
  String get speechFilename => '生成する音声のファイル名';

  @override
  String get speechWav => 'WAV 形式の音声';

  @override
  String get speechCancelJob => '音声合成を取り消す';

  @override
  String get speechStop => '読み上げを停止';

  @override
  String get speechUnknownLocality =>
      '選択したシステム音声はネットワーク上のサービスを利用する場合があります。表示中のテキストの読み上げを許可しますか？';

  @override
  String get speechLocalOnly => 'ローカル音声合成';

  @override
  String get speechCloud => 'クラウド音声合成';

  @override
  String get speechStyle => '音声のスタイル';

  @override
  String get speechPiperModel => 'Piper 音声モデル（.onnx）';

  @override
  String get speechPiperImport => 'Piper モデルを選択';

  @override
  String get speechAudioReady => '音声を再生または保存できます。';

  @override
  String get speechReadComplete => '読み上げが終了しました。';

  @override
  String get speechProgress => '合成の進行状況';

  @override
  String get speechTaskDone => '完了したタスク。';

  @override
  String get speechTaskOpen => '未完了のタスク。';

  @override
  String get speechMathOmitted => '数式';

  @override
  String get speechMediaOmitted => '既存のメディア';

  @override
  String get speechHiddenOmitted => '非表示または未対応の内容';

  @override
  String get speechSelectionUnmapped => '選択したテキストの一部をソースに正確に対応付けられませんでした。';

  @override
  String resourceInstalledSize(String size) {
    return 'インストール済み · $size';
  }

  @override
  String get resourceUpdate => '更新';

  @override
  String get resourceRepair => '再インストール';

  @override
  String get resourceIncompatible => '無効または非互換のインストール';

  @override
  String get resourceLicenseAndSource => 'ライセンスと提供元';

  @override
  String get speechPiperInstall => 'Piper の音声をインストール';

  @override
  String get speechPreviousSegment => '前の区間';

  @override
  String get speechNextSegment => '次の区間';

  @override
  String get diagnosticMarkdownAudioInvalidStructure =>
      'audio 要素に終了タグがあり、すべての source 要素が audio の直接の子になっていることを確認してください。';

  @override
  String get diagnosticMarkdownAudioInvalidAttribute =>
      'audio 要素の属性値を確認してください。preload に指定できる値は none、metadata、auto です。crossorigin には anonymous または use-credentials を指定できます。';

  @override
  String get diagnosticWritersideAudioUnsupported =>
      'Writerside は再生操作ができる音声マークアップに対応していません。音声ファイルをリソースディレクトリに置き、ファイルへのリンクを追加してください。';

  @override
  String get audioChooseFile => '音声ファイルを選択';

  @override
  String get audioNoteAttachment => '音声ファイルはノートの添付ファイルとして追加されます。';

  @override
  String get audioFilePermission => 'この音声ファイルへのアクセスを許可';

  @override
  String get audioInvalidUrl => '認証情報を含まない有効な HTTPS URL を入力してください。';

  @override
  String get audioInvalidMarkup => '完全な HTML audio 要素を 1 つ入力してください。';

  @override
  String get audioCannotResolve => '音声ファイルが文書で許可されたフォルダーの外にあるか、利用できません。';

  @override
  String get audioExternalOpen => '外部のアプリで音声を開く';

  @override
  String get audioShowFolder => 'フォルダーに表示';

  @override
  String get audioRemove => '音声を削除';

  @override
  String get speechProviderPricing => 'サービスの料金';

  @override
  String get speechBillingUncertain =>
      '直前の要求で料金が発生した可能性があります。再試行するかどうかを決める前に、サービスの利用量を確認してください。';

  @override
  String get speechNoUsage => 'サービスから完全な利用量が報告されませんでした。';

  @override
  String get speechReportedUsage => 'サービスが報告した利用量';

  @override
  String speechInputCharacters(int count) {
    return '入力 $count 文字';
  }

  @override
  String speechInputTokens(int count) {
    return '入力 $count トークン';
  }

  @override
  String speechOutputTokens(int count) {
    return '出力 $count トークン';
  }

  @override
  String get audioOptions => 'オプション';

  @override
  String get apiKeyChecking => 'API キーを確認中…';

  @override
  String get apiKeyNotConfigured => 'API キーが設定されていません';

  @override
  String get apiKeyConfigured => 'API キーは設定済みです';

  @override
  String get apiKeyUnavailable => '保存済みの API キーにアクセスできません';

  @override
  String get apiKeyShared => 'AI と音声合成は同じ API キーを使用します。';

  @override
  String get apiKeySaveFailed => 'BusyMark で API キーを安全に保存できませんでした。';

  @override
  String get apiKeyRemoveFailed => 'BusyMark で保存済みの API キーを削除できませんでした。';

  @override
  String get aiOpenSettings => 'AI 設定を開く';

  @override
  String get aiSharedContentPreview => '変更して AI と共有する内容';

  @override
  String aiInstructionTooLong(int max) {
    return '指示は $max 文字以内で入力してください。';
  }

  @override
  String get speechNarrationPreview => '読み上げテキストのプレビュー';

  @override
  String get speechProviderNotConfigured => 'この音声合成サービスは設定されていません。';

  @override
  String get openSpeechSettings => '音声合成の設定を開く';

  @override
  String speechModelDiscoveryIssue(String reason) {
    return 'モデルの取得に失敗しました: $reason';
  }

  @override
  String speechVoiceDiscoveryIssue(String reason) {
    return '音声の取得に失敗しました: $reason';
  }

  @override
  String get speechDiscoveryNoModels => '互換性のある音声合成モデルが見つかりませんでした。';

  @override
  String get speechDiscoveryNoVoices => '利用できる音声がありません。';

  @override
  String get speechDiscoveryInvalidResponse => 'サービスから検索に対する無効な応答が返されました。';

  @override
  String get speechDiscoveryPagination => 'サービスから無効なページ情報が返されました。';

  @override
  String get speechDiscoveryTimeout => '検索がタイムアウトしました。';

  @override
  String get speechDiscoveryCredentialRejected => 'サービスに API キーが拒否されました。';

  @override
  String get speechDiscoveryRateLimit => 'サービスのリクエスト上限または利用枠に達しました。';

  @override
  String get speechDiscoveryUnavailable => '現在サービスを利用できません。';

  @override
  String get speechDiscoveryResponseTooLarge => '検索応答がサイズの上限を超えました。';

  @override
  String get speechProviderChecking => '音声合成サービスを確認中…';

  @override
  String get speechProviderUnverified => 'サービスはまだ確認されていません。';

  @override
  String get speechDiscoveryComplete => '音声合成機能を確認しました。';
}
