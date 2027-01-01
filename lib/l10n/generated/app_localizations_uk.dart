// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment, deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get bookmarks => 'Закладки';

  @override
  String get addBookmark => 'Додати закладку';

  @override
  String get bookmarkListNew => 'Новий список закладок';

  @override
  String get bookmarkEdit => 'Редагувати закладку';

  @override
  String get bookmarkList => 'Список закладок';

  @override
  String get bookmarkDefault => 'Типовий список закладок';

  @override
  String get bookmarkGeneral => 'Загальні';

  @override
  String get bookmarkDescription => 'Опис (необов’язково)';

  @override
  String get addAction => 'Додати';

  @override
  String get bookmarkNameConflict => 'Список із такою назвою вже існує.';

  @override
  String bookmarkLine(int line) {
    return 'Рядок $line';
  }

  @override
  String get resourceName => 'Назва';

  @override
  String get refreshAction => 'Оновити';

  @override
  String get moveUp => 'Угору';

  @override
  String get moveDown => 'Униз';

  @override
  String get unresolved => 'Не визначено';

  @override
  String get bookmarkPosition => 'Позначити позицію';

  @override
  String get bookmarkSetDefault => 'Зробити основним';

  @override
  String get bookmarkGoTo => 'Перейти до закладки';

  @override
  String get bookmarkDetails => 'Відомості про закладку';

  @override
  String get bookmarkCreated => 'Створено';

  @override
  String get bookmarkUpdated => 'Оновлено';

  @override
  String get bookmarkDateUnknown => 'Немає даних';

  @override
  String get bookmarkTarget => 'Ціль';

  @override
  String get editAction => 'Редагувати';

  @override
  String get bookmarkChange => 'Змінити ціль';

  @override
  String get bookmarkRemove => 'Видалити закладку';

  @override
  String get bookmarkRemoveMissing => 'Видалити закладки без цілі';

  @override
  String get bookmarkUnavailable => 'Недоступно';

  @override
  String get bookmarkCopy => 'Копіювати до списку';

  @override
  String get bookmarkFailure => 'Не вдалося оновити закладки.';

  @override
  String get bookmarkAdded => 'Закладку додано';

  @override
  String get bookmarkSearch => 'Пошук закладок';

  @override
  String get clipboardView => 'Переглянути';

  @override
  String get clipboardAddExisting => 'Додати до наявного документа';

  @override
  String get clipboardMarkdownFile => 'Файл Markdown';

  @override
  String get clipboardNote => 'Нотатка Nextcloud';

  @override
  String get clipboardTopic => 'Тема Writerside';

  @override
  String get clipboardProject => 'Проєкт Writerside';

  @override
  String get clipboardCopy => 'Копіювати до буфера обміну';

  @override
  String get clipboardRemove => 'Вилучити з історії';

  @override
  String get clipboardPosition => 'Місце вставлення';

  @override
  String get clipboardBeginning => 'Початок';

  @override
  String get clipboardEnd => 'Кінець';

  @override
  String get clipboardBrowse => 'Огляд…';

  @override
  String get searchClipboard => 'Пошук в історії буфера обміну';

  @override
  String get saveAsEllipsis => 'Зберегти як…';

  @override
  String get shortcutSaveAsDescription =>
      'Зберегти поточний документ Markdown у новому місці';

  @override
  String get documentSaved => 'Збережено';

  @override
  String get documentModified => 'Змінено';

  @override
  String get documentSaving => 'Збереження…';

  @override
  String get documentNotSaved => 'Не збережено';

  @override
  String get documentSaveFailed => 'Помилка збереження';

  @override
  String get documentSaveConflict => 'Конфлікт';

  @override
  String get documentFileMissing => 'Файл відсутній';

  @override
  String get documentSaveUnverified => 'Стан файлу невідомий';

  @override
  String get documentSavedLocally => 'Збережено локально';

  @override
  String get documentSyncPending => 'Очікування синхронізації';

  @override
  String get documentSyncFailed => 'Помилка синхронізації';

  @override
  String get saveAsSeparateMarkdown =>
      'Виберіть окремий файл Markdown, який ще не відкрито.';

  @override
  String get notesNewFromRetainedText => 'Нова нотатка зі збереженого тексту';

  @override
  String get notesAccountThrottled =>
      'Nextcloud попросив зачекати. Зачекайте перед повторним входом.';

  @override
  String get notesSettingsRefreshing =>
      'Оновлення Notes після підтвердження налаштувань';

  @override
  String get notesExportOperationFailed =>
      'Експорт не опубліковано. Перевірте джерело та призначення й повторіть.';

  @override
  String get notesRecoveryCreatedNotOpened =>
      'Відновлену нотатку збережено, але не відкрито. Завершіть зміни редактора або властивостей і відкрийте цю наявну нотатку.';

  @override
  String get notesSettingsPendingNotes =>
      'Зміні заважають очікувані нотатки, конфлікти або непевні створення. Синхронізуйте чи перевірте їх у Notes і повторіть збереження чернетки налаштувань.';

  @override
  String get notesSettingsPendingAttachments =>
      'Зміні заважають операції з вкладеннями. Перевірте їх у Notes і повторіть збереження збереженої чернетки.';

  @override
  String get notesAccountServerAddress =>
      'Використайте канонічну HTTPS-адресу Nextcloud та ввійдіть знову. Адресу або перенаправлення не вдалося перевірити.';

  @override
  String get notesAccountUnsupported =>
      'Notes недоступний або API не підтримується. Увімкніть Nextcloud Notes з основною версією API 1, додатковою 4 або новішою.';

  @override
  String get notesAccountAuthorizeAgain =>
      'Nextcloud відхилив облікові дані. Повторно авторизуйте або підключіть обліковий запис.';

  @override
  String get notesAccountCheckForbidden =>
      'Nextcloud заборонив перевірку можливостей Notes. Попросіть адміністратора дозволити її й повторіть.';

  @override
  String get notesAccountMalformed =>
      'Не вдалося перевірити відповідь Nextcloud. Перевірте встановлення сервера та ввійдіть знову.';

  @override
  String get notesAccountTimedOut =>
      'Час входу минув. Почніть знову та завершіть авторизацію в браузері.';

  @override
  String get notesAccountBrowserUnavailable =>
      'Системний браузер не відкрився. Перевірте типовий браузер і ввійдіть знову.';

  @override
  String get notesAccountNetwork =>
      'Nextcloud недоступний. Перевірте з’єднання та сервер і ввійдіть знову.';

  @override
  String get notesAccountRejected =>
      'Nextcloud відхилив запит можливостей. Перевірте доступ з адміністратором і повторіть.';

  @override
  String get notesAccountFailed =>
      'Налаштування облікового запису не завершено. Повторіть вхід.';

  @override
  String get notesTransferSourceChanged =>
      'Джерело змінилося після перевірки. Перевірте поточний файл або створіть новий знімок.';

  @override
  String get notesTransferUnreadable =>
      'Не вдалося прочитати джерело. Перевірте доступ до файлу чи теки й перевірте знову.';

  @override
  String get notesTransferInvalidSnapshot =>
      'Знімок недійсний або не підтримується. Виберіть коректний знімок BusyMark Notes або джерело Markdown.';

  @override
  String get notesTransferMediaLimit =>
      'Медіа перевищують ліміт імпорту. Зменште медіа відповідного елемента й перевірте знову.';

  @override
  String get notesTransferUnsafeSource =>
      'Джерело містить небезпечний шлях. Виберіть файли в межах вихідної теки та перевірте знову.';

  @override
  String get notesTransferDestination =>
      'Не вдалося записати експорт. Перевірте доступ і вільне місце в призначенні й повторіть.';

  @override
  String get notesTransferOperationFailed =>
      'Передавання не завершено. Перевірте відповідні елементи й повторіть. Раніше імпортовані елементи збережено.';

  @override
  String get notesExportPublishedWithOmissions =>
      'Експорт доступний із пропусками';

  @override
  String get notesBatchUnchanged => 'Запитані значення вже встановлено.';

  @override
  String get notesBatchReadOnly =>
      'Нотатка лише для читання. Захищені властивості змінювати не можна; обране змінювати можна.';

  @override
  String get notesBatchReviewChanged =>
      'Нотатка змінилася після перевірки. Перевірте поточний стан перед повторенням дії.';

  @override
  String get notesBatchMissing =>
      'Нотатка більше недоступна. Оновіть список і перевірте вибрані елементи.';

  @override
  String get notesBatchStorage =>
      'Локальне збереження не вдалося. Перевірте сховище й повторіть цей елемент; успішні елементи збережено.';

  @override
  String get notesBatchDeleteHelp =>
      'BusyMark перевіряє та видаляє кожну нотатку окремо. Для видалення нотаток із сервера потрібне з’єднання.';

  @override
  String get notesBatchDeleteHistoryFailed =>
      'BusyMark не вдалося записати нотатку до локальної історії. Нотатку збережено.';

  @override
  String get notesBatchDeleteUncertain =>
      'Nextcloud не підтвердив видалення. Оновіть і перевірте нотатку перед повторною спробою.';

  @override
  String get notesRemoteReviewChanged =>
      'Нотатка сервера змінилася. Чернетку злиття збережено. Перевірте нове порівняння й виберіть рішення знову.';

  @override
  String get notesReviewRemote => 'Я перевірив поточну версію сервера';

  @override
  String get wsModuleCapsNotPublished =>
      'Правило регістру модуля не публікується.';

  @override
  String get wsTitleOverridesAction => 'Заголовки екземпляра та змісту…';

  @override
  String get wsHeadingNotPublished => 'Не публікується цим збирачем.';

  @override
  String get wsMarkdownInstanceTitleLimitation =>
      'Закріплений builder не публікує заголовки примірників у темах Markdown. Розмітку збережено; перевірте джерело.';

  @override
  String get wsTopicIdentity => 'ID теми';

  @override
  String get wsElementAnchor => 'Якір елемента';

  @override
  String get wsHeadingText => 'Текст заголовка';

  @override
  String get wsDefaultTitle => 'Типовий заголовок';

  @override
  String get wsTopicNavigation => 'Навігація теми';

  @override
  String get wsHeadingOptions => 'Атрибути заголовка';

  @override
  String get wsDocumentOptions => 'Налаштування документа';

  @override
  String get wsSettingsPresent => 'Є явні налаштування';

  @override
  String get wsTitleOverrideExplanation =>
      'Перевизначає опублікований заголовок; текст заголовка не змінюється.';

  @override
  String get wsIgnoreVariables => 'Вважати змінні буквальним текстом';

  @override
  String get wsIgnoreVariablesExplanation =>
      'Якщо ввімкнено, текст, схожий на змінні, не підставляється.';

  @override
  String get wsInstanceSelection => 'Примірники довідки';

  @override
  String get wsInstanceExplanation =>
      'Виберіть випуски за іменами, групами, списками, винятками або виразами.';

  @override
  String get wsFilterExplanation =>
      'Фільтрує повторно використовуваний вміст за критеріями; не вибирає примірник довідки.';

  @override
  String get wsContextHelp => 'ID контекстної довідки';

  @override
  String get wsCapitalization => 'Регістр';

  @override
  String get wsLibraryTopic => 'Бібліотечна тема';

  @override
  String get wsLastModified => 'Остання зміна';

  @override
  String get wsMissingTopicHeading =>
      'H1 теми відсутній. Додайте його у джерелі.';

  @override
  String get wsMultipleTopicHeadings =>
      'Перший H1 визначає заголовок теми. Решта H1 є окремими заголовками.';

  @override
  String get wsTopicIdentityMismatch =>
      'Кореневий id відрізняється від ID імені файлу. Перейменуйте файл теми або перевірте джерело.';

  @override
  String get wsUnsupportedProperties =>
      'Непідтримувані атрибути збережено. Перевірте їх у джерелі.';

  @override
  String get wsGeneratedAnchor =>
      'Згенерований якір; значення створює перевизначення.';

  @override
  String get wsHeadingBuilderLimitation =>
      'Закріплений builder не публікує атрибути H1. Вони належать заголовку, а не кореню XML.';

  @override
  String get closeOtherTabs => 'Закрити інші вкладки';

  @override
  String get tocTopicFromTemplate => 'Тема з шаблону...';

  @override
  String get tocSaveAsTemplate => 'Зберегти як шаблон';

  @override
  String get tocTemplateDialog => 'Створити тему з шаблону';

  @override
  String get tocTemplatesEditor => 'Шаблони файлів і коду';

  @override
  String get tocEditTemplates => 'Редагувати шаблони...';

  @override
  String get tocCreateCustomTemplate => 'Створити власний шаблон...';

  @override
  String get tocTemplateCreated => 'Шаблон створено';

  @override
  String get tocTemplateDefault => 'Стандартні';

  @override
  String get tocTemplateCustom => 'Власні';

  @override
  String get tocTemplateFilename => 'Ім’я файлу:';

  @override
  String get tocTemplateMarkdown => 'Markdown (.md)';

  @override
  String get tocTemplateXml => 'XML (.topic)';

  @override
  String get tocTemplatesInternal => 'Внутрішні';

  @override
  String get tocTemplateUnnamed => 'Без назви';

  @override
  String get tocTemplateNew => 'Новий шаблон...';

  @override
  String get tocTemplateName => 'Назва:';

  @override
  String get tocTemplateExtension => 'Розширення:';

  @override
  String get tocTemplateLoadError =>
      'Не вдалося завантажити шаблони. Наявні шаблони не змінено.';

  @override
  String get tocTemplateSaveError =>
      'Не вдалося зберегти шаблони. Ваші зміни залишилися в редакторі.';

  @override
  String get tocTemplateConflict =>
      'Шаблони змінено в іншому вікні. Скасуйте та знову відкрийте редактор.';

  @override
  String get tocTemplateDuplicateName =>
      'Шаблон із такою назвою та розширенням уже існує.';

  @override
  String get tocTemplateFormat => 'Формат:';

  @override
  String get tocTemplateReset => 'Скинути';

  @override
  String get tocTemplateRetry => 'Повторити';

  @override
  String tocRemoveElementsDialog(int count) {
    return 'Вилучити $count елементів змісту';
  }

  @override
  String get tocRemoveElementsRetainFiles =>
      'Вихідні файли, пов’язані з цими елементами змісту, не буде видалено.';

  @override
  String get tocOk => 'OK';

  @override
  String get tocSelectExistingTopic =>
      'Виберіть тему для додавання до поточного екземпляра';

  @override
  String get tocGroupName => 'Назва групи';

  @override
  String get tocMoveLineUp => 'Перемістити рядок угору';

  @override
  String get tocMoveLineDown => 'Перемістити рядок униз';

  @override
  String get tocEmptyMdTopic => 'Порожня тема MD';

  @override
  String get tocEmptyXmlTopic => 'Порожня тема XML';

  @override
  String get tocCopySpecial => 'Спеціальне копіювання';

  @override
  String tocCopyFileName(String name) {
    return 'Назва файлу теми \'$name\'';
  }

  @override
  String get tocCopyFilePath => 'Шлях до файлу теми';

  @override
  String tocCopyTopicTitle(String title) {
    return 'Заголовок теми \'$title\'';
  }

  @override
  String tocCopyElementId(String id) {
    return 'ID елемента змісту \'$id\'';
  }

  @override
  String get tocCopyFileNameUnavailable => 'Назва файлу теми';

  @override
  String get tocCopyTopicTitleUnavailable => 'Заголовок теми';

  @override
  String get tocCopyElementIdUnavailable => 'ID елемента змісту';

  @override
  String get tocEditTitleAction => 'Редагувати заголовок...';

  @override
  String get tocEditTitleDialog => 'Редагувати заголовок';

  @override
  String get tocRemoveElementAction => 'Вилучити елемент змісту...';

  @override
  String get tocSetHomePage => 'Зробити домашньою сторінкою';

  @override
  String tocGoToElement(String fileName) {
    return 'Перейти до елемента змісту в «$fileName»';
  }

  @override
  String get tocSynchronize => 'Синхронізувати зміст і редактор';

  @override
  String get tocEmptyGroupAction => 'Порожня група';

  @override
  String get tocNewEmptyGroup => 'Нова порожня група';

  @override
  String get tocGroupAction => 'Згрупувати';

  @override
  String get tocNewGroup => 'Нова група';

  @override
  String get tocSortChildren => 'Сортувати дочірні теми за абеткою';

  @override
  String get tocLinkTopicFiles => 'Пов’язати файли тем зі змістом...';

  @override
  String get addLocalMarkdownFiles => 'Додати локальні файли Markdown';

  @override
  String get tocTitleField => 'Заголовок у змісті:';

  @override
  String get tocTopicTitleField => 'Заголовок теми:';

  @override
  String get tocAdvancedSettings => 'Додаткові налаштування';

  @override
  String tocInstanceTitleField(String instanceId) {
    return 'Заголовок для «$instanceId»:';
  }

  @override
  String get tocOnlyTitleField => 'Заголовок лише для змісту:';

  @override
  String get tocInstanceTitleExplanation =>
      'Використовується лише для поточного екземпляра. За замовчуванням успадковується від заголовка теми.';

  @override
  String get tocOnlyTitleExplanation =>
      'Використовується лише у змісті. За замовчуванням успадковується від заголовка теми або заголовка екземпляра, якщо його задано. Пояснення заголовків наведено';

  @override
  String get tocTitleDocumentationLink => 'тут';

  @override
  String get tocFindUsages => 'Пошук';

  @override
  String get tocRefactorMenu => 'Рефакторинг';

  @override
  String get tocSafeDelete => 'Безпечне видалення';

  @override
  String get tocDuplicate => 'Дублювати';

  @override
  String get tocDuplicateFilename => 'Назва файлу теми:';

  @override
  String get tocDuplicateDialog => 'Дублювати тему';

  @override
  String get pdfTitlePage => 'Титульна сторінка';

  @override
  String get pdfIncludeTitlePage => 'Додати титульну сторінку';

  @override
  String get pdfTitlePageNote =>
      'На цій сторінці немає колонтитулів і видимого номера сторінки.';

  @override
  String get pdfTitlePageTitle => 'Заголовок';

  @override
  String get pdfTitlePageSubtitle => 'Підзаголовок';

  @override
  String get pdfTitlePageAuthor => 'Автор';

  @override
  String get pdfTitlePageOrganization => 'Організація';

  @override
  String get pdfTitlePageVersion => 'Версія';

  @override
  String get pdfTitlePageDate => 'Дата';

  @override
  String get pdfTitlePageTitleRequired =>
      'Введіть заголовок титульної сторінки.';

  @override
  String get pdfTocSectionNote =>
      'Починається з окремої сторінки й може займати кілька сторінок.';

  @override
  String get appTitle => 'BusyMark';

  @override
  String get appSubtitle =>
      'Редактор файлів Markdown і проєктів документації, сумісних із Writerside.';

  @override
  String get aboutBusyMark => 'Про BusyMark';

  @override
  String get aboutTagline =>
      'Робочий простір для документів Markdown, Nextcloud Notes і проєктів Writerside.';

  @override
  String get aboutAppInformation => 'Інформація про застосунок';

  @override
  String get aboutLicenseLabel => 'Ліцензія';

  @override
  String get aboutLicenseName => 'Apache License 2.0';

  @override
  String get aboutWebsite => 'Вебсайт';

  @override
  String get aboutSourceCode => 'Вихідний код';

  @override
  String get reportIssue => 'Повідомити про проблему';

  @override
  String get feedbackCategory => 'Категорія';

  @override
  String get feedbackChooseCategory => 'Виберіть категорію';

  @override
  String get feedbackCategoryProblem => 'Проблема або помилка';

  @override
  String get feedbackCategoryFeature => 'Запит на функцію';

  @override
  String get feedbackCategoryPrivacySecurity =>
      'Проблема конфіденційності або безпеки';

  @override
  String get feedbackCategoryUsability => 'Проблема зручності використання';

  @override
  String get feedbackCategoryOther => 'Інше';

  @override
  String get feedbackSubject => 'Тема';

  @override
  String get feedbackMessage => 'Докладне повідомлення';

  @override
  String get feedbackReplyEmail => 'Ел. пошта для відповіді (необов’язково)';

  @override
  String get feedbackIncludeTechnicalDetails => 'Додати технічні відомості';

  @override
  String get feedbackTechnicalDetailsDisclosure =>
      'Якщо цей параметр увімкнено, додаються лише версія операційної системи Linux і мова та регіон програми BusyMark. Журнали, файли, дані облікового запису й інші діагностичні відомості не додаються.';

  @override
  String get feedbackSubmit => 'Надіслати';

  @override
  String get feedbackSubmitting => 'Надсилання…';

  @override
  String get feedbackCategoryRequired => 'Виберіть категорію.';

  @override
  String get feedbackSubjectLength => 'Тема має містити від 3 до 120 символів.';

  @override
  String get feedbackMessageLength =>
      'Повідомлення має містити від 10 до 5000 символів.';

  @override
  String get feedbackReplyEmailInvalid =>
      'Введіть дійсну адресу електронної пошти або залиште поле порожнім.';

  @override
  String get feedbackConnectionFailure =>
      'BusyMark не вдалося підключитися. Перевірте інтернет-з’єднання та повторіть спробу.';

  @override
  String get feedbackTimeoutFailure =>
      'Час очікування запиту минув. Повторіть спробу.';

  @override
  String get feedbackRateLimitedFailure =>
      'Із цього з’єднання надіслано забагато звітів. Зачекайте та повторіть спробу.';

  @override
  String get feedbackRejectedFailure =>
      'Сервер відхилив повідомлення. Перевірте поля форми та повторіть спробу.';

  @override
  String get feedbackServerFailure =>
      'Сервер не зміг прийняти звіт. Повторіть спробу пізніше.';

  @override
  String feedbackSuccess(String id) {
    return 'Відгук надіслано. Ідентифікатор звернення: $id';
  }

  @override
  String get advanced => 'Додатково';

  @override
  String get addToGit => 'Додати до Git';

  @override
  String get appearance => 'Зовнішній вигляд';

  @override
  String get apply => 'Застосувати';

  @override
  String get back => 'Назад';

  @override
  String get bottomLeft => 'Внизу ліворуч';

  @override
  String get bottomRight => 'Внизу праворуч';

  @override
  String get cancel => 'Скасувати';

  @override
  String get choose => 'Вибрати';

  @override
  String get chooseLocation => 'Вибрати розташування';

  @override
  String get copy => 'Копіювати';

  @override
  String get copyPlainText => 'Копіювати як звичайний текст';

  @override
  String get clipboardCopyFailed =>
      'Не вдалося скопіювати виділений фрагмент до буфера обміну.';

  @override
  String get copyName => 'Копіювати назву';

  @override
  String get copyFileName => 'Копіювати назву файлу';

  @override
  String get copyPath => 'Копіювати шлях';

  @override
  String get create => 'Створити';

  @override
  String get creating => 'Створення…';

  @override
  String get cut => 'Вирізати';

  @override
  String get promoteSection => 'Підвищити рівень розділу';

  @override
  String get demoteSection => 'Знизити рівень розділу';

  @override
  String get moveSectionUp => 'Перемістити розділ вище';

  @override
  String get moveSectionDown => 'Перемістити розділ нижче';

  @override
  String get confirmDeleteSectionTitle => 'Видалити розділ?';

  @override
  String confirmDeleteSectionMessage(String name) {
    return 'Видалити розділ «$name» з усім його вмістом? Цю дію не можна скасувати.';
  }

  @override
  String get darkTheme => 'Темна';

  @override
  String get delete => 'Видалити';

  @override
  String get discard => 'Відкинути';

  @override
  String get editor => 'Редактор';

  @override
  String get file => 'Файл';

  @override
  String get fileHistory => 'Історія файлу';

  @override
  String get folder => 'Папка';

  @override
  String get insert => 'Вставити';

  @override
  String get keyboardShortcuts => 'Комбінації клавіш';

  @override
  String get commandUnavailableInContext =>
      'Ця команда недоступна в поточному контексті.';

  @override
  String get lightTheme => 'Світла';

  @override
  String get mainMenu => 'Головне меню';

  @override
  String get fullScreen => 'Повноекранний режим';

  @override
  String get markdown => 'Markdown';

  @override
  String get newResource => 'Створити';

  @override
  String get open => 'Відкрити';

  @override
  String get openInFiles => 'Відкрити у Файлах';

  @override
  String get pathActions => 'Дії зі шляхом';

  @override
  String get outline => 'Структура';

  @override
  String get overwrite => 'Перезаписати';

  @override
  String get paste => 'Вставити';

  @override
  String get reading => 'Режим читання';

  @override
  String get removeFromRecent => 'Вилучити з нещодавніх';

  @override
  String get recent => 'Останні';

  @override
  String get redo => 'Повторити';

  @override
  String get save => 'Зберегти';

  @override
  String get search => 'Пошук';

  @override
  String get selectAll => 'Вибрати все';

  @override
  String get settings => 'Налаштування';

  @override
  String get source => 'Вихідний текст';

  @override
  String get split => 'Подвійний';

  @override
  String get systemTheme => 'Системна';

  @override
  String get theme => 'Тема';

  @override
  String get appLanguage => 'Мова';

  @override
  String get systemLanguage => 'Системна';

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
  String get toggleSidebar => 'Бічна панель';

  @override
  String get topLeft => 'Вгорі ліворуч';

  @override
  String get topRight => 'Вгорі праворуч';

  @override
  String get undo => 'Скасувати';

  @override
  String get validate => 'Перевірити';

  @override
  String get validation => 'Перевірка';

  @override
  String get viewMode => 'Режим перегляду';

  @override
  String get welcome => 'Ласкаво просимо';

  @override
  String get writerside => 'Writerside';

  @override
  String get xml => 'XML';

  @override
  String get fileTypeMarkdown => 'Markdown';

  @override
  String get fileTypeImages => 'Зображення';

  @override
  String get openMarkdownFile => 'Відкрити файл Markdown';

  @override
  String get markdownFileExtensions => '.md або .markdown';

  @override
  String get openFolderOrWritersideProject =>
      'Відкрити папку або проєкт Writerside';

  @override
  String get markdownFolderOrWritersideProject =>
      'Папка Markdown або проєкт, сумісний із Writerside';

  @override
  String get noOpenFile => 'Немає відкритого файлу';

  @override
  String get shortcutDeleteTreeItemDescription =>
      'Видалити вибраний елемент у розділі «Файли» або вилучити вибрану тему зі змісту';

  @override
  String get shortcutGroupGeneral => 'Загальні';

  @override
  String get home => 'Головна';

  @override
  String get openMenu => 'Меню «Відкрити»';

  @override
  String get newNextcloudNote => 'Нова нотатка Nextcloud';

  @override
  String get shortcutNewDocument => 'Меню «Створити»';

  @override
  String get shortcutNewDocumentDescription =>
      'Показати меню створення ресурсів';

  @override
  String get shortcutOpenDescription => 'Показати меню відкриття ресурсів';

  @override
  String get shortcutSaveDescription => 'Зберегти поточний документ';

  @override
  String get shortcutSearchDescription =>
      'Шукати в поточному робочому просторі';

  @override
  String get shortcutKeyboardShortcutsDescription =>
      'Налаштувати сполучення клавіш застосунку';

  @override
  String get shortcutSyntaxReferenceDescription =>
      'Відкрити довідник із синтаксису';

  @override
  String get shortcutSettingsDescription => 'Відкрити налаштування BusyMark';

  @override
  String get shortcutNextTab => 'Наступна вкладка';

  @override
  String get shortcutNextTabDescription =>
      'Перейти до наступної відкритої вкладки';

  @override
  String get shortcutPreviousTab => 'Попередня вкладка';

  @override
  String get shortcutPreviousTabDescription =>
      'Перейти до попередньої відкритої вкладки';

  @override
  String get shortcutCloseTab => 'Закрити вкладку';

  @override
  String get shortcutCloseTabDescription => 'Закрити активну вкладку';

  @override
  String get shortcutCloseAllTabs => 'Закрити всі вкладки';

  @override
  String get shortcutCloseAllTabsDescription => 'Закрити всі відкриті вкладки';

  @override
  String get shortcutGroupTextEditing => 'Редагування тексту';

  @override
  String get shortcutSelectAllDescription =>
      'У режимі вихідного тексту виділити весь текст; у режимі редактора натиснути двічі, щоб виділити всі блоки';

  @override
  String get shortcutCutDescription => 'Вирізати виділений текст';

  @override
  String get shortcutCopyDescription => 'Копіювати виділений текст';

  @override
  String get shortcutPasteDescription => 'Вставити з буфера обміну';

  @override
  String get shortcutPastePlainTextDescription =>
      'Вставити текст із буфера обміну без форматування';

  @override
  String get shortcutUndoDescription => 'Скасувати останню зміну';

  @override
  String get shortcutRedoDescription => 'Повторити останню скасовану зміну';

  @override
  String get shortcutInsertIndentation => 'Вставити відступ';

  @override
  String get shortcutInsertIndentationDescription =>
      'Вставити відступ у позицію курсора';

  @override
  String get shortcutOutdentSource => 'Зменшити відступ у вихідному тексті';

  @override
  String get shortcutOutdentSourceDescription =>
      'Прибрати один рівень відступу в режимі вихідного тексту';

  @override
  String get shortcutEscape => 'Закрити пошук або зняти виділення блоків';

  @override
  String get shortcutEscapeDescription =>
      'Закрити пошук у робочому просторі або зняти виділення блоків у режимі редактора';

  @override
  String get shortcutGroupFormatting => 'Форматування';

  @override
  String get shortcutBoldDescription =>
      'Увімкнути або вимкнути жирний шрифт для виділеного тексту';

  @override
  String get shortcutItalicDescription =>
      'Увімкнути або вимкнути курсив для виділеного тексту';

  @override
  String get shortcutUnderlineDescription =>
      'Увімкнути або вимкнути підкреслення для виділеного тексту';

  @override
  String get shortcutLinkDescription => 'Вставити або відредагувати посилання';

  @override
  String get shortcutInlineCodeDescription =>
      'Увімкнути або вимкнути вбудований код для виділеного тексту';

  @override
  String get shortcutStrikethroughDescription =>
      'Увімкнути або вимкнути закреслення для виділеного тексту';

  @override
  String get shortcutGroupBlocks => 'Блоки';

  @override
  String get shortcutParagraphDescription => 'Зробити поточний блок абзацом';

  @override
  String get shortcutHeading1Description =>
      'Зробити поточний блок заголовком 1';

  @override
  String get shortcutHeading2Description =>
      'Зробити поточний блок заголовком 2';

  @override
  String get shortcutHeading3Description =>
      'Зробити поточний блок заголовком 3';

  @override
  String get shortcutHeading4Description =>
      'Зробити поточний блок заголовком 4';

  @override
  String get shortcutHeading5Description =>
      'Зробити поточний блок заголовком 5';

  @override
  String get shortcutHeading6Description =>
      'Зробити поточний блок заголовком 6';

  @override
  String get shortcutGroupLists => 'Списки';

  @override
  String get numberedList => 'Нумерований список';

  @override
  String get shortcutNumberedListDescription =>
      'Увімкнути або вимкнути форматування нумерованого списку';

  @override
  String get bulletedList => 'Маркований список';

  @override
  String get shortcutBulletedListDescription =>
      'Увімкнути або вимкнути форматування маркованого списку';

  @override
  String get checklist => 'Контрольний список';

  @override
  String get shortcutChecklistDescription =>
      'Увімкнути або вимкнути форматування контрольного списку';

  @override
  String get shortcutGroupSidebar => 'Бічна панель';

  @override
  String get contentViewMenu => 'Вигляд вмісту';

  @override
  String get sidebarViewMenu => 'Вигляд бічної панелі';

  @override
  String get createMarkdownFile => 'Створити файл Markdown';

  @override
  String get createMarkdownFileDescription =>
      'Створити незбережений локальний документ Markdown';

  @override
  String get createWritersideProject => 'Створити проєкт Writerside';

  @override
  String get createWritersideProjectDescription =>
      'Створити локальний проєкт, сумісний із Writerside';

  @override
  String get defaultProjectName => 'Документація';

  @override
  String get defaultInstanceName => 'Посібник користувача';

  @override
  String get defaultStartTopicTitle => 'Початок роботи';

  @override
  String get projectName => 'Назва проєкту';

  @override
  String get directoryName => 'Назва каталогу';

  @override
  String get instanceName => 'Назва екземпляра';

  @override
  String get instanceId => 'Ідентифікатор екземпляра';

  @override
  String get startTopicTitle => 'Назва початкової теми';

  @override
  String get location => 'Розташування';

  @override
  String get projectNameRequired => 'Потрібно вказати назву проєкту.';

  @override
  String get directoryNameRequired => 'Потрібно вказати назву каталогу.';

  @override
  String get useSingleSafeDirectoryName =>
      'Використовуйте одну допустиму назву каталогу.';

  @override
  String get useLowercaseIdentifier =>
      'Використовуйте ідентифікатор у нижньому регістрі з літерами, цифрами, знаками підкреслення або дефісами.';

  @override
  String get startTopicTitleRequired =>
      'Потрібно вказати назву початкової теми.';

  @override
  String get createWritersideProjectFailed =>
      'Не вдалося створити проєкт Writerside.';

  @override
  String get settingsTitle => 'Налаштування BusyMark';

  @override
  String get autoSave => 'Автозбереження';

  @override
  String get autoSaveDescription =>
      'Автоматично зберігати зміни у файлах після короткої паузи в редагуванні.';

  @override
  String get wordWrap => 'Перенесення рядків';

  @override
  String get wordWrapDescription =>
      'Переносити довгі рядки за шириною редактора замість горизонтального прокручування.';

  @override
  String get editorFontSize => 'Розмір шрифту редактора';

  @override
  String get validateOnEdit => 'Перевіряти під час редагування';

  @override
  String get clearRecentWorkspaces => 'Очистити недавню історію';

  @override
  String get editingButtonsPosition => 'Розташування кнопок редагування';

  @override
  String get editingButtonsPositionDescription =>
      'Виберіть, де відображатимуться плаваючі кнопки редагування WYSIWYG.';

  @override
  String get editingButtonsDirection => 'Орієнтація кнопок редагування';

  @override
  String get editingButtonsDirectionDescription =>
      'Виберіть, як розташувати плаваючі кнопки редагування WYSIWYG: горизонтально чи вертикально.';

  @override
  String get horizontal => 'Горизонтально';

  @override
  String get vertical => 'Вертикально';

  @override
  String get privacy => 'Конфіденційність';

  @override
  String get allowRemoteImages => 'Завантажувати віддалені зображення';

  @override
  String get allowRemoteImagesDescription =>
      'Дозволяти завантаження зображень у попередньому перегляді Markdown і редакторі з URL-адрес http та https.';

  @override
  String get clearRemoteImagePermissions =>
      'Очистити дозволи на зображення в робочих просторах';

  @override
  String get clearRemoteImagePermissionsDescription =>
      'Забути всі дозволи робочих просторів для віддалених зображень.';

  @override
  String get clearGitWorkspaceTrust =>
      'Очистити список довірених робочих областей Git';

  @override
  String get clearGitWorkspaceTrustDescription =>
      'Запитувати перед увімкненням функцій Git для раніше довірених робочих областей.';

  @override
  String get settingsEditingButtonsSectionTitle => 'Кнопки редагування';

  @override
  String get spellingDictionaries => 'Орфографічні словники';

  @override
  String get spellingDictionariesDescription =>
      'Установлення й керування орфографічними словниками';

  @override
  String get settingsDictionariesSectionTitle => 'Словники';

  @override
  String get availableSpellingDictionaries => 'Доступні словники';

  @override
  String get customSpellingDictionaries => 'Власні словники';

  @override
  String get spellingDictionaryProblems => 'Проблеми зі словниками';

  @override
  String get settingsWindowSectionTitle => 'Вікно';

  @override
  String get settingsReopenWorkspaceOnStartupTitle =>
      'Відкривати попередній робочий простір під час запуску';

  @override
  String get settingsReopenWorkspaceOnStartupDescription =>
      'Відкривати робочий простір і вкладки попереднього сеансу під час запуску BusyMark.';

  @override
  String get settingsConfirmCloseWithUnsavedChangesTitle =>
      'Підтверджувати закриття за наявності незбережених змін';

  @override
  String get settingsConfirmCloseWithUnsavedChangesDescription =>
      'Запитувати перед закриттям BusyMark, якщо документи мають незбережені зміни.';

  @override
  String get closeUnsavedChangesTitle => 'Незбережені зміни';

  @override
  String get closeUnsavedChangesSingleMessage =>
      'Цей документ має незбережені зміни. Зберегти зміни перед закриттям BusyMark?';

  @override
  String closeUnsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count документа має незбережені зміни. Зберегти зміни перед закриттям BusyMark?',
      many:
          '$count документів мають незбережені зміни. Зберегти зміни перед закриттям BusyMark?',
      few:
          '$count документи мають незбережені зміни. Зберегти зміни перед закриттям BusyMark?',
      one:
          '$count документ має незбережені зміни. Зберегти зміни перед закриттям BusyMark?',
      zero: 'Зберегти зміни перед закриттям BusyMark?',
    );
    return '$_temp0';
  }

  @override
  String get closeUnsavedChangesCancel => 'Скасувати';

  @override
  String get closeUnsavedChangesDiscard => 'Відкинути';

  @override
  String get closeUnsavedChangesSave => 'Зберегти';

  @override
  String get currentFile => 'поточний файл';

  @override
  String get unsavedChanges => 'Незбережені зміни';

  @override
  String unsavedChangesMessage(String fileName) {
    return '$fileName містить незбережені зміни. Зберегти їх перед продовженням?';
  }

  @override
  String unsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count документа має незбережені зміни. Зберегти кожен перед продовженням?',
      many:
          '$count документів мають незбережені зміни. Зберегти кожен перед продовженням?',
      few:
          '$count документи мають незбережені зміни. Зберегти кожен перед продовженням?',
      one:
          '$count документ має незбережені зміни. Зберегти кожен перед продовженням?',
    );
    return '$_temp0';
  }

  @override
  String get fileChangedOnDisk => 'Файл змінено на диску';

  @override
  String get fileChangedOnDiskMessage =>
      'Цей файл змінився на диску з моменту відкриття. Перезаписати?';

  @override
  String get untitledMarkdownFileName => 'Без назви.md';

  @override
  String get unorderedList => 'Маркований список';

  @override
  String get orderedList => 'Упорядкований список';

  @override
  String get taskList => 'Список завдань';

  @override
  String get toggleTaskChecked => 'Позначити або зняти позначку із завдання';

  @override
  String get indentListItem => 'Збільшити відступ елемента списку';

  @override
  String get outdentListItem => 'Зменшити відступ елемента списку';

  @override
  String get blockquote => 'Блок цитати';

  @override
  String get codeBlock => 'Блок коду';

  @override
  String get codeBlockLanguage => 'Мова блоку коду';

  @override
  String get image => 'Зображення';

  @override
  String get video => 'Відео';

  @override
  String get openVideo => 'Відтворити відео';

  @override
  String get pauseVideo => 'Призупинити відео';

  @override
  String get videoUnavailable => 'Відео недоступне';

  @override
  String get videoPreview => 'Попередній перегляд відео';

  @override
  String get diagnosticWritersideVideoMissingSource =>
      'У відео відсутній атрибут src.';

  @override
  String diagnosticWritersideVideoUnsupportedSource(String source) {
    return 'Непідтримуване джерело відео: $source';
  }

  @override
  String diagnosticWritersideVideoMissingFile(String source) {
    return 'Відеофайл не існує: $source';
  }

  @override
  String diagnosticWritersideVideoMissingPreview(String preview) {
    return 'Зображення попереднього перегляду відео не існує: $preview';
  }

  @override
  String get inlineImage => 'Вбудоване зображення';

  @override
  String get table => 'Таблиця';

  @override
  String get htmlBlock => 'Блок HTML';

  @override
  String get htmlContentDefault => 'Вміст HTML';

  @override
  String get shortcutHtmlBlockDescription =>
      'Вставити або редагувати блок HTML';

  @override
  String get renderedHtml => 'Відтворений HTML';

  @override
  String get editHtml => 'Редагувати HTML';

  @override
  String get htmlSource => 'Вихідний HTML';

  @override
  String get thematicBreak => 'Горизонтальна лінія';

  @override
  String get bold => 'Жирний';

  @override
  String get italic => 'Курсив';

  @override
  String get underline => 'Підкреслення';

  @override
  String get strikethrough => 'Закреслення';

  @override
  String get inlineCode => 'Вбудований код';

  @override
  String get link => 'Посилання';

  @override
  String get hardLineBreak => 'Примусовий розрив рядка';

  @override
  String get insertBlankLine => 'Вставити порожній рядок';

  @override
  String get textStyle => 'Стиль тексту';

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
  String get deleteTable => 'Видалити таблицю';

  @override
  String tableColumnNumber(int columnNumber) {
    return 'Стовпець $columnNumber';
  }

  @override
  String get insertColumnLeft => 'Вставити стовпець зліва';

  @override
  String get insertColumnRight => 'Вставити стовпець справа';

  @override
  String get deleteColumn => 'Видалити стовпець';

  @override
  String get tableAlignmentUnspecified => 'Вирівнювання: не вказано';

  @override
  String get tableAlignmentLeft => 'Вирівнювання: ліворуч';

  @override
  String get tableAlignmentCenter => 'Вирівнювання: по центру';

  @override
  String get tableAlignmentRight => 'Вирівнювання: праворуч';

  @override
  String tableRowNumber(int rowNumber) {
    return 'Рядок $rowNumber';
  }

  @override
  String get insertRowAbove => 'Вставити рядок вище';

  @override
  String get insertRowBelow => 'Вставити рядок нижче';

  @override
  String get deleteRow => 'Видалити рядок';

  @override
  String get tableHeaderHint => 'Заголовок';

  @override
  String get tableCellHint => 'Комірка';

  @override
  String get language => 'Мова';

  @override
  String get hideEditingButtons => 'Сховати кнопки редагування';

  @override
  String get showEditingButtons => 'Показати кнопки редагування';

  @override
  String get altText => 'Альтернативний текст';

  @override
  String get editorPlaceholderText => 'текст';

  @override
  String get editorPlaceholderCode => 'код';

  @override
  String get editorPlaceholderAltText => 'альтернативний текст';

  @override
  String get describeTheImage => 'Опишіть зображення';

  @override
  String get columns => 'Стовпці';

  @override
  String get rows => 'Рядки';

  @override
  String tableHeaderNumber(int columnNumber) {
    return 'Заголовок $columnNumber';
  }

  @override
  String get tableCellDefault => 'Комірка';

  @override
  String get noImageSource => 'Немає джерела зображення';

  @override
  String get remoteImageBlocked => 'Віддалене зображення заблоковано';

  @override
  String get remoteImageBlockedTooltip =>
      'Віддалене зображення заблоковано. Натисніть, щоб переглянути параметри завантаження.';

  @override
  String get remoteImagesBlockedTitle => 'Віддалені зображення заблоковано';

  @override
  String get remoteImagesBlockedMessage =>
      'Цей документ посилається на зображення з інтернету. Їх завантаження може розкрити відомості про вашу мережу серверам, на яких розміщено зображення.';

  @override
  String get loadThisRemoteImage => 'Завантажити це зображення';

  @override
  String get remoteImageMoreOptions => 'Інші варіанти…';

  @override
  String get remoteImageMoreOptionsTitle => 'Дозволи для віддалених зображень';

  @override
  String get loadRemoteImagesInDocument =>
      'Завантажити зображення в цьому документі';

  @override
  String get remoteImageUntilClose => 'До закриття цього документа.';

  @override
  String remoteImageWorkspacePermissionDetail(String workspace) {
    return 'Дозволяє віддалені зображення в $workspace, доки не очистите дозволи робочих просторів у налаштуваннях конфіденційності.';
  }

  @override
  String get remoteImageGlobalPermissionDetail =>
      'Дозволяє віддалені зображення в усьому BusyMark, доки не вимкнете цю опцію в налаштуваннях конфіденційності.';

  @override
  String get remoteImageGlobalSettingsDetail =>
      'Дозволяє віддалені зображення в усьому BusyMark. Дозволи робочих просторів налаштовуються окремо.';

  @override
  String get loadRemoteImagesForWorkspace =>
      'Завжди дозволяти в цьому робочому просторі';

  @override
  String get alwaysLoadRemoteImages =>
      'Завжди завантажувати віддалені зображення';

  @override
  String get hideSidebar => 'Приховати бічну панель';

  @override
  String get showSidebar => 'Показати бічну панель';

  @override
  String get showPreview => 'Показати попередній перегляд';

  @override
  String get hidePreview => 'Приховати попередній перегляд';

  @override
  String get workspaceKindUnsavedMarkdown => 'Незбережений файл Markdown';

  @override
  String get workspaceKindSingleMarkdown => 'Окремий файл Markdown';

  @override
  String get workspaceKindMarkdownFolder => 'Папка Markdown';

  @override
  String get workspaceKindWritersideModule => 'Модуль Writerside';

  @override
  String get problems => 'Проблеми';

  @override
  String diagnosticCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count діагностичного повідомлення',
      many: '$count діагностичних повідомлень',
      few: '$count діагностичні повідомлення',
      one: '$count діагностичне повідомлення',
      zero: 'Немає діагностичних повідомлень',
    );
    return '$_temp0';
  }

  @override
  String get files => 'Файли';

  @override
  String get toc => 'Зміст';

  @override
  String get tocActions => 'Дії зі змістом';

  @override
  String get markdownUnsaved => 'Markdown — незбережено';

  @override
  String workspaceDetail(String kind, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлів',
      few: '$count файли',
      one: '$count файл',
    );
    return '$kind — $_temp0';
  }

  @override
  String get noFiles => 'Немає файлів';

  @override
  String get newFile => 'Новий файл';

  @override
  String get noWritersideToc => 'Немає змісту Writerside';

  @override
  String get tocSection => 'Розділ змісту';

  @override
  String get newTopic => 'Нова тема';

  @override
  String get newChildTopic => 'Нова дочірня тема';

  @override
  String get newSiblingTopic => 'Нова тема';

  @override
  String get renameTopicFile => 'Перейменувати файл теми';

  @override
  String get topicPlacement => 'Розташування у змісті';

  @override
  String get tocRoot => 'У корені змісту';

  @override
  String get afterSelectedTopic => 'Після вибраної теми';

  @override
  String get insideSelectedTopic => 'Усередині вибраної теми';

  @override
  String get pasteAfterTopic => 'Вставити після';

  @override
  String get pasteAsChildTopic => 'Вставити як дочірню тему';

  @override
  String get removeFromToc => 'Вилучити зі змісту';

  @override
  String get confirmRemoveFromTocTitle => 'Вилучити зі змісту?';

  @override
  String confirmRemoveFromTocMessage(String name) {
    return 'Вилучити $name із цього змісту? Файл теми буде збережено.';
  }

  @override
  String get confirmDeleteTopicTitle => 'Видалити файл теми?';

  @override
  String confirmDeleteTopicMessage(String name) {
    return 'Видалити файл теми $name і вилучити тему з усіх змістів? Цю дію не можна скасувати.';
  }

  @override
  String get safeDeleteTopicFile => 'Безпечно видалити файл теми…';

  @override
  String get removeTocElement => 'Вилучити елемент змісту';

  @override
  String get removeTocElements => 'Вилучити елементи змісту';

  @override
  String get reviewUsages => 'Переглянути використання';

  @override
  String get deleteTopicFile => 'Видалити файл теми';

  @override
  String get removeAction => 'Вилучити';

  @override
  String topicRemovalSummary(String topic) {
    return 'Вилучити елемент змісту «$topic»? Пов’язаний зі змістом вихідний файл не буде видалено.';
  }

  @override
  String safeDeleteTopicSummary(String topic) {
    return 'Видалити «$topic» і безпечно оновити посилання на неї в усьому цьому проєкті Writerside.';
  }

  @override
  String childTopicsPromoted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дочірньої теми буде переміщено на рівень вище.',
      many: '$count дочірніх тем буде переміщено на рівень вище.',
      few: '$count дочірні теми буде переміщено на рівень вище.',
      one: '$count дочірню тему буде переміщено на рівень вище.',
    );
    return '$_temp0';
  }

  @override
  String get topicIsHomePageRemovalWarning =>
      'Ця тема є домашньою сторінкою цього екземпляра. Виберіть іншу домашню сторінку, перш ніж видалити її зі змісту.';

  @override
  String get newHomePage => 'Нова домашня сторінка';

  @override
  String get chooseHomePage => 'Вибрати домашню сторінку';

  @override
  String get noHomePageReplacement =>
      'Додайте або прив’яжіть іншу придатну тему до цього екземпляра перед видаленням його домашньої сторінки.';

  @override
  String get topicIsStartPageRemovalWarning =>
      'Ця тема є домашньою сторінкою екземпляра. Призначте іншу домашню сторінку перед видаленням її вихідного файлу.';

  @override
  String topicUsagesCount(int count) {
    return 'Знайдено використань: $count.';
  }

  @override
  String get noBreakingTopicUsages =>
      'Посилань, які перестали б працювати, не знайдено.';

  @override
  String get topicUsagesFound =>
      'BusyMark знайшов наведені нижче посилання на цю тему.';

  @override
  String get topicUsageTocElements => 'Елементи змісту';

  @override
  String get topicUsageStartPages => 'Домашні сторінки';

  @override
  String get topicUsageTopicLinks => 'Посилання на теми';

  @override
  String get topicUsageIncludes => 'Включення';

  @override
  String usageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count використання',
      many: '$count використань',
      few: '$count використання',
      one: '$count використання',
    );
    return '$_temp0';
  }

  @override
  String get refactoringOptions => 'Параметри рефакторингу';

  @override
  String get updateUsagesAutomatically => 'Оновити використання автоматично';

  @override
  String get updateUsagesAutomaticallyDescription =>
      'Вилучити посилання зі змісту й включення та зберегти текст посилань.';

  @override
  String get manualUsageUpdatesRequired =>
      'Деякі використання потрібно змінити вручну перед цим рефакторингом.';

  @override
  String get setRedirectTo => 'Переспрямувати на:';

  @override
  String get noRedirectDescription =>
      'Не переспрямовувати стару опубліковану сторінку.';

  @override
  String get redirectTarget => 'Ціль переспрямування';

  @override
  String get remainingUsagesBlockRemoval =>
      'Перегляньте й оновіть решту використань, перш ніж продовжити, або ввімкніть автоматичне оновлення, якщо воно доступне.';

  @override
  String usagesOfTopic(String topic) {
    return 'Використання теми $topic';
  }

  @override
  String get noUsagesFound => 'Використань не знайдено';

  @override
  String get outsideSelectedInstance => 'поза вибраним екземпляром';

  @override
  String get doRefactor => 'Виконати рефакторинг';

  @override
  String get preview => 'Попередній перегляд';

  @override
  String get topicRenamePreviewTitle => 'Попередній перегляд перейменування';

  @override
  String topicRenamePathChange(String oldPath, String newPath) {
    return 'Шлях: $oldPath → $newPath';
  }

  @override
  String topicRenameIdChange(String oldId, String newId) {
    return 'ID теми: $oldId → $newId';
  }

  @override
  String topicRenameUrlChange(String instance, String oldName, String newName) {
    return 'Екземпляр $instance: $oldName → $newName';
  }

  @override
  String get topicRenameAffectedFiles => 'Змінені файли';

  @override
  String get orphanTopicTitle => 'Файл теми більше не використовується';

  @override
  String get keepTopicFile => 'Зберегти файл теми';

  @override
  String orphanTopicMessage(String topic) {
    return '«$topic» більше ніде не використовується в цьому проєкті Writerside. Видаліть файл або збережіть його для використання в іншому екземплярі.';
  }

  @override
  String get defaultNewTopicTitle => 'Нова тема';

  @override
  String get topicTitle => 'Назва теми';

  @override
  String get fileName => 'Ім’я файлу';

  @override
  String get topicTitleRequired => 'Необхідно вказати назву теми.';

  @override
  String get fileNameRequired => 'Потрібно вказати назву файлу.';

  @override
  String get rename => 'Перейменувати';

  @override
  String get confirmDeleteFileTitle => 'Видалити файл?';

  @override
  String get confirmDeleteFolderTitle => 'Видалити папку?';

  @override
  String confirmDeleteFileMessage(String name) {
    return 'Видалити $name? Цю дію не можна скасувати.';
  }

  @override
  String confirmDeleteFolderMessage(String name) {
    return 'Видалити $name і всі файли всередині? Цю дію не можна скасувати.';
  }

  @override
  String get useSingleSafeFileName =>
      'Використовуйте одну допустиму назву файлу.';

  @override
  String useExpectedExtension(String extension) {
    return 'Використовуйте розширення $extension для вибраного формату.';
  }

  @override
  String get useIdentifierCharacters =>
      'Використовуйте літери, цифри, знаки підкреслення або дефіси перед розширенням.';

  @override
  String get topicIdAlreadyExists => 'Ідентифікатор теми вже існує.';

  @override
  String get createWritersideTopicFailed =>
      'Не вдалося створити тему Writerside.';

  @override
  String get noOutline => 'Немає структури';

  @override
  String expandKind(String kind) {
    return 'Розгорнути: $kind';
  }

  @override
  String collapseKind(String kind) {
    return 'Згорнути: $kind';
  }

  @override
  String get foldKindSection => 'розділ';

  @override
  String get foldKindList => 'список';

  @override
  String get foldKindQuote => 'цитата';

  @override
  String get foldKindTag => 'тег';

  @override
  String get sourceSearchPreviousMatch => 'Попередній збіг';

  @override
  String get sourceSearchNextMatch => 'Наступний збіг';

  @override
  String get sourceSearchReplacement => 'Замінити на';

  @override
  String get sourceSearchReplaceCurrent => 'Замінити поточний збіг';

  @override
  String get sourceSearchReplaceAndFindNext => 'Замінити й знайти наступне';

  @override
  String get sourceSearchReplaceAll => 'Замінити все';

  @override
  String get workspaceReplace => 'Замінити в робочій області';

  @override
  String get reviewReplacements => 'Переглянути заміни';

  @override
  String get applyReplacements => 'Застосувати заміни';

  @override
  String get skippedFiles => 'Пропущені файли';

  @override
  String get workspaceReplaceDirtyBuffer => 'Незбережений вміст редактора';

  @override
  String get workspaceReplaceDiskContent => 'Вміст, збережений на диску';

  @override
  String selectFileMatches(int count) {
    return 'Вибрати всі збіги: $count';
  }

  @override
  String workspaceReplaceApplied(int matches, int files, int skipped) {
    return 'Замінено збігів: $matches у файлах: $files; пропущено: $skipped.';
  }

  @override
  String documentFormatWithFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · Кінцеве перенесення рядка';
  }

  @override
  String documentFormatWithoutFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · Немає кінцевого перенесення рядка';
  }

  @override
  String get normalizeLineEndings => 'Нормалізувати закінчення рядків';

  @override
  String get mixedLineEndingsSavePrompt =>
      'У документі використовуються змішані закінчення рядків. Виберіть формат.';

  @override
  String workspaceReplaceMixedLineEndings(String fileName) {
    return 'У $fileName використовуються змішані закінчення рядків. Виберіть формат перед заміною.';
  }

  @override
  String get workspaceReplaceIssueOversized => 'Завеликий файл пропущено.';

  @override
  String get workspaceReplaceIssueUnreadable =>
      'Файл, який не вдалося прочитати, пропущено.';

  @override
  String get workspaceReplaceIssueInvalidUtf8 =>
      'Файл із неприпустимим UTF-8 пропущено.';

  @override
  String get workspaceReplaceIssueTruncated =>
      'Попередній перегляд замін було скорочено.';

  @override
  String get workspaceReplaceIssueFileChanged =>
      'Файл, змінений після попереднього перегляду, пропущено.';

  @override
  String get workspaceReplaceIssueBufferChanged =>
      'Буфер редактора, змінений після попереднього перегляду, пропущено.';

  @override
  String get workspaceReplaceIssueNormalizationRequired =>
      'Перед заміною виберіть нормалізацію LF або CRLF.';

  @override
  String get workspaceReplaceIssuePartialConflict =>
      'Відкат зупинено, оскільки файл було одночасно змінено. Деякі заміни могли залишитися; витіснений вміст збережено за шляхом нижче.';

  @override
  String get workspaceReplaceIssueApplyFailed =>
      'Заміни не застосовано, оскільки перевірений набір не вдалося безпечно зберегти.';

  @override
  String externalChangesTitle(String fileName) {
    return 'Зовнішні зміни — $fileName';
  }

  @override
  String get externalFileDeleted => 'Цей файл було видалено з диска.';

  @override
  String get externalFileChanged =>
      'Цей файл змінився на диску, поки у вас були незбережені зміни.';

  @override
  String recoveredDocumentReview(String fileName) {
    return 'Відновлено незбережений вміст файлу $fileName. Перегляньте його, потім збережіть, збережіть як новий файл або відкиньте.';
  }

  @override
  String get compare => 'Порівняти';

  @override
  String get reloadFromDisk => 'Перезавантажити з диска';

  @override
  String get keepMine => 'Залишити мою версію';

  @override
  String get saveAs => 'Зберегти як';

  @override
  String get workspaceSearchIncomplete =>
      'Показано лише частину результатів. Покажіть більше або звузьте пошук.';

  @override
  String get workspaceSearchShowMore => 'Показати більше результатів';

  @override
  String get workspaceSearchSkippedFiles =>
      'Пошук неповний. Ці файли перевищують 1 MiB або їх не вдалося прочитати:';

  @override
  String get sourceLargeFileFeaturesPaused =>
      'Великий файл: підсвічування та згортання призупинено';

  @override
  String get nothingToRead => 'Немає вмісту для читання';

  @override
  String get admonition => 'Блок-примітка';

  @override
  String get quote => 'Цитата';

  @override
  String get note => 'Примітка';

  @override
  String get tip => 'Підказка';

  @override
  String get warning => 'Попередження';

  @override
  String get tabs => 'Вкладки';

  @override
  String get tab => 'Вкладка';

  @override
  String get procedure => 'Процедура';

  @override
  String get step => 'Крок';

  @override
  String get topic => 'Тема';

  @override
  String get chapter => 'Розділ';

  @override
  String couldNotOpenTarget(String target) {
    return 'Не вдалося відкрити $target';
  }

  @override
  String linkTargetNotFound(String targetPath) {
    return 'Ціль посилання не знайдено: $targetPath';
  }

  @override
  String get cannotOpenFileTypeInEditor =>
      'Файл цього типу неможливо відкрити в редакторі';

  @override
  String anchorNotFound(String anchor) {
    return 'Якір не знайдено: $anchor';
  }

  @override
  String get noProblemsFound => 'Проблем не виявлено';

  @override
  String get noResults => 'Немає результатів';

  @override
  String searchResultLine(String relativePath, int lineNumber) {
    return '$relativePath — рядок $lineNumber';
  }

  @override
  String get untitledResult => 'Результат без назви';

  @override
  String get documentKindMarkdownFile => 'Файл Markdown';

  @override
  String get documentKindWritersideMarkdownTopic => 'Markdown-тема Writerside';

  @override
  String get documentKindWritersideXmlTopic => 'XML-тема Writerside';

  @override
  String get documentKindWritersideTree => 'Дерево Writerside';

  @override
  String get documentKindConfigurationFile => 'Файл конфігурації';

  @override
  String get documentKindVariablesFile => 'Файл змінних';

  @override
  String get documentKindCategoriesFile => 'Файл категорій';

  @override
  String get documentKindResourceFile => 'Файл ресурсів';

  @override
  String workspaceErrorRecentWorkspaceUpdateFailed(String error) {
    return 'Не вдалося оновити нещодавні елементи: $error.';
  }

  @override
  String workspaceErrorOpenFailed(String error) {
    return 'Не вдалося відкрити: $error';
  }

  @override
  String workspaceErrorCreateWritersideProjectFailed(String error) {
    return 'Не вдалося створити проєкт Writerside: $error';
  }

  @override
  String workspaceErrorCreateWritersideTopicFailed(String error) {
    return 'Не вдалося створити тему Writerside: $error';
  }

  @override
  String workspaceErrorCouldNotOpenFile(String error) {
    return 'Не вдалося відкрити файл: $error';
  }

  @override
  String get workspaceErrorChooseWhereToSaveMarkdown =>
      'Виберіть, де зберегти цей файл Markdown.';

  @override
  String get workspaceErrorSaveBlockedFileChangedOnDisk =>
      'Збереження заблоковано: файл змінено на диску.';

  @override
  String workspaceErrorSaveFailed(String error) {
    return 'Не вдалося зберегти: $error';
  }

  @override
  String workspaceErrorFileOperationFailed(String error) {
    return 'Не вдалося виконати файлову операцію: $error';
  }

  @override
  String workspaceErrorValidationFailed(String error) {
    return 'Помилка перевірки: $error';
  }

  @override
  String workspaceRecoveryRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Відновлено $count незбереженого документа. Перегляньте кожен документ, перш ніж зберегти або відхилити його.',
      many:
          'Відновлено $count незбережених документів. Перегляньте кожен документ, перш ніж зберегти або відхилити його.',
      few:
          'Відновлено $count незбережені документи. Перегляньте кожен документ, перш ніж зберегти або відхилити його.',
      one:
          'Відновлено $count незбережений документ. Перегляньте кожен документ, перш ніж зберегти або відхилити його.',
    );
    return '$_temp0';
  }

  @override
  String get workspaceRecoveryWriteFailed =>
      'Не вдалося зберегти дані для відновлення. Якщо BusyMark несподівано завершить роботу, останні зміни може бути втрачено.';

  @override
  String get workspaceRecoveryRetry => 'Повторити';

  @override
  String workspaceRecoveryDamaged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Не вдалося відновити $count пошкодженого запису відновлення. Оригінальний файл відновлення збережено для перевірки; дійсні записи залишаються доступними.',
      many:
          'Не вдалося відновити $count пошкоджених записів відновлення. Оригінальний файл відновлення збережено для перевірки; дійсні записи залишаються доступними.',
      few:
          'Не вдалося відновити $count пошкоджені записи відновлення. Оригінальний файл відновлення збережено для перевірки; дійсні записи залишаються доступними.',
      one:
          'Не вдалося відновити $count пошкоджений запис відновлення. Оригінальний файл відновлення збережено для перевірки; дійсні записи залишаються доступними.',
    );
    return '$_temp0';
  }

  @override
  String errorPathDoesNotExist(String path) {
    return 'Шлях не існує: $path';
  }

  @override
  String errorTargetDirectoryNotEmpty(String path) {
    return 'Цільовий каталог уже існує та не порожній: $path';
  }

  @override
  String errorTargetPathNotDirectory(String path) {
    return 'Цільовий шлях уже існує та не є каталогом: $path';
  }

  @override
  String errorGeneratedFileAlreadyExists(String path) {
    return 'Згенерований файл уже існує: $path';
  }

  @override
  String get errorParentDirectoryRequired =>
      'Потрібно вказати батьківський каталог.';

  @override
  String errorParentDirectoryMissing(String path) {
    return 'Батьківський каталог не існує: $path';
  }

  @override
  String errorDirectoryMissing(String path) {
    return 'Каталог не існує: $path';
  }

  @override
  String errorPathAlreadyExists(String path) {
    return 'Шлях уже існує: $path';
  }

  @override
  String get errorFileNameRequired => 'Потрібна назва файлу.';

  @override
  String get errorFileNameUnsafe =>
      'Назва файлу має бути одним безпечним сегментом шляху.';

  @override
  String get errorFileOperationInvalidTarget =>
      'Не можна перемістити папку всередину самої себе.';

  @override
  String get errorFileOperationOutsideRoot =>
      'Файлова операція має виконуватися в межах робочої області.';

  @override
  String get errorFileOperationRoot =>
      'Корінь робочої області не можна змінити з дерева файлів.';

  @override
  String get errorProjectNameRequired => 'Потрібно вказати назву проєкту.';

  @override
  String get errorDirectoryNameRequired => 'Потрібно вказати назву каталогу.';

  @override
  String get errorDirectoryNameUnsafe =>
      'Назва каталогу має бути одним допустимим сегментом шляху.';

  @override
  String get errorInstanceIdInvalid =>
      'Ідентифікатор екземпляра має починатися з малої літери та містити лише малі літери, цифри, знаки підкреслення та дефіси.';

  @override
  String get errorTopicFileInvalid =>
      'Назва файлу теми має бути назвою файлу Markdown без роздільників шляху.';

  @override
  String get errorTopicTitleRequired => 'Необхідно вказати назву теми.';

  @override
  String errorWritersideModuleRootMissing(String path) {
    return 'Корінь модуля Writerside не існує: $path';
  }

  @override
  String get errorWritersideModuleNotOpen =>
      'Щоб створити тему, модуль Writerside має бути відкритим.';

  @override
  String get errorWritersideInstanceTreeMissing =>
      'У модулі Writerside немає дерева екземпляра.';

  @override
  String errorWritersideTreeFileMissing(String path) {
    return 'Файл дерева Writerside не існує: $path';
  }

  @override
  String errorTopicIdAlreadyExists(String topicId) {
    return 'Ідентифікатор теми «$topicId» вже існує в цьому модулі довідки.';
  }

  @override
  String errorTopicFileAlreadyExists(String path) {
    return 'Файл теми вже існує: $path';
  }

  @override
  String errorReferenceTopicMissing(String topic) {
    return 'Вказаної теми немає у вибраному дереві: $topic';
  }

  @override
  String get errorWritersideTocNodeMissing =>
      'Вибраного запису змісту більше не існує.';

  @override
  String get errorWritersideTocInvalidMove =>
      'Запис змісту не можна перемістити в нього самого чи в один із його дочірніх елементів.';

  @override
  String errorWritersideStartTopicDelete(String topic) {
    return 'Домашню сторінку $topic не можна видалити. Спочатку виберіть іншу домашню сторінку.';
  }

  @override
  String get errorWritersideSafeDeleteRequired =>
      'Використовуйте безпечне видалення для файлів тем Writerside.';

  @override
  String get errorWritersideTopicUsageScanFailed =>
      'Не вдалося завершити пошук використань теми. Жоден файл не змінено.';

  @override
  String get errorWritersideTopicUsagesRemain =>
      'Деякі використання теми все ще потребують уваги. Перегляньте їх, перш ніж продовжити.';

  @override
  String get errorWritersideRedirectInvalid =>
      'Вибрана ціль переспрямування більше не дійсна. Виберіть її знову.';

  @override
  String errorWritersideRollbackFailed(String paths) {
    return 'Не вдалося повністю відкотити видалення теми. Перш ніж продовжити, перевірте такі шляхи: $paths';
  }

  @override
  String errorWritersideTopicRenameIncompleteProjectIndex(
    String module,
    String count,
    String paths,
  ) {
    return 'Перейменування не може безпечно оновити всі посилання проєкту, оскільки в модулі $module не розібрано файлів тем: $count. Файли: $paths';
  }

  @override
  String get errorWritersideTopicRenameProjectBuffersDirty =>
      'У файлах проєкту Writerside є незбережені зміни. Розв’яжіть їх і підготуйте новий попередній перегляд перейменування.';

  @override
  String get errorWritersideTopicRenameProjectInventoryChanged =>
      'Набір модулів проєкту Writerside змінився. Перед рефакторингом підготуйте новий попередній перегляд перейменування.';

  @override
  String get errorTopicsRootUnsafe =>
      'Кореневий каталог тем має бути допустимим відносним каталогом.';

  @override
  String get errorTopicFileNameUnsafe =>
      'Назва файлу теми має бути одним допустимим сегментом шляху.';

  @override
  String errorTopicFileExtensionMismatch(String extension) {
    return 'Розширення файлу теми має відповідати вибраному формату ($extension).';
  }

  @override
  String get errorTopicFileNameInvalid =>
      'Назва файлу теми має містити лише літери, цифри, знаки підкреслення та дефіси.';

  @override
  String errorUnknown(String code) {
    return 'Невідома помилка: $code';
  }

  @override
  String diagnosticWorkspaceFileStatFailed(String error) {
    return 'Не вдалося прочитати метадані файлу: $error';
  }

  @override
  String get diagnosticWorkspaceScanSkipped =>
      'Виявлено велику робочу область. Деякі файли пропущено, щоб програма продовжувала швидко реагувати.';

  @override
  String diagnosticWorkspaceScanInspectFailed(String error) {
    return 'Не вдалося перевірити елемент робочої області: $error';
  }

  @override
  String get diagnosticWorkspaceFileTooLarge =>
      'Файл перевищує обмеження бета-версії для автоматичного аналізу.';

  @override
  String diagnosticWorkspaceFileReadFailed(String error) {
    return 'Не вдалося прочитати файл Markdown: $error';
  }

  @override
  String get diagnosticMarkdownAttributeMalformed =>
      'Некоректний блок атрибутів заголовка Writerside.';

  @override
  String diagnosticMarkdownHeadingDuplicateId(String id) {
    return 'Повторюваний ідентифікатор заголовка «$id».';
  }

  @override
  String get diagnosticWritersideTopicH1ConvertedToChapter =>
      'Додаткові заголовки H1 верхнього рівня розглядаються як розділи.';

  @override
  String get diagnosticWritersideMarkdownTopicMissingTitle =>
      'Markdown-тема Writerside не має заголовка H1 або заголовка у front matter.';

  @override
  String get diagnosticWritersideXmlTopicMissingTitle =>
      'XML-тема не має заголовка.';

  @override
  String diagnosticWritersideTopicFileMissingTitle(String fileName) {
    return 'Тема «$fileName» не має назви.';
  }

  @override
  String get diagnosticMarkdownFrontMatterMalformed =>
      'Блок front matter не закрито.';

  @override
  String get diagnosticMarkdownRawHtmlUnsafe => 'Небезпечний HTML-елемент.';

  @override
  String diagnosticMarkdownLinkUnresolvedTarget(String targetPath) {
    return 'Ціль посилання не існує: $targetPath';
  }

  @override
  String diagnosticMarkdownLinkUnresolvedAnchor(String anchor) {
    return 'Якір «$anchor» не існує.';
  }

  @override
  String diagnosticMarkdownImageMissingAlt(String destination) {
    return 'Для зображення «$destination» не вказано альтернативний текст.';
  }

  @override
  String diagnosticMarkdownImageMissingFile(String destination) {
    return 'Зображення не існує: $destination';
  }

  @override
  String diagnosticInvalidXml(String message) {
    return 'Некоректний XML: $message';
  }

  @override
  String get diagnosticWritersideConfigInvalidRoot =>
      'Кореневим елементом writerside.cfg має бути <ihp>.';

  @override
  String get diagnosticWritersideConfigMissingSnippetsSrc =>
      'В оголошенні snippets відсутній атрибут src.';

  @override
  String get diagnosticWritersideConfigMissingInstanceGroupsSrc =>
      'В оголошенні instance-groups відсутній атрибут src.';

  @override
  String diagnosticWritersideConfigInvalidKeymapsMode(String mode) {
    return 'Непідтримуваний режим keymaps: $mode';
  }

  @override
  String get diagnosticWritersideConfigMissingInstanceSrc =>
      'В оголошенні instance відсутній атрибут src.';

  @override
  String get diagnosticWritersideConfigMissingInstance =>
      'writerside.cfg не реєструє жодного екземпляра.';

  @override
  String get diagnosticWritersideTreeInvalidRoot =>
      'Кореневим елементом .tree має бути <instance-profile>.';

  @override
  String get diagnosticWritersideTreeMissingId =>
      'У профілі екземпляра відсутній id.';

  @override
  String diagnosticWritersideTreeIdMismatch(String id) {
    return 'Ім’я файлу дерева без розширення не відповідає ідентифікатору екземпляра «$id».';
  }

  @override
  String get diagnosticWritersideTreeMissingStartPage =>
      'В екземплярі, який не є бібліотекою, відсутній атрибут start-page.';

  @override
  String diagnosticWritersideStartPageMissing(String startPage) {
    return 'Початкова сторінка «$startPage» не існує.';
  }

  @override
  String diagnosticWritersideTreeDuplicateTopic(String topic) {
    return 'Тема «$topic» трапляється більше ніж один раз у змісті цього екземпляра.';
  }

  @override
  String get diagnosticWritersideVariableMalformedDeclaration =>
      'Оголошення змінної має містити ім’я та значення.';

  @override
  String diagnosticWritersideVariableDuplicateName(String name) {
    return 'Змінна «$name» оголошена більше одного разу.';
  }

  @override
  String get diagnosticWritersideCategoryMissingId =>
      'У категорії відсутній id.';

  @override
  String diagnosticWritersideCategoryDuplicateId(String id) {
    return 'Категорія «$id» оголошена більше одного разу.';
  }

  @override
  String diagnosticWritersideCategoryDuplicateOrder(String order) {
    return 'Порядок категорії «$order» оголошено більше одного разу.';
  }

  @override
  String get diagnosticWritersideTopicInvalidRoot =>
      'Кореневим елементом .topic має бути <topic>.';

  @override
  String get diagnosticWritersideTopicMissingRootId =>
      'В XML-темі відсутній ідентифікатор кореневого елемента.';

  @override
  String diagnosticWritersideTopicRootIdMismatch(String id, String expectedId) {
    return 'Ідентифікатор кореневого елемента XML-теми «$id» має відповідати назві файлу «$expectedId».';
  }

  @override
  String diagnosticWritersideTopicDuplicateElementId(String elementId) {
    return 'Ідентифікатор елемента «$elementId» з’являється більше одного разу.';
  }

  @override
  String get diagnosticWritersideTopicAnchorMissingHref =>
      'В елементі <a> відсутній атрибут href.';

  @override
  String get diagnosticWritersideConfigMissing =>
      'Режим Writerside потребує writerside.cfg.';

  @override
  String diagnosticWritersideConfigMissingBuildConfigDirectory(
    String relativePath,
  ) {
    return 'Вказаний каталог конфігурації збірки відсутній: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingApiSpecificationsDirectory(
    String relativePath,
  ) {
    return 'Вказаний каталог специфікацій API відсутній: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingSnippetsDirectory(
    String relativePath,
  ) {
    return 'Вказаний каталог snippets відсутній: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingVarsFile(String relativePath) {
    return 'Вказаний файл змінних відсутній: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingCategoriesFile(String relativePath) {
    return 'Вказаний файл категорій відсутній: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceGroupsFile(
    String relativePath,
  ) {
    return 'Вказаний файл груп екземплярів відсутній: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceTree(String source) {
    return 'Зареєстроване дерево екземпляра «$source» не існує.';
  }

  @override
  String diagnosticWritersideTopicReadFailed(String error) {
    return 'Не вдалося прочитати файл теми: $error';
  }

  @override
  String diagnosticWritersideDefaultTopicsDirectoryMissing(
    String relativePath,
  ) {
    return 'Каталог тем за замовчуванням відсутній: $relativePath';
  }

  @override
  String diagnosticWritersideTopicsDirectoryMissing(String relativePath) {
    return 'Налаштований каталог тем відсутній: $relativePath';
  }

  @override
  String diagnosticWritersideImagesDirectoryMissing(String relativePath) {
    return 'Налаштований каталог зображень відсутній: $relativePath';
  }

  @override
  String diagnosticWritersideTopicDuplicateId(String id) {
    return 'Ідентифікатор елемента «$id» з’являється більше одного разу.';
  }

  @override
  String diagnosticWritersideWebFileNameInvalid(
    String instanceId,
    String webFileName,
    String topic,
  ) {
    return 'Екземпляр \"$instanceId\" публікує неприпустиме ім’я вебфайлу \"$webFileName\" для теми \"$topic\".';
  }

  @override
  String diagnosticWritersideWebFileNameCollision(
    String instanceId,
    String webFileName,
    String firstTopic,
    String secondTopic,
  ) {
    return 'Екземпляр \"$instanceId\" публікує теми \"$firstTopic\" і \"$secondTopic\" під одним іменем \"$webFileName\".';
  }

  @override
  String diagnosticWritersideTreeMissingTopic(String topic) {
    return 'У змісті є посилання на відсутню тему «$topic».';
  }

  @override
  String diagnosticWritersideTreeInvalidHref(String href) {
    return 'Зовнішній href «$href» некоректний.';
  }

  @override
  String diagnosticWritersideVariableUnresolved(String name) {
    return 'Змінна «%$name%» не оголошена.';
  }

  @override
  String diagnosticWritersideTopicLinkUnresolved(String destination) {
    return 'Посилання на тему «$destination» не вказує на наявну тему.';
  }

  @override
  String diagnosticWritersideAnchorUnresolved(
    String anchor,
    String targetName,
  ) {
    return 'Якір «$anchor» не існує в «$targetName».';
  }

  @override
  String get diagnosticWritersideIncludeMissingFrom =>
      'В елементі <include> відсутній атрибут from.';

  @override
  String diagnosticWritersideIncludeSourceMissing(String from) {
    return 'Джерело include «$from» не існує.';
  }

  @override
  String diagnosticWritersideIncludeElementMissing(
    String elementId,
    String from,
  ) {
    return 'Елемент include «$elementId» не існує в «$from».';
  }

  @override
  String diagnosticWritersideCategoryUnresolved(String ref) {
    return 'Категорія seealso «$ref» не оголошена.';
  }

  @override
  String diagnosticWritersideTopicAmbiguousReference(String reference) {
    return 'Посилання на тему «$reference» неоднозначне.';
  }

  @override
  String diagnosticUnknown(String code) {
    return 'Невідоме діагностичне повідомлення: $code';
  }

  @override
  String get close => 'Закрити';

  @override
  String get git => 'Git';

  @override
  String get gitDiff => 'Відмінності Git';

  @override
  String get gitShowDiff => 'Показати відмінності';

  @override
  String gitDiffHunkRange(String oldRange, String newRange) {
    return 'старий діапазон $oldRange → новий $newRange';
  }

  @override
  String get gitDiffNoLines => 'немає рядків';

  @override
  String get gitUnavailableTitle => 'Git недоступний';

  @override
  String gitUnavailableMessage(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'other':
          'Установіть Git або налаштуйте BusyMark на використання доступного виконуваного файлу Git. $reason',
    });
    return '$_temp0';
  }

  @override
  String get gitOperationsRequireTrust =>
      'Операції Git потребують довіри до робочої області.';

  @override
  String get gitManageBranches => 'Керування гілками';

  @override
  String get gitTrustRequiredTitle =>
      'Довіряти цій робочій області під час роботи з Git?';

  @override
  String get gitTrustRequiredMessage =>
      'BusyMark може перевіряти обмежені метадані сховища без довіри. Надання довіри вмикає операції Git для цього сховища, які можуть запускати налаштовані хуки, фільтри, помічники облікових даних та засоби підписування.';

  @override
  String get gitTrustWorkspace => 'Довіряти робочій області';

  @override
  String get gitNotRepositoryTitle => 'Це не репозиторій Git';

  @override
  String get gitNotRepositoryMessage =>
      'Ця робоча область не належить до репозиторію Git.';

  @override
  String get gitInitializeRepository => 'Ініціалізувати репозиторій';

  @override
  String get gitDetachedHead => 'Відокремлений HEAD';

  @override
  String gitDetachedHeadAt(String commit) {
    return 'Відокремлений HEAD: $commit';
  }

  @override
  String get gitNoUpstream => 'Немає upstream-гілки';

  @override
  String gitAheadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count невідправленого коміта',
      many: '$count невідправлених комітів',
      few: '$count невідправлені коміти',
      one: '$count невідправлений коміт',
    );
    return '$_temp0';
  }

  @override
  String gitBehindCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Потрібно отримати $count коміта',
      many: 'Потрібно отримати $count комітів',
      few: 'Потрібно отримати $count коміти',
      one: 'Потрібно отримати $count коміт',
    );
    return '$_temp0';
  }

  @override
  String get gitClean => 'Без змін';

  @override
  String get gitConflicts => 'Конфлікти';

  @override
  String get gitChanges => 'Зміни';

  @override
  String get gitStaged => 'Індексовані';

  @override
  String get gitUnstaged => 'Неіндексовані';

  @override
  String get gitHistory => 'Історія';

  @override
  String get gitBranches => 'Гілки';

  @override
  String get gitActions => 'Дії Git';

  @override
  String get gitPull => 'Pull';

  @override
  String get gitFetch => 'Отримати';

  @override
  String get gitPush => 'Push';

  @override
  String get gitCommit => 'Зафіксувати';

  @override
  String get gitSelectForCommit => 'Додати файл до індексу';

  @override
  String get gitRemoveFromCommit => 'Вилучити файл з індексу';

  @override
  String get gitDiscard => 'Відкинути';

  @override
  String get gitOpenFile => 'Відкрити файл';

  @override
  String get gitMarkResolved => 'Позначити як розв’язаний';

  @override
  String get gitUntracked => 'Невідстежувані файли';

  @override
  String get gitCommitMessage => 'Повідомлення коміту';

  @override
  String get gitCommitSelectedFiles => 'Вибрані файли';

  @override
  String get gitCommitNoSelectedFiles =>
      'Перед створенням коміту додайте до індексу принаймні один файл.';

  @override
  String gitStagedFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count проіндексованих файлів',
      many: '$count проіндексованих файлів',
      few: '$count проіндексовані файли',
      one: '$count проіндексований файл',
    );
    return '$_temp0';
  }

  @override
  String get gitOutsideWorkspace => 'Поза робочим простором';

  @override
  String get gitCommitMessageRequired => 'Введіть повідомлення коміту.';

  @override
  String get gitCreateBranch => 'Створити гілку';

  @override
  String get gitNewBranch => 'Нова гілка';

  @override
  String get gitBranchName => 'Назва гілки';

  @override
  String get gitSwitchBranch => 'Перемкнутися';

  @override
  String get gitNoChanges => 'Немає змін';

  @override
  String get gitNoHistory => 'Немає історії';

  @override
  String get gitNoBranches => 'Немає гілок';

  @override
  String get gitNoDiff => 'Немає різниці для показу';

  @override
  String get gitBinaryFile =>
      'Двійковий файл. BusyMark не відображає двійкові патчі.';

  @override
  String gitBinaryFileInfo(int size) {
    return 'Двійковий файл ($size байтів). BusyMark не відображає двійкові патчі.';
  }

  @override
  String get gitUnsavedChangesBanner =>
      'Незбережені зміни в редакторі не буде враховано, доки ви їх не збережете.';

  @override
  String get gitConfirmDiscardTitle => 'Відкинути зміни Git?';

  @override
  String gitConfirmDiscardTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Усі індексовані та неіндексовані зміни у $count вибраних файлах з відстеженням буде скасовано, а файли буде відновлено до стану HEAD.',
      many:
          'Усі індексовані та неіндексовані зміни у $count вибраних файлах з відстеженням буде скасовано, а файли буде відновлено до стану HEAD.',
      few:
          'Усі індексовані та неіндексовані зміни у $count вибраних файлах з відстеженням буде скасовано, а файли буде відновлено до стану HEAD.',
      one:
          'Усі індексовані та неіндексовані зміни в $count вибраному файлі з відстеженням буде скасовано, а вміст буде відновлено до стану HEAD.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardUntracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вибраного невідстежуваного файла буде видалено.',
      many: '$count вибраних невідстежуваних файлів буде видалено.',
      few: '$count вибрані невідстежувані файли буде видалено.',
      one: '$count вибраний невідстежуваний файл буде видалено.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardMixed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count вибраного файла буде відновлено або видалено залежно від його статусу Git.',
      many:
          '$count вибраних файлів буде відновлено або видалено залежно від їхнього статусу Git.',
      few:
          '$count вибрані файли буде відновлено або видалено залежно від їхнього статусу Git.',
      one:
          '$count вибраний файл буде відновлено або видалено залежно від статусу Git.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmSwitchBranchTitle(String branch) {
    return 'Перемкнутися на $branch?';
  }

  @override
  String get gitConfirmSwitchBranchMessage =>
      'BusyMark перезавантажить робочу область із диска після перемикання гілки в Git.';

  @override
  String get gitConfirmPushSetUpstreamTitle => 'Налаштувати upstream-гілку?';

  @override
  String gitConfirmPushSetUpstreamMessage(String branch) {
    return 'Ця гілка не має upstream-гілки. BusyMark може надіслати гілку $branch і призначити її upstream-гілкою, якщо налаштовано рівно один віддалений репозиторій.';
  }

  @override
  String get gitProjectHistory => 'Історія проєкту';

  @override
  String get gitFileHistory => 'Історія файлу';

  @override
  String get gitFileHistoryRequiresOpenFile =>
      'Для історії файлу потрібен відкритий файл Markdown.';

  @override
  String get gitLoadMore => 'Завантажити ще';

  @override
  String get gitChangesInCommit => 'Зміни в цьому коміті';

  @override
  String get gitCompareWithCurrent => 'Порівняти з поточною версією';

  @override
  String get gitRestoreVersion => 'Відновити цю версію';

  @override
  String get gitConfirmRestoreTitle => 'Відновити цю версію файлу?';

  @override
  String get gitConfirmRestoreMessage =>
      'BusyMark замінить поточний файл робочого дерева вибраною версією з коміту. Відновлений файл залишиться неіндексованим.';

  @override
  String get gitCommitActions => 'Дії з комітом';

  @override
  String get gitResetCurrentBranchToHere => 'Скинути поточну гілку сюди…';

  @override
  String gitResetCurrentBranchTitle(String branch, String commit) {
    return 'Скинути $branch на $commit?';
  }

  @override
  String gitResetCurrentBranchMessage(String branch, String commit) {
    return 'Гілку $branch буде переміщено на коміт $commit. Виберіть, як Git має оновити індекс і робоче дерево.';
  }

  @override
  String get gitReset => 'Скинути';

  @override
  String get gitResetModeSoft => 'Soft';

  @override
  String get gitResetModeSoftDescription =>
      'Перемістити лише гілку. Залишити індекс і робоче дерево без змін; відмінності від вибраного коміту залишаться індексованими.';

  @override
  String get gitResetModeMixed => 'Mixed';

  @override
  String get gitResetModeMixedDescription =>
      'Перемістити гілку й скинути індекс. Залишити робоче дерево без змін, а відмінності — неіндексованими.';

  @override
  String get gitResetModeHard => 'Hard';

  @override
  String get gitResetModeHardDescription =>
      'Перемістити гілку й скинути індекс і робоче дерево. Відстежувані зміни буде відкинуто; не відстежувані файли, що заважають операції, може бути видалено.';

  @override
  String get gitResetModeKeep => 'Keep';

  @override
  String get gitResetModeKeepDescription =>
      'Перемістити гілку й скинути відстежувані файли, зберігши локальні зміни. Git перерве операцію, якщо ці зміни конфліктують зі скиданням.';

  @override
  String gitAdditionsDeletions(int additions, int deletions) {
    return '+$additions -$deletions';
  }

  @override
  String get fileActions => 'Дії з файлом';

  @override
  String get actions => 'Дії';

  @override
  String get gitStatusAdded => 'Додано';

  @override
  String get gitStatusDeleted => 'Видалено';

  @override
  String get gitStatusRenamed => 'Перейменовано';

  @override
  String get gitStatusCopied => 'Скопійовано';

  @override
  String get gitStatusUntracked => 'Не відстежується';

  @override
  String get gitStatusConflicted => 'Конфлікт';

  @override
  String get gitStatusIgnored => 'Проігноровано';

  @override
  String get gitStatusTypeChanged => 'Тип змінено';

  @override
  String get gitStatusModified => 'Змінено';

  @override
  String get gitStatusUnknown => 'Невідомо';

  @override
  String get gitErrorUnavailable => 'Git недоступний.';

  @override
  String get gitErrorNotRepository =>
      'Ця робоча область не є репозиторієм Git.';

  @override
  String get gitErrorUnsafePath => 'BusyMark заблокував небезпечний шлях Git.';

  @override
  String get gitErrorInvalidBranchName => 'Введіть припустиму назву гілки.';

  @override
  String get gitErrorNoRemote => 'Віддалений репозиторій Git не налаштовано.';

  @override
  String get gitErrorNoUpstream => 'Upstream-гілку не налаштовано.';

  @override
  String get gitErrorMultipleRemotes =>
      'Налаштовано кілька віддалених репозиторіїв. Ця версія BusyMark не дає змоги вибрати upstream-гілку; налаштуйте її поза програмою.';

  @override
  String get gitErrorDirtyWorkspace =>
      'Перед перемиканням гілки збережіть або відкиньте зміни в редакторі BusyMark.';

  @override
  String get gitErrorResetDirtyWorkspace =>
      'Збережіть або відкиньте зміни в редакторі BusyMark перед скиданням поточної гілки.';

  @override
  String get gitErrorRestoreStagedFile =>
      'Приберіть файл з індексу перед відновленням попередньої версії.';

  @override
  String get gitErrorResetDetachedHead =>
      'Перейдіть на гілку перед її скиданням.';

  @override
  String get gitErrorDiverged =>
      'Гілка розійшлася з upstream-гілкою. Виконайте злиття або rebase поза цією версією BusyMark.';

  @override
  String get gitErrorAuthorIdentity =>
      'Перед створенням коміту Git потребує ім’я та адресу електронної пошти автора.';

  @override
  String get gitAuthorIdentityTitle => 'Дані автора Git';

  @override
  String get gitAuthorIdentityMessage =>
      'Введіть дані, які Git має записувати в комітах. BusyMark збереже їх і повторить цей коміт.';

  @override
  String get gitAuthorName => 'Ім’я';

  @override
  String get gitAuthorEmail => 'Електронна пошта';

  @override
  String get gitAuthorIdentityGlobal => 'Використовувати для всіх репозиторіїв';

  @override
  String get gitAuthorIdentityGlobalDescription =>
      'Під час установлення через Snap це стосується репозиторіїв, відкритих у BusyMark.';

  @override
  String get gitSaveIdentityAndCommit => 'Зберегти й створити коміт';

  @override
  String get gitErrorAuthentication => 'Не вдалося автентифікуватися в Git.';

  @override
  String get gitErrorNetwork => 'Не вдалося виконати мережеву операцію Git.';

  @override
  String get gitErrorConflict => 'Git повідомив про нерозв’язані конфлікти.';

  @override
  String get gitErrorCommandFailed => 'Не вдалося виконати команду Git.';

  @override
  String get syntaxReference => 'Довідник із синтаксису';

  @override
  String get syntaxReferenceMarkdownBlocks => 'Блоки Markdown';

  @override
  String get syntaxReferenceMarkdownBlocksDescription =>
      'Блокові структури, що підтримуються у вихідному Markdown і попередньому перегляді.';

  @override
  String get syntaxReferenceInlineFormatting => 'Вбудований Markdown';

  @override
  String get syntaxReferenceInlineFormattingDescription =>
      'Форматування всередині абзаців, елементів списків і комірок таблиць.';

  @override
  String get syntaxReferenceRawHtmlBlocks => 'Блоки необробленого HTML';

  @override
  String get syntaxReferenceRawHtmlBlocksDescription =>
      'Безпечні блокові HTML-теги, що відображаються через віджети перегляду BusyMark.';

  @override
  String get syntaxReferenceRawHtmlInline => 'Вбудовані HTML-теги';

  @override
  String get syntaxReferenceRawHtmlInlineDescription =>
      'Безпечні вбудовані HTML-теги відображаються без показу самих тегів.';

  @override
  String get syntaxReferenceHeadings => 'Заголовки';

  @override
  String get syntaxReferenceParagraphs => 'Абзаци';

  @override
  String get syntaxReferenceLists => 'Списки';

  @override
  String get syntaxReferenceHtmlContainers => 'Контейнери';

  @override
  String get syntaxReferenceHtmlTextBlocks => 'Текстові блоки';

  @override
  String get syntaxReferenceHtmlFigures => 'Фігури та зображення';

  @override
  String get syntaxReferenceHtmlPreformatted => 'Попередньо форматований код';

  @override
  String get syntaxReferenceHtmlDisclosure => 'Розкривні блоки';

  @override
  String get syntaxReferenceHtmlDescriptionLists => 'Списки описів';

  @override
  String get syntaxReferenceHtmlFormattingTags => 'Теги форматування';

  @override
  String get syntaxReferenceHtmlInlineCodeTags => 'Вбудовані теги коду';

  @override
  String get syntaxReferenceHtmlNeutralInlineTags => 'Семантичні текстові теги';

  @override
  String get syntaxReferenceSanitizedPreviewDescription =>
      'Дозволений HTML перетворюється на блоки перегляду BusyMark, а не відтворюється в браузері.';

  @override
  String get syntaxReferenceSourcePreservedDescription =>
      'Незмінений необроблений HTML зберігається точно як вихідний текст.';

  @override
  String get syntaxReferenceMarkdownInsideHtmlDescription =>
      'Markdown-розмітка всередині необробленого HTML відображається як звичайний текст.';

  @override
  String get syntaxReferenceBlockedContentDescription =>
      'Скрипти, стилі, фрейми, форми, SVG, MathML, події та небезпечні атрибути блокуються.';

  @override
  String get syntaxReferenceSafeUrlsDescription =>
      'Посилання дозволяють http, https, mailto, tel, відносні URL і фрагменти; небезпечні схеми блокуються.';

  @override
  String get syntaxReferenceCategory => 'Категорія';

  @override
  String get syntaxReferenceCategoryHtml => 'HTML';

  @override
  String get syntaxReferenceCategoryDiagramsAndApi => 'Діаграми й API';

  @override
  String get syntaxReferenceCategoryMathematics => 'Математика';

  @override
  String get syntaxReferenceExample => 'Приклад';

  @override
  String get syntaxReferenceIdentifiers => 'Ідентифікатори й псевдоніми';

  @override
  String get syntaxReferenceScope => 'Область застосування';

  @override
  String get syntaxReferenceLimitation => 'Обмеження BusyMark';

  @override
  String get syntaxReferenceOfficialDocumentation => 'Офіційна документація';

  @override
  String get syntaxReferenceScopeWritersideMarkdown =>
      'Лише Markdown Writerside';

  @override
  String get syntaxReferenceScopeWritersideMarkdownAndXml =>
      'Лише Markdown Writerside і XML Writerside';

  @override
  String get syntaxReferenceMarkdownDescription =>
      'Основні форми Markdown, які BusyMark дає змогу створювати й переглядати.';

  @override
  String get syntaxReferenceParagraphExample => 'Абзац тексту.';

  @override
  String get syntaxReferenceTableLimitation =>
      'Таблиці використовують синтаксис із вертикальними рисками GitHub Flavored Markdown.';

  @override
  String get syntaxReferenceHardBreakIdentifiers =>
      'два пробіли в кінці рядка, \\, <br>';

  @override
  String get syntaxReferenceHtmlDescription =>
      'BusyMark приймає обмежену безпечну підмножину необробленого HTML у вихідному тексті Markdown.';

  @override
  String get syntaxReferenceDiagramsDescription =>
      'Огороджені блоки Mermaid, PlantUML, D2 й OpenAPI працюють у вихідному тексті Markdown. Регістр ідентифікаторів не враховується, а BusyMark зберігає початкове написання.';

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
      'Використовуйте огороджений вміст YAML або JSON. BusyMark не вважає довільний цілий документ YAML або JSON довідником OpenAPI.';

  @override
  String get syntaxReferenceSemanticDiagramBlocks =>
      'Семантичні блоки коду діаграм';

  @override
  String get syntaxReferenceSemanticDiagramLimitation =>
      'Семантичні форми code-block і src підтримують Mermaid, PlantUML і D2, але не OpenAPI, і лише в проєктах Writerside.';

  @override
  String get syntaxReferenceReferencedDiagramSource =>
      'Посилання на джерело діаграми';

  @override
  String get syntaxReferenceReferencedDiagramLimitation =>
      'Шляхи мають бути відносними й залишатися у відкритому проєкті Writerside; огороджена форма з src працює лише в Markdown Writerside.';

  @override
  String get syntaxReferenceMathematicsDescription =>
      'BusyMark підтримує вирази TeX, але не повні документи TeX або LaTeX.';

  @override
  String get syntaxReferenceInlineMath => 'Вбудована формула';

  @override
  String get syntaxReferenceGithubMath =>
      'Формула GitHub із доларом і зворотною лапкою';

  @override
  String get syntaxReferenceDisplayMath => 'Викладна формула';

  @override
  String get syntaxReferenceMathFence => 'Огороджений блок math';

  @override
  String get syntaxReferenceTexFence => 'Огороджений блок tex';

  @override
  String get syntaxReferenceMathDelimitersLimitation =>
      'BusyMark не розпізнає \\(...\\) і \\[...\\] як математичні роздільники Markdown.';

  @override
  String get syntaxReferenceTexFenceLimitation =>
      'Поза режимом Writerside блок tex залишається звичайним блоком коду.';

  @override
  String get syntaxReferenceWritersideMathElement => 'Елемент math Writerside';

  @override
  String get syntaxReferenceWritersideMathElementLimitation =>
      'Елемент math — це семантичний синтаксис Writerside, а не дозволений необроблений HTML MathML.';

  @override
  String get syntaxReferenceSemanticTexBlock => 'Семантичний блок коду TeX';

  @override
  String get syntaxReferenceWritersideDescription =>
      'Ці окремі розширення інтерпретуються лише у відкритих проєктах Writerside.';

  @override
  String get syntaxReferenceAdmonitionBlockquote => 'Цитата-примітка';

  @override
  String get syntaxReferenceAdmonitionLimitation =>
      'Звичайна блокова цитата стає порадою в Markdown Writerside, а у звичайному Markdown залишається цитатою.';

  @override
  String get syntaxReferenceSemanticAdmonitions => 'Семантичні примітки';

  @override
  String get syntaxReferenceSemanticMarkupLimitation =>
      'Звичайний Markdown не інтерпретує ці семантичні елементи Writerside.';

  @override
  String get syntaxReferenceCollapsibleHeading => 'Згортаний заголовок';

  @override
  String get syntaxReferenceCollapsibleCode => 'Згортаний блок коду';

  @override
  String get syntaxReferenceSemanticCollapsibles =>
      'Семантичний згортаний вміст';

  @override
  String get syntaxReferenceSemanticCollapsiblesLimitation =>
      'BusyMark підтримує згортані форми chapter, procedure, code-block і списку визначень, але не весь каталог Writerside.';

  @override
  String get syntaxReferenceSemanticCodeBlocks =>
      'Семантичні блоки коду для формул і діаграм';

  @override
  String get syntaxReferenceVideo => 'Відео Writerside';

  @override
  String get syntaxReferenceVideoLimitation =>
      'Локальне відео використовує локальне зображення preview-src; розміщені відео повинні мати підтримувані HTTPS-адреси YouTube або Vimeo.';

  @override
  String get exportAsPdf => 'Експортувати як PDF';

  @override
  String get pdfExportDescription =>
      'Виберіть макет сторінки для охайного автономного PDF-файлу.';

  @override
  String get pdfRemoteImagesNote =>
      'Віддалені зображення під час експорту не завантажуються. Доступні локальні зображення буде додано.';

  @override
  String get pdfPageSize => 'Розмір сторінки';

  @override
  String get pdfPageSizeA4 => 'A4';

  @override
  String get pdfPageSizeLetter => 'US Letter';

  @override
  String get pdfOrientation => 'Орієнтація';

  @override
  String get pdfPortrait => 'Книжкова';

  @override
  String get pdfLandscape => 'Альбомна';

  @override
  String get pdfMargins => 'Поля';

  @override
  String get pdfMarginNarrow => 'Вузькі';

  @override
  String get pdfMarginNormal => 'Звичайні';

  @override
  String get pdfMarginWide => 'Широкі';

  @override
  String get pdfIncludePageNumbers => 'Додати номери сторінок';

  @override
  String get export => 'Експортувати';

  @override
  String get exportFormat => 'Формат виведення';

  @override
  String get exportingPdf => 'Експорт PDF…';

  @override
  String get fileTypePdf => 'Документ PDF';

  @override
  String pdfExported(String fileName) {
    return 'Файл $fileName експортовано.';
  }

  @override
  String pdfExportedWithWarnings(String fileName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count попередженнями',
      many: '$count попередженнями',
      few: '$count попередженнями',
      one: '$count попередженням',
    );
    return '$fileName експортовано з $_temp0.';
  }

  @override
  String get pdfExportUnavailable =>
      'Компонент експорту PDF відсутній. Перевстановіть BusyMark і повторіть спробу.';

  @override
  String get pdfExportTimedOut =>
      'Експорт PDF тривав надто довго й був зупинений.';

  @override
  String get pdfExportFailed =>
      'BusyMark не вдалося експортувати цей документ як PDF.';

  @override
  String get visualizationRendering => 'Візуалізація…';

  @override
  String get visualizationStale =>
      'Відображається останній коректний результат';

  @override
  String get visualizationShowSource => 'Показати вихідний код';

  @override
  String get visualizationShowRender => 'Показати результат';

  @override
  String get visualizationFitWidth => 'Припасувати до ширини';

  @override
  String get visualizationSaveImage => 'Зберегти зображення';

  @override
  String get visualizationCopyImage => 'Копіювати зображення';

  @override
  String get visualizationImageCopied => 'Зображення скопійовано';

  @override
  String get visualizationOpenApiReference => 'Відкрити довідник API';

  @override
  String get visualizationValid => 'Коректно';

  @override
  String get visualizationInvalid => 'Некоректно';

  @override
  String get visualizationServers => 'Сервери';

  @override
  String get visualizationPaths => 'Шляхи';

  @override
  String get visualizationOperations => 'Операції';

  @override
  String get visualizationTags => 'Теги';

  @override
  String get visualizationNoOperations => 'Відповідних операцій не знайдено';

  @override
  String get visualizationSearchOperations => 'Пошук операцій';

  @override
  String get visualizationRenderFailed =>
      'Не вдалося відобразити цю візуалізацію.';

  @override
  String get visualizationRetry => 'Повторити';

  @override
  String visualizationSaved(String fileName) {
    return 'Файл $fileName збережено';
  }

  @override
  String get shortcutExportPdfDescription =>
      'Експортувати активний документ або модуль Writerside як PDF.';

  @override
  String get instances => 'Екземпляри';

  @override
  String get newInstance => 'Новий екземпляр';

  @override
  String get newTocLibrary => 'Нова бібліотека змісту';

  @override
  String get editInstance => 'Змінити екземпляр';

  @override
  String get openTocFile => 'Відкрити файл змісту';

  @override
  String get createInstance => 'Створити екземпляр';

  @override
  String get createTocLibrary => 'Створити бібліотеку змісту';

  @override
  String get instanceContent => 'Вміст';

  @override
  String get instanceContentSource => 'Створити з';

  @override
  String get emptyInstance => 'Порожній екземпляр';

  @override
  String get markdownFiles => 'Локальні файли Markdown';

  @override
  String get chooseMarkdownFolder => 'Вибрати папку Markdown';

  @override
  String get errorWritersideInstanceImportSourceRequired =>
      'Виберіть папку, що містить файли Markdown.';

  @override
  String get instanceAppearance => 'Вигляд';

  @override
  String get instanceColor => 'Колір піктограми';

  @override
  String get instanceVersion => 'Версія';

  @override
  String instanceVersionInherited(String version) {
    return 'Коли це поле порожнє, використовується версія проєкту $version.';
  }

  @override
  String get instanceWebPath => 'Вебшлях';

  @override
  String get instanceStatus => 'Стан';

  @override
  String get instanceStatusRelease => 'Випуск';

  @override
  String get instanceStatusEap => 'Ранній доступ';

  @override
  String get instanceStatusDeprecated => 'Застарілий';

  @override
  String get allowSearchEngineIndexing =>
      'Дозволити індексацію пошуковими системами';

  @override
  String get allowSearchEngineIndexingDescription =>
      'Дозволити зовнішнім пошуковим системам індексувати цей результат.';

  @override
  String get offlineArtifact => 'Пакунок для автономної роботи';

  @override
  String get offlineArtifactDescription =>
      'Додати ресурси, щоб зібрана документація була самодостатньою.';

  @override
  String get instanceOutputSettings => 'Налаштування результату';

  @override
  String get markdownImportSource => 'Джерело Markdown';

  @override
  String get markdownImportFiles => 'Файли Markdown';

  @override
  String get selectNone => 'Зняти всі позначки';

  @override
  String markdownFilesFound(int count) {
    return 'Знайдено файлів Markdown: $count';
  }

  @override
  String get noMarkdownFilesFound =>
      'У цьому каталозі файлів Markdown не знайдено.';

  @override
  String get copyReferencedMedia => 'Копіювати використані медіафайли';

  @override
  String get copyReferencedMediaDescription =>
      'Копіювати локальні зображення й відео, на які посилаються вибрані файли, зі збереженням відносних шляхів.';

  @override
  String get instanceIdRenameWarningTitle =>
      'Перейменувати ідентифікатор екземпляра?';

  @override
  String instanceIdRenameWarning(String oldId, String newId) {
    return 'BusyMark перейменує файл .tree й оновить посилання проєкту Writerside з «$oldId» на «$newId». Скрипти публікації не змінюються — їх потрібно оновити окремо.';
  }

  @override
  String get renameAndUpdateReferences => 'Перейменувати й оновити посилання';

  @override
  String get tocLibraryDescription =>
      'Бібліотека змісту зберігає повторно використовувані розділи й не створює власного результату.';

  @override
  String get defaultTocLibraryName => 'Спільний зміст';

  @override
  String get instanceColorAutomatic => 'Автоматично';

  @override
  String get instanceColorBlue => 'Синій';

  @override
  String get instanceColorGreen => 'Зелений';

  @override
  String get instanceColorOrange => 'Помаранчевий';

  @override
  String get instanceColorPurple => 'Фіолетовий';

  @override
  String get instanceColorRed => 'Червоний';

  @override
  String get instanceColorTeal => 'Бірюзовий';

  @override
  String get instanceColorYellow => 'Жовтий';

  @override
  String get errorWritersideInstanceNameRequired => 'Введіть назву екземпляра.';

  @override
  String errorWritersideInstanceIdExists(String id) {
    return 'Екземпляр з ідентифікатором «$id» уже існує.';
  }

  @override
  String errorWritersideInstanceTreeExists(String path) {
    return 'Дерево екземпляра вже існує: $path';
  }

  @override
  String errorWritersideInstanceImportSourceMissing(String path) {
    return 'Каталог джерела Markdown не існує: $path';
  }

  @override
  String get errorWritersideInstanceImportSelectionRequired =>
      'Виберіть принаймні один файл Markdown для імпорту.';

  @override
  String errorWritersideInstanceImportFileInvalid(String path) {
    return 'Це не придатний для читання файл Markdown усередині вибраного джерела: $path';
  }

  @override
  String errorWritersideInstanceImportTargetExists(String path) {
    return 'Імпорт перезапише наявний файл проєкту: $path';
  }

  @override
  String get errorWritersideInstanceFilesChanged =>
      'Файли екземпляра змінилися на диску. Перегляньте їх і повторіть спробу.';

  @override
  String errorWritersideInstanceRollbackFailed(String paths) {
    return 'BusyMark не вдалося повністю відкотити зміну екземпляра. Перегляньте ці файли, перш ніж продовжити: $paths';
  }

  @override
  String get errorWritersideInstanceLibraryImport =>
      'Бібліотека змісту не може імпортувати теми Markdown.';

  @override
  String get errorWritersideInstanceWebPathInvalid =>
      'Вебшлях має складатися з одного рядка.';

  @override
  String get errorWritersideInstanceConfigurationInvalid =>
      'Конфігурація екземпляра Writerside некоректна. Виправте її діагностичні повідомлення й повторіть спробу.';

  @override
  String get errorWritersideInstanceTemporaryFile =>
      'BusyMark не вдалося безпечно підготувати зміни екземпляра.';

  @override
  String diagnosticWritersideTreeInvalidStatus(String status) {
    return 'Невідомий стан екземпляра «$status». Використовуйте release, eap або deprecated.';
  }

  @override
  String diagnosticWritersideDuplicateInstanceId(String id) {
    return 'Ідентифікатор екземпляра «$id» використовується в кількох файлах дерева.';
  }

  @override
  String get diagnosticWritersideBuildProfilesInvalidRoot =>
      'Кореневим елементом buildprofiles.xml має бути <buildprofiles>.';

  @override
  String diagnosticWritersideBuildProfilesInvalidBoolean(
    String name,
    String value,
  ) {
    return 'Значення $name «$value» має бути true або false.';
  }

  @override
  String get diagnosticWritersideBuildProfileMissingInstance =>
      'Елемент <build-profile> має вказувати ідентифікатор екземпляра.';

  @override
  String get diagnosticWritersideTreeInvalidInclude =>
      'Елемент дерева <include> має вказувати й from, і element-id.';

  @override
  String get diagnosticWritersideTreeMissingSnippetId =>
      'Елемент дерева <snippet> має вказувати id.';

  @override
  String get diagnosticWritersideTreeInvalidCrossInstanceReference =>
      'Міжекземплярне посилання змісту має вказувати й ref, і in.';

  @override
  String get diagnosticWritersideTreeConflictingTargets =>
      'Елемент змісту не може одночасно посилатися на кілька тем, посилань, адрес або перенаправлень.';

  @override
  String diagnosticWritersideTreeDuplicateElementId(String id) {
    return 'Ідентифікатор елемента дерева «$id» оголошено кілька разів.';
  }

  @override
  String get diagnosticWritersideInstanceGroupsInvalidRoot =>
      'Кореневим елементом файлу груп екземплярів має бути <instance-groups>.';

  @override
  String get diagnosticWritersideInstanceGroupInvalid =>
      'Група екземплярів має вказувати непорожній ідентифікатор і список екземплярів.';

  @override
  String diagnosticWritersideInstanceGroupDuplicateId(String id) {
    return 'Ідентифікатор групи екземплярів «$id» оголошено кілька разів.';
  }

  @override
  String diagnosticWritersideExternalTreeInclude(
    String source,
    String id,
    String origin,
  ) {
    return 'Включення змісту «$source#$id» належить зовнішньому модулю «$origin» і не може бути розгорнуте в цій робочій області.';
  }

  @override
  String diagnosticWritersideTreeIncludeElementMissing(
    String source,
    String id,
  ) {
    return 'Елемент дерева «$id» відсутній у зареєстрованому дереві «$source».';
  }

  @override
  String diagnosticWritersideTreeCircularInclude(String source, String id) {
    return 'Включення дерева «$source#$id» створює цикл.';
  }

  @override
  String diagnosticWritersideUnknownInstanceGroup(String group) {
    return 'Умова екземпляра посилається на невідому групу «@$group».';
  }

  @override
  String diagnosticWritersideReferenceInstanceMissing(String instance) {
    return 'Міжекземплярне посилання вказує на невідомий екземпляр «$instance».';
  }

  @override
  String diagnosticWritersideReferenceTopicMissing(
    String topic,
    String instance,
  ) {
    return 'Теми «$topic» немає у вказаному екземплярі «$instance».';
  }

  @override
  String get download => 'Завантажити';

  @override
  String get exportWritersideAsPdf => 'Експорт Writerside у PDF';

  @override
  String get writersidePdfContent => 'Вміст експорту';

  @override
  String get writersidePdfPage => 'Сторінка';

  @override
  String get exportingWritersidePdf => 'Експорт PDF Writerside…';

  @override
  String get ai => 'ШІ';

  @override
  String get aiLocalOllama => 'Локальний Ollama';

  @override
  String get aiDisabled => 'Вимкнено';

  @override
  String get aiExplicitEditingDescription =>
      'Редагування за допомогою ШІ запускається лише явно. BusyMark надсилає вибраному постачальнику тільки показаний контекст і ніколи не застосовує пропозицію без перевірки.';

  @override
  String get aiProvider => 'Постачальник ШІ';

  @override
  String get aiDefaultProvider => 'Постачальник за замовчуванням';

  @override
  String get aiConfigureProvider => 'Налаштувати постачальника';

  @override
  String get aiChooseProvider => 'Виберіть постачальника ШІ';

  @override
  String get aiOllamaEndpoint => 'Кінцева точка Ollama';

  @override
  String get aiOllamaModel => 'Модель Ollama';

  @override
  String get aiTestConnection => 'Перевірити підключення';

  @override
  String get aiTestingConnection => 'Перевірка…';

  @override
  String aiConnectionReady(int count) {
    return 'Підключено. Знайдено встановлених моделей: $count.';
  }

  @override
  String get aiNoModels => 'Модель не вибрана.';

  @override
  String get aiConnectionFailed =>
      'BusyMark не вдалося перевірити генерування тексту за допомогою ШІ.';

  @override
  String get aiConfigureFirst =>
      'Увімкніть постачальника ШІ та перевірте модель у розділі «Налаштування → ШІ».';

  @override
  String get aiEditWithAi => 'Редагувати за допомогою ШІ';

  @override
  String get aiRefineWithAi => 'Покращити за допомогою ШІ';

  @override
  String get aiInstruction => 'Інструкція';

  @override
  String get aiChangeTarget => 'Вміст для змінення';

  @override
  String get aiSharedContext => 'Переданий контекст';

  @override
  String get aiTargetSelection => 'Вибраний вміст';

  @override
  String get aiTargetInsertAfterBlock => 'Вставити після поточного блоку';

  @override
  String get aiTargetCurrentBlock => 'Поточний блок';

  @override
  String get aiTargetCurrentSection => 'Поточний розділ';

  @override
  String get aiTargetCompleteDocument => 'Увесь документ';

  @override
  String get aiContextNone => 'Без контексту документа';

  @override
  String get aiContextSelection => 'Вибраний вміст';

  @override
  String get aiContextCurrentBlock => 'Поточний блок';

  @override
  String get aiContextCurrentSection => 'Поточний розділ';

  @override
  String get aiContextCompleteDocument => 'Увесь документ';

  @override
  String get aiGenerating => 'Створення пропозиції…';

  @override
  String get aiProposal => 'Пропозиція ШІ';

  @override
  String get aiGenerateProposal => 'Створити пропозицію';

  @override
  String aiContextDisclosure(int count) {
    return 'Вибраний постачальник отримає $count символів із показаного контексту.';
  }

  @override
  String get aiOriginal => 'Початковий текст';

  @override
  String get aiSuggested => 'Пропозиція';

  @override
  String get aiApplyProposal => 'Застосувати пропозицію';

  @override
  String aiTokenUsage(int input, int output) {
    return 'Вхідні токени: $input · вихідні токени: $output';
  }

  @override
  String get aiStaleProposal =>
      'Документ змінився під час створення цієї пропозиції. Запустіть дію ще раз.';

  @override
  String get gitAiStagedChangesChanged =>
      'Індексовані зміни змінилися під час створення цього повідомлення коміту. Запустіть дію ще раз.';

  @override
  String get aiViewContext => 'Показати надісланий контекст';

  @override
  String get aiReviewExactContent => 'Переглянути точний вміст';

  @override
  String get aiContentToChange => 'Вміст для зміни';

  @override
  String get aiContentSentToAi => 'Вміст, що надсилається ШІ';

  @override
  String get aiApiKey => 'Ключ API';

  @override
  String get aiApiKeyEnterHint => 'Введіть ключ API постачальника';

  @override
  String get aiReplaceApiKey => 'Замінити ключ API';

  @override
  String get aiSaveApiKey => 'Додати ключ API';

  @override
  String get aiRemoveApiKey => 'Видалити ключ API';

  @override
  String get aiCredentialSaved =>
      'Ключ API збережено в системному сховищі облікових даних.';

  @override
  String get aiCredentialRemoved => 'Збережений ключ API видалено.';

  @override
  String get aiModelRouting => 'Вибір моделі';

  @override
  String get aiAutomaticRouting => 'Автоматично за завданням';

  @override
  String get aiFixedModelRouting => 'Використовувати вибрану модель';

  @override
  String get aiPreferredModel => 'Бажана модель';

  @override
  String get aiModel => 'Модель';

  @override
  String aiUsageThisMonth(int requests, int input, int output) {
    return '$requests запитів · $input вхідних токенів · $output вихідних токенів';
  }

  @override
  String aiCloudConsentTitle(String provider) {
    return 'Надіслати вміст постачальнику $provider?';
  }

  @override
  String aiCloudConsentEnable(String provider) {
    return 'Увімкнути $provider';
  }

  @override
  String get aiCloudConsentMessage =>
      'Надсилається лише вміст, показаний у кожному діалозі перевірки ШІ. Запити не зберігають стан, пропозиції потребують перевірки, а ключ API зберігається в системному сховищі облікових даних Linux.';

  @override
  String aiCloudConsentRequired(String provider) {
    return 'Спочатку підтвердьте передавання даних постачальнику $provider у розділі «Налаштування → ШІ».';
  }

  @override
  String aiGenerationVerified(String model, int count) {
    return 'Генерування за допомогою $model перевірено. Доступно сумісних моделей: $count.';
  }

  @override
  String get aiColdStartObserved =>
      'Виявлено холодний запуск локальної моделі.';

  @override
  String get aiNoCompatibleModels =>
      'Немає доступної сумісної моделі генерування тексту.';

  @override
  String get aiEnableProvider => 'Спочатку ввімкніть постачальника ШІ.';

  @override
  String get aiDraftCommitMessage => 'Створити чернетку повідомлення коміту';

  @override
  String get aiDrafting => 'Створення чернетки…';

  @override
  String get aiDraftWithAi => 'Створити чернетку за допомогою ШІ';

  @override
  String diagnosticMarkdownHeadingSkippedLevel(int level, int previousLevel) {
    return 'Після заголовка рівня $previousLevel іде рівень $level; перевірте вкладеність розділів.';
  }

  @override
  String get diagnosticMarkdownLinkEmptyText =>
      'Текст посилання порожній; укажіть доступну назву, що описує його призначення.';

  @override
  String diagnosticMarkdownLinkReviewText(String text) {
    return 'Перевірте, чи описує текст посилання «$text» його призначення в контексті.';
  }

  @override
  String get diagnosticMarkdownTableEmptyHeader =>
      'Заголовки таблиці мають позначати стовпці; заповніть кожен порожній заголовок.';

  @override
  String get mathRenderFailed => 'Не вдалося відобразити математичний вираз.';

  @override
  String get inlineMath => 'Формула в рядку';

  @override
  String get displayMath => 'Формула окремим блоком';

  @override
  String get goToDeclaration => 'Перейти до оголошення';

  @override
  String get findUsages => 'Знайти використання';

  @override
  String get cannotRenameSymbol =>
      'Неможливо безпечно перейменувати символ. Перевірте назву й оновіть посилання перед повторною спробою.';

  @override
  String get renameTopicFileInstead =>
      'ID тем визначаються іменами їхніх файлів. Скористайтеся командою «Перейменувати файл теми» у змісті або на бічній панелі «Файли».';

  @override
  String get keyboardLayout => 'Розкладка клавіатури';

  @override
  String get diagnosticWritersideUnsupported =>
      'Непідтримуваний або некоректний вміст показано як джерело.';

  @override
  String diagnosticWritersideSource(String reference, String reason) {
    return 'Не вдалося знайти джерело «$reference»: $reason';
  }

  @override
  String diagnosticWritersideLink(String destination) {
    return 'Ціль посилання недоступна в цьому екземплярі: $destination';
  }

  @override
  String diagnosticWritersideSchema(
    String element,
    String attribute,
    String reason,
  ) {
    return 'Некоректна розмітка Writerside: $element, $attribute. $reason';
  }

  @override
  String get diagnosticWritersideLlmsTxt =>
      'Використовуйте <llms-txt>true</llms-txt> або <llms-txt>false</llms-txt>; single-file більше не підтримується.';

  @override
  String diagnosticWritersideReference(String kind, String reference) {
    return 'Не вдалося знайти $kind: $reference';
  }

  @override
  String get exportAsHtml => 'Експортувати в HTML…';

  @override
  String get fileTypeHtml => 'Документ HTML';

  @override
  String get exportingHtml => 'Експорт HTML…';

  @override
  String get htmlExported => 'Експорт HTML завершено';

  @override
  String get htmlExportFailed => 'Не вдалося експортувати HTML';

  @override
  String get htmlKeepAssetsTogether =>
      'Під час копіювання зберігайте файл HTML разом із папкою його ресурсів.';

  @override
  String get htmlInstanceDescription =>
      'Експортуйте один екземпляр як пов’язані автономні сторінки. Виберіть назву окремої вихідної папки.';

  @override
  String get htmlInstance => 'Екземпляр';

  @override
  String get htmlOwnedDirectoryOnly =>
      'Можна замінити лише папку, створену експортом HTML BusyMark. Змінені та сторонні файли буде збережено.';

  @override
  String get showInFolder => 'Показати в папці';

  @override
  String sortTableColumn(String column) {
    return 'Сортувати $column';
  }

  @override
  String get exportReset => 'Відновити типові значення';

  @override
  String get exportToc => 'Додати зміст';

  @override
  String get exportTocDepth => 'Глибина змісту';

  @override
  String get exportNumberHeadings => 'Нумерувати заголовки';

  @override
  String get exportLegal => 'US Legal';

  @override
  String get exportCustom => 'Власний';

  @override
  String get exportPageWidth => 'Ширина сторінки (мм)';

  @override
  String get exportPageHeight => 'Висота сторінки (мм)';

  @override
  String get exportMarginTop => 'Верхнє поле (мм)';

  @override
  String get exportMarginRight => 'Праве поле (мм)';

  @override
  String get exportMarginBottom => 'Нижнє поле (мм)';

  @override
  String get exportMarginLeft => 'Ліве поле (мм)';

  @override
  String get exportTypography => 'Типографіка';

  @override
  String get exportSans => 'Без зарубок';

  @override
  String get exportSerif => 'Із зарубками';

  @override
  String get exportBodySize => 'Розмір основного шрифту';

  @override
  String get exportCodeSize => 'Розмір шрифту коду';

  @override
  String get exportRunningText => 'Колонтитули';

  @override
  String get exportHeader => 'Верхній колонтитул';

  @override
  String get exportFooter => 'Нижній колонтитул';

  @override
  String get exportNone => 'Немає';

  @override
  String get exportDocumentTitle => 'Назва документа';

  @override
  String get exportBottomLeft => 'Знизу ліворуч';

  @override
  String get exportBottomCenter => 'Знизу по центру';

  @override
  String get exportBottomRight => 'Знизу праворуч';

  @override
  String get exportFirstPage => 'Показувати колонтитули на першій сторінці';

  @override
  String get exportAccent => 'Колір акценту / посилань';

  @override
  String get exportTheme => 'Тема';

  @override
  String get exportAutomatic => 'Автоматично';

  @override
  String get exportLayout => 'Макет';

  @override
  String get exportContentWidth => 'Максимальна ширина вмісту';

  @override
  String get exportOutput => 'Вивід';

  @override
  String get exportPackaging => 'Пакування';

  @override
  String get exportSingleFile => 'Один файл HTML';

  @override
  String get exportAssetsDirectory => 'HTML + папка ресурсів';

  @override
  String get exportRemoteAudioPlayback =>
      'Дозволити відтворення зовнішнього аудіо через HTTPS';

  @override
  String get exportRemoteAudioPlaybackNote =>
      'Для зовнішнього аудіо потрібне з’єднання з мережею. Автономний експорт зберігає посилання на ці записи.';

  @override
  String get exportCustomCss => 'Власний файл стилів…';

  @override
  String get exportRemoveCss => 'Вилучити власний файл стилів';

  @override
  String get exportCssNote =>
      'Виберіть необов’язковий файл CSS у UTF-8 (до 256 КіБ). Імпорти, URL ресурсів, виконуваний CSS і escape-послідовності заборонені. Стилі застосовуються після стилів BusyMark. Віддалені ресурси не завантажуються.';

  @override
  String get exportSitePackagingNote =>
      'Writerside зберігає окремі пов’язані сторінки тем. Режим одного файлу вбудовує ресурси в кожну сторінку.';

  @override
  String get exportInvalidGeometry =>
      'Після віднімання полів залиште щонайменше 20 мм ширини й висоти вмісту.';

  @override
  String get exportInvalidColor => 'Введіть колір у форматі #RRGGBB.';

  @override
  String get exportInvalidCss =>
      'Виберіть читабельний файл .css у UTF-8 до 256 КіБ без імпортів, URL ресурсів, HTML, виконуваного CSS і escape-послідовностей.';

  @override
  String get clipboardHistory => 'Історія Вирізання';

  @override
  String get clipboardHistoryDescription =>
      'Відкрити історію вирізання, прив\'язану до сесії.';

  @override
  String get clipboardCurrent => 'Поточне вирізання';

  @override
  String get clipboardCurrentExternal => 'Поточне вирізання з іншого додатку';

  @override
  String clipboardDestination(String name) {
    return 'Вставити в $name';
  }

  @override
  String get clipboardSessionOnly =>
      'Зберігається лише для цієї сесії BusyMark.';

  @override
  String get clipboardNoItems => 'Історія вирізання порожня.';

  @override
  String get clipboardDisabled =>
      'Збірка \"Історія Вирізання\" вимкнена в Налаштуваннях.';

  @override
  String get clipboardUnavailable =>
      'Поточний вміст вирізання недоступний або не підтримується.';

  @override
  String get clipboardTooLarge =>
      'Цей елемент буфера обміну занадто великий для зберігання.';

  @override
  String get clipboardPastePlainText => 'Вставити як звичайний текст';

  @override
  String get clipboardClearAll => 'Очистити історію буфера обміну';

  @override
  String get clipboardEntryText => 'Текст';

  @override
  String get clipboardEntryRichText => 'Збагачений текст';

  @override
  String get clipboardEntryImage => 'Зображення';

  @override
  String clipboardOrigin(String name) {
    return 'Скопійовано з $name';
  }

  @override
  String get localHistory => 'Локальна історія';

  @override
  String get localHistoryEllipsis => 'Локальна історія…';

  @override
  String get localHistoryDescription =>
      'Показати збережені та автоматичні локальні версії для поточної документа.';

  @override
  String get findLocalHistoryEllipsis => 'Знайти в локальній історії…';

  @override
  String get findLocalHistoryDescription =>
      'Пошук документів та вмісту версій у локальній історії.';

  @override
  String get localHistoryNoDocuments =>
      'Жоден документ поки не має локальної історії.';

  @override
  String get localHistoryNoRevisions =>
      'Цей документ не має версій локальної історії.';

  @override
  String get localHistorySelectedRevision => 'Обрана версія';

  @override
  String get localHistoryCurrentEditor => 'Поточний вміст редактора';

  @override
  String get localHistoryCurrentDisk => 'Поточний вміст на диску';

  @override
  String get localHistoryMissingFile => 'Оригінальний файл відсутній.';

  @override
  String get localHistoryRestoreRevision => 'Відновити версію';

  @override
  String get localHistoryRestoreOriginalLocation =>
      'Відновити до початкової локації';

  @override
  String get localHistoryRestoreNewLocation => 'Відновити до нової локації…';

  @override
  String get localHistoryRestoreChange => 'Відновити зміни';

  @override
  String get markdownMoveFailed =>
      'Не вдалося перемістити файл. Перевірте джерело та місце призначення й повторіть спробу.';

  @override
  String get localHistoryComparisonFailed => 'Не вдалося порівняти ці версії.';

  @override
  String get localHistoryRestoreUnavailable =>
      'Ці зміни не можуть бути відновлені, оскільки порівняння більше не актуальне.';

  @override
  String get localHistoryComparisonSimplified =>
      'Це велике порівняння спрощено. Відновлення окремих змін недоступне.';

  @override
  String localHistoryOlderChange(String text) {
    return 'Зміна в попередній версії: $text';
  }

  @override
  String localHistoryCurrentChange(String text) {
    return 'Зміна в поточному вмісті: $text';
  }

  @override
  String get localHistoryDeleted => 'Видалено';

  @override
  String get localHistoryUntitled => 'Без назви';

  @override
  String get localHistoryClearDocument => 'Очистити історію цього документа';

  @override
  String get localHistoryClearAll => 'Очистити всю локальну історію';

  @override
  String get localHistoryClearDocumentTitle => 'Очистити історію документа?';

  @override
  String get localHistoryClearAllTitle => 'Очистити всю локальну історію?';

  @override
  String get localHistoryClearConfirmation =>
      'Це постійно видаляє збережені версії. Цю дію неможливо скасувати.';

  @override
  String get localHistoryWarningIndexRebuilt =>
      'Індекс локальної історії пошкоджено та відновлено з цілих версій.';

  @override
  String localHistoryWarningUnsupportedFormat(String version) {
    return 'Ця локальна історія використовує непідтримуваний формат $version.';
  }

  @override
  String localHistoryWarningUnavailable(String detail) {
    return 'Локальна історія недоступна: $detail';
  }

  @override
  String get localHistoryWarningRecordingDisabled =>
      'Запис вимкнено або цей шлях виключено. Увімкніть запис перед відновленням.';

  @override
  String localHistoryWarningPathChange(String detail) {
    return 'Локальна історія не змогла записати зміну шляху: $detail';
  }

  @override
  String localHistoryWarningDeletedPath(String detail) {
    return 'Локальна історія не змогла зберегти видалений шлях: $detail';
  }

  @override
  String get localHistoryWarningRevisionMissing =>
      'Вибрана версія відсутня або пошкоджена.';

  @override
  String localHistoryWarningRevisionRead(String detail) {
    return 'Вибрану версію неможливо прочитати: $detail';
  }

  @override
  String localHistoryWarningCapture(String detail) {
    return 'Локальна історія не змогла зберегти цю версію: $detail';
  }

  @override
  String localHistoryRevisionAt(String reason, String timestamp) {
    return '$reason – $timestamp';
  }

  @override
  String get localHistoryReasonBaseline => 'Базова версія';

  @override
  String get localHistoryReasonSaved => 'Збережено';

  @override
  String get localHistoryReasonAutomaticCheckpoint =>
      'Автоматичний контрольний пункт';

  @override
  String get localHistoryReasonBeforeReload => 'Перед перезавантаженням';

  @override
  String get localHistoryReasonBeforeDiscard => 'Перед видаленням';

  @override
  String get localHistoryReasonBeforeRestore => 'Перед відновленням';

  @override
  String get localHistoryReasonBeforeDelete => 'Перед видаленням';

  @override
  String get localHistoryReasonExternalChange => 'Зовнішня зміна';

  @override
  String get settingsHistory => 'Історія';

  @override
  String get settingsClipboardHistoryTitle =>
      'Зберегти історію, скопійовану в буфер обміну';

  @override
  String get settingsClipboardHistoryDescription =>
      'Зберігати лише скопійований та успішно вставлений вміст для цієї сесії BusyMark.';

  @override
  String get settingsLocalHistoryTitle => 'Записувати локальну історію';

  @override
  String get settingsLocalHistoryDescription =>
      'Зберігати версії документа на цьому пристрої для відновлення та порівняння.';

  @override
  String get settingsHistoryCheckpoint =>
      'Автоматичний інтервал збереження контрольної точки';

  @override
  String get settingsHistoryRetention => 'Тривалість зберігання';

  @override
  String get settingsHistoryStorage => 'Максимальне місце для зберігання';

  @override
  String get settingsHistoryExcludedPaths => 'Виключені шляхи';

  @override
  String get settingsHistoryExcludedPathsHint =>
      'Один абсолютний шлях на рядок';

  @override
  String settingsSecondsValue(int value) {
    return '$value секунди';
  }

  @override
  String settingsDaysValue(int value) {
    return '$value дні';
  }

  @override
  String settingsMebibytesValue(int value) {
    return '$value MiB';
  }

  @override
  String get spelling => 'Правопис';

  @override
  String get automaticSpelling => 'Автоматична перевірка правопису';

  @override
  String get defaultSpellingLanguage => 'Типова мова перевірки правопису';

  @override
  String get projectSpellingLanguage => 'Мова перевірки правопису проєкту';

  @override
  String get chooseSpellingLanguage => 'Вибрати мову правопису';

  @override
  String get spellingLanguageUnsetStatus => 'Мова…';

  @override
  String get spellingOffStatus => 'Перевірку правопису вимкнено';

  @override
  String get checkSpelling => 'Перевірити правопис';

  @override
  String get ignoreSpellingOnce => 'Ігнорувати один раз';

  @override
  String get ignoreSpellingDocument => 'Ігнорувати все в цьому документі';

  @override
  String get addPersonalSpellingWord => 'Додати до особистого словника';

  @override
  String get addProjectSpellingWord => 'Додати до словника проєкту';

  @override
  String get inheritSpellingLanguage =>
      'Використовувати мову проєкту або програми';

  @override
  String get disableDocumentSpelling => 'Не перевіряти правопис';

  @override
  String get importSpellingDictionary => 'Імпортувати словник';

  @override
  String get personalSpellingDictionary => 'Особистий словник';

  @override
  String get projectSpellingDictionary => 'Словник проєкту';

  @override
  String get noSpellingErrors => 'Орфографічних помилок немає';

  @override
  String get noSpellingSuggestions => 'Немає варіантів виправлення';

  @override
  String get spellingWordCheckFailed => 'Не вдалося перевірити це слово';

  @override
  String get spellingCheckFailed => 'Не вдалося перевірити правопис';

  @override
  String get spellingSettingsLoadFailed =>
      'Не вдалося завантажити налаштування перевірки правопису';

  @override
  String get retrySpellingSettings =>
      'Повторити завантаження налаштувань перевірки правопису';

  @override
  String get spellingCheckIncomplete => 'Перевірку правопису не завершено';

  @override
  String get spellingDictionaryNotInstalled => 'Словник не встановлено';

  @override
  String spellingDictionaryNotInstalledForLanguage(String dictionary) {
    return 'Словник «$dictionary» не встановлено';
  }

  @override
  String spellingDictionaryNotInstalledWithSize(String size) {
    return 'Не встановлено · $size';
  }

  @override
  String get spellingDictionaryInstalled => 'Встановлено';

  @override
  String get installSpellingDictionary => 'Встановити словник';

  @override
  String get removeSpellingDictionary => 'Видалити словник';

  @override
  String get cancelSpellingDictionaryInstall =>
      'Скасувати завантаження словника';

  @override
  String get retrySpellingDictionaryInstall =>
      'Повторити встановлення словника';

  @override
  String spellingDictionaryDownloading(String size) {
    return 'Завантаження $size…';
  }

  @override
  String get spellingDictionaryValidating => 'Перевірка словника…';

  @override
  String get spellingDictionaryInstallFailed =>
      'Не вдалося встановити словник — виберіть, щоб повторити';

  @override
  String spellingDictionaryInstallPrompt(String dictionary, String size) {
    return 'Встановити $dictionary ($size)? Після встановлення він буде доступний офлайн, доки ви його не видалите.';
  }

  @override
  String get spellingDictionaryUnavailable => 'Словник недоступний';

  @override
  String get spellingChecking => 'Перевірка правопису…';

  @override
  String exportInvalidRange(String field, String minimum, String maximum) {
    return '$field: введіть число від $minimum до $maximum.';
  }

  @override
  String get spellingDictionaryRecoveryConflict =>
      'Орфографічний словник було змінено ззовні. Копію для відновлення збережено.';

  @override
  String get windowMinimize => 'Згорнути';

  @override
  String get windowMaximize => 'Розгорнути';

  @override
  String get windowRestore => 'Відновити';

  @override
  String get nextcloudNotes => 'Nextcloud Notes';

  @override
  String get nextcloudConnect => 'Підключити';

  @override
  String get nextcloudReconnect => 'Підключити знову';

  @override
  String get nextcloudDisconnect => 'Відключити';

  @override
  String get nextcloudServer => 'Адреса сервера';

  @override
  String get nextcloudSignInBrowser => 'Завершіть вхід у браузері.';

  @override
  String get nextcloudFavorites => 'Обране';

  @override
  String get nextcloudNewNote => 'Нова нотатка';

  @override
  String get nextcloudSavedLocally =>
      'Збережено локально · очікує синхронізації';

  @override
  String get nextcloudSyncing => 'Синхронізація';

  @override
  String get nextcloudSynced => 'Синхронізовано';

  @override
  String get nextcloudOffline => 'Немає мережі';

  @override
  String get nextcloudLocked => 'Заблоковано сервером';

  @override
  String get nextcloudReconnectRequired => 'Потрібне повторне підключення';

  @override
  String get nextcloudCreationUncertain => 'Результат створення невідомий';

  @override
  String get nextcloudReadOnly => 'Лише читання';

  @override
  String get nextcloudTakeRemote => 'Прийняти версію сервера';

  @override
  String get nextcloudMerge => 'Об’єднати';

  @override
  String get nextcloudDeleteNote => 'Видалити нотатку?';

  @override
  String get nextcloudWorkspaceReplaceUnavailable =>
      'Заміна в робочій області недоступна для Nextcloud Notes. Виконуйте заміну в кожній нотатці.';

  @override
  String get nextcloudSaveLocalCopy => 'Зберегти локальну копію…';

  @override
  String get nextcloudDisconnectWarning =>
      'Видалення облікового запису видалить кеш нотаток і зміни, що очікують, із цього пристрою. Спочатку синхронізуйте їх, щоб зберегти роботу на сервері.';

  @override
  String get nextcloudAttachmentRetryWarning =>
      'Якщо попереднє завантаження було успішним, повторна спроба може залишити невикористане вкладення на сервері.';

  @override
  String get nextcloudAttachmentReference =>
      'Посилання на вкладення на сервері';

  @override
  String get nextcloudAddAttachment => 'Додати вкладення…';

  @override
  String get nextcloudDeleteAttachmentWarning =>
      'Після видалення цього вкладення посилання на нього в нотатці стануть недоступними. Збережені дані можна відновити з локальної історії.';

  @override
  String get nextcloudChooseConflictingAttributes =>
      'Виберіть значення кожного конфліктного атрибута.';

  @override
  String get nextcloudUseServerNote => 'Використати цю нотатку на сервері';

  @override
  String get nextcloudUseServerNoteExplanation =>
      'Пов’язує цю чернетку з вибраною нотаткою на сервері, а потім синхронізує збережені локальні зміни. Збіг запиту не підтверджує, хто створив нотатку.';

  @override
  String get nextcloudExactCandidate =>
      'Точний збіг із запитом; тотожність не підтверджено.';

  @override
  String get nextcloudPossibleCandidate =>
      'Можливий збіг після нормалізації; тотожність не підтверджено.';

  @override
  String get nextcloudSelectCandidate =>
      'Виберіть нотатку на сервері для перегляду';

  @override
  String get nextcloudCreateSeparate => 'Створити окрему нотатку';

  @override
  String get nextcloudCreateSeparateWarning =>
      'Перший запит міг уже створити нотатку на сервері. Буде створено окрему нотатку зі збереженою локальною роботою. Ймовірні дублікати не буде видалено.';

  @override
  String get wsSemanticFormats => 'Семантичне форматування';

  @override
  String get wsUiControl => 'Елемент інтерфейсу';

  @override
  String get wsFilePath => 'Файл / Шлях';

  @override
  String get wsUiPath => 'Шлях в інтерфейсі';

  @override
  String get wsDefinitionList => 'Список визначень';

  @override
  String get wsIncludeContent => 'Додати повторно використовуваний вміст';

  @override
  String get wsVariableReference => 'Посилання на змінну';

  @override
  String get wsConvertList => 'Перетворити список на процедуру';

  @override
  String get wsElementProperties => 'Властивості елемента';

  @override
  String get wsTopicProperties => 'Властивості теми';

  @override
  String get wsCollapsible => 'Згортання';

  @override
  String get wsPublishedState => 'Початковий стан публікації';

  @override
  String get wsExpanded => 'Розгорнуто';

  @override
  String get wsCollapsed => 'Згорнуто';

  @override
  String get wsCollapsedTitle => 'Заголовок у згорнутому стані';

  @override
  String get wsTerm => 'Термін';

  @override
  String get wsListLayout => 'Макет списку';

  @override
  String get wsSyncGroup => 'Група синхронізації';

  @override
  String get wsTabKey => 'Ключ вкладки';

  @override
  String get wsSwitcherLabel => 'Підпис перемикача';

  @override
  String get wsNavigationElements => 'Елементи навігації';

  @override
  String get wsNavigationDepth => 'Глибина навігації';

  @override
  String get wsAddItem => 'Додати елемент';

  @override
  String get wsStep => 'Крок';

  @override
  String get wsPropertyInvalid => 'Неприпустиме значення властивості';

  @override
  String get wsFilter => 'Фільтр';

  @override
  String get wsIdentifier => 'Ідентифікатор елемента';

  @override
  String get wsTldr => 'Короткий виклад (TLDR)';

  @override
  String get wsFullLayout => 'Повна ширина';

  @override
  String get wsMediumLayout => 'Середній (1:2)';

  @override
  String get wsNarrowLayout => 'Вузький стовпець терміна';

  @override
  String get wsTitle => 'Заголовок';

  @override
  String get wsSwitcherKey => 'Ключ перемикача';

  @override
  String get nextcloudServerSettings => 'Налаштування Notes на сервері';

  @override
  String get nextcloudNotesPath => 'Шлях до теки нотаток';

  @override
  String get nextcloudFileSuffix => 'Розширення нових нотаток';

  @override
  String get nextcloudServerSettingsExplanation =>
      'Ці налаштування Notes впливають на інші клієнти. Зміна шляху не переміщує файли; зміна розширення не перейменовує наявні нотатки.';

  @override
  String get nextcloudSettingsSaved => 'Налаштування сервера збережено';

  @override
  String get nextcloudSettingsNormalized =>
      'Збережено зі значеннями, нормалізованими сервером';

  @override
  String get nextcloudPendingUpload => 'Вкладення очікує завантаження';

  @override
  String nextcloudServerCheck(String time) {
    return 'Остання перевірка сервера: $time';
  }

  @override
  String get nextcloudSettingsLoading => 'Завантаження налаштувань сервера';

  @override
  String get nextcloudSettingsSaving => 'Збереження налаштувань сервера';

  @override
  String get nextcloudPreviousLocalEdit => 'Попередня локальна зміна';

  @override
  String get nextcloudUsePreviousEdit => 'Використати попередню зміну';

  @override
  String get quickOpen => 'Швидке відкриття';

  @override
  String get notesAll => 'Усі нотатки';

  @override
  String get notesUncategorized => 'Без категорії';

  @override
  String get notesRecovery => 'Відновлення';

  @override
  String get notesRecentlyEdited => 'Нещодавно змінені';

  @override
  String get notesOldestEdited => 'Давно змінені';

  @override
  String get notesTitleAscending => 'Назва А–Я';

  @override
  String get notesTitleDescending => 'Назва Я–А';

  @override
  String get notesMove => 'Перемістити до категорії';

  @override
  String get notesRemoveFavorite => 'Вилучити з обраного';

  @override
  String get notesOffline => 'Зберегти для роботи без мережі';

  @override
  String get notesOfflineRemove => 'Вилучити збереження без мережі';

  @override
  String get notesIndexing => 'Індексація нотаток…';

  @override
  String get notesSearchHelp =>
      'Терміни поєднуються І. Використовуйте \"фрази в лапках\", title: та category:.';

  @override
  String get notesSourceLocation => 'Місце в джерелі';

  @override
  String get notesRecoveryHelp =>
      'Лише збережені локальні нотатки та локальна історія. Кошик та історія сервера недоступні.';

  @override
  String get notesImport => 'Імпорт нотаток';

  @override
  String get notesExport => 'Експорт нотаток';

  @override
  String get notesImportDistinct => 'Імпортувати як окрему нотатку';

  @override
  String get notesAvailableOffline => 'Доступно без мережі';

  @override
  String get notesIncomplete => 'Неповно';

  @override
  String get notesSelected => 'Вибрані нотатки';

  @override
  String get notesNoHistory =>
      'Немає збережених версій. Історію може бути вимкнено, прострочено або очищено.';

  @override
  String get notesTextAvailable => 'Текст доступний локально';

  @override
  String get notesLocalVersion => 'Локальна робоча версія';

  @override
  String get notesAttachments => 'Вкладення';

  @override
  String get notesSkipped => 'Пропущено';

  @override
  String get notesFailed => 'Помилка';

  @override
  String get notesCompleted => 'Завершено';

  @override
  String get notesImportNew => 'Почати новий імпорт';

  @override
  String get notesImportResume => 'Продовжити перерваний імпорт';

  @override
  String get notesImportAlreadyImported => 'Уже імпортовано в цій операції';

  @override
  String get references => 'Посилання';

  @override
  String get referenceIncoming => 'Вхідні';

  @override
  String get referenceOutgoing => 'Вихідні';

  @override
  String get referenceChooseTarget => 'Виберіть ціль посилання';

  @override
  String get referenceWholeDocument => 'Увесь документ';

  @override
  String get referenceSourceLocation => 'Позиція джерела';

  @override
  String get referenceTargetLocation => 'Позиція цілі';

  @override
  String get referenceResolved => 'Знайдено';

  @override
  String get referenceMissing => 'Відсутнє';

  @override
  String get referenceAmbiguous => 'Неоднозначне';

  @override
  String get referenceUnavailable => 'Недоступне в цьому контексті';

  @override
  String get referenceUnsupported => 'Не підтримується';

  @override
  String get referenceNoPortableId =>
      'Ця ціль не має перевіреної переносної URL-адреси нотатки.';

  @override
  String get wsIncludeLines => 'Включити рядки';

  @override
  String get wsIncludeSymbol => 'Включити символ';

  @override
  String get wsEmphasizeLines => 'Виділити показані рядки';

  @override
  String get wsPropertiesReadOnly =>
      'У цьому режимі властивості доступні лише для читання.';

  @override
  String get wsPropertiesProtected => 'Елемент захищено. Змініть його джерело.';

  @override
  String get wsPropertiesConflict =>
      'Документ або елемент змінився. Скасуйте чернетку й виберіть знову.';

  @override
  String get wsPropertiesUnresolved => 'Наразі неможливо розв’язати посилання.';

  @override
  String get wsUseDefault => 'Використати типове';

  @override
  String get wsPropertiesSelection => 'Виберіть один елемент.';

  @override
  String get wsImageDisplay => 'Показ зображення';

  @override
  String get wsImageThumbnail => 'Мініатюра з посиланням';

  @override
  String get wsEnabled => 'Увімкнено';

  @override
  String get wsDisabled => 'Вимкнено';

  @override
  String get wsWidth => 'Ширина';

  @override
  String get wsHeight => 'Висота';

  @override
  String get wsPropertiesInactive =>
      'Властивість діє лише зі згортанням у публікації.';

  @override
  String get wsNavigationAll => 'Усі елементи із заголовками';

  @override
  String get wsNavigationNone => 'Без навігації';

  @override
  String get wsNavigationCustom => 'Власна навігація';

  @override
  String get wsTitleOverride => 'Перевизначити заголовок';

  @override
  String get wsCompactLayout => 'Компактний';

  @override
  String get wsWideLayout => 'Широкий';

  @override
  String get wsCodeSourceConflict =>
      'Перемістіть або видаліть код, написаний у цьому блоці, перш ніж задати src. Writerside відхиляє непорожній блок коду з посиланням на джерело.';

  @override
  String get wsInherited => 'Успадкувати зі списку';

  @override
  String get wsExternalImageSize =>
      'Writerside ненадійно задає розміри зовнішніх зображень. Наявні розміри можна переглянути та видалити.';

  @override
  String get wsPropertiesNotSerialized =>
      'Цю зміну не записано у вихідний текст. Чернетку збережено.';

  @override
  String get wsListItem => 'Елемент списку';

  @override
  String get wsSourceFile => 'Вихідний файл';

  @override
  String get wsLinkTarget => 'Ціль посилання';

  @override
  String get wsPreviewImage => 'Зображення перегляду';

  @override
  String get wsIncludedElement => 'Включений елемент';

  @override
  String get wsHelpModule => 'Модуль довідки';

  @override
  String get wsActionId => 'ID дії';

  @override
  String get wsKeymapHelpInstance => 'Екземпляр довідки розкладки';

  @override
  String get wsShowInSource => 'Показати у джерелі';

  @override
  String get wsOriginElement => 'Значення елемента';

  @override
  String get wsOriginAncestor => 'Батьківський елемент';

  @override
  String get wsOriginModule => 'Типове значення модуля';

  @override
  String get wsOriginBuiltIn => 'Вбудоване типове значення';

  @override
  String get wsOriginUnresolved => 'Не визначено';

  @override
  String wsEffectiveProperty(String value, String origin) {
    return 'Дійсне значення: $value — $origin';
  }

  @override
  String get wsElementSelector => 'Елемент';

  @override
  String wsGeneratedAnchorValue(String anchor) {
    return 'Згенеровано: $anchor';
  }

  @override
  String wsDefaultProperty(String value) {
    return 'Типово: $value';
  }

  @override
  String wsDefaultPropertyOrigin(String value, String origin) {
    return 'Типово: $value · $origin';
  }

  @override
  String wsResolvedProperty(String value) {
    return 'Визначено: $value';
  }

  @override
  String get wsPropertyUnresolved => 'Не визначено';

  @override
  String get wsModule => 'Модуль';

  @override
  String get wsParent => 'Батьківський елемент';

  @override
  String get wsListType => 'Тип списку';

  @override
  String get wsStartingNumber => 'Початковий номер';

  @override
  String get wsListSorting => 'Сортування';

  @override
  String get wsLetteredList => 'Літерний список';

  @override
  String get wsCheckboxList => 'Список із прапорцями';

  @override
  String get wsMarkerlessList => 'Список без маркерів';

  @override
  String get wsAscending => 'За зростанням';

  @override
  String get wsDescending => 'За спаданням';

  @override
  String get wsNoSorting => 'Без сортування';

  @override
  String get wsAsWritten => 'Як написано';

  @override
  String get wsSentenceCase => 'Регістр речення';

  @override
  String get wsTitleCase => 'Регістр заголовка';

  @override
  String get wsLowerCase => 'Малі літери';

  @override
  String get wsUpperCase => 'Великі літери';

  @override
  String get wsNativeMarkers => 'Маркери Markdown';

  @override
  String wsListMarkerStart(String number) {
    return 'Початковий маркер: $number';
  }

  @override
  String wsListLevel(String level) {
    return 'Рівень $level';
  }

  @override
  String get wsModuleCapsIgnored =>
      'Закріплений збирач ігнорує правила <caps> модуля. Використовуйте локальний атрибут caps або default-property.';

  @override
  String get wsInsertElements => 'Вставити елементи';

  @override
  String get wsAdmonitionsAndQuotes => 'Примітки та цитати';

  @override
  String get wsSemanticText => 'Семантичний текст';

  @override
  String get wsPropertiesUnavailable =>
      'Елемент, що перевіряється, недоступний. Виберіть елемент для продовження.';

  @override
  String get searchDocumentsCategory => 'Документи';

  @override
  String get searchTopicsCategory => 'Теми';

  @override
  String get searchCurrentDocument => 'Поточний документ';

  @override
  String get searchCurrentWorkspace => 'Поточна робоча область';

  @override
  String get browseNotes => 'Переглянути нотатки Nextcloud';

  @override
  String get searchActionsCommand => 'Пошук дій';

  @override
  String get searchDocumentsCommand => 'Пошук документів';

  @override
  String get searchTopicsCommand => 'Пошук тем';

  @override
  String get searchRecentCommand => 'Пошук нещодавніх';

  @override
  String get searchResourceUnavailable => 'Цей ресурс недоступний.';

  @override
  String get notesSync => 'Синхронізувати нотатки';

  @override
  String get searchInWorkspace => 'Пошук у робочій області';

  @override
  String get searchCategory => 'Категорія пошуку';

  @override
  String get clearHistorySearchScope => 'Пошук в історії документів';

  @override
  String get searchInDocument => 'Пошук у документі';

  @override
  String get searchDocumentHint => 'Пошук у цьому документі…';

  @override
  String get searchWorkspaceHint => 'Пошук у цьому робочому просторі…';

  @override
  String get searchOutlineHint => 'Пошук заголовків…';

  @override
  String get searchHistoryHint => 'Пошук у локальній історії…';

  @override
  String get searchEnterText => 'Введіть текст для пошуку';

  @override
  String get searchAccountUnavailable => 'Обліковий запис недоступний';

  @override
  String get searchDocumentsHint => 'Пошук документів…';

  @override
  String get searchTopicsHint => 'Пошук тем…';

  @override
  String get searchRecentHint => 'Пошук нещодавніх…';

  @override
  String get searchActionsHint => 'Пошук дій…';

  @override
  String get searchRequiresNotesWorkspace => 'Потрібен робочий простір нотаток';

  @override
  String get searchSidebarLabel => 'Пошук:';

  @override
  String get searchDocumentTextCategory => 'Текст документа';

  @override
  String get searchWorkspaceTextCategory => 'Текст робочої області';

  @override
  String get searchHeadingsCategory => 'Заголовки';

  @override
  String get shortcutUnassigned => 'Не призначено';

  @override
  String get shortcutPressKeys => 'Натисніть сполучення клавіш…';

  @override
  String get shortcutRecord => 'Записати сполучення клавіш';

  @override
  String get shortcutRestoreAll => 'Відновити всі типові значення';

  @override
  String get shortcutRestoreAllQuestion =>
      'Відновити типові сполучення всіх дій? Власні призначення буде видалено.';

  @override
  String get settingsSaveFailed =>
      'Не вдалося зберегти налаштування. Повторіть спробу, щоб зберегти зміни після перезапуску.';

  @override
  String get shortcutSaveFailed =>
      'Сполучення діють, але їх не збережено. Повторіть збереження, щоб залишити їх після перезапуску.';

  @override
  String get shortcutRetry => 'Повторити збереження';

  @override
  String get shortcutChanged =>
      'Призначення змінилися. Перевірте поточні сполучення та повторіть спробу.';

  @override
  String get shortcutInvalid =>
      'Це сполучення не можна призначити в цьому контексті.';

  @override
  String get shortcutSystemWarning =>
      'Це сполучення може використовуватися стільницею. BusyMark не може перевизначати системні сполучення.';

  @override
  String get shortcutConflicts => 'Це сполучення конфліктує з такими діями:';

  @override
  String get shortcutRemove => 'Вилучити призначення';

  @override
  String get shortcutRestoreDefault => 'Відновити типове';

  @override
  String get shortcutAssign => 'Призначити';

  @override
  String get shortcutReassign => 'Перепризначити';

  @override
  String get shortcutContextApplication => 'Застосунок';

  @override
  String get shortcutContextDocument => 'Подання документа';

  @override
  String get shortcutContextEditor => 'Редактор і джерело';

  @override
  String get shortcutContextWritersideSource => 'Джерело Writerside';

  @override
  String get shortcutContextWorkspace => 'Навігація робочою областю';

  @override
  String get shortcutContextTree => 'Дерева бічної панелі';

  @override
  String get searchHeadingsCommand => 'Пошук заголовків';

  @override
  String get shortcutFixed => 'Керується редактором; налаштування недоступне.';

  @override
  String get shortcutDefaultConflict =>
      'Типове сполучення конфліктує з користувацьким призначенням.';

  @override
  String get shortcutCurrentBinding => 'Поточне сполучення';

  @override
  String get shortcutProposedBinding => 'Запропоноване сполучення';

  @override
  String get notesActions => 'Дії з нотатками';

  @override
  String get noteActions => 'Дії з нотаткою';

  @override
  String get noteProperties => 'Властивості нотатки';

  @override
  String get notesExportAll => 'Експорт нотаток · Усі нотатки…';

  @override
  String get notesExportCategory => 'Експорт нотаток · Категорія…';

  @override
  String get notesOfflineAll => 'Зберегти для роботи без мережі · Усі нотатки';

  @override
  String get notesOfflineCategory =>
      'Зберегти для роботи без мережі · Категорія';

  @override
  String get notesOfflineRemoveAll =>
      'Вилучити збереження без мережі · Усі нотатки';

  @override
  String get notesOfflineRemoveCategory =>
      'Вилучити збереження без мережі · Категорія';

  @override
  String get notesOfflinePause => 'Призупинити завантаження';

  @override
  String get notesOfflineResume => 'Відновити завантаження';

  @override
  String get notesOfflineKeep => 'Зберегти для роботи без мережі';

  @override
  String get notesOfflineRetentionHelp =>
      'Видалення вимоги не видаляє вміст кешу. Вимога категорії чи облікового запису може й надалі зберігати нотатку.';

  @override
  String get notesOfflineBroader =>
      'Ця нотатка також зберігається за вимогою категорії чи облікового запису.';

  @override
  String get notesOfflineExternal =>
      'Зовнішні медіа потребують з’єднання. BusyMark зберігає текст нотаток і підтримувані вкладення Notes.';

  @override
  String get notesEmptyAll => 'Нотаток ще немає. Створіть першу.';

  @override
  String get notesEmptyFavorites => 'Немає улюблених нотаток.';

  @override
  String get notesEmptyCategory => 'У цій категорії немає нотаток.';

  @override
  String get notesEmptyUncategorized => 'Немає нотаток без категорії.';

  @override
  String get notesEmptyRecovery => 'Немає збережених нотаток для відновлення.';

  @override
  String get notesLoadFailed => 'Nextcloud Notes · Помилка. Повторити';

  @override
  String get notesOperationFailed =>
      'Не вдалося завершити операцію. Чернетку збережено. Перевірте збереження та конфлікти й повторіть спробу.';

  @override
  String get notesInspectionFailed => 'Вкладення · Помилка. Повторити';

  @override
  String get notesStartingConnection => 'Початок підключення до Nextcloud…';

  @override
  String get notesVerifyingConnection => 'Перевірка доступу до нотаток…';

  @override
  String get notesCancellingConnection => 'Скасування входу та очищення…';

  @override
  String get notesRemovingConnection =>
      'Видалення локального облікового запису…';

  @override
  String get notesRemovedWarning =>
      'Локальний обліковий запис Nextcloud видалено. Відкликання пароля застосунку не підтверджено. Видаліть пароль BusyMark у налаштуваннях безпеки Nextcloud.';

  @override
  String get notesBuffersNotSaved =>
      'Не вдалося зберегти всі відкриті нотатки локально. Перевірте збереження, конфлікти чи нормалізацію в робочому просторі. Локальні зміни можуть ще потребувати синхронізації з Nextcloud.';

  @override
  String get notesSettingsLeave =>
      'Зберегти зміни налаштувань Nextcloud перед виходом?';

  @override
  String get notesSettingsLeaveHelp =>
      'Налаштування Notes на сервері · Незбережені зміни';

  @override
  String get notesSettingsReload => 'Перезавантажити налаштування сервера…';

  @override
  String get notesSettingsReloadHelp =>
      'Перезавантаження замінить чернетку поточними налаштуваннями Nextcloud. Відкинути чернетку й перезавантажити?';

  @override
  String get notesSettingsRefreshFailed =>
      'Nextcloud прийняв налаштування, але оновлення нотаток не вдалося. Показано значення, підтверджені сервером. Повторіть оновлення з Нотаток.';

  @override
  String get notesUnavailable =>
      'Немає мережі · Текст доступний локально · Збережено локально · очікує синхронізації';

  @override
  String get notesStorageFull =>
      'Сховище Nextcloud заповнене. Звільніть місце на сервері та повторіть спробу.';

  @override
  String get notesRejected =>
      'Nextcloud відхилив цю зміну. Перевірте нотатку та збережіть локальну копію перед повторенням.';

  @override
  String get notesThrottled =>
      'Nextcloud попросив зачекати. Синхронізація продовжиться після зазначеного терміну.';

  @override
  String get notesRecoveryRequired => 'Конфлікти · Порівняти';

  @override
  String get notesScanning => 'Сканування файлів…';

  @override
  String get notesCancelling =>
      'Скасування… Очікування завершення поточної операції.';

  @override
  String get notesCancelled => 'Скасовано';

  @override
  String get notesPartial => 'Частково завершено';

  @override
  String get notesTransferFailed => 'Помилка. Повторити';

  @override
  String get notesImportPartialHelp =>
      'Попередні елементи можуть уже бути збережені локально. Відновіть цей імпорт, щоб уникнути дублікатів.';

  @override
  String get notesNotStarted => 'Не розпочато';

  @override
  String get notesCreated => 'Створено';

  @override
  String get notesRemoteDeleteUnavailable =>
      'Адреса сервера · Не підтримується · Видалити · Вкладення';

  @override
  String get notesCurrentText => 'Поточний збережений текст';

  @override
  String get notesRecovering => 'Відновлення як нової нотатки…';

  @override
  String get notesReadOnlyHelp =>
      'Лише читання · Обране · Зберегти локальну копію…';

  @override
  String get notesSort => 'Сортування нотаток';

  @override
  String get notesPathRelative =>
      'Шлях папки нотаток задається відносно вашого сховища Nextcloud.';

  @override
  String get notesSettingsStale =>
      'Налаштування на Nextcloud змінилися. Перезавантажте й перевірте значення сервера перед заміною чернетки.';

  @override
  String get notesDownloadsPaused => 'Завантаження призупинено';

  @override
  String get notesExportNotPublished => 'Експорт не опубліковано.';

  @override
  String get notesKeyringUnavailable =>
      'Розблокуйте системну в’язку ключів і повторіть спробу.';

  @override
  String get notesConnectFailed =>
      'Не вдалося підключитися до Nextcloud Notes. Перевірте адресу сервера та повторіть спробу.';

  @override
  String get notesAccountMismatch =>
      'Увійдіть до того самого облікового запису Nextcloud. Щоб підключити інший, спершу видаліть цей.';

  @override
  String get notesLocalRemovalFailed =>
      'Не вдалося очистити локальні дані. Обліковий запис збережено для повторного видалення.';

  @override
  String get notesTransferring => 'Передавання нотаток…';

  @override
  String get notesTechnicalDetails => 'Технічні відомості';

  @override
  String get notesPauseRequirement =>
      'Призупинити вимогу автономного зберігання';

  @override
  String get notesResumeRequirement =>
      'Відновити вимогу автономного зберігання';

  @override
  String get gitReturnToDocument => 'Повернутися до документа';

  @override
  String gitSnapshotLabel(String revision, String path) {
    return 'Знімок лише для читання · $revision · $path';
  }

  @override
  String get gitNonUtf8FilenameMessage =>
      'Назва файлу містить байти не в UTF-8. Перегляд та індексування Git доступні; редактор документів потребує назву файлу в UTF-8.';

  @override
  String get gitUiMergeInProgress => 'Триває об\' єднання';

  @override
  String get gitUiRebaseInProgress => 'Перезапустити в процесі';

  @override
  String get gitUiCherryPickInProgress => 'В процесі вибору комбінування';

  @override
  String get gitUiRevertInProgress => 'Повернутися';

  @override
  String get gitUiPatchApplicationInProgress => 'Програма для латання';

  @override
  String get gitUiSquashMergeResultAwaitingCommit =>
      'З\' єднання результату очікування на внеску';

  @override
  String get gitUiUnresolvedIndexConflicts => 'Невирішені конфлікти індексу';

  @override
  String get gitUiUnresolvedConflicts => ' · Не розв\'язані конфлікти';

  @override
  String get gitUiReviewOperation => 'Перегляд операції';

  @override
  String get gitUiRefresh => 'Оновити';

  @override
  String get gitUiCreateNamedStash => 'Створити сховище з назвою';

  @override
  String get gitUiCreateStash => 'Відкласти зміни…';

  @override
  String get gitUiNoStashes => 'Без заставки';

  @override
  String get gitUiSelectAStashToInspectItsChanges =>
      'Оберіть сховище для перевірки його змін';

  @override
  String get gitUiStashedUntrackedFiles => 'Затримуються файли без стеження';

  @override
  String get gitUiInspectStashedUntrackedFiles =>
      'Перевірка схованих файлів без стеження...';

  @override
  String get gitUiReinstateTheStashSStagedIndexStateWhenApplying =>
      'Перезапустити стан у фазі/index під час застосування';

  @override
  String get gitUiApplyAndRetain => 'Застосувати і зберегти';

  @override
  String get gitUiPop => 'Пап...';

  @override
  String get gitUiCreateBranch => 'Створити гілку…';

  @override
  String get gitUiDropStash => 'Видалити відкладене…';

  @override
  String get gitUiBranchFromStash => 'Створити гілку з відкладеного';

  @override
  String get gitUiCreateSwitchToABranchAtTheStashSOriginal =>
      'Створіть/ сміка у гілці на початку рядка, а потім змініть її. Початковий сховище зберігатиметься для явного пізнішого вилучення.';

  @override
  String gitUiArg0ThisStash(String arg0) {
    return '$arg0 - це сховище?';
  }

  @override
  String get gitUiTheOriginalStashIsRetainedIfApplyingConflicts =>
      'Початковий сховок зберігатиметься, якщо буде застосовано конфлікти.';

  @override
  String get gitUiDeletesThisStashEntryItsChangesAreNotApplied =>
      'Вилучає цей запис сховання. Зміни у ньому не застосовуються.';

  @override
  String get gitUiResolveTheUnmergedFilesGitHasNoStashContinueOr =>
      'Розв\'яжіть конфлікти незлитих файлів. Git не має команд продовження чи переривання stash; початковий запис stash залишається.';

  @override
  String get gitUiStashNameMessage => 'Назва/ повідомлення застарілої назви';

  @override
  String get gitUiStashContentAndResultingIndex => 'Вміст і індекс';

  @override
  String get gitUiStashTrackedWorkingAndStagedChanges =>
      'Застарілі зміни у робочому стані';

  @override
  String get gitUiStashChangesLeaveStagedChangesInPlaceKeepIndex =>
      'Відкласти зміни, залишивши вміст індексу на місці (--keep-index)';

  @override
  String get gitUiStashOnlyStagedChangesStaged =>
      'Відкласти лише зміни з індексу (--staged)';

  @override
  String get gitUiIncludeUntrackedFiles => 'Включити недосліджені файли';

  @override
  String get gitUiAllEligiblePathsInThisRepository =>
      'Всі відповідні шляхи у цьому сховищі';

  @override
  String get gitUiNoEligibleChangesForTheseStashOptions =>
      'Для цих параметрів приховування не передбачено відповідних змін.';

  @override
  String get gitUiSelectAtLeastOneEligiblePath =>
      'Виберіть принаймні один відповідний шлях.';

  @override
  String get gitUiCreateStash2 => 'Відкласти зміни';

  @override
  String get gitUiCreateWorktree => 'Створити робоче дерево...';

  @override
  String get gitUiCreateACommitBeforeCreatingAWorktreeAtHEAD =>
      'Створіть коміт перед створенням робочого дерева на HEAD.';

  @override
  String get gitUiDetachedHEAD => 'Від\'єднаний HEAD';

  @override
  String get gitUiCurrent => 'Поточний ·';

  @override
  String get gitUiLocked => 'Заблоковано ·';

  @override
  String get gitUiOpenInBusyStack => 'Відкрити у workStack ·';

  @override
  String get gitUiStatusNotInspected => 'Стан не перевірено';

  @override
  String get gitUiDirty => 'Брудно';

  @override
  String get gitUiClean => 'Без змін';

  @override
  String get gitUiOpenWorkingFolder => 'Відкрити робочу теку';

  @override
  String get gitUiMoveWorktree => 'Пересунути робоче дерево...';

  @override
  String get gitUiUnlock => 'Розблокувати';

  @override
  String get gitUiLock => 'Заблокувати';

  @override
  String get gitUiRemoveCleanWorktree => 'Вилучити чисте робоче дерево...';

  @override
  String get gitUiReviewRemovalIncludingLocalChanges =>
      'Перегляд вилучення разом з локальними змінами...';

  @override
  String get gitUiNewWorktreeFolderName => 'Назва нової теки робочого дерева';

  @override
  String get gitUiNewWorktreeBranch => 'Нова гілка робочого дерева';

  @override
  String gitUiCreateArg0Arg1WithANewLocalBranchAtArg2(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'Створіть $arg0/ $arg1 з новою локальною гілкою на $arg2 ($arg3).';
  }

  @override
  String get gitUiDestinationFolderName => 'Назва теки призначення';

  @override
  String get gitUiRemoveWorktree => 'Вилучити робоче дерево?';

  @override
  String
  get gitUiExplicitlyDiscardAllLocalTrackedUntrackedChangesInThisWorktree =>
      'Вимикається відкидання всіх локальних змін у цьому робочому дереві, за якими слідує/ не стежить. Заблоковані/ використовуються робочі дерева залишаються захищеними.';

  @override
  String get gitUiGitRefusesRemovalIfThereAreLocalChangesUntrackedFiles =>
      'Git відмовляється вилучати, якщо існують локальні зміни, файли без стеження або блокування.';

  @override
  String get gitUiDiscardLocalWorktreeContentsAndRemove =>
      'Відкинути вміст локального робочого дерева і вилучити';

  @override
  String get gitUiRemoveCleanWorktree2 => 'Вилучити чисте робоче дерево';

  @override
  String
  get gitUiExplicitlyRecurseIntoNestedSubmodulesForUpdatesSynchronization =>
      'Явно повторне прокляття у вкладені підмодулі для оновлень/синхронізації';

  @override
  String get gitUiNoRecordedSubmodules => 'Немає записаних підмодулів';

  @override
  String get gitUiNotInitialized => 'не ініціалізовано';

  @override
  String gitUiParentGitlinkArg0CheckedOutArg1(String arg0, String arg1) {
    return 'Батьківське gitlink: $arg0 checked out: $arg1\n';
  }

  @override
  String get gitUiDirtyNestedRepository => 'Сховище, вкладених брудом';

  @override
  String get gitUiCleanNestedRepository => 'Очистити вмонтоване сховище';

  @override
  String get gitUiNestedStatusUnavailable => 'Не вмонтований стан недоступний';

  @override
  String get gitUiEnterNestedRepository => 'Введіть вкладених сховищ';

  @override
  String get gitUiInitializeConfiguration => 'Ініціалізувати налаштування';

  @override
  String get gitUiUpdateToParentSRecordedCommit =>
      'Оновлення до батьківської команди, записаної у записі команди +...';

  @override
  String get gitUiFollowConfiguredRemoteBranch =>
      'Відслідкувати налаштовану віддалену гілку...';

  @override
  String get gitUiSynchronizeConfiguredURLs =>
      'Синхронізувати налаштовані адреси URL...';

  @override
  String get gitUiStageCurrentSubmodulePointerInParent =>
      'Сектор поточного підмодулювного вказівника у батьківському полі';

  @override
  String get gitUiParentAndSubmoduleCommitsPushesAndDirtyStateRemainSeparate =>
      'Батьківські і підмодульні входи, поштовхи і брудний стан залишаються окремими. Перегляд не започатковує або не оновлює їх.';

  @override
  String gitUiFetchAndCheckOutTheConfiguredRemoteBranchSCommit(String arg0) {
    return 'Отримати й переключитися на коміт налаштованої віддаленої гілки. Це відрізняється від gitlink, записаного в батьківському репозиторії. Рекурсивно: $arg0.';
  }

  @override
  String gitUiInitializeAsNeededAndCheckOutExactlyArg0RecursiveArg1(
    String arg0,
    String arg1,
  ) {
    return 'За потреби ініціалізувати і перевірити точно $arg0. Рекурсивно: $arg1.';
  }

  @override
  String gitUiApplyTheReviewedSubmoduleConfigurationOperationRecursiveArg0(
    String arg0,
  ) {
    return 'Застосувати рекурсивну дію з налаштування підмодуль. Рекурсивно: $arg0.';
  }

  @override
  String get gitUiApplySubmoduleOperation => 'Застосувати дію підмодуля';

  @override
  String get gitUiInspectARecordedRevisionOrCreateARecoveryBranchReflog =>
      'Перевірка записаної модифікації або створення гілки відновлення. Рефлог не відновить довільного незбереженого або невідстеженого вмісту.';

  @override
  String get gitUiSelectAReflogEntry => 'Виберіть запис спростування';

  @override
  String get gitUiPreviousPage => 'Попередня сторінка';

  @override
  String get gitUiNextPage => 'Наступна сторінка';

  @override
  String get gitUiRecoveryBranchName => 'Назва гілки відновлення';

  @override
  String gitUiCreatesABranchAtArg0WorkingFilesAndTheCurrent(String arg0) {
    return 'Створює гілку у $arg0; робочі файли, а поточна гілка не змінюється.';
  }

  @override
  String get gitUiCreateRecoveryBranch => 'Створити гілку відновлення...';

  @override
  String get gitUiReadOnlyRecoverySnapshot => 'Знімок лише для читання';

  @override
  String get gitUiInspectSnapshot => 'Перевірка знімка...';

  @override
  String get gitUiReviewReset => 'Переглянути скидання…';

  @override
  String gitUiPageArg0(String arg0) {
    return 'Сторінка $arg0';
  }

  @override
  String get gitUiAGitTextHistoryMustOwnItsEditableField =>
      'Історія тексту Git повинна мати своє поле для редагування.';

  @override
  String get gitUiEditHEADIndexWorkingTree =>
      'Редагувати HEAD | Індекс | Робоче дерево…';

  @override
  String
  get gitUiTheReviewedIndexOrWorkingContentChangedRefreshThisComparison =>
      'Змінено індекс або робочий текст. Оновити це порівняння перед застою.';

  @override
  String get gitUiRefreshComparison => 'Оновити порівняння';

  @override
  String get gitUiPreviousChangedFile => 'Попередній змінений файл';

  @override
  String get gitUiNextChangedFile => 'Наступний змінений файл';

  @override
  String get gitUiPreviousDifference => 'Попередня різниця';

  @override
  String get gitUiNextDifference => 'Наступна різниця';

  @override
  String get gitUiComparisonMode => 'Режим порівняння';

  @override
  String get gitUiSideBySide => 'Один за одним';

  @override
  String get gitUiUnified => 'Універсальний';

  @override
  String get gitUiDiffDisplayOptions => 'Параметри показу Diff';

  @override
  String get gitUiWrap => 'Перенесення';

  @override
  String get gitUiWords => 'Слів';

  @override
  String get gitUiCollapseContext => 'Згорнути контекст';

  @override
  String get gitUiIgnoreWhitespace => 'Ігнорувати пропуски';

  @override
  String get gitUiSearchComparison => 'Порівняння пошуку';

  @override
  String get gitUiSearch => 'Пошук';

  @override
  String get gitUiCloseSearch => 'Закрити пошук';

  @override
  String get gitUiStagingActions => 'Дії з індексом';

  @override
  String get gitUiStagingActions2 => 'Дії з індексом…';

  @override
  String get gitUiUnstageSelectedChangedLines =>
      'Вилучити вибрані змінені рядки з індексу';

  @override
  String get gitUiStageSelectedChangedLines =>
      'Додати вибрані змінені рядки до індексу';

  @override
  String get gitUiUnstageWholeFile => 'Вилучити весь файл з індексу';

  @override
  String get gitUiStageWholeFile => 'Додати весь файл до індексу';

  @override
  String gitUiArg0WhitespaceOnlyChangedLinesHiddenShowExactChanges(
    String arg0,
  ) {
    return '$arg0 лише змінені рядки сховані · Показати точні зміни';
  }

  @override
  String gitUiArg0ChangedLinesSelectedDisplaySettingsNeverAlterTheStaged(
    String arg0,
  ) {
    return 'Вибрано змінених рядків: $arg0.';
  }

  @override
  String get gitUiReadOnlyComparisonCopyTextOrAdjustDisplaySettings =>
      'Порівняння лише для читання · Копіюйте текст або змінюйте відображення.';

  @override
  String get gitUiNoFinalNewline => ' · / не знайдено останнього нового рядка';

  @override
  String gitUiArg0Arg1Arg2BytesArg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0 / $arg1 / $arg2 байтів $arg3';
  }

  @override
  String get gitUiTextComparisonIsUnavailableForTheseContents =>
      'Для цього вмісту порівняння тексту неможливе.';

  @override
  String get gitUiThisComparisonExceedsTheBoundedTextReviewLimitTheContents =>
      'Це порівняння перевищує обмежену межу рецензування тексту. Вміст не було оголошено ідентичним.';

  @override
  String get gitUiTheComparedContentsAreIdentical =>
      'Вміст порівняння ідентичний.';

  @override
  String get gitUiUnstage => 'Роз\' єднати';

  @override
  String get gitUiStage => 'Стадія';

  @override
  String gitUiArg0ChangedLine(String arg0) {
    return 'Змінений рядок $arg0';
  }

  @override
  String get gitUiContext => 'Контекст';

  @override
  String get gitUiExpandUnchangedContext => 'Розгорнути незамінний контекст';

  @override
  String get gitUiUnstageThisHunk => 'Вилучити цей блок з індексу';

  @override
  String get gitUiStageThisHunk => 'Додати цей блок до індексу';

  @override
  String gitUiEditStagedContentArg0(String arg0) {
    return 'Змінити вміст з сценами · $arg0';
  }

  @override
  String get gitUiWritingReviewedIndexResult =>
      'Запис результатів аналізу індексу';

  @override
  String get gitUiHead => 'HEAD';

  @override
  String get gitUiIndex => 'Індекс';

  @override
  String get gitUiWorkingTree => 'Робоче дерево';

  @override
  String gitUiHeadArg0(String arg0) {
    return 'HEAD · $arg0';
  }

  @override
  String get gitUiIndexEditableUTF8Blob =>
      'Індекс · придатний для редагування UTF- 8';

  @override
  String get gitUiUndo => 'Скасувати';

  @override
  String get gitUiRedo => 'Повторити';

  @override
  String get gitUiReloadIndexReview => 'Перезавантажити рецензування індексу?';

  @override
  String get gitUiReloadTheCurrentHEADIndexAndWorkingVersionsThisReplaces =>
      'Повторно завантажити поточні версії HEAD, індексу та робочих файлів. Незбережену чернетку редактора індексу буде замінено.';

  @override
  String get gitUiReplaceDraftAndReload =>
      'Замінити чернетку і перезавантаження';

  @override
  String get gitUiReloadVersions => 'Перезавантажити версії...';

  @override
  String get gitUiWriteEditedResultToThisIndexEntry =>
      'Записувати змінений результат до цього запису індексу';

  @override
  String get gitUiWorkingFilesRemainOnDiskReviewTheEditedIndexBefore =>
      'Робочі файли залишаються на диску. Перегляньте змінений індекс перед застосуванням.';

  @override
  String get gitUiReviewIndexTextFormatChanges =>
      'Перегляд змін формату індексу';

  @override
  String gitUiUpdateOnlyTheReviewedIndexEntryForArg0Arg1(
    String arg0,
    String arg1,
  ) {
    return 'Оновлювати лише елемент індексу для $arg0. $arg1';
  }

  @override
  String get gitUiWriteReviewedIndexResult =>
      'Записувати переглянутий результат індексу';

  @override
  String get gitUiTheEditedResultChangedDuringFormatReviewReviewItAgain =>
      'Під час рецензування формату результат змінено. Перегляньте його ще раз.';

  @override
  String get gitUiSynchronizeScrolling => 'Синхронізувати прокручування';

  @override
  String get gitUiReadOnlyRevisionContent => 'Вміст лише для читання';

  @override
  String get gitUiEditableIndexContent =>
      'З можливістю редагування вмісту індексу';

  @override
  String get gitUiTheRequestedRevisionIsOutsideTheCurrentFiltersResetFilters =>
      'Запитана модифікація знаходиться поза поточними фільтрами. Скинути фільтри, щоб їх було відкрито.';

  @override
  String get gitUiFilterLog => 'Журнал фільтрів';

  @override
  String get gitUiFilters => 'Фільтри...';

  @override
  String gitUiFiltersCount(String count) {
    return 'Фільтри ($count)...';
  }

  @override
  String get gitUiMessage => 'Повідомлення…';

  @override
  String get gitUiAuthor => 'Автор…';

  @override
  String get gitUiPath => 'Шлях...';

  @override
  String get gitUiDate => 'Дата...';

  @override
  String get gitUiMessageFilter => 'Фільтр повідомлення';

  @override
  String get gitUiAuthorFilter => 'Фільтр автора';

  @override
  String get gitUiPathFilter => 'Фільтр шляхів';

  @override
  String get gitUiMessage2 => 'Повідомлення';

  @override
  String get gitUiAuthor2 => 'Автор';

  @override
  String get gitUiPath2 => 'Шлях';

  @override
  String get gitUiDateFilter => 'Фільтр за датою…';

  @override
  String get gitUiResetFilters => 'Скинути фільтри';

  @override
  String get gitUiRefreshLog => 'Оновити журнал';

  @override
  String get gitUiGoToCommitReference => 'Перейти до надсилання/ надсилання...';

  @override
  String get gitUiBackToHEAD => 'До HEAD';

  @override
  String get gitUiOrderedCherryPick => 'Cherry-pick у вибраному порядку';

  @override
  String gitUiReviewCherryPickArg0(String arg0) {
    return 'Рецензування вибору вишні ($arg0)...';
  }

  @override
  String get gitUiCompareTwoSelectedRevisions =>
      'Порівняти дві вибрані модифікації...';

  @override
  String get gitUiToggleBranchesPane => 'Перемикач панелі гілок';

  @override
  String get gitUiFilterBranchesAndTags => 'Фільтрувати гілки і мітки';

  @override
  String gitUiCommitArg0(String arg0) {
    return 'Передати $arg0';
  }

  @override
  String get gitUiCommitDetails => 'Відомості про коміт';

  @override
  String gitUiReferenceArg0(String arg0) {
    return 'Посилання: $arg0';
  }

  @override
  String get gitUiSelectThisCommit => 'Вибрати цей коміт';

  @override
  String get gitUiBranchOrTag => 'Гілка або мітка';

  @override
  String get gitUiAllReferences => 'Всі посилання';

  @override
  String get gitUiLocal => 'Локальний';

  @override
  String get gitUiRemote => 'Віддалений репозиторій';

  @override
  String get gitUiTags => 'Теги';

  @override
  String get gitUiNoCommitsMatchTheCurrentFilters =>
      'Немає внесків, що відповідають поточним фільтрам.';

  @override
  String get gitUiObjectID => 'ІД об\' єкта';

  @override
  String get gitUiSubjectReferences => 'Тема / посилання';

  @override
  String get gitUiDate2 => 'Дата';

  @override
  String get gitUiGitCommits => 'Коміти Git';

  @override
  String get gitUiParents => 'Батьківські коміти';

  @override
  String gitUiArg0Parents(String arg0) {
    return 'Батьки $arg0';
  }

  @override
  String get gitUiLoadMoreCommits => 'Завантажити додаткові внески';

  @override
  String get gitUiLoadingChangedFiles => 'Завантаження змінених файлів';

  @override
  String get gitUiNoChangedFiles => 'Не змінено файлів';

  @override
  String get gitUiSelectACommit => 'Виберіть внеску';

  @override
  String gitUiCompareParentArg0Arg1(String arg0, String arg1) {
    return 'Порівняти батьківський вираз $arg0: $arg1';
  }

  @override
  String get gitUiChangedFiles => 'Змінені файли';

  @override
  String gitUiAuthorArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'Автор: $arg0 < $arg1 > $arg2';
  }

  @override
  String gitUiCommitterArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'Передача: $arg0 < $arg1 > $arg2';
  }

  @override
  String get gitUiShallowPartialBoundaryAParentObjectIsUnavailable =>
      'Обмежена/ частна границя: батьківський об\' єкт недоступний.';

  @override
  String get gitUiParentIsOutsideThisPageOrAShallowBoundary =>
      'Батьки знаходяться поза цією сторінкою або неглибокою межею.';

  @override
  String gitUiParentArg0(String arg0) {
    return 'Батьківський коміт $arg0';
  }

  @override
  String get gitUiCommitActions => 'Надіслати дії...';

  @override
  String get gitUiEmptyTree => 'порожнє дерево';

  @override
  String get gitUiCreateBranch2 => 'Створити гілку';

  @override
  String get gitUiCreateTag => 'Створити тег';

  @override
  String get gitUiCompareRevisions => 'Порівняти модифікації';

  @override
  String get gitUiOpenSnapshot => 'Відкрити знімок';

  @override
  String get gitUiRevertCommit => 'Повернути внеску';

  @override
  String get gitUiInteractiveRebaseAfterThisBoundary =>
      'Інтерактивне переосновування після цієї межі';

  @override
  String get gitUiResetCurrentBranch => 'Скинути поточну гілку';

  @override
  String get gitUiGoToCommitReference2 => 'Перейти до внеску/ пріоритету';

  @override
  String get gitUiEnterACommitIDOrReferenceToRevealInLog =>
      'Введіть ідентифікатор або посилання на відкриття у журналі.';

  @override
  String get gitUiTheRequestedRevisionIsUnavailable =>
      'Запитана модифікація недоступна.';

  @override
  String
  get gitUiRepositoryMetadataIsReadOnlyBranchInspectionAndComparisonRemain =>
      'Метадані сховища призначено лише для читання. Перевірка гілки і порівняння залишаються доступними.';

  @override
  String get gitUiWorkingFilesAreUnavailableOrReadOnlyBranchSwitchingAnd =>
      'Робочі файли недоступні або лише для читання. Перемикання і об\' єднання гілок неможливе.';

  @override
  String get gitUiSearchBranchesAndTags => 'Пошук гілок і тегів';

  @override
  String get gitUiNewBranch => 'Нова гілка…';

  @override
  String get gitUiLocalBranches => 'Локальні гілки';

  @override
  String get gitUiRemoteBranches => 'Віддалені гілки';

  @override
  String gitUiTracksArg0(String arg0) {
    return 'Доріжки $arg0';
  }

  @override
  String gitUiCheckedOutAtArg0(String arg0) {
    return 'Отримано на $arg0';
  }

  @override
  String get gitUiRefreshingBranchMetadata => 'Освіження метаданих гілки';

  @override
  String gitUiSwitchToArg0(String arg0) {
    return 'Перемкнути на $arg0';
  }

  @override
  String get gitUiOpenOccupiedWorktree => 'Відкрито зайнятого робочого дерева';

  @override
  String get gitUiCreateLocalTrackingBranch =>
      'Створити локальну гілку стеження...';

  @override
  String get gitUiCompareToCurrentHEAD => 'Порівняти з поточним HEAD';

  @override
  String get gitUiMergeIntoCurrentBranch => 'Об\' єднати до поточної гілки...';

  @override
  String get gitUiRename => 'Перейменувати...';

  @override
  String get gitUiChangeUpstream => 'Змінити вгору за течією...';

  @override
  String get gitUiDelete => 'Вилучити...';

  @override
  String get gitUiDeleteFromRemote => 'Вилучити з віддаленого...';

  @override
  String gitUiActionsForArg0(String arg0) {
    return 'Дії для $arg0';
  }

  @override
  String get gitUiLocalBranchName => 'Назва локальної гілки';

  @override
  String gitUiCreateAtArg0TheNewBranchWillBeCheckedOut(String arg0) {
    return 'Створити на $arg0. З\' явиться нова гілка.';
  }

  @override
  String gitUiTheLocalBranchWillTrackArg0AndBeCheckedOut(String arg0) {
    return 'Локальна гілка буде стежити за $arg0 і буде перевірена.';
  }

  @override
  String get gitUiChooseRemoteForDeletion => 'Оберіть віддалений для вилучення';

  @override
  String get gitUiDeleteRemoteReference => 'Вилучити віддалене посилання';

  @override
  String gitUiMergeArg0IntoArg1(String arg0, String arg1) {
    return 'Об\' єднати $arg0 в $arg1';
  }

  @override
  String gitUiRenameArg0(String arg0) {
    return 'Перейменувати $arg0';
  }

  @override
  String gitUiUpstreamForArg0(String arg0) {
    return 'Upstream для $arg0';
  }

  @override
  String get gitUiNoUpstream => 'Немає upstream';

  @override
  String gitUiDeleteArg0(String arg0) {
    return 'Вилучити $arg0?';
  }

  @override
  String gitUiArg0TargetArg1LocalDeletionOnlyAnUnmergedBranchIs(
    String arg0,
    String arg1,
  ) {
    return 'Ціль $arg0 $arg1 лише локальне вилучення. Необ\' єднану гілку заборонено.';
  }

  @override
  String get gitUiDelete2 => 'Видалити';

  @override
  String gitUiDeleteUnmergedBranchArg0(String arg0) {
    return 'Вилучити необ\' єднану гілку $arg0?';
  }

  @override
  String gitUiArg0GitReportsThisBranchIsNotFullyMergedExplicitly(String arg0) {
    return '$arg0 Git повідомляє про те, що цю гілку не повністю об\' єднано. Якраз після перевірки цих внесків вилучити локальне посилання; віддалені копії не змінюються.';
  }

  @override
  String get gitUiDeleteUnmergedLocalBranch =>
      'Вилучити необ\' єднану локальну гілку';

  @override
  String gitUiDestinationArg0Arg1(String arg0, String arg1) {
    return 'Призначення: $arg0 · $arg1';
  }

  @override
  String get gitUiSourceBranchOrTag => 'Гілка або мітка джерела';

  @override
  String get gitUiMergePolicy => 'Правила об\' єднання';

  @override
  String get gitUiFastForwardWhenPossible => 'Перемотати швидко, якщо можливо';

  @override
  String get gitUiAlwaysCreateAMergeCommit =>
      'Завжди створювати внесок до об\' єднання';

  @override
  String get gitUiFastForwardOnly => 'Лише швидкий перемотування вперед';

  @override
  String get gitUiSquashIntoStagedChanges =>
      'Перемішування у зміни, що відбуваються';

  @override
  String get gitUiStopBeforeCreatingTheMergeCommit =>
      'Зупинитись перед створенням процесу об\' єднання';

  @override
  String get gitUiFastForwardIsDisabledSoHEADCannotMoveBeforeReview =>
      'Швидке перемотування вимкнено, щоб HEAD не перемістився до перевірки.';

  @override
  String get gitUiLeavesStagedChangesForASeparateCommitThisIsNot =>
      'Залишає зареєстровані зміни для окремого внеску; це не є продовженням об\' єднання.';

  @override
  String get gitUiConflictsRemainAvailableInTheSharedResolutionWorkspace =>
      'Конфлікти залишаються у робочому просторі спільної роздільної здатності.';

  @override
  String get gitUiAddRemote => 'Додати віддалений...';

  @override
  String gitUiFetchArg0PushArg1(String arg0, String arg1) {
    return 'Отримання: $arg0 Push: ${arg1}X';
  }

  @override
  String get gitUiRemoveRemote => 'Вилучити віддалений...';

  @override
  String get gitUiChangeFetchURL => 'Змінити адресу отримання...';

  @override
  String get gitUiAddPushDestination => 'Додати призначення натискання...';

  @override
  String get gitUiRemovePushDestination => 'Вилучити призначення натискання...';

  @override
  String gitUiManageArg0(String arg0) {
    return 'Керування $arg0';
  }

  @override
  String get gitUiRemoteName => 'Віддалена назва';

  @override
  String get gitUiNewRemoteName => 'Нова віддалена назва';

  @override
  String get gitUiRepositoryURLOrLocalSource =>
      'Адреса URL сховища або локальне джерело';

  @override
  String get gitUiEnterTheExactReviewedDestinationToRemove =>
      'Введіть точне переглянуте місце призначення, яке слід вилучити.';

  @override
  String get gitUiCredentialsAreSuppliedByConfiguredHelpersOrAPrivatePrompt =>
      'Реєстрації надано налаштованими допоміжними засобами або особистим запрошенням.';

  @override
  String gitUiRemoveRemoteArg0(String arg0) {
    return 'Вилучити віддалений $arg0?';
  }

  @override
  String
  get gitUiRemovesLocalRemoteConfigurationAndTrackingReferencesItDoesNot =>
      'Вилучає локальне віддалене налаштування і стеження за посиланнями. Сховище сервера не буде вилучено.';

  @override
  String get gitUiRemoveRemote2 => 'Вилучити віддалений';

  @override
  String get gitUiCommitScopeEntireRepository =>
      'Область передання: ціле сховище';

  @override
  String get gitUiCachedTracking => 'Кешоване стеження';

  @override
  String get gitUiAmendLastCommit => 'Змінити останній коміт';

  @override
  String get gitUiConfiguredHooksAndSigningAreRespected =>
      'Вшановано налаштовані гачки і підписання.';

  @override
  String get gitUiRewritesTheSelectedHEADCommitRemoteTrackingCannotProveIt =>
      'Перезаписує вибраний коміт HEAD. Відстеження віддалених гілок не доводить, що він не опублікований.';

  @override
  String get gitUiRepository => 'Репозиторій';

  @override
  String gitUiDetachedArg0(String arg0) {
    return 'Відокремлений $arg0';
  }

  @override
  String get gitUiLog => 'Історія';

  @override
  String get gitUiRepositoryActions => 'Дії з репозиторієм';

  @override
  String gitUiCachedTrackingUpstreamAheadAheadBehindBehind(
    String upstream,
    String ahead,
    String behind,
  ) {
    return 'Кеш відстеження · $upstream · попереду: $ahead · позаду: $behind';
  }

  @override
  String get gitUiBareRepositoryNoWorkingTreeOpenLogToInspectIts =>
      'Сховище bre · немає робочого дерева. Відкрити журнал для перевірки його журналу.';

  @override
  String get gitUiReadOnlyRepositoryStagingAndCommitsAreUnavailable =>
      'Сховище лише для читання · зафіксовування і внески недоступні.';

  @override
  String get gitUiRepositoryStatusUnavailable => 'Стан сховища недоступний';

  @override
  String gitUiAmendRevision(String revision) {
    return 'Amind $revision';
  }

  @override
  String get gitUiAddSignOffTrailer => 'Додати рядок підтвердження';

  @override
  String get gitUiUseConfiguredSigningPolicy =>
      'Використовувати налаштовані правила підписування';

  @override
  String get gitUiCryptographicallySignThisCommit =>
      'Криптографія позначення цього внеску';

  @override
  String get gitUiDoNotSignThisCommit => 'Не підписувати цей внесок';

  @override
  String get gitUiRecentCommitMessages =>
      'Нещодавні повідомлення для надсилання...';

  @override
  String get gitUiUseConfiguredCommitTemplate =>
      'Використовувати налаштований шаблон передачі...';

  @override
  String get gitUiAuthorIdentityAndConfiguredHooks =>
      'Профіль автора і налаштовані гачки...';

  @override
  String get gitUiDraftMessage => 'Чернеткове повідомлення...';

  @override
  String get gitUiCommitOptions => 'Параметри коміту';

  @override
  String gitUiDraftRetainedInMemorySavingItFailedArg0(String arg0) {
    return 'Чернетка зберігається у пам\' яті; її збереження зазнало невдачі. $arg0';
  }

  @override
  String get gitUiCommitMessage => 'Повідомлення коміту';

  @override
  String get gitUiGitOperationInProgress => 'Зараз виконується операція Git';

  @override
  String get gitUiCancel => 'Скасувати';

  @override
  String get gitUiAmendStaged => 'Amed gamed';

  @override
  String gitUiCommitStagedCount(String count) {
    return 'Створити коміт з індексу ($count)';
  }

  @override
  String get gitUiCommitAndPush => 'Створити коміт і надіслати';

  @override
  String get gitUiNoReadableCommitTemplateIsConfigured =>
      'Не налаштовано придатний для читання шаблон внеску.';

  @override
  String get gitUiCommitIdentityAndHooks => 'Передавати особу і гачки';

  @override
  String get gitUiRecentMessages => 'Нещодавні повідомлення';

  @override
  String get gitUiReplaceMessageDraft => 'Замінити чернетку повідомлення?';

  @override
  String get gitUiReplaceTheExistingCommitMessageWithTheSelectedMessage =>
      'Замінити існуюче повідомлення про внеску вибраним повідомленням?';

  @override
  String get gitUiReplaceDraft => 'Замінити чернетку';

  @override
  String gitUiLocalCommitArg0Exists(String arg0) {
    return 'Місцевий внесок у $arg0 існує.';
  }

  @override
  String gitUiLocalCommitArg0ExistsReviewLogBeforeAttemptingAnotherCommit(
    String arg0,
  ) {
    return 'Локальний внесок до $arg0 існує. Переглянути журнал перед тим, як спробувати внести інший внесок. Обробку повідомлення було збережено.';
  }

  @override
  String get gitUiCommitAuthorName => 'Надіслати ім\' я автора';

  @override
  String get gitUiCommitAuthorEmail => 'Надіслати листа автора';

  @override
  String get gitUiConfiguredDefault => 'налаштування типового';

  @override
  String get gitUiOpenpgp => 'OpenPGP';

  @override
  String gitUiSigningArg0Arg1(String arg0, String arg1) {
    return 'Підписування: $arg0 · $arg1';
  }

  @override
  String gitUiConfiguredHooksArg0(String arg0) {
    return 'Налаштовані гаки: $arg0';
  }

  @override
  String get gitUiASignOffTrailerIsAStatementInTheMessage =>
      'Рядок підтвердження в повідомленні відрізняється від криптографічного підпису. Дані автора зберігаються лише в локальній конфігурації репозиторію; чернетка зберігається.';

  @override
  String get gitUiSaveRepositoryIdentity => 'Зберегти профіль сховища';

  @override
  String get gitUiStaged => 'В індексі';

  @override
  String get gitUiUntracked => 'Невідстежувані';

  @override
  String get gitUiUnstaged => 'Поза індексом';

  @override
  String get gitUiConflicts => 'Конфлікти';

  @override
  String get gitUiNoChanges => 'Немає змін';

  @override
  String get gitUiRepositoryChangeTree => 'Сховище міняє дерево';

  @override
  String get gitUiChanges => 'Зміни';

  @override
  String gitUiGroupCount(String group, String count) {
    return '$group ($count)';
  }

  @override
  String get gitUiExpand => 'Розгорнути';

  @override
  String get gitUiCollapse => 'Згорнути';

  @override
  String get gitUiUnstageFile => 'Вилучити файл з індексу';

  @override
  String get gitUiStageFile => 'Додати файл до індексу';

  @override
  String get gitUiExpandGroup => 'Розгорнути групу';

  @override
  String get gitUiCollapseGroup => 'Згорнути групу';

  @override
  String get gitUiReviewDifference => 'Переглянути різницю';

  @override
  String get gitUiUnstageSelectedFiles => 'Вилучити вибрані файли з індексу';

  @override
  String get gitUiStageSelectedFiles => 'Додати вибрані файли до індексу';

  @override
  String get gitUiFileHistoryAndBlame => 'Файл Історія і звинувачення...';

  @override
  String get gitUiDeleteUntrackedFile => 'Вилучити незатриманий файл...';

  @override
  String get gitUiDiscardUnstagedChange => 'Відкинути незаплановану зміну...';

  @override
  String get gitUiFileHistory => 'Історія файлу';

  @override
  String gitUiDiscardUnstagedArg0(String arg0) {
    return 'Відкинути незастаріле $arg0?';
  }

  @override
  String gitUiArg0BytesArg1ReplacesWorkingContentWithTheIndexOr(
    String arg0,
    String arg1,
  ) {
    return '$arg0 байтів * $arg1 Замінює робочий вміст індексом або вилучає цей файл, у якому немає доріжки. Затриманий вміст зберігається. Перш за все слід переглянути збережені документи вузлів.';
  }

  @override
  String get gitUiDeleteUntrackedFile2 => 'Вилучити файл без стеження';

  @override
  String get gitUiDiscardWorkingChange => 'Відкинути робочу зміну';

  @override
  String gitUiDeleteREMOTEReferenceArg0(String arg0) {
    return 'Вилучити посилання $arg0';
  }

  @override
  String get gitUiThisRemovesTheReferenceOnEveryActualPushDestinationListed =>
      'Ця дія вилучає посилання на всі поточні призначення для пересування на місце, перелічені нижче. У програмі зберігаються локальні гілки/ мітки. Очікувані підказки буде виправлено за допомогою цього рецензування.';

  @override
  String get gitUiReferenceDoesNotExist => 'Посилання не існує';

  @override
  String gitUiArg0ExpectedTipArg1(String arg0, String arg1) {
    return 'Очікувана підказка $arg0: $arg1';
  }

  @override
  String get gitUiRemoteDeletionCompleted => 'Віддалене вилучення завершено.';

  @override
  String gitUiDeleteArg0FromTheRemote(String arg0) {
    return 'Вилучити $arg0 з віддаленого?';
  }

  @override
  String get gitUiTheExactDestinationTipsShownAboveWillBeRemovedAny =>
      'Точні підказки призначення, показані вище, буде вилучено. Будь- яка змінена віддалена підказка зупиняє операцію для наступного повторення.';

  @override
  String get gitUiReviewAndDeleteFromRemote =>
      'Перегляд і вилучення з віддаленого...';

  @override
  String get gitUiDestinationReference => 'Посилання на призначення';

  @override
  String get gitUiReviewDestinations => 'Перегляд призначення';

  @override
  String get gitUiNewRemoteBranch => 'нова віддалена гілка';

  @override
  String gitUiArg0Arg1ExpectedArg2(String arg0, String arg1, String arg2) {
    return '$arg0\n$arg1 · очікується: $arg2';
  }

  @override
  String get gitUiADestinationHasCommitsThatAreUnavailableLocallyFetchThat =>
      'У місці призначення є внески, які не доступні локально. Ознайомтеся з призначенням, перш ніж переглядати вихідний журнал.';

  @override
  String get gitUiFetchReviewedDestination =>
      'Отримати переглянуте призначення';

  @override
  String get gitUiChooseADestinationAndReviewTheOutgoingCommits =>
      'Оберіть місце призначення і перегляньте вихідні внески.';

  @override
  String get gitUiNoOutgoingCommits => 'Без вихідних внесків';

  @override
  String get gitUiSelectAnOutgoingCommit => 'Виберіть вихідний внесок';

  @override
  String get gitUiLoadMoreOutgoingCommits => 'Завантажити більш вихідні внески';

  @override
  String get gitUiSetThisDestinationAsUpstream =>
      'Встановити це місце як вгору за течією';

  @override
  String get gitUiChooseExactTagsToPublish =>
      'Виберіть точні мітки для оприлюднення';

  @override
  String get gitUiTagsNone => 'Мітки: немає';

  @override
  String gitUiTagsArg0Selected(String arg0) {
    return 'Мітки: обрано $arg0';
  }

  @override
  String gitUiPublishExactlyArg0(String arg0) {
    return 'Оприлюднити точно: $arg0';
  }

  @override
  String get gitUiPushCompletedTheLocalCommitRemainsAvailableInLog =>
      'Натисніть кнопку. Внесок локально не завершено у Log.';

  @override
  String get gitUiForceRequiresTheExactDestinationTipsShownInThisReview =>
      'Примусове надсилання вимагає точного збігу вершин цільових посилань із показаними під час перевірки.';

  @override
  String get gitUiForceWithReviewedLease => 'Сила с прослушенной арендой...';

  @override
  String get gitUiPush => 'Надіслати';

  @override
  String get gitUiForcePushWithReviewedLeases =>
      'Примусово штовхати рецензовані оренди?';

  @override
  String gitUiRewriteArg0OnlyIfEveryRemoteDestinationStillHasThe(String arg0) {
    return 'Переписувати $arg0, лише якщо на кожному віддаленому місці все ще є точне зауваження, показане вище.\n';
  }

  @override
  String get gitUiOtherPeopleMayAlreadyUseThisHistoryABackgroundFetch =>
      'Інші користувачі вже можуть використовувати цю історію. Фонове отримання не оновить цю умову безпечного перезапису.';

  @override
  String get gitUiForceWithLease => 'Примусово орендувати';

  @override
  String
  get gitUiTheRemoteOutcomeIsUncertainReviewDestinationsAgainBeforeAnother =>
      'Віддалений результат не є певним. Перегляньте місця призначення ще раз перед наступним перетягуванням.';

  @override
  String gitUiParentArg0Arg1(String arg0, String arg1) {
    return 'Батьківський $arg0 · $arg1';
  }

  @override
  String get gitUiRemoteToFetch => 'Віддалений для звантаження';

  @override
  String get gitUiPruneDeletedRemoteTrackingBranches =>
      'Вилучити вилучені гілки з віддаленими композиціями';

  @override
  String
  get gitUiFetchUpdatesRemoteTrackingInformationWithoutReplacingWorkingFiles =>
      'Отримувати оновлення даних з віддаленого стеження без заміни робочих файлів.';

  @override
  String get gitUiFetch => 'Отримати';

  @override
  String get gitUiSourceRemote => 'Джерело віддалене';

  @override
  String get gitUiSourceBranch => 'Вихідна гілка';

  @override
  String get gitUiReviewedStrategy => 'Рецензована стратегія';

  @override
  String get gitUiMerge => 'Злити';

  @override
  String get gitUiRebase => 'Перебазувати';

  @override
  String get gitUiStopIfTheDestinationCannotFastForwardNeverMergeOr =>
      'Зупинка, якщо призначення не може пришвидшити перемотування, ніколи не об\' єднувати або не відновлювати.';

  @override
  String get gitUiMergeWithAMergeCommitIncludingWhenFastForwardIs =>
      'Об\' єднати з внеском об\' єднання, зокрема, якщо можливо пришвидшити виконання дії.';

  @override
  String get gitUiMergeAllowFastForwardWhenPossible =>
      'Об\' єднання; за можливості дозволяє пришвидшити виконання дій.';

  @override
  String get gitUiRebaseLocalHistoryWhilePreservingLocalMergeCommits =>
      'Повторно створити локальний журнал під час збереження локального об\' єднання.';

  @override
  String get gitUiRebaseLocalCommitsAsALinearHistory =>
      'Перезапустити локальні документи як лінійну.';

  @override
  String get gitUiGitIsConfiguredForInteractiveRebaseSelectAPullStrategy =>
      'Git налаштовано на інтерактивну реbase. Виберіть стратегію перетягування явно тут або звантажте і відкрийте rebase... для перегляду плану.';

  @override
  String get gitUiUseReviewedOrdinaryRebaseForThisPull =>
      'Використовувати рецензовану звичайну повторну базу для цього перетягування';

  @override
  String get gitUiOptions => 'Параметри';

  @override
  String get gitUiAlwaysCreateAMergeCommitNoFastForward =>
      'Завжди створювати внесення об\' єднання (без перемотування вперед)';

  @override
  String get gitUiPreserveLocalMergeCommits =>
      'Зберігати локальне об\' єднання';

  @override
  String get gitUiLocalChangesMayPreventPullReviewCommitThemOrExplicitly =>
      'Локальні зміни можуть заборонити перетягування. Рецензування/ задання цих змін або явно створення замаху.';

  @override
  String get gitUiStashes => 'Відкладені зміни';

  @override
  String get gitUiCreateOrReviewStash => 'Створити або переглянути сховані...';

  @override
  String get gitUiPullWithSelectedStrategy => 'Тягнути з обраною стратегією';

  @override
  String get gitUiRepositoryURLOrLocalGitSource =>
      'Адреса URL сховища або локальне джерело Git';

  @override
  String get gitUiHttpsSSHOrLocalPath => 'HTTPS, SSH або локальний шлях';

  @override
  String get gitUiFolderToInitialize => 'Тека для ініціалізації';

  @override
  String get gitUiFinalCloneDestination => 'Остаточне призначення клону';

  @override
  String get gitUiChoose => 'Вибрати...';

  @override
  String get gitUiCreatesGitMetadataOnlyExistingFilesAreNotStagedOr =>
      'Створює лише метадані Git. Існуючі файли не було створено або виконано.';

  @override
  String get gitUiTheFinalDestinationMustBeAbsentOrEmptyExistingUser =>
      'Кінцева тека має бути відсутньою або порожньою. Наявні дані користувача ніколи не перезаписуються.';

  @override
  String get gitUiInitialBranchBlankUsesEffectiveGitPolicy =>
      'Початкова гілка · порожнє використовує ефективну політику Git';

  @override
  String get gitUiSelectedBranchOptional => 'Вибрана гілка · необов\' язкова';

  @override
  String get gitUiExplicitlyInitializeUpdateSubmodulesRecursively =>
      'Рекурсивно ініціалізувати/надати підмодулі';

  @override
  String get gitUiPreparingGitOperation => 'Підготовка дії Git...';

  @override
  String get gitUiThisAttemptCreated => 'Цю спробу створеноError message';

  @override
  String get gitUiTheDestinationExistedBeforeThisAttempt =>
      'Місце призначення існувало до такої спроби:';

  @override
  String get gitUiTheDirectoryRemainsForInspectionReviewItBeforeAnotherClone =>
      'Каталог залишається для перевірки. Перегляньте його перед іншою спробою клонування.';

  @override
  String get gitUiNoDestinationDirectoryRemains =>
      'Не залишилося каталогу призначення.';

  @override
  String get gitUiCancelProcess => 'Скасувати процес';

  @override
  String get gitUiInitialize => 'Ініціалізувати';

  @override
  String get gitUiClone => 'Клонувати';

  @override
  String get gitUiChooseNewBase => 'Вибрати нову базу';

  @override
  String get gitUiChooseUpstreamBoundary => 'Вибрати межу upstream';

  @override
  String get gitUiNewBase => 'Нова база';

  @override
  String get gitUiUpstreamBoundaryExcluded => 'Межа upstream · виключена';

  @override
  String get gitUiSameAsUpstreamBoundary => 'Як межа upstream';

  @override
  String get gitUiChooseBranchTagOrCommit => 'Вибрати гілку, тег або коміт…';

  @override
  String get gitUiUseUpstreamAsNewBase =>
      'Використовувати вгору по стрічці як нову базу';

  @override
  String get gitUiChooseAValidBranchTagOrCommitFromLog =>
      'Оберіть чинну гілку, мітку або внеску з журналу.';

  @override
  String get gitUiTheFirstRetainedCommitInABranchBlockCannotSquash =>
      'Перший збережений коміт блоку гілки не може використовувати squash або fixup: перед ним немає цільового коміту.';

  @override
  String gitUiBranchBlockArg0(String arg0) {
    return 'Блок філіалу $arg0\n';
  }

  @override
  String get gitUiRewordWillRequestANewMessage =>
      '[Реєслово запитає про нове повідомлення]\n';

  @override
  String get gitUiPlannedCommitMessages =>
      'Заплановані повідомлення про внеску';

  @override
  String
  get gitUiOriginalCombinedMessagePreviewGitRequestsTheFinalRewordSquash =>
      'Попередній/комбінований перегляд повідомлення · Git надсилає запит на остаточні повторні повідомлення';

  @override
  String gitUiResultArg0Arg1(String arg0, String arg1) {
    return 'Результат $arg0 $arg1';
  }

  @override
  String gitUiCurrentBranchBranch(String branch) {
    return 'Поточна гілка: $branch';
  }

  @override
  String get gitUiDetachedHEAD2 => 'Від\'єднаний HEAD';

  @override
  String
  get gitUiRebaseRewritesCommitIdentitiesRemoteTrackingInformationCannotProveHistory =>
      'Перебазування змінює ідентифікатори комітів. Дані відстеження віддалених гілок не доводять, що історія ніколи не публікувалася.';

  @override
  String get gitUiIncludeRootCommits => 'Включити кореневі коміти';

  @override
  String get gitUiMergeCommits => 'Об\' єднати внески';

  @override
  String get gitUiFlattenHistory => 'Зробити історію лінійною';

  @override
  String get gitUiPreserveBranchStructure => 'Зберегти структуру гілок';

  @override
  String get gitUiAutosquash => 'Автооб\'єднання';

  @override
  String get gitUiPrepareGitPlan => 'Підготувати план Git';

  @override
  String gitUiCommitsToReplayCount(String count) {
    return 'Коміти для повторного застосування: $count';
  }

  @override
  String get gitUiIncludesAllRootCommitsReachableFromThisBranch =>
      'Включає всі внески до кореневої копії, які можна отримати з цієї гілки.';

  @override
  String gitUiCommitsAfterBoundaryWillBeReplayedOntoBaseTheBoundary(
    String boundary,
    String base,
  ) {
    return 'Коміти після $boundary буде повторно застосовано поверх $base; сам граничний коміт виключено.';
  }

  @override
  String get gitUiRoot => 'Корінь';

  @override
  String get gitUiGitBranchLabelResetMergeStructure =>
      'Структура Git branch/ label/reset/ mergeName';

  @override
  String get gitUiChooseAnExplicitOldBoundaryOrRootModeThenPrepare =>
      'Оберіть чітко старий режим границі або режиму адміністратора, а потім підготуйте план.';

  @override
  String get gitUiMoveUp => 'Угору';

  @override
  String get gitUiMoveDown => 'Униз';

  @override
  String get gitUiResetPlan => 'Скинути план';

  @override
  String gitUiBranchBlockArg02(String arg0) {
    return ' · блок гілки $arg0';
  }

  @override
  String get gitUiSelectACommitForDetailsAndChangedFiles =>
      'Оберіть внеску для подробиць та змінених файлів';

  @override
  String get gitUiPreviewCombinedCommitMessages =>
      'Перегляд комбінованих повідомлень надсилання...';

  @override
  String get gitUiAltMovesTheSelectedCommitUnrelatedBranchReferencesWillNot =>
      'Alt+↑/ ↓ пересуває вибраний внесок. Не пов\' язані гілки не буде автоматично оновлено.';

  @override
  String get gitUiCancelPlan => 'Скасувати план';

  @override
  String get gitUiStartReviewedRebase => 'Почати перевірене перебазування?';

  @override
  String gitUiRewriteArg0PlannedCommitsOnArg1DroppedCommitsRemainVisibly(
    String arg0,
    String arg1,
  ) {
    return 'Переписування $arg0 запланованих внесків на $arg1. Викинути внески залишаться видимими у цьому плані до початку.';
  }

  @override
  String get gitUiStartRebase => 'Почати перебазування';

  @override
  String get gitUiNoContinuingGitOperation => 'Немає продовженої дії Git';

  @override
  String get gitUiStoppedForEditingAmend =>
      ' · зупинено для редагування/ amend';

  @override
  String get gitUiTheseAreUnmergedIndexEntriesPossiblyFromAStashApplication =>
      'Ці записи не об\' єднані, можливо, за допомогою програми, що заховається. У Git не залишилося жодного сховища або команди перервано.';

  @override
  String get gitUiEditTheWorkingFilesStageAndAmendTheCurrentCommit =>
      'Змінити робочі файли, сцену і змінити поточний внесок, а потім продовжити повторну базу даних.';

  @override
  String gitUiArg0Arg1UnmergedStagesArg2(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return '$arg0$arg1 · незлиті стадії індексу $arg2';
  }

  @override
  String get gitUiTheIndexHasNoUnresolvedEntries =>
      'Індекс не має невирішених записів.';

  @override
  String get gitUiKeepTheCurrentCommitAsAnEmptyCommit =>
      'Залишити поточний внесок порожнім';

  @override
  String get gitUiTheRealIndexHasNoStagedChangesCreateAnExplicit =>
      'Справжній індекс не має змін, які було внесено до гри. Створіть явні порожні внески, а потім продовжіть послідовник, якщо він залишиться активним.';

  @override
  String get gitUiKeepEmptyCommit => 'Залишити порожній внесок...';

  @override
  String get gitUiGitWillTryToReturnToTheOperationSStarting =>
      'Git спробує повернутися до початку операції. Відновлення попередніх змін поза індексом, невідстежуваних і незбережених даних не гарантується.';

  @override
  String get gitUiSkipTheCurrentCommitAndContinueWithTheNextPlanned =>
      'Пропустити поточний внесок і продовжити виконання наступного запланованого внеску.';

  @override
  String
  get gitUiForgetThisOperationSBookkeepingWhileRetainingTheCurrentFiles =>
      'Прибрати службовий стан цієї операції, зберігши поточні файли та індекс.';

  @override
  String gitUiContinueArg0(String arg0) {
    return 'Продовжити $arg0';
  }

  @override
  String get gitUiReloadConflictVersions =>
      'Перезавантажити версії конфліктів?';

  @override
  String get gitUiReplaceTheUnsavedResultDraftWithTheCurrentWorkingFile =>
      'Замінити незбережений чернеток результатів на поточний робочий файл. Збережений робочий вміст зберігається.';

  @override
  String get gitUiLoadingConflictVersions =>
      'Завантаження версій конфліктів...';

  @override
  String get gitUiLoadingConflict => 'Завантаження конфлікту';

  @override
  String get gitUiBaseLeft => 'База → ліворуч';

  @override
  String get gitUiBaseRight => 'База → праворуч';

  @override
  String get gitUiNoBaseEntryForThisConflict =>
      'Немає базового запису для цього конфлікту';

  @override
  String get gitUiAcceptEntireLeftFile => 'Прийняти весь лівий файл...';

  @override
  String get gitUiAcceptEntireRightFile => 'Прийняти весь правий файл…';

  @override
  String get gitUiPreviousConflictRegion => 'Попередній конфлікт';

  @override
  String get gitUiNextConflictRegion => 'Наступний регіон конфліктів';

  @override
  String get gitUiManualResolution => 'Роздільна здатність вручну';

  @override
  String gitUiRegionArg0Arg1Arg2Reviewed(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return 'Регіон $arg0/ $arg1 · $arg2 вивчений';
  }

  @override
  String
  get gitUiSourceAlignmentExceededTheTextComparisonLimitSourcePanesRemain =>
      'Вирівнювання джерела перевищило обмеження на порівняння тексту, панелі вихідних кодів залишаються доступними для перевірки вручну.';

  @override
  String get gitUiAcceptLeftRegion => 'Прийняти ліву ділянку';

  @override
  String get gitUiAcceptRightRegion => 'Прийняти правий регіон';

  @override
  String get gitUiKeepManualResultForRegion =>
      'Зберігати вручну результат для регіону';

  @override
  String get gitUiApplyGitSNonConflictingChanges =>
      'Застосувати зміни, які не суперечать одна одній?';

  @override
  String get gitUiReplaceTheCurrentResultDraftWithGitSMergePreview =>
      'Замінити поточну чернетку результату попереднім переглядом злиття Git. Незбережені ручні зміни буде відкинуто; робочий файл не зміниться до збереження.';

  @override
  String get gitUiUseMergePreview => 'Перегляд об\' єднання';

  @override
  String get gitUiApplyNonConflictingChanges =>
      'Застосувати неконфліктні зміни...';

  @override
  String get gitUiLeftSource => 'Ліве джерело';

  @override
  String get gitUiResult => 'Результат';

  @override
  String get gitUiRightSource => 'Праве джерело';

  @override
  String get gitUiStage2 => 'Крок No2';

  @override
  String get gitUiStage3 => 'Крок No3';

  @override
  String
  get gitUiConflictVersionsAreUnavailableRefreshToReviewTheirCurrentState =>
      'Конфліктні версії недоступні. Оновити, щоб переглянути їх поточний стан.';

  @override
  String get gitUiResultSavedToDiskTheIndexStillDeterminesWhetherThis =>
      'Результат збережено на диск. Індекс все ще визначає чи буде визначено цей файл.';

  @override
  String get gitUiSaveResultDraft => 'Зберегти чернетку результату';

  @override
  String get gitUiApplyResultAndStageResolution =>
      'Застосувати результат і додати розв\'язання до індексу';

  @override
  String get gitUiResultEditableUTF8WorkingContent =>
      'Результат · придатний для редагування вміст UTF- 8';

  @override
  String get gitUiEditableConflictResult => 'Змінний результат конфлікту';

  @override
  String gitUiLeftArg0Arg1RightArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'Ліворуч: $arg0 · $arg1\nПраворуч: $arg2 · $arg3';
  }

  @override
  String get gitUiChooseContentDeletionOrASubmoduleCommitExplicitlyNoBinary =>
      'Виберіть вміст, вилучення або підмодуль явного надсилання. Не буде розшифровано двійкові дані як придатний для редагування текст.';

  @override
  String get gitUiUseEntireLeftContent =>
      'Використовувати весь вміст ліворуч...';

  @override
  String get gitUiUseEntireRightContent => 'Використати весь правий вміст…';

  @override
  String get gitUiDeleteThisPath => 'Вилучити цей шлях...';

  @override
  String get gitUiResolvedSubmoduleCommit => 'Вирішене внесення підмодулю';

  @override
  String get gitUiStageThisExactGitlinkInTheParentThisDoesNot =>
      'Крокувати з точним gitlink у батьківському елементі. Ця дія не перевіряє або не надсилає підмодуль.';

  @override
  String get gitUiSetResolvedGitlink => 'Встановити розв\' язане gitlink...';

  @override
  String gitUiBaseStageArg0(String arg0) {
    return 'Base → Stage $arg0';
  }

  @override
  String get gitUiTheResultWasEditedKeepTheManualResultOrSelect =>
      'Результат було змінено. Тримайте результат вручну або виберіть іншу незамінну область.';

  @override
  String gitUiApplyArg0Resolution(String arg0) {
    return 'Застосувати розв\'язання «$arg0»?';
  }

  @override
  String get gitUiStageTheChosenGitlinkCommitInTheParentTheSubmodule =>
      'Крок виконання обраного пункту gitlink внеску до батьківського елемента. Звантаження підмодулів і файли з ним не буде замінено.';

  @override
  String gitUiReplacesTheEntireWorkingPathArg0AndStagesTheDecision(
    String arg0,
  ) {
    return 'Заміняє весь робочий шлях $arg0 і робить кроками рішення. Поточний робочий вміст і всі незбережені чернетки результатів буде відкинуто.';
  }

  @override
  String get gitUiApplyEntireFileDecision => 'Застосувати ціле рішення файла';

  @override
  String get gitUiStageThisConflictResolution =>
      'Стати причиною вирішення конфлікту?';

  @override
  String gitUiUseTheEntireEditedResultAsArg0GitRecordsThe(
    String arg0,
    String arg1,
  ) {
    return 'Використовувати весь змінений результат як $arg0. Git записує шлях, який визначено, якщо його було встановлено. Спочатку перегляньте всі потрібні дані. $arg1';
  }

  @override
  String get gitUiApplyAndStage => 'Застосувати й додати до індексу';

  @override
  String get gitUiReviewResultTextFormatChanges =>
      'Перегляд змін формату тексту результату';

  @override
  String get gitUiSaveReviewedResult => 'Зберегти переглянутий результат';

  @override
  String
  get gitUiNativeGitTableAccessibilityIsUnavailableRetryAfterReconnectingThe =>
      'Доступність таблиці Git недоступна. Спробуйте повторно повторно з\' єднатися з програмою.';

  @override
  String get gitUiSans => 'Санcameroon_ departments. kgm';

  @override
  String get gitUiSelect => 'Вибрати';

  @override
  String get gitUiContextMenu => 'Контекстне меню';

  @override
  String get gitUiCopyText => 'Копіювати текст';

  @override
  String get gitUiLoadingRow => 'Завантаження рядка';

  @override
  String get gitUiRetry => 'Повторити';

  @override
  String get gitUiGitMessage => 'Повідомлення Git';

  @override
  String get gitUiCancelPrompt => 'Скасувати запрошення';

  @override
  String get gitUiUseMessageAndContinue =>
      'Використовувати повідомлення і продовжувати';

  @override
  String get gitUiRespondPrivately => 'Відповісти приватно';

  @override
  String gitUiViewPreferencesCouldNotBeSavedArg0(String arg0) {
    return 'Не вдалося зберегти параметри перегляду: $arg0';
  }

  @override
  String gitUiCommitDraftStorageArg0(String arg0) {
    return 'Складання чернеток: $arg0';
  }

  @override
  String gitUiViewPreferencesCouldNotBeReadArg0(String arg0) {
    return 'Параметри перегляду неможливо прочитати: $arg0';
  }

  @override
  String gitUiCommitDraftWasRetainedInMemoryButCouldNotBe(String arg0) {
    return 'Чернетку надсилання збережено у пам\' яті, але не вдалося зберегти: $arg0';
  }

  @override
  String get gitUiTheReviewedRepositoryIsReadOnlyForThisOperationHistory =>
      'Переглянуте сховище призначено лише для цієї операції. Історія і перевірка вмісту залишаються доступними.';

  @override
  String gitUiGitReturnedArg0TheApplicationCouldNotRefreshItsDocuments(
    String arg0,
    String arg1,
  ) {
    return 'Git повернула $arg0. Програма не змогла оновити свої документи: $arg1';
  }

  @override
  String get gitUiSelectCommitInLog => 'Вибрати коміт в історії…';

  @override
  String get gitUiCurrentBranch => 'Поточна гілка';

  @override
  String get gitUiNoMatchingBranchesOrTagsSelectACommitInLog =>
      'Немає відповідних гілок або теґів. Виберіть внесок у журнал.';

  @override
  String get gitUiBranches => 'Гілки';

  @override
  String get gitUiPushCommits => 'Надіслати коміти';

  @override
  String gitUiPullIntoArg0(String arg0) {
    return 'Втягнися у $arg0';
  }

  @override
  String gitUiResolveArg0(String arg0) {
    return 'Вирішіть $arg0';
  }

  @override
  String get gitUiCurrentOperation => 'Поточна операція';

  @override
  String get gitUiRebaseCommits => 'Перебазувати коміти';

  @override
  String get gitUiFetch2 => 'Отримати…';

  @override
  String get gitUiPull => 'Отримати й інтегрувати…';

  @override
  String get gitUiPush2 => 'Надіслати…';

  @override
  String get gitUiBranches2 => 'Гілки…';

  @override
  String get gitUiManageRemotes => 'Керування віддаленими репозиторіями…';

  @override
  String gitUiMergeIntoArg0(String arg0) {
    return 'Об\' єднати в $arg0...';
  }

  @override
  String get gitUiRebase2 => 'Перебазувати…';

  @override
  String get gitUiConflictsAndCurrentOperation =>
      'Конфлікти і поточна операція...';

  @override
  String get gitUiStashes2 => 'Відкладені зміни…';

  @override
  String get gitUiWorktrees => 'Робочі дерева…';

  @override
  String get gitUiSubmodules => 'Підмодулі…';

  @override
  String get gitUiReflogAndRecovery => 'Reflog і відновлення…';

  @override
  String get gitUiCloneRepository => 'Клонувати репозиторій…';

  @override
  String get gitUiRevokeRepositoryTrust => 'Відкликати довіру до репозиторію';

  @override
  String get gitUiWaitingForRepositoryStatus =>
      'Очікування на стан сховищаThe role of the transaction, in present tense';

  @override
  String get gitUiRepositoryStatusUnavailableRefresh =>
      'Стан сховища недоступний; оновлення';

  @override
  String get gitUiManageRemotes2 => 'Керування віддаленими репозиторіями';

  @override
  String gitUiMergeIntoArg02(String arg0) {
    return 'Об\' єднати в $arg0';
  }

  @override
  String get gitUiWorktrees2 => 'Робочі дерева';

  @override
  String get gitUiSubmodules2 => 'Підмодулі';

  @override
  String get gitUiReflogAndRecovery2 => 'Reflog і відновлення';

  @override
  String gitUiCloneRepositoryArg0(String arg0) {
    return 'Сховище клону · $arg0';
  }

  @override
  String get gitUiApply => 'Застосувати';

  @override
  String get gitUiResizeGitPanes => 'Змінити розмір панелей Git';

  @override
  String gitUiArg0Percent(String arg0) {
    return '$arg0 відсотків';
  }

  @override
  String gitUiExitStatusStatus(String status) {
    return 'Вийти: $status';
  }

  @override
  String get gitUiRepositoryChangedRefreshAndReviewBeforeTryingAgain =>
      'Сховище змінено. Оновити і переглянути, перш ніж знову спробувати.';

  @override
  String get gitUiAnotherOperationHoldsTheRepositoryOrIndexLockWaitThen =>
      'Інша операція тримає сховище або блокування індексу.';

  @override
  String get gitUiRepositoryTrustIsRequiredForThisOperation =>
      'Для виконання цієї дії потрібна довіра до сховища.';

  @override
  String get gitUiTheGitServiceDisconnectedReconnectAndReconcileTheRepository =>
      'Службу Git від\' єднано. Повторно з\' єднайте і узгодьте сховище.';

  @override
  String
  get gitUiTheInstalledGitExecutableCannotSupportThisOperationReviewIts =>
      'Встановлений виконуваний файл Git не може підтримувати цю дію. Перегляньте вимоги до його виконання, наведені нижче.';

  @override
  String get gitUiThisRepositoryIsReadOnlyForTheRequestedOperationReview =>
      'Це сховище призначено лише для читання. Рецензування і журнал залишаються доступними.';

  @override
  String
  get gitUiTheOperationNeedsReconciliationReviewTheResultingRepositoryOrRemote =>
      'Операції потребує узгодження. Перегляньте результат сховища або віддалений стан перед повторенням.';

  @override
  String get gitUiGitAuthenticationFailedReviewTheCredentialHelperOrUnlockThe =>
      'Спроба розпізнавання Git зазнала невдачі. Перегляньте помічника реєстрації або розблокуйте налаштоване сховище ключів.';

  @override
  String get gitUiSshHostVerificationFailedReviewTheHostIdentityThroughYour =>
      'Помилка перевірки вузла SSH. Перегляньте профіль вузла за допомогою налаштованих вами інструментів SSH.';

  @override
  String get gitUiCommitSigningFailedOrWasCancelledReviewTheSigningKey =>
      'Помилка підписування, або програму було скасовано. Перегляньте ключ підпису, агент і налаштовано інструмент для підписування.';

  @override
  String get gitUiSetARepositoryAuthorNameAndEmailThenReturnTo =>
      'Вкажіть ім\' я автора сховища і його адресу електронної пошти, а потім поверніть до створення створеного вами списку повідомлень.';

  @override
  String get gitUiGitRejectedTheReviewedUpdateRefreshAndReviewTheActual =>
      'Git відхилив рецензування оновлення. Перш ніж спробувати виконати спробу, оновлюйте і перегляньте місце призначення.';

  @override
  String get gitUiWorkingOrStagedChangesPreventThisOperationReviewCommitOr =>
      'Робочі або зміни, що стосуються сцени, перешкоджають цій операції. Рецензування, внесення або явно занотовування цих дій.';

  @override
  String get gitUiARequiredGitObjectIsUnavailableReviewShallowOrPartial =>
      'Потрібний об\' єкт Git недоступний. Перегляньте неглибокі або часткові межі і, за потреби, звантажте явно.';

  @override
  String gitUiGitOperationFailedArg0(String arg0) {
    return 'Спроба виконання дії Git зазнала невдачі: $arg0';
  }

  @override
  String get gitUiDiagnostics => 'Діагностика';

  @override
  String get gitUiAuthorizeGitInspection => 'Авторизувати перевірку Git...';

  @override
  String get gitUiCopyDiagnostics => 'Копіювання діагностичних препаратів';

  @override
  String get gitUiActions => 'Дії';

  @override
  String gitUiBranchAtArg0(String arg0) {
    return 'Гілка на $arg0';
  }

  @override
  String get gitUiCreatesALocalBranchWithoutCheckingItOut =>
      'Створює локальну гілку без перевірки.';

  @override
  String gitUiTagArg0(String arg0) {
    return 'Мітка $arg0';
  }

  @override
  String gitUiReadOnlySnapshotArg0(String arg0) {
    return 'Знімок вікна лише для читання / $arg0';
  }

  @override
  String get gitUiCherryPickCommits => 'Перенести коміти через cherry-pick';

  @override
  String get gitUiRevertCommits => 'Повернути внески';

  @override
  String get gitUiCompareToFullRevisionID =>
      'Порівняти з повним ідентифікатором модифікації';

  @override
  String gitUiTreeComparisonDirectionArg0TheRevisionEnteredHere(String arg0) {
    return 'Напрям порівняння дерева: $arg0 → Введена тут версія.';
  }

  @override
  String get gitUiEnterAFullValidObjectID =>
      'Введіть повний чинний ідентифікатор об\' єкта.';

  @override
  String gitUiArg0Arg1TreeComparison(String arg0, String arg1) {
    return '$arg0 → Порівняно з деревом $arg1 ·';
  }

  @override
  String gitUiResetArg0ToArg1(String arg0, String arg1) {
    return 'Відновити $arg0 до $arg1';
  }

  @override
  String
  get gitUiMovesHEADCurrentBranchReflogDoesNotRecoverArbitraryUntracked =>
      'Переміщує HEAD/поточну гілку. Reflog не відновлює довільний невідстежуваний або незбережений вміст.';

  @override
  String get gitUiMoveHEADKeepIndexAndWorkingFiles =>
      'Перемістити HEAD; зберегти індекс і робочі файли.';

  @override
  String get gitUiMoveHEADAndReplaceIndexKeepWorkingFiles =>
      'Перемістити HEAD і замінити індекс; зберегти робочі файли.';

  @override
  String
  get gitUiReplaceHEADIndexAndTrackedWorkingFilesMayOverwriteObstructing =>
      'Замінити HEAD, індекс і відстежувані робочі файли; не відстежувані файли, що заважають, можуть бути перезаписані.';

  @override
  String get gitUiReplaceHEADIndexAndEligibleFilesRefuseIfLocalChanges =>
      'Замінити HEAD, індекс і відповідні файли; відмовити, якщо локальні зміни буде втрачено.';

  @override
  String gitUiResetWithArg0(String arg0) {
    return 'Скинути за допомогою $arg0?';
  }

  @override
  String gitUiArg0Arg1ReviewTheSelectedModeSEffectsBeforeApplying(
    String arg0,
    String arg1,
  ) {
    return '$arg0 → $arg1 Review вибраний режим має певні функції перед застосуванням.';
  }

  @override
  String gitUiResetArg0(String arg0) {
    return 'Відновити $arg0';
  }

  @override
  String gitUiTargetArg0(String arg0) {
    return 'Ціль $arg0';
  }

  @override
  String get gitUiTagName => 'Назва тегу';

  @override
  String get gitUiAnnotatedTag => 'Анотований тег';

  @override
  String get gitUiCryptographicSigning => 'Криптографічний підпис';

  @override
  String get gitUiConfiguredPolicy => 'Налаштоване правило';

  @override
  String get gitUiSignThisTag => 'Підписати цю мітку';

  @override
  String get gitUiDoNotSign => 'Не підписувати';

  @override
  String get gitUiTagMessage => 'Повідомлення мітки';

  @override
  String get gitUiCreatesTheTagLocallyPublishSelectedTagsExplicitlyInPush =>
      'Створює локальну мітку. Оприлюднити вибрані мітки явно у перегляді Push.';

  @override
  String gitUiCompleteTreesArg0Arg1(String arg0, String arg1) {
    return 'Дерева повних: $arg0 → $arg1';
  }

  @override
  String get gitUiNextChangedFilePage => 'Наступна змінена сторінка';

  @override
  String get gitUiReadOnlyRepositorySnapshotOpeningAFileNeverChecksOut =>
      'Знімок сховища лише для читання. Відкриття файла ніколи не перевіряє цю модифікацію.';

  @override
  String get gitUiOpenReadOnlyVersion => 'Відкрити версію лише для читання';

  @override
  String get gitUiRestoreThisPathWaitingForRepositoryStatus =>
      'Відновити цей шлях... * Очікування стану сховища';

  @override
  String get gitUiRestoreThisPath => 'Відновити цей шлях...';

  @override
  String gitUiHistoryArg0(String arg0) {
    return 'Історія · $arg0';
  }

  @override
  String gitUiRestoreArg0(String arg0) {
    return 'Відновити $arg0?';
  }

  @override
  String gitUiReplaceThisWorkingPathWithRevisionArg0ExistingStagedContent(
    String arg0,
  ) {
    return 'Замінити цей робочий шлях на модифікацію $arg0. Існуючий графічний вміст зберігається.';
  }

  @override
  String get gitUiRestoreWorkingFile => 'Відновити робочий файл';

  @override
  String gitUiFileHistoryFollowsRenamesArg0(String arg0) {
    return 'Журнал файлів супроводжує перейменування · $arg0';
  }

  @override
  String get gitUiBlameCommittedContent => 'Авторство рядків · вміст коміту';

  @override
  String get gitUiBlame => 'Авторство рядків…';

  @override
  String gitUiArg0WorkingTree(String arg0) {
    return '$arg0 → Робоче дерево';
  }

  @override
  String get gitUiOpenReadOnlyHistoricalFile =>
      'Відкрити тільки історичний файл';

  @override
  String get gitUiCompareToCurrentFile => 'Порівняти з поточним файлом';

  @override
  String get gitUiCompareToParent => 'Порівняти з батьківським...';

  @override
  String gitUiCommittedArg0UnsavedEditorContentIsNotPartOfThese(String arg0) {
    return 'Внесений $arg0 · незбережений вміст редактора не є частиною цих анотацій';
  }

  @override
  String gitUiHistoryFromArg0(String arg0) {
    return 'Історія з ${arg0}Name';
  }

  @override
  String get gitUiBoundary => ' · границя';

  @override
  String gitUiArg0Arg1OriginalLineArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0  $arg1\nПочатковий рядок $arg2$arg3';
  }

  @override
  String get gitUiPreviousLines => 'Попередні рядки';

  @override
  String get gitUiNextLines => 'Наступні рядки';

  @override
  String gitUiExplicitApplicationOrderDestinationArg0(String arg0) {
    return 'Явний порядок програми · призначення $arg0';
  }

  @override
  String get gitUiAddFullCommitObjectID => 'Додати повний ІД об\' єкта';

  @override
  String get gitUiAddReviewedCommit => 'Додати повторний внесок...';

  @override
  String get gitUiMoveEarlier => 'Пересунути раніше';

  @override
  String get gitUiMoveLater => 'Пересунути пізніше';

  @override
  String get gitUiRemoveFromReviewedSequence =>
      'Вилучити з переглянутої послідовності';

  @override
  String get gitUiApplyChangesWithoutCreatingCommits =>
      'Застосувати зміни без створення внесків';

  @override
  String get gitUiUseThisExplicitMainlineParentForMergeCommits =>
      'Використовувати цей явний головний рядок для внесення в дію';

  @override
  String get gitUiEmptyOrAlreadyAppliedCommitsMayStopGitForAn =>
      'Порожні або вже застосовані внески можуть зупинити Git для явного пропускання або продовження рішення.';

  @override
  String get gitUiRevertInReviewedOrder => 'Повернути у порядку повторення';

  @override
  String get gitUiCherryPickInReviewedOrder =>
      'Вибір за Черево-браних під час перевірки порядку';

  @override
  String get gitUiReturnToFiles => 'Повернутися до файлів';

  @override
  String get gitUiGit => 'Git';

  @override
  String get gitUiCommit => 'Створити коміт';

  @override
  String get gitUiBackToCommit => 'Знову передавати';

  @override
  String get gitUiSelectAChangeToReview => 'Виберіть зміну для повторення';

  @override
  String get gitUiLoadingBranch => 'Завантаження гілки...';

  @override
  String get gitUiBranchUnavailable => 'Гілка недоступна';

  @override
  String get gitUiUnbornHEAD => 'HEAD без комітів';

  @override
  String gitUiDetachedHEADRevision(String revision) {
    return 'Від\'єднаний HEAD · $revision';
  }

  @override
  String get gitUiContinueAction => 'Продовжити';

  @override
  String get gitUiPick => 'Застосувати';

  @override
  String get gitUiReword => 'Змінити повідомлення';

  @override
  String get gitUiEdit => 'Редагувати';

  @override
  String get gitUiSquash => 'Об\'єднати';

  @override
  String get gitUiFixup => 'Об\'єднати без повідомлення';

  @override
  String get gitUiDrop => 'Вилучити';

  @override
  String get gitUiAbort => 'Перервати';

  @override
  String get gitUiSkip => 'Пропустити';

  @override
  String get gitUiQuit => 'Вийти';

  @override
  String get gitUiSoft => 'М\'який';

  @override
  String get gitUiMixed => 'Змішаний';

  @override
  String get gitUiHard => 'Жорсткий';

  @override
  String get gitUiKeep => 'Зберегти';

  @override
  String get gitUiCreate => 'Створити';

  @override
  String get gitUiApplyStash => 'Застосувати відкладене';

  @override
  String get gitUiPopStash => 'Застосувати й видалити в разі успіху';

  @override
  String get gitUiDropStashAction => 'Видалити відкладене';

  @override
  String get gitUiEditedResult => 'Виправлений результат';

  @override
  String get gitUiLeftContent => 'Вміст ліворуч';

  @override
  String get gitUiRightContent => 'Правий вміст';

  @override
  String get gitUiDeletePath => 'Вилучити шлях';

  @override
  String get gitUiSubmoduleCommit => 'Внесок підмодулю';

  @override
  String get gitUiPresentContent => 'Доступний вміст';

  @override
  String get gitUiAbsentContent => 'Зволікання';

  @override
  String get gitUiBinaryContent => 'Двійковий вміст';

  @override
  String get gitUiTooLargeContent => 'Вміст перевищує обмеження показу';

  @override
  String get gitUiUnavailableContent => 'Недоступний вміст';

  @override
  String get gitUiGitlinkContent => 'Підмодульна вказівник';

  @override
  String get gitUiSymlinkContent => 'Символічне посилання';

  @override
  String get gitUiNoOperation => 'Нічого не робити';

  @override
  String get gitUiCherryPickOperation => 'Перенести коміт';

  @override
  String get gitUiRevertOperation => 'Зворотний коміт';

  @override
  String get gitUiApplyMailboxOperation => 'Застосувати латки';

  @override
  String get gitUiSquashOperation => 'Об\' єднання Squash';

  @override
  String get gitUiUnmergedOperation => 'Необ\' єднаний індекс';

  @override
  String get gitUiWaitingForPromptPhase => 'Очікування на вашу відповідь';

  @override
  String get gitUiStoppedPhase => 'Зупинено для повторення';

  @override
  String get gitUiCompletedPhase => 'Завершено';

  @override
  String get gitUiFailedPhase => 'Помилка';

  @override
  String get gitUiCancelledPhase => 'Скасовано';

  @override
  String get gitUiUncertainPhase =>
      'Для отримання результату потрібне узгодження';

  @override
  String gitUiStageVersion(String stage) {
    return 'Ступінь конфлікту $stage';
  }

  @override
  String get gitUiGitMergePreview => 'Перегляд об\' єднання Git';

  @override
  String get gitUiNormalizedWorking =>
      'Деревина, що працює · Git нормалізовано';

  @override
  String gitUiPercentValue(String value) {
    return '$value відсотків';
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
  String get gitUiUtf8Bom => 'UTF- 8 з позначкою у порядку байтів (BOM)';

  @override
  String get gitUiUtf8NoBom => 'UTF- 8 без позначки у порядку байтів (BOM)';

  @override
  String get gitUiAddsBom =>
      'За допомогою цього пункту меню можна додати позначку у форматі UTF- 8 для байтів (BOM) на початку файла.';

  @override
  String get gitUiRemovesBom =>
      'За допомогою цього пункту меню можна вилучити позначку у форматі UTF- 8 байтів (BOM) з початку файла.';

  @override
  String get gitUiNoLineTerminators => 'Без строкацій рядка';

  @override
  String gitUiLineEndings(String format) {
    return 'Закінчення рядків $format';
  }

  @override
  String gitUiMixedLineEndings(String formats) {
    return 'Змішані кінці рядка ($formats)';
  }

  @override
  String gitUiNoFinalLf(String format) {
    return '$format · немає остаточної NOCT';
  }

  @override
  String gitUiLineEndingChange(String before, String after) {
    return 'Формат завершення рядка змінюється від $before на $after. Текст буфера може використовувати різні рядки з початкового файла.';
  }

  @override
  String get gitUiGitFailure =>
      'Спроба виконання операції Git зазнала невдачі. Проаналізуйте діагностику нижче.';

  @override
  String get gitUiAbortInline => 'Перервати';

  @override
  String get gitUiSkipInline => 'Пропустити';

  @override
  String get gitUiQuitInline => 'завершити';

  @override
  String get gitUiMergeInline => 'Злити';

  @override
  String get gitUiRebaseInline => 'Перебазувати';

  @override
  String get gitUiCherryPickInline => 'Перенести коміт';

  @override
  String get gitUiRevertInline => 'Зворотний коміт';

  @override
  String get gitUiApplyMailboxInline => 'applicationMailbox';

  @override
  String get gitUiSquashInline => 'Об\'єднати';

  @override
  String get gitUiUnmergedInline => 'необ\' єднаний';

  @override
  String get gitHostFetch => 'Отримати';

  @override
  String get gitHostRefreshGitStatus => 'Оновити стан Git';

  @override
  String get gitHostCommitStaged => 'Передача зі сцени';

  @override
  String get gitHostGitBranches => 'Гілки Git';

  @override
  String get gitHostReviewPush => 'Рецензування похибки';

  @override
  String get gitHostGit => 'Git';

  @override
  String get gitHostGitOperationsApplyToThisEntireRepositoryAndMay =>
      'Дії з Git застосовуються до всього цього сховища і можуть виконувати свої налаштовані гачки, фільтри, ідентифікатори і інструменти підписування.';

  @override
  String get gitHostContentUnavailable => 'Вміст недоступний';

  @override
  String get gitHostInitializeRepository => 'Ініціалізувати репозиторій';

  @override
  String get gitHostCloneRepository => 'Клонувати репозиторій';

  @override
  String get gitHostInitializeHere => 'Ініціалізувати тут...';

  @override
  String get gitHostCloneRepository2 => 'Клонувати репозиторій…';

  @override
  String get gitHostGitLog => 'Журнал Git';

  @override
  String get gitUiAbsentPlaceholder => '(послано)';

  @override
  String get gitUiUnborn => 'ненароджений';

  @override
  String gitUiRebasedHistoryRevision(String revision) {
    return 'Перебазована історія · $revision';
  }

  @override
  String gitUiCurrentHistoryRevision(String revision) {
    return 'Поточна історія · $revision';
  }

  @override
  String gitUiReplayedCommitRevision(String revision) {
    return 'Повторно застосовуваний коміт · $revision';
  }

  @override
  String gitUiIncomingContentRevision(String revision) {
    return 'Вхідний вміст · $revision';
  }

  @override
  String get gitUiContentConflict => 'Конфлікт вмісту';

  @override
  String get gitUiSubmoduleConflict => 'Конфлікт підмодулів';

  @override
  String get gitUiSymlinkConflict => 'Конфлікт з символічними посиланнями';

  @override
  String get gitUiAddAddConflict => 'Додано з обох сторін';

  @override
  String get gitUiModifyDeleteConflict =>
      'Змінено/ вилучено або перейменовано/ вилучено';

  @override
  String gitUiConflictIdentity(String path, String kind) {
    return '$path / $kind';
  }

  @override
  String get gitUiDiscardUnsavedIndexDraft =>
      'Відкинути незбережену чернетку індексу?';

  @override
  String get gitUiClosingTheIndexEditorDiscardsOnlyItsDraft =>
      'Закриття редактора індексу відкине лише чернетку. Індекс і робочий файл залишаться без змін.';

  @override
  String get gitUiDiscardIndexDraft => 'Відкинути чернетку індексу';

  @override
  String get gitUiDiscardUnsavedConflictDraft =>
      'Відкинути незбережений результат розв’язання конфлікту?';

  @override
  String get gitUiClosingTheConflictEditorDiscardsOnlyItsDraft =>
      'Закриття редактора конфліктів відкидає лише незбережену чернетку результату. Збережений робочий вміст та індекс залишаються без змін.';

  @override
  String get gitUiDiscardConflictDraft => 'Відкинути чернетку конфлікту';

  @override
  String get gitUiOpenCurrentFile => 'Відкрити поточний файл';

  @override
  String get gitUiPreviousSearchMatch => 'Попередній збіг';

  @override
  String get gitUiNextSearchMatch => 'Наступний збіг';

  @override
  String gitUiSearchMatchPosition(String current, String count) {
    return 'Збіг $current із $count';
  }

  @override
  String gitUiSearchResultsLimited(String count) {
    return 'Показано перші $count збігів. Уточніть пошук, щоб переглянути більше.';
  }

  @override
  String get gitUiRevealRevisionWithoutFilters =>
      'Показати ревізію без фільтрів';

  @override
  String get gitUiRestoreHistoryFilters => 'Відновити фільтри історії';

  @override
  String get gitUiShowAllAffectedFiles => 'Показати всі зачеплені файли';

  @override
  String get gitUiGraphLanes => 'Доріжки графа';

  @override
  String gitUiRebaseArg0OntoArg1(String arg0, String arg1) {
    return 'Перебазувати $arg0 на $arg1';
  }

  @override
  String get gitUiChangedLine => 'Змінений рядок';

  @override
  String get gitUiCopyHeadRegionIntoIndexDraft =>
      'Копіювати область HEAD до чернетки індексу';

  @override
  String get gitUiCopyWorkingRegionIntoIndexDraft =>
      'Копіювати робочу область до чернетки індексу';

  @override
  String get gitUiUpdatingConflictRegions => 'Оновлення областей конфлікту';

  @override
  String gitUiRemainingConflictMarkers(String count) {
    return 'Областей результату з маркерами конфлікту: $count';
  }

  @override
  String get gitUiIgnoreLeftRegion => 'Ігнорувати ліву пропозицію';

  @override
  String get gitUiIgnoreRightRegion => 'Ігнорувати праву пропозицію';

  @override
  String get gitUiIndexAppliedNewerDraftPreserved =>
      'Надіслану чернетку записано до індексу. Новіший текст залишається в цьому редакторі. Перш ніж застосувати його, перезавантажте й перевірте поточні версії.';

  @override
  String get gitUiNewerConflictDraftRetained =>
      'Надісланий результат збережено. Новішу чернетку результату ще не збережено.';

  @override
  String get gitUiNoFileHistoryForThisPathAndRevision =>
      'Історія файлу для цього шляху та ревізії недоступна.';

  @override
  String get gitUiReviewSavedIndexAndKeepDraft =>
      'Переглянути збережений індекс і зберегти чернетку';

  @override
  String get gitUiIndexSourcesChangedSinceApply =>
      'Збережений індекс або його джерела змінилися. Новішу чернетку збережено; перед її застосуванням перегляньте ці зміни окремо.';

  @override
  String get gitUiReviewSavedMessage => 'Переглянути збережене повідомлення';

  @override
  String get gitUiSavedMessage => 'Збережене повідомлення';

  @override
  String get gitUiKeepThisMessage => 'Залишити це повідомлення';

  @override
  String get gitUiUseSavedMessage => 'Використати збережене повідомлення';

  @override
  String get gitUiCommitDraftChangedInAnotherWindow =>
      'Це повідомлення змінено в іншому вікні. Перегляньте збережене повідомлення перед заміною.';

  @override
  String get gitUiDiscardUnsavedCommitMessages =>
      'Відкинути незбережені повідомлення комітів?';

  @override
  String get gitUiMessagesCouldNotBeSavedStayInThisWindow =>
      'Повідомлення, які не вдалося зберегти, залишилися в цьому вікні. Їх відкидання не змінить збережені версії.';

  @override
  String get gitUiDiscardCommitMessages => 'Відкинути повідомлення';

  @override
  String get gitUiRemoveFilter => 'Вилучити фільтр';

  @override
  String get gitUiNoCommitsYet => 'Комітів ще немає';

  @override
  String get gitUiNativeMenuUnavailable =>
      'Служба системних меню недоступна. Спробуйте ще раз.';

  @override
  String get gitWorkspaceRootRequired =>
      'Відкрийте корінь робочого дерева репозиторію, щоб використовувати Git у цьому робочому просторі.';

  @override
  String gitLocalTrackingDescription(
    String upstream,
    String ahead,
    String behind,
  ) {
    return '$upstream · попереду на $ahead, позаду на $behind. Локально відомі дані віддаленого відстеження; без перевірки сервера наживо.';
  }

  @override
  String get gitUiCommitter => 'Комітер';

  @override
  String get gitUiStageSelectedLines => 'Додати вибрані рядки до індексу';

  @override
  String get gitUiUnstageSelectedLines => 'Вилучити вибрані рядки з індексу';

  @override
  String get gitUiEditIndexInThreeWayView =>
      'Редагувати індекс у тристоронньому вигляді…';

  @override
  String get gitUiViewCommitDetails => 'Переглянути відомості про коміт…';

  @override
  String get gitUiCopyCommitHash => 'Копіювати хеш коміту';

  @override
  String get gitUiCommitHash => 'Хеш коміту';

  @override
  String get gitUiCommitReferences => 'Посилання';

  @override
  String get gitUiCopyCommitMessage => 'Копіювати повідомлення коміту';

  @override
  String get gitUiSelectAnotherCommit => 'Вибрати коміт';

  @override
  String get gitUiGitLog => 'Журнал Git';

  @override
  String get gitUiOperationsRequireTrust =>
      'Операції Git потребують довіри до робочої області.';

  @override
  String get gitUiTrustWorkspace => 'Довіряти робочій області';

  @override
  String get gitUiCloseOtherTabs => 'Закрити інші вкладки';

  @override
  String get gitUiCloseAllTabs => 'Закрити всі вкладки';

  @override
  String get gitUiFileUnchanged => 'Без змін';

  @override
  String get gitUiFileAdded => 'Додано';

  @override
  String get gitUiFileModified => 'Змінено';

  @override
  String get gitUiFileDeleted => 'Видалено';

  @override
  String get gitUiFileRenamed => 'Перейменовано';

  @override
  String get gitUiFileCopied => 'Скопійовано';

  @override
  String get gitUiFileConflicted => 'Конфлікт';

  @override
  String get gitUiFileIgnored => 'Ігнорується';

  @override
  String get gitUiFileTypeChanged => 'Тип змінено';

  @override
  String gitUiFileStatusStaged(String status) {
    return '$status, в індексі';
  }

  @override
  String gitUiFileStatusUnstaged(String status) {
    return '$status, поза індексом';
  }

  @override
  String gitUiFileStatusHistorical(String status) {
    return '$status у цьому коміті';
  }

  @override
  String get gitUiSelectAnotherBranch => 'Вибрати гілку';

  @override
  String get selectInstance => 'Вибрати екземпляр';

  @override
  String get referenceScope => 'Область';

  @override
  String get referenceNoActiveDocument => 'Немає активного документа';

  @override
  String get referenceNoResults => 'Посилань не знайдено';

  @override
  String gitUiDirectoryChanges(
    String immediate,
    String descendant,
    String deleted,
  ) {
    return 'Зміни Git: $immediate безпосередньо в цій теці, $descendant у вкладених теках; видалено: $deleted. Перегляньте шляхи в розділі змін Git.';
  }

  @override
  String get gitUiHideSidebarPanel => 'Приховати бічну панель';

  @override
  String get gitUiShowSidebarPanel => 'Показати бічну панель';

  @override
  String get audio => 'Аудіозапис';

  @override
  String get audioRemotePermission => 'Дозволити зовнішнє аудіо?';

  @override
  String get audioAllowForDocument => 'Дозволити в цьому документі';

  @override
  String get audioRetry => 'Повторити відтворення';

  @override
  String get audioPause => 'Пауза';

  @override
  String get audioPlay => 'Відтворити';

  @override
  String get audioPlaybackFailure =>
      'Не вдалося відтворити аудіо. Перевірте файл, з’єднання або кодек і повторіть спробу.';

  @override
  String get audioPosition => 'Позиція відтворення';

  @override
  String get audioUnmute => 'Увімкнути звук';

  @override
  String get audioMute => 'Вимкнути звук';

  @override
  String get audioVolume => 'Гучність';

  @override
  String get audioPlaybackRate => 'Швидкість відтворення';

  @override
  String get audioLoop => 'Повторювати';

  @override
  String get insertAudio => 'Вставити аудіо';

  @override
  String get audioFile => 'Вибрати аудіофайл';

  @override
  String get audioUrl => 'HTTPS-адреса аудіо';

  @override
  String get audioStaleTarget =>
      'Початковий документ змінився. Аудіо не вставлено.';

  @override
  String get audioMarkup => 'Розмітка аудіо HTML';

  @override
  String get speech => 'Мовлення';

  @override
  String get readAloud => 'Читати вголос';

  @override
  String get speechProvider => 'Постачальник синтезу мовлення';

  @override
  String get speechSystem => 'Системний синтез мовлення';

  @override
  String get speechModel => 'Модель синтезу мовлення';

  @override
  String get speechVoice => 'Голос';

  @override
  String get speechLanguage => 'Мова мовлення';

  @override
  String get speechSpeed => 'Швидкість синтезу';

  @override
  String get speechPitch => 'Висота голосу';

  @override
  String get speechRefresh => 'Знайти рушії та голоси';

  @override
  String get speechCredentialStoreUnavailable =>
      'BusyMark не вдалося отримати доступ до служби захищеного зберігання облікових даних.';

  @override
  String get speechCredentialKeyInvalid =>
      'Введіть дійсний ключ API для синтезу мовлення.';

  @override
  String get speechCredentialKeyRequired =>
      'Перш ніж запитувати синтез мовлення, збережіть дійсний ключ API постачальника в налаштуваннях мовлення.';

  @override
  String get speechScope => 'Обсяг озвучення';

  @override
  String get speechSelection => 'Виділення';

  @override
  String get speechBlock => 'Поточний блок';

  @override
  String get speechSection => 'Поточний розділ';

  @override
  String get speechDocument => 'Увесь документ';

  @override
  String get speechOmissions => 'Пропущений вміст';

  @override
  String get speechNoText => 'У цій області немає тексту для озвучення.';

  @override
  String get speechCloudConsent =>
      'Показаний текст буде надіслано вибраному хмарному постачальнику. Запит може бути платним, навіть якщо його скасувати.';

  @override
  String get speechSample => 'Створити зразок голосу';

  @override
  String get speechSampleText =>
      'Це короткий зразок голосу BusyMark. Швидкість читання та голос визначаються налаштуваннями мовлення.';

  @override
  String get speechUnavailable =>
      'Вибраний рушій синтезу мовлення недоступний.';

  @override
  String get speechSynthesizing => 'Синтез аудіо';

  @override
  String get speechSaveAudio => 'Зберегти аудіо';

  @override
  String get speechGenerated => 'Синтезоване мовлення';

  @override
  String get speechHeadings => 'Читати заголовки';

  @override
  String get speechCodeBlocks => 'Читати блоки коду';

  @override
  String get speechInlineCode => 'Читати вбудований код';

  @override
  String get speechTables => 'Читати таблиці';

  @override
  String get speechQuotes => 'Читати цитати';

  @override
  String get speechImages => 'Читати описи зображень';

  @override
  String get speechFootnotes => 'Читати виноски';

  @override
  String get speechLinks => 'Посилання';

  @override
  String get speechLinksLabel => 'Читати підписи посилань';

  @override
  String get speechLinksUrl => 'Читати підписи й адреси URL';

  @override
  String get speechLinksSkip => 'Пропускати посилання';

  @override
  String get speechBlockPause => 'Пауза після абзацу в мілісекундах';

  @override
  String get speechSectionPause => 'Пауза після заголовка в мілісекундах';

  @override
  String get speechFilename => 'Назва файлу створеного аудіо';

  @override
  String get speechWav => 'Аудіо WAV';

  @override
  String get speechCancelJob => 'Скасувати синтез';

  @override
  String get speechStop => 'Зупинити озвучення';

  @override
  String get speechUnknownLocality =>
      'Вибраний системний голос може використовувати мережеву службу. Дозволити читання показаного тексту?';

  @override
  String get speechLocalOnly => 'Локальний синтез мовлення';

  @override
  String get speechCloud => 'Хмарний синтез мовлення';

  @override
  String get speechStyle => 'Стиль голосу';

  @override
  String get speechPiperModel => 'Модель голосу Piper (.onnx)';

  @override
  String get speechPiperImport => 'Вибрати модель Piper';

  @override
  String get speechAudioReady => 'Аудіо готове до відтворення або збереження.';

  @override
  String get speechReadComplete => 'Озвучення завершено.';

  @override
  String get speechProgress => 'Перебіг синтезу';

  @override
  String get speechTaskDone => 'Завдання виконано.';

  @override
  String get speechTaskOpen => 'Завдання не виконано.';

  @override
  String get speechMathOmitted => 'Математичні вирази';

  @override
  String get speechMediaOmitted => 'Наявні медіадані';

  @override
  String get speechHiddenOmitted => 'Прихований або непідтримуваний вміст';

  @override
  String get speechSelectionUnmapped =>
      'Частину виділеного тексту не вдалося надійно зіставити з джерелом.';

  @override
  String resourceInstalledSize(String size) {
    return 'Установлено · $size';
  }

  @override
  String get resourceUpdate => 'Оновити';

  @override
  String get resourceRepair => 'Перевстановити';

  @override
  String get resourceIncompatible => 'Недійсне або несумісне встановлення';

  @override
  String get resourceLicenseAndSource => 'Ліцензія та джерело';

  @override
  String get speechPiperInstall => 'Установити голос Piper';

  @override
  String get speechPreviousSegment => 'Попередній фрагмент';

  @override
  String get speechNextSegment => 'Наступний фрагмент';

  @override
  String get diagnosticMarkdownAudioInvalidStructure =>
      'Перевірте, що елемент audio має кінцевий тег і що кожен source вкладено безпосередньо в audio.';

  @override
  String get diagnosticMarkdownAudioInvalidAttribute =>
      'Перевірте значення атрибута audio. Для preload дозволено none, metadata та auto. Для crossorigin дозволено anonymous і use-credentials.';

  @override
  String get diagnosticWritersideAudioUnsupported =>
      'Writerside не підтримує інтерактивну розмітку аудіо. Помістіть запис до папки ресурсів і додайте посилання на ресурс.';

  @override
  String get audioChooseFile => 'Вибрати аудіофайл';

  @override
  String get audioNoteAttachment =>
      'Аудіофайл буде додано до нотатки як вкладення.';

  @override
  String get audioFilePermission => 'Дозволити доступ до цього аудіофайлу';

  @override
  String get audioInvalidUrl =>
      'Введіть дійсну HTTPS-адресу без облікових даних.';

  @override
  String get audioInvalidMarkup => 'Введіть один повний елемент audio HTML.';

  @override
  String get audioCannotResolve =>
      'Цей аудіофайл розташований поза дозволеною папкою документа або недоступний.';

  @override
  String get audioExternalOpen => 'Відкрити аудіо в зовнішній програмі';

  @override
  String get audioShowFolder => 'Показати в папці';

  @override
  String get audioRemove => 'Вилучити аудіо';

  @override
  String get speechProviderPricing => 'Тарифи постачальника';

  @override
  String get speechBillingUncertain =>
      'Попередній запит міг бути платним. Перш ніж повторити спробу, перевірте використання в постачальника.';

  @override
  String get speechNoUsage =>
      'Постачальник не надав повних даних про використання.';

  @override
  String get speechReportedUsage => 'Використання за даними постачальника';

  @override
  String speechInputCharacters(int count) {
    return 'Вхідні символи: $count';
  }

  @override
  String speechInputTokens(int count) {
    return 'Вхідні токени: $count';
  }

  @override
  String speechOutputTokens(int count) {
    return 'Вихідні токени: $count';
  }

  @override
  String get audioOptions => 'Параметри';

  @override
  String get apiKeyChecking => 'Перевірка ключа API…';

  @override
  String get apiKeyNotConfigured => 'Ключ API не налаштовано';

  @override
  String get apiKeyConfigured => 'Ключ API налаштовано';

  @override
  String get apiKeyUnavailable =>
      'Не вдалося отримати доступ до збереженого ключа API';

  @override
  String get apiKeyShared => 'ШІ й озвучення використовують один ключ API.';

  @override
  String get apiKeySaveFailed =>
      'BusyMark не вдалося безпечно зберегти ключ API.';

  @override
  String get apiKeyRemoveFailed =>
      'BusyMark не вдалося видалити збережений ключ API.';

  @override
  String get aiOpenSettings => 'Відкрити налаштування ШІ';

  @override
  String get aiSharedContentPreview => 'Вміст для змінення й передавання ШІ';

  @override
  String aiInstructionTooLong(int max) {
    return 'Використовуйте не більше ніж $max символів у настанові.';
  }

  @override
  String get speechNarrationPreview =>
      'Попередній перегляд тексту для озвучення';

  @override
  String get speechProviderNotConfigured =>
      'Цього постачальника озвучення не налаштовано.';

  @override
  String get openSpeechSettings => 'Відкрити налаштування озвучення';

  @override
  String speechModelDiscoveryIssue(String reason) {
    return 'Не вдалося знайти моделі: $reason';
  }

  @override
  String speechVoiceDiscoveryIssue(String reason) {
    return 'Не вдалося знайти голоси: $reason';
  }

  @override
  String get speechDiscoveryNoModels =>
      'Сумісних моделей озвучення не знайдено.';

  @override
  String get speechDiscoveryNoVoices => 'Немає доступних голосів.';

  @override
  String get speechDiscoveryInvalidResponse =>
      'Постачальник повернув неприпустиму відповідь на запит про доступні можливості.';

  @override
  String get speechDiscoveryPagination =>
      'Постачальник повернув неприпустимі дані про сторінки результатів.';

  @override
  String get speechDiscoveryTimeout => 'Час очікування відповіді минув.';

  @override
  String get speechDiscoveryCredentialRejected =>
      'Постачальник відхилив ключ API.';

  @override
  String get speechDiscoveryRateLimit =>
      'Досягнуто обмеження запитів або вичерпано квоту постачальника.';

  @override
  String get speechDiscoveryUnavailable => 'Постачальник зараз недоступний.';

  @override
  String get speechDiscoveryResponseTooLarge =>
      'Відповідь перевищила допустимий розмір.';

  @override
  String get speechProviderChecking => 'Перевірка постачальника озвучення…';

  @override
  String get speechProviderUnverified => 'Постачальника ще не перевірено.';

  @override
  String get speechDiscoveryComplete => 'Можливості озвучення визначено.';
}
