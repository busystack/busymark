// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment, deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get bookmarks => 'Закладки';

  @override
  String get addBookmark => 'Добавить закладку';

  @override
  String get bookmarkListNew => 'Новый список закладок';

  @override
  String get bookmarkEdit => 'Изменить закладку';

  @override
  String get bookmarkList => 'Список закладок';

  @override
  String get bookmarkDefault => 'Список закладок по умолчанию';

  @override
  String get bookmarkGeneral => 'Общие';

  @override
  String get bookmarkDescription => 'Описание (необязательно)';

  @override
  String get addAction => 'Добавить';

  @override
  String get bookmarkNameConflict => 'Список с таким именем уже существует.';

  @override
  String bookmarkLine(int line) {
    return 'Строка $line';
  }

  @override
  String get resourceName => 'Название';

  @override
  String get refreshAction => 'Обновить';

  @override
  String get moveUp => 'Вверх';

  @override
  String get moveDown => 'Вниз';

  @override
  String get unresolved => 'Не разрешено';

  @override
  String get bookmarkPosition => 'Отметить позицию';

  @override
  String get bookmarkSetDefault => 'Сделать основным';

  @override
  String get bookmarkGoTo => 'Перейти к закладке';

  @override
  String get bookmarkDetails => 'Сведения о закладке';

  @override
  String get bookmarkCreated => 'Создано';

  @override
  String get bookmarkUpdated => 'Обновлено';

  @override
  String get bookmarkDateUnknown => 'Нет данных';

  @override
  String get bookmarkTarget => 'Назначение';

  @override
  String get editAction => 'Изменить';

  @override
  String get bookmarkChange => 'Изменить цель';

  @override
  String get bookmarkRemove => 'Удалить закладку';

  @override
  String get bookmarkRemoveMissing => 'Удалить закладки без цели';

  @override
  String get bookmarkUnavailable => 'Недоступно';

  @override
  String get bookmarkCopy => 'Копировать в список';

  @override
  String get bookmarkFailure => 'Не удалось обновить закладки.';

  @override
  String get bookmarkAdded => 'Закладка добавлена';

  @override
  String get bookmarkSearch => 'Поиск закладок';

  @override
  String get clipboardView => 'Просмотреть';

  @override
  String get clipboardAddExisting => 'Добавить в существующий документ';

  @override
  String get clipboardMarkdownFile => 'Файл Markdown';

  @override
  String get clipboardNote => 'Заметка Nextcloud';

  @override
  String get clipboardTopic => 'Тема Writerside';

  @override
  String get clipboardProject => 'Проект Writerside';

  @override
  String get clipboardCopy => 'Копировать в буфер обмена';

  @override
  String get clipboardRemove => 'Удалить из истории';

  @override
  String get clipboardPosition => 'Место вставки';

  @override
  String get clipboardBeginning => 'Начало';

  @override
  String get clipboardEnd => 'Конец';

  @override
  String get clipboardBrowse => 'Обзор…';

  @override
  String get searchClipboard => 'Поиск в истории буфера обмена';

  @override
  String get saveAsEllipsis => 'Сохранить как…';

  @override
  String get shortcutSaveAsDescription =>
      'Сохранить текущий документ Markdown в новом месте';

  @override
  String get documentSaved => 'Сохранено';

  @override
  String get documentModified => 'Изменено';

  @override
  String get documentSaving => 'Сохранение…';

  @override
  String get documentNotSaved => 'Не сохранено';

  @override
  String get documentSaveFailed => 'Ошибка сохранения';

  @override
  String get documentSaveConflict => 'Конфликт';

  @override
  String get documentFileMissing => 'Файл отсутствует';

  @override
  String get documentSaveUnverified => 'Состояние файла неизвестно';

  @override
  String get documentSavedLocally => 'Сохранено локально';

  @override
  String get documentSyncPending => 'Ожидание синхронизации';

  @override
  String get documentSyncFailed => 'Ошибка синхронизации';

  @override
  String get saveAsSeparateMarkdown =>
      'Выберите отдельный файл Markdown, который ещё не открыт.';

  @override
  String get notesNewFromRetainedText => 'Новая заметка из сохранённого текста';

  @override
  String get notesAccountThrottled =>
      'Nextcloud запросил паузу. Подождите перед повторным входом.';

  @override
  String get notesSettingsRefreshing =>
      'Обновление Notes после подтверждения настроек';

  @override
  String get notesExportOperationFailed =>
      'Экспорт не опубликован. Проверьте источник и место назначения, затем повторите.';

  @override
  String get notesRecoveryCreatedNotOpened =>
      'Восстановленная заметка сохранена, но не открылась. Завершите правки редактора или свойств и откройте эту существующую заметку.';

  @override
  String get notesSettingsPendingNotes =>
      'Изменению мешают ожидающие заметки, конфликты или неопределённые создания. Синхронизируйте или проверьте их в Notes, затем повторите сохранение черновика настроек.';

  @override
  String get notesSettingsPendingAttachments =>
      'Изменению мешают операции с вложениями. Проверьте их в Notes, затем повторите сохранение сохранённого черновика настроек.';

  @override
  String get notesAccountServerAddress =>
      'Используйте канонический HTTPS-адрес Nextcloud и войдите снова. Адрес или перенаправление не удалось проверить.';

  @override
  String get notesAccountUnsupported =>
      'Notes недоступен или API не поддерживается. Включите Nextcloud Notes с API основной версии 1, дополнительной 4 или новее.';

  @override
  String get notesAccountAuthorizeAgain =>
      'Nextcloud отклонил учётные данные. Повторно авторизуйте или подключите аккаунт.';

  @override
  String get notesAccountCheckForbidden =>
      'Nextcloud запретил проверку возможностей Notes. Попросите администратора разрешить её и повторите.';

  @override
  String get notesAccountMalformed =>
      'Не удалось проверить ответ Nextcloud. Проверьте установку сервера и войдите снова.';

  @override
  String get notesAccountTimedOut =>
      'Время входа истекло. Начните заново и завершите авторизацию в браузере.';

  @override
  String get notesAccountBrowserUnavailable =>
      'Системный браузер не открылся. Проверьте браузер по умолчанию и войдите снова.';

  @override
  String get notesAccountNetwork =>
      'Nextcloud недоступен. Проверьте соединение и сервер и войдите снова.';

  @override
  String get notesAccountRejected =>
      'Nextcloud отклонил запрос возможностей. Проверьте доступ с администратором и повторите.';

  @override
  String get notesAccountFailed =>
      'Настройка аккаунта не завершена. Повторите вход.';

  @override
  String get notesTransferSourceChanged =>
      'Источник изменился после проверки. Проверьте текущий файл или создайте новый снимок перед повтором.';

  @override
  String get notesTransferUnreadable =>
      'Источник не удалось прочитать. Проверьте доступ к файлу или папке и выполните проверку снова.';

  @override
  String get notesTransferInvalidSnapshot =>
      'Снимок недействителен или не поддерживается. Выберите корректный снимок BusyMark Notes или источник Markdown.';

  @override
  String get notesTransferMediaLimit =>
      'Медиа превышает предел импорта. Уменьшите медиа затронутого элемента и проверьте снова.';

  @override
  String get notesTransferUnsafeSource =>
      'Источник содержит небезопасный путь. Выберите файлы внутри исходной папки и проверьте снова.';

  @override
  String get notesTransferDestination =>
      'Не удалось записать экспорт. Проверьте доступ и свободное место в назначении, затем повторите.';

  @override
  String get notesTransferOperationFailed =>
      'Передача не завершена. Проверьте затронутые элементы и повторите. Ранее импортированные элементы сохранены.';

  @override
  String get notesExportPublishedWithOmissions =>
      'Экспорт доступен с пропусками';

  @override
  String get notesBatchUnchanged => 'Запрошенные значения уже установлены.';

  @override
  String get notesBatchReadOnly =>
      'Заметка доступна только для чтения. Защищённые свойства менять нельзя; избранное менять можно.';

  @override
  String get notesBatchReviewChanged =>
      'Заметка изменилась после проверки. Проверьте её текущее состояние перед повтором действия.';

  @override
  String get notesBatchMissing =>
      'Заметка больше недоступна. Обновите список и проверьте выбранные элементы.';

  @override
  String get notesBatchStorage =>
      'Локальное сохранение не удалось. Проверьте хранилище и повторите этот элемент; успешные элементы сохранены.';

  @override
  String get notesBatchDeleteHelp =>
      'BusyMark проверяет и удаляет каждую заметку отдельно. Для удаления заметок с сервера нужно подключение.';

  @override
  String get notesBatchDeleteHistoryFailed =>
      'BusyMark не смог сохранить заметку в локальной истории. Заметка оставлена.';

  @override
  String get notesBatchDeleteUncertain =>
      'Nextcloud не подтвердил удаление. Обновите и проверьте заметку перед повторной попыткой.';

  @override
  String get notesRemoteReviewChanged =>
      'Заметка на сервере изменилась. Черновик слияния сохранён. Проверьте новое сравнение и заново выберите решение.';

  @override
  String get notesReviewRemote => 'Я проверил текущую версию на сервере';

  @override
  String get wsModuleCapsNotPublished =>
      'Правило регистра модуля не публикуется.';

  @override
  String get wsTitleOverridesAction => 'Заголовки экземпляра и оглавления…';

  @override
  String get wsHeadingNotPublished => 'Не публикуется этим сборщиком.';

  @override
  String get wsMarkdownInstanceTitleLimitation =>
      'Закреплённый builder не публикует заголовки экземпляров в темах Markdown. Разметка сохраняется; проверьте исходник.';

  @override
  String get wsTopicIdentity => 'ID темы';

  @override
  String get wsElementAnchor => 'Якорь элемента';

  @override
  String get wsHeadingText => 'Текст заголовка';

  @override
  String get wsDefaultTitle => 'Заголовок по умолчанию';

  @override
  String get wsTopicNavigation => 'Навигация темы';

  @override
  String get wsHeadingOptions => 'Атрибуты заголовка';

  @override
  String get wsDocumentOptions => 'Настройки документа';

  @override
  String get wsSettingsPresent => 'Есть явные настройки';

  @override
  String get wsTitleOverrideExplanation =>
      'Переопределяет опубликованный заголовок; текст заголовка не меняется.';

  @override
  String get wsIgnoreVariables => 'Считать переменные буквальным текстом';

  @override
  String get wsIgnoreVariablesExplanation =>
      'Если включено, текст, похожий на переменные, не подставляется.';

  @override
  String get wsInstanceSelection => 'Экземпляры справки';

  @override
  String get wsInstanceExplanation =>
      'Выберите выпуски справки по именам, группам, спискам, исключениям или выражениям.';

  @override
  String get wsFilterExplanation =>
      'Фильтрует повторно используемое содержимое по критериям; не выбирает экземпляр справки.';

  @override
  String get wsContextHelp => 'ID контекстной справки';

  @override
  String get wsCapitalization => 'Регистр';

  @override
  String get wsLibraryTopic => 'Библиотечная тема';

  @override
  String get wsLastModified => 'Последнее изменение';

  @override
  String get wsMissingTopicHeading =>
      'H1 темы отсутствует. Добавьте его в исходнике.';

  @override
  String get wsMultipleTopicHeadings =>
      'Первый H1 определяет заголовок темы. Остальные H1 — отдельные заголовки.';

  @override
  String get wsTopicIdentityMismatch =>
      'Корневой id отличается от ID по имени файла. Используйте переименование файла темы или проверьте исходник.';

  @override
  String get wsUnsupportedProperties =>
      'Неподдерживаемые атрибуты сохраняются. Проверьте их в исходнике.';

  @override
  String get wsGeneratedAnchor =>
      'Сгенерированный якорь; значение создаёт переопределение.';

  @override
  String get wsHeadingBuilderLimitation =>
      'Закреплённый builder не публикует атрибуты H1. Они принадлежат заголовку, а не корню XML.';

  @override
  String get closeOtherTabs => 'Закрыть другие вкладки';

  @override
  String get tocTopicFromTemplate => 'Тема из шаблона...';

  @override
  String get tocSaveAsTemplate => 'Сохранить как шаблон';

  @override
  String get tocTemplateDialog => 'Создать тему из шаблона';

  @override
  String get tocTemplatesEditor => 'Шаблоны файлов и кода';

  @override
  String get tocEditTemplates => 'Изменить шаблоны...';

  @override
  String get tocCreateCustomTemplate => 'Создать пользовательский шаблон...';

  @override
  String get tocTemplateCreated => 'Шаблон создан';

  @override
  String get tocTemplateDefault => 'Стандартные';

  @override
  String get tocTemplateCustom => 'Пользовательские';

  @override
  String get tocTemplateFilename => 'Имя файла:';

  @override
  String get tocTemplateMarkdown => 'Markdown (.md)';

  @override
  String get tocTemplateXml => 'XML (.topic)';

  @override
  String get tocTemplatesInternal => 'Внутренние';

  @override
  String get tocTemplateUnnamed => 'Без имени';

  @override
  String get tocTemplateNew => 'Новый шаблон...';

  @override
  String get tocTemplateName => 'Имя:';

  @override
  String get tocTemplateExtension => 'Расширение:';

  @override
  String get tocTemplateLoadError =>
      'Не удалось загрузить шаблоны. Существующие шаблоны не изменены.';

  @override
  String get tocTemplateSaveError =>
      'Не удалось сохранить шаблоны. Ваши изменения остались в редакторе.';

  @override
  String get tocTemplateConflict =>
      'Шаблоны изменены в другом окне. Отмените изменения и снова откройте редактор.';

  @override
  String get tocTemplateDuplicateName =>
      'Шаблон с таким именем и расширением уже существует.';

  @override
  String get tocTemplateFormat => 'Формат:';

  @override
  String get tocTemplateReset => 'Сбросить';

  @override
  String get tocTemplateRetry => 'Повторить';

  @override
  String tocRemoveElementsDialog(int count) {
    return 'Удалить $count элементов оглавления';
  }

  @override
  String get tocRemoveElementsRetainFiles =>
      'Исходные файлы, связанные с этими элементами оглавления, не будут удалены.';

  @override
  String get tocOk => 'ОК';

  @override
  String get tocSelectExistingTopic =>
      'Выберите тему для добавления в текущий экземпляр';

  @override
  String get tocGroupName => 'Название группы';

  @override
  String get tocMoveLineUp => 'Переместить строку вверх';

  @override
  String get tocMoveLineDown => 'Переместить строку вниз';

  @override
  String get tocEmptyMdTopic => 'Пустая тема MD';

  @override
  String get tocEmptyXmlTopic => 'Пустая тема XML';

  @override
  String get tocCopySpecial => 'Специальное копирование';

  @override
  String tocCopyFileName(String name) {
    return 'Имя файла темы \'$name\'';
  }

  @override
  String get tocCopyFilePath => 'Путь к файлу темы';

  @override
  String tocCopyTopicTitle(String title) {
    return 'Заголовок темы \'$title\'';
  }

  @override
  String tocCopyElementId(String id) {
    return 'ID элемента оглавления \'$id\'';
  }

  @override
  String get tocCopyFileNameUnavailable => 'Имя файла темы';

  @override
  String get tocCopyTopicTitleUnavailable => 'Заголовок темы';

  @override
  String get tocCopyElementIdUnavailable => 'ID элемента оглавления';

  @override
  String get tocEditTitleAction => 'Изменить заголовок...';

  @override
  String get tocEditTitleDialog => 'Изменить заголовок';

  @override
  String get tocRemoveElementAction => 'Удалить элемент оглавления...';

  @override
  String get tocSetHomePage => 'Назначить домашней страницей';

  @override
  String tocGoToElement(String fileName) {
    return 'Перейти к элементу оглавления в «$fileName»';
  }

  @override
  String get tocSynchronize => 'Синхронизировать оглавление и редактор';

  @override
  String get tocEmptyGroupAction => 'Пустая группа';

  @override
  String get tocNewEmptyGroup => 'Новая пустая группа';

  @override
  String get tocGroupAction => 'Сгруппировать';

  @override
  String get tocNewGroup => 'Новая группа';

  @override
  String get tocSortChildren => 'Сортировать дочерние темы по алфавиту';

  @override
  String get tocLinkTopicFiles => 'Связать файлы тем с оглавлением...';

  @override
  String get addLocalMarkdownFiles => 'Добавить локальные файлы Markdown';

  @override
  String get tocTitleField => 'Заголовок в оглавлении:';

  @override
  String get tocTopicTitleField => 'Заголовок темы:';

  @override
  String get tocAdvancedSettings => 'Дополнительные настройки';

  @override
  String tocInstanceTitleField(String instanceId) {
    return 'Заголовок для «$instanceId»:';
  }

  @override
  String get tocOnlyTitleField => 'Заголовок только для оглавления:';

  @override
  String get tocInstanceTitleExplanation =>
      'Используется только для текущего экземпляра. По умолчанию наследуется от заголовка темы.';

  @override
  String get tocOnlyTitleExplanation =>
      'Используется только в оглавлении. По умолчанию наследуется от заголовка темы или заголовка экземпляра, если он задан. О заголовках рассказано';

  @override
  String get tocTitleDocumentationLink => 'здесь';

  @override
  String get tocFindUsages => 'Поиск';

  @override
  String get tocRefactorMenu => 'Рефакторинг';

  @override
  String get tocSafeDelete => 'Безопасное удаление';

  @override
  String get tocDuplicate => 'Дублировать';

  @override
  String get tocDuplicateFilename => 'Имя файла темы:';

  @override
  String get tocDuplicateDialog => 'Дублировать тему';

  @override
  String get pdfTitlePage => 'Титульная страница';

  @override
  String get pdfIncludeTitlePage => 'Добавить титульную страницу';

  @override
  String get pdfTitlePageNote =>
      'На этой странице нет колонтитулов и видимого номера страницы.';

  @override
  String get pdfTitlePageTitle => 'Заголовок';

  @override
  String get pdfTitlePageSubtitle => 'Подзаголовок';

  @override
  String get pdfTitlePageAuthor => 'Автор';

  @override
  String get pdfTitlePageOrganization => 'Организация';

  @override
  String get pdfTitlePageVersion => 'Версия';

  @override
  String get pdfTitlePageDate => 'Дата';

  @override
  String get pdfTitlePageTitleRequired =>
      'Введите заголовок титульной страницы.';

  @override
  String get pdfTocSectionNote =>
      'Начинается с отдельной страницы и может занимать несколько страниц.';

  @override
  String get appTitle => 'BusyMark';

  @override
  String get appSubtitle =>
      'Редактор файлов Markdown и проектов документации, совместимых с Writerside.';

  @override
  String get aboutBusyMark => 'О приложении BusyMark';

  @override
  String get aboutTagline =>
      'Рабочее пространство для документов Markdown, Nextcloud Notes и проектов Writerside.';

  @override
  String get aboutAppInformation => 'Сведения о приложении';

  @override
  String get aboutLicenseLabel => 'Лицензия';

  @override
  String get aboutLicenseName => 'Apache License 2.0';

  @override
  String get aboutWebsite => 'Веб-сайт';

  @override
  String get aboutSourceCode => 'Исходный код';

  @override
  String get reportIssue => 'Сообщить о проблеме';

  @override
  String get feedbackCategory => 'Категория';

  @override
  String get feedbackChooseCategory => 'Выберите категорию';

  @override
  String get feedbackCategoryProblem => 'Проблема или ошибка';

  @override
  String get feedbackCategoryFeature => 'Запрос функции';

  @override
  String get feedbackCategoryPrivacySecurity =>
      'Проблема конфиденциальности или безопасности';

  @override
  String get feedbackCategoryUsability => 'Проблема удобства использования';

  @override
  String get feedbackCategoryOther => 'Другое';

  @override
  String get feedbackSubject => 'Тема';

  @override
  String get feedbackMessage => 'Подробное сообщение';

  @override
  String get feedbackReplyEmail => 'Эл. адрес для ответа (необязательно)';

  @override
  String get feedbackIncludeTechnicalDetails => 'Включить технические сведения';

  @override
  String get feedbackTechnicalDetailsDisclosure =>
      'Если этот параметр включён, добавляются только версия операционной системы Linux и язык и регион приложения BusyMark. Журналы, файлы, данные учётной записи и другие диагностические сведения не прикрепляются.';

  @override
  String get feedbackSubmit => 'Отправить';

  @override
  String get feedbackSubmitting => 'Отправка…';

  @override
  String get feedbackCategoryRequired => 'Выберите категорию.';

  @override
  String get feedbackSubjectLength =>
      'Тема должна содержать от 3 до 120 символов.';

  @override
  String get feedbackMessageLength =>
      'Сообщение должно содержать от 10 до 5000 символов.';

  @override
  String get feedbackReplyEmailInvalid =>
      'Введите действительный адрес электронной почты или оставьте поле пустым.';

  @override
  String get feedbackConnectionFailure =>
      'BusyMark не удалось подключиться. Проверьте интернет-соединение и повторите попытку.';

  @override
  String get feedbackTimeoutFailure =>
      'Время ожидания запроса истекло. Повторите попытку.';

  @override
  String get feedbackRateLimitedFailure =>
      'Из этого соединения отправлено слишком много отчётов. Подождите и повторите попытку.';

  @override
  String get feedbackRejectedFailure =>
      'Сервер отклонил сообщение. Проверьте поля формы и повторите попытку.';

  @override
  String get feedbackServerFailure =>
      'Сервер не смог принять отчёт. Повторите попытку позже.';

  @override
  String feedbackSuccess(String id) {
    return 'Отзыв отправлен. Идентификатор обращения: $id';
  }

  @override
  String get advanced => 'Дополнительно';

  @override
  String get addToGit => 'Добавить в Git';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get apply => 'Применить';

  @override
  String get back => 'Назад';

  @override
  String get bottomLeft => 'Внизу слева';

  @override
  String get bottomRight => 'Внизу справа';

  @override
  String get cancel => 'Отмена';

  @override
  String get choose => 'Выбрать';

  @override
  String get chooseLocation => 'Выбрать расположение';

  @override
  String get copy => 'Копировать';

  @override
  String get copyPlainText => 'Копировать как обычный текст';

  @override
  String get clipboardCopyFailed =>
      'Не удалось скопировать выделенный фрагмент в буфер обмена.';

  @override
  String get copyName => 'Копировать имя';

  @override
  String get copyFileName => 'Копировать имя файла';

  @override
  String get copyPath => 'Копировать путь';

  @override
  String get create => 'Создать';

  @override
  String get creating => 'Создание…';

  @override
  String get cut => 'Вырезать';

  @override
  String get promoteSection => 'Повысить уровень раздела';

  @override
  String get demoteSection => 'Понизить уровень раздела';

  @override
  String get moveSectionUp => 'Переместить раздел вверх';

  @override
  String get moveSectionDown => 'Переместить раздел вниз';

  @override
  String get confirmDeleteSectionTitle => 'Удалить раздел?';

  @override
  String confirmDeleteSectionMessage(String name) {
    return 'Удалить раздел «$name» со всем его содержимым? Это действие нельзя отменить.';
  }

  @override
  String get darkTheme => 'Тёмная';

  @override
  String get delete => 'Удалить';

  @override
  String get discard => 'Не сохранять';

  @override
  String get editor => 'Редактор';

  @override
  String get file => 'Файл';

  @override
  String get fileHistory => 'История файла';

  @override
  String get folder => 'Папка';

  @override
  String get insert => 'Вставить';

  @override
  String get keyboardShortcuts => 'Сочетания клавиш';

  @override
  String get commandUnavailableInContext =>
      'Эта команда недоступна в текущем контексте.';

  @override
  String get lightTheme => 'Светлая';

  @override
  String get mainMenu => 'Главное меню';

  @override
  String get fullScreen => 'Полноэкранный режим';

  @override
  String get markdown => 'Markdown';

  @override
  String get newResource => 'Создать';

  @override
  String get open => 'Открыть';

  @override
  String get openInFiles => 'Открыть в Файлах';

  @override
  String get pathActions => 'Действия с путём';

  @override
  String get outline => 'Структура';

  @override
  String get overwrite => 'Перезаписать';

  @override
  String get paste => 'Вставить';

  @override
  String get reading => 'Режим чтения';

  @override
  String get removeFromRecent => 'Удалить из недавних';

  @override
  String get recent => 'Недавние';

  @override
  String get redo => 'Повторить';

  @override
  String get save => 'Сохранить';

  @override
  String get search => 'Поиск';

  @override
  String get selectAll => 'Выделить всё';

  @override
  String get settings => 'Настройки';

  @override
  String get source => 'Исходный текст';

  @override
  String get split => 'Двойной';

  @override
  String get systemTheme => 'Как в системе';

  @override
  String get theme => 'Тема оформления';

  @override
  String get appLanguage => 'Язык интерфейса';

  @override
  String get systemLanguage => 'Как в системе';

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
  String get toggleSidebar => 'Боковая панель';

  @override
  String get topLeft => 'Вверху слева';

  @override
  String get topRight => 'Вверху справа';

  @override
  String get undo => 'Отменить';

  @override
  String get validate => 'Проверить';

  @override
  String get validation => 'Проверка';

  @override
  String get viewMode => 'Режим просмотра';

  @override
  String get welcome => 'Добро пожаловать';

  @override
  String get writerside => 'Writerside';

  @override
  String get xml => 'XML';

  @override
  String get fileTypeMarkdown => 'Markdown';

  @override
  String get fileTypeImages => 'Изображения';

  @override
  String get openMarkdownFile => 'Открыть файл Markdown';

  @override
  String get markdownFileExtensions => '.md или .markdown';

  @override
  String get openFolderOrWritersideProject =>
      'Открыть папку или проект Writerside';

  @override
  String get markdownFolderOrWritersideProject =>
      'Папка с Markdown или проект, совместимый с Writerside';

  @override
  String get noOpenFile => 'Нет открытого файла';

  @override
  String get shortcutDeleteTreeItemDescription =>
      'Удалить выбранный элемент в разделе «Файлы» или убрать выбранную тему из оглавления';

  @override
  String get shortcutGroupGeneral => 'Общие';

  @override
  String get home => 'Главная';

  @override
  String get openMenu => 'Меню «Открыть»';

  @override
  String get newNextcloudNote => 'Новая заметка Nextcloud';

  @override
  String get shortcutNewDocument => 'Меню «Создать»';

  @override
  String get shortcutNewDocumentDescription =>
      'Показать меню создания ресурсов';

  @override
  String get shortcutOpenDescription => 'Показать меню открытия ресурсов';

  @override
  String get shortcutSaveDescription => 'Сохранить текущий документ';

  @override
  String get shortcutSearchDescription =>
      'Искать в текущем рабочем пространстве';

  @override
  String get shortcutKeyboardShortcutsDescription =>
      'Настроить сочетания клавиш приложения';

  @override
  String get shortcutSyntaxReferenceDescription =>
      'Открыть справочник по синтаксису';

  @override
  String get shortcutSettingsDescription => 'Открыть настройки BusyMark';

  @override
  String get shortcutNextTab => 'Следующая вкладка';

  @override
  String get shortcutNextTabDescription =>
      'Перейти к следующей открытой вкладке';

  @override
  String get shortcutPreviousTab => 'Предыдущая вкладка';

  @override
  String get shortcutPreviousTabDescription =>
      'Перейти к предыдущей открытой вкладке';

  @override
  String get shortcutCloseTab => 'Закрыть вкладку';

  @override
  String get shortcutCloseTabDescription => 'Закрыть активную вкладку';

  @override
  String get shortcutCloseAllTabs => 'Закрыть все вкладки';

  @override
  String get shortcutCloseAllTabsDescription => 'Закрыть все открытые вкладки';

  @override
  String get shortcutGroupTextEditing => 'Редактирование текста';

  @override
  String get shortcutSelectAllDescription =>
      'В режиме исходного текста выделить весь текст; в режиме редактора нажать дважды, чтобы выделить все блоки';

  @override
  String get shortcutCutDescription => 'Вырезать выделенный текст';

  @override
  String get shortcutCopyDescription => 'Скопировать выделенный текст';

  @override
  String get shortcutPasteDescription => 'Вставить из буфера обмена';

  @override
  String get shortcutPastePlainTextDescription =>
      'Вставить текст из буфера обмена без форматирования';

  @override
  String get shortcutUndoDescription => 'Отменить последнее изменение';

  @override
  String get shortcutRedoDescription =>
      'Повторить последнее отменённое изменение';

  @override
  String get shortcutInsertIndentation => 'Вставить отступ';

  @override
  String get shortcutInsertIndentationDescription =>
      'Вставить отступ в позицию курсора';

  @override
  String get shortcutOutdentSource => 'Уменьшить отступ в исходном тексте';

  @override
  String get shortcutOutdentSourceDescription =>
      'Убрать один уровень отступа в режиме исходного текста';

  @override
  String get shortcutEscape => 'Закрыть поиск или снять выделение блоков';

  @override
  String get shortcutEscapeDescription =>
      'Закрыть поиск по рабочему пространству или снять выделение блоков в режиме редактора';

  @override
  String get shortcutGroupFormatting => 'Форматирование';

  @override
  String get shortcutBoldDescription =>
      'Включить или отключить полужирное начертание для выделенного текста';

  @override
  String get shortcutItalicDescription =>
      'Включить или отключить курсив для выделенного текста';

  @override
  String get shortcutUnderlineDescription =>
      'Включить или отключить подчёркивание для выделенного текста';

  @override
  String get shortcutLinkDescription => 'Вставить или изменить ссылку';

  @override
  String get shortcutInlineCodeDescription =>
      'Включить или отключить встроенный код для выделенного текста';

  @override
  String get shortcutStrikethroughDescription =>
      'Включить или отключить зачёркивание для выделенного текста';

  @override
  String get shortcutGroupBlocks => 'Блоки';

  @override
  String get shortcutParagraphDescription => 'Сделать текущий блок абзацем';

  @override
  String get shortcutHeading1Description => 'Сделать текущий блок заголовком 1';

  @override
  String get shortcutHeading2Description => 'Сделать текущий блок заголовком 2';

  @override
  String get shortcutHeading3Description => 'Сделать текущий блок заголовком 3';

  @override
  String get shortcutHeading4Description => 'Сделать текущий блок заголовком 4';

  @override
  String get shortcutHeading5Description => 'Сделать текущий блок заголовком 5';

  @override
  String get shortcutHeading6Description => 'Сделать текущий блок заголовком 6';

  @override
  String get shortcutGroupLists => 'Списки';

  @override
  String get numberedList => 'Нумерованный список';

  @override
  String get shortcutNumberedListDescription =>
      'Включить или отключить форматирование нумерованного списка';

  @override
  String get bulletedList => 'Маркированный список';

  @override
  String get shortcutBulletedListDescription =>
      'Включить или отключить форматирование маркированного списка';

  @override
  String get checklist => 'Контрольный список';

  @override
  String get shortcutChecklistDescription =>
      'Включить или отключить форматирование списка задач';

  @override
  String get shortcutGroupSidebar => 'Боковая панель';

  @override
  String get contentViewMenu => 'Вид содержимого';

  @override
  String get sidebarViewMenu => 'Вид боковой панели';

  @override
  String get createMarkdownFile => 'Создать файл Markdown';

  @override
  String get createMarkdownFileDescription =>
      'Создать локальный несохранённый документ Markdown';

  @override
  String get createWritersideProject => 'Создать проект Writerside';

  @override
  String get createWritersideProjectDescription =>
      'Создать локальный проект, совместимый с Writerside';

  @override
  String get defaultProjectName => 'Документация';

  @override
  String get defaultInstanceName => 'Руководство пользователя';

  @override
  String get defaultStartTopicTitle => 'Начало работы';

  @override
  String get projectName => 'Название проекта';

  @override
  String get directoryName => 'Имя каталога';

  @override
  String get instanceName => 'Имя экземпляра';

  @override
  String get instanceId => 'ID экземпляра';

  @override
  String get startTopicTitle => 'Заголовок стартовой темы';

  @override
  String get location => 'Расположение';

  @override
  String get projectNameRequired => 'Укажите название проекта.';

  @override
  String get directoryNameRequired => 'Укажите имя каталога.';

  @override
  String get useSingleSafeDirectoryName =>
      'Используйте одно допустимое имя каталога.';

  @override
  String get useLowercaseIdentifier =>
      'Используйте идентификатор в нижнем регистре: буквы, цифры, подчёркивания или дефисы.';

  @override
  String get startTopicTitleRequired => 'Укажите заголовок стартовой темы.';

  @override
  String get createWritersideProjectFailed =>
      'Не удалось создать проект Writerside.';

  @override
  String get settingsTitle => 'Настройки BusyMark';

  @override
  String get autoSave => 'Автосохранение';

  @override
  String get autoSaveDescription =>
      'Автоматически сохранять изменения в файле после короткой паузы бездействия.';

  @override
  String get wordWrap => 'Перенос строк';

  @override
  String get wordWrapDescription =>
      'Переносить длинные строки по ширине редактора вместо горизонтальной прокрутки.';

  @override
  String get editorFontSize => 'Размер шрифта редактора';

  @override
  String get validateOnEdit => 'Проверять при редактировании';

  @override
  String get clearRecentWorkspaces => 'Очистить недавнюю историю';

  @override
  String get editingButtonsPosition => 'Положение кнопок редактирования';

  @override
  String get editingButtonsPositionDescription =>
      'Выберите, где будут отображаться плавающие кнопки редактирования WYSIWYG.';

  @override
  String get editingButtonsDirection => 'Ориентация кнопок редактирования';

  @override
  String get editingButtonsDirectionDescription =>
      'Выберите, как расположить плавающие кнопки редактирования WYSIWYG: горизонтально или вертикально.';

  @override
  String get horizontal => 'Горизонтально';

  @override
  String get vertical => 'Вертикально';

  @override
  String get privacy => 'Конфиденциальность';

  @override
  String get allowRemoteImages => 'Загружать удалённые изображения';

  @override
  String get allowRemoteImagesDescription =>
      'Разрешить загрузку изображений в предварительном просмотре Markdown и редакторе по URL-адресам http и https.';

  @override
  String get clearRemoteImagePermissions =>
      'Очистить разрешения для изображений в рабочих пространствах';

  @override
  String get clearRemoteImagePermissionsDescription =>
      'Забыть все разрешения рабочих пространств на загрузку удалённых изображений.';

  @override
  String get clearGitWorkspaceTrust =>
      'Очистить список доверенных рабочих областей Git';

  @override
  String get clearGitWorkspaceTrustDescription =>
      'Спрашивать перед включением функций Git для ранее доверенных рабочих областей.';

  @override
  String get settingsEditingButtonsSectionTitle => 'Кнопки редактирования';

  @override
  String get spellingDictionaries => 'Орфографические словари';

  @override
  String get spellingDictionariesDescription =>
      'Установка и управление орфографическими словарями';

  @override
  String get settingsDictionariesSectionTitle => 'Словари';

  @override
  String get availableSpellingDictionaries => 'Доступные словари';

  @override
  String get customSpellingDictionaries => 'Пользовательские словари';

  @override
  String get spellingDictionaryProblems => 'Проблемы со словарями';

  @override
  String get settingsWindowSectionTitle => 'Окно';

  @override
  String get settingsReopenWorkspaceOnStartupTitle =>
      'Открывать предыдущее рабочее пространство при запуске';

  @override
  String get settingsReopenWorkspaceOnStartupDescription =>
      'Открывать рабочее пространство и вкладки предыдущего сеанса при запуске BusyMark.';

  @override
  String get settingsConfirmCloseWithUnsavedChangesTitle =>
      'Подтверждать закрытие при несохранённых изменениях';

  @override
  String get settingsConfirmCloseWithUnsavedChangesDescription =>
      'Спрашивать перед закрытием BusyMark, если в документах есть несохранённые изменения.';

  @override
  String get closeUnsavedChangesTitle => 'Несохранённые изменения';

  @override
  String get closeUnsavedChangesSingleMessage =>
      'В этом документе есть несохранённые изменения. Сохранить изменения перед закрытием BusyMark?';

  @override
  String closeUnsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'В $count документах есть несохранённые изменения. Сохранить изменения перед закрытием BusyMark?',
      many:
          'В $count документах есть несохранённые изменения. Сохранить изменения перед закрытием BusyMark?',
      few:
          'В $count документах есть несохранённые изменения. Сохранить изменения перед закрытием BusyMark?',
      one:
          'В $count документе есть несохранённые изменения. Сохранить изменения перед закрытием BusyMark?',
      zero: 'Сохранить изменения перед закрытием BusyMark?',
    );
    return '$_temp0';
  }

  @override
  String get closeUnsavedChangesCancel => 'Отмена';

  @override
  String get closeUnsavedChangesDiscard => 'Не сохранять';

  @override
  String get closeUnsavedChangesSave => 'Сохранить';

  @override
  String get currentFile => 'текущий файл';

  @override
  String get unsavedChanges => 'Несохранённые изменения';

  @override
  String unsavedChangesMessage(String fileName) {
    return 'В файле $fileName есть несохранённые изменения. Сохранить их перед продолжением?';
  }

  @override
  String unsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count документа содержит несохранённые изменения. Сохранить каждый перед продолжением?',
      many:
          '$count документов содержат несохранённые изменения. Сохранить каждый перед продолжением?',
      few:
          '$count документа содержат несохранённые изменения. Сохранить каждый перед продолжением?',
      one:
          '$count документ содержит несохранённые изменения. Сохранить каждый перед продолжением?',
    );
    return '$_temp0';
  }

  @override
  String get fileChangedOnDisk => 'Файл изменён на диске';

  @override
  String get fileChangedOnDiskMessage =>
      'Этот файл был изменён на диске после открытия. Перезаписать его?';

  @override
  String get untitledMarkdownFileName => 'Без названия.md';

  @override
  String get unorderedList => 'Маркированный список';

  @override
  String get orderedList => 'Нумерованный список';

  @override
  String get taskList => 'Список задач';

  @override
  String get toggleTaskChecked => 'Установить или снять отметку с задачи';

  @override
  String get indentListItem => 'Увеличить отступ элемента списка';

  @override
  String get outdentListItem => 'Уменьшить отступ элемента списка';

  @override
  String get blockquote => 'Цитата';

  @override
  String get codeBlock => 'Блок кода';

  @override
  String get codeBlockLanguage => 'Язык блока кода';

  @override
  String get image => 'Изображение';

  @override
  String get video => 'Видео';

  @override
  String get openVideo => 'Воспроизвести видео';

  @override
  String get pauseVideo => 'Приостановить видео';

  @override
  String get videoUnavailable => 'Видео недоступно';

  @override
  String get videoPreview => 'Предпросмотр видео';

  @override
  String get diagnosticWritersideVideoMissingSource =>
      'У видео отсутствует атрибут src.';

  @override
  String diagnosticWritersideVideoUnsupportedSource(String source) {
    return 'Неподдерживаемый источник видео: $source';
  }

  @override
  String diagnosticWritersideVideoMissingFile(String source) {
    return 'Видеофайл не существует: $source';
  }

  @override
  String diagnosticWritersideVideoMissingPreview(String preview) {
    return 'Изображение предпросмотра видео не существует: $preview';
  }

  @override
  String get inlineImage => 'Встроенное изображение';

  @override
  String get table => 'Таблица';

  @override
  String get htmlBlock => 'Блок HTML';

  @override
  String get htmlContentDefault => 'Содержимое HTML';

  @override
  String get shortcutHtmlBlockDescription => 'Вставить или изменить блок HTML';

  @override
  String get renderedHtml => 'Отрисованный HTML';

  @override
  String get editHtml => 'Редактировать HTML';

  @override
  String get htmlSource => 'Исходный HTML';

  @override
  String get thematicBreak => 'Горизонтальная линия';

  @override
  String get bold => 'Полужирный';

  @override
  String get italic => 'Курсив';

  @override
  String get underline => 'Подчёркивание';

  @override
  String get strikethrough => 'Зачёркивание';

  @override
  String get inlineCode => 'Встроенный код';

  @override
  String get link => 'Ссылка';

  @override
  String get hardLineBreak => 'Принудительный перенос строки';

  @override
  String get insertBlankLine => 'Вставить пустую строку';

  @override
  String get textStyle => 'Стиль текста';

  @override
  String get paragraph => 'Абзац';

  @override
  String get heading1 => 'Заголовок 1';

  @override
  String get heading2 => 'Заголовок 2';

  @override
  String get heading3 => 'Заголовок 3';

  @override
  String get heading4 => 'Заголовок 4';

  @override
  String get heading5 => 'Заголовок 5';

  @override
  String get heading6 => 'Заголовок 6';

  @override
  String headingLevelAbbreviation(int level) {
    return 'H$level';
  }

  @override
  String get deleteTable => 'Удалить таблицу';

  @override
  String tableColumnNumber(int columnNumber) {
    return 'Столбец $columnNumber';
  }

  @override
  String get insertColumnLeft => 'Вставить столбец слева';

  @override
  String get insertColumnRight => 'Вставить столбец справа';

  @override
  String get deleteColumn => 'Удалить столбец';

  @override
  String get tableAlignmentUnspecified => 'Выравнивание: не задано';

  @override
  String get tableAlignmentLeft => 'Выравнивание: по левому краю';

  @override
  String get tableAlignmentCenter => 'Выравнивание: по центру';

  @override
  String get tableAlignmentRight => 'Выравнивание: по правому краю';

  @override
  String tableRowNumber(int rowNumber) {
    return 'Строка $rowNumber';
  }

  @override
  String get insertRowAbove => 'Вставить строку выше';

  @override
  String get insertRowBelow => 'Вставить строку ниже';

  @override
  String get deleteRow => 'Удалить строку';

  @override
  String get tableHeaderHint => 'Заголовок';

  @override
  String get tableCellHint => 'Ячейка';

  @override
  String get language => 'Язык';

  @override
  String get hideEditingButtons => 'Скрыть кнопки редактирования';

  @override
  String get showEditingButtons => 'Показать кнопки редактирования';

  @override
  String get altText => 'Альтернативный текст';

  @override
  String get editorPlaceholderText => 'текст';

  @override
  String get editorPlaceholderCode => 'код';

  @override
  String get editorPlaceholderAltText => 'альтернативный текст';

  @override
  String get describeTheImage => 'Опишите изображение';

  @override
  String get columns => 'Столбцы';

  @override
  String get rows => 'Строки';

  @override
  String tableHeaderNumber(int columnNumber) {
    return 'Заголовок $columnNumber';
  }

  @override
  String get tableCellDefault => 'Ячейка';

  @override
  String get noImageSource => 'Источник изображения не указан';

  @override
  String get remoteImageBlocked => 'Удалённое изображение заблокировано';

  @override
  String get remoteImageBlockedTooltip =>
      'Удалённое изображение заблокировано. Нажмите, чтобы выбрать способ загрузки.';

  @override
  String get remoteImagesBlockedTitle => 'Удалённые изображения заблокированы';

  @override
  String get remoteImagesBlockedMessage =>
      'Этот документ ссылается на изображения из интернета. Их загрузка может раскрыть сведения о вашей сети серверам, на которых размещены изображения.';

  @override
  String get loadThisRemoteImage => 'Загрузить это изображение';

  @override
  String get remoteImageMoreOptions => 'Другие варианты…';

  @override
  String get remoteImageMoreOptionsTitle =>
      'Разрешения для удалённых изображений';

  @override
  String get loadRemoteImagesInDocument =>
      'Загрузить изображения в этом документе';

  @override
  String get remoteImageUntilClose => 'До закрытия этого документа.';

  @override
  String remoteImageWorkspacePermissionDetail(String workspace) {
    return 'Разрешает удалённые изображения в $workspace, пока вы не очистите разрешения для рабочих пространств в настройках конфиденциальности.';
  }

  @override
  String get remoteImageGlobalPermissionDetail =>
      'Разрешает удалённые изображения во всём BusyMark, пока вы не отключите эту настройку в разделе конфиденциальности.';

  @override
  String get remoteImageGlobalSettingsDetail =>
      'Разрешает удалённые изображения во всём BusyMark. Разрешения рабочих пространств настраиваются отдельно.';

  @override
  String get loadRemoteImagesForWorkspace =>
      'Всегда разрешать в этом рабочем пространстве';

  @override
  String get alwaysLoadRemoteImages => 'Всегда загружать удалённые изображения';

  @override
  String get hideSidebar => 'Скрыть боковую панель';

  @override
  String get showSidebar => 'Показать боковую панель';

  @override
  String get showPreview => 'Показать предварительный просмотр';

  @override
  String get hidePreview => 'Скрыть предварительный просмотр';

  @override
  String get workspaceKindUnsavedMarkdown => 'Несохранённый файл Markdown';

  @override
  String get workspaceKindSingleMarkdown => 'Отдельный файл Markdown';

  @override
  String get workspaceKindMarkdownFolder => 'Папка с Markdown';

  @override
  String get workspaceKindWritersideModule => 'Модуль Writerside';

  @override
  String get problems => 'Проблемы';

  @override
  String diagnosticCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count диагностического сообщения',
      many: '$count диагностических сообщений',
      few: '$count диагностических сообщения',
      one: '$count диагностическое сообщение',
      zero: 'Нет диагностических сообщений',
    );
    return '$_temp0';
  }

  @override
  String get files => 'Файлы';

  @override
  String get toc => 'Оглавление';

  @override
  String get tocActions => 'Действия с оглавлением';

  @override
  String get markdownUnsaved => 'Markdown — не сохранён';

  @override
  String workspaceDetail(String kind, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$kind — $_temp0';
  }

  @override
  String get noFiles => 'Файлов нет';

  @override
  String get newFile => 'Новый файл';

  @override
  String get noWritersideToc => 'Оглавление Writerside отсутствует';

  @override
  String get tocSection => 'Раздел оглавления';

  @override
  String get newTopic => 'Новая тема';

  @override
  String get newChildTopic => 'Новая дочерняя тема';

  @override
  String get newSiblingTopic => 'Новая тема';

  @override
  String get renameTopicFile => 'Переименовать файл темы';

  @override
  String get topicPlacement => 'Расположение в оглавлении';

  @override
  String get tocRoot => 'В корне оглавления';

  @override
  String get afterSelectedTopic => 'После выбранной темы';

  @override
  String get insideSelectedTopic => 'Внутри выбранной темы';

  @override
  String get pasteAfterTopic => 'Вставить после';

  @override
  String get pasteAsChildTopic => 'Вставить как дочернюю тему';

  @override
  String get removeFromToc => 'Удалить из оглавления';

  @override
  String get confirmRemoveFromTocTitle => 'Удалить из оглавления?';

  @override
  String confirmRemoveFromTocMessage(String name) {
    return 'Удалить $name из этого оглавления? Файл темы будет сохранён.';
  }

  @override
  String get confirmDeleteTopicTitle => 'Удалить файл темы?';

  @override
  String confirmDeleteTopicMessage(String name) {
    return 'Удалить файл темы $name и убрать тему из всех оглавлений? Это действие нельзя отменить.';
  }

  @override
  String get safeDeleteTopicFile => 'Безопасно удалить файл темы…';

  @override
  String get removeTocElement => 'Удалить элемент оглавления';

  @override
  String get removeTocElements => 'Удалить элементы оглавления';

  @override
  String get reviewUsages => 'Просмотреть использования';

  @override
  String get deleteTopicFile => 'Удалить файл темы';

  @override
  String get removeAction => 'Удалить';

  @override
  String topicRemovalSummary(String topic) {
    return 'Удалить элемент оглавления «$topic»? Связанный с оглавлением исходный файл не будет удалён.';
  }

  @override
  String safeDeleteTopicSummary(String topic) {
    return 'Удалить «$topic» и безопасно обновить ссылки на неё во всём этом проекте Writerside.';
  }

  @override
  String childTopicsPromoted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дочерней темы будут перемещены на уровень выше.',
      many: '$count дочерних тем будут перемещены на уровень выше.',
      few: '$count дочерние темы будут перемещены на уровень выше.',
      one: '$count дочерняя тема будет перемещена на уровень выше.',
    );
    return '$_temp0';
  }

  @override
  String get topicIsHomePageRemovalWarning =>
      'Эта тема является домашней страницей этого экземпляра. Выберите другую домашнюю страницу перед её удалением из оглавления.';

  @override
  String get newHomePage => 'Новая домашняя страница';

  @override
  String get chooseHomePage => 'Выбрать домашнюю страницу';

  @override
  String get noHomePageReplacement =>
      'Добавьте или привяжите к этому экземпляру другую подходящую тему перед удалением его домашней страницы.';

  @override
  String get topicIsStartPageRemovalWarning =>
      'Эта тема является домашней страницей экземпляра. Назначьте другую домашнюю страницу перед удалением её исходного файла.';

  @override
  String topicUsagesCount(int count) {
    return 'Найдено использований: $count.';
  }

  @override
  String get noBreakingTopicUsages =>
      'Ссылок, которые перестали бы работать, не найдено.';

  @override
  String get topicUsagesFound => 'BusyMark нашёл следующие ссылки на эту тему.';

  @override
  String get topicUsageTocElements => 'Элементы оглавления';

  @override
  String get topicUsageStartPages => 'Домашние страницы';

  @override
  String get topicUsageTopicLinks => 'Ссылки на темы';

  @override
  String get topicUsageIncludes => 'Включения';

  @override
  String usageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count использования',
      many: '$count использований',
      few: '$count использования',
      one: '$count использование',
    );
    return '$_temp0';
  }

  @override
  String get refactoringOptions => 'Параметры рефакторинга';

  @override
  String get updateUsagesAutomatically =>
      'Обновить использования автоматически';

  @override
  String get updateUsagesAutomaticallyDescription =>
      'Удалить ссылки из оглавлений и включения, сохранив текст ссылок.';

  @override
  String get manualUsageUpdatesRequired =>
      'Некоторые использования необходимо изменить вручную перед этим рефакторингом.';

  @override
  String get setRedirectTo => 'Перенаправить на:';

  @override
  String get noRedirectDescription =>
      'Не перенаправлять старую опубликованную страницу.';

  @override
  String get redirectTarget => 'Цель перенаправления';

  @override
  String get remainingUsagesBlockRemoval =>
      'Просмотрите и обновите оставшиеся использования, прежде чем продолжить, или включите автоматическое обновление, если оно доступно.';

  @override
  String usagesOfTopic(String topic) {
    return 'Использования темы $topic';
  }

  @override
  String get noUsagesFound => 'Использований не найдено';

  @override
  String get outsideSelectedInstance => 'вне выбранного экземпляра';

  @override
  String get doRefactor => 'Выполнить рефакторинг';

  @override
  String get preview => 'Предпросмотр';

  @override
  String get topicRenamePreviewTitle => 'Предпросмотр переименования';

  @override
  String topicRenamePathChange(String oldPath, String newPath) {
    return 'Путь: $oldPath → $newPath';
  }

  @override
  String topicRenameIdChange(String oldId, String newId) {
    return 'ID темы: $oldId → $newId';
  }

  @override
  String topicRenameUrlChange(String instance, String oldName, String newName) {
    return 'Экземпляр $instance: $oldName → $newName';
  }

  @override
  String get topicRenameAffectedFiles => 'Затронутые файлы';

  @override
  String get orphanTopicTitle => 'Файл темы больше не используется';

  @override
  String get keepTopicFile => 'Сохранить файл темы';

  @override
  String orphanTopicMessage(String topic) {
    return '«$topic» больше нигде не используется в этом проекте Writerside. Удалите файл или сохраните его для использования в другом экземпляре.';
  }

  @override
  String get defaultNewTopicTitle => 'Новая тема';

  @override
  String get topicTitle => 'Название темы';

  @override
  String get fileName => 'Имя файла';

  @override
  String get topicTitleRequired => 'Укажите название темы.';

  @override
  String get fileNameRequired => 'Укажите имя файла.';

  @override
  String get rename => 'Переименовать';

  @override
  String get confirmDeleteFileTitle => 'Удалить файл?';

  @override
  String get confirmDeleteFolderTitle => 'Удалить папку?';

  @override
  String confirmDeleteFileMessage(String name) {
    return 'Удалить $name? Это действие нельзя отменить.';
  }

  @override
  String confirmDeleteFolderMessage(String name) {
    return 'Удалить $name и все файлы внутри? Это действие нельзя отменить.';
  }

  @override
  String get useSingleSafeFileName => 'Используйте одно допустимое имя файла.';

  @override
  String useExpectedExtension(String extension) {
    return 'Используйте расширение $extension для выбранного формата.';
  }

  @override
  String get useIdentifierCharacters =>
      'Перед расширением используйте только буквы, цифры, подчёркивания или дефисы.';

  @override
  String get topicIdAlreadyExists => 'ID темы уже существует.';

  @override
  String get createWritersideTopicFailed =>
      'Не удалось создать тему Writerside.';

  @override
  String get noOutline => 'Структура отсутствует';

  @override
  String expandKind(String kind) {
    return 'Развернуть $kind';
  }

  @override
  String collapseKind(String kind) {
    return 'Свернуть $kind';
  }

  @override
  String get foldKindSection => 'раздел';

  @override
  String get foldKindList => 'список';

  @override
  String get foldKindQuote => 'цитату';

  @override
  String get foldKindTag => 'тег';

  @override
  String get sourceSearchPreviousMatch => 'Предыдущее совпадение';

  @override
  String get sourceSearchNextMatch => 'Следующее совпадение';

  @override
  String get sourceSearchReplacement => 'Заменить на';

  @override
  String get sourceSearchReplaceCurrent => 'Заменить текущее совпадение';

  @override
  String get sourceSearchReplaceAndFindNext => 'Заменить и найти следующее';

  @override
  String get sourceSearchReplaceAll => 'Заменить всё';

  @override
  String get workspaceReplace => 'Заменить в рабочей области';

  @override
  String get reviewReplacements => 'Проверить замены';

  @override
  String get applyReplacements => 'Применить замены';

  @override
  String get skippedFiles => 'Пропущенные файлы';

  @override
  String get workspaceReplaceDirtyBuffer =>
      'Несохранённое содержимое редактора';

  @override
  String get workspaceReplaceDiskContent => 'Содержимое, сохранённое на диске';

  @override
  String selectFileMatches(int count) {
    return 'Выбрать все совпадения: $count';
  }

  @override
  String workspaceReplaceApplied(int matches, int files, int skipped) {
    return 'Заменено совпадений: $matches в файлах: $files; пропущено: $skipped.';
  }

  @override
  String documentFormatWithFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · Конечный перевод строки';
  }

  @override
  String documentFormatWithoutFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · Нет конечного перевода строки';
  }

  @override
  String get normalizeLineEndings => 'Нормализовать окончания строк';

  @override
  String get mixedLineEndingsSavePrompt =>
      'В документе используются смешанные окончания строк. Выберите формат.';

  @override
  String workspaceReplaceMixedLineEndings(String fileName) {
    return 'В $fileName используются смешанные окончания строк. Выберите формат перед заменой.';
  }

  @override
  String get workspaceReplaceIssueOversized => 'Слишком большой файл пропущен.';

  @override
  String get workspaceReplaceIssueUnreadable => 'Нечитаемый файл пропущен.';

  @override
  String get workspaceReplaceIssueInvalidUtf8 =>
      'Файл с недопустимой кодировкой UTF-8 пропущен.';

  @override
  String get workspaceReplaceIssueTruncated =>
      'Предпросмотр замен был сокращён.';

  @override
  String get workspaceReplaceIssueFileChanged =>
      'Файл, изменённый после предпросмотра, пропущен.';

  @override
  String get workspaceReplaceIssueBufferChanged =>
      'Буфер редактора, изменённый после предпросмотра, пропущен.';

  @override
  String get workspaceReplaceIssueNormalizationRequired =>
      'Перед заменой выберите нормализацию LF или CRLF.';

  @override
  String get workspaceReplaceIssuePartialConflict =>
      'Откат остановлен, поскольку файл был одновременно изменён. Некоторые замены могли сохраниться; вытесненное содержимое сохранено по указанному ниже пути.';

  @override
  String get workspaceReplaceIssueApplyFailed =>
      'Замены не применены, поскольку проверенный набор не удалось безопасно сохранить.';

  @override
  String externalChangesTitle(String fileName) {
    return 'Внешние изменения — $fileName';
  }

  @override
  String get externalFileDeleted => 'Этот файл был удалён с диска.';

  @override
  String get externalFileChanged =>
      'Этот файл изменился на диске, пока у вас были несохранённые изменения.';

  @override
  String recoveredDocumentReview(String fileName) {
    return 'Восстановлено несохранённое содержимое файла $fileName. Проверьте его, затем сохраните, сохраните как новый файл или отбросьте.';
  }

  @override
  String get compare => 'Сравнить';

  @override
  String get reloadFromDisk => 'Перезагрузить с диска';

  @override
  String get keepMine => 'Оставить мою версию';

  @override
  String get saveAs => 'Сохранить как';

  @override
  String get workspaceSearchIncomplete =>
      'Показана только часть результатов. Покажите больше или уточните поиск.';

  @override
  String get workspaceSearchShowMore => 'Показать больше результатов';

  @override
  String get workspaceSearchSkippedFiles =>
      'Поиск неполный. Эти файлы превышают 1 MiB или не могут быть прочитаны:';

  @override
  String get sourceLargeFileFeaturesPaused =>
      'Большой файл: подсветка и сворачивание приостановлены';

  @override
  String get nothingToRead => 'Нет содержимого для чтения';

  @override
  String get admonition => 'Блок-уведомление';

  @override
  String get quote => 'Цитата';

  @override
  String get note => 'Примечание';

  @override
  String get tip => 'Совет';

  @override
  String get warning => 'Предупреждение';

  @override
  String get tabs => 'Вкладки';

  @override
  String get tab => 'Вкладка';

  @override
  String get procedure => 'Процедура';

  @override
  String get step => 'Шаг';

  @override
  String get topic => 'Тема';

  @override
  String get chapter => 'Глава';

  @override
  String couldNotOpenTarget(String target) {
    return 'Не удалось открыть $target';
  }

  @override
  String linkTargetNotFound(String targetPath) {
    return 'Цель ссылки не найдена: $targetPath';
  }

  @override
  String get cannotOpenFileTypeInEditor =>
      'Этот тип файла нельзя открыть в редакторе';

  @override
  String anchorNotFound(String anchor) {
    return 'Якорь не найден: $anchor';
  }

  @override
  String get noProblemsFound => 'Проблем не найдено';

  @override
  String get noResults => 'Нет результатов';

  @override
  String searchResultLine(String relativePath, int lineNumber) {
    return '$relativePath — строка $lineNumber';
  }

  @override
  String get untitledResult => 'Результат без названия';

  @override
  String get documentKindMarkdownFile => 'Файл Markdown';

  @override
  String get documentKindWritersideMarkdownTopic => 'Markdown-тема Writerside';

  @override
  String get documentKindWritersideXmlTopic => 'XML-тема Writerside';

  @override
  String get documentKindWritersideTree => 'Дерево Writerside';

  @override
  String get documentKindConfigurationFile => 'Файл конфигурации';

  @override
  String get documentKindVariablesFile => 'Файл переменных';

  @override
  String get documentKindCategoriesFile => 'Файл категорий';

  @override
  String get documentKindResourceFile => 'Файл ресурсов';

  @override
  String workspaceErrorRecentWorkspaceUpdateFailed(String error) {
    return 'Не удалось обновить недавние элементы: $error.';
  }

  @override
  String workspaceErrorOpenFailed(String error) {
    return 'Не удалось открыть: $error';
  }

  @override
  String workspaceErrorCreateWritersideProjectFailed(String error) {
    return 'Не удалось создать проект Writerside: $error';
  }

  @override
  String workspaceErrorCreateWritersideTopicFailed(String error) {
    return 'Не удалось создать тему Writerside: $error';
  }

  @override
  String workspaceErrorCouldNotOpenFile(String error) {
    return 'Не удалось открыть файл: $error';
  }

  @override
  String get workspaceErrorChooseWhereToSaveMarkdown =>
      'Выберите место для сохранения этого файла Markdown.';

  @override
  String get workspaceErrorSaveBlockedFileChangedOnDisk =>
      'Сохранение заблокировано: файл на диске изменён.';

  @override
  String workspaceErrorSaveFailed(String error) {
    return 'Не удалось сохранить: $error';
  }

  @override
  String workspaceErrorFileOperationFailed(String error) {
    return 'Операция с файлом не удалась: $error';
  }

  @override
  String workspaceErrorValidationFailed(String error) {
    return 'Проверка не удалась: $error';
  }

  @override
  String workspaceRecoveryRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Восстановлено $count несохранённого документа. Проверьте каждый документ, прежде чем сохранить или отбросить его.',
      many:
          'Восстановлено $count несохранённых документов. Проверьте каждый документ, прежде чем сохранить или отбросить его.',
      few:
          'Восстановлено $count несохранённых документа. Проверьте каждый документ, прежде чем сохранить или отбросить его.',
      one:
          'Восстановлен $count несохранённый документ. Проверьте каждый документ, прежде чем сохранить или отбросить его.',
    );
    return '$_temp0';
  }

  @override
  String get workspaceRecoveryWriteFailed =>
      'Не удалось сохранить данные для восстановления. При неожиданном завершении работы BusyMark последние изменения могут быть потеряны.';

  @override
  String get workspaceRecoveryRetry => 'Повторить';

  @override
  String workspaceRecoveryDamaged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Не удалось восстановить $count повреждённой записи восстановления. Исходный файл восстановления сохранён для проверки; корректные записи остаются доступны.',
      many:
          'Не удалось восстановить $count повреждённых записей восстановления. Исходный файл восстановления сохранён для проверки; корректные записи остаются доступны.',
      few:
          'Не удалось восстановить $count повреждённые записи восстановления. Исходный файл восстановления сохранён для проверки; корректные записи остаются доступны.',
      one:
          'Не удалось восстановить $count повреждённую запись восстановления. Исходный файл восстановления сохранён для проверки; корректные записи остаются доступны.',
    );
    return '$_temp0';
  }

  @override
  String errorPathDoesNotExist(String path) {
    return 'Путь не существует: $path';
  }

  @override
  String errorTargetDirectoryNotEmpty(String path) {
    return 'Целевой каталог уже существует и не пуст: $path';
  }

  @override
  String errorTargetPathNotDirectory(String path) {
    return 'Целевой путь уже существует и не является каталогом: $path';
  }

  @override
  String errorGeneratedFileAlreadyExists(String path) {
    return 'Сгенерированный файл уже существует: $path';
  }

  @override
  String get errorParentDirectoryRequired => 'Укажите родительский каталог.';

  @override
  String errorParentDirectoryMissing(String path) {
    return 'Родительский каталог не существует: $path';
  }

  @override
  String errorDirectoryMissing(String path) {
    return 'Каталог не существует: $path';
  }

  @override
  String errorPathAlreadyExists(String path) {
    return 'Путь уже существует: $path';
  }

  @override
  String get errorFileNameRequired => 'Требуется имя файла.';

  @override
  String get errorFileNameUnsafe =>
      'Имя файла должно быть одним безопасным сегментом пути.';

  @override
  String get errorFileOperationInvalidTarget =>
      'Нельзя переместить папку внутрь самой себя.';

  @override
  String get errorFileOperationOutsideRoot =>
      'Операция с файлом должна выполняться в пределах рабочей области.';

  @override
  String get errorFileOperationRoot =>
      'Корень рабочей области нельзя изменить через дерево файлов.';

  @override
  String get errorProjectNameRequired => 'Укажите название проекта.';

  @override
  String get errorDirectoryNameRequired => 'Укажите имя каталога.';

  @override
  String get errorDirectoryNameUnsafe =>
      'Имя каталога должно быть одним допустимым сегментом пути.';

  @override
  String get errorInstanceIdInvalid =>
      'ID экземпляра должен начинаться со строчной буквы и содержать только строчные буквы, цифры, подчёркивания и дефисы.';

  @override
  String get errorTopicFileInvalid =>
      'Имя файла темы должно быть именем Markdown-файла без разделителей пути.';

  @override
  String get errorTopicTitleRequired => 'Укажите название темы.';

  @override
  String errorWritersideModuleRootMissing(String path) {
    return 'Корень модуля Writerside не существует: $path';
  }

  @override
  String get errorWritersideModuleNotOpen =>
      'Для создания темы модуль Writerside должен быть открыт.';

  @override
  String get errorWritersideInstanceTreeMissing =>
      'В модуле Writerside отсутствует дерево экземпляра.';

  @override
  String errorWritersideTreeFileMissing(String path) {
    return 'Файл дерева Writerside не существует: $path';
  }

  @override
  String errorTopicIdAlreadyExists(String topicId) {
    return 'ID темы «$topicId» уже существует в этом модуле справки.';
  }

  @override
  String errorTopicFileAlreadyExists(String path) {
    return 'Файл темы уже существует: $path';
  }

  @override
  String errorReferenceTopicMissing(String topic) {
    return 'Опорная тема отсутствует в выбранном дереве: $topic';
  }

  @override
  String get errorWritersideTocNodeMissing =>
      'Выбранной записи оглавления больше не существует.';

  @override
  String get errorWritersideTocInvalidMove =>
      'Запись оглавления нельзя переместить внутрь самой себя или одного из её дочерних элементов.';

  @override
  String errorWritersideStartTopicDelete(String topic) {
    return 'Домашнюю страницу $topic нельзя удалить. Сначала выберите другую домашнюю страницу.';
  }

  @override
  String get errorWritersideSafeDeleteRequired =>
      'Используйте безопасное удаление для файлов тем Writerside.';

  @override
  String get errorWritersideTopicUsageScanFailed =>
      'Не удалось завершить поиск использований темы. Файлы не были изменены.';

  @override
  String get errorWritersideTopicUsagesRemain =>
      'Некоторые использования темы всё ещё требуют внимания. Просмотрите их перед продолжением.';

  @override
  String get errorWritersideRedirectInvalid =>
      'Выбранная цель перенаправления больше недействительна. Выберите её снова.';

  @override
  String errorWritersideRollbackFailed(String paths) {
    return 'Не удалось полностью откатить удаление темы. Перед продолжением проверьте следующие пути: $paths';
  }

  @override
  String errorWritersideTopicRenameIncompleteProjectIndex(
    String module,
    String count,
    String paths,
  ) {
    return 'Переименование не может безопасно обновить все ссылки проекта, поскольку в модуле $module не разобрано файлов тем: $count. Файлы: $paths';
  }

  @override
  String get errorWritersideTopicRenameProjectBuffersDirty =>
      'В файлах проекта Writerside есть несохранённые изменения. Разрешите их и подготовьте новый предварительный просмотр переименования.';

  @override
  String get errorWritersideTopicRenameProjectInventoryChanged =>
      'Набор модулей проекта Writerside изменился. Перед рефакторингом подготовьте новый предварительный просмотр переименования.';

  @override
  String get errorTopicsRootUnsafe =>
      'Корневой каталог тем должен быть допустимым относительным каталогом.';

  @override
  String get errorTopicFileNameUnsafe =>
      'Имя файла темы должно быть одним допустимым сегментом пути.';

  @override
  String errorTopicFileExtensionMismatch(String extension) {
    return 'Расширение файла темы должно соответствовать выбранному формату ($extension).';
  }

  @override
  String get errorTopicFileNameInvalid =>
      'Имя файла темы должно содержать только буквы, цифры, подчёркивания и дефисы.';

  @override
  String errorUnknown(String code) {
    return 'Неизвестная ошибка: $code';
  }

  @override
  String diagnosticWorkspaceFileStatFailed(String error) {
    return 'Не удалось прочитать метаданные файла: $error';
  }

  @override
  String get diagnosticWorkspaceScanSkipped =>
      'Обнаружена большая рабочая область. Некоторые файлы пропущены, чтобы приложение оставалось отзывчивым.';

  @override
  String diagnosticWorkspaceScanInspectFailed(String error) {
    return 'Не удалось проверить элемент рабочей области: $error';
  }

  @override
  String get diagnosticWorkspaceFileTooLarge =>
      'Размер файла превышает предел автоматического анализа в бета-версии.';

  @override
  String diagnosticWorkspaceFileReadFailed(String error) {
    return 'Не удалось прочитать файл Markdown: $error';
  }

  @override
  String get diagnosticMarkdownAttributeMalformed =>
      'Некорректный блок атрибутов заголовка Writerside.';

  @override
  String diagnosticMarkdownHeadingDuplicateId(String id) {
    return 'Повторяющийся ID заголовка «$id».';
  }

  @override
  String get diagnosticWritersideTopicH1ConvertedToChapter =>
      'Дополнительные заголовки H1 верхнего уровня рассматриваются как главы.';

  @override
  String get diagnosticWritersideMarkdownTopicMissingTitle =>
      'В Markdown-теме Writerside нет заголовка H1 или поля title в блоке front matter.';

  @override
  String get diagnosticWritersideXmlTopicMissingTitle =>
      'У XML-темы отсутствует заголовок.';

  @override
  String diagnosticWritersideTopicFileMissingTitle(String fileName) {
    return 'У темы «$fileName» отсутствует заголовок.';
  }

  @override
  String get diagnosticMarkdownFrontMatterMalformed =>
      'Блок front matter не закрыт.';

  @override
  String get diagnosticMarkdownRawHtmlUnsafe => 'Небезопасный HTML-элемент.';

  @override
  String diagnosticMarkdownLinkUnresolvedTarget(String targetPath) {
    return 'Цель ссылки не существует: $targetPath';
  }

  @override
  String diagnosticMarkdownLinkUnresolvedAnchor(String anchor) {
    return 'Якорь «$anchor» не существует.';
  }

  @override
  String diagnosticMarkdownImageMissingAlt(String destination) {
    return 'У изображения «$destination» отсутствует альтернативный текст.';
  }

  @override
  String diagnosticMarkdownImageMissingFile(String destination) {
    return 'Файл изображения не существует: $destination';
  }

  @override
  String diagnosticInvalidXml(String message) {
    return 'Некорректный XML: $message';
  }

  @override
  String get diagnosticWritersideConfigInvalidRoot =>
      'Корневым элементом writerside.cfg должен быть <ihp>.';

  @override
  String get diagnosticWritersideConfigMissingSnippetsSrc =>
      'В объявлении snippets отсутствует атрибут src.';

  @override
  String get diagnosticWritersideConfigMissingInstanceGroupsSrc =>
      'В объявлении instance-groups отсутствует атрибут src.';

  @override
  String diagnosticWritersideConfigInvalidKeymapsMode(String mode) {
    return 'Неподдерживаемый режим keymaps: $mode';
  }

  @override
  String get diagnosticWritersideConfigMissingInstanceSrc =>
      'В объявлении instance отсутствует атрибут src.';

  @override
  String get diagnosticWritersideConfigMissingInstance =>
      'В writerside.cfg не зарегистрирован ни один экземпляр.';

  @override
  String get diagnosticWritersideTreeInvalidRoot =>
      'Корневым элементом файла .tree должен быть <instance-profile>.';

  @override
  String get diagnosticWritersideTreeMissingId =>
      'У профиля экземпляра отсутствует id.';

  @override
  String diagnosticWritersideTreeIdMismatch(String id) {
    return 'Имя файла дерева без расширения не совпадает с id экземпляра «$id».';
  }

  @override
  String get diagnosticWritersideTreeMissingStartPage =>
      'В экземпляре, не являющемся библиотекой, отсутствует start-page.';

  @override
  String diagnosticWritersideStartPageMissing(String startPage) {
    return 'Стартовая страница «$startPage» не существует.';
  }

  @override
  String diagnosticWritersideTreeDuplicateTopic(String topic) {
    return 'Тема «$topic» встречается в оглавлении этого экземпляра несколько раз.';
  }

  @override
  String get diagnosticWritersideVariableMalformedDeclaration =>
      'Объявление переменной должно содержать имя и значение.';

  @override
  String diagnosticWritersideVariableDuplicateName(String name) {
    return 'Переменная «$name» объявлена несколько раз.';
  }

  @override
  String get diagnosticWritersideCategoryMissingId =>
      'У категории отсутствует id.';

  @override
  String diagnosticWritersideCategoryDuplicateId(String id) {
    return 'Категория «$id» объявлена несколько раз.';
  }

  @override
  String diagnosticWritersideCategoryDuplicateOrder(String order) {
    return 'Значение order категории «$order» объявлено несколько раз.';
  }

  @override
  String get diagnosticWritersideTopicInvalidRoot =>
      'Корневым элементом файла .topic должен быть <topic>.';

  @override
  String get diagnosticWritersideTopicMissingRootId =>
      'В XML-теме отсутствует атрибут id корневого элемента.';

  @override
  String diagnosticWritersideTopicRootIdMismatch(String id, String expectedId) {
    return 'Атрибут id корневого элемента XML-темы «$id» должен совпадать с именем файла «$expectedId».';
  }

  @override
  String diagnosticWritersideTopicDuplicateElementId(String elementId) {
    return 'ID элемента «$elementId» встречается несколько раз.';
  }

  @override
  String get diagnosticWritersideTopicAnchorMissingHref =>
      'У элемента <a> отсутствует атрибут href.';

  @override
  String get diagnosticWritersideConfigMissing =>
      'Для режима Writerside требуется файл writerside.cfg.';

  @override
  String diagnosticWritersideConfigMissingBuildConfigDirectory(
    String relativePath,
  ) {
    return 'Отсутствует заданный каталог конфигурации сборки: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingApiSpecificationsDirectory(
    String relativePath,
  ) {
    return 'Отсутствует заданный каталог спецификаций API: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingSnippetsDirectory(
    String relativePath,
  ) {
    return 'Отсутствует заданный каталог фрагментов: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingVarsFile(String relativePath) {
    return 'Отсутствует заданный файл переменных: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingCategoriesFile(String relativePath) {
    return 'Отсутствует заданный файл категорий: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceGroupsFile(
    String relativePath,
  ) {
    return 'Отсутствует заданный файл групп экземпляров: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceTree(String source) {
    return 'Зарегистрированное дерево экземпляра «$source» не существует.';
  }

  @override
  String diagnosticWritersideTopicReadFailed(String error) {
    return 'Не удалось прочитать файл темы: $error';
  }

  @override
  String diagnosticWritersideDefaultTopicsDirectoryMissing(
    String relativePath,
  ) {
    return 'Отсутствует каталог тем по умолчанию: $relativePath';
  }

  @override
  String diagnosticWritersideTopicsDirectoryMissing(String relativePath) {
    return 'Отсутствует заданный каталог тем: $relativePath';
  }

  @override
  String diagnosticWritersideImagesDirectoryMissing(String relativePath) {
    return 'Отсутствует заданный каталог изображений: $relativePath';
  }

  @override
  String diagnosticWritersideTopicDuplicateId(String id) {
    return 'ID элемента «$id» встречается несколько раз.';
  }

  @override
  String diagnosticWritersideWebFileNameInvalid(
    String instanceId,
    String webFileName,
    String topic,
  ) {
    return 'Экземпляр \"$instanceId\" публикует недопустимое имя веб-файла \"$webFileName\" для темы \"$topic\".';
  }

  @override
  String diagnosticWritersideWebFileNameCollision(
    String instanceId,
    String webFileName,
    String firstTopic,
    String secondTopic,
  ) {
    return 'Экземпляр \"$instanceId\" публикует темы \"$firstTopic\" и \"$secondTopic\" под одним именем \"$webFileName\".';
  }

  @override
  String diagnosticWritersideTreeMissingTopic(String topic) {
    return 'Оглавление ссылается на отсутствующую тему «$topic».';
  }

  @override
  String diagnosticWritersideTreeInvalidHref(String href) {
    return 'Внешний href «$href» недопустим.';
  }

  @override
  String diagnosticWritersideVariableUnresolved(String name) {
    return 'Переменная «%$name%» не объявлена.';
  }

  @override
  String diagnosticWritersideTopicLinkUnresolved(String destination) {
    return 'Ссылка на тему «$destination» не указывает на существующую тему.';
  }

  @override
  String diagnosticWritersideAnchorUnresolved(
    String anchor,
    String targetName,
  ) {
    return 'Якорь «$anchor» не существует в «$targetName».';
  }

  @override
  String get diagnosticWritersideIncludeMissingFrom =>
      'У элемента <include> отсутствует атрибут from.';

  @override
  String diagnosticWritersideIncludeSourceMissing(String from) {
    return 'Источник <include> «$from» не существует.';
  }

  @override
  String diagnosticWritersideIncludeElementMissing(
    String elementId,
    String from,
  ) {
    return 'Включаемый элемент «$elementId» не существует в «$from».';
  }

  @override
  String diagnosticWritersideCategoryUnresolved(String ref) {
    return 'Категория seealso «$ref» не объявлена.';
  }

  @override
  String diagnosticWritersideTopicAmbiguousReference(String reference) {
    return 'Ссылка на тему «$reference» неоднозначна.';
  }

  @override
  String diagnosticUnknown(String code) {
    return 'Неизвестное диагностическое сообщение: $code';
  }

  @override
  String get close => 'Закрыть';

  @override
  String get git => 'Git';

  @override
  String get gitDiff => 'Различия Git';

  @override
  String get gitShowDiff => 'Показать различия';

  @override
  String gitDiffHunkRange(String oldRange, String newRange) {
    return 'старый диапазон $oldRange → новый $newRange';
  }

  @override
  String get gitDiffNoLines => 'нет строк';

  @override
  String get gitUnavailableTitle => 'Git недоступен';

  @override
  String gitUnavailableMessage(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'other':
          'Установите Git или настройте BusyMark для использования доступного исполняемого файла Git. $reason',
    });
    return '$_temp0';
  }

  @override
  String get gitOperationsRequireTrust =>
      'Для операций Git необходимо доверять рабочей области.';

  @override
  String get gitManageBranches => 'Управление ветками';

  @override
  String get gitTrustRequiredTitle =>
      'Доверять этой рабочей области при работе с Git?';

  @override
  String get gitTrustRequiredMessage =>
      'BusyMark может проверять ограниченные метаданные репозитория без доверия. Предоставление доверия разрешает операции Git для этого репозитория, которые могут запускать настроенные хуки, фильтры, помощники учётных данных и средства подписи.';

  @override
  String get gitTrustWorkspace => 'Доверять рабочей области';

  @override
  String get gitNotRepositoryTitle => 'Это не репозиторий Git';

  @override
  String get gitNotRepositoryMessage =>
      'Эта рабочая область не находится в репозитории Git.';

  @override
  String get gitInitializeRepository => 'Инициализировать репозиторий';

  @override
  String get gitDetachedHead => 'Отсоединённый HEAD';

  @override
  String gitDetachedHeadAt(String commit) {
    return 'Отсоединённый HEAD: $commit';
  }

  @override
  String get gitNoUpstream => 'Нет upstream-ветки';

  @override
  String gitAheadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count неотправленных коммита',
      many: '$count неотправленных коммитов',
      few: '$count неотправленных коммита',
      one: '$count неотправленный коммит',
    );
    return '$_temp0';
  }

  @override
  String gitBehindCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Нужно получить $count коммита',
      many: 'Нужно получить $count коммитов',
      few: 'Нужно получить $count коммита',
      one: 'Нужно получить $count коммит',
    );
    return '$_temp0';
  }

  @override
  String get gitClean => 'Нет изменений';

  @override
  String get gitConflicts => 'Конфликты';

  @override
  String get gitChanges => 'Изменения';

  @override
  String get gitStaged => 'Индексированные';

  @override
  String get gitUnstaged => 'Неиндексированные';

  @override
  String get gitHistory => 'История';

  @override
  String get gitBranches => 'Ветки';

  @override
  String get gitActions => 'Действия Git';

  @override
  String get gitPull => 'Pull';

  @override
  String get gitFetch => 'Получить';

  @override
  String get gitPush => 'Push';

  @override
  String get gitCommit => 'Зафиксировать';

  @override
  String get gitSelectForCommit => 'Добавить файл в индекс';

  @override
  String get gitRemoveFromCommit => 'Убрать файл из индекса';

  @override
  String get gitDiscard => 'Отменить изменения';

  @override
  String get gitOpenFile => 'Открыть файл';

  @override
  String get gitMarkResolved => 'Отметить как разрешённый';

  @override
  String get gitUntracked => 'Неотслеживаемые файлы';

  @override
  String get gitCommitMessage => 'Сообщение коммита';

  @override
  String get gitCommitSelectedFiles => 'Выбранные файлы';

  @override
  String get gitCommitNoSelectedFiles =>
      'Перед созданием коммита добавьте в индекс хотя бы один файл.';

  @override
  String gitStagedFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файлов в индексе',
      many: '$count файлов в индексе',
      few: '$count файла в индексе',
      one: '$count файл в индексе',
    );
    return '$_temp0';
  }

  @override
  String get gitOutsideWorkspace => 'Вне рабочего пространства';

  @override
  String get gitCommitMessageRequired => 'Введите сообщение коммита.';

  @override
  String get gitCreateBranch => 'Создать ветку';

  @override
  String get gitNewBranch => 'Новая ветка';

  @override
  String get gitBranchName => 'Название ветки';

  @override
  String get gitSwitchBranch => 'Переключиться';

  @override
  String get gitNoChanges => 'Нет изменений';

  @override
  String get gitNoHistory => 'Нет истории';

  @override
  String get gitNoBranches => 'Нет веток';

  @override
  String get gitNoDiff => 'Нет различий для показа';

  @override
  String get gitBinaryFile =>
      'Двоичный файл. BusyMark не отображает двоичные патчи.';

  @override
  String gitBinaryFileInfo(int size) {
    return 'Двоичный файл ($size байт). BusyMark не отображает двоичные патчи.';
  }

  @override
  String get gitUnsavedChangesBanner =>
      'Несохранённые изменения в редакторе не будут включены, пока вы их не сохраните.';

  @override
  String get gitConfirmDiscardTitle => 'Отменить изменения Git?';

  @override
  String gitConfirmDiscardTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Все проиндексированные и непроиндексированные изменения в $count выбранных отслеживаемых файлах будут отменены, а файлы будут восстановлены до состояния HEAD.',
      many:
          'Все проиндексированные и непроиндексированные изменения в $count выбранных отслеживаемых файлах будут отменены, а файлы будут восстановлены до состояния HEAD.',
      few:
          'Все проиндексированные и непроиндексированные изменения в $count выбранных отслеживаемых файлах будут отменены, а файлы будут восстановлены до состояния HEAD.',
      one:
          'Все проиндексированные и непроиндексированные изменения в $count выбранном отслеживаемом файле будут отменены, а содержимое будет восстановлено до состояния HEAD.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardUntracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Будут удалены $count выбранных неотслеживаемых файла.',
      many: 'Будут удалены $count выбранных неотслеживаемых файлов.',
      few: 'Будут удалены $count выбранных неотслеживаемых файла.',
      one: 'Будет удалён $count выбранный неотслеживаемый файл.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardMixed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count выбранного файла будут восстановлены или удалены в зависимости от их статуса Git.',
      many:
          '$count выбранных файлов будут восстановлены или удалены в зависимости от их статуса Git.',
      few:
          '$count выбранных файла будут восстановлены или удалены в зависимости от их статуса Git.',
      one:
          '$count выбранный файл будет восстановлен или удалён в зависимости от статуса Git.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmSwitchBranchTitle(String branch) {
    return 'Переключиться на $branch?';
  }

  @override
  String get gitConfirmSwitchBranchMessage =>
      'BusyMark перезагрузит рабочую область с диска после переключения ветки в Git.';

  @override
  String get gitConfirmPushSetUpstreamTitle => 'Настроить upstream-ветку?';

  @override
  String gitConfirmPushSetUpstreamMessage(String branch) {
    return 'У этой ветки нет upstream-ветки. BusyMark может отправить ветку $branch и назначить её upstream-веткой, если настроен ровно один удалённый репозиторий.';
  }

  @override
  String get gitProjectHistory => 'История проекта';

  @override
  String get gitFileHistory => 'История файла';

  @override
  String get gitFileHistoryRequiresOpenFile =>
      'Для истории файла требуется открытый файл Markdown.';

  @override
  String get gitLoadMore => 'Загрузить ещё';

  @override
  String get gitChangesInCommit => 'Изменения в этом коммите';

  @override
  String get gitCompareWithCurrent => 'Сравнить с текущей версией';

  @override
  String get gitRestoreVersion => 'Восстановить эту версию';

  @override
  String get gitConfirmRestoreTitle => 'Восстановить эту версию файла?';

  @override
  String get gitConfirmRestoreMessage =>
      'BusyMark заменит текущий файл рабочего дерева выбранной версией из коммита. Восстановленный файл останется неиндексированным.';

  @override
  String get gitCommitActions => 'Действия с коммитом';

  @override
  String get gitResetCurrentBranchToHere => 'Сбросить текущую ветку сюда…';

  @override
  String gitResetCurrentBranchTitle(String branch, String commit) {
    return 'Сбросить $branch на $commit?';
  }

  @override
  String gitResetCurrentBranchMessage(String branch, String commit) {
    return 'Ветка $branch будет перемещена на коммит $commit. Выберите, как Git должен обновить индекс и рабочее дерево.';
  }

  @override
  String get gitReset => 'Сбросить';

  @override
  String get gitResetModeSoft => 'Soft';

  @override
  String get gitResetModeSoftDescription =>
      'Переместить только ветку. Оставить индекс и рабочее дерево без изменений; отличия от выбранного коммита останутся индексированными.';

  @override
  String get gitResetModeMixed => 'Mixed';

  @override
  String get gitResetModeMixedDescription =>
      'Переместить ветку и сбросить индекс. Оставить рабочее дерево без изменений, а отличия — неиндексированными.';

  @override
  String get gitResetModeHard => 'Hard';

  @override
  String get gitResetModeHardDescription =>
      'Переместить ветку и сбросить индекс и рабочее дерево. Отслеживаемые изменения будут отброшены; мешающие неотслеживаемые файлы могут быть удалены.';

  @override
  String get gitResetModeKeep => 'Keep';

  @override
  String get gitResetModeKeepDescription =>
      'Переместить ветку и сбросить отслеживаемые файлы, сохранив локальные изменения. Git прервёт операцию, если эти изменения конфликтуют со сбросом.';

  @override
  String gitAdditionsDeletions(int additions, int deletions) {
    return '+$additions -$deletions';
  }

  @override
  String get fileActions => 'Действия с файлом';

  @override
  String get actions => 'Действия';

  @override
  String get gitStatusAdded => 'Добавлен';

  @override
  String get gitStatusDeleted => 'Удалён';

  @override
  String get gitStatusRenamed => 'Переименован';

  @override
  String get gitStatusCopied => 'Скопирован';

  @override
  String get gitStatusUntracked => 'Не отслеживается';

  @override
  String get gitStatusConflicted => 'Конфликт';

  @override
  String get gitStatusIgnored => 'Игнорируется';

  @override
  String get gitStatusTypeChanged => 'Тип изменён';

  @override
  String get gitStatusModified => 'Изменён';

  @override
  String get gitStatusUnknown => 'Неизвестен';

  @override
  String get gitErrorUnavailable => 'Git недоступен.';

  @override
  String get gitErrorNotRepository =>
      'Эта рабочая область не является репозиторием Git.';

  @override
  String get gitErrorUnsafePath =>
      'BusyMark заблокировал небезопасный путь Git.';

  @override
  String get gitErrorInvalidBranchName => 'Введите допустимое название ветки.';

  @override
  String get gitErrorNoRemote => 'Удалённый репозиторий Git не настроен.';

  @override
  String get gitErrorNoUpstream => 'Upstream-ветка не настроена.';

  @override
  String get gitErrorMultipleRemotes =>
      'Настроено несколько удалённых репозиториев. Эта версия BusyMark не позволяет выбрать upstream-ветку; настройте её вне приложения.';

  @override
  String get gitErrorDirtyWorkspace =>
      'Перед переключением ветки сохраните или отмените изменения в редакторе BusyMark.';

  @override
  String get gitErrorResetDirtyWorkspace =>
      'Сохраните или отмените изменения в редакторе BusyMark перед сбросом текущей ветки.';

  @override
  String get gitErrorRestoreStagedFile =>
      'Уберите файл из индекса перед восстановлением предыдущей версии.';

  @override
  String get gitErrorResetDetachedHead =>
      'Переключитесь на ветку перед её сбросом.';

  @override
  String get gitErrorDiverged =>
      'Ветка разошлась с upstream-веткой. Выполните слияние или rebase вне этой версии BusyMark.';

  @override
  String get gitErrorAuthorIdentity =>
      'Перед созданием коммита Git требуется имя и адрес электронной почты автора.';

  @override
  String get gitAuthorIdentityTitle => 'Данные автора Git';

  @override
  String get gitAuthorIdentityMessage =>
      'Введите данные, которые Git должен записывать в коммитах. BusyMark сохранит их и повторит этот коммит.';

  @override
  String get gitAuthorName => 'Имя';

  @override
  String get gitAuthorEmail => 'Электронная почта';

  @override
  String get gitAuthorIdentityGlobal => 'Использовать для всех репозиториев';

  @override
  String get gitAuthorIdentityGlobalDescription =>
      'При установке через Snap это относится к репозиториям, открытым в BusyMark.';

  @override
  String get gitSaveIdentityAndCommit => 'Сохранить и создать коммит';

  @override
  String get gitErrorAuthentication => 'Не удалось пройти аутентификацию Git.';

  @override
  String get gitErrorNetwork => 'Сетевая операция Git не удалась.';

  @override
  String get gitErrorConflict => 'Git сообщил о неразрешённых конфликтах.';

  @override
  String get gitErrorCommandFailed => 'Не удалось выполнить команду Git.';

  @override
  String get syntaxReference => 'Справочник по синтаксису';

  @override
  String get syntaxReferenceMarkdownBlocks => 'Блоки Markdown';

  @override
  String get syntaxReferenceMarkdownBlocksDescription =>
      'Блочные структуры, поддерживаемые в исходном Markdown и предварительном просмотре.';

  @override
  String get syntaxReferenceInlineFormatting => 'Встроенный Markdown';

  @override
  String get syntaxReferenceInlineFormattingDescription =>
      'Форматирование внутри абзацев, элементов списков и ячеек таблиц.';

  @override
  String get syntaxReferenceRawHtmlBlocks => 'Блоки исходного HTML';

  @override
  String get syntaxReferenceRawHtmlBlocksDescription =>
      'Безопасные блочные HTML-теги, отображаемые через виджеты предварительного просмотра BusyMark.';

  @override
  String get syntaxReferenceRawHtmlInline => 'Встроенные HTML-теги';

  @override
  String get syntaxReferenceRawHtmlInlineDescription =>
      'Безопасные встроенные HTML-теги отображаются без показа самих тегов.';

  @override
  String get syntaxReferenceHeadings => 'Заголовки';

  @override
  String get syntaxReferenceParagraphs => 'Абзацы';

  @override
  String get syntaxReferenceLists => 'Списки';

  @override
  String get syntaxReferenceHtmlContainers => 'Контейнеры';

  @override
  String get syntaxReferenceHtmlTextBlocks => 'Текстовые блоки';

  @override
  String get syntaxReferenceHtmlFigures => 'Фигуры и изображения';

  @override
  String get syntaxReferenceHtmlPreformatted => 'Предформатированный код';

  @override
  String get syntaxReferenceHtmlDisclosure => 'Раскрывающиеся блоки';

  @override
  String get syntaxReferenceHtmlDescriptionLists => 'Списки описаний';

  @override
  String get syntaxReferenceHtmlFormattingTags => 'Теги форматирования';

  @override
  String get syntaxReferenceHtmlInlineCodeTags => 'Встроенные теги кода';

  @override
  String get syntaxReferenceHtmlNeutralInlineTags =>
      'Семантические текстовые теги';

  @override
  String get syntaxReferenceSanitizedPreviewDescription =>
      'Разрешённый HTML преобразуется в блоки предварительного просмотра BusyMark, а не отображается в браузере.';

  @override
  String get syntaxReferenceSourcePreservedDescription =>
      'Неизменённый исходный HTML сохраняется в точности как исходный текст.';

  @override
  String get syntaxReferenceMarkdownInsideHtmlDescription =>
      'Markdown-разметка внутри исходного HTML отображается как обычный текст.';

  @override
  String get syntaxReferenceBlockedContentDescription =>
      'Скрипты, стили, фреймы, формы, SVG, MathML, события и небезопасные атрибуты блокируются.';

  @override
  String get syntaxReferenceSafeUrlsDescription =>
      'Ссылки допускают http, https, mailto, tel, относительные URL и фрагменты; небезопасные схемы блокируются.';

  @override
  String get syntaxReferenceCategory => 'Категория';

  @override
  String get syntaxReferenceCategoryHtml => 'HTML';

  @override
  String get syntaxReferenceCategoryDiagramsAndApi => 'Диаграммы и API';

  @override
  String get syntaxReferenceCategoryMathematics => 'Математика';

  @override
  String get syntaxReferenceExample => 'Пример';

  @override
  String get syntaxReferenceIdentifiers => 'Идентификаторы и псевдонимы';

  @override
  String get syntaxReferenceScope => 'Область применения';

  @override
  String get syntaxReferenceLimitation => 'Ограничение BusyMark';

  @override
  String get syntaxReferenceOfficialDocumentation => 'Официальная документация';

  @override
  String get syntaxReferenceScopeWritersideMarkdown =>
      'Только Markdown Writerside';

  @override
  String get syntaxReferenceScopeWritersideMarkdownAndXml =>
      'Только Markdown Writerside и XML Writerside';

  @override
  String get syntaxReferenceMarkdownDescription =>
      'Основные формы Markdown, которые BusyMark позволяет создавать и просматривать.';

  @override
  String get syntaxReferenceParagraphExample => 'Абзац текста.';

  @override
  String get syntaxReferenceTableLimitation =>
      'Таблицы используют синтаксис с вертикальными чертами GitHub Flavored Markdown.';

  @override
  String get syntaxReferenceHardBreakIdentifiers =>
      'два пробела в конце строки, \\, <br>';

  @override
  String get syntaxReferenceHtmlDescription =>
      'BusyMark принимает ограниченное безопасное подмножество необработанного HTML в исходном тексте Markdown.';

  @override
  String get syntaxReferenceDiagramsDescription =>
      'Ограждённые блоки Mermaid, PlantUML, D2 и OpenAPI работают в исходном тексте Markdown. Регистр идентификаторов не учитывается, а BusyMark сохраняет исходное написание.';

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
      'Используйте ограждённое содержимое YAML или JSON. BusyMark не считает произвольный целый документ YAML или JSON справочником OpenAPI.';

  @override
  String get syntaxReferenceSemanticDiagramBlocks =>
      'Семантические блоки кода диаграмм';

  @override
  String get syntaxReferenceSemanticDiagramLimitation =>
      'Семантические формы code-block и src поддерживают Mermaid, PlantUML и D2, но не OpenAPI, и только в проектах Writerside.';

  @override
  String get syntaxReferenceReferencedDiagramSource =>
      'Ссылка на исходник диаграммы';

  @override
  String get syntaxReferenceReferencedDiagramLimitation =>
      'Пути должны быть относительными и оставаться в открытом проекте Writerside; ограждённая форма с src работает только в Markdown Writerside.';

  @override
  String get syntaxReferenceMathematicsDescription =>
      'BusyMark поддерживает выражения TeX, но не полные документы TeX или LaTeX.';

  @override
  String get syntaxReferenceInlineMath => 'Встроенная формула';

  @override
  String get syntaxReferenceGithubMath =>
      'Формула GitHub с долларом и обратной кавычкой';

  @override
  String get syntaxReferenceDisplayMath => 'Выкладная формула';

  @override
  String get syntaxReferenceMathFence => 'Ограждённый блок math';

  @override
  String get syntaxReferenceTexFence => 'Ограждённый блок tex';

  @override
  String get syntaxReferenceMathDelimitersLimitation =>
      'BusyMark не распознаёт \\(...\\) и \\[...\\] как математические разделители Markdown.';

  @override
  String get syntaxReferenceTexFenceLimitation =>
      'Вне режима Writerside блок tex остаётся обычным блоком кода.';

  @override
  String get syntaxReferenceWritersideMathElement => 'Элемент math Writerside';

  @override
  String get syntaxReferenceWritersideMathElementLimitation =>
      'Элемент math — семантический синтаксис Writerside, а не разрешённый необработанный HTML MathML.';

  @override
  String get syntaxReferenceSemanticTexBlock => 'Семантический блок кода TeX';

  @override
  String get syntaxReferenceWritersideDescription =>
      'Эти отдельные расширения интерпретируются только в открытых проектах Writerside.';

  @override
  String get syntaxReferenceAdmonitionBlockquote => 'Цитата-примечание';

  @override
  String get syntaxReferenceAdmonitionLimitation =>
      'Обычная блочная цитата становится советом в Markdown Writerside, а в обычном Markdown остаётся цитатой.';

  @override
  String get syntaxReferenceSemanticAdmonitions => 'Семантические примечания';

  @override
  String get syntaxReferenceSemanticMarkupLimitation =>
      'Обычный Markdown не интерпретирует эти семантические элементы Writerside.';

  @override
  String get syntaxReferenceCollapsibleHeading => 'Сворачиваемый заголовок';

  @override
  String get syntaxReferenceCollapsibleCode => 'Сворачиваемый блок кода';

  @override
  String get syntaxReferenceSemanticCollapsibles =>
      'Семантическое сворачиваемое содержимое';

  @override
  String get syntaxReferenceSemanticCollapsiblesLimitation =>
      'BusyMark поддерживает сворачиваемые формы chapter, procedure, code-block и списка определений, но не весь каталог Writerside.';

  @override
  String get syntaxReferenceSemanticCodeBlocks =>
      'Семантические блоки кода для формул и диаграмм';

  @override
  String get syntaxReferenceVideo => 'Видео Writerside';

  @override
  String get syntaxReferenceVideoLimitation =>
      'Локальное видео использует локальное изображение preview-src; размещённые видео должны иметь поддерживаемые HTTPS-адреса YouTube или Vimeo.';

  @override
  String get exportAsPdf => 'Экспортировать в PDF';

  @override
  String get pdfExportDescription =>
      'Выберите макет страницы для аккуратного автономного PDF-файла.';

  @override
  String get pdfRemoteImagesNote =>
      'Удалённые изображения при экспорте не загружаются. Доступные локальные изображения будут добавлены.';

  @override
  String get pdfPageSize => 'Размер страницы';

  @override
  String get pdfPageSizeA4 => 'A4';

  @override
  String get pdfPageSizeLetter => 'US Letter';

  @override
  String get pdfOrientation => 'Ориентация';

  @override
  String get pdfPortrait => 'Книжная';

  @override
  String get pdfLandscape => 'Альбомная';

  @override
  String get pdfMargins => 'Поля';

  @override
  String get pdfMarginNarrow => 'Узкие';

  @override
  String get pdfMarginNormal => 'Обычные';

  @override
  String get pdfMarginWide => 'Широкие';

  @override
  String get pdfIncludePageNumbers => 'Добавить номера страниц';

  @override
  String get export => 'Экспортировать';

  @override
  String get exportFormat => 'Формат вывода';

  @override
  String get exportingPdf => 'Экспорт PDF…';

  @override
  String get fileTypePdf => 'Документ PDF';

  @override
  String pdfExported(String fileName) {
    return 'Файл $fileName экспортирован.';
  }

  @override
  String pdfExportedWithWarnings(String fileName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count предупреждениями',
      many: '$count предупреждениями',
      few: '$count предупреждениями',
      one: '$count предупреждением',
    );
    return '$fileName экспортирован с $_temp0.';
  }

  @override
  String get pdfExportUnavailable =>
      'Компонент экспорта PDF отсутствует. Переустановите BusyMark и повторите попытку.';

  @override
  String get pdfExportTimedOut =>
      'Экспорт PDF занял слишком много времени и был остановлен.';

  @override
  String get pdfExportFailed =>
      'BusyMark не удалось экспортировать этот документ в PDF.';

  @override
  String get visualizationRendering => 'Отрисовка…';

  @override
  String get visualizationStale => 'Показан последний корректный результат';

  @override
  String get visualizationShowSource => 'Показать исходный код';

  @override
  String get visualizationShowRender => 'Показать результат';

  @override
  String get visualizationFitWidth => 'Подогнать по ширине';

  @override
  String get visualizationSaveImage => 'Сохранить изображение';

  @override
  String get visualizationCopyImage => 'Копировать изображение';

  @override
  String get visualizationImageCopied => 'Изображение скопировано';

  @override
  String get visualizationOpenApiReference => 'Открыть справочник API';

  @override
  String get visualizationValid => 'Корректно';

  @override
  String get visualizationInvalid => 'Некорректно';

  @override
  String get visualizationServers => 'Серверы';

  @override
  String get visualizationPaths => 'Пути';

  @override
  String get visualizationOperations => 'Операции';

  @override
  String get visualizationTags => 'Теги';

  @override
  String get visualizationNoOperations => 'Подходящие операции не найдены';

  @override
  String get visualizationSearchOperations => 'Поиск операций';

  @override
  String get visualizationRenderFailed =>
      'Не удалось отобразить эту визуализацию.';

  @override
  String get visualizationRetry => 'Повторить';

  @override
  String visualizationSaved(String fileName) {
    return 'Файл $fileName сохранён';
  }

  @override
  String get shortcutExportPdfDescription =>
      'Экспортировать активный документ или модуль Writerside в PDF.';

  @override
  String get instances => 'Экземпляры';

  @override
  String get newInstance => 'Новый экземпляр';

  @override
  String get newTocLibrary => 'Новая библиотека оглавления';

  @override
  String get editInstance => 'Изменить экземпляр';

  @override
  String get openTocFile => 'Открыть файл оглавления';

  @override
  String get createInstance => 'Создать экземпляр';

  @override
  String get createTocLibrary => 'Создать библиотеку оглавления';

  @override
  String get instanceContent => 'Содержимое';

  @override
  String get instanceContentSource => 'Создать из';

  @override
  String get emptyInstance => 'Пустой экземпляр';

  @override
  String get markdownFiles => 'Локальные файлы Markdown';

  @override
  String get chooseMarkdownFolder => 'Выбрать папку Markdown';

  @override
  String get errorWritersideInstanceImportSourceRequired =>
      'Выберите папку с файлами Markdown.';

  @override
  String get instanceAppearance => 'Внешний вид';

  @override
  String get instanceColor => 'Цвет значка';

  @override
  String get instanceVersion => 'Версия';

  @override
  String instanceVersionInherited(String version) {
    return 'Если это поле пусто, используется версия проекта $version.';
  }

  @override
  String get instanceWebPath => 'Веб-путь';

  @override
  String get instanceStatus => 'Статус';

  @override
  String get instanceStatusRelease => 'Выпуск';

  @override
  String get instanceStatusEap => 'Ранний доступ';

  @override
  String get instanceStatusDeprecated => 'Устаревший';

  @override
  String get allowSearchEngineIndexing =>
      'Разрешить индексацию поисковыми системами';

  @override
  String get allowSearchEngineIndexingDescription =>
      'Разрешить внешним поисковым системам индексировать этот результат.';

  @override
  String get offlineArtifact => 'Пакет для автономной работы';

  @override
  String get offlineArtifactDescription =>
      'Включить ресурсы, чтобы собранная документация была самодостаточной.';

  @override
  String get instanceOutputSettings => 'Параметры результата';

  @override
  String get markdownImportSource => 'Источник Markdown';

  @override
  String get markdownImportFiles => 'Файлы Markdown';

  @override
  String get selectNone => 'Снять выделение';

  @override
  String markdownFilesFound(int count) {
    return 'Найдено файлов Markdown: $count';
  }

  @override
  String get noMarkdownFilesFound =>
      'В этом каталоге файлы Markdown не найдены.';

  @override
  String get copyReferencedMedia => 'Копировать используемые медиафайлы';

  @override
  String get copyReferencedMediaDescription =>
      'Копировать локальные изображения и видео, на которые ссылаются выбранные файлы, сохраняя относительные пути.';

  @override
  String get instanceIdRenameWarningTitle => 'Переименовать ID экземпляра?';

  @override
  String instanceIdRenameWarning(String oldId, String newId) {
    return 'BusyMark переименует файл .tree и обновит ссылки проекта Writerside с «$oldId» на «$newId». Скрипты публикации не изменяются, их необходимо обновить отдельно.';
  }

  @override
  String get renameAndUpdateReferences => 'Переименовать и обновить ссылки';

  @override
  String get tocLibraryDescription =>
      'Библиотека оглавления хранит повторно используемые разделы и не создаёт собственный результат.';

  @override
  String get defaultTocLibraryName => 'Общее оглавление';

  @override
  String get instanceColorAutomatic => 'Автоматически';

  @override
  String get instanceColorBlue => 'Синий';

  @override
  String get instanceColorGreen => 'Зелёный';

  @override
  String get instanceColorOrange => 'Оранжевый';

  @override
  String get instanceColorPurple => 'Фиолетовый';

  @override
  String get instanceColorRed => 'Красный';

  @override
  String get instanceColorTeal => 'Бирюзовый';

  @override
  String get instanceColorYellow => 'Жёлтый';

  @override
  String get errorWritersideInstanceNameRequired => 'Введите имя экземпляра.';

  @override
  String errorWritersideInstanceIdExists(String id) {
    return 'Экземпляр с ID «$id» уже существует.';
  }

  @override
  String errorWritersideInstanceTreeExists(String path) {
    return 'Дерево экземпляра уже существует: $path';
  }

  @override
  String errorWritersideInstanceImportSourceMissing(String path) {
    return 'Каталог источника Markdown не существует: $path';
  }

  @override
  String get errorWritersideInstanceImportSelectionRequired =>
      'Выберите хотя бы один файл Markdown для импорта.';

  @override
  String errorWritersideInstanceImportFileInvalid(String path) {
    return 'Это не читаемый файл Markdown внутри выбранного источника: $path';
  }

  @override
  String errorWritersideInstanceImportTargetExists(String path) {
    return 'Импорт перезапишет существующий файл проекта: $path';
  }

  @override
  String get errorWritersideInstanceFilesChanged =>
      'Файлы экземпляра изменились на диске. Проверьте их и повторите попытку.';

  @override
  String errorWritersideInstanceRollbackFailed(String paths) {
    return 'BusyMark не удалось полностью откатить изменение экземпляра. Проверьте эти файлы перед продолжением: $paths';
  }

  @override
  String get errorWritersideInstanceLibraryImport =>
      'Библиотека оглавления не может импортировать темы Markdown.';

  @override
  String get errorWritersideInstanceWebPathInvalid =>
      'Веб-путь должен состоять из одной строки.';

  @override
  String get errorWritersideInstanceConfigurationInvalid =>
      'Конфигурация экземпляра Writerside некорректна. Исправьте диагностические сообщения и повторите попытку.';

  @override
  String get errorWritersideInstanceTemporaryFile =>
      'BusyMark не удалось безопасно подготовить изменения экземпляра.';

  @override
  String diagnosticWritersideTreeInvalidStatus(String status) {
    return 'Неизвестный статус экземпляра «$status». Используйте release, eap или deprecated.';
  }

  @override
  String diagnosticWritersideDuplicateInstanceId(String id) {
    return 'ID экземпляра «$id» используется более чем в одном файле дерева.';
  }

  @override
  String get diagnosticWritersideBuildProfilesInvalidRoot =>
      'Корневым элементом buildprofiles.xml должен быть <buildprofiles>.';

  @override
  String diagnosticWritersideBuildProfilesInvalidBoolean(
    String name,
    String value,
  ) {
    return 'Значение $name «$value» должно быть true или false.';
  }

  @override
  String get diagnosticWritersideBuildProfileMissingInstance =>
      'Элемент <build-profile> должен указывать ID экземпляра.';

  @override
  String get diagnosticWritersideTreeInvalidInclude =>
      'Элемент дерева <include> должен указывать и from, и element-id.';

  @override
  String get diagnosticWritersideTreeMissingSnippetId =>
      'Элемент дерева <snippet> должен указывать id.';

  @override
  String get diagnosticWritersideTreeInvalidCrossInstanceReference =>
      'Межэкземплярная ссылка оглавления должна указывать и ref, и in.';

  @override
  String get diagnosticWritersideTreeConflictingTargets =>
      'Элемент оглавления не может одновременно ссылаться на несколько тем, ссылок, адресов или перенаправлений.';

  @override
  String diagnosticWritersideTreeDuplicateElementId(String id) {
    return 'ID элемента дерева «$id» объявлен более одного раза.';
  }

  @override
  String get diagnosticWritersideInstanceGroupsInvalidRoot =>
      'Корневым элементом файла групп экземпляров должен быть <instance-groups>.';

  @override
  String get diagnosticWritersideInstanceGroupInvalid =>
      'Группа экземпляров должна указывать непустой ID и список экземпляров.';

  @override
  String diagnosticWritersideInstanceGroupDuplicateId(String id) {
    return 'ID группы экземпляров «$id» объявлен более одного раза.';
  }

  @override
  String diagnosticWritersideExternalTreeInclude(
    String source,
    String id,
    String origin,
  ) {
    return 'Включение оглавления «$source#$id» относится к внешнему модулю «$origin» и не может быть раскрыто в этой рабочей области.';
  }

  @override
  String diagnosticWritersideTreeIncludeElementMissing(
    String source,
    String id,
  ) {
    return 'Элемент дерева «$id» отсутствует в зарегистрированном дереве «$source».';
  }

  @override
  String diagnosticWritersideTreeCircularInclude(String source, String id) {
    return 'Включение дерева «$source#$id» создаёт цикл.';
  }

  @override
  String diagnosticWritersideUnknownInstanceGroup(String group) {
    return 'Условие экземпляра ссылается на неизвестную группу «@$group».';
  }

  @override
  String diagnosticWritersideReferenceInstanceMissing(String instance) {
    return 'Межэкземплярная ссылка указывает неизвестный экземпляр «$instance».';
  }

  @override
  String diagnosticWritersideReferenceTopicMissing(
    String topic,
    String instance,
  ) {
    return 'Тема «$topic» отсутствует в указанном экземпляре «$instance».';
  }

  @override
  String get download => 'Скачать';

  @override
  String get exportWritersideAsPdf => 'Экспорт Writerside в PDF';

  @override
  String get writersidePdfContent => 'Содержимое экспорта';

  @override
  String get writersidePdfPage => 'Страница';

  @override
  String get exportingWritersidePdf => 'Экспорт PDF Writerside…';

  @override
  String get ai => 'ИИ';

  @override
  String get aiLocalOllama => 'Локальный Ollama';

  @override
  String get aiDisabled => 'Отключено';

  @override
  String get aiExplicitEditingDescription =>
      'Редактирование с помощью ИИ запускается только явно. BusyMark отправляет выбранному поставщику только показанный контекст и никогда не применяет предложение без проверки.';

  @override
  String get aiProvider => 'Поставщик ИИ';

  @override
  String get aiDefaultProvider => 'Поставщик по умолчанию';

  @override
  String get aiConfigureProvider => 'Настроить поставщика';

  @override
  String get aiChooseProvider => 'Выберите поставщика ИИ';

  @override
  String get aiOllamaEndpoint => 'Конечная точка Ollama';

  @override
  String get aiOllamaModel => 'Модель Ollama';

  @override
  String get aiTestConnection => 'Проверить подключение';

  @override
  String get aiTestingConnection => 'Проверка…';

  @override
  String aiConnectionReady(int count) {
    return 'Подключено. Найдено установленных моделей: $count.';
  }

  @override
  String get aiNoModels => 'Модель не выбрана.';

  @override
  String get aiConnectionFailed =>
      'BusyMark не удалось проверить генерацию текста с помощью ИИ.';

  @override
  String get aiConfigureFirst =>
      'Включите поставщика ИИ и проверьте модель в разделе «Настройки → ИИ».';

  @override
  String get aiEditWithAi => 'Редактировать с помощью ИИ';

  @override
  String get aiRefineWithAi => 'Улучшить с помощью ИИ';

  @override
  String get aiInstruction => 'Инструкция';

  @override
  String get aiChangeTarget => 'Содержимое для изменения';

  @override
  String get aiSharedContext => 'Передаваемый контекст';

  @override
  String get aiTargetSelection => 'Выбранное содержимое';

  @override
  String get aiTargetInsertAfterBlock => 'Вставить после текущего блока';

  @override
  String get aiTargetCurrentBlock => 'Текущий блок';

  @override
  String get aiTargetCurrentSection => 'Текущий раздел';

  @override
  String get aiTargetCompleteDocument => 'Весь документ';

  @override
  String get aiContextNone => 'Без контекста документа';

  @override
  String get aiContextSelection => 'Выбранное содержимое';

  @override
  String get aiContextCurrentBlock => 'Текущий блок';

  @override
  String get aiContextCurrentSection => 'Текущий раздел';

  @override
  String get aiContextCompleteDocument => 'Весь документ';

  @override
  String get aiGenerating => 'Создание предложения…';

  @override
  String get aiProposal => 'Предложение ИИ';

  @override
  String get aiGenerateProposal => 'Создать предложение';

  @override
  String aiContextDisclosure(int count) {
    return 'Выбранный поставщик получит $count символов из показанного контекста.';
  }

  @override
  String get aiOriginal => 'Исходный текст';

  @override
  String get aiSuggested => 'Предложение';

  @override
  String get aiApplyProposal => 'Применить предложение';

  @override
  String aiTokenUsage(int input, int output) {
    return 'Входные токены: $input · выходные токены: $output';
  }

  @override
  String get aiStaleProposal =>
      'Документ изменился во время создания этого предложения. Запустите действие ещё раз.';

  @override
  String get gitAiStagedChangesChanged =>
      'Индексированные изменения изменились во время создания этого сообщения коммита. Запустите действие ещё раз.';

  @override
  String get aiViewContext => 'Показать отправленный контекст';

  @override
  String get aiReviewExactContent => 'Просмотреть точное содержимое';

  @override
  String get aiContentToChange => 'Содержимое для изменения';

  @override
  String get aiContentSentToAi => 'Содержимое, отправляемое ИИ';

  @override
  String get aiApiKey => 'Ключ API';

  @override
  String get aiApiKeyEnterHint => 'Введите ключ API поставщика';

  @override
  String get aiReplaceApiKey => 'Заменить ключ API';

  @override
  String get aiSaveApiKey => 'Добавить ключ API';

  @override
  String get aiRemoveApiKey => 'Удалить ключ API';

  @override
  String get aiCredentialSaved =>
      'Ключ API сохранён в системном хранилище учётных данных.';

  @override
  String get aiCredentialRemoved => 'Сохранённый ключ API удалён.';

  @override
  String get aiModelRouting => 'Выбор модели';

  @override
  String get aiAutomaticRouting => 'Автоматически по задаче';

  @override
  String get aiFixedModelRouting => 'Использовать выбранную модель';

  @override
  String get aiPreferredModel => 'Предпочитаемая модель';

  @override
  String get aiModel => 'Модель';

  @override
  String aiUsageThisMonth(int requests, int input, int output) {
    return '$requests запросов · $input входных токенов · $output выходных токенов';
  }

  @override
  String aiCloudConsentTitle(String provider) {
    return 'Отправить содержимое поставщику $provider?';
  }

  @override
  String aiCloudConsentEnable(String provider) {
    return 'Включить $provider';
  }

  @override
  String get aiCloudConsentMessage =>
      'Отправляется только содержимое, показанное в каждом диалоге проверки ИИ. Запросы не сохраняют состояние, предложения требуют проверки, а ключ API хранится в системном хранилище учётных данных Linux.';

  @override
  String aiCloudConsentRequired(String provider) {
    return 'Сначала подтвердите передачу данных поставщику $provider в разделе «Настройки → ИИ».';
  }

  @override
  String aiGenerationVerified(String model, int count) {
    return 'Генерация с помощью $model проверена. Доступно совместимых моделей: $count.';
  }

  @override
  String get aiColdStartObserved =>
      'Обнаружен холодный запуск локальной модели.';

  @override
  String get aiNoCompatibleModels =>
      'Нет доступной совместимой модели генерации текста.';

  @override
  String get aiEnableProvider => 'Сначала включите поставщика ИИ.';

  @override
  String get aiDraftCommitMessage => 'Создать черновик сообщения коммита';

  @override
  String get aiDrafting => 'Создание черновика…';

  @override
  String get aiDraftWithAi => 'Создать черновик с ИИ';

  @override
  String diagnosticMarkdownHeadingSkippedLevel(int level, int previousLevel) {
    return 'За заголовком уровня $previousLevel следует уровень $level; проверьте вложенность разделов.';
  }

  @override
  String get diagnosticMarkdownLinkEmptyText =>
      'Текст ссылки пуст; укажите доступное имя, описывающее её назначение.';

  @override
  String diagnosticMarkdownLinkReviewText(String text) {
    return 'Проверьте, описывает ли текст ссылки «$text» её назначение в контексте.';
  }

  @override
  String get diagnosticMarkdownTableEmptyHeader =>
      'Заголовки таблицы должны обозначать столбцы; заполните каждый пустой заголовок.';

  @override
  String get mathRenderFailed =>
      'Не удалось отобразить математическое выражение.';

  @override
  String get inlineMath => 'Формула в строке';

  @override
  String get displayMath => 'Формула отдельным блоком';

  @override
  String get goToDeclaration => 'Перейти к объявлению';

  @override
  String get findUsages => 'Найти использования';

  @override
  String get cannotRenameSymbol =>
      'Невозможно безопасно переименовать символ. Проверьте имя и обновите ссылку перед повторной попыткой.';

  @override
  String get renameTopicFileInstead =>
      'ID тем определяются именами их файлов. Используйте «Переименовать файл темы» в оглавлении или на боковой панели «Файлы».';

  @override
  String get keyboardLayout => 'Раскладка клавиатуры';

  @override
  String get diagnosticWritersideUnsupported =>
      'Неподдерживаемое или некорректное содержимое показано как исходный код.';

  @override
  String diagnosticWritersideSource(String reference, String reason) {
    return 'Не удалось разрешить источник «$reference»: $reason';
  }

  @override
  String diagnosticWritersideLink(String destination) {
    return 'Цель ссылки недоступна в этом экземпляре: $destination';
  }

  @override
  String diagnosticWritersideSchema(
    String element,
    String attribute,
    String reason,
  ) {
    return 'Некорректная разметка Writerside: $element, $attribute. $reason';
  }

  @override
  String get diagnosticWritersideLlmsTxt =>
      'Используйте <llms-txt>true</llms-txt> или <llms-txt>false</llms-txt>; single-file больше не поддерживается.';

  @override
  String diagnosticWritersideReference(String kind, String reference) {
    return 'Не удалось разрешить $kind: $reference';
  }

  @override
  String get exportAsHtml => 'Экспортировать в HTML…';

  @override
  String get fileTypeHtml => 'Документ HTML';

  @override
  String get exportingHtml => 'Экспорт HTML…';

  @override
  String get htmlExported => 'Экспорт HTML завершён';

  @override
  String get htmlExportFailed => 'Не удалось экспортировать HTML';

  @override
  String get htmlKeepAssetsTogether =>
      'При копировании сохраняйте файл HTML вместе с папкой его ресурсов.';

  @override
  String get htmlInstanceDescription =>
      'Экспортируйте один экземпляр как связанные автономные страницы. Выберите имя отдельной папки вывода.';

  @override
  String get htmlInstance => 'Экземпляр';

  @override
  String get htmlOwnedDirectoryOnly =>
      'Можно заменить только папку, созданную экспортом HTML BusyMark. Изменённые и посторонние файлы будут сохранены.';

  @override
  String get showInFolder => 'Показать в папке';

  @override
  String sortTableColumn(String column) {
    return 'Сортировать $column';
  }

  @override
  String get exportReset => 'Восстановить значения по умолчанию';

  @override
  String get exportToc => 'Добавить оглавление';

  @override
  String get exportTocDepth => 'Глубина оглавления';

  @override
  String get exportNumberHeadings => 'Нумеровать заголовки';

  @override
  String get exportLegal => 'US Legal';

  @override
  String get exportCustom => 'Другой';

  @override
  String get exportPageWidth => 'Ширина страницы (мм)';

  @override
  String get exportPageHeight => 'Высота страницы (мм)';

  @override
  String get exportMarginTop => 'Верхнее поле (мм)';

  @override
  String get exportMarginRight => 'Правое поле (мм)';

  @override
  String get exportMarginBottom => 'Нижнее поле (мм)';

  @override
  String get exportMarginLeft => 'Левое поле (мм)';

  @override
  String get exportTypography => 'Типографика';

  @override
  String get exportSans => 'Без засечек';

  @override
  String get exportSerif => 'С засечками';

  @override
  String get exportBodySize => 'Размер основного шрифта';

  @override
  String get exportCodeSize => 'Размер шрифта кода';

  @override
  String get exportRunningText => 'Колонтитулы';

  @override
  String get exportHeader => 'Верхний колонтитул';

  @override
  String get exportFooter => 'Нижний колонтитул';

  @override
  String get exportNone => 'Нет';

  @override
  String get exportDocumentTitle => 'Название документа';

  @override
  String get exportBottomLeft => 'Снизу слева';

  @override
  String get exportBottomCenter => 'Снизу по центру';

  @override
  String get exportBottomRight => 'Снизу справа';

  @override
  String get exportFirstPage => 'Показывать колонтитулы на первой странице';

  @override
  String get exportAccent => 'Цвет акцента / ссылок';

  @override
  String get exportTheme => 'Тема';

  @override
  String get exportAutomatic => 'Автоматически';

  @override
  String get exportLayout => 'Макет';

  @override
  String get exportContentWidth => 'Максимальная ширина содержимого';

  @override
  String get exportOutput => 'Вывод';

  @override
  String get exportPackaging => 'Упаковка';

  @override
  String get exportSingleFile => 'Один файл HTML';

  @override
  String get exportAssetsDirectory => 'HTML + папка ресурсов';

  @override
  String get exportRemoteAudioPlayback =>
      'Разрешить воспроизведение внешнего аудио по HTTPS';

  @override
  String get exportRemoteAudioPlaybackNote =>
      'Для внешнего аудио нужно подключение к сети. При автономном экспорте сохраняются ссылки на эти записи.';

  @override
  String get exportCustomCss => 'Свой файл стилей…';

  @override
  String get exportRemoveCss => 'Удалить свой файл стилей';

  @override
  String get exportCssNote =>
      'Выберите необязательный файл CSS в UTF-8 (до 256 КиБ). Импорты, URL ресурсов, исполняемый CSS и escape-последовательности запрещены. Стили применяются после стилей BusyMark. Удалённые ресурсы не загружаются.';

  @override
  String get exportSitePackagingNote =>
      'Writerside сохраняет отдельные связанные страницы тем. Режим одного файла встраивает ресурсы в каждую страницу.';

  @override
  String get exportInvalidGeometry =>
      'После вычета полей оставьте не менее 20 мм ширины и высоты содержимого.';

  @override
  String get exportInvalidColor => 'Введите цвет в формате #RRGGBB.';

  @override
  String get exportInvalidCss =>
      'Выберите читаемый файл .css в UTF-8 до 256 КиБ без импортов, URL ресурсов, HTML, исполняемого CSS и escape-последовательностей.';

  @override
  String get clipboardHistory => 'История буфера обмена';

  @override
  String get clipboardHistoryDescription =>
      'Открыть историю буфера обмена, специфичную для сеанса.';

  @override
  String get clipboardCurrent => 'Текущий буфер обмена';

  @override
  String get clipboardCurrentExternal =>
      'Текущий буфер обмена из другого приложения';

  @override
  String clipboardDestination(String name) {
    return 'Вставить в $name';
  }

  @override
  String get clipboardSessionOnly =>
      'Сохраняется только для текущего сеанса BusyMark.';

  @override
  String get clipboardNoItems => 'История буфера обмена пуста.';

  @override
  String get clipboardDisabled =>
      'Коллекция \"История буфера обмена\" отключена в настройках.';

  @override
  String get clipboardUnavailable =>
      'Текущее содержимое буфера обмена недоступно или не поддерживается.';

  @override
  String get clipboardTooLarge =>
      'Этот элемент буфера обмена слишком велик для хранения.';

  @override
  String get clipboardPastePlainText => 'Вставить как обычный текст';

  @override
  String get clipboardClearAll => 'Очистить историю буфера обмена';

  @override
  String get clipboardEntryText => 'Текст';

  @override
  String get clipboardEntryRichText => 'Форматированный текст';

  @override
  String get clipboardEntryImage => 'Изображение';

  @override
  String clipboardOrigin(String name) {
    return 'Скопировано из $name';
  }

  @override
  String get localHistory => 'Локальная история';

  @override
  String get localHistoryEllipsis => 'Локальная история…';

  @override
  String get localHistoryDescription =>
      'Отобразить сохраненные и автоматические локальные версии для текущего документа.';

  @override
  String get findLocalHistoryEllipsis => 'Найти в локальной истории…';

  @override
  String get findLocalHistoryDescription =>
      'Поиск документов и содержимого версий в локальной истории.';

  @override
  String get localHistoryNoDocuments =>
      'Ни один документ не имеет локальной истории.';

  @override
  String get localHistoryNoRevisions =>
      'Этот документ не имеет версий в локальной истории.';

  @override
  String get localHistorySelectedRevision => 'Выбранная версия';

  @override
  String get localHistoryCurrentEditor => 'Текущее содержимое редактора';

  @override
  String get localHistoryCurrentDisk => 'Текущее содержимое на диске';

  @override
  String get localHistoryMissingFile => 'Оригинальный файл отсутствует.';

  @override
  String get localHistoryRestoreRevision => 'Восстановить версию';

  @override
  String get localHistoryRestoreOriginalLocation =>
      'Восстановить в исходное местоположение';

  @override
  String get localHistoryRestoreNewLocation =>
      'Восстановить в новое местоположение…';

  @override
  String get localHistoryRestoreChange => 'Восстановить изменения';

  @override
  String get markdownMoveFailed =>
      'Не удалось переместить файл. Проверьте исходное и конечное расположение и повторите попытку.';

  @override
  String get localHistoryComparisonFailed => 'Не удалось сравнить эти версии.';

  @override
  String get localHistoryRestoreUnavailable =>
      'Эти изменения нельзя восстановить, так как сравнение больше не актуально.';

  @override
  String get localHistoryComparisonSimplified =>
      'Это большое сравнение упрощено. Восстановление отдельных изменений недоступно.';

  @override
  String localHistoryOlderChange(String text) {
    return 'Изменения в более старой версии: $text';
  }

  @override
  String localHistoryCurrentChange(String text) {
    return 'Изменения в текущей версии: $text';
  }

  @override
  String get localHistoryDeleted => 'Удалено';

  @override
  String get localHistoryUntitled => 'Безымянный';

  @override
  String get localHistoryClearDocument => 'Очистить историю этого документа';

  @override
  String get localHistoryClearAll => 'Очистить всю локальную историю';

  @override
  String get localHistoryClearDocumentTitle => 'Очистить историю документа?';

  @override
  String get localHistoryClearAllTitle => 'Очистить всю локальную историю?';

  @override
  String get localHistoryClearConfirmation =>
      'Это навсегда удаляет сохраненные версии. Это действие нельзя отменить.';

  @override
  String get localHistoryWarningIndexRebuilt =>
      'Индекс локальной истории был поврежден и восстановлен из неповрежденных версий.';

  @override
  String localHistoryWarningUnsupportedFormat(String version) {
    return 'Эта локальная история использует неподдерживаемый формат $version.';
  }

  @override
  String localHistoryWarningUnavailable(String detail) {
    return 'Локальная история недоступна: $detail';
  }

  @override
  String get localHistoryWarningRecordingDisabled =>
      'Запись отключена или этот путь исключен. Включите запись перед восстановлением.';

  @override
  String localHistoryWarningPathChange(String detail) {
    return 'Локальная история не смогла записать изменение пути: $detail';
  }

  @override
  String localHistoryWarningDeletedPath(String detail) {
    return 'Локальная история не смогла сохранить удалённый путь: $detail';
  }

  @override
  String get localHistoryWarningRevisionMissing =>
      'Выбранная версия отсутствует или повреждена.';

  @override
  String localHistoryWarningRevisionRead(String detail) {
    return 'Выбранную версию невозможно прочитать: $detail';
  }

  @override
  String localHistoryWarningCapture(String detail) {
    return 'Локальная история не смогла захватить эту версию: $detail';
  }

  @override
  String localHistoryRevisionAt(String reason, String timestamp) {
    return '$reason – $timestamp';
  }

  @override
  String get localHistoryReasonBaseline => 'Базовая версия';

  @override
  String get localHistoryReasonSaved => 'Сохранено';

  @override
  String get localHistoryReasonAutomaticCheckpoint =>
      'Автоматическая контрольная точка';

  @override
  String get localHistoryReasonBeforeReload => 'Перед перезагрузкой';

  @override
  String get localHistoryReasonBeforeDiscard => 'Перед удалением';

  @override
  String get localHistoryReasonBeforeRestore => 'Перед восстановлением';

  @override
  String get localHistoryReasonBeforeDelete => 'Перед удалением';

  @override
  String get localHistoryReasonExternalChange => 'Внешнее изменение';

  @override
  String get settingsHistory => 'История';

  @override
  String get settingsClipboardHistoryTitle => 'Сохранить историю буфера обмена';

  @override
  String get settingsClipboardHistoryDescription =>
      'Сохранять только скопированный и успешно вставленный контент для текущей сессии BusyMark.';

  @override
  String get settingsLocalHistoryTitle => 'Записывать локальную историю';

  @override
  String get settingsLocalHistoryDescription =>
      'Сохранять версии документа на этом устройстве для восстановления и сравнения.';

  @override
  String get settingsHistoryCheckpoint => 'Интервал автоматического сохранения';

  @override
  String get settingsHistoryRetention => 'Срок хранения';

  @override
  String get settingsHistoryStorage => 'Максимальное хранилище';

  @override
  String get settingsHistoryExcludedPaths => 'Исключенные пути';

  @override
  String get settingsHistoryExcludedPathsHint =>
      'Один абсолютный путь в строке';

  @override
  String settingsSecondsValue(int value) {
    return '$value секунды';
  }

  @override
  String settingsDaysValue(int value) {
    return '$value дни';
  }

  @override
  String settingsMebibytesValue(int value) {
    return '$value MiB';
  }

  @override
  String get spelling => 'Правописание';

  @override
  String get automaticSpelling => 'Автоматическая проверка правописания';

  @override
  String get defaultSpellingLanguage =>
      'Язык проверки правописания по умолчанию';

  @override
  String get projectSpellingLanguage => 'Язык проверки орфографии проекта';

  @override
  String get chooseSpellingLanguage => 'Выбрать язык правописания';

  @override
  String get spellingLanguageUnsetStatus => 'Язык…';

  @override
  String get spellingOffStatus => 'Проверка правописания отключена';

  @override
  String get checkSpelling => 'Проверить правописание';

  @override
  String get ignoreSpellingOnce => 'Игнорировать один раз';

  @override
  String get ignoreSpellingDocument => 'Игнорировать все в этом документе';

  @override
  String get addPersonalSpellingWord => 'Добавить в личный словарь';

  @override
  String get addProjectSpellingWord => 'Добавить в словарь проекта';

  @override
  String get inheritSpellingLanguage =>
      'Использовать язык проекта или приложения';

  @override
  String get disableDocumentSpelling => 'Не проверять орфографию';

  @override
  String get importSpellingDictionary => 'Импортировать словарь';

  @override
  String get personalSpellingDictionary => 'Личный словарь';

  @override
  String get projectSpellingDictionary => 'Словарь проекта';

  @override
  String get noSpellingErrors => 'Орфографических ошибок нет';

  @override
  String get noSpellingSuggestions => 'Нет вариантов исправления';

  @override
  String get spellingWordCheckFailed => 'Не удалось проверить это слово';

  @override
  String get spellingCheckFailed => 'Не удалось проверить правописание';

  @override
  String get spellingSettingsLoadFailed =>
      'Не удалось загрузить настройки проверки орфографии';

  @override
  String get retrySpellingSettings =>
      'Повторить загрузку настроек проверки орфографии';

  @override
  String get spellingCheckIncomplete => 'Проверка правописания не завершена';

  @override
  String get spellingDictionaryNotInstalled => 'Словарь не установлен';

  @override
  String spellingDictionaryNotInstalledForLanguage(String dictionary) {
    return 'Словарь «$dictionary» не установлен';
  }

  @override
  String spellingDictionaryNotInstalledWithSize(String size) {
    return 'Не установлен · $size';
  }

  @override
  String get spellingDictionaryInstalled => 'Установлен';

  @override
  String get installSpellingDictionary => 'Установить словарь';

  @override
  String get removeSpellingDictionary => 'Удалить словарь';

  @override
  String get cancelSpellingDictionaryInstall => 'Отменить загрузку словаря';

  @override
  String get retrySpellingDictionaryInstall => 'Повторить установку словаря';

  @override
  String spellingDictionaryDownloading(String size) {
    return 'Загрузка $size…';
  }

  @override
  String get spellingDictionaryValidating => 'Проверка словаря…';

  @override
  String get spellingDictionaryInstallFailed =>
      'Не удалось установить словарь — выберите для повтора';

  @override
  String spellingDictionaryInstallPrompt(String dictionary, String size) {
    return 'Установить $dictionary ($size)? После установки он будет доступен без сети, пока вы его не удалите.';
  }

  @override
  String get spellingDictionaryUnavailable => 'Словарь недоступен';

  @override
  String get spellingChecking => 'Проверка правописания…';

  @override
  String exportInvalidRange(String field, String minimum, String maximum) {
    return '$field: введите число от $minimum до $maximum.';
  }

  @override
  String get spellingDictionaryRecoveryConflict =>
      'Орфографический словарь был изменён извне. Резервная копия для восстановления сохранена.';

  @override
  String get windowMinimize => 'Свернуть';

  @override
  String get windowMaximize => 'Развернуть';

  @override
  String get windowRestore => 'Восстановить';

  @override
  String get nextcloudNotes => 'Nextcloud Notes';

  @override
  String get nextcloudConnect => 'Подключить';

  @override
  String get nextcloudReconnect => 'Подключить снова';

  @override
  String get nextcloudDisconnect => 'Отключить';

  @override
  String get nextcloudServer => 'Адрес сервера';

  @override
  String get nextcloudSignInBrowser => 'Завершите вход в браузере.';

  @override
  String get nextcloudFavorites => 'Избранное';

  @override
  String get nextcloudNewNote => 'Новая заметка';

  @override
  String get nextcloudSavedLocally =>
      'Сохранено локально · ожидает синхронизации';

  @override
  String get nextcloudSyncing => 'Синхронизация';

  @override
  String get nextcloudSynced => 'Синхронизировано';

  @override
  String get nextcloudOffline => 'Нет сети';

  @override
  String get nextcloudLocked => 'Заблокировано сервером';

  @override
  String get nextcloudReconnectRequired => 'Требуется повторное подключение';

  @override
  String get nextcloudCreationUncertain => 'Результат создания неизвестен';

  @override
  String get nextcloudReadOnly => 'Только чтение';

  @override
  String get nextcloudTakeRemote => 'Принять версию сервера';

  @override
  String get nextcloudMerge => 'Объединить';

  @override
  String get nextcloudDeleteNote => 'Удалить заметку?';

  @override
  String get nextcloudWorkspaceReplaceUnavailable =>
      'Замена по рабочей области недоступна для Nextcloud Notes. Используйте замену в отдельных заметках.';

  @override
  String get nextcloudSaveLocalCopy => 'Сохранить локальную копию…';

  @override
  String get nextcloudDisconnectWarning =>
      'Удаление учётной записи удалит кеш заметок и ожидающие изменения с этого устройства. Сначала синхронизируйте их, чтобы сохранить работу на сервере.';

  @override
  String get nextcloudAttachmentRetryWarning =>
      'Если предыдущая загрузка завершилась успешно, повторная попытка может оставить неиспользуемое вложение на сервере.';

  @override
  String get nextcloudAttachmentReference => 'Ссылка на вложение на сервере';

  @override
  String get nextcloudAddAttachment => 'Добавить вложение…';

  @override
  String get nextcloudDeleteAttachmentWarning =>
      'После удаления этого вложения ссылки на него в заметке станут недоступны. Сохранённые данные можно восстановить через локальную историю.';

  @override
  String get nextcloudChooseConflictingAttributes =>
      'Выберите значение каждого конфликтующего атрибута.';

  @override
  String get nextcloudUseServerNote => 'Использовать эту заметку на сервере';

  @override
  String get nextcloudUseServerNoteExplanation =>
      'Связывает этот черновик с выбранной заметкой на сервере, затем синхронизирует сохранённые локальные изменения. Совпадение запроса не подтверждает, кто создал заметку.';

  @override
  String get nextcloudExactCandidate =>
      'Точное совпадение с запросом; идентичность не подтверждена.';

  @override
  String get nextcloudPossibleCandidate =>
      'Возможное совпадение после нормализации; идентичность не подтверждена.';

  @override
  String get nextcloudSelectCandidate =>
      'Выберите заметку на сервере для проверки';

  @override
  String get nextcloudCreateSeparate => 'Создать отдельную заметку';

  @override
  String get nextcloudCreateSeparateWarning =>
      'Первый запрос мог уже создать заметку на сервере. Будет создана отдельная заметка с сохранённой локальной работой. Предполагаемые дубликаты не будут удалены.';

  @override
  String get wsSemanticFormats => 'Семантическое форматирование';

  @override
  String get wsUiControl => 'Элемент интерфейса';

  @override
  String get wsFilePath => 'Файл / Путь';

  @override
  String get wsUiPath => 'Путь в интерфейсе';

  @override
  String get wsDefinitionList => 'Список определений';

  @override
  String get wsIncludeContent => 'Включить повторно используемый контент';

  @override
  String get wsVariableReference => 'Ссылка на переменную';

  @override
  String get wsConvertList => 'Преобразовать список в процедуру';

  @override
  String get wsElementProperties => 'Свойства элемента';

  @override
  String get wsTopicProperties => 'Свойства темы';

  @override
  String get wsCollapsible => 'Сворачиваемый';

  @override
  String get wsPublishedState => 'Начальное состояние публикации';

  @override
  String get wsExpanded => 'Развёрнуто';

  @override
  String get wsCollapsed => 'Свёрнуто';

  @override
  String get wsCollapsedTitle => 'Заголовок в свёрнутом виде';

  @override
  String get wsTerm => 'Термин';

  @override
  String get wsListLayout => 'Макет списка';

  @override
  String get wsSyncGroup => 'Группа синхронизации';

  @override
  String get wsTabKey => 'Ключ вкладки';

  @override
  String get wsSwitcherLabel => 'Подпись переключателя';

  @override
  String get wsNavigationElements => 'Элементы навигации';

  @override
  String get wsNavigationDepth => 'Глубина навигации';

  @override
  String get wsAddItem => 'Добавить элемент';

  @override
  String get wsStep => 'Шаг';

  @override
  String get wsPropertyInvalid => 'Недопустимое значение свойства';

  @override
  String get wsFilter => 'Фильтр';

  @override
  String get wsIdentifier => 'Идентификатор элемента';

  @override
  String get wsTldr => 'Краткое содержание (TLDR)';

  @override
  String get wsFullLayout => 'Полная ширина';

  @override
  String get wsMediumLayout => 'Средний (1:2)';

  @override
  String get wsNarrowLayout => 'Узкий столбец термина';

  @override
  String get wsTitle => 'Заголовок';

  @override
  String get wsSwitcherKey => 'Ключ переключателя';

  @override
  String get nextcloudServerSettings => 'Настройки Notes на сервере';

  @override
  String get nextcloudNotesPath => 'Путь к папке заметок';

  @override
  String get nextcloudFileSuffix => 'Расширение новых заметок';

  @override
  String get nextcloudServerSettingsExplanation =>
      'Эти настройки Notes влияют на другие клиенты. Изменение пути не перемещает файлы; изменение расширения не переименовывает существующие заметки.';

  @override
  String get nextcloudSettingsSaved => 'Настройки сервера сохранены';

  @override
  String get nextcloudSettingsNormalized =>
      'Сохранено со значениями, нормализованными сервером';

  @override
  String get nextcloudPendingUpload => 'Вложение ожидает загрузки';

  @override
  String nextcloudServerCheck(String time) {
    return 'Последняя проверка сервера: $time';
  }

  @override
  String get nextcloudSettingsLoading => 'Загрузка настроек сервера';

  @override
  String get nextcloudSettingsSaving => 'Сохранение настроек сервера';

  @override
  String get nextcloudPreviousLocalEdit => 'Предыдущая локальная правка';

  @override
  String get nextcloudUsePreviousEdit => 'Использовать предыдущую правку';

  @override
  String get quickOpen => 'Быстрое открытие';

  @override
  String get notesAll => 'Все заметки';

  @override
  String get notesUncategorized => 'Без категории';

  @override
  String get notesRecovery => 'Восстановление';

  @override
  String get notesRecentlyEdited => 'Недавно изменённые';

  @override
  String get notesOldestEdited => 'Давно изменённые';

  @override
  String get notesTitleAscending => 'Название А–Я';

  @override
  String get notesTitleDescending => 'Название Я–А';

  @override
  String get notesMove => 'Переместить в категорию';

  @override
  String get notesRemoveFavorite => 'Убрать из избранного';

  @override
  String get notesOffline => 'Сохранить для работы без сети';

  @override
  String get notesOfflineRemove => 'Убрать сохранение без сети';

  @override
  String get notesIndexing => 'Индексация заметок…';

  @override
  String get notesSearchHelp =>
      'Термины объединяются И. Используйте \"фразы в кавычках\", title: и category:.';

  @override
  String get notesSourceLocation => 'Место в исходнике';

  @override
  String get notesRecoveryHelp =>
      'Только сохранённые локальные заметки и локальная история. Корзина и история сервера недоступны.';

  @override
  String get notesImport => 'Импорт заметок';

  @override
  String get notesExport => 'Экспорт заметок';

  @override
  String get notesImportDistinct => 'Импортировать как отдельную заметку';

  @override
  String get notesAvailableOffline => 'Доступно без сети';

  @override
  String get notesIncomplete => 'Неполно';

  @override
  String get notesSelected => 'Выбранные заметки';

  @override
  String get notesNoHistory =>
      'Нет сохранённых версий. История может быть отключена, устарела или очищена.';

  @override
  String get notesTextAvailable => 'Текст доступен локально';

  @override
  String get notesLocalVersion => 'Локальная рабочая версия';

  @override
  String get notesAttachments => 'Вложения';

  @override
  String get notesSkipped => 'Пропущено';

  @override
  String get notesFailed => 'Ошибка';

  @override
  String get notesCompleted => 'Завершено';

  @override
  String get notesImportNew => 'Начать новый импорт';

  @override
  String get notesImportResume => 'Продолжить прерванный импорт';

  @override
  String get notesImportAlreadyImported => 'Уже импортировано в этой операции';

  @override
  String get references => 'Ссылки';

  @override
  String get referenceIncoming => 'Входящие';

  @override
  String get referenceOutgoing => 'Исходящие';

  @override
  String get referenceChooseTarget => 'Выберите цель ссылки';

  @override
  String get referenceWholeDocument => 'Весь документ';

  @override
  String get referenceSourceLocation => 'Положение источника';

  @override
  String get referenceTargetLocation => 'Положение цели';

  @override
  String get referenceResolved => 'Найдена';

  @override
  String get referenceMissing => 'Отсутствует';

  @override
  String get referenceAmbiguous => 'Неоднозначная';

  @override
  String get referenceUnavailable => 'Недоступна в этом контексте';

  @override
  String get referenceUnsupported => 'Не поддерживается';

  @override
  String get referenceNoPortableId =>
      'У этой цели нет проверенного переносимого URL заметки.';

  @override
  String get wsIncludeLines => 'Включить строки';

  @override
  String get wsIncludeSymbol => 'Включить символ';

  @override
  String get wsEmphasizeLines => 'Выделить отображаемые строки';

  @override
  String get wsPropertiesReadOnly =>
      'В этом режиме свойства доступны только для чтения.';

  @override
  String get wsPropertiesProtected => 'Элемент защищён. Измените исходный код.';

  @override
  String get wsPropertiesConflict =>
      'Документ или элемент изменился. Отмените черновик и выберите заново.';

  @override
  String get wsPropertiesUnresolved => 'Сейчас невозможно разрешить ссылку.';

  @override
  String get wsUseDefault => 'Использовать по умолчанию';

  @override
  String get wsPropertiesSelection => 'Выберите один элемент.';

  @override
  String get wsImageDisplay => 'Отображение изображения';

  @override
  String get wsImageThumbnail => 'Нажимаемая миниатюра';

  @override
  String get wsEnabled => 'Включено';

  @override
  String get wsDisabled => 'Выключено';

  @override
  String get wsWidth => 'Ширина';

  @override
  String get wsHeight => 'Высота';

  @override
  String get wsPropertiesInactive =>
      'Свойство действует только при сворачивании в публикации.';

  @override
  String get wsNavigationAll => 'Все элементы с заголовками';

  @override
  String get wsNavigationNone => 'Без навигации';

  @override
  String get wsNavigationCustom => 'Своя навигация';

  @override
  String get wsTitleOverride => 'Переопределить заголовок';

  @override
  String get wsCompactLayout => 'Компактный';

  @override
  String get wsWideLayout => 'Широкий';

  @override
  String get wsCodeSourceConflict =>
      'Переместите или удалите код, написанный в этом блоке, прежде чем задать src. Writerside отклоняет непустой блок кода со ссылкой на источник.';

  @override
  String get wsInherited => 'Наследовать от списка';

  @override
  String get wsExternalImageSize =>
      'Writerside ненадёжно задаёт размеры внешних изображений. Существующие размеры можно просмотреть и удалить.';

  @override
  String get wsPropertiesNotSerialized =>
      'Это изменение не записано в исходный текст. Черновик сохранён.';

  @override
  String get wsListItem => 'Элемент списка';

  @override
  String get wsSourceFile => 'Исходный файл';

  @override
  String get wsLinkTarget => 'Цель ссылки';

  @override
  String get wsPreviewImage => 'Изображение предпросмотра';

  @override
  String get wsIncludedElement => 'Включаемый элемент';

  @override
  String get wsHelpModule => 'Модуль справки';

  @override
  String get wsActionId => 'ID действия';

  @override
  String get wsKeymapHelpInstance => 'Экземпляр справки раскладки';

  @override
  String get wsShowInSource => 'Показать в исходнике';

  @override
  String get wsOriginElement => 'Значение элемента';

  @override
  String get wsOriginAncestor => 'Родительский элемент';

  @override
  String get wsOriginModule => 'По умолчанию в модуле';

  @override
  String get wsOriginBuiltIn => 'Встроенное значение';

  @override
  String get wsOriginUnresolved => 'Не разрешено';

  @override
  String wsEffectiveProperty(String value, String origin) {
    return 'Действующее значение: $value — $origin';
  }

  @override
  String get wsElementSelector => 'Элемент';

  @override
  String wsGeneratedAnchorValue(String anchor) {
    return 'Сгенерировано: $anchor';
  }

  @override
  String wsDefaultProperty(String value) {
    return 'По умолчанию: $value';
  }

  @override
  String wsDefaultPropertyOrigin(String value, String origin) {
    return 'По умолчанию: $value · $origin';
  }

  @override
  String wsResolvedProperty(String value) {
    return 'Разрешено: $value';
  }

  @override
  String get wsPropertyUnresolved => 'Не разрешено';

  @override
  String get wsModule => 'Модуль';

  @override
  String get wsParent => 'Родительский элемент';

  @override
  String get wsListType => 'Тип списка';

  @override
  String get wsStartingNumber => 'Начальный номер';

  @override
  String get wsListSorting => 'Сортировка';

  @override
  String get wsLetteredList => 'Буквенный список';

  @override
  String get wsCheckboxList => 'Список с флажками';

  @override
  String get wsMarkerlessList => 'Список без маркеров';

  @override
  String get wsAscending => 'По возрастанию';

  @override
  String get wsDescending => 'По убыванию';

  @override
  String get wsNoSorting => 'Без сортировки';

  @override
  String get wsAsWritten => 'Как написано';

  @override
  String get wsSentenceCase => 'Регистр предложения';

  @override
  String get wsTitleCase => 'Регистр заголовка';

  @override
  String get wsLowerCase => 'Строчные буквы';

  @override
  String get wsUpperCase => 'Прописные буквы';

  @override
  String get wsNativeMarkers => 'Маркеры Markdown';

  @override
  String wsListMarkerStart(String number) {
    return 'Начальный маркер: $number';
  }

  @override
  String wsListLevel(String level) {
    return 'Уровень $level';
  }

  @override
  String get wsModuleCapsIgnored =>
      'Закреплённый сборщик игнорирует правила <caps> модуля. Используйте локальный атрибут caps или default-property.';

  @override
  String get wsInsertElements => 'Вставить элементы';

  @override
  String get wsAdmonitionsAndQuotes => 'Примечания и цитаты';

  @override
  String get wsSemanticText => 'Семантический текст';

  @override
  String get wsPropertiesUnavailable =>
      'Проверяемый элемент недоступен. Выберите элемент для продолжения.';

  @override
  String get searchDocumentsCategory => 'Документы';

  @override
  String get searchTopicsCategory => 'Темы';

  @override
  String get searchCurrentDocument => 'Текущий документ';

  @override
  String get searchCurrentWorkspace => 'Текущая рабочая область';

  @override
  String get browseNotes => 'Просмотр заметок Nextcloud';

  @override
  String get searchActionsCommand => 'Поиск действий';

  @override
  String get searchDocumentsCommand => 'Поиск документов';

  @override
  String get searchTopicsCommand => 'Поиск тем';

  @override
  String get searchRecentCommand => 'Поиск недавних';

  @override
  String get searchResourceUnavailable => 'Этот ресурс недоступен.';

  @override
  String get notesSync => 'Синхронизировать заметки';

  @override
  String get searchInWorkspace => 'Поиск в рабочей области';

  @override
  String get searchCategory => 'Категория поиска';

  @override
  String get clearHistorySearchScope => 'Поиск в истории документов';

  @override
  String get searchInDocument => 'Поиск в документе';

  @override
  String get searchDocumentHint => 'Поиск в этом документе…';

  @override
  String get searchWorkspaceHint => 'Поиск в этой рабочей области…';

  @override
  String get searchOutlineHint => 'Поиск заголовков…';

  @override
  String get searchHistoryHint => 'Поиск в локальной истории…';

  @override
  String get searchEnterText => 'Введите текст для поиска';

  @override
  String get searchAccountUnavailable => 'Аккаунт недоступен';

  @override
  String get searchDocumentsHint => 'Поиск документов…';

  @override
  String get searchTopicsHint => 'Поиск тем…';

  @override
  String get searchRecentHint => 'Поиск недавних…';

  @override
  String get searchActionsHint => 'Поиск действий…';

  @override
  String get searchRequiresNotesWorkspace =>
      'Требуется рабочая область заметок';

  @override
  String get searchSidebarLabel => 'Поиск:';

  @override
  String get searchDocumentTextCategory => 'Текст документа';

  @override
  String get searchWorkspaceTextCategory => 'Текст рабочей области';

  @override
  String get searchHeadingsCategory => 'Заголовки';

  @override
  String get shortcutUnassigned => 'Не назначено';

  @override
  String get shortcutPressKeys => 'Нажмите сочетание клавиш…';

  @override
  String get shortcutRecord => 'Записать сочетание клавиш';

  @override
  String get shortcutRestoreAll => 'Восстановить все значения по умолчанию';

  @override
  String get shortcutRestoreAllQuestion =>
      'Восстановить стандартные сочетания всех действий? Пользовательские назначения будут удалены.';

  @override
  String get settingsSaveFailed =>
      'Не удалось сохранить настройки. Повторите попытку, чтобы сохранить изменения после перезапуска.';

  @override
  String get shortcutSaveFailed =>
      'Сочетания действуют, но не сохранены. Повторите сохранение, чтобы они сохранились после перезапуска.';

  @override
  String get shortcutRetry => 'Повторить сохранение';

  @override
  String get shortcutChanged =>
      'Назначения изменились. Проверьте текущие сочетания и повторите попытку.';

  @override
  String get shortcutInvalid =>
      'Это сочетание нельзя назначить в данном контексте.';

  @override
  String get shortcutSystemWarning =>
      'Это сочетание может использоваться рабочим столом. BusyMark не может переопределять системные сочетания.';

  @override
  String get shortcutConflicts =>
      'Это сочетание конфликтует со следующими действиями:';

  @override
  String get shortcutRemove => 'Удалить назначение';

  @override
  String get shortcutRestoreDefault => 'Восстановить стандартное';

  @override
  String get shortcutAssign => 'Назначить';

  @override
  String get shortcutReassign => 'Переназначить';

  @override
  String get shortcutContextApplication => 'Приложение';

  @override
  String get shortcutContextDocument => 'Представления документа';

  @override
  String get shortcutContextEditor => 'Редактор и исходный код';

  @override
  String get shortcutContextWritersideSource => 'Исходный код Writerside';

  @override
  String get shortcutContextWorkspace => 'Навигация рабочей области';

  @override
  String get shortcutContextTree => 'Деревья боковой панели';

  @override
  String get searchHeadingsCommand => 'Поиск заголовков';

  @override
  String get shortcutFixed => 'Управляется редактором; настройка недоступна.';

  @override
  String get shortcutDefaultConflict =>
      'Сочетание по умолчанию конфликтует с пользовательским назначением.';

  @override
  String get shortcutCurrentBinding => 'Текущее сочетание';

  @override
  String get shortcutProposedBinding => 'Предлагаемое сочетание';

  @override
  String get notesActions => 'Действия с заметками';

  @override
  String get noteActions => 'Действия с заметкой';

  @override
  String get noteProperties => 'Свойства заметки';

  @override
  String get notesExportAll => 'Экспорт заметок · Все заметки…';

  @override
  String get notesExportCategory => 'Экспорт заметок · Категория…';

  @override
  String get notesOfflineAll => 'Сохранить для работы без сети · Все заметки';

  @override
  String get notesOfflineCategory =>
      'Сохранить для работы без сети · Категория';

  @override
  String get notesOfflineRemoveAll =>
      'Убрать сохранение без сети · Все заметки';

  @override
  String get notesOfflineRemoveCategory =>
      'Убрать сохранение без сети · Категория';

  @override
  String get notesOfflinePause => 'Приостановить загрузки';

  @override
  String get notesOfflineResume => 'Возобновить загрузки';

  @override
  String get notesOfflineKeep => 'Сохранить для работы без сети';

  @override
  String get notesOfflineRetentionHelp =>
      'Удаление требования не удаляет содержимое кэша. Требование категории или учётной записи может по-прежнему сохранять заметку.';

  @override
  String get notesOfflineBroader =>
      'Заметка также сохраняется по требованию категории или учётной записи.';

  @override
  String get notesOfflineExternal =>
      'Внешние медиа требуют подключения. BusyMark сохраняет текст заметок и поддерживаемые вложения Notes.';

  @override
  String get notesEmptyAll => 'Заметок пока нет. Создайте первую.';

  @override
  String get notesEmptyFavorites => 'Нет избранных заметок.';

  @override
  String get notesEmptyCategory => 'В этой категории нет заметок.';

  @override
  String get notesEmptyUncategorized => 'Нет заметок без категории.';

  @override
  String get notesEmptyRecovery =>
      'Нет сохранённых заметок для восстановления.';

  @override
  String get notesLoadFailed => 'Nextcloud Notes · Ошибка. Повторить';

  @override
  String get notesOperationFailed =>
      'Не удалось завершить операцию. Черновик сохранён. Проверьте сохранение и конфликты, затем повторите попытку.';

  @override
  String get notesInspectionFailed => 'Вложения · Ошибка. Повторить';

  @override
  String get notesStartingConnection => 'Начало подключения к Nextcloud…';

  @override
  String get notesVerifyingConnection => 'Проверка доступа к заметкам…';

  @override
  String get notesCancellingConnection => 'Отмена входа и очистка…';

  @override
  String get notesRemovingConnection => 'Удаление локальной учётной записи…';

  @override
  String get notesRemovedWarning =>
      'Локальная учётная запись Nextcloud удалена. Отзыв пароля приложения не подтверждён. Удалите пароль BusyMark в настройках безопасности Nextcloud.';

  @override
  String get notesBuffersNotSaved =>
      'Не удалось сохранить все открытые заметки локально. Проверьте сохранение, конфликты или нормализацию в рабочей области. Локальные изменения могут ещё требовать синхронизации с Nextcloud.';

  @override
  String get notesSettingsLeave =>
      'Сохранить изменения настроек Nextcloud перед выходом?';

  @override
  String get notesSettingsLeaveHelp =>
      'Настройки Notes на сервере · Несохранённые изменения';

  @override
  String get notesSettingsReload => 'Перезагрузить настройки сервера…';

  @override
  String get notesSettingsReloadHelp =>
      'Перезагрузка заменит черновик текущими настройками Nextcloud. Отбросить черновик и перезагрузить?';

  @override
  String get notesSettingsRefreshFailed =>
      'Nextcloud принял настройки, но обновить заметки не удалось. Показаны значения, подтверждённые сервером. Повторите обновление из Заметок.';

  @override
  String get notesUnavailable =>
      'Нет сети · Текст доступен локально · Сохранено локально · ожидает синхронизации';

  @override
  String get notesStorageFull =>
      'Хранилище Nextcloud заполнено. Освободите место на сервере и повторите попытку.';

  @override
  String get notesRejected =>
      'Nextcloud отклонил это изменение. Проверьте заметку и сохраните локальную копию перед повторной попыткой.';

  @override
  String get notesThrottled =>
      'Nextcloud попросил подождать. Синхронизация продолжится после указанного срока.';

  @override
  String get notesRecoveryRequired => 'Конфликты · Сравнить';

  @override
  String get notesScanning => 'Сканирование файлов…';

  @override
  String get notesCancelling => 'Отмена… Ожидание завершения текущей операции.';

  @override
  String get notesCancelled => 'Отменено';

  @override
  String get notesPartial => 'Частично завершено';

  @override
  String get notesTransferFailed => 'Ошибка. Повторить';

  @override
  String get notesImportPartialHelp =>
      'Предыдущие элементы могут быть уже сохранены локально. Возобновите этот импорт, чтобы избежать дубликатов.';

  @override
  String get notesNotStarted => 'Не начато';

  @override
  String get notesCreated => 'Создано';

  @override
  String get notesRemoteDeleteUnavailable =>
      'Адрес сервера · Не поддерживается · Удалить · Вложения';

  @override
  String get notesCurrentText => 'Текущий сохранённый текст';

  @override
  String get notesRecovering => 'Восстановление в новую заметку…';

  @override
  String get notesReadOnlyHelp =>
      'Только чтение · Избранное · Сохранить локальную копию…';

  @override
  String get notesSort => 'Сортировка заметок';

  @override
  String get notesPathRelative =>
      'Путь папки заметок задаётся относительно вашего хранилища Nextcloud.';

  @override
  String get notesSettingsStale =>
      'Настройки на Nextcloud изменились. Перезагрузите и проверьте значения сервера перед заменой черновика.';

  @override
  String get notesDownloadsPaused => 'Загрузки приостановлены';

  @override
  String get notesExportNotPublished => 'Экспорт не опубликован.';

  @override
  String get notesKeyringUnavailable =>
      'Разблокируйте системную связку ключей и повторите попытку.';

  @override
  String get notesConnectFailed =>
      'Не удалось подключиться к Nextcloud Notes. Проверьте адрес сервера и повторите попытку.';

  @override
  String get notesAccountMismatch =>
      'Войдите в ту же учётную запись Nextcloud. Для подключения другой сначала удалите эту.';

  @override
  String get notesLocalRemovalFailed =>
      'Не удалось очистить локальные данные. Учётная запись сохранена для повторной попытки удаления.';

  @override
  String get notesTransferring => 'Передача заметок…';

  @override
  String get notesTechnicalDetails => 'Технические сведения';

  @override
  String get notesPauseRequirement =>
      'Приостановить требование автономного хранения';

  @override
  String get notesResumeRequirement =>
      'Возобновить требование автономного хранения';

  @override
  String get gitReturnToDocument => 'Вернуться к документу';

  @override
  String gitSnapshotLabel(String revision, String path) {
    return 'Снимок только для чтения · $revision · $path';
  }

  @override
  String get gitNonUtf8FilenameMessage =>
      'Имя файла содержит байты не в UTF-8. Просмотр и индексирование Git доступны; редактор документов требует имя файла в UTF-8.';

  @override
  String get gitUiMergeInProgress => 'Объединяемся';

  @override
  String get gitUiRebaseInProgress => 'Ребазирование в процессе осуществления';

  @override
  String get gitUiCherryPickInProgress => 'Вишнёвый вишнёвый в ходу';

  @override
  String get gitUiRevertInProgress => 'Незавершенное осуществление';

  @override
  String get gitUiPatchApplicationInProgress => 'Ход выполнения заявления';

  @override
  String get gitUiSquashMergeResultAwaitingCommit =>
      'Сквош объединяет результат в ожидании обязательства';

  @override
  String get gitUiUnresolvedIndexConflicts => 'Неразрешенные коллизии индексов';

  @override
  String get gitUiUnresolvedConflicts => ' · :: неурегулированные конфликты';

  @override
  String get gitUiReviewOperation => 'Обзорная операция';

  @override
  String get gitUiRefresh => 'Обновить';

  @override
  String get gitUiCreateNamedStash => 'Создать поименованную тайник';

  @override
  String get gitUiCreateStash => 'Припрятать изменения…';

  @override
  String get gitUiNoStashes => 'Никаких тайников';

  @override
  String get gitUiSelectAStashToInspectItsChanges =>
      'Выбрать тайник для проверки изменений';

  @override
  String get gitUiStashedUntrackedFiles => 'Неотслеженные файлы';

  @override
  String get gitUiInspectStashedUntrackedFiles =>
      'Неотслеживаемые файлы, хранящиеся в базе данных...';

  @override
  String get gitUiReinstateTheStashSStagedIndexStateWhenApplying =>
      'Повторить состояние тайников/индекса при применении';

  @override
  String get gitUiApplyAndRetain => 'Применить и сохранить';

  @override
  String get gitUiPop => 'Поп...';

  @override
  String get gitUiCreateBranch => 'Создать ветку…';

  @override
  String get gitUiDropStash => 'Удалить припрятанное…';

  @override
  String get gitUiBranchFromStash => 'Создать ветку из припрятанного';

  @override
  String get gitUiCreateSwitchToABranchAtTheStashSOriginal =>
      'Создайте/отключите ветку на оригинальной базе, затем примените ее. Оригинальный тайник сохраняется для его последующего исключения.';

  @override
  String gitUiArg0ThisStash(String arg0) {
    return '$arg0 этот тайник?';
  }

  @override
  String get gitUiTheOriginalStashIsRetainedIfApplyingConflicts =>
      'Первоначальный тайник сохраняется в случае возникновения коллизий.';

  @override
  String get gitUiDeletesThisStashEntryItsChangesAreNotApplied =>
      'Удалить эту запись. Изменения не применяются.';

  @override
  String get gitUiResolveTheUnmergedFilesGitHasNoStashContinueOr =>
      'Разрешите конфликты несмерженных файлов. У Git нет команд продолжения или прерывания stash; исходная запись stash остаётся.';

  @override
  String get gitUiStashNameMessage => 'Имя/сообщение';

  @override
  String get gitUiStashContentAndResultingIndex =>
      'Содержание закладок и результирующий индекс';

  @override
  String get gitUiStashTrackedWorkingAndStagedChanges =>
      'Спрэш отслеживал рабочие и поэтапные изменения';

  @override
  String get gitUiStashChangesLeaveStagedChangesInPlaceKeepIndex =>
      'Припрятать изменения, сохранив содержимое индекса на месте (--keep-index)';

  @override
  String get gitUiStashOnlyStagedChangesStaged =>
      'Припрятать только изменения из индекса (--staged)';

  @override
  String get gitUiIncludeUntrackedFiles => 'Включить неотслеживаемые файлы';

  @override
  String get gitUiAllEligiblePathsInThisRepository =>
      'Все подходящие пути в этом хранилище';

  @override
  String get gitUiNoEligibleChangesForTheseStashOptions =>
      'Никаких соответствующих изменений для этих опционов.';

  @override
  String get gitUiSelectAtLeastOneEligiblePath =>
      'Выберите по крайней мере один подходящий путь.';

  @override
  String get gitUiCreateStash2 => 'Припрятать изменения';

  @override
  String get gitUiCreateWorktree => 'Создайте рабочие места...';

  @override
  String get gitUiCreateACommitBeforeCreatingAWorktreeAtHEAD =>
      'Создайте коммит перед созданием рабочего дерева на HEAD.';

  @override
  String get gitUiDetachedHEAD => 'Отсоединённый HEAD';

  @override
  String get gitUiCurrent => 'Текущая ·';

  @override
  String get gitUiLocked => 'Закрытое ·';

  @override
  String get gitUiOpenInBusyStack => 'Открыто в BusyStack';

  @override
  String get gitUiStatusNotInspected => 'Статус не инспектируется';

  @override
  String get gitUiDirty => 'Грязные';

  @override
  String get gitUiClean => 'Нет изменений';

  @override
  String get gitUiOpenWorkingFolder => 'Открытая рабочая папка';

  @override
  String get gitUiMoveWorktree => 'Уберите тротуар...';

  @override
  String get gitUiUnlock => 'Разблокировать';

  @override
  String get gitUiLock => 'Заблокировать';

  @override
  String get gitUiRemoveCleanWorktree => 'Убрать чистое дерево...';

  @override
  String get gitUiReviewRemovalIncludingLocalChanges =>
      'Просмотреть удаление, включая местные изменения...';

  @override
  String get gitUiNewWorktreeFolderName =>
      'Новое название папки рабочих трофеев';

  @override
  String get gitUiNewWorktreeBranch => 'Новый филиал';

  @override
  String gitUiCreateArg0Arg1WithANewLocalBranchAtArg2(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'Создать $arg0/$arg1 с новым местным отделением $arg2 ($arg3).';
  }

  @override
  String get gitUiDestinationFolderName => 'Название папки назначения';

  @override
  String get gitUiRemoveWorktree => 'Убрать с работы?';

  @override
  String
  get gitUiExplicitlyDiscardAllLocalTrackedUntrackedChangesInThisWorktree =>
      'Заблокированные/используемые рабочие места по-прежнему защищены.';

  @override
  String get gitUiGitRefusesRemovalIfThereAreLocalChangesUntrackedFiles =>
      'Гит отказывается от удаления, если есть местные изменения, неотслеживаемые файлы или замок.';

  @override
  String get gitUiDiscardLocalWorktreeContentsAndRemove =>
      'Выбрать содержимое местного лотка и удалить';

  @override
  String get gitUiRemoveCleanWorktree2 => 'Удалить чистое дерево';

  @override
  String
  get gitUiExplicitlyRecurseIntoNestedSubmodulesForUpdatesSynchronization =>
      'Прямо рекурсивные подмодулы для обновления/синхронизации';

  @override
  String get gitUiNoRecordedSubmodules =>
      'Никаких зарегистрированных субмодулей';

  @override
  String get gitUiNotInitialized => 'не инициализировано';

  @override
  String gitUiParentGitlinkArg0CheckedOutArg1(String arg0, String arg1) {
    return 'Родительская связь: $arg0 выставлена: $arg1\n';
  }

  @override
  String get gitUiDirtyNestedRepository => 'Грязное хранилище';

  @override
  String get gitUiCleanNestedRepository => 'Чистое хранилище';

  @override
  String get gitUiNestedStatusUnavailable => 'Недоступный статус';

  @override
  String get gitUiEnterNestedRepository => 'Введите хранилище в гнездах';

  @override
  String get gitUiInitializeConfiguration => 'Инициализировать конфигурацию';

  @override
  String get gitUiUpdateToParentSRecordedCommit =>
      'Обновление данных для записанных родителей...';

  @override
  String get gitUiFollowConfiguredRemoteBranch =>
      'Следовать за конфигурацией удаленного ветка...';

  @override
  String get gitUiSynchronizeConfiguredURLs =>
      'Синхронизировать структурированные URL...';

  @override
  String get gitUiStageCurrentSubmodulePointerInParent =>
      'Сценарий текущего субмодуля указывает на родитель';

  @override
  String get gitUiParentAndSubmoduleCommitsPushesAndDirtyStateRemainSeparate =>
      'Родители и субмодулы совершают, толкают и грязное состояние остаются раздельными.';

  @override
  String gitUiFetchAndCheckOutTheConfiguredRemoteBranchSCommit(String arg0) {
    return 'Возьмите и проверьте выбранные дистанционные ветки. Это отличается от записанных гитлинков. Повторяю: $arg0.';
  }

  @override
  String gitUiInitializeAsNeededAndCheckOutExactlyArg0RecursiveArg1(
    String arg0,
    String arg1,
  ) {
    return 'Инициировать по мере необходимости и проверить точно $arg0. Повторяю: $arg1.';
  }

  @override
  String gitUiApplyTheReviewedSubmoduleConfigurationOperationRecursiveArg0(
    String arg0,
  ) {
    return 'Примените переработанную конфигурацию подмодулей. Повторяю: $arg0.';
  }

  @override
  String get gitUiApplySubmoduleOperation => 'Применить операцию субмодуля';

  @override
  String get gitUiInspectARecordedRevisionOrCreateARecoveryBranchReflog =>
      'Проверьте зарегистрированный пересмотр или создание отделения восстановления. &quot; Reflog &quot; не восстанавливает произвольно неосохранённое или неотслеживаемое содержание.';

  @override
  String get gitUiSelectAReflogEntry => 'Выбрать запись рефлога';

  @override
  String get gitUiPreviousPage => 'Предыдущая страница';

  @override
  String get gitUiNextPage => 'Следующая страница';

  @override
  String get gitUiRecoveryBranchName =>
      'Название подразделения по восстановлению';

  @override
  String gitUiCreatesABranchAtArg0WorkingFilesAndTheCurrent(String arg0) {
    return 'Создаёт филиал на $arg0; рабочие файлы и текущий филиал остаются неизменными.';
  }

  @override
  String get gitUiCreateRecoveryBranch => 'Создать ветвь восстановления...';

  @override
  String get gitUiReadOnlyRecoverySnapshot =>
      'Снимок восстановления только для чтения';

  @override
  String get gitUiInspectSnapshot => 'Инспектируемый снимок...';

  @override
  String get gitUiReviewReset => 'Проверить сброс…';

  @override
  String gitUiPageArg0(String arg0) {
    return 'Стр. $arg0';
  }

  @override
  String get gitUiAGitTextHistoryMustOwnItsEditableField =>
      'История Гит-текста должна владеть своим редактируемым полем.';

  @override
  String get gitUiEditHEADIndexWorkingTree =>
      'Редактировать HEAD | Индекс | Рабочее дерево…';

  @override
  String
  get gitUiTheReviewedIndexOrWorkingContentChangedRefreshThisComparison =>
      'Изменился пересмотренный индекс или рабочее содержание.';

  @override
  String get gitUiRefreshComparison => 'Обновить сопоставление';

  @override
  String get gitUiPreviousChangedFile => 'Предыдущий измененный файл';

  @override
  String get gitUiNextChangedFile => 'Следующий изменённый файл';

  @override
  String get gitUiPreviousDifference => 'Предыдущая разница';

  @override
  String get gitUiNextDifference => 'Следующая разница';

  @override
  String get gitUiComparisonMode => 'Режим сопоставления';

  @override
  String get gitUiSideBySide => 'Сбоку друг от друга';

  @override
  String get gitUiUnified => 'Единый';

  @override
  String get gitUiDiffDisplayOptions => 'Параметры дисплея Diff';

  @override
  String get gitUiWrap => 'Вращение';

  @override
  String get gitUiWords => 'Слова';

  @override
  String get gitUiCollapseContext => 'Свернуть контекст';

  @override
  String get gitUiIgnoreWhitespace => 'Игнорировать белое пространство';

  @override
  String get gitUiSearchComparison => 'Сравнение поиска';

  @override
  String get gitUiSearch => 'Поиск';

  @override
  String get gitUiCloseSearch => 'Закрыть поиск';

  @override
  String get gitUiStagingActions => 'Действия с индексом';

  @override
  String get gitUiStagingActions2 => 'Действия с индексом…';

  @override
  String get gitUiUnstageSelectedChangedLines =>
      'Убрать выбранные изменённые строки из индекса';

  @override
  String get gitUiStageSelectedChangedLines =>
      'Добавить выбранные изменённые строки в индекс';

  @override
  String get gitUiUnstageWholeFile => 'Убрать весь файл из индекса';

  @override
  String get gitUiStageWholeFile => 'Добавить весь файл в индекс';

  @override
  String gitUiArg0WhitespaceOnlyChangedLinesHiddenShowExactChanges(
    String arg0,
  ) {
    return '$arg0 скрытые только изменённые линии · Показать точные изменения';
  }

  @override
  String gitUiArg0ChangedLinesSelectedDisplaySettingsNeverAlterTheStaged(
    String arg0,
  ) {
    return 'Выбрано изменённых строк: $arg0.';
  }

  @override
  String get gitUiReadOnlyComparisonCopyTextOrAdjustDisplaySettings =>
      'Сравнение только для чтения · Копируйте текст или меняйте отображение.';

  @override
  String get gitUiNoFinalNewline => ' · нет окончательной новой линии';

  @override
  String gitUiArg0Arg1Arg2BytesArg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0 · $arg1 · $arg2 байт$arg3';
  }

  @override
  String get gitUiTextComparisonIsUnavailableForTheseContents =>
      'Сравнение текстов по этому содержанию отсутствует.';

  @override
  String get gitUiThisComparisonExceedsTheBoundedTextReviewLimitTheContents =>
      'Это сопоставление превышает предельный уровень пересмотра текста, который не был признан идентичным.';

  @override
  String get gitUiTheComparedContentsAreIdentical =>
      'Сопоставимое содержание идентично.';

  @override
  String get gitUiUnstage => 'Отключить';

  @override
  String get gitUiStage => 'Этап';

  @override
  String gitUiArg0ChangedLine(String arg0) {
    return '$arg0 сменила линию';
  }

  @override
  String get gitUiContext => 'Контекст';

  @override
  String get gitUiExpandUnchangedContext => 'Расширить без изменений контекст';

  @override
  String get gitUiUnstageThisHunk => 'Убрать этот блок из индекса';

  @override
  String get gitUiStageThisHunk => 'Добавить этот блок в индекс';

  @override
  String gitUiEditStagedContentArg0(String arg0) {
    return 'Редактировать сценическое содержание · $arg0';
  }

  @override
  String get gitUiWritingReviewedIndexResult =>
      'Составление пересмотренного индекса';

  @override
  String get gitUiHead => 'HEAD';

  @override
  String get gitUiIndex => 'Индекс';

  @override
  String get gitUiWorkingTree => 'Рабочее дерево';

  @override
  String gitUiHeadArg0(String arg0) {
    return 'HEAD · $arg0';
  }

  @override
  String get gitUiIndexEditableUTF8Blob =>
      'Указатель - редактируемый UTF-8 blob';

  @override
  String get gitUiUndo => 'Отменить';

  @override
  String get gitUiRedo => 'Повторить';

  @override
  String get gitUiReloadIndexReview => 'Перезагрузить индекс?';

  @override
  String get gitUiReloadTheCurrentHEADIndexAndWorkingVersionsThisReplaces =>
      'Загрузить текущие версии HEAD, индекса и рабочих файлов заново. Несохранённый черновик редактора индекса будет заменён.';

  @override
  String get gitUiReplaceDraftAndReload => 'Заменить проект и перезагрузку';

  @override
  String get gitUiReloadVersions => 'Перезагрузить версии...';

  @override
  String get gitUiWriteEditedResultToThisIndexEntry =>
      'Записать отредактированный результат к этой позиции индекса';

  @override
  String get gitUiWorkingFilesRemainOnDiskReviewTheEditedIndexBefore =>
      'Рабочие файлы остаются на диске. Проверьте отредактированный индекс перед подачей заявления.';

  @override
  String get gitUiReviewIndexTextFormatChanges =>
      'Пересмотр текстовых изменений в формате индекса';

  @override
  String gitUiUpdateOnlyTheReviewedIndexEntryForArg0Arg1(
    String arg0,
    String arg1,
  ) {
    return 'Обновление только пересмотренной позиции индекса для $arg0. $arg1';
  }

  @override
  String get gitUiWriteReviewedIndexResult => 'Записать переработанный индекс';

  @override
  String get gitUiTheEditedResultChangedDuringFormatReviewReviewItAgain =>
      'Отредактированные результаты изменились в ходе обзора формата.';

  @override
  String get gitUiSynchronizeScrolling => 'Синхронизировать свитки';

  @override
  String get gitUiReadOnlyRevisionContent => 'Содержание только для чтения';

  @override
  String get gitUiEditableIndexContent => 'Редактивное содержание индекса';

  @override
  String get gitUiTheRequestedRevisionIsOutsideTheCurrentFiltersResetFilters =>
      'Запрашиваемый пересмотр находится вне существующих фильтров. Перезапуск фильтров для его обнаружения.';

  @override
  String get gitUiFilterLog => 'Журнал фильтров';

  @override
  String get gitUiFilters => 'Фильтры...';

  @override
  String gitUiFiltersCount(String count) {
    return 'Фильтры ($count)...';
  }

  @override
  String get gitUiMessage => 'Сообщение…';

  @override
  String get gitUiAuthor => 'Автор…';

  @override
  String get gitUiPath => 'Путь...';

  @override
  String get gitUiDate => 'Дата…';

  @override
  String get gitUiMessageFilter => 'Фильтр сообщений';

  @override
  String get gitUiAuthorFilter => 'Фильтр автора';

  @override
  String get gitUiPathFilter => 'Фильтр пути';

  @override
  String get gitUiMessage2 => 'Сообщение';

  @override
  String get gitUiAuthor2 => 'Автор';

  @override
  String get gitUiPath2 => 'Путь';

  @override
  String get gitUiDateFilter => 'Фильтр по дате…';

  @override
  String get gitUiResetFilters => 'Перезагрузить фильтры';

  @override
  String get gitUiRefreshLog => 'Обновить журнал';

  @override
  String get gitUiGoToCommitReference => 'Перейти к обязательству/ссылкам...';

  @override
  String get gitUiBackToHEAD => 'К HEAD';

  @override
  String get gitUiOrderedCherryPick => 'Cherry-pick в выбранном порядке';

  @override
  String gitUiReviewCherryPickArg0(String arg0) {
    return 'Просмотр вишневого пика ($arg0)...';
  }

  @override
  String get gitUiCompareTwoSelectedRevisions =>
      'Сравнить два выбранных варианта...';

  @override
  String get gitUiToggleBranchesPane => 'Панель ветвей';

  @override
  String get gitUiFilterBranchesAndTags => 'Ветки и метки фильтра';

  @override
  String gitUiCommitArg0(String arg0) {
    return 'Выполнить $arg0';
  }

  @override
  String get gitUiCommitDetails => 'Сведения о коммите';

  @override
  String gitUiReferenceArg0(String arg0) {
    return 'Ссылка: $arg0';
  }

  @override
  String get gitUiSelectThisCommit => 'Выбрать этот коммит';

  @override
  String get gitUiBranchOrTag => 'Ветвь или ярлык';

  @override
  String get gitUiAllReferences => 'Все ссылки';

  @override
  String get gitUiLocal => 'Местные';

  @override
  String get gitUiRemote => 'Удалённый репозиторий';

  @override
  String get gitUiTags => 'Теги';

  @override
  String get gitUiNoCommitsMatchTheCurrentFilters =>
      'Нет, это соответствует текущему фильтру.';

  @override
  String get gitUiObjectID => 'Идентификатор объекта';

  @override
  String get gitUiSubjectReferences => 'Тема/ссылки';

  @override
  String get gitUiDate2 => 'Дата';

  @override
  String get gitUiGitCommits => 'Коммиты Git';

  @override
  String get gitUiParents => 'Родительские коммиты';

  @override
  String gitUiArg0Parents(String arg0) {
    return 'Родители $arg0';
  }

  @override
  String get gitUiLoadMoreCommits => 'Загружать больше';

  @override
  String get gitUiLoadingChangedFiles => 'Загрузка измененных файлов';

  @override
  String get gitUiNoChangedFiles => 'Не менялись файлы';

  @override
  String get gitUiSelectACommit => 'Выбрать обязательство';

  @override
  String gitUiCompareParentArg0Arg1(String arg0, String arg1) {
    return 'Сравнить родитель $arg0: $arg1';
  }

  @override
  String get gitUiChangedFiles => 'Изменённые файлы';

  @override
  String gitUiAuthorArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'Автор: $arg0 <$arg1> $arg2';
  }

  @override
  String gitUiCommitterArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'Составитель: $arg0 <$arg1> $arg2';
  }

  @override
  String get gitUiShallowPartialBoundaryAParentObjectIsUnavailable =>
      'Граница между поясными и частичными частями: материнский объект недоступен.';

  @override
  String get gitUiParentIsOutsideThisPageOrAShallowBoundary =>
      'Родитель находится за пределами этой страницы или неглубокой границы.';

  @override
  String gitUiParentArg0(String arg0) {
    return 'Родительский коммит $arg0';
  }

  @override
  String get gitUiCommitActions => 'Совершайте действия...';

  @override
  String get gitUiEmptyTree => 'пустое дерево';

  @override
  String get gitUiCreateBranch2 => 'Создать ветку';

  @override
  String get gitUiCreateTag => 'Создать тег';

  @override
  String get gitUiCompareRevisions => 'Сравнить изменения';

  @override
  String get gitUiOpenSnapshot => 'Открыть снимок';

  @override
  String get gitUiRevertCommit => 'Отменить обязательство';

  @override
  String get gitUiInteractiveRebaseAfterThisBoundary =>
      'Интерактивная повторная база после этой границы';

  @override
  String get gitUiResetCurrentBranch => 'Сбросить текущую ветку';

  @override
  String get gitUiGoToCommitReference2 => 'Перейти к обязательству/отсылке';

  @override
  String get gitUiEnterACommitIDOrReferenceToRevealInLog =>
      'Введите идентификатор обязательства или ссылку для разглашения в журнале.';

  @override
  String get gitUiTheRequestedRevisionIsUnavailable =>
      'Испрашиваемый пересмотр отсутствует.';

  @override
  String
  get gitUiRepositoryMetadataIsReadOnlyBranchInspectionAndComparisonRemain =>
      'По-прежнему имеются результаты инспекции и сопоставления в секторах.';

  @override
  String get gitUiWorkingFilesAreUnavailableOrReadOnlyBranchSwitchingAnd =>
      'Рабочие файлы отсутствуют или только считываются.';

  @override
  String get gitUiSearchBranchesAndTags => 'Поиск веток и тегов';

  @override
  String get gitUiNewBranch => 'Новая ветка…';

  @override
  String get gitUiLocalBranches => 'Локальные ветки';

  @override
  String get gitUiRemoteBranches => 'Удалённые ветки';

  @override
  String gitUiTracksArg0(String arg0) {
    return 'Дорожки $arg0';
  }

  @override
  String gitUiCheckedOutAtArg0(String arg0) {
    return 'Проверено в $arg0';
  }

  @override
  String get gitUiRefreshingBranchMetadata => 'Обновление метаданных секторов';

  @override
  String gitUiSwitchToArg0(String arg0) {
    return 'Переключиться на $arg0';
  }

  @override
  String get gitUiOpenOccupiedWorktree => 'Открытое место работы';

  @override
  String get gitUiCreateLocalTrackingBranch =>
      'Создать местный отсек слежения...';

  @override
  String get gitUiCompareToCurrentHEAD => 'Сравнить с текущим HEAD';

  @override
  String get gitUiMergeIntoCurrentBranch => 'Слияние в текущую ветвь...';

  @override
  String get gitUiRename => 'Переименовать...';

  @override
  String get gitUiChangeUpstream => 'Перемены вверх по течению...';

  @override
  String get gitUiDelete => 'Удалить...';

  @override
  String get gitUiDeleteFromRemote => 'Удалить из удаленного...';

  @override
  String gitUiActionsForArg0(String arg0) {
    return 'Меры в отношении $arg0';
  }

  @override
  String get gitUiLocalBranchName => 'Название местного отделения';

  @override
  String gitUiCreateAtArg0TheNewBranchWillBeCheckedOut(String arg0) {
    return 'Создать $arg0. Новый филиал будет выверен.';
  }

  @override
  String gitUiTheLocalBranchWillTrackArg0AndBeCheckedOut(String arg0) {
    return 'Местное отделение отследит $arg0 и будет проверяться.';
  }

  @override
  String get gitUiChooseRemoteForDeletion => 'Выберите удалённое для удаления';

  @override
  String get gitUiDeleteRemoteReference => 'Удалить удаленную ссылку';

  @override
  String gitUiMergeArg0IntoArg1(String arg0, String arg1) {
    return 'Объединить $arg0 в $arg1';
  }

  @override
  String gitUiRenameArg0(String arg0) {
    return 'Переименовать $arg0';
  }

  @override
  String gitUiUpstreamForArg0(String arg0) {
    return 'Вверх по течению для $arg0';
  }

  @override
  String get gitUiNoUpstream => 'Нет upstream';

  @override
  String gitUiDeleteArg0(String arg0) {
    return 'Удалить $arg0?';
  }

  @override
  String gitUiArg0TargetArg1LocalDeletionOnlyAnUnmergedBranchIs(
    String arg0,
    String arg1,
  ) {
    return '$arg0 Целевая задача $arg1 Удаление только на месте. В несрабатываемом ветке отказано.';
  }

  @override
  String get gitUiDelete2 => 'Удалить';

  @override
  String gitUiDeleteUnmergedBranchArg0(String arg0) {
    return 'Удалить незамужную ветвь $arg0?';
  }

  @override
  String gitUiArg0GitReportsThisBranchIsNotFullyMergedExplicitly(String arg0) {
    return '$arg0 Git сообщает, что это подразделение не полностью объединено. Удаление локальной ссылки после изучения его обязательств; удаленные копии остаются неизменными.';
  }

  @override
  String get gitUiDeleteUnmergedLocalBranch =>
      'Удалить не повреждённую местную ветвь';

  @override
  String gitUiDestinationArg0Arg1(String arg0, String arg1) {
    return 'Место назначения: $arg0 · $arg1';
  }

  @override
  String get gitUiSourceBranchOrTag => 'Ветвь источника или метка';

  @override
  String get gitUiMergePolicy => 'Политика объединения';

  @override
  String get gitUiFastForwardWhenPossible =>
      'По возможности, в более короткие сроки';

  @override
  String get gitUiAlwaysCreateAMergeCommit =>
      'Всегда создавать слияние обязательств';

  @override
  String get gitUiFastForwardOnly => 'Только в ускоренном режиме';

  @override
  String get gitUiSquashIntoStagedChanges => 'Сквош в поэтапные изменения';

  @override
  String get gitUiStopBeforeCreatingTheMergeCommit =>
      'Остановитесь, прежде чем создать слияние обязательств';

  @override
  String get gitUiFastForwardIsDisabledSoHEADCannotMoveBeforeReview =>
      'Быстрое продвижение отключено, чтобы HEAD не переместился до проверки.';

  @override
  String get gitUiLeavesStagedChangesForASeparateCommitThisIsNot =>
      'Остав-ления инсценируются для отдельного обязательства; это не непрерывное слияние.';

  @override
  String get gitUiConflictsRemainAvailableInTheSharedResolutionWorkspace =>
      'Конфликты по-прежнему существуют в рабочем пространстве общего разрешения.';

  @override
  String get gitUiAddRemote => 'Добавить пульт...';

  @override
  String gitUiFetchArg0PushArg1(String arg0, String arg1) {
    return 'Завод: $arg0 Туж: $arg1';
  }

  @override
  String get gitUiRemoveRemote => 'Удалить дистанционный...';

  @override
  String get gitUiChangeFetchURL => 'Сменить URL...';

  @override
  String get gitUiAddPushDestination => 'Добавить пункт назначения...';

  @override
  String get gitUiRemovePushDestination => 'Удалить пункт назначения...';

  @override
  String gitUiManageArg0(String arg0) {
    return 'Управление $arg0';
  }

  @override
  String get gitUiRemoteName => 'Удалённое имя';

  @override
  String get gitUiNewRemoteName => 'Новое удалённое имя';

  @override
  String get gitUiRepositoryURLOrLocalSource =>
      'Репозиторский URL или местный источник';

  @override
  String get gitUiEnterTheExactReviewedDestinationToRemove =>
      'Введите точное просмотренное место назначения для удаления.';

  @override
  String get gitUiCredentialsAreSuppliedByConfiguredHelpersOrAPrivatePrompt =>
      'Полномочия предоставляются специально оборудованными помощниками или частными сотрудниками.';

  @override
  String gitUiRemoveRemoteArg0(String arg0) {
    return 'Удалить дистанционный $arg0?';
  }

  @override
  String
  get gitUiRemovesLocalRemoteConfigurationAndTrackingReferencesItDoesNot =>
      'Удаляет локальную дистанционную конфигурацию и ссылки на отслеживание. Он не удаляет хранилище сервера.';

  @override
  String get gitUiRemoveRemote2 => 'Удалить дистанционный';

  @override
  String get gitUiCommitScopeEntireRepository => 'Сфера охвата: все хранилище';

  @override
  String get gitUiCachedTracking => 'Отслеживание в кешах';

  @override
  String get gitUiAmendLastCommit => 'Изменить последний коммит';

  @override
  String get gitUiConfiguredHooksAndSigningAreRespected =>
      'Уважаются настроенные крючки и подписи.';

  @override
  String get gitUiRewritesTheSelectedHEADCommitRemoteTrackingCannotProveIt =>
      'Перезаписывает выбранный коммит HEAD. Отслеживание удалённых веток не доказывает, что он не опубликован.';

  @override
  String get gitUiRepository => 'Репозиторий';

  @override
  String gitUiDetachedArg0(String arg0) {
    return 'Разъединенный $arg0';
  }

  @override
  String get gitUiLog => 'История';

  @override
  String get gitUiRepositoryActions => 'Действия с репозиторием';

  @override
  String gitUiCachedTrackingUpstreamAheadAheadBehindBehind(
    String upstream,
    String ahead,
    String behind,
  ) {
    return 'Кэш отслеживания · $upstream · впереди: $ahead · позади: $behind';
  }

  @override
  String get gitUiBareRepositoryNoWorkingTreeOpenLogToInspectIts =>
      'Хранилище баров - нет рабочего дерева.';

  @override
  String get gitUiReadOnlyRepositoryStagingAndCommitsAreUnavailable =>
      'Только хранилище для чтения: установка и выполнение обязательств отсутствуют.';

  @override
  String get gitUiRepositoryStatusUnavailable => 'Статус хранилища отсутствует';

  @override
  String gitUiAmendRevision(String revision) {
    return 'Изменить $revision';
  }

  @override
  String get gitUiAddSignOffTrailer => 'Добавить строку подтверждения';

  @override
  String get gitUiUseConfiguredSigningPolicy =>
      'Использование правил, регулирующих порядок подписания';

  @override
  String get gitUiCryptographicallySignThisCommit =>
      'Подпишите это обязательство с помощью криптографических данных';

  @override
  String get gitUiDoNotSignThisCommit => 'Не подписывайте это.';

  @override
  String get gitUiRecentCommitMessages =>
      'Последние сообщения об обязательствах...';

  @override
  String get gitUiUseConfiguredCommitTemplate =>
      'Использовать шаблон обязательств...';

  @override
  String get gitUiAuthorIdentityAndConfiguredHooks =>
      'Личность автора и настройки крючков...';

  @override
  String get gitUiDraftMessage => 'Проект сообщения...';

  @override
  String get gitUiCommitOptions => 'Параметры коммита';

  @override
  String gitUiDraftRetainedInMemorySavingItFailedArg0(String arg0) {
    return 'Драфт сохранен в памяти; сохранение не удалось. $arg0';
  }

  @override
  String get gitUiCommitMessage => 'Сообщение коммита';

  @override
  String get gitUiGitOperationInProgress => 'Ведется работа по размещению';

  @override
  String get gitUiCancel => 'Отмена';

  @override
  String get gitUiAmendStaged => 'Внести поправки';

  @override
  String gitUiCommitStagedCount(String count) {
    return 'Создать коммит из индекса ($count)';
  }

  @override
  String get gitUiCommitAndPush => 'Создать коммит и отправить';

  @override
  String get gitUiNoReadableCommitTemplateIsConfigured =>
      'Нет считываемого шаблона обязательств.';

  @override
  String get gitUiCommitIdentityAndHooks => 'Выявление личности и крючки';

  @override
  String get gitUiRecentMessages => 'Последние сообщения';

  @override
  String get gitUiReplaceMessageDraft => 'Заменить проект сообщения?';

  @override
  String get gitUiReplaceTheExistingCommitMessageWithTheSelectedMessage =>
      'Заменить существующее сообщение об обязательстве выбранным сообщением?';

  @override
  String get gitUiReplaceDraft => 'Заменить проект';

  @override
  String gitUiLocalCommitArg0Exists(String arg0) {
    return 'Местные обязательства $arg0 существуют.';
  }

  @override
  String gitUiLocalCommitArg0ExistsReviewLogBeforeAttemptingAnotherCommit(
    String arg0,
  ) {
    return 'Местное обязательство $arg0 существует. Просмотр журнала перед попыткой другого обязательства. Проект сообщения сохранен.';
  }

  @override
  String get gitUiCommitAuthorName => 'Назовите имя автора';

  @override
  String get gitUiCommitAuthorEmail => 'Выполнить электронную почту автора';

  @override
  String get gitUiConfiguredDefault => 'Конфигурация по умолчанию';

  @override
  String get gitUiOpenpgp => 'OpenPGP';

  @override
  String gitUiSigningArg0Arg1(String arg0, String arg1) {
    return 'Подписание: $arg0 · $arg1';
  }

  @override
  String gitUiConfiguredHooksArg0(String arg0) {
    return 'Настройка крючков: $arg0';
  }

  @override
  String get gitUiASignOffTrailerIsAStatementInTheMessage =>
      'Строка подтверждения в сообщении отличается от криптографической подписи. Данные автора сохраняются только в локальной конфигурации репозитория; черновик сохраняется.';

  @override
  String get gitUiSaveRepositoryIdentity => 'Сохранить идентификатор хранилища';

  @override
  String get gitUiStaged => 'В индексе';

  @override
  String get gitUiUntracked => 'Неотслеживаемые';

  @override
  String get gitUiUnstaged => 'Вне индекса';

  @override
  String get gitUiConflicts => 'Конфликты';

  @override
  String get gitUiNoChanges => 'Нет изменений';

  @override
  String get gitUiRepositoryChangeTree => 'Хранилище меняет дерево';

  @override
  String get gitUiChanges => 'Изменения';

  @override
  String gitUiGroupCount(String group, String count) {
    return '$group ($count)';
  }

  @override
  String get gitUiExpand => 'Расширить';

  @override
  String get gitUiCollapse => 'Свернуть';

  @override
  String get gitUiUnstageFile => 'Убрать файл из индекса';

  @override
  String get gitUiStageFile => 'Добавить файл в индекс';

  @override
  String get gitUiExpandGroup => 'Расширить группу';

  @override
  String get gitUiCollapseGroup => 'Группа &lt; &lt; Слома &gt; &gt;';

  @override
  String get gitUiReviewDifference => 'Разница в результатах обзора';

  @override
  String get gitUiUnstageSelectedFiles => 'Убрать выбранные файлы из индекса';

  @override
  String get gitUiStageSelectedFiles => 'Добавить выбранные файлы в индекс';

  @override
  String get gitUiFileHistoryAndBlame => 'Файл истории и вины...';

  @override
  String get gitUiDeleteUntrackedFile => 'Удалить неотслеженный файл...';

  @override
  String get gitUiDiscardUnstagedChange => 'Отменить изменения...';

  @override
  String get gitUiFileHistory => 'История файла';

  @override
  String gitUiDiscardUnstagedArg0(String arg0) {
    return 'Отключить $arg0?';
  }

  @override
  String gitUiArg0BytesArg1ReplacesWorkingContentWithTheIndexOr(
    String arg0,
    String arg1,
  ) {
    return '$arg0 bytes · $arg1 заменяет рабочее содержание индексом или удаляет этот неотслеживаемый файл. Удалённое содержание сохранено. Незапасные документы должны быть рассмотрены сначала.';
  }

  @override
  String get gitUiDeleteUntrackedFile2 => 'Удалить неотслеженный файл';

  @override
  String get gitUiDiscardWorkingChange =>
      'Отключить изменения в рабочем состоянии';

  @override
  String gitUiDeleteREMOTEReferenceArg0(String arg0) {
    return 'Исключить ссылку на НРЖО $arg0';
  }

  @override
  String get gitUiThisRemovesTheReferenceOnEveryActualPushDestinationListed =>
      'Это устраняет ссылку на каждый фактический пункт назначения, указанный ниже.';

  @override
  String get gitUiReferenceDoesNotExist => 'ссылки не существует';

  @override
  String gitUiArg0ExpectedTipArg1(String arg0, String arg1) {
    return 'Ожидаемое наконечник $arg0: $arg1';
  }

  @override
  String get gitUiRemoteDeletionCompleted =>
      'Удаление на расстоянии завершено.';

  @override
  String gitUiDeleteArg0FromTheRemote(String arg0) {
    return 'Удалить $arg0 из пульта?';
  }

  @override
  String get gitUiTheExactDestinationTipsShownAboveWillBeRemovedAny =>
      'Точные наконечники места назначения, указанные выше, будут удалены.';

  @override
  String get gitUiReviewAndDeleteFromRemote =>
      'Просмотреть и удалить из удаленного...';

  @override
  String get gitUiDestinationReference => 'Ссылка на назначение';

  @override
  String get gitUiReviewDestinations => 'Просмотреть пункты назначения';

  @override
  String get gitUiNewRemoteBranch => 'новая удалённая ветвь';

  @override
  String gitUiArg0Arg1ExpectedArg2(String arg0, String arg1, String arg2) {
    return '$arg0\n$arg1 · ожидается: $arg2';
  }

  @override
  String get gitUiADestinationHasCommitsThatAreUnavailableLocallyFetchThat =>
      'Привезите, чтобы проверить пункт назначения перед тем, как проверить историю ухода.';

  @override
  String get gitUiFetchReviewedDestination => 'Проверенный пункт назначения';

  @override
  String get gitUiChooseADestinationAndReviewTheOutgoingCommits =>
      'Выберите пункт назначения и проверьте исходящие обязательства.';

  @override
  String get gitUiNoOutgoingCommits => 'Ни один выход не совершает';

  @override
  String get gitUiSelectAnOutgoingCommit => 'Выбрать исходящее обязательство';

  @override
  String get gitUiLoadMoreOutgoingCommits => 'Загрузить больше исходящих';

  @override
  String get gitUiSetThisDestinationAsUpstream =>
      'Установить это место назначения как вверх';

  @override
  String get gitUiChooseExactTagsToPublish =>
      'Выбрать точные метки для публикации';

  @override
  String get gitUiTagsNone => 'Метки: нет';

  @override
  String gitUiTagsArg0Selected(String arg0) {
    return 'Метки: $arg0 выбраны';
  }

  @override
  String gitUiPublishExactlyArg0(String arg0) {
    return 'Точно опубликовать: $arg0';
  }

  @override
  String get gitUiPushCompletedTheLocalCommitRemainsAvailableInLog =>
      'Местные обязательства по-прежнему доступны в журнале.';

  @override
  String get gitUiForceRequiresTheExactDestinationTipsShownInThisReview =>
      'Принудительная отправка требует точного совпадения вершин целевых ссылок с показанными при проверке.';

  @override
  String get gitUiForceWithReviewedLease => 'Сила с арендованной арендой...';

  @override
  String get gitUiPush => 'Отправить';

  @override
  String get gitUiForcePushWithReviewedLeases =>
      'Противостояние с пересмотром договоров аренды?';

  @override
  String gitUiRewriteArg0OnlyIfEveryRemoteDestinationStillHasThe(String arg0) {
    return 'Переписать $arg0 только в том случае, если в каждом удаленном пункте все еще есть точный наконечник, указанный выше.\n';
  }

  @override
  String get gitUiOtherPeopleMayAlreadyUseThisHistoryABackgroundFetch =>
      'Другие пользователи уже могут использовать эту историю. Фоновое получение не обновит это условие безопасной перезаписи.';

  @override
  String get gitUiForceWithLease => 'Сила с арендой';

  @override
  String
  get gitUiTheRemoteOutcomeIsUncertainReviewDestinationsAgainBeforeAnother =>
      'Удалённый результат неопределен. Проверьте пункты назначения еще раз перед очередным нажатием.';

  @override
  String gitUiParentArg0Arg1(String arg0, String arg1) {
    return 'Родитель $arg0 · $arg1';
  }

  @override
  String get gitUiRemoteToFetch => 'Удалённо для получения';

  @override
  String get gitUiPruneDeletedRemoteTrackingBranches =>
      'Удалённые отсеки дистанционного слежения';

  @override
  String
  get gitUiFetchUpdatesRemoteTrackingInformationWithoutReplacingWorkingFiles =>
      'Приобретать обновленную информацию для дистанционного отслеживания без замены рабочих файлов.';

  @override
  String get gitUiFetch => 'Получить';

  @override
  String get gitUiSourceRemote => 'Источник удален';

  @override
  String get gitUiSourceBranch => 'Сектор источника';

  @override
  String get gitUiReviewedStrategy => 'Рассмотренная стратегия';

  @override
  String get gitUiMerge => 'Слить';

  @override
  String get gitUiRebase => 'Перебазировать';

  @override
  String get gitUiStopIfTheDestinationCannotFastForwardNeverMergeOr =>
      'Остановитесь, если пункт назначения не может ускориться; никогда не слияйтесь или не перебазируйтесь.';

  @override
  String get gitUiMergeWithAMergeCommitIncludingWhenFastForwardIs =>
      'Объединить с объединением обязательств, в том числе когда возможно быстрое продвижение вперед.';

  @override
  String get gitUiMergeAllowFastForwardWhenPossible =>
      'Объединиться; по возможности можно быстро двигаться вперед.';

  @override
  String get gitUiRebaseLocalHistoryWhilePreservingLocalMergeCommits =>
      'Перебазирование местной истории при сохранении местного слияния является обязательством.';

  @override
  String get gitUiRebaseLocalCommitsAsALinearHistory =>
      'Перебазирование местного значения является линейной историей.';

  @override
  String get gitUiGitIsConfiguredForInteractiveRebaseSelectAPullStrategy =>
      'Git настроена на интерактивную ребазу. Выберите стратегию вытяжки прямо здесь, или принесите и откройте Rebase... для обзора плана.';

  @override
  String get gitUiUseReviewedOrdinaryRebaseForThisPull =>
      'Использование просмотра обычной ребазы для этого тянука';

  @override
  String get gitUiOptions => 'Параметры';

  @override
  String get gitUiAlwaysCreateAMergeCommitNoFastForward =>
      'Всегда создавай слияние обязательств (не быстро)';

  @override
  String get gitUiPreserveLocalMergeCommits => 'Запасить местное слияние';

  @override
  String get gitUiLocalChangesMayPreventPullReviewCommitThemOrExplicitly =>
      'Местные изменения могут предотвратить их использование.';

  @override
  String get gitUiStashes => 'Припрятанные изменения';

  @override
  String get gitUiCreateOrReviewStash => 'Создать или пересмотреть тайник...';

  @override
  String get gitUiPullWithSelectedStrategy => 'Выбрать выбранную стратегию';

  @override
  String get gitUiRepositoryURLOrLocalGitSource =>
      'Репозиторский URL или местный источник Git';

  @override
  String get gitUiHttpsSSHOrLocalPath => 'HTTPS, SSH, или местный путь';

  @override
  String get gitUiFolderToInitialize => 'Папка для инициализации';

  @override
  String get gitUiFinalCloneDestination => 'Конечный пункт назначения клонов';

  @override
  String get gitUiChoose => 'Выбрать...';

  @override
  String get gitUiCreatesGitMetadataOnlyExistingFilesAreNotStagedOr =>
      'Создать только метаданные Git. Существующие файлы не являются инсценированными или не имеют под собой никаких обязательств.';

  @override
  String get gitUiTheFinalDestinationMustBeAbsentOrEmptyExistingUser =>
      'Конечная папка должна отсутствовать или быть пустой. Существующие пользовательские данные никогда не перезаписываются.';

  @override
  String get gitUiInitialBranchBlankUsesEffectiveGitPolicy =>
      'Первичная ветвь - пустое использование эффективной политики';

  @override
  String get gitUiSelectedBranchOptional =>
      'Отдельные отделения: факультативные';

  @override
  String get gitUiExplicitlyInitializeUpdateSubmodulesRecursively =>
      'Прямо инициализировать/ обновлять субмодулы рекурсивно';

  @override
  String get gitUiPreparingGitOperation => 'Подготовка операции Git...';

  @override
  String get gitUiThisAttemptCreated => 'Эта попытка';

  @override
  String get gitUiTheDestinationExistedBeforeThisAttempt =>
      'Место назначения существовало до этой попытки:';

  @override
  String get gitUiTheDirectoryRemainsForInspectionReviewItBeforeAnotherClone =>
      'Каталог остается для проверки. Проверьте его перед очередной попыткой клонов.';

  @override
  String get gitUiNoDestinationDirectoryRemains =>
      'Ни одного каталога назначения не осталось.';

  @override
  String get gitUiCancelProcess => 'Процесс отмены';

  @override
  String get gitUiInitialize => 'Инициализировать';

  @override
  String get gitUiClone => 'Клонировать';

  @override
  String get gitUiChooseNewBase => 'Выбрать новую базу';

  @override
  String get gitUiChooseUpstreamBoundary => 'Выбрать границу upstream';

  @override
  String get gitUiNewBase => 'Новая база';

  @override
  String get gitUiUpstreamBoundaryExcluded => 'Граница upstream · исключена';

  @override
  String get gitUiSameAsUpstreamBoundary => 'Совпадает с границей upstream';

  @override
  String get gitUiChooseBranchTagOrCommit => 'Выбрать ветку, тег или коммит…';

  @override
  String get gitUiUseUpstreamAsNewBase =>
      'Использование в верхнем течении в качестве новой базы';

  @override
  String get gitUiChooseAValidBranchTagOrCommitFromLog =>
      'Выберите действительный ветвь, метку или обязательство из журнала.';

  @override
  String get gitUiTheFirstRetainedCommitInABranchBlockCannotSquash =>
      'Первый сохранённый коммит блока ветки не может использовать squash или fixup: перед ним нет целевого коммита.';

  @override
  String gitUiBranchBlockArg0(String arg0) {
    return 'Блок $arg0\n';
  }

  @override
  String get gitUiRewordWillRequestANewMessage =>
      '[Реформа потребует нового сообщения]\n';

  @override
  String get gitUiPlannedCommitMessages =>
      'Запланированные сообщения об обязательствах';

  @override
  String
  get gitUiOriginalCombinedMessagePreviewGitRequestsTheFinalRewordSquash =>
      'Оригинальные/комбинированные сообщения - Гит запрашивает окончательные переформулированные/ сквошные сообщения';

  @override
  String gitUiResultArg0Arg1(String arg0, String arg1) {
    return 'Результат $arg0 $arg1';
  }

  @override
  String gitUiCurrentBranchBranch(String branch) {
    return 'Текущая ветка: $branch';
  }

  @override
  String get gitUiDetachedHEAD2 => 'Отсоединённый HEAD';

  @override
  String
  get gitUiRebaseRewritesCommitIdentitiesRemoteTrackingInformationCannotProveHistory =>
      'Перебазирование изменяет идентификаторы коммитов. Данные отслеживания удалённых веток не доказывают, что история никогда не публиковалась.';

  @override
  String get gitUiIncludeRootCommits => 'Включить корневые коммиты';

  @override
  String get gitUiMergeCommits => 'Объединение';

  @override
  String get gitUiFlattenHistory => 'Сделать историю линейной';

  @override
  String get gitUiPreserveBranchStructure => 'Сохранить структуру веток';

  @override
  String get gitUiAutosquash => 'Автообъединение';

  @override
  String get gitUiPrepareGitPlan => 'Подготовить план Git';

  @override
  String gitUiCommitsToReplayCount(String count) {
    return 'Коммиты для повторного применения: $count';
  }

  @override
  String get gitUiIncludesAllRootCommitsReachableFromThisBranch =>
      'Включает все корни, которые могут быть получены из этого филиала.';

  @override
  String gitUiCommitsAfterBoundaryWillBeReplayedOntoBaseTheBoundary(
    String boundary,
    String base,
  ) {
    return 'Коммиты после $boundary будут повторно применены поверх $base; сам граничный коммит исключён.';
  }

  @override
  String get gitUiRoot => 'Корень';

  @override
  String get gitUiGitBranchLabelResetMergeStructure =>
      'Грузовое отделение/маркировка/перезагрузка/слияние';

  @override
  String get gitUiChooseAnExplicitOldBoundaryOrRootModeThenPrepare =>
      'Выберите четкую старую границу или режим корня, затем подготовьте план.';

  @override
  String get gitUiMoveUp => 'Вверх';

  @override
  String get gitUiMoveDown => 'Вниз';

  @override
  String get gitUiResetPlan => 'Сбросить план';

  @override
  String gitUiBranchBlockArg02(String arg0) {
    return ' · Блок $arg0';
  }

  @override
  String get gitUiSelectACommitForDetailsAndChangedFiles =>
      'Выбрать загрузку для деталей и изменить файлы';

  @override
  String get gitUiPreviewCombinedCommitMessages =>
      'Обобщение сообщений об обязательствах...';

  @override
  String get gitUiAltMovesTheSelectedCommitUnrelatedBranchReferencesWillNot =>
      'Alt+__/ ___ переносит выбранное место. Не связанные с этим ссылки на филиалы не будут обновляться автоматически.';

  @override
  String get gitUiCancelPlan => 'План отмены';

  @override
  String get gitUiStartReviewedRebase => 'Начать проверенное перебазирование?';

  @override
  String gitUiRewriteArg0PlannedCommitsOnArg1DroppedCommitsRemainVisibly(
    String arg0,
    String arg1,
  ) {
    return 'Перезаписи $arg0 запланированы на $arg1. Отброшенные обязательства остаются в этом плане видимыми пока вы не начнете.';
  }

  @override
  String get gitUiStartRebase => 'Начать перебазирование';

  @override
  String get gitUiNoContinuingGitOperation => 'Непрерывная операция Git';

  @override
  String get gitUiStoppedForEditingAmend =>
      ' · остановилась для редактирования/изменения';

  @override
  String get gitUiTheseAreUnmergedIndexEntriesPossiblyFromAStashApplication =>
      'Это незаполненные данные индексации, возможно, из приложения. У Git нет ни продолжения, ни отключения команды.';

  @override
  String get gitUiEditTheWorkingFilesStageAndAmendTheCurrentCommit =>
      'Отредактировать рабочие файлы, сцену и изменить текущие обязательства, а затем продолжить эту ребазу.';

  @override
  String gitUiArg0Arg1UnmergedStagesArg2(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return '$arg0$arg1 · неслитые стадии индекса $arg2';
  }

  @override
  String get gitUiTheIndexHasNoUnresolvedEntries =>
      'Индекс не содержит неурегулированных позиций.';

  @override
  String get gitUiKeepTheCurrentCommitAsAnEmptyCommit =>
      'Сохранять текущее обязательство как пустое обязательство';

  @override
  String get gitUiTheRealIndexHasNoStagedChangesCreateAnExplicit =>
      'Реальный индекс не имеет инсценированных изменений. Создайте явно пустое обязательство, затем продолжайте секвенирование, если он остается активным.';

  @override
  String get gitUiKeepEmptyCommit => 'Оставьте пустые обязательства...';

  @override
  String get gitUiGitWillTryToReturnToTheOperationSStarting =>
      'Git попытается вернуться к началу операции. Восстановление ранее существовавших изменений вне индекса, неотслеживаемых и несохранённых данных не гарантируется.';

  @override
  String get gitUiSkipTheCurrentCommitAndContinueWithTheNextPlanned =>
      'Пропустите текущее обязательство и продолжайте следующее запланированное обязательство.';

  @override
  String
  get gitUiForgetThisOperationSBookkeepingWhileRetainingTheCurrentFiles =>
      'Забудь об этой операции, но при этом сохраняй текущие файлы и индекс.';

  @override
  String gitUiContinueArg0(String arg0) {
    return 'Продолжение $arg0';
  }

  @override
  String get gitUiReloadConflictVersions => 'Перезагрузить конфликтные версии?';

  @override
  String get gitUiReplaceTheUnsavedResultDraftWithTheCurrentWorkingFile =>
      'Заменить неосохранённый проект результата текущим рабочим файлом. Сохранить рабочее содержание.';

  @override
  String get gitUiLoadingConflictVersions => 'Загрузка версий конфликта...';

  @override
  String get gitUiLoadingConflict => 'Загрузка конфликта';

  @override
  String get gitUiBaseLeft => 'База · слева';

  @override
  String get gitUiBaseRight => 'Базовая Δ правая';

  @override
  String get gitUiNoBaseEntryForThisConflict => 'Нет базы для этого конфликта';

  @override
  String get gitUiAcceptEntireLeftFile => 'Принимать все левое дело...';

  @override
  String get gitUiAcceptEntireRightFile => 'Принять весь правый файл…';

  @override
  String get gitUiPreviousConflictRegion => 'Регион предыдущего конфликта';

  @override
  String get gitUiNextConflictRegion => 'Следующий конфликтный регион';

  @override
  String get gitUiManualResolution => 'Разрешение вручную';

  @override
  String gitUiRegionArg0Arg1Arg2Reviewed(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return 'Обследованный район $arg0/$arg1 · $arg2';
  }

  @override
  String
  get gitUiSourceAlignmentExceededTheTextComparisonLimitSourcePanesRemain =>
      'Согласование источников превысило предельный показатель для сопоставления текстов; для ручного обзора по-прежнему имеются исходные образцы.';

  @override
  String get gitUiAcceptLeftRegion => 'Принимать левый регион';

  @override
  String get gitUiAcceptRightRegion => 'Прими правильный регион';

  @override
  String get gitUiKeepManualResultForRegion =>
      'Сохранение результатов вручную для региона';

  @override
  String get gitUiApplyGitSNonConflictingChanges =>
      'Применить неконфликтные изменения Git/s?';

  @override
  String get gitUiReplaceTheCurrentResultDraftWithGitSMergePreview =>
      'Заменить текущий проект результата на Git. Это удаляет неосохранённые ручные изменения результатов; рабочий файл остается неизменным до Сохранить.';

  @override
  String get gitUiUseMergePreview => 'Использовать просмотр слияния';

  @override
  String get gitUiApplyNonConflictingChanges =>
      'Применить неконфликтные изменения...';

  @override
  String get gitUiLeftSource => 'Левый источник';

  @override
  String get gitUiResult => 'Результат';

  @override
  String get gitUiRightSource => 'Правый источник';

  @override
  String get gitUiStage2 => 'Этап 2';

  @override
  String get gitUiStage3 => 'Этап 3';

  @override
  String
  get gitUiConflictVersionsAreUnavailableRefreshToReviewTheirCurrentState =>
      'Версии конфликтов отсутствуют. Обновить их текущее состояние.';

  @override
  String get gitUiResultSavedToDiskTheIndexStillDeterminesWhetherThis =>
      'Результат сохранен на диске. Индекс все еще определяет, урегулируется ли этот файл.';

  @override
  String get gitUiSaveResultDraft => 'Сохранить черновик результата';

  @override
  String get gitUiApplyResultAndStageResolution =>
      'Применить результат и добавить разрешение в индекс';

  @override
  String get gitUiResultEditableUTF8WorkingContent =>
      'Результат: редактироваемое рабочее содержание UTF-8';

  @override
  String get gitUiEditableConflictResult =>
      'Результат корректируемого конфликта';

  @override
  String gitUiLeftArg0Arg1RightArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'Слева: $arg0 · $arg1\nСправа: $arg2 · $arg3';
  }

  @override
  String get gitUiChooseContentDeletionOrASubmoduleCommitExplicitlyNoBinary =>
      'Выбрать содержание, удалить или подмодули взять на себя явное обязательство. Никаких двоичных данных не декодируется в качестве отредактируемого текста.';

  @override
  String get gitUiUseEntireLeftContent => 'Использовать весь левый контент...';

  @override
  String get gitUiUseEntireRightContent =>
      'Использовать всё правое содержимое…';

  @override
  String get gitUiDeleteThisPath => 'Удалить этот путь...';

  @override
  String get gitUiResolvedSubmoduleCommit =>
      'Решение по субмодулю обязательств';

  @override
  String get gitUiStageThisExactGitlinkInTheParentThisDoesNot =>
      'Сцена этой точной связи в родительнице. Это не проверяет и не выполняет подмодули.';

  @override
  String get gitUiSetResolvedGitlink => 'Установить решённую гитлинку...';

  @override
  String gitUiBaseStageArg0(String arg0) {
    return 'Базовый этап $arg0';
  }

  @override
  String get gitUiTheResultWasEditedKeepTheManualResultOrSelect =>
      'Результат был отредактирован. Держите результат вручную или выберите другой область без изменений.';

  @override
  String gitUiApplyArg0Resolution(String arg0) {
    return 'Применить разрешение «$arg0»?';
  }

  @override
  String get gitUiStageTheChosenGitlinkCommitInTheParentTheSubmodule =>
      'Сцена выбранной гитлинке заключается в родительнице. Проверка подмодуля и его файлы не заменяются.';

  @override
  String gitUiReplacesTheEntireWorkingPathArg0AndStagesTheDecision(
    String arg0,
  ) {
    return 'Заменяет весь рабочий путь $arg0 и обеспечивает стадию принятия решения.';
  }

  @override
  String get gitUiApplyEntireFileDecision => 'Применить решение по всему файлу';

  @override
  String get gitUiStageThisConflictResolution =>
      'Сценарий урегулирования конфликта?';

  @override
  String gitUiUseTheEntireEditedResultAsArg0GitRecordsThe(
    String arg0,
    String arg1,
  ) {
    return 'Используйте весь отредактированный результат как $arg0. Git регистрирует путь, который был решен, когда он был сфабрикован. Просмотрите все намечаемое содержание сначала. $arg1';
  }

  @override
  String get gitUiApplyAndStage => 'Применить и добавить в индекс';

  @override
  String get gitUiReviewResultTextFormatChanges =>
      'Обзор изменений в формате текста результата';

  @override
  String get gitUiSaveReviewedResult => 'Сохранить рассмотренный результат';

  @override
  String
  get gitUiNativeGitTableAccessibilityIsUnavailableRetryAfterReconnectingThe =>
      'Доступность таблицы местных гит-карт отсутствует.';

  @override
  String get gitUiSans => 'Саны';

  @override
  String get gitUiSelect => 'Выбрать';

  @override
  String get gitUiContextMenu => 'Контекстовое меню';

  @override
  String get gitUiCopyText => 'Копировать текст';

  @override
  String get gitUiLoadingRow => 'Строка загрузки';

  @override
  String get gitUiRetry => 'Повторить';

  @override
  String get gitUiGitMessage => 'Сообщение Git';

  @override
  String get gitUiCancelPrompt => 'Отменить';

  @override
  String get gitUiUseMessageAndContinue =>
      'Использовать сообщение и продолжить';

  @override
  String get gitUiRespondPrivately => 'Отвечайте в частном порядке';

  @override
  String gitUiViewPreferencesCouldNotBeSavedArg0(String arg0) {
    return 'Предпочтения просмотра не могут быть сохранены: $arg0';
  }

  @override
  String gitUiCommitDraftStorageArg0(String arg0) {
    return 'Составить проект хранения: $arg0';
  }

  @override
  String gitUiViewPreferencesCouldNotBeReadArg0(String arg0) {
    return 'Предпочтения просмотра не могли быть зачитаны: $arg0';
  }

  @override
  String gitUiCommitDraftWasRetainedInMemoryButCouldNotBe(String arg0) {
    return 'Проект обязательства был сохранен в памяти, но не мог быть сохранен: $arg0';
  }

  @override
  String get gitUiTheReviewedRepositoryIsReadOnlyForThisOperationHistory =>
      'Для этой операции просмотренное хранилище является только читаемым.';

  @override
  String gitUiGitReturnedArg0TheApplicationCouldNotRefreshItsDocuments(
    String arg0,
    String arg1,
  ) {
    return 'Git возвратил $arg0. Приложение не смогло обновить свои документы: $arg1';
  }

  @override
  String get gitUiSelectCommitInLog => 'Выбрать коммит в истории…';

  @override
  String get gitUiCurrentBranch => 'Текущая ветка';

  @override
  String get gitUiNoMatchingBranchesOrTagsSelectACommitInLog =>
      'Нет совпадающих ветвей или меток. Выберите вахту в журнале.';

  @override
  String get gitUiBranches => 'Ветки';

  @override
  String get gitUiPushCommits => 'Отправить коммиты';

  @override
  String gitUiPullIntoArg0(String arg0) {
    return 'Привяжите к $arg0';
  }

  @override
  String gitUiResolveArg0(String arg0) {
    return 'Постановить $arg0';
  }

  @override
  String get gitUiCurrentOperation => 'Текущее функционирование';

  @override
  String get gitUiRebaseCommits => 'Перебазировать коммиты';

  @override
  String get gitUiFetch2 => 'Получить…';

  @override
  String get gitUiPull => 'Получить и интегрировать…';

  @override
  String get gitUiPush2 => 'Отправить…';

  @override
  String get gitUiBranches2 => 'Ветки…';

  @override
  String get gitUiManageRemotes => 'Управление удалёнными репозиториями…';

  @override
  String gitUiMergeIntoArg0(String arg0) {
    return 'Объединить в $arg0...';
  }

  @override
  String get gitUiRebase2 => 'Перебазировать…';

  @override
  String get gitUiConflictsAndCurrentOperation =>
      'Конфликты и текущая операция...';

  @override
  String get gitUiStashes2 => 'Припрятанные изменения…';

  @override
  String get gitUiWorktrees => 'Рабочие деревья…';

  @override
  String get gitUiSubmodules => 'Подмодули…';

  @override
  String get gitUiReflogAndRecovery => 'Reflog и восстановление…';

  @override
  String get gitUiCloneRepository => 'Клонировать репозиторий…';

  @override
  String get gitUiRevokeRepositoryTrust => 'Отозвать доверие к репозиторию';

  @override
  String get gitUiWaitingForRepositoryStatus => 'Ожидание статуса хранилища';

  @override
  String get gitUiRepositoryStatusUnavailableRefresh =>
      'Статус хранилища отсутствует; обновление';

  @override
  String get gitUiManageRemotes2 => 'Управление удалёнными репозиториями';

  @override
  String gitUiMergeIntoArg02(String arg0) {
    return 'Объединить в $arg0';
  }

  @override
  String get gitUiWorktrees2 => 'Рабочие деревья';

  @override
  String get gitUiSubmodules2 => 'Подмодули';

  @override
  String get gitUiReflogAndRecovery2 => 'Reflog и восстановление';

  @override
  String gitUiCloneRepositoryArg0(String arg0) {
    return 'Клоновое хранилище · $arg0';
  }

  @override
  String get gitUiApply => 'Применить';

  @override
  String get gitUiResizeGitPanes => 'Переоценить Git-стеклянные стекла';

  @override
  String gitUiArg0Percent(String arg0) {
    return '$arg0%';
  }

  @override
  String gitUiExitStatusStatus(String status) {
    return 'Состояние выхода: $status';
  }

  @override
  String get gitUiRepositoryChangedRefreshAndReviewBeforeTryingAgain =>
      'Репозитория изменилась, перед тем как попытаться снова, обновите и проанализируйте.';

  @override
  String get gitUiAnotherOperationHoldsTheRepositoryOrIndexLockWaitThen =>
      'В другой операции хранится хранилище или указательный замок.';

  @override
  String get gitUiRepositoryTrustIsRequiredForThisOperation =>
      'Для этой операции требуется репозиторское доверие.';

  @override
  String get gitUiTheGitServiceDisconnectedReconnectAndReconcileTheRepository =>
      'Служба Git отключилась, подключайся и приведи в порядок хранилище.';

  @override
  String
  get gitUiTheInstalledGitExecutableCannotSupportThisOperationReviewIts =>
      'Установка системы Git не может обеспечить выполнение этой операции.';

  @override
  String get gitUiThisRepositoryIsReadOnlyForTheRequestedOperationReview =>
      'Это хранилище зачитывается только для запрашиваемой операции.';

  @override
  String
  get gitUiTheOperationNeedsReconciliationReviewTheResultingRepositoryOrRemote =>
      'Операция нуждается в сверке. Проверьте полученное хранилище или удаленное состояние, прежде чем повторять его.';

  @override
  String get gitUiGitAuthenticationFailedReviewTheCredentialHelperOrUnlockThe =>
      'Ошибка идентификации Git. Проверьте аттестованный помощник или откройте выбранный ключ.';

  @override
  String get gitUiSshHostVerificationFailedReviewTheHostIdentityThroughYour =>
      'Проверка SSH не прошла. Проверьте личность носителя с помощью ваших спланированных инструментов SSH.';

  @override
  String get gitUiCommitSigningFailedOrWasCancelledReviewTheSigningKey =>
      'Подписать не удалось или было отменено. Проверьте ключ подписи, агент и спланированный инструмент подписи.';

  @override
  String get gitUiSetARepositoryAuthorNameAndEmailThenReturnTo =>
      'Укажите имя автора и электронную почту, а затем вернитесь к сохраненному проекту сообщения.';

  @override
  String get gitUiGitRejectedTheReviewedUpdateRefreshAndReviewTheActual =>
      'Гит отклонил просмотр обновления. Обновить и пересмотреть фактическое место назначения, прежде чем попытаться снова.';

  @override
  String get gitUiWorkingOrStagedChangesPreventThisOperationReviewCommitOr =>
      'Проверьте, сделайте или спрячьте прямо.';

  @override
  String get gitUiARequiredGitObjectIsUnavailableReviewShallowOrPartial =>
      'Недоступен требуемый объект Git. Просмотреть неглубокие или частичные границы репозитория и получить его, если это необходимо.';

  @override
  String gitUiGitOperationFailedArg0(String arg0) {
    return 'Ошибка операции: $arg0';
  }

  @override
  String get gitUiDiagnostics => 'Диагностика';

  @override
  String get gitUiAuthorizeGitInspection => 'Разрешить проверку Гита...';

  @override
  String get gitUiCopyDiagnostics => 'Копировать диагностику';

  @override
  String get gitUiActions => 'Действия';

  @override
  String gitUiBranchAtArg0(String arg0) {
    return 'Отделение в $arg0';
  }

  @override
  String get gitUiCreatesALocalBranchWithoutCheckingItOut =>
      'Создаёт местный филиал, не проверяя его.';

  @override
  String gitUiTagArg0(String arg0) {
    return 'Метка $arg0';
  }

  @override
  String gitUiReadOnlySnapshotArg0(String arg0) {
    return 'Только для чтения снимок · $arg0';
  }

  @override
  String get gitUiCherryPickCommits => 'Перенести коммиты через cherry-pick';

  @override
  String get gitUiRevertCommits => 'Отменить';

  @override
  String get gitUiCompareToFullRevisionID =>
      'Сравнить с полным редактированием ID';

  @override
  String gitUiTreeComparisonDirectionArg0TheRevisionEnteredHere(String arg0) {
    return 'Направление сопоставления деревьев: $arg0 ¶ введённая здесь редакция.';
  }

  @override
  String get gitUiEnterAFullValidObjectID =>
      'Введите полный действительный идентификатор объекта.';

  @override
  String gitUiArg0Arg1TreeComparison(String arg0, String arg1) {
    return '$arg0 ≥ $arg1 · сопоставление деревьев';
  }

  @override
  String gitUiResetArg0ToArg1(String arg0, String arg1) {
    return 'Переключить $arg0 на $arg1';
  }

  @override
  String
  get gitUiMovesHEADCurrentBranchReflogDoesNotRecoverArbitraryUntracked =>
      'Перемещает HEAD/текущую ветку. Reflog не восстанавливает произвольное неотслеживаемое или несохранённое содержимое.';

  @override
  String get gitUiMoveHEADKeepIndexAndWorkingFiles =>
      'Переместить HEAD; сохранить индекс и рабочие файлы.';

  @override
  String get gitUiMoveHEADAndReplaceIndexKeepWorkingFiles =>
      'Переместить HEAD и заменить индекс; сохранить рабочие файлы.';

  @override
  String
  get gitUiReplaceHEADIndexAndTrackedWorkingFilesMayOverwriteObstructing =>
      'Заменить HEAD, индекс и отслеживаемые рабочие файлы; мешающие неотслеживаемые файлы могут быть перезаписаны.';

  @override
  String get gitUiReplaceHEADIndexAndEligibleFilesRefuseIfLocalChanges =>
      'Заменить HEAD, индекс и подходящие файлы; отказаться, если будут потеряны локальные изменения.';

  @override
  String gitUiResetWithArg0(String arg0) {
    return 'Перезагрузить с $arg0?';
  }

  @override
  String gitUiArg0Arg1ReviewTheSelectedModeSEffectsBeforeApplying(
    String arg0,
    String arg1,
  ) {
    return '$arg0 β $arg1 перед подачей заявки просмотрите выбранный режим .';
  }

  @override
  String gitUiResetArg0(String arg0) {
    return 'Перезагрузить $arg0';
  }

  @override
  String gitUiTargetArg0(String arg0) {
    return 'Целевой показатель $arg0';
  }

  @override
  String get gitUiTagName => 'Имя тега';

  @override
  String get gitUiAnnotatedTag => 'Аннотированный тег';

  @override
  String get gitUiCryptographicSigning => 'Криптографическая подпись';

  @override
  String get gitUiConfiguredPolicy => 'Структурированная политика';

  @override
  String get gitUiSignThisTag => 'Подпиши эту табличку.';

  @override
  String get gitUiDoNotSign => 'Не подписывать';

  @override
  String get gitUiTagMessage => 'Сообщение с метками';

  @override
  String get gitUiCreatesTheTagLocallyPublishSelectedTagsExplicitlyInPush =>
      'Создаёт метку на месте. Опубликует выбранные метки прямо в просмотре Push.';

  @override
  String gitUiCompleteTreesArg0Arg1(String arg0, String arg1) {
    return 'Полные деревья: $arg0 ≥ $arg1';
  }

  @override
  String get gitUiNextChangedFilePage => 'Следующая переименованная страница';

  @override
  String get gitUiReadOnlyRepositorySnapshotOpeningAFileNeverChecksOut =>
      'Вскрыть файл никогда не проверяет этот пересмотр.';

  @override
  String get gitUiOpenReadOnlyVersion => 'Открытая версия только для чтения';

  @override
  String get gitUiRestoreThisPathWaitingForRepositoryStatus =>
      'Восстановить этот путь... · Ожидание статуса хранилища';

  @override
  String get gitUiRestoreThisPath => 'Восстановите этот путь...';

  @override
  String gitUiHistoryArg0(String arg0) {
    return 'История · $arg0';
  }

  @override
  String gitUiRestoreArg0(String arg0) {
    return 'Восстановить $arg0?';
  }

  @override
  String gitUiReplaceThisWorkingPathWithRevisionArg0ExistingStagedContent(
    String arg0,
  ) {
    return 'Заменить этот рабочий путь на пересмотр $arg0. Существующее поэтапное содержание сохраняется.';
  }

  @override
  String get gitUiRestoreWorkingFile => 'Восстановить рабочий файл';

  @override
  String gitUiFileHistoryFollowsRenamesArg0(String arg0) {
    return 'Файловая история следует за переименованием · $arg0';
  }

  @override
  String get gitUiBlameCommittedContent =>
      'Авторство строк · содержимое коммита';

  @override
  String get gitUiBlame => 'Авторство строк…';

  @override
  String gitUiArg0WorkingTree(String arg0) {
    return '$arg0 - Рабочее дерево';
  }

  @override
  String get gitUiOpenReadOnlyHistoricalFile =>
      'Открыть только считываемый исторический файл';

  @override
  String get gitUiCompareToCurrentFile => 'Сравнить с текущим файлом';

  @override
  String get gitUiCompareToParent => 'Сравнить с родителями...';

  @override
  String gitUiCommittedArg0UnsavedEditorContentIsNotPartOfThese(String arg0) {
    return 'Заверенный $arg0 ..незапасный контент редактора не является частью этих аннотаций';
  }

  @override
  String gitUiHistoryFromArg0(String arg0) {
    return 'История из $arg0';
  }

  @override
  String get gitUiBoundary => ' · граница';

  @override
  String gitUiArg0Arg1OriginalLineArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0  $arg1\nИсходная строка $arg2$arg3';
  }

  @override
  String get gitUiPreviousLines => 'Предыдущие статьи';

  @override
  String get gitUiNextLines => 'Следующие строки';

  @override
  String gitUiExplicitApplicationOrderDestinationArg0(String arg0) {
    return 'Прямое приложение · пункт назначения $arg0';
  }

  @override
  String get gitUiAddFullCommitObjectID =>
      'Добавить полный идентификатор объекта';

  @override
  String get gitUiAddReviewedCommit => 'Добавить повторное обязательство...';

  @override
  String get gitUiMoveEarlier => 'Двигайся раньше.';

  @override
  String get gitUiMoveLater => 'Двигайся позже.';

  @override
  String get gitUiRemoveFromReviewedSequence =>
      'Удалить из последовательности просмотра';

  @override
  String get gitUiApplyChangesWithoutCreatingCommits =>
      'Применить изменения без создания обязательств';

  @override
  String get gitUiUseThisExplicitMainlineParentForMergeCommits =>
      'Использовать этот прямой родитель для слияния';

  @override
  String get gitUiEmptyOrAlreadyAppliedCommitsMayStopGitForAn =>
      'Пустые или уже применяемые обязательства могут остановить Git для принятия явно выраженного решения о пропуске или продолжении.';

  @override
  String get gitUiRevertInReviewedOrder => 'Отменить в пересмотренном порядке';

  @override
  String get gitUiCherryPickInReviewedOrder =>
      'Вишневый пик в пересмотренном порядке';

  @override
  String get gitUiReturnToFiles => 'Возвращение в файлы';

  @override
  String get gitUiGit => 'Git';

  @override
  String get gitUiCommit => 'Создать коммит';

  @override
  String get gitUiBackToCommit => 'Назад к выполнению';

  @override
  String get gitUiSelectAChangeToReview => 'Выберите изменение для обзора';

  @override
  String get gitUiLoadingBranch => 'Загрузка ветки...';

  @override
  String get gitUiBranchUnavailable => 'Сектор отсутствует';

  @override
  String get gitUiUnbornHEAD => 'HEAD без коммитов';

  @override
  String gitUiDetachedHEADRevision(String revision) {
    return 'Отсоединённый HEAD · $revision';
  }

  @override
  String get gitUiContinueAction => 'Продолжить';

  @override
  String get gitUiPick => 'Применить';

  @override
  String get gitUiReword => 'Изменить сообщение';

  @override
  String get gitUiEdit => 'Редактировать';

  @override
  String get gitUiSquash => 'Объединить';

  @override
  String get gitUiFixup => 'Объединить без сообщения';

  @override
  String get gitUiDrop => 'Исключить';

  @override
  String get gitUiAbort => 'Прервать';

  @override
  String get gitUiSkip => 'Пропустить';

  @override
  String get gitUiQuit => 'Выход';

  @override
  String get gitUiSoft => 'Мягкий';

  @override
  String get gitUiMixed => 'Смешанный';

  @override
  String get gitUiHard => 'Жёсткий';

  @override
  String get gitUiKeep => 'Сохранить';

  @override
  String get gitUiCreate => 'Создать';

  @override
  String get gitUiApplyStash => 'Применить припрятанное';

  @override
  String get gitUiPopStash => 'Применить и удалить при успехе';

  @override
  String get gitUiDropStashAction => 'Удалить припрятанное';

  @override
  String get gitUiEditedResult => 'Отредактированный результат';

  @override
  String get gitUiLeftContent => 'Слева';

  @override
  String get gitUiRightContent => 'Правильное содержание';

  @override
  String get gitUiDeletePath => 'Удалить путь';

  @override
  String get gitUiSubmoduleCommit => 'Подмодульные обязательства';

  @override
  String get gitUiPresentContent => 'Имеющееся содержание';

  @override
  String get gitUiAbsentContent => 'Отсутствует';

  @override
  String get gitUiBinaryContent => 'Содержание';

  @override
  String get gitUiTooLargeContent =>
      'Содержание превышает предельное значение для отображения';

  @override
  String get gitUiUnavailableContent => 'Недоступное содержание';

  @override
  String get gitUiGitlinkContent => 'Указатель субмодулей';

  @override
  String get gitUiSymlinkContent => 'Символическая ссылка';

  @override
  String get gitUiNoOperation => 'Операция отсутствует';

  @override
  String get gitUiCherryPickOperation => 'Перенести коммит';

  @override
  String get gitUiRevertOperation => 'Обратить коммит';

  @override
  String get gitUiApplyMailboxOperation => 'Применить запчасти';

  @override
  String get gitUiSquashOperation => 'Сквош сливается';

  @override
  String get gitUiUnmergedOperation => 'Неизвестный индекс';

  @override
  String get gitUiWaitingForPromptPhase => 'Жду твоего ответа.';

  @override
  String get gitUiStoppedPhase => 'Остановлено для пересмотра';

  @override
  String get gitUiCompletedPhase => 'Завершено';

  @override
  String get gitUiFailedPhase => 'Ошибка';

  @override
  String get gitUiCancelledPhase => 'Отменено';

  @override
  String get gitUiUncertainPhase => 'Итог требует примирения';

  @override
  String gitUiStageVersion(String stage) {
    return 'Этап конфликта $stage';
  }

  @override
  String get gitUiGitMergePreview => 'Слияние просмотра Git';

  @override
  String get gitUiNormalizedWorking => 'Рабочее дерево - нормализованное';

  @override
  String gitUiPercentValue(String value) {
    return '$value%';
  }

  @override
  String gitUiOperationActionQuestion(String action, String operation) {
    return '$operation · $action?';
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
  String get gitUiUtf8Bom => 'UTF-8 с маркировкой байт-заказа (BOM)';

  @override
  String get gitUiUtf8NoBom => 'UTF-8 без байт-порядка (BOM)';

  @override
  String get gitUiAddsBom =>
      'Этот редактор добавляет знак байт-заказа UTF-8 (BOM) в начале файла.';

  @override
  String get gitUiRemovesBom =>
      'Этот редактор удаляет отметку байт-заказа UTF-8 (BOM) с начала файла.';

  @override
  String get gitUiNoLineTerminators => 'Нет линейных терминаторов';

  @override
  String gitUiLineEndings(String format) {
    return 'Окончания строк $format';
  }

  @override
  String gitUiMixedLineEndings(String formats) {
    return 'Заканчивается смешанная линия ($formats)';
  }

  @override
  String gitUiNoFinalLf(String format) {
    return '$format - нет окончательного LF';
  }

  @override
  String gitUiLineEndingChange(String before, String after) {
    return 'Формат конца строк изменяется с $before на $after. Текст на буфере может использовать различные концы строк из первоначального файла.';
  }

  @override
  String get gitUiGitFailure =>
      'Ошибка операции Git. Проверьте диагностику ниже.';

  @override
  String get gitUiAbortInline => 'Прервать';

  @override
  String get gitUiSkipInline => 'Пропустить';

  @override
  String get gitUiQuitInline => 'Уволиться';

  @override
  String get gitUiMergeInline => 'Слить';

  @override
  String get gitUiRebaseInline => 'Перебазировать';

  @override
  String get gitUiCherryPickInline => 'Перенести коммит';

  @override
  String get gitUiRevertInline => 'Обратить коммит';

  @override
  String get gitUiApplyMailboxInline => 'Применить Mailbox';

  @override
  String get gitUiSquashInline => 'Объединить';

  @override
  String get gitUiUnmergedInline => 'не выключен';

  @override
  String get gitHostFetch => 'Получить';

  @override
  String get gitHostRefreshGitStatus => 'Обновить статус Git';

  @override
  String get gitHostCommitStaged => 'Совершено';

  @override
  String get gitHostGitBranches => 'Ветки гита';

  @override
  String get gitHostReviewPush => 'Просмотр';

  @override
  String get gitHostGit => 'Git';

  @override
  String get gitHostGitOperationsApplyToThisEntireRepositoryAndMay =>
      'Гит-операции применяются ко всему этому хранилищу и могут выполнять свои конструированные крючки, фильтры, инструменты подтверждения и подписи.';

  @override
  String get gitHostContentUnavailable => 'Содержание отсутствует';

  @override
  String get gitHostInitializeRepository => 'Инициализировать репозиторий';

  @override
  String get gitHostCloneRepository => 'Клонировать репозиторий';

  @override
  String get gitHostInitializeHere => 'Инициализиировать здесь...';

  @override
  String get gitHostCloneRepository2 => 'Клонировать репозиторий…';

  @override
  String get gitHostGitLog => 'Журнал Git';

  @override
  String get gitUiAbsentPlaceholder => '(отсутствует)';

  @override
  String get gitUiUnborn => 'Нерожденные';

  @override
  String gitUiRebasedHistoryRevision(String revision) {
    return 'Перебазированная история · $revision';
  }

  @override
  String gitUiCurrentHistoryRevision(String revision) {
    return 'Текущая история · $revision';
  }

  @override
  String gitUiReplayedCommitRevision(String revision) {
    return 'Повторно применяемый коммит · $revision';
  }

  @override
  String gitUiIncomingContentRevision(String revision) {
    return 'Входящее содержимое · $revision';
  }

  @override
  String get gitUiContentConflict => 'Коллизия содержания';

  @override
  String get gitUiSubmoduleConflict => 'Конфликт между субмодулями';

  @override
  String get gitUiSymlinkConflict => 'Коллизия символической связи';

  @override
  String get gitUiAddAddConflict => 'Добавлено с обеих сторон';

  @override
  String get gitUiModifyDeleteConflict =>
      'Изменено/исключено или переименовано/ Исключено';

  @override
  String gitUiConflictIdentity(String path, String kind) {
    return '$path · $kind';
  }

  @override
  String get gitUiDiscardUnsavedIndexDraft =>
      'Отбросить несохранённый черновик индекса?';

  @override
  String get gitUiClosingTheIndexEditorDiscardsOnlyItsDraft =>
      'При закрытии редактора индекса будет отброшен только его черновик. Индекс и рабочий файл останутся без изменений.';

  @override
  String get gitUiDiscardIndexDraft => 'Отбросить черновик индекса';

  @override
  String get gitUiDiscardUnsavedConflictDraft =>
      'Отбросить несохранённый результат разрешения конфликта?';

  @override
  String get gitUiClosingTheConflictEditorDiscardsOnlyItsDraft =>
      'При закрытии редактора конфликтов отбрасывается только несохранённый черновик результата. Сохранённое рабочее содержимое и индекс остаются без изменений.';

  @override
  String get gitUiDiscardConflictDraft => 'Отбросить черновик конфликта';

  @override
  String get gitUiOpenCurrentFile => 'Открыть текущий файл';

  @override
  String get gitUiPreviousSearchMatch => 'Предыдущее совпадение';

  @override
  String get gitUiNextSearchMatch => 'Следующее совпадение';

  @override
  String gitUiSearchMatchPosition(String current, String count) {
    return 'Совпадение $current из $count';
  }

  @override
  String gitUiSearchResultsLimited(String count) {
    return 'Показаны первые $count совпадений. Уточните поиск, чтобы просмотреть остальные.';
  }

  @override
  String get gitUiRevealRevisionWithoutFilters =>
      'Показать ревизию без фильтров';

  @override
  String get gitUiRestoreHistoryFilters => 'Восстановить фильтры истории';

  @override
  String get gitUiShowAllAffectedFiles => 'Показать все затронутые файлы';

  @override
  String get gitUiGraphLanes => 'Дорожки графа';

  @override
  String gitUiRebaseArg0OntoArg1(String arg0, String arg1) {
    return 'Перебазировать $arg0 на $arg1';
  }

  @override
  String get gitUiChangedLine => 'Изменённая строка';

  @override
  String get gitUiCopyHeadRegionIntoIndexDraft =>
      'Копировать область HEAD в черновик индекса';

  @override
  String get gitUiCopyWorkingRegionIntoIndexDraft =>
      'Копировать рабочую область в черновик индекса';

  @override
  String get gitUiUpdatingConflictRegions => 'Обновление конфликтных областей';

  @override
  String gitUiRemainingConflictMarkers(String count) {
    return 'Областей результата с маркерами конфликта: $count';
  }

  @override
  String get gitUiIgnoreLeftRegion => 'Игнорировать левое предложение';

  @override
  String get gitUiIgnoreRightRegion => 'Игнорировать правое предложение';

  @override
  String get gitUiIndexAppliedNewerDraftPreserved =>
      'Отправленный черновик записан в индекс. Более новый текст остаётся в этом редакторе. Перед его применением перезагрузите и проверьте текущие версии.';

  @override
  String get gitUiNewerConflictDraftRetained =>
      'Отправленный результат сохранён. Более новый черновик результата ещё не сохранён.';

  @override
  String get gitUiNoFileHistoryForThisPathAndRevision =>
      'История файла для этого пути и ревизии недоступна.';

  @override
  String get gitUiReviewSavedIndexAndKeepDraft =>
      'Проверить сохранённый индекс и сохранить черновик';

  @override
  String get gitUiIndexSourcesChangedSinceApply =>
      'Сохранённый индекс или его источники изменились. Новый черновик сохранён; перед его применением проверьте эти изменения отдельно.';

  @override
  String get gitUiReviewSavedMessage => 'Просмотреть сохранённое сообщение';

  @override
  String get gitUiSavedMessage => 'Сохранённое сообщение';

  @override
  String get gitUiKeepThisMessage => 'Оставить это сообщение';

  @override
  String get gitUiUseSavedMessage => 'Использовать сохранённое сообщение';

  @override
  String get gitUiCommitDraftChangedInAnotherWindow =>
      'Это сообщение изменено в другом окне. Просмотрите сохранённое сообщение перед заменой.';

  @override
  String get gitUiDiscardUnsavedCommitMessages =>
      'Отбросить несохранённые сообщения коммитов?';

  @override
  String get gitUiMessagesCouldNotBeSavedStayInThisWindow =>
      'Сообщения, которые не удалось сохранить, остались в этом окне. Их удаление не изменит сохранённые версии.';

  @override
  String get gitUiDiscardCommitMessages => 'Отбросить сообщения';

  @override
  String get gitUiRemoveFilter => 'Удалить фильтр';

  @override
  String get gitUiNoCommitsYet => 'Коммитов пока нет';

  @override
  String get gitUiNativeMenuUnavailable =>
      'Служба системных меню недоступна. Повторите попытку.';

  @override
  String get gitWorkspaceRootRequired =>
      'Откройте корень рабочего дерева репозитория, чтобы использовать Git в этой рабочей области.';

  @override
  String gitLocalTrackingDescription(
    String upstream,
    String ahead,
    String behind,
  ) {
    return '$upstream · впереди на $ahead, позади на $behind. Локально известные данные удалённого отслеживания; без проверки сервера в реальном времени.';
  }

  @override
  String get gitUiCommitter => 'Коммитер';

  @override
  String get gitUiStageSelectedLines => 'Добавить выбранные строки в индекс';

  @override
  String get gitUiUnstageSelectedLines => 'Убрать выбранные строки из индекса';

  @override
  String get gitUiEditIndexInThreeWayView =>
      'Редактировать индекс в трёхстороннем виде…';

  @override
  String get gitUiViewCommitDetails => 'Просмотреть сведения о коммите…';

  @override
  String get gitUiCopyCommitHash => 'Копировать хеш коммита';

  @override
  String get gitUiCommitHash => 'Хеш коммита';

  @override
  String get gitUiCommitReferences => 'Ссылки';

  @override
  String get gitUiCopyCommitMessage => 'Копировать сообщение коммита';

  @override
  String get gitUiSelectAnotherCommit => 'Выбрать коммит';

  @override
  String get gitUiGitLog => 'Журнал Git';

  @override
  String get gitUiOperationsRequireTrust =>
      'Для операций Git необходимо доверять рабочей области.';

  @override
  String get gitUiTrustWorkspace => 'Доверять рабочей области';

  @override
  String get gitUiCloseOtherTabs => 'Закрыть другие вкладки';

  @override
  String get gitUiCloseAllTabs => 'Закрыть все вкладки';

  @override
  String get gitUiFileUnchanged => 'Без изменений';

  @override
  String get gitUiFileAdded => 'Добавлен';

  @override
  String get gitUiFileModified => 'Изменён';

  @override
  String get gitUiFileDeleted => 'Удалён';

  @override
  String get gitUiFileRenamed => 'Переименован';

  @override
  String get gitUiFileCopied => 'Скопирован';

  @override
  String get gitUiFileConflicted => 'Конфликт';

  @override
  String get gitUiFileIgnored => 'Игнорируется';

  @override
  String get gitUiFileTypeChanged => 'Тип изменён';

  @override
  String gitUiFileStatusStaged(String status) {
    return '$status, в индексе';
  }

  @override
  String gitUiFileStatusUnstaged(String status) {
    return '$status, вне индекса';
  }

  @override
  String gitUiFileStatusHistorical(String status) {
    return '$status в этом коммите';
  }

  @override
  String get gitUiSelectAnotherBranch => 'Выбрать ветку';

  @override
  String get selectInstance => 'Выбрать экземпляр';

  @override
  String get referenceScope => 'Область';

  @override
  String get referenceNoActiveDocument => 'Нет активного документа';

  @override
  String get referenceNoResults => 'Ссылки не найдены';

  @override
  String gitUiDirectoryChanges(
    String immediate,
    String descendant,
    String deleted,
  ) {
    return 'Изменения Git: $immediate непосредственно в этой папке, $descendant во вложенных папках; удалено: $deleted. Пути доступны в разделе изменений Git.';
  }

  @override
  String get gitUiHideSidebarPanel => 'Скрыть боковую панель';

  @override
  String get gitUiShowSidebarPanel => 'Показать боковую панель';

  @override
  String get audio => 'Аудиозапись';

  @override
  String get audioRemotePermission => 'Разрешить загрузку внешнего аудио?';

  @override
  String get audioAllowForDocument => 'Разрешить в этом документе';

  @override
  String get audioRetry => 'Повторить воспроизведение';

  @override
  String get audioPause => 'Пауза';

  @override
  String get audioPlay => 'Воспроизвести';

  @override
  String get audioPlaybackFailure =>
      'Не удалось воспроизвести аудио. Проверьте файл, подключение или кодек и повторите попытку.';

  @override
  String get audioPosition => 'Позиция воспроизведения';

  @override
  String get audioUnmute => 'Включить звук';

  @override
  String get audioMute => 'Выключить звук';

  @override
  String get audioVolume => 'Громкость';

  @override
  String get audioPlaybackRate => 'Скорость воспроизведения';

  @override
  String get audioLoop => 'Повторять';

  @override
  String get insertAudio => 'Вставить аудио';

  @override
  String get audioFile => 'Выбрать аудиофайл';

  @override
  String get audioUrl => 'HTTPS-адрес аудио';

  @override
  String get audioStaleTarget =>
      'Исходный документ изменился. Аудио не вставлено.';

  @override
  String get audioMarkup => 'Разметка аудио HTML';

  @override
  String get speech => 'Речь';

  @override
  String get readAloud => 'Читать вслух';

  @override
  String get speechProvider => 'Поставщик синтеза речи';

  @override
  String get speechSystem => 'Системный синтез речи';

  @override
  String get speechModel => 'Модель синтеза речи';

  @override
  String get speechVoice => 'Голос';

  @override
  String get speechLanguage => 'Язык речи';

  @override
  String get speechSpeed => 'Скорость синтеза';

  @override
  String get speechPitch => 'Высота голоса';

  @override
  String get speechRefresh => 'Найти движки и голоса';

  @override
  String get speechCredentialStoreUnavailable =>
      'BusyMark не удалось получить доступ к службе защищённого хранения учётных данных.';

  @override
  String get speechCredentialKeyInvalid =>
      'Введите действительный ключ API для синтеза речи.';

  @override
  String get speechCredentialKeyRequired =>
      'Перед запросом синтеза речи сохраните действительный ключ API поставщика в настройках раздела «Речь».';

  @override
  String get speechScope => 'Область озвучивания';

  @override
  String get speechSelection => 'Выделение';

  @override
  String get speechBlock => 'Текущий блок';

  @override
  String get speechSection => 'Текущий раздел';

  @override
  String get speechDocument => 'Весь документ';

  @override
  String get speechOmissions => 'Пропущенное содержимое';

  @override
  String get speechNoText => 'В этой области нет текста для озвучивания.';

  @override
  String get speechCloudConsent =>
      'Показанный текст будет отправлен выбранному облачному поставщику. Запрос может быть платным, даже если его отменить.';

  @override
  String get speechSample => 'Создать образец голоса';

  @override
  String get speechSampleText =>
      'Это короткий голосовой образец BusyMark. Скорость чтения и голос определяются настройками речи.';

  @override
  String get speechUnavailable => 'Выбранный движок синтеза речи недоступен.';

  @override
  String get speechSynthesizing => 'Синтез аудио';

  @override
  String get speechSaveAudio => 'Сохранить аудио';

  @override
  String get speechGenerated => 'Синтезированная речь';

  @override
  String get speechHeadings => 'Читать заголовки';

  @override
  String get speechCodeBlocks => 'Читать блоки кода';

  @override
  String get speechInlineCode => 'Читать встроенный код';

  @override
  String get speechTables => 'Читать таблицы';

  @override
  String get speechQuotes => 'Читать цитаты';

  @override
  String get speechImages => 'Читать описания изображений';

  @override
  String get speechFootnotes => 'Читать сноски';

  @override
  String get speechLinks => 'Ссылки';

  @override
  String get speechLinksLabel => 'Читать названия ссылок';

  @override
  String get speechLinksUrl => 'Читать названия и адреса URL';

  @override
  String get speechLinksSkip => 'Пропускать ссылки';

  @override
  String get speechBlockPause => 'Пауза после абзаца в миллисекундах';

  @override
  String get speechSectionPause => 'Пауза после заголовка в миллисекундах';

  @override
  String get speechFilename => 'Имя файла создаваемого аудио';

  @override
  String get speechWav => 'Аудио WAV';

  @override
  String get speechCancelJob => 'Отменить синтез';

  @override
  String get speechStop => 'Остановить озвучивание';

  @override
  String get speechUnknownLocality =>
      'Выбранный системный голос может использовать сетевую службу. Разрешить чтение показанного текста?';

  @override
  String get speechLocalOnly => 'Локальный синтез речи';

  @override
  String get speechCloud => 'Облачный синтез речи';

  @override
  String get speechStyle => 'Стиль голоса';

  @override
  String get speechPiperModel => 'Модель голоса Piper (.onnx)';

  @override
  String get speechPiperImport => 'Выбрать модель Piper';

  @override
  String get speechAudioReady =>
      'Аудио готово к воспроизведению или сохранению.';

  @override
  String get speechReadComplete => 'Озвучивание завершено.';

  @override
  String get speechProgress => 'Ход синтеза';

  @override
  String get speechTaskDone => 'Задача выполнена.';

  @override
  String get speechTaskOpen => 'Задача не выполнена.';

  @override
  String get speechMathOmitted => 'Математические выражения';

  @override
  String get speechMediaOmitted => 'Существующие медиаданные';

  @override
  String get speechHiddenOmitted => 'Скрытое или неподдерживаемое содержимое';

  @override
  String get speechSelectionUnmapped =>
      'Часть выделенного текста не удалось надёжно сопоставить с исходником.';

  @override
  String resourceInstalledSize(String size) {
    return 'Установлено · $size';
  }

  @override
  String get resourceUpdate => 'Обновить';

  @override
  String get resourceRepair => 'Переустановить';

  @override
  String get resourceIncompatible => 'Повреждённая или несовместимая установка';

  @override
  String get resourceLicenseAndSource => 'Лицензия и источник';

  @override
  String get speechPiperInstall => 'Установить голос Piper';

  @override
  String get speechPreviousSegment => 'Предыдущий фрагмент';

  @override
  String get speechNextSegment => 'Следующий фрагмент';

  @override
  String get diagnosticMarkdownAudioInvalidStructure =>
      'Проверьте, что у элемента audio есть закрывающий тег и каждый source вложен непосредственно в audio.';

  @override
  String get diagnosticMarkdownAudioInvalidAttribute =>
      'Проверьте значение атрибута audio. Для preload допустимы none, metadata и auto. Для crossorigin допустимы anonymous и use-credentials.';

  @override
  String get diagnosticWritersideAudioUnsupported =>
      'Writerside не поддерживает интерактивную разметку аудио. Поместите запись в папку ресурсов и добавьте ссылку на ресурс.';

  @override
  String get audioChooseFile => 'Выбрать аудиофайл';

  @override
  String get audioNoteAttachment =>
      'Аудиофайл будет добавлен к заметке как вложение.';

  @override
  String get audioFilePermission => 'Разрешить доступ к этому аудиофайлу';

  @override
  String get audioInvalidUrl =>
      'Введите действительный HTTPS-адрес без учётных данных.';

  @override
  String get audioInvalidMarkup => 'Введите один полный элемент audio HTML.';

  @override
  String get audioCannotResolve =>
      'Этот аудиофайл находится вне разрешённой папки документа или недоступен.';

  @override
  String get audioExternalOpen => 'Открыть аудио во внешнем приложении';

  @override
  String get audioShowFolder => 'Показать в папке';

  @override
  String get audioRemove => 'Удалить аудио';

  @override
  String get speechProviderPricing => 'Тарифы поставщика';

  @override
  String get speechBillingUncertain =>
      'Предыдущий запрос мог быть платным. Перед повторной попыткой проверьте расход у поставщика.';

  @override
  String get speechNoUsage =>
      'Поставщик не предоставил полных данных о расходе.';

  @override
  String get speechReportedUsage => 'Данные о расходе от поставщика';

  @override
  String speechInputCharacters(int count) {
    return 'Входные символы: $count';
  }

  @override
  String speechInputTokens(int count) {
    return 'Входные токены: $count';
  }

  @override
  String speechOutputTokens(int count) {
    return 'Выходные токены: $count';
  }

  @override
  String get audioOptions => 'Параметры';

  @override
  String get apiKeyChecking => 'Проверка ключа API…';

  @override
  String get apiKeyNotConfigured => 'Ключ API не настроен';

  @override
  String get apiKeyConfigured => 'Ключ API настроен';

  @override
  String get apiKeyUnavailable =>
      'Не удалось получить доступ к сохранённому ключу API';

  @override
  String get apiKeyShared => 'ИИ и озвучивание используют один ключ API.';

  @override
  String get apiKeySaveFailed =>
      'BusyMark не удалось безопасно сохранить ключ API.';

  @override
  String get apiKeyRemoveFailed =>
      'BusyMark не удалось удалить сохранённый ключ API.';

  @override
  String get aiOpenSettings => 'Открыть настройки ИИ';

  @override
  String get aiSharedContentPreview => 'Содержимое для изменения и отправки ИИ';

  @override
  String aiInstructionTooLong(int max) {
    return 'В инструкции должно быть не более $max символов.';
  }

  @override
  String get speechNarrationPreview => 'Предпросмотр озвучиваемого текста';

  @override
  String get speechProviderNotConfigured =>
      'Этот поставщик озвучивания не настроен.';

  @override
  String get openSpeechSettings => 'Открыть настройки озвучивания';

  @override
  String speechModelDiscoveryIssue(String reason) {
    return 'Не удалось найти модели: $reason';
  }

  @override
  String speechVoiceDiscoveryIssue(String reason) {
    return 'Не удалось найти голоса: $reason';
  }

  @override
  String get speechDiscoveryNoModels =>
      'Совместимые модели озвучивания не найдены.';

  @override
  String get speechDiscoveryNoVoices => 'Нет доступных голосов.';

  @override
  String get speechDiscoveryInvalidResponse =>
      'Поставщик вернул недопустимый ответ на запрос списка.';

  @override
  String get speechDiscoveryPagination =>
      'Поставщик вернул недопустимые данные для перехода между страницами.';

  @override
  String get speechDiscoveryTimeout => 'Время ожидания ответа истекло.';

  @override
  String get speechDiscoveryCredentialRejected =>
      'Поставщик отклонил ключ API.';

  @override
  String get speechDiscoveryRateLimit =>
      'Достигнут лимит запросов или исчерпана квота поставщика.';

  @override
  String get speechDiscoveryUnavailable => 'Поставщик сейчас недоступен.';

  @override
  String get speechDiscoveryResponseTooLarge =>
      'Ответ на запрос списка превысил допустимый размер.';

  @override
  String get speechProviderChecking => 'Проверка поставщика озвучивания…';

  @override
  String get speechProviderUnverified => 'Поставщик ещё не проверен.';

  @override
  String get speechDiscoveryComplete => 'Возможности озвучивания определены.';
}
