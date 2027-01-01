// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment, deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get bookmarks => 'نشانک‌ها';

  @override
  String get addBookmark => 'افزودن نشانک';

  @override
  String get bookmarkListNew => 'فهرست نشانک جدید';

  @override
  String get bookmarkEdit => 'ویرایش نشانک';

  @override
  String get bookmarkList => 'فهرست نشانک‌ها';

  @override
  String get bookmarkDefault => 'فهرست پیش‌فرض نشانک‌ها';

  @override
  String get bookmarkGeneral => 'عمومی';

  @override
  String get bookmarkDescription => 'توضیح (اختیاری)';

  @override
  String get addAction => 'افزودن';

  @override
  String get bookmarkNameConflict => 'فهرستی با این نام از قبل وجود دارد.';

  @override
  String bookmarkLine(int line) {
    return 'خط $line';
  }

  @override
  String get resourceName => 'نام';

  @override
  String get refreshAction => 'تازه‌سازی';

  @override
  String get moveUp => 'انتقال به بالا';

  @override
  String get moveDown => 'انتقال به پایین';

  @override
  String get unresolved => 'حل‌نشده';

  @override
  String get bookmarkPosition => 'نشانه‌گذاری موقعیت';

  @override
  String get bookmarkSetDefault => 'تنظیم به عنوان پیش‌فرض';

  @override
  String get bookmarkGoTo => 'رفتن به نشانک';

  @override
  String get bookmarkDetails => 'جزئیات نشانک';

  @override
  String get bookmarkCreated => 'ایجاد شده';

  @override
  String get bookmarkUpdated => 'به‌روزرسانی شده';

  @override
  String get bookmarkDateUnknown => 'ثبت نشده';

  @override
  String get bookmarkTarget => 'مقصد';

  @override
  String get editAction => 'ویرایش';

  @override
  String get bookmarkChange => 'تغییر مقصد';

  @override
  String get bookmarkRemove => 'حذف نشانک';

  @override
  String get bookmarkRemoveMissing => 'حذف نشانک‌های گمشده';

  @override
  String get bookmarkUnavailable => 'در دسترس نیست';

  @override
  String get bookmarkCopy => 'کپی به فهرست';

  @override
  String get bookmarkFailure => 'به‌روزرسانی نشانک‌ها ممکن نشد.';

  @override
  String get bookmarkAdded => 'نشانک افزوده شد';

  @override
  String get bookmarkSearch => 'جستجوی نشانک‌ها';

  @override
  String get clipboardView => 'مشاهده';

  @override
  String get clipboardAddExisting => 'افزودن به مورد موجود';

  @override
  String get clipboardMarkdownFile => 'پروندهٔ Markdown';

  @override
  String get clipboardNote => 'یادداشت Nextcloud';

  @override
  String get clipboardTopic => 'موضوع Writerside';

  @override
  String get clipboardProject => 'پروژهٔ Writerside';

  @override
  String get clipboardCopy => 'کپی در کلیپ‌بورد';

  @override
  String get clipboardRemove => 'حذف از تاریخچه';

  @override
  String get clipboardPosition => 'محل درج';

  @override
  String get clipboardBeginning => 'ابتدا';

  @override
  String get clipboardEnd => 'انتها';

  @override
  String get clipboardBrowse => 'مرور…';

  @override
  String get searchClipboard => 'جستجو در تاریخچهٔ کلیپ‌بورد';

  @override
  String get saveAsEllipsis => 'ذخیره با نام…';

  @override
  String get shortcutSaveAsDescription =>
      'ذخیرهٔ سند مارک‌داون کنونی در مکانی جدید';

  @override
  String get documentSaved => 'ذخیره شد';

  @override
  String get documentModified => 'تغییریافته';

  @override
  String get documentSaving => 'در حال ذخیره…';

  @override
  String get documentNotSaved => 'ذخیره نشده';

  @override
  String get documentSaveFailed => 'ذخیره ناموفق بود';

  @override
  String get documentSaveConflict => 'تداخل';

  @override
  String get documentFileMissing => 'پرونده یافت نشد';

  @override
  String get documentSaveUnverified => 'وضعیت پرونده نامشخص است';

  @override
  String get documentSavedLocally => 'ذخیره‌شده در دستگاه';

  @override
  String get documentSyncPending => 'در انتظار همگام‌سازی';

  @override
  String get documentSyncFailed => 'همگام‌سازی ناموفق بود';

  @override
  String get saveAsSeparateMarkdown =>
      'پروندهٔ مارک‌داون دیگری را انتخاب کنید که باز نباشد.';

  @override
  String get notesNewFromRetainedText => 'یادداشت جدید از متن نگه‌داری‌شده';

  @override
  String get notesAccountThrottled =>
      'Nextcloud درخواست مکث کرد. پیش از آغاز دوبارهٔ ورود منتظر بمانید.';

  @override
  String get notesSettingsRefreshing =>
      'در حال تازه‌سازی Notes پس از تأیید تنظیمات';

  @override
  String get notesExportOperationFailed =>
      'برون‌بری پیش از انتشار شکست خورد. مبدأ و مقصد را بررسی و دوباره برون‌بری کنید.';

  @override
  String get notesRecoveryCreatedNotOpened =>
      'یادداشت بازیابی‌شده ذخیره شد اما باز نشد. تغییرات معلق ویرایشگر یا ویژگی‌ها را رفع و همین یادداشت را باز کنید.';

  @override
  String get notesSettingsPendingNotes =>
      'یادداشت‌های معلق، تعارض‌ها یا ایجادهای نامطمئن مانع این تغییرند. در Notes همگام‌سازی یا بازبینی کنید، سپس ذخیرهٔ پیش‌نویس حفظ‌شده را تکرار کنید.';

  @override
  String get notesSettingsPendingAttachments =>
      'عملیات معلق پیوست‌ها مانع این تغییرند. پیوست‌ها را در Notes بازبینی و ذخیرهٔ پیش‌نویس حفظ‌شده را تکرار کنید.';

  @override
  String get notesAccountServerAddress =>
      'از نشانی HTTPS اصلی Nextcloud استفاده و ورود را دوباره آغاز کنید. نشانی یا تغییرمسیر تأیید نشد.';

  @override
  String get notesAccountUnsupported =>
      'Notes در دسترس نیست یا API پشتیبانی نمی‌شود. Nextcloud Notes را با نسخهٔ اصلی API برابر 1 و فرعی 4 یا بالاتر فعال کنید.';

  @override
  String get notesAccountAuthorizeAgain =>
      'Nextcloud اطلاعات ورود را رد کرد. حساب را دوباره مجاز یا متصل کنید.';

  @override
  String get notesAccountCheckForbidden =>
      'Nextcloud بررسی قابلیت‌های Notes را نپذیرفت. از مدیر سرور مجوز بخواهید و دوباره تلاش کنید.';

  @override
  String get notesAccountMalformed =>
      'پاسخ Nextcloud تأیید نشد. نصب سرور را بررسی و ورود را دوباره آغاز کنید.';

  @override
  String get notesAccountTimedOut =>
      'مهلت ورود تمام شد. دوباره آغاز و مجوز را در مرورگر تکمیل کنید.';

  @override
  String get notesAccountBrowserUnavailable =>
      'مرورگر سیستم باز نشد. مرورگر پیش‌فرض را بررسی و ورود را دوباره آغاز کنید.';

  @override
  String get notesAccountNetwork =>
      'دسترسی به Nextcloud ممکن نشد. اتصال و سرور را بررسی و دوباره وارد شوید.';

  @override
  String get notesAccountRejected =>
      'Nextcloud درخواست قابلیت‌ها را رد کرد. دسترسی را با مدیر بررسی و دوباره تلاش کنید.';

  @override
  String get notesAccountFailed =>
      'راه‌اندازی حساب کامل نشد. دوباره وارد شوید.';

  @override
  String get notesTransferSourceChanged =>
      'مبدأ پس از بازبینی تغییر کرده است. فایل فعلی را دوباره بازبینی یا تصویر تازه‌ای تهیه کنید.';

  @override
  String get notesTransferUnreadable =>
      'مبدأ خوانده نشد. دسترسی فایل یا پوشه را بررسی و دوباره بازبینی کنید.';

  @override
  String get notesTransferInvalidSnapshot =>
      'تصویر نامعتبر یا پشتیبانی‌نشده است. یک تصویر معتبر BusyMark Notes یا مبدأ Markdown انتخاب کنید.';

  @override
  String get notesTransferMediaLimit =>
      'رسانه از محدودیت اندازهٔ درون‌بری بیشتر است. رسانهٔ مورد مربوط را کوچک‌تر و دوباره بازبینی کنید.';

  @override
  String get notesTransferUnsafeSource =>
      'مبدأ مسیر ناامن دارد. فایل‌هایی از داخل پوشهٔ مبدأ انتخاب و دوباره بازبینی کنید.';

  @override
  String get notesTransferDestination =>
      'برون‌بری نوشته نشد. دسترسی و فضای آزاد مقصد را بررسی و دوباره برون‌بری کنید.';

  @override
  String get notesTransferOperationFailed =>
      'انتقال کامل نشد. موارد مربوط را بازبینی و دوباره تلاش کنید. موارد درون‌برده‌شدهٔ قبلی ذخیره می‌مانند.';

  @override
  String get notesExportPublishedWithOmissions =>
      'برون‌بری با موارد حذف‌شده در دسترس است';

  @override
  String get notesBatchUnchanged => 'مقادیر خواسته‌شده از قبل تنظیم بودند.';

  @override
  String get notesBatchReadOnly =>
      'این یادداشت فقط‌خواندنی است. ویژگی‌های محافظت‌شده تغییر نمی‌کنند؛ تغییر علاقه‌مندی همچنان مجاز است.';

  @override
  String get notesBatchReviewChanged =>
      'یادداشت پس از بازبینی تغییر کرده است. پیش از اجرای دوبارهٔ عمل، وضعیت فعلی را بازبینی کنید.';

  @override
  String get notesBatchMissing =>
      'این یادداشت دیگر در دسترس نیست. فهرست و اهداف را دوباره بررسی کنید.';

  @override
  String get notesBatchStorage =>
      'ذخیرهٔ محلی شکست خورد. فضای ذخیره‌سازی را بررسی و این مورد را تکرار کنید؛ موارد موفق ذخیره می‌مانند.';

  @override
  String get notesBatchDeleteHelp =>
      'BusyMark هر یادداشت را جداگانه بررسی و حذف می‌کند. یادداشت‌های موجود روی سرور به اتصال نیاز دارند.';

  @override
  String get notesBatchDeleteHistoryFailed =>
      'BusyMark نتوانست یادداشت را در تاریخچهٔ محلی ثبت کند. یادداشت حفظ شد.';

  @override
  String get notesBatchDeleteUncertain =>
      'Nextcloud حذف را تأیید نکرد. پیش از تلاش دوباره، یادداشت را تازه‌سازی و بررسی کنید.';

  @override
  String get notesRemoteReviewChanged =>
      'یادداشت سرور تغییر کرد. پیش‌نویس ادغام حفظ شده است. مقایسهٔ به‌روز را بازبینی و راه‌حل را دوباره انتخاب کنید.';

  @override
  String get notesReviewRemote => 'نسخهٔ فعلی سرور را بازبینی کردم';

  @override
  String get wsModuleCapsNotPublished => 'سبک حروف ماژول منتشر نمی‌شود.';

  @override
  String get wsTitleOverridesAction => 'عنوان‌های نمونه و فهرست…';

  @override
  String get wsHeadingNotPublished => 'این سازنده آن را منتشر نمی‌کند.';

  @override
  String get wsMarkdownInstanceTitleLimitation =>
      'سازنده تثبیت‌شده عنوان نمونه را در موضوع‌های Markdown منتشر نمی‌کند. نشانه‌گذاری موجود حفظ می‌شود؛ منبع را بررسی کنید.';

  @override
  String get wsTopicIdentity => 'شناسه موضوع';

  @override
  String get wsElementAnchor => 'لنگر عنصر';

  @override
  String get wsHeadingText => 'متن عنوان';

  @override
  String get wsDefaultTitle => 'عنوان پیش‌فرض';

  @override
  String get wsTopicNavigation => 'پیمایش موضوع';

  @override
  String get wsHeadingOptions => 'ویژگی‌های عنوان';

  @override
  String get wsDocumentOptions => 'تنظیمات سند';

  @override
  String get wsSettingsPresent => 'تنظیمات صریح موجود است';

  @override
  String get wsTitleOverrideExplanation =>
      'عنوان منتشرشده را بازنویسی می‌کند؛ متن عنوان تغییر نمی‌کند.';

  @override
  String get wsIgnoreVariables => 'متغیرها را متن لفظی در نظر بگیر';

  @override
  String get wsIgnoreVariablesExplanation =>
      'وقتی فعال باشد، متن شبیه متغیر جایگزین نمی‌شود.';

  @override
  String get wsInstanceSelection => 'نمونه‌های راهنما';

  @override
  String get wsInstanceExplanation =>
      'خروجی را با نام، گروه، فهرست، استثنا یا عبارت انتخاب کنید.';

  @override
  String get wsFilterExplanation =>
      'محتوای قابل استفاده مجدد را با معیارها فیلتر می‌کند؛ نمونه راهنما را انتخاب نمی‌کند.';

  @override
  String get wsContextHelp => 'شناسه راهنمای زمینه‌ای';

  @override
  String get wsCapitalization => 'بزرگی حروف';

  @override
  String get wsLibraryTopic => 'موضوع کتابخانه';

  @override
  String get wsLastModified => 'آخرین تغییر';

  @override
  String get wsMissingTopicHeading =>
      'H1 موضوع وجود ندارد. آن را در منبع اضافه کنید.';

  @override
  String get wsMultipleTopicHeadings =>
      'اولین H1 عنوان موضوع را تعیین می‌کند. H1های بعدی مستقل‌اند.';

  @override
  String get wsTopicIdentityMismatch =>
      'id ریشه با شناسه مشتق از نام فایل متفاوت است. فایل موضوع را تغییر نام دهید یا منبع را بررسی کنید.';

  @override
  String get wsUnsupportedProperties =>
      'ویژگی‌های پشتیبانی‌نشده حفظ می‌شوند. در منبع بررسی کنید.';

  @override
  String get wsGeneratedAnchor =>
      'لنگر تولیدشده؛ وارد کردن مقدار آن را بازنویسی می‌کند.';

  @override
  String get wsHeadingBuilderLimitation =>
      'سازنده تثبیت‌شده ویژگی‌های H1 را منتشر نمی‌کند. متعلق به عنوان هستند، نه ریشه XML.';

  @override
  String get closeOtherTabs => 'بستن زبانه‌های دیگر';

  @override
  String get tocTopicFromTemplate => 'موضوع از الگو...';

  @override
  String get tocSaveAsTemplate => 'ذخیره به‌عنوان الگو';

  @override
  String get tocTemplateDialog => 'ایجاد موضوع از الگو';

  @override
  String get tocTemplatesEditor => 'الگوهای فایل و کد';

  @override
  String get tocEditTemplates => 'ویرایش الگوها...';

  @override
  String get tocCreateCustomTemplate => 'ایجاد الگوی سفارشی...';

  @override
  String get tocTemplateCreated => 'الگو ایجاد شد';

  @override
  String get tocTemplateDefault => 'پیش‌فرض';

  @override
  String get tocTemplateCustom => 'سفارشی';

  @override
  String get tocTemplateFilename => 'نام فایل:';

  @override
  String get tocTemplateMarkdown => 'Markdown (.md)';

  @override
  String get tocTemplateXml => 'XML (.topic)';

  @override
  String get tocTemplatesInternal => 'داخلی';

  @override
  String get tocTemplateUnnamed => 'بی‌نام';

  @override
  String get tocTemplateNew => 'الگوی جدید...';

  @override
  String get tocTemplateName => 'نام:';

  @override
  String get tocTemplateExtension => 'پسوند:';

  @override
  String get tocTemplateLoadError =>
      'بارگیری الگوها ممکن نشد. الگوهای موجود تغییر نکرده‌اند.';

  @override
  String get tocTemplateSaveError =>
      'ذخیره الگوها ممکن نشد. ویرایش‌های شما همچنان اینجا هستند.';

  @override
  String get tocTemplateConflict =>
      'الگوها در پنجره دیگری تغییر کرده‌اند. لغو کنید و ویرایشگر را دوباره باز کنید.';

  @override
  String get tocTemplateDuplicateName =>
      'الگویی با این نام و پسوند از قبل وجود دارد.';

  @override
  String get tocTemplateFormat => 'قالب:';

  @override
  String get tocTemplateReset => 'بازنشانی';

  @override
  String get tocTemplateRetry => 'تلاش مجدد';

  @override
  String tocRemoveElementsDialog(int count) {
    return 'حذف $count عنصر فهرست مطالب';
  }

  @override
  String get tocRemoveElementsRetainFiles =>
      'فایل‌های منبع مرتبط با این عناصر فهرست مطالب حذف نخواهند شد.';

  @override
  String get tocOk => 'تأیید';

  @override
  String get tocSelectExistingTopic =>
      'موضوعی برای افزودن به نمونهٔ کنونی انتخاب کنید';

  @override
  String get tocGroupName => 'نام گروه';

  @override
  String get tocMoveLineUp => 'انتقال سطر به بالا';

  @override
  String get tocMoveLineDown => 'انتقال سطر به پایین';

  @override
  String get tocEmptyMdTopic => 'موضوع MD خالی';

  @override
  String get tocEmptyXmlTopic => 'موضوع XML خالی';

  @override
  String get tocCopySpecial => 'کپی ویژه';

  @override
  String tocCopyFileName(String name) {
    return 'نام پروندهٔ موضوع \'$name\'';
  }

  @override
  String get tocCopyFilePath => 'مسیر پروندهٔ موضوع';

  @override
  String tocCopyTopicTitle(String title) {
    return 'عنوان موضوع \'$title\'';
  }

  @override
  String tocCopyElementId(String id) {
    return 'شناسهٔ عنصر فهرست مطالب \'$id\'';
  }

  @override
  String get tocCopyFileNameUnavailable => 'نام پروندهٔ موضوع';

  @override
  String get tocCopyTopicTitleUnavailable => 'عنوان موضوع';

  @override
  String get tocCopyElementIdUnavailable => 'شناسهٔ عنصر فهرست مطالب';

  @override
  String get tocEditTitleAction => 'ویرایش عنوان...';

  @override
  String get tocEditTitleDialog => 'ویرایش عنوان';

  @override
  String get tocRemoveElementAction => 'حذف عنصر فهرست مطالب...';

  @override
  String get tocSetHomePage => 'تنظیم به‌عنوان صفحهٔ اصلی';

  @override
  String tocGoToElement(String fileName) {
    return 'رفتن به عنصر فهرست مطالب در «$fileName»';
  }

  @override
  String get tocSynchronize => 'همگام‌سازی فهرست مطالب و ویرایشگر';

  @override
  String get tocEmptyGroupAction => 'گروه خالی';

  @override
  String get tocNewEmptyGroup => 'گروه خالی جدید';

  @override
  String get tocGroupAction => 'گروه‌بندی';

  @override
  String get tocNewGroup => 'گروه جدید';

  @override
  String get tocSortChildren => 'مرتب‌سازی الفبایی زیرموضوع‌ها';

  @override
  String get tocLinkTopicFiles => 'پیوند پرونده‌های موضوع به فهرست مطالب...';

  @override
  String get addLocalMarkdownFiles => 'افزودن فایل‌های Markdown محلی';

  @override
  String get tocTitleField => 'عنوان فهرست مطالب:';

  @override
  String get tocTopicTitleField => 'عنوان موضوع:';

  @override
  String get tocAdvancedSettings => 'تنظیمات پیشرفته';

  @override
  String tocInstanceTitleField(String instanceId) {
    return 'عنوان برای «$instanceId»:';
  }

  @override
  String get tocOnlyTitleField => 'عنوان مختص فهرست مطالب:';

  @override
  String get tocInstanceTitleExplanation =>
      'فقط برای نمونهٔ فعلی استفاده می‌شود. به‌طور پیش‌فرض از عنوان موضوع به ارث می‌رسد.';

  @override
  String get tocOnlyTitleExplanation =>
      'فقط در فهرست مطالب استفاده می‌شود. به‌طور پیش‌فرض از عنوان موضوع یا، در صورت تنظیم، عنوان مختص نمونه به ارث می‌رسد. توضیح عنوان‌ها را ببینید:';

  @override
  String get tocTitleDocumentationLink => 'اینجا';

  @override
  String get tocFindUsages => 'یافتن';

  @override
  String get tocRefactorMenu => 'بازآرایی';

  @override
  String get tocSafeDelete => 'حذف ایمن';

  @override
  String get tocDuplicate => 'تکثیر';

  @override
  String get tocDuplicateFilename => 'نام پروندهٔ موضوع:';

  @override
  String get tocDuplicateDialog => 'تکثیر موضوع';

  @override
  String get pdfTitlePage => 'صفحهٔ عنوان';

  @override
  String get pdfIncludeTitlePage => 'افزودن صفحهٔ عنوان';

  @override
  String get pdfTitlePageNote =>
      'این صفحه سربرگ، پابرگ یا شمارهٔ صفحهٔ قابل مشاهده ندارد.';

  @override
  String get pdfTitlePageTitle => 'عنوان';

  @override
  String get pdfTitlePageSubtitle => 'زیرعنوان';

  @override
  String get pdfTitlePageAuthor => 'نویسنده';

  @override
  String get pdfTitlePageOrganization => 'سازمان';

  @override
  String get pdfTitlePageVersion => 'نسخه';

  @override
  String get pdfTitlePageDate => 'تاریخ';

  @override
  String get pdfTitlePageTitleRequired => 'عنوانی برای صفحهٔ عنوان وارد کنید.';

  @override
  String get pdfTocSectionNote =>
      'از صفحه‌ای جداگانه شروع می‌شود و ممکن است چند صفحه ادامه یابد.';

  @override
  String get appTitle => 'BusyMark';

  @override
  String get appSubtitle =>
      'ویرایشگر فایل‌های Markdown و پروژه‌های مستندسازی سازگار با Writerside.';

  @override
  String get aboutBusyMark => 'دربارهٔ BusyMark';

  @override
  String get aboutTagline =>
      'فضای کاری برای اسناد Markdown، Nextcloud Notes و پروژه‌های Writerside.';

  @override
  String get aboutAppInformation => 'اطلاعات برنامه';

  @override
  String get aboutLicenseLabel => 'مجوز';

  @override
  String get aboutLicenseName => 'Apache License 2.0';

  @override
  String get aboutWebsite => 'وب‌سایت';

  @override
  String get aboutSourceCode => 'کد منبع';

  @override
  String get reportIssue => 'گزارش مشکل';

  @override
  String get feedbackCategory => 'دسته‌بندی';

  @override
  String get feedbackChooseCategory => 'یک دسته‌بندی انتخاب کنید';

  @override
  String get feedbackCategoryProblem => 'مشکل یا خطا';

  @override
  String get feedbackCategoryFeature => 'درخواست قابلیت';

  @override
  String get feedbackCategoryPrivacySecurity => 'نگرانی حریم خصوصی یا امنیتی';

  @override
  String get feedbackCategoryUsability => 'نگرانی کاربردپذیری';

  @override
  String get feedbackCategoryOther => 'سایر';

  @override
  String get feedbackSubject => 'موضوع';

  @override
  String get feedbackMessage => 'پیام کامل';

  @override
  String get feedbackReplyEmail => 'ایمیل پاسخ (اختیاری)';

  @override
  String get feedbackIncludeTechnicalDetails => 'شامل کردن جزئیات فنی';

  @override
  String get feedbackTechnicalDetailsDisclosure =>
      'در صورت فعال‌سازی، فقط نسخهٔ سیستم‌عامل لینوکس و تنظیمات محلی برنامهٔ BusyMark افزوده می‌شود. هیچ گزارش رویداد، فایل، دادهٔ حساب یا اطلاعات عیب‌یابی دیگری پیوست نمی‌شود.';

  @override
  String get feedbackSubmit => 'ارسال';

  @override
  String get feedbackSubmitting => 'در حال ارسال…';

  @override
  String get feedbackCategoryRequired => 'یک دسته‌بندی انتخاب کنید.';

  @override
  String get feedbackSubjectLength => 'موضوع باید بین ۳ تا ۱۲۰ نویسه باشد.';

  @override
  String get feedbackMessageLength => 'پیام باید بین ۱۰ تا ۵۰۰۰ نویسه باشد.';

  @override
  String get feedbackReplyEmailInvalid =>
      'یک نشانی ایمیل معتبر وارد کنید یا این فیلد را خالی بگذارید.';

  @override
  String get feedbackConnectionFailure =>
      'BusyMark نتوانست متصل شود. اتصال اینترنت خود را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get feedbackTimeoutFailure =>
      'مهلت درخواست به پایان رسید. دوباره تلاش کنید.';

  @override
  String get feedbackRateLimitedFailure =>
      'گزارش‌های زیادی از این اتصال ارسال شده است. کمی صبر کنید و دوباره تلاش کنید.';

  @override
  String get feedbackRejectedFailure =>
      'سرور گزارش را رد کرد. فیلدهای فرم را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get feedbackServerFailure =>
      'سرور نتوانست گزارش را بپذیرد. بعداً دوباره تلاش کنید.';

  @override
  String feedbackSuccess(String id) {
    return 'بازخورد ارسال شد. شناسهٔ مرجع: ⁨$id⁩';
  }

  @override
  String get advanced => 'پیشرفته';

  @override
  String get addToGit => 'افزودن به Git';

  @override
  String get appearance => 'ظاهر';

  @override
  String get apply => 'اعمال';

  @override
  String get back => 'بازگشت';

  @override
  String get bottomLeft => 'پایین سمت چپ';

  @override
  String get bottomRight => 'پایین سمت راست';

  @override
  String get cancel => 'لغو';

  @override
  String get choose => 'انتخاب';

  @override
  String get chooseLocation => 'انتخاب مکان';

  @override
  String get copy => 'کپی';

  @override
  String get copyPlainText => 'کپی به‌صورت متن ساده';

  @override
  String get clipboardCopyFailed =>
      'امکان کپی کردن محتوای انتخاب‌شده در کلیپ‌بورد وجود نداشت.';

  @override
  String get copyName => 'کپی نام';

  @override
  String get copyFileName => 'کپی نام فایل';

  @override
  String get copyPath => 'کپی مسیر';

  @override
  String get create => 'ایجاد';

  @override
  String get creating => 'در حال ایجاد...';

  @override
  String get cut => 'برش';

  @override
  String get promoteSection => 'ارتقای بخش';

  @override
  String get demoteSection => 'تنزل بخش';

  @override
  String get moveSectionUp => 'انتقال بخش به بالا';

  @override
  String get moveSectionDown => 'انتقال بخش به پایین';

  @override
  String get confirmDeleteSectionTitle => 'بخش حذف شود؟';

  @override
  String confirmDeleteSectionMessage(String name) {
    return '«⁨$name⁩» و همهٔ محتوای بخش آن حذف شود؟ این کار قابل بازگشت نیست.';
  }

  @override
  String get darkTheme => 'تیره';

  @override
  String get delete => 'حذف';

  @override
  String get discard => 'دور انداختن';

  @override
  String get editor => 'ویرایشگر';

  @override
  String get file => 'فایل';

  @override
  String get fileHistory => 'تاریخچهٔ فایل';

  @override
  String get folder => 'پوشه';

  @override
  String get insert => 'درج';

  @override
  String get keyboardShortcuts => 'میانبرهای صفحه‌کلید';

  @override
  String get commandUnavailableInContext =>
      'این فرمان در زمینهٔ فعلی در دسترس نیست.';

  @override
  String get lightTheme => 'روشن';

  @override
  String get mainMenu => 'منوی اصلی';

  @override
  String get fullScreen => 'تمام‌صفحه';

  @override
  String get markdown => 'Markdown';

  @override
  String get newResource => 'جدید';

  @override
  String get open => 'باز کردن';

  @override
  String get openInFiles => 'باز کردن در فایل‌ها';

  @override
  String get pathActions => 'عملیات مسیر';

  @override
  String get outline => 'ساختار سند';

  @override
  String get overwrite => 'رونویسی';

  @override
  String get paste => 'جای‌گذاری';

  @override
  String get reading => 'حالت مطالعه';

  @override
  String get removeFromRecent => 'حذف از موارد اخیر';

  @override
  String get recent => 'موارد اخیر';

  @override
  String get redo => 'انجام دوباره';

  @override
  String get save => 'ذخیره';

  @override
  String get search => 'جستجو';

  @override
  String get selectAll => 'انتخاب همه';

  @override
  String get settings => 'تنظیمات';

  @override
  String get source => 'متن منبع';

  @override
  String get split => 'دوگانه';

  @override
  String get systemTheme => 'سیستم';

  @override
  String get theme => 'پوسته';

  @override
  String get appLanguage => 'زبان';

  @override
  String get systemLanguage => 'سیستم';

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
  String get toggleSidebar => 'پنل کناری';

  @override
  String get topLeft => 'بالا سمت چپ';

  @override
  String get topRight => 'بالا سمت راست';

  @override
  String get undo => 'واگرد';

  @override
  String get validate => 'اعتبارسنجی';

  @override
  String get validation => 'اعتبارسنجی';

  @override
  String get viewMode => 'حالت نمایش';

  @override
  String get welcome => 'خوش آمدید';

  @override
  String get writerside => 'Writerside';

  @override
  String get xml => 'XML';

  @override
  String get fileTypeMarkdown => 'Markdown';

  @override
  String get fileTypeImages => 'تصاویر';

  @override
  String get openMarkdownFile => 'باز کردن فایل Markdown';

  @override
  String get markdownFileExtensions => '.md یا .markdown';

  @override
  String get openFolderOrWritersideProject =>
      'باز کردن پوشه یا پروژه Writerside';

  @override
  String get markdownFolderOrWritersideProject =>
      'پوشهٔ Markdown یا پروژهٔ سازگار با Writerside';

  @override
  String get noOpenFile => 'فایلی باز نیست';

  @override
  String get shortcutDeleteTreeItemDescription =>
      'حذف مورد انتخاب‌شده در فایل‌ها یا برداشتن موضوع انتخاب‌شده از فهرست مطالب';

  @override
  String get shortcutGroupGeneral => 'عمومی';

  @override
  String get home => 'خانه';

  @override
  String get openMenu => 'منوی باز کردن';

  @override
  String get newNextcloudNote => 'یادداشت جدید Nextcloud';

  @override
  String get shortcutNewDocument => 'منوی جدید';

  @override
  String get shortcutNewDocumentDescription => 'نمایش منوی ایجاد منابع';

  @override
  String get shortcutOpenDescription => 'نمایش منوی باز کردن منابع';

  @override
  String get shortcutSaveDescription => 'ذخیرهٔ سند فعلی';

  @override
  String get shortcutSearchDescription => 'جستجو در فضای کاری فعلی';

  @override
  String get shortcutKeyboardShortcutsDescription =>
      'سفارشی‌سازی میان‌برهای صفحه‌کلید برنامه';

  @override
  String get shortcutSyntaxReferenceDescription => 'باز کردن راهنمای نحو';

  @override
  String get shortcutSettingsDescription => 'باز کردن تنظیمات BusyMark';

  @override
  String get shortcutNextTab => 'تب بعدی';

  @override
  String get shortcutNextTabDescription => 'رفتن به تب باز بعدی';

  @override
  String get shortcutPreviousTab => 'تب قبلی';

  @override
  String get shortcutPreviousTabDescription => 'رفتن به تب باز قبلی';

  @override
  String get shortcutCloseTab => 'بستن تب';

  @override
  String get shortcutCloseTabDescription => 'بستن تب فعال';

  @override
  String get shortcutCloseAllTabs => 'بستن همهٔ تب‌ها';

  @override
  String get shortcutCloseAllTabsDescription => 'بستن همهٔ تب‌های باز';

  @override
  String get shortcutGroupTextEditing => 'ویرایش متن';

  @override
  String get shortcutSelectAllDescription =>
      'در حالت منبع، همهٔ متن را انتخاب کنید؛ در حالت ویرایشگر، برای انتخاب همهٔ بلوک‌ها دو بار فشار دهید';

  @override
  String get shortcutCutDescription => 'برش متن انتخاب‌شده';

  @override
  String get shortcutCopyDescription => 'کپی متن انتخاب‌شده';

  @override
  String get shortcutPasteDescription => 'جای‌گذاری از کلیپ‌بورد';

  @override
  String get shortcutPastePlainTextDescription =>
      'جای‌گذاری متن کلیپ‌بورد بدون قالب‌بندی';

  @override
  String get shortcutUndoDescription => 'آخرین ویرایش را واگرد کنید';

  @override
  String get shortcutRedoDescription =>
      'آخرین ویرایش واگردشده را دوباره انجام دهید';

  @override
  String get shortcutInsertIndentation => 'درج تورفتگی';

  @override
  String get shortcutInsertIndentationDescription => 'درج تورفتگی در مکان‌نما';

  @override
  String get shortcutOutdentSource => 'کاهش تورفتگی در حالت منبع';

  @override
  String get shortcutOutdentSourceDescription =>
      'حذف یک سطح تورفتگی در حالت منبع';

  @override
  String get shortcutEscape => 'بستن جستجو یا پاک کردن انتخاب بلوک‌ها';

  @override
  String get shortcutEscapeDescription =>
      'بستن جستجوی فضای کاری یا لغو انتخاب بلوک‌ها در حالت ویرایشگر';

  @override
  String get shortcutGroupFormatting => 'قالب‌بندی';

  @override
  String get shortcutBoldDescription =>
      'فعال یا غیرفعال کردن پررنگی متن انتخاب‌شده';

  @override
  String get shortcutItalicDescription =>
      'فعال یا غیرفعال کردن حالت مورب متن انتخاب‌شده';

  @override
  String get shortcutUnderlineDescription =>
      'فعال یا غیرفعال کردن زیرخط متن انتخاب‌شده';

  @override
  String get shortcutLinkDescription => 'درج یا ویرایش پیوند';

  @override
  String get shortcutInlineCodeDescription =>
      'فعال یا غیرفعال کردن کد درون‌خطی برای متن انتخاب‌شده';

  @override
  String get shortcutStrikethroughDescription =>
      'فعال یا غیرفعال کردن خط‌خوردگی متن انتخاب‌شده';

  @override
  String get shortcutGroupBlocks => 'بلوک‌ها';

  @override
  String get shortcutParagraphDescription => 'تنظیم بلوک فعلی روی پاراگراف';

  @override
  String get shortcutHeading1Description => 'تنظیم بلوک فعلی روی عنوان ۱';

  @override
  String get shortcutHeading2Description => 'تنظیم بلوک فعلی روی عنوان ۲';

  @override
  String get shortcutHeading3Description => 'تنظیم بلوک فعلی روی عنوان ۳';

  @override
  String get shortcutHeading4Description => 'تنظیم بلوک فعلی روی عنوان ۴';

  @override
  String get shortcutHeading5Description => 'تنظیم بلوک فعلی روی عنوان ۵';

  @override
  String get shortcutHeading6Description => 'تنظیم بلوک فعلی روی عنوان ۶';

  @override
  String get shortcutGroupLists => 'فهرست‌ها';

  @override
  String get numberedList => 'فهرست شماره‌دار';

  @override
  String get shortcutNumberedListDescription =>
      'فعال یا غیرفعال کردن قالب‌بندی فهرست شماره‌دار';

  @override
  String get bulletedList => 'فهرست نشانه‌دار';

  @override
  String get shortcutBulletedListDescription =>
      'فعال یا غیرفعال کردن قالب‌بندی فهرست نشانه‌دار';

  @override
  String get checklist => 'چک‌لیست';

  @override
  String get shortcutChecklistDescription =>
      'فعال یا غیرفعال کردن قالب‌بندی چک‌لیست';

  @override
  String get shortcutGroupSidebar => 'نوار کناری';

  @override
  String get contentViewMenu => 'نمای محتوا';

  @override
  String get sidebarViewMenu => 'نمای نوار کناری';

  @override
  String get createMarkdownFile => 'ایجاد فایل Markdown';

  @override
  String get createMarkdownFileDescription =>
      'شروع یک سند Markdown محلی و ذخیره‌نشده';

  @override
  String get createWritersideProject => 'ایجاد پروژه Writerside';

  @override
  String get createWritersideProjectDescription =>
      'شروع یک پروژه محلی سازگار با Writerside';

  @override
  String get defaultProjectName => 'مستندات';

  @override
  String get defaultInstanceName => 'راهنمای کاربر';

  @override
  String get defaultStartTopicTitle => 'شروع کار';

  @override
  String get projectName => 'نام پروژه';

  @override
  String get directoryName => 'نام پوشه';

  @override
  String get instanceName => 'نام نمونه';

  @override
  String get instanceId => 'شناسه نمونه';

  @override
  String get startTopicTitle => 'عنوان موضوع آغازین';

  @override
  String get location => 'مکان';

  @override
  String get projectNameRequired => 'نام پروژه الزامی است.';

  @override
  String get directoryNameRequired => 'نام پوشه الزامی است.';

  @override
  String get useSingleSafeDirectoryName =>
      'از یک نام پوشهٔ واحد و مجاز استفاده کنید.';

  @override
  String get useLowercaseIdentifier =>
      'از شناسه‌ای با حروف کوچک لاتین، اعداد، زیرخط یا خط‌تیره استفاده کنید.';

  @override
  String get startTopicTitleRequired => 'عنوان موضوع آغازین الزامی است.';

  @override
  String get createWritersideProjectFailed =>
      'ایجاد پروژه Writerside ناموفق بود.';

  @override
  String get settingsTitle => 'تنظیمات BusyMark';

  @override
  String get autoSave => 'ذخیرهٔ خودکار';

  @override
  String get autoSaveDescription =>
      'تغییرات فایل را پس از مکثی کوتاه به‌طور خودکار ذخیره کنید.';

  @override
  String get wordWrap => 'شکستن خودکار خطوط';

  @override
  String get wordWrapDescription =>
      'سطرهای بلند را به‌جای پیمایش افقی متناسب با عرض ویرایشگر می‌شکند.';

  @override
  String get editorFontSize => 'اندازهٔ قلم ویرایشگر';

  @override
  String get validateOnEdit => 'اعتبارسنجی هنگام ویرایش';

  @override
  String get clearRecentWorkspaces => 'پاک کردن تاریخچهٔ اخیر';

  @override
  String get editingButtonsPosition => 'موقعیت دکمه‌های ویرایش';

  @override
  String get editingButtonsPositionDescription =>
      'محل نمایش دکمه‌های شناور ویرایش WYSIWYG را انتخاب کنید.';

  @override
  String get editingButtonsDirection => 'جهت چیدمان دکمه‌های ویرایش';

  @override
  String get editingButtonsDirectionDescription =>
      'انتخاب کنید که دکمه‌های شناور ویرایش WYSIWYG به‌صورت افقی یا عمودی چیده شوند.';

  @override
  String get horizontal => 'افقی';

  @override
  String get vertical => 'عمودی';

  @override
  String get privacy => 'حریم خصوصی';

  @override
  String get allowRemoteImages => 'بارگیری تصاویر راه دور';

  @override
  String get allowRemoteImagesDescription =>
      'اجازه دهید تصاویر پیش‌نمایش و ویرایشگر Markdown از نشانی‌های http و https بارگیری شوند.';

  @override
  String get clearRemoteImagePermissions =>
      'پاک کردن مجوزهای تصویر فضاهای کاری';

  @override
  String get clearRemoteImagePermissionsDescription =>
      'همهٔ مجوزهای تصاویر راه‌دور فضاهای کاری را فراموش کن.';

  @override
  String get clearGitWorkspaceTrust => 'پاک کردن فضاهای کاری مورد اعتماد Git';

  @override
  String get clearGitWorkspaceTrustDescription =>
      'پیش از فعال‌کردن ویژگی‌های Git برای فضاهای کاری که قبلاً مورد اعتماد بوده‌اند، پرسیده شود.';

  @override
  String get settingsEditingButtonsSectionTitle => 'دکمه‌های ویرایش';

  @override
  String get spellingDictionaries => 'واژه‌نامه‌های املایی';

  @override
  String get spellingDictionariesDescription =>
      'نصب و مدیریت واژه‌نامه‌های املایی';

  @override
  String get settingsDictionariesSectionTitle => 'واژه‌نامه‌ها';

  @override
  String get availableSpellingDictionaries => 'واژه‌نامه‌های موجود';

  @override
  String get customSpellingDictionaries => 'واژه‌نامه‌های سفارشی';

  @override
  String get spellingDictionaryProblems => 'مشکلات واژه‌نامه';

  @override
  String get settingsWindowSectionTitle => 'پنجره';

  @override
  String get settingsReopenWorkspaceOnStartupTitle =>
      'باز کردن دوبارهٔ فضای کاری قبلی هنگام راه‌اندازی';

  @override
  String get settingsReopenWorkspaceOnStartupDescription =>
      'هنگام راه‌اندازی BusyMark، فضای کاری و زبانه‌های نشست قبلی باز شوند.';

  @override
  String get settingsConfirmCloseWithUnsavedChangesTitle =>
      'تأیید پیش از بستن با تغییرات ذخیره‌نشده';

  @override
  String get settingsConfirmCloseWithUnsavedChangesDescription =>
      'وقتی سندها تغییرات ذخیره‌نشده دارند، پیش از بستن BusyMark پرسیده شود.';

  @override
  String get closeUnsavedChangesTitle => 'تغییرات ذخیره‌نشده';

  @override
  String get closeUnsavedChangesSingleMessage =>
      'این سند تغییرات ذخیره‌نشده دارد. پیش از بستن BusyMark تغییرات ذخیره شوند؟';

  @override
  String closeUnsavedChangesMultipleMessage(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString سند تغییرات ذخیره‌نشده دارند. پیش از بستن BusyMark تغییرات ذخیره شوند؟',
      one:
          '۱ سند تغییرات ذخیره‌نشده دارد. پیش از بستن BusyMark تغییرات ذخیره شوند؟',
      zero: 'پیش از بستن BusyMark تغییرات ذخیره شوند؟',
    );
    return '$_temp0';
  }

  @override
  String get closeUnsavedChangesCancel => 'لغو';

  @override
  String get closeUnsavedChangesDiscard => 'دور انداختن';

  @override
  String get closeUnsavedChangesSave => 'ذخیره';

  @override
  String get currentFile => 'فایل فعلی';

  @override
  String get unsavedChanges => 'تغییرات ذخیره‌نشده';

  @override
  String unsavedChangesMessage(String fileName) {
    return 'در ⁨$fileName⁩ تغییرات ذخیره‌نشده دارید. قبل از ادامه ذخیره شوند؟';
  }

  @override
  String unsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count سند دارای تغییرات ذخیره‌نشده هستند. قبل از ادامه ذخیره کنید.',
      one: '۱ سند دارای تغییرات ذخیره‌نشده است. قبل از ادامه ذخیره کنید.',
    );
    return '$_temp0';
  }

  @override
  String get fileChangedOnDisk => 'فایل روی دیسک تغییر کرده است';

  @override
  String get fileChangedOnDiskMessage =>
      'این فایل پس از باز شدن روی دیسک تغییر کرده است. بازنویسی شود؟';

  @override
  String get untitledMarkdownFileName => 'بدون عنوان.md';

  @override
  String get unorderedList => 'فهرست بدون ترتیب';

  @override
  String get orderedList => 'فهرست شماره‌دار';

  @override
  String get taskList => 'فهرست کارها';

  @override
  String get toggleTaskChecked => 'تغییر وضعیت انجام‌شدهٔ کار';

  @override
  String get indentListItem => 'افزایش تورفتگی مورد فهرست';

  @override
  String get outdentListItem => 'کاهش تورفتگی مورد فهرست';

  @override
  String get blockquote => 'نقل‌قول بلوکی';

  @override
  String get codeBlock => 'بلوک کد';

  @override
  String get codeBlockLanguage => 'زبان بلوک کد';

  @override
  String get image => 'تصویر';

  @override
  String get video => 'ویدیو';

  @override
  String get openVideo => 'پخش ویدیو';

  @override
  String get pauseVideo => 'مکث ویدیو';

  @override
  String get videoUnavailable => 'ویدیو در دسترس نیست';

  @override
  String get videoPreview => 'پیش‌نمایش ویدیو';

  @override
  String get diagnosticWritersideVideoMissingSource =>
      'ویژگی src برای ویدیو وجود ندارد.';

  @override
  String diagnosticWritersideVideoUnsupportedSource(String source) {
    return 'منبع ویدیو پشتیبانی نمی‌شود: $source';
  }

  @override
  String diagnosticWritersideVideoMissingFile(String source) {
    return 'فایل ویدیو وجود ندارد: $source';
  }

  @override
  String diagnosticWritersideVideoMissingPreview(String preview) {
    return 'تصویر پیش‌نمایش ویدیو وجود ندارد: $preview';
  }

  @override
  String get inlineImage => 'تصویر درون‌خطی';

  @override
  String get table => 'جدول';

  @override
  String get htmlBlock => 'بلوک HTML';

  @override
  String get htmlContentDefault => 'محتوای HTML';

  @override
  String get shortcutHtmlBlockDescription => 'درج یا ویرایش بلوک HTML';

  @override
  String get renderedHtml => 'HTML رندرشده';

  @override
  String get editHtml => 'ویرایش HTML';

  @override
  String get htmlSource => 'منبع HTML';

  @override
  String get thematicBreak => 'جداکنندهٔ موضوعی';

  @override
  String get bold => 'پررنگ';

  @override
  String get italic => 'مورب';

  @override
  String get underline => 'زیرخط‌دار';

  @override
  String get strikethrough => 'خط‌خورده';

  @override
  String get inlineCode => 'کد درون‌خطی';

  @override
  String get link => 'پیوند';

  @override
  String get hardLineBreak => 'شکست خط اجباری';

  @override
  String get insertBlankLine => 'درج خط خالی';

  @override
  String get textStyle => 'سبک متن';

  @override
  String get paragraph => 'پاراگراف';

  @override
  String get heading1 => 'عنوان ۱';

  @override
  String get heading2 => 'عنوان ۲';

  @override
  String get heading3 => 'عنوان ۳';

  @override
  String get heading4 => 'عنوان ۴';

  @override
  String get heading5 => 'عنوان ۵';

  @override
  String get heading6 => 'عنوان ۶';

  @override
  String headingLevelAbbreviation(int level) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return '⁨H$levelString⁩';
  }

  @override
  String get deleteTable => 'حذف جدول';

  @override
  String tableColumnNumber(int columnNumber) {
    final intl.NumberFormat columnNumberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String columnNumberString = columnNumberNumberFormat.format(
      columnNumber,
    );

    return 'ستون $columnNumberString';
  }

  @override
  String get insertColumnLeft => 'درج ستون در سمت چپ';

  @override
  String get insertColumnRight => 'درج ستون در سمت راست';

  @override
  String get deleteColumn => 'حذف ستون';

  @override
  String get tableAlignmentUnspecified => 'تراز: مشخص‌نشده';

  @override
  String get tableAlignmentLeft => 'تراز: چپ';

  @override
  String get tableAlignmentCenter => 'تراز: وسط';

  @override
  String get tableAlignmentRight => 'تراز: راست';

  @override
  String tableRowNumber(int rowNumber) {
    final intl.NumberFormat rowNumberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String rowNumberString = rowNumberNumberFormat.format(rowNumber);

    return 'ردیف $rowNumberString';
  }

  @override
  String get insertRowAbove => 'درج ردیف در بالا';

  @override
  String get insertRowBelow => 'درج ردیف در پایین';

  @override
  String get deleteRow => 'حذف ردیف';

  @override
  String get tableHeaderHint => 'سرستون';

  @override
  String get tableCellHint => 'سلول';

  @override
  String get language => 'زبان';

  @override
  String get hideEditingButtons => 'پنهان کردن دکمه‌های ویرایش';

  @override
  String get showEditingButtons => 'نمایش دکمه‌های ویرایش';

  @override
  String get altText => 'متن جایگزین';

  @override
  String get editorPlaceholderText => 'متن';

  @override
  String get editorPlaceholderCode => 'کد';

  @override
  String get editorPlaceholderAltText => 'متن جایگزین';

  @override
  String get describeTheImage => 'تصویر را توصیف کنید';

  @override
  String get columns => 'ستون‌ها';

  @override
  String get rows => 'ردیف‌ها';

  @override
  String tableHeaderNumber(int columnNumber) {
    final intl.NumberFormat columnNumberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String columnNumberString = columnNumberNumberFormat.format(
      columnNumber,
    );

    return 'سرستون $columnNumberString';
  }

  @override
  String get tableCellDefault => 'سلول';

  @override
  String get noImageSource => 'منبع تصویر وجود ندارد';

  @override
  String get remoteImageBlocked => 'تصویر راه دور مسدود است';

  @override
  String get remoteImageBlockedTooltip =>
      'تصویر راه دور مسدود شد. برای گزینه‌های بارگیری کلیک کنید.';

  @override
  String get remoteImagesBlockedTitle => 'تصاویر راه دور مسدود شده‌اند';

  @override
  String get remoteImagesBlockedMessage =>
      'این سند به تصاویری در اینترنت ارجاع می‌دهد. بارگیری آن‌ها ممکن است اطلاعات شبکه را برای میزبان تصویر آشکار کند.';

  @override
  String get loadThisRemoteImage => 'بارگیری این تصویر';

  @override
  String get remoteImageMoreOptions => 'گزینه‌های بیشتر…';

  @override
  String get remoteImageMoreOptionsTitle => 'مجوزهای تصاویر راه‌دور';

  @override
  String get loadRemoteImagesInDocument => 'بارگیری تصاویر این سند';

  @override
  String get remoteImageUntilClose => 'تا زمان بسته شدن این سند.';

  @override
  String remoteImageWorkspacePermissionDetail(String workspace) {
    return 'تصاویر راه‌دور در ⁨$workspace⁩ مجاز هستند تا زمانی که مجوزهای فضای کاری را در تنظیمات حریم خصوصی پاک کنید.';
  }

  @override
  String get remoteImageGlobalPermissionDetail =>
      'تصاویر راه‌دور در سراسر BusyMark مجاز هستند تا زمانی که این گزینه را در تنظیمات حریم خصوصی خاموش کنید.';

  @override
  String get remoteImageGlobalSettingsDetail =>
      'اجازهٔ بارگیری تصاویر راه‌دور در سراسر BusyMark. مجوزهای فضای کاری جداگانه مدیریت می‌شوند.';

  @override
  String get loadRemoteImagesForWorkspace => 'همیشه در این فضای کاری مجاز باشد';

  @override
  String get alwaysLoadRemoteImages => 'همیشه تصاویر راه دور بارگیری شوند';

  @override
  String get hideSidebar => 'پنهان کردن نوار کناری';

  @override
  String get showSidebar => 'نمایش نوار کناری';

  @override
  String get showPreview => 'نمایش پیش‌نمایش';

  @override
  String get hidePreview => 'پنهان کردن پیش‌نمایش';

  @override
  String get workspaceKindUnsavedMarkdown => 'فایل Markdown ذخیره‌نشده';

  @override
  String get workspaceKindSingleMarkdown => 'فایل Markdown منفرد';

  @override
  String get workspaceKindMarkdownFolder => 'پوشه Markdown';

  @override
  String get workspaceKindWritersideModule => 'ماژول Writerside';

  @override
  String get problems => 'مشکلات';

  @override
  String diagnosticCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString پیام تشخیصی',
      one: '۱ پیام تشخیصی',
      zero: 'هیچ پیام تشخیصی وجود ندارد',
    );
    return '$_temp0';
  }

  @override
  String get files => 'فایل‌ها';

  @override
  String get toc => 'فهرست مطالب';

  @override
  String get tocActions => 'عملیات فهرست مطالب';

  @override
  String get markdownUnsaved => 'Markdown — ذخیره‌نشده';

  @override
  String workspaceDetail(String kind, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString فایل',
      one: '۱ فایل',
    );
    return '$kind — $_temp0';
  }

  @override
  String get noFiles => 'فایلی وجود ندارد';

  @override
  String get newFile => 'فایل جدید';

  @override
  String get noWritersideToc => 'فهرست مطالب Writerside وجود ندارد';

  @override
  String get tocSection => 'بخش فهرست مطالب';

  @override
  String get newTopic => 'موضوع جدید';

  @override
  String get newChildTopic => 'موضوع فرزند جدید';

  @override
  String get newSiblingTopic => 'موضوع جدید';

  @override
  String get renameTopicFile => 'تغییر نام فایل موضوع';

  @override
  String get topicPlacement => 'جایگاه در فهرست مطالب';

  @override
  String get tocRoot => 'در ریشهٔ فهرست مطالب';

  @override
  String get afterSelectedTopic => 'پس از موضوع انتخاب‌شده';

  @override
  String get insideSelectedTopic => 'داخل موضوع انتخاب‌شده';

  @override
  String get pasteAfterTopic => 'جای‌گذاری پس از آن';

  @override
  String get pasteAsChildTopic => 'جای‌گذاری به‌عنوان موضوع فرزند';

  @override
  String get removeFromToc => 'حذف از فهرست مطالب';

  @override
  String get confirmRemoveFromTocTitle => 'از فهرست مطالب حذف شود؟';

  @override
  String confirmRemoveFromTocMessage(String name) {
    return '⁨$name⁩ از این فهرست مطالب حذف شود؟ فایل موضوع حفظ خواهد شد.';
  }

  @override
  String get confirmDeleteTopicTitle => 'فایل موضوع حذف شود؟';

  @override
  String confirmDeleteTopicMessage(String name) {
    return '⁨$name⁩ حذف و از همهٔ فهرست‌های مطالب برداشته شود؟ این کار قابل بازگشت نیست.';
  }

  @override
  String get safeDeleteTopicFile => 'حذف ایمن فایل موضوع…';

  @override
  String get removeTocElement => 'حذف عنصر فهرست مطالب';

  @override
  String get removeTocElements => 'حذف عناصر فهرست مطالب';

  @override
  String get reviewUsages => 'مرور موارد استفاده';

  @override
  String get deleteTopicFile => 'حذف فایل موضوع';

  @override
  String get removeAction => 'حذف';

  @override
  String topicRemovalSummary(String topic) {
    return 'عنصر فهرست مطالب «⁨$topic⁩» حذف شود؟ فایل منبع مرتبط با فهرست مطالب حذف نخواهد شد.';
  }

  @override
  String safeDeleteTopicSummary(String topic) {
    return '«⁨$topic⁩» را حذف کنید و ارجاع‌های آن را در سراسر این پروژهٔ Writerside به‌طور ایمن به‌روزرسانی کنید.';
  }

  @override
  String childTopicsPromoted(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString موضوع فرزند یک سطح بالاتر می‌روند.',
      one: '۱ موضوع فرزند یک سطح بالاتر می‌رود.',
    );
    return '$_temp0';
  }

  @override
  String get topicIsHomePageRemovalWarning =>
      'این موضوع صفحهٔ اصلی این نمونه است. پیش از حذف آن از فهرست مطالب، صفحهٔ اصلی دیگری انتخاب کنید.';

  @override
  String get newHomePage => 'صفحهٔ اصلی جدید';

  @override
  String get chooseHomePage => 'انتخاب صفحهٔ اصلی';

  @override
  String get noHomePageReplacement =>
      'پیش از حذف صفحهٔ اصلی، موضوع مناسب دیگری به این نمونه اضافه یا پیوند دهید.';

  @override
  String get topicIsStartPageRemovalWarning =>
      'این موضوع صفحهٔ اصلی یک نمونه است. پیش از حذف فایل منبع آن، صفحهٔ اصلی دیگری تعیین کنید.';

  @override
  String topicUsagesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString مورد استفاده پیدا شد.';
  }

  @override
  String get noBreakingTopicUsages => 'هیچ ارجاعی که دچار مشکل شود پیدا نشد.';

  @override
  String get topicUsagesFound =>
      'BusyMark ارجاع‌های زیر را به این موضوع پیدا کرد.';

  @override
  String get topicUsageTocElements => 'عناصر فهرست مطالب';

  @override
  String get topicUsageStartPages => 'صفحه‌های اصلی';

  @override
  String get topicUsageTopicLinks => 'پیوندهای موضوع';

  @override
  String get topicUsageIncludes => 'درج‌ها';

  @override
  String usageCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString مورد استفاده',
      one: '۱ مورد استفاده',
    );
    return '$_temp0';
  }

  @override
  String get refactoringOptions => 'گزینه‌های بازآرایی';

  @override
  String get updateUsagesAutomatically => 'به‌روزرسانی خودکار موارد استفاده';

  @override
  String get updateUsagesAutomaticallyDescription =>
      'ارجاع‌های فهرست مطالب و درج‌ها حذف و متن پیوندها حفظ می‌شود.';

  @override
  String get manualUsageUpdatesRequired =>
      'برخی موارد استفاده پیش از این بازآرایی به تغییر دستی نیاز دارند.';

  @override
  String get setRedirectTo => 'تنظیم تغییر مسیر به:';

  @override
  String get noRedirectDescription =>
      'صفحهٔ منتشرشدهٔ قدیمی تغییر مسیر داده نشود.';

  @override
  String get redirectTarget => 'مقصد تغییر مسیر';

  @override
  String get remainingUsagesBlockRemoval =>
      'پیش از ادامه موارد استفادهٔ باقی‌مانده را مرور و به‌روزرسانی کنید، یا در صورت امکان به‌روزرسانی خودکار را فعال کنید.';

  @override
  String usagesOfTopic(String topic) {
    return 'موارد استفادهٔ ⁨$topic⁩';
  }

  @override
  String get noUsagesFound => 'هیچ مورد استفاده‌ای پیدا نشد';

  @override
  String get outsideSelectedInstance => 'بیرون از نمونهٔ انتخاب‌شده';

  @override
  String get doRefactor => 'انجام بازآرایی';

  @override
  String get preview => 'پیش‌نمایش';

  @override
  String get topicRenamePreviewTitle => 'پیش‌نمایش تغییر نام';

  @override
  String topicRenamePathChange(String oldPath, String newPath) {
    return 'مسیر: $oldPath → $newPath';
  }

  @override
  String topicRenameIdChange(String oldId, String newId) {
    return 'شناسهٔ موضوع: $oldId → $newId';
  }

  @override
  String topicRenameUrlChange(String instance, String oldName, String newName) {
    return 'نمونهٔ $instance: $oldName → $newName';
  }

  @override
  String get topicRenameAffectedFiles => 'فایل‌های تحت تأثیر';

  @override
  String get orphanTopicTitle => 'فایل موضوع دیگر استفاده نمی‌شود';

  @override
  String get keepTopicFile => 'نگه داشتن فایل موضوع';

  @override
  String orphanTopicMessage(String topic) {
    return '«⁨$topic⁩» دیگر در هیچ جای این پروژهٔ Writerside استفاده نمی‌شود. فایل را حذف کنید یا برای استفاده در نمونه‌ای دیگر نگه دارید.';
  }

  @override
  String get defaultNewTopicTitle => 'موضوع جدید';

  @override
  String get topicTitle => 'عنوان موضوع';

  @override
  String get fileName => 'نام فایل';

  @override
  String get topicTitleRequired => 'عنوان موضوع الزامی است.';

  @override
  String get fileNameRequired => 'نام فایل الزامی است.';

  @override
  String get rename => 'تغییر نام';

  @override
  String get confirmDeleteFileTitle => 'فایل حذف شود؟';

  @override
  String get confirmDeleteFolderTitle => 'پوشه حذف شود؟';

  @override
  String confirmDeleteFileMessage(String name) {
    return '⁨$name⁩ حذف شود؟ این کار قابل بازگشت نیست.';
  }

  @override
  String confirmDeleteFolderMessage(String name) {
    return '⁨$name⁩ و همهٔ فایل‌های داخل آن حذف شوند؟ این کار قابل بازگشت نیست.';
  }

  @override
  String get useSingleSafeFileName =>
      'از یک نام فایل واحد و مجاز استفاده کنید.';

  @override
  String useExpectedExtension(String extension) {
    return 'از پسوند ⁨$extension⁩ برای قالب انتخاب‌شده استفاده کنید.';
  }

  @override
  String get useIdentifierCharacters =>
      'پیش از پسوند فقط از حروف لاتین، اعداد، زیرخط یا خط‌تیره استفاده کنید.';

  @override
  String get topicIdAlreadyExists => 'شناسه موضوع از قبل وجود دارد.';

  @override
  String get createWritersideTopicFailed =>
      'ایجاد موضوع Writerside ناموفق بود.';

  @override
  String get noOutline => 'ساختار سندی وجود ندارد';

  @override
  String expandKind(String kind) {
    return 'گسترش $kind';
  }

  @override
  String collapseKind(String kind) {
    return 'جمع کردن $kind';
  }

  @override
  String get foldKindSection => 'بخش';

  @override
  String get foldKindList => 'فهرست';

  @override
  String get foldKindQuote => 'نقل‌قول';

  @override
  String get foldKindTag => 'برچسب';

  @override
  String get sourceSearchPreviousMatch => 'تطابق قبلی';

  @override
  String get sourceSearchNextMatch => 'تطابق بعدی';

  @override
  String get sourceSearchReplacement => 'جایگزینی با';

  @override
  String get sourceSearchReplaceCurrent => 'جایگزینی تطابق فعلی';

  @override
  String get sourceSearchReplaceAndFindNext => 'جایگزینی و یافتن بعدی';

  @override
  String get sourceSearchReplaceAll => 'جایگزینی همه';

  @override
  String get workspaceReplace => 'جایگزینی در فضای کاری';

  @override
  String get reviewReplacements => 'بازبینی جایگزینی‌ها';

  @override
  String get applyReplacements => 'اعمال جایگزینی‌ها';

  @override
  String get skippedFiles => 'فایل‌های نادیده‌گرفته‌شده';

  @override
  String get workspaceReplaceDirtyBuffer => 'محتوای ذخیره‌نشدهٔ ویرایشگر';

  @override
  String get workspaceReplaceDiskContent => 'محتوای ذخیره‌شده روی دیسک';

  @override
  String selectFileMatches(int count) {
    return 'انتخاب هر $count مورد';
  }

  @override
  String workspaceReplaceApplied(int matches, int files, int skipped) {
    return '$matches مورد در $files فایل جایگزین شد؛ $skipped مورد نادیده گرفته شد.';
  }

  @override
  String documentFormatWithFinalNewline(String encoding, String lineEnding) {
    return '⁨$encoding⁩ · ⁨$lineEnding⁩ · خط جدید پایانی';
  }

  @override
  String documentFormatWithoutFinalNewline(String encoding, String lineEnding) {
    return '⁨$encoding⁩ · ⁨$lineEnding⁩ · بدون خط جدید پایانی';
  }

  @override
  String get normalizeLineEndings => 'یکسان‌سازی پایان خط‌ها';

  @override
  String get mixedLineEndingsSavePrompt =>
      'این سند پایان خط‌های ترکیبی دارد. یک قالب انتخاب کنید.';

  @override
  String workspaceReplaceMixedLineEndings(String fileName) {
    return 'فایل ⁨$fileName⁩ پایان خط‌های ترکیبی دارد. پیش از جایگزینی قالب را انتخاب کنید.';
  }

  @override
  String get workspaceReplaceIssueOversized =>
      'یک فایل بیش‌ازحد بزرگ نادیده گرفته شد.';

  @override
  String get workspaceReplaceIssueUnreadable =>
      'فایلی که خوانده نمی‌شد نادیده گرفته شد.';

  @override
  String get workspaceReplaceIssueInvalidUtf8 =>
      'فایلی با UTF-8 نامعتبر نادیده گرفته شد.';

  @override
  String get workspaceReplaceIssueTruncated => 'پیش‌نمایش جایگزینی کوتاه شد.';

  @override
  String get workspaceReplaceIssueFileChanged =>
      'فایلی که پس از پیش‌نمایش تغییر کرده بود نادیده گرفته شد.';

  @override
  String get workspaceReplaceIssueBufferChanged =>
      'بافر ویرایشگری که پس از پیش‌نمایش تغییر کرده بود نادیده گرفته شد.';

  @override
  String get workspaceReplaceIssueNormalizationRequired =>
      'پیش از جایگزینی، یکسان‌سازی LF یا CRLF را انتخاب کنید.';

  @override
  String get workspaceReplaceIssuePartialConflict =>
      'بازگردانی متوقف شد، زیرا فایل هم‌زمان تغییر کرد. ممکن است برخی جایگزینی‌ها باقی مانده باشند؛ محتوای جابه‌جا‌شده در مسیر زیر حفظ شد.';

  @override
  String get workspaceReplaceIssueApplyFailed =>
      'هیچ جایگزینی اعمال نشد، زیرا مجموعهٔ بازبینی‌شده را نمی‌شد با ایمنی ذخیره کرد.';

  @override
  String externalChangesTitle(String fileName) {
    return 'تغییرات بیرونی — ⁨$fileName⁩';
  }

  @override
  String get externalFileDeleted => 'این فایل از روی دیسک حذف شد.';

  @override
  String get externalFileChanged =>
      'هنگامی که تغییرات ذخیره‌نشده داشتید، این فایل روی دیسک تغییر کرد.';

  @override
  String recoveredDocumentReview(String fileName) {
    return 'محتوای ذخیره‌نشدهٔ $fileName بازیابی شده است. آن را بررسی کنید و سپس ذخیره، ذخیره با نام یا رد کنید.';
  }

  @override
  String get compare => 'مقایسه';

  @override
  String get reloadFromDisk => 'بارگیری دوباره از دیسک';

  @override
  String get keepMine => 'نگه‌داشتن نسخهٔ من';

  @override
  String get saveAs => 'ذخیره با نام';

  @override
  String get workspaceSearchIncomplete =>
      'فقط بخشی از نتایج نمایش داده می‌شود. نتایج بیشتری نمایش دهید یا جستجو را محدود کنید.';

  @override
  String get workspaceSearchShowMore => 'نمایش نتایج بیشتر';

  @override
  String get workspaceSearchSkippedFiles =>
      'جستجو کامل نیست. حجم این فایل‌ها بیش از 1 MiB است یا خواندن آن‌ها ممکن نبود:';

  @override
  String get sourceLargeFileFeaturesPaused =>
      'فایل بزرگ: برجسته‌سازی و جمع‌کردن موقتاً متوقف شده‌اند';

  @override
  String get nothingToRead => 'محتوایی برای مطالعه وجود ندارد';

  @override
  String get admonition => 'کادر هشدار';

  @override
  String get quote => 'نقل‌قول';

  @override
  String get note => 'یادداشت';

  @override
  String get tip => 'نکته';

  @override
  String get warning => 'هشدار';

  @override
  String get tabs => 'تب‌ها';

  @override
  String get tab => 'تب';

  @override
  String get procedure => 'رویه';

  @override
  String get step => 'مرحله';

  @override
  String get topic => 'موضوع';

  @override
  String get chapter => 'فصل';

  @override
  String couldNotOpenTarget(String target) {
    return 'باز کردن ⁨$target⁩ ممکن نشد';
  }

  @override
  String linkTargetNotFound(String targetPath) {
    return 'مقصد پیوند یافت نشد: ⁨$targetPath⁩';
  }

  @override
  String get cannotOpenFileTypeInEditor =>
      'این نوع فایل را نمی‌توان در ویرایشگر باز کرد';

  @override
  String anchorNotFound(String anchor) {
    return 'لنگر یافت نشد: ⁨$anchor⁩';
  }

  @override
  String get noProblemsFound => 'مشکلی پیدا نشد';

  @override
  String get noResults => 'نتیجه‌ای وجود ندارد';

  @override
  String searchResultLine(String relativePath, int lineNumber) {
    final intl.NumberFormat lineNumberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lineNumberString = lineNumberNumberFormat.format(lineNumber);

    return '⁨$relativePath⁩ — خط ⁨$lineNumberString⁩';
  }

  @override
  String get untitledResult => 'نتیجهٔ بدون عنوان';

  @override
  String get documentKindMarkdownFile => 'فایل Markdown';

  @override
  String get documentKindWritersideMarkdownTopic =>
      'موضوع Markdown در Writerside';

  @override
  String get documentKindWritersideXmlTopic => 'موضوع XML در Writerside';

  @override
  String get documentKindWritersideTree => 'درخت Writerside';

  @override
  String get documentKindConfigurationFile => 'فایل پیکربندی';

  @override
  String get documentKindVariablesFile => 'فایل متغیرها';

  @override
  String get documentKindCategoriesFile => 'فایل دسته‌بندی‌ها';

  @override
  String get documentKindResourceFile => 'فایل منبع';

  @override
  String workspaceErrorRecentWorkspaceUpdateFailed(String error) {
    return 'به‌روزرسانی موارد اخیر ممکن نشد: $error.';
  }

  @override
  String workspaceErrorOpenFailed(String error) {
    return 'باز کردن ناموفق بود: ⁨$error⁩';
  }

  @override
  String workspaceErrorCreateWritersideProjectFailed(String error) {
    return 'ایجاد پروژه Writerside ناموفق بود: ⁨$error⁩';
  }

  @override
  String workspaceErrorCreateWritersideTopicFailed(String error) {
    return 'ایجاد موضوع Writerside ناموفق بود: ⁨$error⁩';
  }

  @override
  String workspaceErrorCouldNotOpenFile(String error) {
    return 'باز کردن فایل ممکن نشد: ⁨$error⁩';
  }

  @override
  String get workspaceErrorChooseWhereToSaveMarkdown =>
      'محل ذخیرهٔ این فایل Markdown را انتخاب کنید.';

  @override
  String get workspaceErrorSaveBlockedFileChangedOnDisk =>
      'ذخیره‌سازی مسدود شد: فایل روی دیسک تغییر کرده است.';

  @override
  String workspaceErrorSaveFailed(String error) {
    return 'ذخیره ناموفق بود: ⁨$error⁩';
  }

  @override
  String workspaceErrorFileOperationFailed(String error) {
    return 'عملیات فایل ناموفق بود: ⁨$error⁩';
  }

  @override
  String workspaceErrorValidationFailed(String error) {
    return 'اعتبارسنجی ناموفق بود: ⁨$error⁩';
  }

  @override
  String workspaceRecoveryRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count سند ذخیره‌نشده بازیابی شدند. هر کدام را قبل از ذخیره یا حذف بازبینی کنید.',
      one: 'یک سند ذخیره‌نشده بازیابی شد. قبل از ذخیره یا حذف آن بازبینی کنید.',
    );
    return '$_temp0';
  }

  @override
  String get workspaceRecoveryWriteFailed =>
      'ذخیرهٔ داده‌های بازیابی ممکن نشد. اگر BusyMark به‌طور غیرمنتظره بسته شود، ممکن است تغییرات اخیر از دست بروند.';

  @override
  String get workspaceRecoveryRetry => 'تلاش مجدد';

  @override
  String workspaceRecoveryDamaged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count رکورد بازیابی آسیب‌دیده نتوانستیم بازیابی کنیم. رکوردهای بازیابی معتبر همچنان در دسترس هستند.',
      one:
          'یک رکورد بازیابی آسیب‌دیده را نتوانستیم بازیابی کنیم. فایل بازیابی اولیه برای بررسی حفظ شده است.',
    );
    return '$_temp0';
  }

  @override
  String errorPathDoesNotExist(String path) {
    return 'مسیر وجود ندارد: ⁨$path⁩';
  }

  @override
  String errorTargetDirectoryNotEmpty(String path) {
    return 'پوشه مقصد از قبل وجود دارد و خالی نیست: ⁨$path⁩';
  }

  @override
  String errorTargetPathNotDirectory(String path) {
    return 'مسیر مقصد از قبل وجود دارد، اما پوشه نیست: ⁨$path⁩';
  }

  @override
  String errorGeneratedFileAlreadyExists(String path) {
    return 'فایل تولیدشده از قبل وجود دارد: ⁨$path⁩';
  }

  @override
  String get errorParentDirectoryRequired => 'پوشه والد الزامی است.';

  @override
  String errorParentDirectoryMissing(String path) {
    return 'پوشه والد وجود ندارد: ⁨$path⁩';
  }

  @override
  String errorDirectoryMissing(String path) {
    return 'پوشه وجود ندارد: ⁨$path⁩';
  }

  @override
  String errorPathAlreadyExists(String path) {
    return 'مسیر از قبل وجود دارد: ⁨$path⁩';
  }

  @override
  String get errorFileNameRequired => 'نام فایل لازم است.';

  @override
  String get errorFileNameUnsafe => 'نام فایل باید یک بخش مسیر امن باشد.';

  @override
  String get errorFileOperationInvalidTarget =>
      'نمی‌توان یک پوشه را به داخل خودش منتقل کرد.';

  @override
  String get errorFileOperationOutsideRoot =>
      'عملیات فایل باید داخل فضای کاری بماند.';

  @override
  String get errorFileOperationRoot =>
      'ریشهٔ فضای کاری را نمی‌توان از درخت فایل تغییر داد.';

  @override
  String get errorProjectNameRequired => 'نام پروژه الزامی است.';

  @override
  String get errorDirectoryNameRequired => 'نام پوشه الزامی است.';

  @override
  String get errorDirectoryNameUnsafe =>
      'نام پوشه باید یک بخش مسیر واحد و مجاز باشد.';

  @override
  String get errorInstanceIdInvalid =>
      'شناسهٔ نمونه باید با یک حرف کوچک لاتین شروع شود و فقط شامل حروف کوچک لاتین، اعداد، زیرخط و خط‌تیره باشد.';

  @override
  String get errorTopicFileInvalid =>
      'نام فایل موضوع باید نام یک فایل Markdown بدون جداکنندهٔ مسیر باشد.';

  @override
  String get errorTopicTitleRequired => 'عنوان موضوع الزامی است.';

  @override
  String errorWritersideModuleRootMissing(String path) {
    return 'ریشه ماژول Writerside وجود ندارد: ⁨$path⁩';
  }

  @override
  String get errorWritersideModuleNotOpen =>
      'برای ایجاد موضوع، باید یک ماژول Writerside باز باشد.';

  @override
  String get errorWritersideInstanceTreeMissing =>
      'ماژول Writerside درخت نمونه ندارد.';

  @override
  String errorWritersideTreeFileMissing(String path) {
    return 'فایل درخت Writerside وجود ندارد: ⁨$path⁩';
  }

  @override
  String errorTopicIdAlreadyExists(String topicId) {
    return 'شناسه موضوع «⁨$topicId⁩» از قبل در این ماژول راهنما وجود دارد.';
  }

  @override
  String errorTopicFileAlreadyExists(String path) {
    return 'فایل موضوع از قبل وجود دارد: ⁨$path⁩';
  }

  @override
  String errorReferenceTopicMissing(String topic) {
    return 'موضوع مرجع در درخت انتخاب‌شده وجود ندارد: ⁨$topic⁩';
  }

  @override
  String get errorWritersideTocNodeMissing =>
      'مدخل انتخاب‌شدهٔ فهرست مطالب دیگر وجود ندارد.';

  @override
  String get errorWritersideTocInvalidMove =>
      'مدخل فهرست مطالب را نمی‌توان به داخل خودش یا یکی از فرزندانش منتقل کرد.';

  @override
  String errorWritersideStartTopicDelete(String topic) {
    return 'صفحهٔ اصلی $topic قابل حذف نیست. ابتدا صفحهٔ اصلی دیگری انتخاب کنید.';
  }

  @override
  String get errorWritersideSafeDeleteRequired =>
      'برای فایل‌های موضوع Writerside از حذف ایمن استفاده کنید.';

  @override
  String get errorWritersideTopicUsageScanFailed =>
      'بررسی موارد استفاده از موضوع کامل نشد. هیچ فایلی تغییر نکرد.';

  @override
  String get errorWritersideTopicUsagesRemain =>
      'برخی موارد استفاده از موضوع هنوز نیاز به رسیدگی دارند. پیش از ادامه آن‌ها را بازبینی کنید.';

  @override
  String get errorWritersideRedirectInvalid =>
      'مقصد تغییر مسیر انتخاب‌شده دیگر معتبر نیست. دوباره آن را انتخاب کنید.';

  @override
  String errorWritersideRollbackFailed(String paths) {
    return 'حذف موضوع به‌طور کامل بازگردانده نشد. پیش از ادامه این مسیرها را بررسی کنید: ⁨$paths⁩';
  }

  @override
  String errorWritersideTopicRenameIncompleteProjectIndex(
    String module,
    String count,
    String paths,
  ) {
    return 'تغییر نام نمی‌تواند همهٔ ارجاع‌های پروژه را با اطمینان به‌روزرسانی کند، زیرا $count فایل موضوع در ماژول $module تجزیه نشده است: $paths';
  }

  @override
  String get errorWritersideTopicRenameProjectBuffersDirty =>
      'فایل‌های پروژهٔ Writerside تغییرات ذخیره‌نشده دارند. آن‌ها را برطرف کنید و پیش‌نمایش تازه‌ای برای تغییر نام آماده کنید.';

  @override
  String get errorWritersideTopicRenameProjectInventoryChanged =>
      'مجموعهٔ ماژول‌های پروژهٔ Writerside تغییر کرده است. پیش از بازآرایی، پیش‌نمایش تازه‌ای برای تغییر نام آماده کنید.';

  @override
  String get errorTopicsRootUnsafe =>
      'ریشهٔ موضوع‌ها باید یک پوشهٔ نسبی مجاز باشد.';

  @override
  String get errorTopicFileNameUnsafe =>
      'نام فایل موضوع باید یک بخش مسیر واحد و مجاز باشد.';

  @override
  String errorTopicFileExtensionMismatch(String extension) {
    return 'پسوند فایل موضوع باید با قالب انتخاب‌شده (⁨$extension⁩) مطابقت داشته باشد.';
  }

  @override
  String get errorTopicFileNameInvalid =>
      'نام فایل موضوع باید فقط شامل حروف لاتین، اعداد، زیرخط و خط‌تیره باشد.';

  @override
  String errorUnknown(String code) {
    return 'خطای ناشناخته: ⁨$code⁩';
  }

  @override
  String diagnosticWorkspaceFileStatFailed(String error) {
    return 'خواندن فرادادهٔ فایل ممکن نشد: ⁨$error⁩';
  }

  @override
  String get diagnosticWorkspaceScanSkipped =>
      'فضای کاری بزرگ شناسایی شد. برای حفظ پاسخ‌گویی برنامه، بعضی فایل‌ها نادیده گرفته شدند.';

  @override
  String diagnosticWorkspaceScanInspectFailed(String error) {
    return 'بررسی ورودی فضای کاری ممکن نشد: ⁨$error⁩';
  }

  @override
  String get diagnosticWorkspaceFileTooLarge =>
      'فایل از حد تجزیهٔ خودکار نسخهٔ بتا بزرگ‌تر است.';

  @override
  String diagnosticWorkspaceFileReadFailed(String error) {
    return 'خواندن فایل Markdown ممکن نشد: ⁨$error⁩';
  }

  @override
  String get diagnosticMarkdownAttributeMalformed =>
      'بلوک ویژگی‌های عنوان Writerside نامعتبر است.';

  @override
  String diagnosticMarkdownHeadingDuplicateId(String id) {
    return 'شناسهٔ عنوان «⁨$id⁩» تکراری است.';
  }

  @override
  String get diagnosticWritersideTopicH1ConvertedToChapter =>
      'عنوان‌های H1 سطح‌بالای اضافی به‌عنوان فصل در نظر گرفته می‌شوند.';

  @override
  String get diagnosticWritersideMarkdownTopicMissingTitle =>
      'موضوع Markdown در Writerside عنوان H1 یا عنوان فرانت‌متر ندارد.';

  @override
  String get diagnosticWritersideXmlTopicMissingTitle =>
      'موضوع XML عنوان ندارد.';

  @override
  String diagnosticWritersideTopicFileMissingTitle(String fileName) {
    return 'موضوع «⁨$fileName⁩» عنوان ندارد.';
  }

  @override
  String get diagnosticMarkdownFrontMatterMalformed =>
      'فرانت‌متر بسته نشده است.';

  @override
  String get diagnosticMarkdownRawHtmlUnsafe => 'عنصر HTML ناامن است.';

  @override
  String diagnosticMarkdownLinkUnresolvedTarget(String targetPath) {
    return 'هدف پیوند وجود ندارد: ⁨$targetPath⁩';
  }

  @override
  String diagnosticMarkdownLinkUnresolvedAnchor(String anchor) {
    return 'لنگر «⁨$anchor⁩» وجود ندارد.';
  }

  @override
  String diagnosticMarkdownImageMissingAlt(String destination) {
    return 'تصویر «⁨$destination⁩» متن جایگزین ندارد.';
  }

  @override
  String diagnosticMarkdownImageMissingFile(String destination) {
    return 'تصویر وجود ندارد: ⁨$destination⁩';
  }

  @override
  String diagnosticInvalidXml(String message) {
    return 'XML نامعتبر است: ⁨$message⁩';
  }

  @override
  String get diagnosticWritersideConfigInvalidRoot =>
      'ریشه writerside.cfg باید <ihp> باشد.';

  @override
  String get diagnosticWritersideConfigMissingSnippetsSrc =>
      'در اعلان snippets، ویژگی src وجود ندارد.';

  @override
  String get diagnosticWritersideConfigMissingInstanceGroupsSrc =>
      'در اعلان instance-groups، ویژگی src وجود ندارد.';

  @override
  String diagnosticWritersideConfigInvalidKeymapsMode(String mode) {
    return 'حالت keymaps پشتیبانی نمی‌شود: ⁨$mode⁩';
  }

  @override
  String get diagnosticWritersideConfigMissingInstanceSrc =>
      'در اعلان نمونه، ویژگی src وجود ندارد.';

  @override
  String get diagnosticWritersideConfigMissingInstance =>
      'writerside.cfg هیچ نمونه‌ای را ثبت نکرده است.';

  @override
  String get diagnosticWritersideTreeInvalidRoot =>
      'ریشهٔ .tree باید <instance-profile> باشد.';

  @override
  String get diagnosticWritersideTreeMissingId =>
      'نمایهٔ نمونه ویژگی id ندارد.';

  @override
  String diagnosticWritersideTreeIdMismatch(String id) {
    return 'نام بدون پسوند فایل درخت با شناسهٔ نمونه «⁨$id⁩» مطابقت ندارد.';
  }

  @override
  String get diagnosticWritersideTreeMissingStartPage =>
      'نمونهٔ غیرکتابخانه‌ای ویژگی start-page ندارد.';

  @override
  String diagnosticWritersideStartPageMissing(String startPage) {
    return 'صفحه شروع «⁨$startPage⁩» وجود ندارد.';
  }

  @override
  String diagnosticWritersideTreeDuplicateTopic(String topic) {
    return 'موضوع «⁨$topic⁩» بیش از یک بار در فهرست مطالب این نمونه ظاهر شده است.';
  }

  @override
  String get diagnosticWritersideVariableMalformedDeclaration =>
      'اعلان متغیر باید نام و مقدار داشته باشد.';

  @override
  String diagnosticWritersideVariableDuplicateName(String name) {
    return 'متغیر «⁨$name⁩» بیش از یک بار تعریف شده است.';
  }

  @override
  String get diagnosticWritersideCategoryMissingId =>
      'دسته‌بندی ویژگی id ندارد.';

  @override
  String diagnosticWritersideCategoryDuplicateId(String id) {
    return 'دسته‌بندی «⁨$id⁩» بیش از یک بار تعریف شده است.';
  }

  @override
  String diagnosticWritersideCategoryDuplicateOrder(String order) {
    return 'ترتیب دسته‌بندی «⁨$order⁩» بیش از یک بار تعریف شده است.';
  }

  @override
  String get diagnosticWritersideTopicInvalidRoot =>
      'ریشه .topic باید <topic> باشد.';

  @override
  String get diagnosticWritersideTopicMissingRootId =>
      'موضوع XML شناسهٔ ریشه ندارد.';

  @override
  String diagnosticWritersideTopicRootIdMismatch(String id, String expectedId) {
    return 'شناسه ریشه موضوع XML «⁨$id⁩» باید با نام فایل «⁨$expectedId⁩» مطابقت داشته باشد.';
  }

  @override
  String diagnosticWritersideTopicDuplicateElementId(String elementId) {
    return 'شناسهٔ عنصر «⁨$elementId⁩» بیش از یک بار ظاهر شده است.';
  }

  @override
  String get diagnosticWritersideTopicAnchorMissingHref =>
      '<a> ویژگی href ندارد.';

  @override
  String get diagnosticWritersideConfigMissing =>
      'حالت Writerside به writerside.cfg نیاز دارد.';

  @override
  String diagnosticWritersideConfigMissingBuildConfigDirectory(
    String relativePath,
  ) {
    return 'پوشهٔ پیکربندی ساختِ تنظیم‌شده وجود ندارد: ⁨$relativePath⁩';
  }

  @override
  String diagnosticWritersideConfigMissingApiSpecificationsDirectory(
    String relativePath,
  ) {
    return 'پوشهٔ مشخصات API تنظیم‌شده وجود ندارد: ⁨$relativePath⁩';
  }

  @override
  String diagnosticWritersideConfigMissingSnippetsDirectory(
    String relativePath,
  ) {
    return 'پوشهٔ snippets تنظیم‌شده وجود ندارد: ⁨$relativePath⁩';
  }

  @override
  String diagnosticWritersideConfigMissingVarsFile(String relativePath) {
    return 'فایل متغیرهای تنظیم‌شده وجود ندارد: ⁨$relativePath⁩';
  }

  @override
  String diagnosticWritersideConfigMissingCategoriesFile(String relativePath) {
    return 'فایل دسته‌بندی‌های تنظیم‌شده وجود ندارد: ⁨$relativePath⁩';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceGroupsFile(
    String relativePath,
  ) {
    return 'فایل گروه‌های نمونهٔ تنظیم‌شده وجود ندارد: ⁨$relativePath⁩';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceTree(String source) {
    return 'درخت نمونهٔ ثبت‌شده «⁨$source⁩» وجود ندارد.';
  }

  @override
  String diagnosticWritersideTopicReadFailed(String error) {
    return 'خواندن فایل موضوع ناموفق بود: ⁨$error⁩';
  }

  @override
  String diagnosticWritersideDefaultTopicsDirectoryMissing(
    String relativePath,
  ) {
    return 'پوشه پیش‌فرض موضوع‌ها وجود ندارد: ⁨$relativePath⁩';
  }

  @override
  String diagnosticWritersideTopicsDirectoryMissing(String relativePath) {
    return 'پوشه موضوع‌های تنظیم‌شده وجود ندارد: ⁨$relativePath⁩';
  }

  @override
  String diagnosticWritersideImagesDirectoryMissing(String relativePath) {
    return 'پوشه تصاویر تنظیم‌شده وجود ندارد: ⁨$relativePath⁩';
  }

  @override
  String diagnosticWritersideTopicDuplicateId(String id) {
    return 'شناسه عنصر «⁨$id⁩» بیش از یک بار ظاهر شده است.';
  }

  @override
  String diagnosticWritersideWebFileNameInvalid(
    String instanceId,
    String webFileName,
    String topic,
  ) {
    return 'نمونهٔ \"$instanceId\" نام فایل وب نامعتبر \"$webFileName\" را برای موضوع \"$topic\" منتشر می‌کند.';
  }

  @override
  String diagnosticWritersideWebFileNameCollision(
    String instanceId,
    String webFileName,
    String firstTopic,
    String secondTopic,
  ) {
    return 'نمونهٔ \"$instanceId\" هر دو موضوع \"$firstTopic\" و \"$secondTopic\" را با نام \"$webFileName\" منتشر می‌کند.';
  }

  @override
  String diagnosticWritersideTreeMissingTopic(String topic) {
    return 'فهرست مطالب به موضوع ناموجود «⁨$topic⁩» ارجاع می‌دهد.';
  }

  @override
  String diagnosticWritersideTreeInvalidHref(String href) {
    return 'href خارجی «⁨$href⁩» نامعتبر است.';
  }

  @override
  String diagnosticWritersideVariableUnresolved(String name) {
    return 'متغیر \"⁨%$name%⁩\" تعریف نشده است.';
  }

  @override
  String diagnosticWritersideTopicLinkUnresolved(String destination) {
    return 'پیوند موضوع «⁨$destination⁩» قابل حل نیست.';
  }

  @override
  String diagnosticWritersideAnchorUnresolved(
    String anchor,
    String targetName,
  ) {
    return 'لنگر «⁨$anchor⁩» در «⁨$targetName⁩» وجود ندارد.';
  }

  @override
  String get diagnosticWritersideIncludeMissingFrom =>
      '<include> دارای from نیست.';

  @override
  String diagnosticWritersideIncludeSourceMissing(String from) {
    return 'منبع include «⁨$from⁩» وجود ندارد.';
  }

  @override
  String diagnosticWritersideIncludeElementMissing(
    String elementId,
    String from,
  ) {
    return 'عنصر include «⁨$elementId⁩» در «⁨$from⁩» وجود ندارد.';
  }

  @override
  String diagnosticWritersideCategoryUnresolved(String ref) {
    return 'دسته‌بندی seealso «⁨$ref⁩» تعریف نشده است.';
  }

  @override
  String diagnosticWritersideTopicAmbiguousReference(String reference) {
    return 'ارجاع موضوع «⁨$reference⁩» مبهم است.';
  }

  @override
  String diagnosticUnknown(String code) {
    return 'پیام تشخیصی ناشناخته: ⁨$code⁩';
  }

  @override
  String get close => 'بستن';

  @override
  String get git => 'Git';

  @override
  String get gitDiff => 'تفاوت‌های Git';

  @override
  String get gitShowDiff => 'نمایش تفاوت‌ها';

  @override
  String gitDiffHunkRange(String oldRange, String newRange) {
    return 'قدیمی ⁨$oldRange⁩ ← جدید ⁨$newRange⁩';
  }

  @override
  String get gitDiffNoLines => 'بدون خط';

  @override
  String get gitUnavailableTitle => 'Git در دسترس نیست';

  @override
  String gitUnavailableMessage(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'other':
          'Git را نصب کنید یا BusyMark را برای استفاده از یک برنامهٔ اجرایی Git در دسترس پیکربندی کنید. ⁨$reason⁩',
    });
    return '$_temp0';
  }

  @override
  String get gitOperationsRequireTrust =>
      'عملیات Git به اعتماد به فضای کاری نیاز دارد.';

  @override
  String get gitManageBranches => 'مدیریت شاخه‌ها';

  @override
  String get gitTrustRequiredTitle =>
      'برای استفاده از Git به این فضای کاری اعتماد می‌کنید؟';

  @override
  String get gitTrustRequiredMessage =>
      'BusyMark می‌تواند بدون اعتماد، فراداده‌های محدودی از مخزن را بررسی کند. اعطای اعتماد عملیات Git را برای این مخزن فعال می‌کند که ممکن است هوک‌ها، فیلترها، ابزارهای اعتبارنامه و ابزارهای امضای پیکربندی‌شده را اجرا کنند.';

  @override
  String get gitTrustWorkspace => 'اعتماد به فضای کاری';

  @override
  String get gitNotRepositoryTitle => 'مخزن Git نیست';

  @override
  String get gitNotRepositoryMessage => 'این فضای کاری درون یک مخزن Git نیست.';

  @override
  String get gitInitializeRepository => 'راه‌اندازی مخزن';

  @override
  String get gitDetachedHead => 'HEAD جداشده';

  @override
  String gitDetachedHeadAt(String commit) {
    return 'HEAD در ⁨$commit⁩ جدا شده است';
  }

  @override
  String get gitNoUpstream => 'شاخهٔ بالادست وجود ندارد';

  @override
  String gitAheadCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString کامیت ارسال‌نشده',
      one: 'یک کامیت ارسال‌نشده',
    );
    return '$_temp0';
  }

  @override
  String gitBehindCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString کامیت برای دریافت',
      one: 'یک کامیت برای دریافت',
    );
    return '$_temp0';
  }

  @override
  String get gitClean => 'بدون تغییر';

  @override
  String get gitConflicts => 'تداخل‌ها';

  @override
  String get gitChanges => 'تغییرات';

  @override
  String get gitStaged => 'مرحله‌بندی‌شده';

  @override
  String get gitUnstaged => 'مرحله‌بندی‌نشده';

  @override
  String get gitHistory => 'تاریخچه';

  @override
  String get gitBranches => 'شاخه‌ها';

  @override
  String get gitActions => 'عملیات Git';

  @override
  String get gitPull => 'کشیدن';

  @override
  String get gitFetch => 'واکشی';

  @override
  String get gitPush => 'ارسال';

  @override
  String get gitCommit => 'کامیت';

  @override
  String get gitSelectForCommit => 'مرحله‌بندی فایل';

  @override
  String get gitRemoveFromCommit => 'خارج کردن فایل از مرحله‌بندی';

  @override
  String get gitDiscard => 'دور انداختن';

  @override
  String get gitOpenFile => 'باز کردن فایل';

  @override
  String get gitMarkResolved => 'علامت‌گذاری به‌عنوان حل‌شده';

  @override
  String get gitUntracked => 'فایل‌های رهگیری‌نشده';

  @override
  String get gitCommitMessage => 'پیام کامیت';

  @override
  String get gitCommitSelectedFiles => 'فایل‌های انتخاب‌شده';

  @override
  String get gitCommitNoSelectedFiles =>
      'پیش از کامیت، دست‌کم یک فایل را مرحله‌بندی کنید.';

  @override
  String gitStagedFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فایل مرحله‌بندی‌شده',
      one: '۱ فایل مرحله‌بندی‌شده',
    );
    return '$_temp0';
  }

  @override
  String get gitOutsideWorkspace => 'خارج از فضای کاری';

  @override
  String get gitCommitMessageRequired => 'پیام کامیت را وارد کنید.';

  @override
  String get gitCreateBranch => 'ایجاد شاخه';

  @override
  String get gitNewBranch => 'شاخهٔ جدید';

  @override
  String get gitBranchName => 'نام شاخه';

  @override
  String get gitSwitchBranch => 'تغییر';

  @override
  String get gitNoChanges => 'تغییری وجود ندارد';

  @override
  String get gitNoHistory => 'تاریخچه‌ای وجود ندارد';

  @override
  String get gitNoBranches => 'شاخه‌ای وجود ندارد';

  @override
  String get gitNoDiff => 'تفاوتی برای نمایش نیست';

  @override
  String get gitBinaryFile =>
      'فایل دودویی است. BusyMark وصله‌های دودویی را نمایش نمی‌دهد.';

  @override
  String gitBinaryFileInfo(int size) {
    return 'فایل دودویی ($size بایت). BusyMark وصله‌های دودویی را نمایش نمی‌دهد.';
  }

  @override
  String get gitUnsavedChangesBanner =>
      'تغییرات ذخیره‌نشدهٔ ویرایشگر تا زمان ذخیره‌شدن در نظر گرفته نمی‌شوند.';

  @override
  String get gitConfirmDiscardTitle => 'تغییرات Git دور انداخته شوند؟';

  @override
  String gitConfirmDiscardTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'تمام تغییرات مرحله‌بندی‌شده و مرحله‌نشده فایل‌های رهگیری‌شدهٔ انتخاب‌شده به HEAD بازگردانده می‌شود.',
      one:
          'تمام تغییرات مرحله‌بندی‌شده و مرحله‌نشده فایل رهگیری‌شدهٔ انتخاب‌شده به HEAD بازگردانده می‌شود.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardUntracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فایل‌های رهگیری‌نشدهٔ انتخابی حذف خواهند شد.',
      one: 'فایل رهگیری‌نشدهٔ انتخابی حذف خواهد شد.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardMixed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'فایل‌های انتخابی بر اساس وضعیت Git آن‌ها بازیابی یا حذف خواهند شد.',
      one: 'فایل انتخابی بر اساس وضعیت Git آن بازیابی یا حذف خواهد شد.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmSwitchBranchTitle(String branch) {
    return 'به ⁨$branch⁩ بروید؟';
  }

  @override
  String get gitConfirmSwitchBranchMessage =>
      'پس از تغییر شاخه توسط Git، BusyMark فضای کاری را دوباره از دیسک بارگیری می‌کند.';

  @override
  String get gitConfirmPushSetUpstreamTitle => 'شاخهٔ بالادست تنظیم شود؟';

  @override
  String gitConfirmPushSetUpstreamMessage(String branch) {
    return 'این شاخه بالادست ندارد. اگر دقیقاً یک مخزن راه دور پیکربندی شده باشد، BusyMark می‌تواند ⁨$branch⁩ را ارسال و آن را به‌عنوان بالادست تنظیم کند.';
  }

  @override
  String get gitProjectHistory => 'سابقه پروژه';

  @override
  String get gitFileHistory => 'سابقه فایل';

  @override
  String get gitFileHistoryRequiresOpenFile =>
      'تاریخچهٔ فایل به یک فایل Markdown باز نیاز دارد.';

  @override
  String get gitLoadMore => 'بارگیری بیشتر';

  @override
  String get gitChangesInCommit => 'تغییرات این ثبت';

  @override
  String get gitCompareWithCurrent => 'مقایسه با نسخهٔ فعلی';

  @override
  String get gitRestoreVersion => 'بازیابی این نسخه';

  @override
  String get gitConfirmRestoreTitle => 'این نسخهٔ فایل بازیابی شود؟';

  @override
  String get gitConfirmRestoreMessage =>
      'BusyMark فایل فعلی در درخت کاری را با نسخهٔ انتخاب‌شده از ثبت جایگزین می‌کند. فایل بازیابی‌شده مرحله‌بندی‌نشده باقی می‌ماند.';

  @override
  String get gitCommitActions => 'عملیات ثبت';

  @override
  String get gitResetCurrentBranchToHere => 'بازنشانی شاخهٔ فعلی به اینجا…';

  @override
  String gitResetCurrentBranchTitle(String branch, String commit) {
    return '⁨$branch⁩ روی ⁨$commit⁩ بازنشانی شود؟';
  }

  @override
  String gitResetCurrentBranchMessage(String branch, String commit) {
    return 'این کار شاخهٔ ⁨$branch⁩ را به ثبت ⁨$commit⁩ منتقل می‌کند. نحوهٔ به‌روزرسانی فهرست و درخت کاری توسط Git را انتخاب کنید.';
  }

  @override
  String get gitReset => 'بازنشانی';

  @override
  String get gitResetModeSoft => 'Soft';

  @override
  String get gitResetModeSoftDescription =>
      'فقط شاخه را جابه‌جا کنید. فهرست و درخت کاری بدون تغییر می‌مانند؛ تفاوت‌ها با ثبت انتخاب‌شده همچنان مرحله‌بندی‌شده خواهند بود.';

  @override
  String get gitResetModeMixed => 'Mixed';

  @override
  String get gitResetModeMixedDescription =>
      'شاخه را جابه‌جا و فهرست را بازنشانی کنید. درخت کاری بدون تغییر می‌ماند و تفاوت‌ها مرحله‌بندی‌نشده خواهند بود.';

  @override
  String get gitResetModeHard => 'Hard';

  @override
  String get gitResetModeHardDescription =>
      'شاخه را جابه‌جا و فهرست و درخت کاری را بازنشانی کنید. تغییرات فایل‌های رهگیری‌شده کنار گذاشته می‌شوند؛ فایل‌های رهگیری‌نشدهٔ مانع ممکن است حذف شوند.';

  @override
  String get gitResetModeKeep => 'Keep';

  @override
  String get gitResetModeKeepDescription =>
      'شاخه را جابه‌جا و فایل‌های رهگیری‌شده را بازنشانی کنید، اما تغییرات محلی را نگه دارید. اگر این تغییرات با بازنشانی تداخل داشته باشند، Git عملیات را متوقف می‌کند.';

  @override
  String gitAdditionsDeletions(int additions, int deletions) {
    final intl.NumberFormat additionsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String additionsString = additionsNumberFormat.format(additions);
    final intl.NumberFormat deletionsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String deletionsString = deletionsNumberFormat.format(deletions);

    return '⁨+$additionsString -$deletionsString⁩';
  }

  @override
  String get fileActions => 'عملیات فایل';

  @override
  String get actions => 'عملیات';

  @override
  String get gitStatusAdded => 'افزوده‌شده';

  @override
  String get gitStatusDeleted => 'حذف‌شده';

  @override
  String get gitStatusRenamed => 'تغییرنام‌یافته';

  @override
  String get gitStatusCopied => 'کپی‌شده';

  @override
  String get gitStatusUntracked => 'رهگیری‌نشده';

  @override
  String get gitStatusConflicted => 'دارای تداخل';

  @override
  String get gitStatusIgnored => 'نادیده‌گرفته‌شده';

  @override
  String get gitStatusTypeChanged => 'نوع تغییر کرده';

  @override
  String get gitStatusModified => 'تغییریافته';

  @override
  String get gitStatusUnknown => 'ناشناخته';

  @override
  String get gitErrorUnavailable => 'Git در دسترس نیست.';

  @override
  String get gitErrorNotRepository => 'این فضای کاری یک مخزن Git نیست.';

  @override
  String get gitErrorUnsafePath => 'BusyMark یک مسیر ناامن Git را مسدود کرد.';

  @override
  String get gitErrorInvalidBranchName => 'یک نام معتبر برای شاخه وارد کنید.';

  @override
  String get gitErrorNoRemote => 'هیچ مخزن راه دور Git پیکربندی نشده است.';

  @override
  String get gitErrorNoUpstream => 'هیچ شاخهٔ بالادستی پیکربندی نشده است.';

  @override
  String get gitErrorMultipleRemotes =>
      'چند مخزن راه دور پیکربندی شده است. یک بالادست را خارج از این نسخهٔ BusyMark انتخاب کنید.';

  @override
  String get gitErrorDirtyWorkspace =>
      'پیش از تغییر شاخه، تغییرات ویرایشگر BusyMark را ذخیره کنید یا دور بیندازید.';

  @override
  String get gitErrorResetDirtyWorkspace =>
      'پیش از بازنشانی شاخهٔ فعلی، تغییرات ویرایشگر BusyMark را ذخیره یا کنار بگذارید.';

  @override
  String get gitErrorRestoreStagedFile =>
      'پیش از بازیابی نسخهٔ پیشین، فایل را از حالت مرحله‌بندی خارج کنید.';

  @override
  String get gitErrorResetDetachedHead => 'پیش از بازنشانی، به یک شاخه بروید.';

  @override
  String get gitErrorDiverged =>
      'شاخه واگرا شده است. مشکل را با ادغام یا بازپایه‌گذاری در خارج از این نسخهٔ BusyMark حل کنید.';

  @override
  String get gitErrorAuthorIdentity =>
      'Git پیش از ثبت تغییر به نام و نشانی ایمیل نویسنده نیاز دارد.';

  @override
  String get gitAuthorIdentityTitle => 'هویت نویسندهٔ Git';

  @override
  String get gitAuthorIdentityMessage =>
      'هویتی را وارد کنید که Git باید در ثبت‌ها ذخیره کند. BusyMark آن را ذخیره می‌کند و این ثبت را دوباره انجام می‌دهد.';

  @override
  String get gitAuthorName => 'نام';

  @override
  String get gitAuthorEmail => 'ایمیل';

  @override
  String get gitAuthorIdentityGlobal => 'استفاده برای همهٔ مخزن‌ها';

  @override
  String get gitAuthorIdentityGlobalDescription =>
      'در نصب Snap، این تنظیم برای مخزن‌های بازشده در BusyMark اعمال می‌شود.';

  @override
  String get gitSaveIdentityAndCommit => 'ذخیره و ثبت تغییر';

  @override
  String get gitErrorAuthentication => 'احراز هویت Git ناموفق بود.';

  @override
  String get gitErrorNetwork => 'عملیات شبکهٔ Git ناموفق بود.';

  @override
  String get gitErrorConflict => 'Git تداخل‌های حل‌نشده گزارش کرد.';

  @override
  String get gitErrorCommandFailed => 'فرمان Git ناموفق بود.';

  @override
  String get syntaxReference => 'راهنمای نحو';

  @override
  String get syntaxReferenceMarkdownBlocks => 'بلوک‌های Markdown';

  @override
  String get syntaxReferenceMarkdownBlocksDescription =>
      'ساختارهای بلوکی پشتیبانی‌شده در متن Markdown و پیش‌نمایش.';

  @override
  String get syntaxReferenceInlineFormatting => 'Markdown درون‌خطی';

  @override
  String get syntaxReferenceInlineFormattingDescription =>
      'قالب‌بندی درون پاراگراف‌ها، موارد فهرست و سلول‌های جدول.';

  @override
  String get syntaxReferenceRawHtmlBlocks => 'بلوک‌های HTML خام';

  @override
  String get syntaxReferenceRawHtmlBlocksDescription =>
      'تگ‌های بلوکی HTML امن که با ویجت‌های پیش‌نمایش BusyMark نمایش داده می‌شوند.';

  @override
  String get syntaxReferenceRawHtmlInline => 'تگ‌های HTML درون‌خطی';

  @override
  String get syntaxReferenceRawHtmlInlineDescription =>
      'تگ‌های HTML درون‌خطی امن بدون نمایش خود تگ‌ها رندر می‌شوند.';

  @override
  String get syntaxReferenceHeadings => 'عنوان‌ها';

  @override
  String get syntaxReferenceParagraphs => 'پاراگراف‌ها';

  @override
  String get syntaxReferenceLists => 'فهرست‌ها';

  @override
  String get syntaxReferenceHtmlContainers => 'کانتینرها';

  @override
  String get syntaxReferenceHtmlTextBlocks => 'بلوک‌های متن';

  @override
  String get syntaxReferenceHtmlFigures => 'شکل‌ها و تصاویر';

  @override
  String get syntaxReferenceHtmlPreformatted => 'کد پیش‌قالب‌بندی‌شده';

  @override
  String get syntaxReferenceHtmlDisclosure => 'بلوک‌های بازشونده';

  @override
  String get syntaxReferenceHtmlDescriptionLists => 'فهرست‌های توصیفی';

  @override
  String get syntaxReferenceHtmlFormattingTags => 'تگ‌های قالب‌بندی';

  @override
  String get syntaxReferenceHtmlInlineCodeTags => 'تگ‌های کد درون‌خطی';

  @override
  String get syntaxReferenceHtmlNeutralInlineTags => 'تگ‌های متنی معنایی';

  @override
  String get syntaxReferenceSanitizedPreviewDescription =>
      'HTML مجاز به بلوک‌های پیش‌نمایش BusyMark تبدیل می‌شود، نه اینکه در مرورگر رندر شود.';

  @override
  String get syntaxReferenceSourcePreservedDescription =>
      'HTML خام ویرایش‌نشده دقیقاً به‌عنوان متن منبع ذخیره می‌شود.';

  @override
  String get syntaxReferenceMarkdownInsideHtmlDescription =>
      'نشانه‌های Markdown داخل HTML خام به‌صورت متن واقعی نمایش داده می‌شوند.';

  @override
  String get syntaxReferenceBlockedContentDescription =>
      'اسکریپت‌ها، استایل‌ها، فریم‌ها، فرم‌ها، SVG، MathML، رویدادها و ویژگی‌های ناامن مسدود می‌شوند.';

  @override
  String get syntaxReferenceSafeUrlsDescription =>
      'پیوندها http، https، mailto، tel، URLهای نسبی و قطعه‌ها را می‌پذیرند؛ طرح‌های ناامن مسدود می‌شوند.';

  @override
  String get syntaxReferenceCategory => 'دسته‌بندی';

  @override
  String get syntaxReferenceCategoryHtml => 'HTML';

  @override
  String get syntaxReferenceCategoryDiagramsAndApi => 'نمودارها و API';

  @override
  String get syntaxReferenceCategoryMathematics => 'ریاضیات';

  @override
  String get syntaxReferenceExample => 'نمونه';

  @override
  String get syntaxReferenceIdentifiers => 'شناسه‌ها و نام‌های مستعار';

  @override
  String get syntaxReferenceScope => 'دامنه';

  @override
  String get syntaxReferenceLimitation => 'محدودیت BusyMark';

  @override
  String get syntaxReferenceOfficialDocumentation => 'مستندات رسمی';

  @override
  String get syntaxReferenceScopeWritersideMarkdown =>
      'فقط Markdown در Writerside';

  @override
  String get syntaxReferenceScopeWritersideMarkdownAndXml =>
      'فقط Markdown و XML در Writerside';

  @override
  String get syntaxReferenceMarkdownDescription =>
      'شکل‌های اصلی Markdown که BusyMark می‌تواند بنویسد و پیش‌نمایش کند.';

  @override
  String get syntaxReferenceParagraphExample => 'یک بند متنی.';

  @override
  String get syntaxReferenceTableLimitation =>
      'جدول‌ها از نحو خط عمودی GitHub Flavored Markdown استفاده می‌کنند.';

  @override
  String get syntaxReferenceHardBreakIdentifiers =>
      'دو فاصله در پایان خط، \\, <br>';

  @override
  String get syntaxReferenceHtmlDescription =>
      'BusyMark زیرمجموعه‌ای محدود و امن از HTML خام را در منبع Markdown می‌پذیرد.';

  @override
  String get syntaxReferenceDiagramsDescription =>
      'بلوک‌های حصاردار Mermaid، PlantUML، D2 و OpenAPI در منبع Markdown کار می‌کنند. شناسه‌های حصار به بزرگی و کوچکی حروف حساس نیستند و BusyMark املای اصلی را نگه می‌دارد.';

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
      'از محتوای YAML یا JSON حصاردار استفاده کنید. BusyMark هر سند کامل YAML یا JSON را مرجع OpenAPI در نظر نمی‌گیرد.';

  @override
  String get syntaxReferenceSemanticDiagramBlocks =>
      'بلوک‌های کد معنایی نمودار';

  @override
  String get syntaxReferenceSemanticDiagramLimitation =>
      'شکل‌های معنایی code-block و src از Mermaid، PlantUML و D2 پشتیبانی می‌کنند، نه OpenAPI، و فقط در پروژه‌های Writerside کار می‌کنند.';

  @override
  String get syntaxReferenceReferencedDiagramSource => 'منبع ارجاع‌شدهٔ نمودار';

  @override
  String get syntaxReferenceReferencedDiagramLimitation =>
      'مسیرها باید نسبی باشند و درون پروژهٔ بازشدهٔ Writerside بمانند؛ شکل حصار همراه src فقط ویژهٔ Markdown در Writerside است.';

  @override
  String get syntaxReferenceMathematicsDescription =>
      'BusyMark از عبارت‌های TeX پشتیبانی می‌کند، نه اسناد کامل TeX یا LaTeX.';

  @override
  String get syntaxReferenceInlineMath => 'ریاضی درون‌خطی';

  @override
  String get syntaxReferenceGithubMath => 'ریاضی GitHub با دلار و بک‌تیک';

  @override
  String get syntaxReferenceDisplayMath => 'ریاضی نمایشی';

  @override
  String get syntaxReferenceMathFence => 'حصار math';

  @override
  String get syntaxReferenceTexFence => 'حصار tex';

  @override
  String get syntaxReferenceMathDelimitersLimitation =>
      'BusyMark، ⁨\\(...\\)⁩ یا ⁨\\[...\\]⁩ را جداکنندهٔ ریاضی Markdown نمی‌شناسد.';

  @override
  String get syntaxReferenceTexFenceLimitation =>
      'بیرون از حالت Writerside، حصار tex یک بلوک کد معمولی باقی می‌ماند.';

  @override
  String get syntaxReferenceWritersideMathElement => 'عنصر math در Writerside';

  @override
  String get syntaxReferenceWritersideMathElementLimitation =>
      'عنصر math نحو معنایی Writerside است، نه HTML MathML خام مجاز.';

  @override
  String get syntaxReferenceSemanticTexBlock => 'بلوک کد معنایی TeX';

  @override
  String get syntaxReferenceWritersideDescription =>
      'این افزونه‌های مشخص فقط در پروژه‌های بازشدهٔ Writerside تفسیر می‌شوند.';

  @override
  String get syntaxReferenceAdmonitionBlockquote => 'نقل‌قول بلوکی هشدار';

  @override
  String get syntaxReferenceAdmonitionLimitation =>
      'نقل‌قول بلوکی ساده در Markdown درون Writerside یک نکته است؛ در Markdown معمولی همان نقل‌قول عادی می‌ماند.';

  @override
  String get syntaxReferenceSemanticAdmonitions => 'هشدارهای معنایی';

  @override
  String get syntaxReferenceSemanticMarkupLimitation =>
      'Markdown معمولی این عناصر معنایی Writerside را تفسیر نمی‌کند.';

  @override
  String get syntaxReferenceCollapsibleHeading => 'عنوان جمع‌شونده';

  @override
  String get syntaxReferenceCollapsibleCode => 'حصار کد جمع‌شونده';

  @override
  String get syntaxReferenceSemanticCollapsibles => 'محتوای معنایی جمع‌شونده';

  @override
  String get syntaxReferenceSemanticCollapsiblesLimitation =>
      'BusyMark شکل‌های جمع‌شوندهٔ chapter، procedure، code-block و فهرست تعریف را پشتیبانی می‌کند، نه همهٔ فهرست Writerside را.';

  @override
  String get syntaxReferenceSemanticCodeBlocks =>
      'بلوک‌های کد معنایی برای ریاضی و نمودارها';

  @override
  String get syntaxReferenceVideo => 'ویدیوی Writerside';

  @override
  String get syntaxReferenceVideoLimitation =>
      'ویدیوی محلی از تصویر محلی preview-src استفاده می‌کند؛ منابع میزبانی‌شده باید نشانی HTTPS پشتیبانی‌شدهٔ YouTube یا Vimeo باشند.';

  @override
  String get exportAsPdf => 'خروجی به‌صورت PDF';

  @override
  String get pdfExportDescription =>
      'چیدمان صفحه را برای یک PDF حرفه‌ای و مستقل انتخاب کنید.';

  @override
  String get pdfRemoteImagesNote =>
      'تصاویر راه‌دور هنگام خروجی دانلود نمی‌شوند. تصاویر محلی در صورت دسترس بودن افزوده می‌شوند.';

  @override
  String get pdfPageSize => 'اندازه صفحه';

  @override
  String get pdfPageSizeA4 => 'A4';

  @override
  String get pdfPageSizeLetter => 'Letter (نامه)';

  @override
  String get pdfOrientation => 'جهت';

  @override
  String get pdfPortrait => 'عمودی';

  @override
  String get pdfLandscape => 'افقی';

  @override
  String get pdfMargins => 'حاشیه‌ها';

  @override
  String get pdfMarginNarrow => 'باریک';

  @override
  String get pdfMarginNormal => 'عادی';

  @override
  String get pdfMarginWide => 'پهن';

  @override
  String get pdfIncludePageNumbers => 'افزودن شماره صفحه';

  @override
  String get export => 'خروجی';

  @override
  String get exportFormat => 'قالب خروجی';

  @override
  String get exportingPdf => 'در حال تهیه PDF…';

  @override
  String get fileTypePdf => 'سند PDF';

  @override
  String pdfExported(String fileName) {
    return '$fileName صادر شد.';
  }

  @override
  String pdfExportedWithWarnings(String fileName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count هشدار',
      one: '1 هشدار',
    );
    return '$fileName با $_temp0 صادر شد.';
  }

  @override
  String get pdfExportUnavailable =>
      'مؤلفه خروجی PDF موجود نیست. BusyMark را دوباره نصب و تلاش کنید.';

  @override
  String get pdfExportTimedOut => 'خروجی PDF بیش از حد طول کشید و متوقف شد.';

  @override
  String get pdfExportFailed => 'BusyMark نتوانست این سند را به PDF تبدیل کند.';

  @override
  String get visualizationRendering => 'در حال رندر…';

  @override
  String get visualizationStale => 'نمایش آخرین رندر معتبر';

  @override
  String get visualizationShowSource => 'نمایش منبع';

  @override
  String get visualizationShowRender => 'نمایش رندر';

  @override
  String get visualizationFitWidth => 'تطبیق با عرض';

  @override
  String get visualizationSaveImage => 'ذخیره تصویر';

  @override
  String get visualizationCopyImage => 'کپی تصویر';

  @override
  String get visualizationImageCopied => 'تصویر کپی شد';

  @override
  String get visualizationOpenApiReference => 'باز کردن مرجع API';

  @override
  String get visualizationValid => 'معتبر';

  @override
  String get visualizationInvalid => 'نامعتبر';

  @override
  String get visualizationServers => 'سرورها';

  @override
  String get visualizationPaths => 'مسیرها';

  @override
  String get visualizationOperations => 'عملیات‌ها';

  @override
  String get visualizationTags => 'برچسب‌ها';

  @override
  String get visualizationNoOperations => 'عملیات منطبقی وجود ندارد';

  @override
  String get visualizationSearchOperations => 'جستجوی عملیات';

  @override
  String get visualizationRenderFailed => 'این تصویرسازی رندر نشد.';

  @override
  String get visualizationRetry => 'تلاش دوباره';

  @override
  String visualizationSaved(String fileName) {
    return '$fileName ذخیره شد';
  }

  @override
  String get shortcutExportPdfDescription =>
      'سند فعال یا ماژول Writerside را به PDF صادر کنید.';

  @override
  String get instances => 'نمونه‌ها';

  @override
  String get newInstance => 'نمونهٔ جدید';

  @override
  String get newTocLibrary => 'کتابخانهٔ جدید فهرست مطالب';

  @override
  String get editInstance => 'ویرایش نمونه';

  @override
  String get openTocFile => 'باز کردن پروندهٔ فهرست مطالب';

  @override
  String get createInstance => 'ایجاد نمونه';

  @override
  String get createTocLibrary => 'ایجاد کتابخانهٔ فهرست مطالب';

  @override
  String get instanceContent => 'محتوا';

  @override
  String get instanceContentSource => 'ایجاد از';

  @override
  String get emptyInstance => 'نمونهٔ خالی';

  @override
  String get markdownFiles => 'فایل‌های محلی Markdown';

  @override
  String get chooseMarkdownFolder => 'انتخاب پوشهٔ Markdown';

  @override
  String get errorWritersideInstanceImportSourceRequired =>
      'پوشه‌ای حاوی فایل‌های Markdown انتخاب کنید.';

  @override
  String get instanceAppearance => 'ظاهر';

  @override
  String get instanceColor => 'رنگ نماد';

  @override
  String get instanceVersion => 'نسخه';

  @override
  String instanceVersionInherited(String version) {
    return 'وقتی این فیلد خالی باشد، نسخهٔ پروژه ⁨$version⁩ است.';
  }

  @override
  String get instanceWebPath => 'مسیر وب';

  @override
  String get instanceStatus => 'وضعیت';

  @override
  String get instanceStatusRelease => 'انتشار نهایی';

  @override
  String get instanceStatusEap => 'دسترسی زودهنگام';

  @override
  String get instanceStatusDeprecated => 'منسوخ';

  @override
  String get allowSearchEngineIndexing =>
      'اجازهٔ نمایه‌سازی به موتورهای جست‌وجو';

  @override
  String get allowSearchEngineIndexingDescription =>
      'به موتورهای جست‌وجوی خارجی اجازه دهید این خروجی را نمایه کنند.';

  @override
  String get offlineArtifact => 'بستهٔ آفلاین';

  @override
  String get offlineArtifactDescription =>
      'منابع را بسته‌بندی کنید تا مستندات ساخته‌شده خودکفا باشند.';

  @override
  String get instanceOutputSettings => 'تنظیمات خروجی';

  @override
  String get markdownImportSource => 'منبع Markdown';

  @override
  String get markdownImportFiles => 'فایل‌های Markdown';

  @override
  String get selectNone => 'لغو انتخاب همه';

  @override
  String markdownFilesFound(int count) {
    return '⁨$count⁩ فایل Markdown پیدا شد';
  }

  @override
  String get noMarkdownFilesFound => 'هیچ فایل Markdown در این پوشه پیدا نشد.';

  @override
  String get copyReferencedMedia => 'کپی رسانه‌های ارجاع‌شده';

  @override
  String get copyReferencedMediaDescription =>
      'تصویرها و ویدیوهای محلی ارجاع‌شده در فایل‌های انتخابی را با حفظ مسیرهای نسبی کپی کنید.';

  @override
  String get instanceIdRenameWarningTitle => 'شناسهٔ نمونه تغییر نام کند؟';

  @override
  String instanceIdRenameWarning(String oldId, String newId) {
    return 'BusyMark نام فایل ⁨.tree⁩ را تغییر می‌دهد و ارجاع‌های پروژهٔ Writerside را از «⁨$oldId⁩» به «⁨$newId⁩» به‌روزرسانی می‌کند. اسکریپت‌های انتشار تغییر نمی‌کنند و باید جداگانه به‌روزرسانی شوند.';
  }

  @override
  String get renameAndUpdateReferences => 'تغییر نام و به‌روزرسانی ارجاع‌ها';

  @override
  String get tocLibraryDescription =>
      'کتابخانهٔ فهرست مطالب بخش‌های قابل استفادهٔ مجدد را نگه می‌دارد و خروجی مستقلی تولید نمی‌کند.';

  @override
  String get defaultTocLibraryName => 'فهرست مطالب مشترک';

  @override
  String get instanceColorAutomatic => 'خودکار';

  @override
  String get instanceColorBlue => 'آبی';

  @override
  String get instanceColorGreen => 'سبز';

  @override
  String get instanceColorOrange => 'نارنجی';

  @override
  String get instanceColorPurple => 'بنفش';

  @override
  String get instanceColorRed => 'قرمز';

  @override
  String get instanceColorTeal => 'سبزآبی';

  @override
  String get instanceColorYellow => 'زرد';

  @override
  String get errorWritersideInstanceNameRequired => 'نام نمونه را وارد کنید.';

  @override
  String errorWritersideInstanceIdExists(String id) {
    return 'نمونه‌ای با شناسهٔ «⁨$id⁩» از قبل وجود دارد.';
  }

  @override
  String errorWritersideInstanceTreeExists(String path) {
    return 'درخت نمونه از قبل وجود دارد: ⁨$path⁩';
  }

  @override
  String errorWritersideInstanceImportSourceMissing(String path) {
    return 'پوشهٔ منبع Markdown وجود ندارد: ⁨$path⁩';
  }

  @override
  String get errorWritersideInstanceImportSelectionRequired =>
      'دست‌کم یک فایل Markdown برای وارد کردن انتخاب کنید.';

  @override
  String errorWritersideInstanceImportFileInvalid(String path) {
    return 'این یک فایل Markdown خواندنی درون منبع انتخاب‌شده نیست: ⁨$path⁩';
  }

  @override
  String errorWritersideInstanceImportTargetExists(String path) {
    return 'وارد کردن، فایل موجود پروژه را بازنویسی می‌کند: ⁨$path⁩';
  }

  @override
  String get errorWritersideInstanceFilesChanged =>
      'فایل‌های نمونه روی دیسک تغییر کرده‌اند. آن‌ها را بررسی و دوباره تلاش کنید.';

  @override
  String errorWritersideInstanceRollbackFailed(String paths) {
    return 'BusyMark نتوانست تغییر نمونه را کاملاً برگرداند. پیش از ادامه این فایل‌ها را بررسی کنید: ⁨$paths⁩';
  }

  @override
  String get errorWritersideInstanceLibraryImport =>
      'کتابخانهٔ فهرست مطالب نمی‌تواند موضوع‌های Markdown را وارد کند.';

  @override
  String get errorWritersideInstanceWebPathInvalid =>
      'مسیر وب باید یک خط باشد.';

  @override
  String get errorWritersideInstanceConfigurationInvalid =>
      'پیکربندی نمونهٔ Writerside نامعتبر است. عیب‌یابی‌های آن را اصلاح و دوباره تلاش کنید.';

  @override
  String get errorWritersideInstanceTemporaryFile =>
      'BusyMark نتوانست تغییرات نمونه را با ایمنی آماده کند.';

  @override
  String diagnosticWritersideTreeInvalidStatus(String status) {
    return 'وضعیت نمونهٔ «⁨$status⁩» ناشناخته است. از ⁨release⁩، ⁨eap⁩ یا ⁨deprecated⁩ استفاده کنید.';
  }

  @override
  String diagnosticWritersideDuplicateInstanceId(String id) {
    return 'شناسهٔ نمونهٔ «⁨$id⁩» در بیش از یک فایل درخت استفاده شده است.';
  }

  @override
  String get diagnosticWritersideBuildProfilesInvalidRoot =>
      'عنصر ریشهٔ ⁨buildprofiles.xml⁩ باید ⁨<buildprofiles>⁩ باشد.';

  @override
  String diagnosticWritersideBuildProfilesInvalidBoolean(
    String name,
    String value,
  ) {
    return 'مقدار ⁨$name⁩ یعنی «⁨$value⁩» باید ⁨true⁩ یا ⁨false⁩ باشد.';
  }

  @override
  String get diagnosticWritersideBuildProfileMissingInstance =>
      'عنصر ⁨<build-profile>⁩ باید شناسهٔ نمونه را مشخص کند.';

  @override
  String get diagnosticWritersideTreeInvalidInclude =>
      'عنصر ⁨<include>⁩ درخت باید هر دو مقدار ⁨from⁩ و ⁨element-id⁩ را مشخص کند.';

  @override
  String get diagnosticWritersideTreeMissingSnippetId =>
      'عنصر ⁨<snippet>⁩ درخت باید ⁨id⁩ را مشخص کند.';

  @override
  String get diagnosticWritersideTreeInvalidCrossInstanceReference =>
      'ارجاع میان‌نمونه‌ای فهرست مطالب باید هر دو مقدار ⁨ref⁩ و ⁨in⁩ را مشخص کند.';

  @override
  String get diagnosticWritersideTreeConflictingTargets =>
      'یک عنصر فهرست مطالب نمی‌تواند بیش از یک موضوع، ارجاع، پیوند یا تغییرمسیر را هدف قرار دهد.';

  @override
  String diagnosticWritersideTreeDuplicateElementId(String id) {
    return 'شناسهٔ عنصر درخت «⁨$id⁩» بیش از یک بار تعریف شده است.';
  }

  @override
  String get diagnosticWritersideInstanceGroupsInvalidRoot =>
      'عنصر ریشهٔ فایل گروه‌های نمونه باید ⁨<instance-groups>⁩ باشد.';

  @override
  String get diagnosticWritersideInstanceGroupInvalid =>
      'گروه نمونه باید یک شناسهٔ غیرخالی و فهرست نمونه‌ها را مشخص کند.';

  @override
  String diagnosticWritersideInstanceGroupDuplicateId(String id) {
    return 'شناسهٔ گروه نمونهٔ «⁨$id⁩» بیش از یک بار تعریف شده است.';
  }

  @override
  String diagnosticWritersideExternalTreeInclude(
    String source,
    String id,
    String origin,
  ) {
    return 'گنجاندن فهرست مطالب «⁨$source#$id⁩» به پیمانهٔ خارجی «⁨$origin⁩» تعلق دارد و در این فضای کاری قابل گسترش نیست.';
  }

  @override
  String diagnosticWritersideTreeIncludeElementMissing(
    String source,
    String id,
  ) {
    return 'عنصر درخت «⁨$id⁩» در درخت ثبت‌شدهٔ «⁨$source⁩» وجود ندارد.';
  }

  @override
  String diagnosticWritersideTreeCircularInclude(String source, String id) {
    return 'گنجاندن درخت «⁨$source#$id⁩» یک چرخه ایجاد می‌کند.';
  }

  @override
  String diagnosticWritersideUnknownInstanceGroup(String group) {
    return 'شرط نمونه به گروه ناشناختهٔ «⁨@$group⁩» ارجاع می‌دهد.';
  }

  @override
  String diagnosticWritersideReferenceInstanceMissing(String instance) {
    return 'ارجاع میان‌نمونه‌ای، نمونهٔ ناشناختهٔ «⁨$instance⁩» را هدف قرار می‌دهد.';
  }

  @override
  String diagnosticWritersideReferenceTopicMissing(
    String topic,
    String instance,
  ) {
    return 'موضوع «⁨$topic⁩» در نمونهٔ ارجاع‌شدهٔ «⁨$instance⁩» نیست.';
  }

  @override
  String get download => 'بارگیری';

  @override
  String get exportWritersideAsPdf => 'صدور Writerside به‌صورت PDF';

  @override
  String get writersidePdfContent => 'محتوای صدور';

  @override
  String get writersidePdfPage => 'صفحه';

  @override
  String get exportingWritersidePdf => 'در حال صدور PDF از Writerside…';

  @override
  String get ai => 'هوش مصنوعی';

  @override
  String get aiLocalOllama => 'Ollama محلی';

  @override
  String get aiDisabled => 'غیرفعال';

  @override
  String get aiExplicitEditingDescription =>
      'ویرایش با هوش مصنوعی فقط با اقدام صریح آغاز می‌شود. BusyMark تنها زمینهٔ نمایش‌داده‌شده را برای ارائه‌دهندهٔ انتخابی می‌فرستد و هیچ پیشنهادی را بدون بازبینی اعمال نمی‌کند.';

  @override
  String get aiProvider => 'ارائه‌دهندهٔ هوش مصنوعی';

  @override
  String get aiDefaultProvider => 'ارائه‌دهندهٔ پیش‌فرض';

  @override
  String get aiConfigureProvider => 'پیکربندی ارائه‌دهنده';

  @override
  String get aiChooseProvider => 'انتخاب ارائه‌دهندهٔ هوش مصنوعی';

  @override
  String get aiOllamaEndpoint => 'نقطهٔ پایانی Ollama';

  @override
  String get aiOllamaModel => 'مدل Ollama';

  @override
  String get aiTestConnection => 'آزمایش اتصال';

  @override
  String get aiTestingConnection => 'در حال آزمایش…';

  @override
  String aiConnectionReady(int count) {
    return 'متصل شد. ⁨$count⁩ مدل نصب‌شده پیدا شد.';
  }

  @override
  String get aiNoModels => 'هیچ مدلی انتخاب نشده است.';

  @override
  String get aiConnectionFailed =>
      'BusyMark نتوانست تولید متن با هوش مصنوعی را تأیید کند.';

  @override
  String get aiConfigureFirst =>
      'ابتدا یک ارائه‌دهندهٔ هوش مصنوعی را فعال و مدلی را در تنظیمات ← هوش مصنوعی تأیید کنید.';

  @override
  String get aiEditWithAi => 'ویرایش با هوش مصنوعی';

  @override
  String get aiRefineWithAi => 'بهبود با هوش مصنوعی';

  @override
  String get aiInstruction => 'دستور';

  @override
  String get aiChangeTarget => 'محتوا برای تغییر';

  @override
  String get aiSharedContext => 'زمینهٔ اشتراک‌گذاری';

  @override
  String get aiTargetSelection => 'محتوای انتخاب‌شده';

  @override
  String get aiTargetInsertAfterBlock => 'درج پس از بلوک فعلی';

  @override
  String get aiTargetCurrentBlock => 'بلوک فعلی';

  @override
  String get aiTargetCurrentSection => 'بخش فعلی';

  @override
  String get aiTargetCompleteDocument => 'کل سند';

  @override
  String get aiContextNone => 'بدون زمینه از سند';

  @override
  String get aiContextSelection => 'محتوای انتخاب‌شده';

  @override
  String get aiContextCurrentBlock => 'بلوک فعلی';

  @override
  String get aiContextCurrentSection => 'بخش فعلی';

  @override
  String get aiContextCompleteDocument => 'کل سند';

  @override
  String get aiGenerating => 'در حال تولید پیشنهاد…';

  @override
  String get aiProposal => 'پیشنهاد هوش مصنوعی';

  @override
  String get aiGenerateProposal => 'ایجاد پیشنهاد';

  @override
  String aiContextDisclosure(int count) {
    return 'ارائه‌دهندهٔ انتخابی ⁨$count⁩ نویسه از زمینهٔ نمایش‌داده‌شده دریافت می‌کند.';
  }

  @override
  String get aiOriginal => 'متن اصلی';

  @override
  String get aiSuggested => 'متن پیشنهادی';

  @override
  String get aiApplyProposal => 'اعمال پیشنهاد';

  @override
  String aiTokenUsage(int input, int output) {
    return '⁨$input⁩ توکن ورودی · ⁨$output⁩ توکن خروجی';
  }

  @override
  String get aiStaleProposal =>
      'سند هنگام تولید این پیشنهاد تغییر کرد. کنش را دوباره اجرا کنید.';

  @override
  String get gitAiStagedChangesChanged =>
      'تغییرات مرحله‌بندی‌شده هنگام تولید این پیام کامیت تغییر کرد. کنش را دوباره اجرا کنید.';

  @override
  String get aiViewContext => 'نمایش بافت ارسال‌شده';

  @override
  String get aiReviewExactContent => 'بازبینی محتوای دقیق';

  @override
  String get aiContentToChange => 'محتوایی که تغییر می‌کند';

  @override
  String get aiContentSentToAi => 'محتوای ارسال‌شده به هوش مصنوعی';

  @override
  String get aiApiKey => 'کلید API';

  @override
  String get aiApiKeyEnterHint => 'کلید API ارائه‌دهنده را وارد کنید';

  @override
  String get aiReplaceApiKey => 'جایگزینی کلید API';

  @override
  String get aiSaveApiKey => 'افزودن کلید API';

  @override
  String get aiRemoveApiKey => 'حذف کلید API';

  @override
  String get aiCredentialSaved =>
      'کلید API در مخزن اعتبارنامهٔ سیستم ذخیره شد.';

  @override
  String get aiCredentialRemoved => 'کلید API ذخیره‌شده حذف شد.';

  @override
  String get aiModelRouting => 'انتخاب مدل';

  @override
  String get aiAutomaticRouting => 'خودکار بر اساس کار';

  @override
  String get aiFixedModelRouting => 'استفاده از مدل انتخابی';

  @override
  String get aiPreferredModel => 'مدل ترجیحی';

  @override
  String get aiModel => 'مدل';

  @override
  String aiUsageThisMonth(int requests, int input, int output) {
    return '⁨$requests⁩ درخواست · ⁨$input⁩ توکن ورودی · ⁨$output⁩ توکن خروجی';
  }

  @override
  String aiCloudConsentTitle(String provider) {
    return 'محتوا برای ⁨$provider⁩ ارسال شود؟';
  }

  @override
  String aiCloudConsentEnable(String provider) {
    return 'فعال‌کردن ⁨$provider⁩';
  }

  @override
  String get aiCloudConsentMessage =>
      'فقط محتوای نمایش‌داده‌شده در هر کادر بازبینی هوش مصنوعی ارسال می‌شود. درخواست‌ها بدون حالت هستند، پیشنهادها نیاز به بازبینی دارند و کلید API در مخزن اعتبارنامهٔ سیستم Linux ذخیره می‌شود.';

  @override
  String aiCloudConsentRequired(String provider) {
    return 'ابتدا اشتراک‌گذاری داده با ⁨$provider⁩ را در تنظیمات ← هوش مصنوعی تأیید کنید.';
  }

  @override
  String aiGenerationVerified(String model, int count) {
    return 'تولید با ⁨$model⁩ تأیید شد. ⁨$count⁩ مدل سازگار در دسترس است.';
  }

  @override
  String get aiColdStartObserved => 'راه‌اندازی سرد مدل محلی شناسایی شد.';

  @override
  String get aiNoCompatibleModels => 'هیچ مدل سازگار تولید متن در دسترس نیست.';

  @override
  String get aiEnableProvider =>
      'ابتدا یک ارائه‌دهندهٔ هوش مصنوعی را فعال کنید.';

  @override
  String get aiDraftCommitMessage => 'تهیهٔ پیش‌نویس پیام ثبت';

  @override
  String get aiDrafting => 'در حال تهیهٔ پیش‌نویس…';

  @override
  String get aiDraftWithAi => 'تهیهٔ پیش‌نویس با هوش مصنوعی';

  @override
  String diagnosticMarkdownHeadingSkippedLevel(int level, int previousLevel) {
    return 'عنوان سطح ⁨$level⁩ پس از سطح ⁨$previousLevel⁩ آمده است؛ تودرتویی بخش‌ها را بازبینی کنید.';
  }

  @override
  String get diagnosticMarkdownLinkEmptyText =>
      'متن پیوند خالی است؛ نام دسترس‌پذیری وارد کنید که هدف آن را توضیح دهد.';

  @override
  String diagnosticMarkdownLinkReviewText(String text) {
    return 'بررسی کنید که آیا متن پیوند «⁨$text⁩» هدف آن را در زمینه توضیح می‌دهد.';
  }

  @override
  String get diagnosticMarkdownTableEmptyHeader =>
      'سرستون‌های جدول باید ستون‌های خود را مشخص کنند؛ هر سرستون خالی را تکمیل کنید.';

  @override
  String get mathRenderFailed => 'عبارت ریاضی قابل نمایش نبود.';

  @override
  String get inlineMath => 'ریاضی درون‌خطی';

  @override
  String get displayMath => 'ریاضی نمایشی';

  @override
  String get goToDeclaration => 'رفتن به اعلان';

  @override
  String get findUsages => 'یافتن کاربردها';

  @override
  String get cannotRenameSymbol =>
      'نمی‌توان نام نماد را با اطمینان تغییر داد. نام را بررسی و ارجاع را تازه‌سازی کنید، سپس دوباره تلاش کنید.';

  @override
  String get renameTopicFileInstead =>
      'شناسه‌های موضوع از نام فایل‌هایشان گرفته می‌شوند. از «تغییر نام فایل موضوع» در فهرست مطالب یا نوار کناری فایل‌ها استفاده کنید.';

  @override
  String get keyboardLayout => 'چیدمان صفحه‌کلید';

  @override
  String get diagnosticWritersideUnsupported =>
      'محتوای پشتیبانی‌نشده یا نامعتبر به‌صورت منبع نمایش داده می‌شود.';

  @override
  String diagnosticWritersideSource(String reference, String reason) {
    return 'منبع «$reference» قابل حل نیست: $reason';
  }

  @override
  String diagnosticWritersideLink(String destination) {
    return 'مقصد پیوند در این نمونه در دسترس نیست: $destination';
  }

  @override
  String diagnosticWritersideSchema(
    String element,
    String attribute,
    String reason,
  ) {
    return 'نشانه‌گذاری نامعتبر Writerside: $element، $attribute. $reason';
  }

  @override
  String get diagnosticWritersideLlmsTxt =>
      'از <llms-txt>true</llms-txt> یا <llms-txt>false</llms-txt> استفاده کنید؛ single-file دیگر پشتیبانی نمی‌شود.';

  @override
  String diagnosticWritersideReference(String kind, String reference) {
    return '$kind قابل حل نیست: $reference';
  }

  @override
  String get exportAsHtml => 'خروجی به‌صورت HTML…';

  @override
  String get fileTypeHtml => 'سند HTML';

  @override
  String get exportingHtml => 'در حال ایجاد خروجی HTML…';

  @override
  String get htmlExported => 'خروجی HTML کامل شد';

  @override
  String get htmlExportFailed => 'ایجاد خروجی HTML ناموفق بود';

  @override
  String get htmlKeepAssetsTogether =>
      'هنگام کپی کردن خروجی، فایل HTML و پوشهٔ منابع همراه آن را کنار هم نگه دارید.';

  @override
  String get htmlInstanceDescription =>
      'یک نمونه را به‌صورت صفحه‌های آفلاین پیوندخورده خروجی بگیرید. نامی برای پوشهٔ خروجی اختصاصی انتخاب کنید.';

  @override
  String get htmlInstance => 'نمونه';

  @override
  String get htmlOwnedDirectoryOnly =>
      'فقط پوشه‌ای که با خروجی HTML در BusyMark ایجاد شده باشد قابل جایگزینی است. فایل‌های تغییریافته یا نامرتبط حفظ می‌شوند.';

  @override
  String get showInFolder => 'نمایش در پوشه';

  @override
  String sortTableColumn(String column) {
    return 'مرتب‌سازی $column';
  }

  @override
  String get exportReset => 'بازنشانی به پیش‌فرض‌ها';

  @override
  String get exportToc => 'افزودن فهرست مطالب';

  @override
  String get exportTocDepth => 'عمق فهرست مطالب';

  @override
  String get exportNumberHeadings => 'شماره‌گذاری عنوان‌ها';

  @override
  String get exportLegal => 'US Legal';

  @override
  String get exportCustom => 'سفارشی';

  @override
  String get exportPageWidth => 'عرض صفحه (میلی‌متر)';

  @override
  String get exportPageHeight => 'ارتفاع صفحه (میلی‌متر)';

  @override
  String get exportMarginTop => 'حاشیهٔ بالا (میلی‌متر)';

  @override
  String get exportMarginRight => 'حاشیهٔ راست (میلی‌متر)';

  @override
  String get exportMarginBottom => 'حاشیهٔ پایین (میلی‌متر)';

  @override
  String get exportMarginLeft => 'حاشیهٔ چپ (میلی‌متر)';

  @override
  String get exportTypography => 'حروف‌چینی';

  @override
  String get exportSans => 'بدون سریف';

  @override
  String get exportSerif => 'سریف';

  @override
  String get exportBodySize => 'اندازهٔ قلم متن';

  @override
  String get exportCodeSize => 'اندازهٔ قلم کد';

  @override
  String get exportRunningText => 'سرصفحه و پاصفحه';

  @override
  String get exportHeader => 'سرصفحه';

  @override
  String get exportFooter => 'پاصفحه';

  @override
  String get exportNone => 'هیچ‌کدام';

  @override
  String get exportDocumentTitle => 'عنوان سند';

  @override
  String get exportBottomLeft => 'پایین چپ';

  @override
  String get exportBottomCenter => 'پایین وسط';

  @override
  String get exportBottomRight => 'پایین راست';

  @override
  String get exportFirstPage => 'نمایش سرصفحه و پاصفحه در صفحهٔ نخست';

  @override
  String get exportAccent => 'رنگ تأکید / پیوند';

  @override
  String get exportTheme => 'پوسته';

  @override
  String get exportAutomatic => 'خودکار';

  @override
  String get exportLayout => 'چیدمان';

  @override
  String get exportContentWidth => 'بیشترین عرض محتوا';

  @override
  String get exportOutput => 'خروجی';

  @override
  String get exportPackaging => 'بسته‌بندی';

  @override
  String get exportSingleFile => 'یک فایل HTML';

  @override
  String get exportAssetsDirectory => 'HTML + پوشهٔ منابع';

  @override
  String get exportRemoteAudioPlayback => 'اجازهٔ پخش صدای خارجی از طریق HTTPS';

  @override
  String get exportRemoteAudioPlaybackNote =>
      'صدای خارجی به اتصال شبکه نیاز دارد. خروجی‌های آفلاین پیوند این ضبط‌ها را نگه می‌دارند.';

  @override
  String get exportCustomCss => 'شیوه‌نامهٔ سفارشی…';

  @override
  String get exportRemoveCss => 'حذف شیوه‌نامهٔ سفارشی';

  @override
  String get exportCssNote =>
      'یک فایل CSS اختیاری با UTF-8 انتخاب کنید (تا ۲۵۶ KiB). واردسازی، نشانی منابع و CSS اجرایی یا دارای نویسهٔ گریز پذیرفته نمی‌شود. سبک‌ها پس از CSS برنامه اعمال می‌شوند. منابع راه دور دریافت نمی‌شوند.';

  @override
  String get exportSitePackagingNote =>
      'Writerside صفحه‌های موضوعی جدا و پیوندخورده را نگه می‌دارد. حالت تک‌فایلی منابع را در هر صفحه جاسازی می‌کند.';

  @override
  String get exportInvalidGeometry =>
      'پس از حاشیه‌ها دست‌کم ۲۰ میلی‌متر عرض و ارتفاع برای محتوا باقی بگذارید.';

  @override
  String get exportInvalidColor => 'رنگ را به‌صورت #RRGGBB وارد کنید.';

  @override
  String get exportInvalidCss =>
      'یک فایل .css خوانا با UTF-8 تا ۲۵۶ KiB انتخاب کنید، بدون واردسازی، نشانی منابع، HTML یا CSS اجرایی یا دارای نویسهٔ گریز.';

  @override
  String get clipboardHistory => 'تاریخچه کپی و پیست';

  @override
  String get clipboardHistoryDescription =>
      'باز کردن تاریخچه کپی و پیست مخصوص جلسه.';

  @override
  String get clipboardCurrent => 'کپی و پیست فعلی';

  @override
  String get clipboardCurrentExternal => 'کپی و پیست از برنامه دیگر';

  @override
  String clipboardDestination(String name) {
    return 'کپی و پیست در $name';
  }

  @override
  String get clipboardSessionOnly => 'فقط برای این جلسه BusyMark ذخیره می شود.';

  @override
  String get clipboardNoItems => 'تاریخچه کپی و پیست خالی است.';

  @override
  String get clipboardDisabled =>
      'مجموعه تاریخچه کپی و پیست در تنظیمات غیرفعال است.';

  @override
  String get clipboardUnavailable =>
      'محتوای کپی و پیست فعلی در دسترس نیست یا پشتیبانی نمی شود.';

  @override
  String get clipboardTooLarge =>
      'این آیتم کپی شده خیلی بزرگ است و نمی‌توان آن را نگه داشت.';

  @override
  String get clipboardPastePlainText => 'به عنوان متن ساده کپی کنید';

  @override
  String get clipboardClearAll => 'تاریخچه کپی را پاک کنید';

  @override
  String get clipboardEntryText => 'متن';

  @override
  String get clipboardEntryRichText => 'متن غنی';

  @override
  String get clipboardEntryImage => 'تصویر';

  @override
  String clipboardOrigin(String name) {
    return 'کپی شده از $name';
  }

  @override
  String get localHistory => 'تاریخچه محلی';

  @override
  String get localHistoryEllipsis => 'تاریخچه محلی…';

  @override
  String get localHistoryDescription =>
      'نسخه‌های ذخیره شده و خودکار محلی را برای سند فعلی نمایش دهید.';

  @override
  String get findLocalHistoryEllipsis => 'در تاریخ محلی جستجو کنید...';

  @override
  String get findLocalHistoryDescription =>
      'اسناد و محتوای نسخه‌های تاریخ محلی را جستجو کنید.';

  @override
  String get localHistoryNoDocuments => 'هنوز هیچ سند دارای تاریخ محلی نیست.';

  @override
  String get localHistoryNoRevisions =>
      'این سند دارای هیچ نسخه‌ای از تاریخ محلی نیست.';

  @override
  String get localHistorySelectedRevision => 'نسخه انتخاب شده';

  @override
  String get localHistoryCurrentEditor => 'محتوای فعلی ویرایشگر';

  @override
  String get localHistoryCurrentDisk => 'محتوای فعلی روی دیسک';

  @override
  String get localHistoryMissingFile => 'فایل اصلی وجود ندارد.';

  @override
  String get localHistoryRestoreRevision => 'بازگرداندن نسخه';

  @override
  String get localHistoryRestoreOriginalLocation => 'بازگرداندن به محل اصلی';

  @override
  String get localHistoryRestoreNewLocation => 'بازگرداندن به محل جدید…';

  @override
  String get localHistoryRestoreChange => 'بازگرداندن تغییر';

  @override
  String get markdownMoveFailed =>
      'انتقال فایل ممکن نشد. مبدأ و مقصد را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get localHistoryComparisonFailed => 'مقایسهٔ این نسخه‌ها ممکن نشد.';

  @override
  String get localHistoryRestoreUnavailable =>
      'این تغییر قابل بازگشت نیست زیرا مقایسه دیگر معتبر نیست.';

  @override
  String get localHistoryComparisonSimplified =>
      'این مقایسه بزرگ ساده شده است. بازگرداندن تغییرات فردی امکان پذیر نیست.';

  @override
  String localHistoryOlderChange(String text) {
    return 'تغییر در نسخه قدیمی: $text';
  }

  @override
  String localHistoryCurrentChange(String text) {
    return 'تغییر در محتوا فعلی: $text';
  }

  @override
  String get localHistoryDeleted => 'حذف شده';

  @override
  String get localHistoryUntitled => 'نام‌گذاری نشده';

  @override
  String get localHistoryClearDocument => 'پاک کردن تاریخچه این سند';

  @override
  String get localHistoryClearAll => 'پاک کردن تمام تاریخچه محلی';

  @override
  String get localHistoryClearDocumentTitle => 'پاک کردن تاریخچه سند؟';

  @override
  String get localHistoryClearAllTitle => 'پاک کردن تمام تاریخچه محلی؟';

  @override
  String get localHistoryClearConfirmation =>
      'این به طور دائمی تغییرات ذخیره شده را حذف می کند. این عمل قابل لغو نیست.';

  @override
  String get localHistoryWarningIndexRebuilt =>
      'ایندکس تاریخچه محلی آسیب دیده و از تغییرات سالم بازسازی شده است.';

  @override
  String localHistoryWarningUnsupportedFormat(String version) {
    return 'این فروشگاه تاریخچه محلی از فرمت پشتیبانی نشده $version استفاده می کند.';
  }

  @override
  String localHistoryWarningUnavailable(String detail) {
    return 'تاریخچه محلی در دسترس نیست: $detail';
  }

  @override
  String get localHistoryWarningRecordingDisabled =>
      'ضبط غیرفعال است یا این مسیر حذف شده است. قبل از بازیابی، ضبط را دوباره فعال کنید.';

  @override
  String localHistoryWarningPathChange(String detail) {
    return 'تاریخچه محلی نمی تواند تغییر مسیر را ثبت کند: $detail';
  }

  @override
  String localHistoryWarningDeletedPath(String detail) {
    return 'تاریخ محلی نمی‌تواند مسیر حذف شده را حفظ کند: $detail';
  }

  @override
  String get localHistoryWarningRevisionMissing =>
      'نسخه انتخاب شده وجود ندارد یا آسیب دیده است.';

  @override
  String localHistoryWarningRevisionRead(String detail) {
    return 'نمی‌توان نسخه انتخاب شده را خواند: $detail';
  }

  @override
  String localHistoryWarningCapture(String detail) {
    return 'تاریخ محلی نمی‌تواند این نسخه را ثبت کند: $detail';
  }

  @override
  String localHistoryRevisionAt(String reason, String timestamp) {
    return '$reason، $timestamp';
  }

  @override
  String get localHistoryReasonBaseline => 'خط مبنا';

  @override
  String get localHistoryReasonSaved => 'ذخیره شده';

  @override
  String get localHistoryReasonAutomaticCheckpoint => 'نقطه تیک کنترل خودکار';

  @override
  String get localHistoryReasonBeforeReload => 'قبل از بارگذاری مجدد';

  @override
  String get localHistoryReasonBeforeDiscard => 'قبل از حذف';

  @override
  String get localHistoryReasonBeforeRestore => 'قبل از بازیابی';

  @override
  String get localHistoryReasonBeforeDelete => 'قبل از حذف';

  @override
  String get localHistoryReasonExternalChange => 'تغییرات خارجی';

  @override
  String get settingsHistory => 'تاریخچه';

  @override
  String get settingsClipboardHistoryTitle => 'جمع آوری تاریخچه کپی شده';

  @override
  String get settingsClipboardHistoryDescription =>
      'محتوای کپی شده و موفق به پیوستن را فقط برای این جلسه BusyMark نگه دارید.';

  @override
  String get settingsLocalHistoryTitle => 'ثبت تاریخچه محلی';

  @override
  String get settingsLocalHistoryDescription =>
      'ذخیره ویرایش های سند در این دستگاه برای بازیابی و مقایسه.';

  @override
  String get settingsHistoryCheckpoint => 'فاصله زمانی خودکار';

  @override
  String get settingsHistoryRetention => 'دوره نگهداری';

  @override
  String get settingsHistoryStorage => 'حداکثر فضای ذخیره سازی';

  @override
  String get settingsHistoryExcludedPaths => 'مسیرهای حذف شده';

  @override
  String get settingsHistoryExcludedPathsHint => 'یک مسیر مطلق در هر خط';

  @override
  String settingsSecondsValue(int value) {
    return '$value ثانیه';
  }

  @override
  String settingsDaysValue(int value) {
    return '$value روز';
  }

  @override
  String settingsMebibytesValue(int value) {
    return '$value مگابایت';
  }

  @override
  String get spelling => 'املا';

  @override
  String get automaticSpelling => 'بررسی خودکار املا';

  @override
  String get defaultSpellingLanguage => 'زبان پیش‌فرض بررسی املا';

  @override
  String get projectSpellingLanguage => 'زبان غلط‌یابی پروژه';

  @override
  String get chooseSpellingLanguage => 'انتخاب زبان املا';

  @override
  String get spellingLanguageUnsetStatus => 'زبان…';

  @override
  String get spellingOffStatus => 'بررسی املا خاموش';

  @override
  String get checkSpelling => 'بررسی املا';

  @override
  String get ignoreSpellingOnce => 'یک‌بار نادیده بگیر';

  @override
  String get ignoreSpellingDocument => 'همه را در این سند نادیده بگیر';

  @override
  String get addPersonalSpellingWord => 'افزودن به واژه‌نامه شخصی';

  @override
  String get addProjectSpellingWord => 'افزودن به واژه‌نامه پروژه';

  @override
  String get inheritSpellingLanguage => 'استفاده از زبان پروژه یا برنامه';

  @override
  String get disableDocumentSpelling => 'املاء بررسی نشود';

  @override
  String get importSpellingDictionary => 'درون‌ریزی واژه‌نامه';

  @override
  String get personalSpellingDictionary => 'واژه‌نامه شخصی';

  @override
  String get projectSpellingDictionary => 'واژه‌نامه پروژه';

  @override
  String get noSpellingErrors => 'خطای املایی وجود ندارد';

  @override
  String get noSpellingSuggestions => 'پیشنهاد املایی وجود ندارد';

  @override
  String get spellingWordCheckFailed => 'بررسی این واژه ممکن نشد';

  @override
  String get spellingCheckFailed => 'بررسی املا ناموفق بود';

  @override
  String get spellingSettingsLoadFailed => 'تنظیمات بررسی املا بارگیری نشد';

  @override
  String get retrySpellingSettings => 'بارگیری دوبارهٔ تنظیمات بررسی املا';

  @override
  String get spellingCheckIncomplete => 'بررسی املا کامل نیست';

  @override
  String get spellingDictionaryNotInstalled => 'واژه‌نامه نصب نشده است';

  @override
  String spellingDictionaryNotInstalledForLanguage(String dictionary) {
    return 'واژه‌نامهٔ ⁨$dictionary⁩ نصب نشده است';
  }

  @override
  String spellingDictionaryNotInstalledWithSize(String size) {
    return 'نصب‌نشده · ⁨$size⁩';
  }

  @override
  String get spellingDictionaryInstalled => 'نصب‌شده';

  @override
  String get installSpellingDictionary => 'نصب واژه‌نامه';

  @override
  String get removeSpellingDictionary => 'حذف واژه‌نامه';

  @override
  String get cancelSpellingDictionaryInstall => 'لغو بارگیری واژه‌نامه';

  @override
  String get retrySpellingDictionaryInstall => 'تلاش دوباره برای نصب واژه‌نامه';

  @override
  String spellingDictionaryDownloading(String size) {
    return 'در حال بارگیری ⁨$size⁩…';
  }

  @override
  String get spellingDictionaryValidating => 'در حال اعتبارسنجی واژه‌نامه…';

  @override
  String get spellingDictionaryInstallFailed =>
      'نصب واژه‌نامه ناموفق بود — برای تلاش دوباره انتخاب کنید';

  @override
  String spellingDictionaryInstallPrompt(String dictionary, String size) {
    return 'واژه‌نامهٔ ⁨$dictionary⁩ (⁨$size⁩) نصب شود؟ پس از نصب تا زمانی که آن را حذف نکنید، آفلاین در دسترس می‌ماند.';
  }

  @override
  String get spellingDictionaryUnavailable => 'واژه‌نامه در دسترس نیست';

  @override
  String get spellingChecking => 'در حال بررسی املا…';

  @override
  String exportInvalidRange(String field, String minimum, String maximum) {
    return '$field: عددی بین $minimum و $maximum وارد کنید.';
  }

  @override
  String get spellingDictionaryRecoveryConflict =>
      'فرهنگ لغت املایی به‌صورت خارجی تغییر کرد. یک نسخهٔ بازیابی حفظ شد.';

  @override
  String get windowMinimize => 'کوچک کردن';

  @override
  String get windowMaximize => 'بزرگ کردن';

  @override
  String get windowRestore => 'بازیابی';

  @override
  String get nextcloudNotes => 'Nextcloud Notes';

  @override
  String get nextcloudConnect => 'اتصال';

  @override
  String get nextcloudReconnect => 'اتصال دوباره';

  @override
  String get nextcloudDisconnect => 'قطع اتصال';

  @override
  String get nextcloudServer => 'نشانی سرور';

  @override
  String get nextcloudSignInBrowser => 'ورود را در مرورگر تکمیل کنید.';

  @override
  String get nextcloudFavorites => 'علاقه‌مندی‌ها';

  @override
  String get nextcloudNewNote => 'یادداشت جدید';

  @override
  String get nextcloudSavedLocally => 'ذخیرهٔ محلی · در انتظار همگام‌سازی';

  @override
  String get nextcloudSyncing => 'در حال همگام‌سازی';

  @override
  String get nextcloudSynced => 'همگام شده';

  @override
  String get nextcloudOffline => 'بدون اتصال';

  @override
  String get nextcloudLocked => 'قفل‌شده توسط سرور';

  @override
  String get nextcloudReconnectRequired => 'اتصال دوباره لازم است';

  @override
  String get nextcloudCreationUncertain => 'نتیجهٔ ایجاد نامشخص است';

  @override
  String get nextcloudReadOnly => 'فقط خواندنی';

  @override
  String get nextcloudTakeRemote => 'استفاده از نسخهٔ سرور';

  @override
  String get nextcloudMerge => 'ادغام';

  @override
  String get nextcloudDeleteNote => 'یادداشت حذف شود؟';

  @override
  String get nextcloudWorkspaceReplaceUnavailable =>
      'جایگزینی در فضای کاری برای یادداشت‌های Nextcloud در دسترس نیست. در هر یادداشت جداگانه جایگزین کنید.';

  @override
  String get nextcloudSaveLocalCopy => 'ذخیرهٔ نسخهٔ محلی…';

  @override
  String get nextcloudDisconnectWarning =>
      'حذف حساب، یادداشت‌های ذخیره‌شده و تغییرات در انتظار را از این دستگاه حذف می‌کند. ابتدا همگام‌سازی کنید تا کار روی سرور حفظ شود.';

  @override
  String get nextcloudAttachmentRetryWarning =>
      'اگر بارگذاری قبلی موفق بوده باشد، تلاش دوباره ممکن است پیوستی بدون استفاده روی سرور باقی بگذارد.';

  @override
  String get nextcloudAttachmentReference => 'مرجع پیوست روی سرور';

  @override
  String get nextcloudAddAttachment => 'افزودن پیوست…';

  @override
  String get nextcloudDeleteAttachmentWarning =>
      'با حذف این پیوست، پیوندهای آن در یادداشت دیگر در دسترس نخواهند بود. داده‌های نگه‌داری‌شده را می‌توان از تاریخچهٔ محلی بازیابی کرد.';

  @override
  String get nextcloudChooseConflictingAttributes =>
      'مقدار هر ویژگی متعارض را انتخاب کنید.';

  @override
  String get nextcloudUseServerNote => 'استفاده از این یادداشت سرور';

  @override
  String get nextcloudUseServerNoteExplanation =>
      'این پیش‌نویس را به یادداشت انتخاب‌شدهٔ سرور پیوند می‌دهد و سپس تغییرات محلی حفظ‌شده را همگام می‌کند. تطابق درخواست مشخص نمی‌کند چه کسی یادداشت را ایجاد کرده است.';

  @override
  String get nextcloudExactCandidate =>
      'تطابق دقیق درخواست؛ هویت تأیید نشده است.';

  @override
  String get nextcloudPossibleCandidate =>
      'تطابق احتمالی درخواست پاک‌سازی‌شده؛ هویت تأیید نشده است.';

  @override
  String get nextcloudSelectCandidate =>
      'یک یادداشت سرور را برای بررسی انتخاب کنید';

  @override
  String get nextcloudCreateSeparate => 'ایجاد یک یادداشت جداگانه';

  @override
  String get nextcloudCreateSeparateWarning =>
      'ممکن است درخواست نخست قبلاً یک یادداشت سرور ایجاد کرده باشد. این کار یک یادداشت جداگانه با کار محلی حفظ‌شدهٔ شما ایجاد می‌کند. هیچ یادداشت مشکوک به تکراری بودن حذف نمی‌شود.';

  @override
  String get wsSemanticFormats => 'قالب‌بندی معنایی';

  @override
  String get wsUiControl => 'کنترل رابط کاربری';

  @override
  String get wsFilePath => 'فایل / مسیر';

  @override
  String get wsUiPath => 'مسیر رابط کاربری';

  @override
  String get wsDefinitionList => 'فهرست تعریف‌ها';

  @override
  String get wsIncludeContent => 'درج محتوای قابل استفاده مجدد';

  @override
  String get wsVariableReference => 'ارجاع به متغیر';

  @override
  String get wsConvertList => 'تبدیل فهرست به رویه';

  @override
  String get wsElementProperties => 'ویژگی‌های عنصر';

  @override
  String get wsTopicProperties => 'ویژگی‌های موضوع';

  @override
  String get wsCollapsible => 'قابل جمع شدن';

  @override
  String get wsPublishedState => 'حالت اولیه هنگام انتشار';

  @override
  String get wsExpanded => 'باز';

  @override
  String get wsCollapsed => 'جمع شده';

  @override
  String get wsCollapsedTitle => 'عنوان در حالت جمع شده';

  @override
  String get wsTerm => 'اصطلاح';

  @override
  String get wsListLayout => 'چیدمان فهرست';

  @override
  String get wsSyncGroup => 'گروه همگام‌سازی';

  @override
  String get wsTabKey => 'کلید زبانه';

  @override
  String get wsSwitcherLabel => 'برچسب تغییر‌دهنده';

  @override
  String get wsNavigationElements => 'عناصر پیمایش';

  @override
  String get wsNavigationDepth => 'عمق پیمایش';

  @override
  String get wsAddItem => 'افزودن مورد';

  @override
  String get wsStep => 'گام';

  @override
  String get wsPropertyInvalid => 'مقدار ویژگی نامعتبر';

  @override
  String get wsFilter => 'فیلتر';

  @override
  String get wsIdentifier => 'شناسه عنصر';

  @override
  String get wsTldr => 'خلاصه (TLDR)';

  @override
  String get wsFullLayout => 'عرض کامل';

  @override
  String get wsMediumLayout => 'متوسط (1:2)';

  @override
  String get wsNarrowLayout => 'ستون باریک اصطلاح';

  @override
  String get wsTitle => 'عنوان';

  @override
  String get wsSwitcherKey => 'کلید انتخابگر';

  @override
  String get nextcloudServerSettings => 'تنظیمات Notes سرور';

  @override
  String get nextcloudNotesPath => 'مسیر پوشهٔ یادداشت‌ها';

  @override
  String get nextcloudFileSuffix => 'پسوند فایل یادداشت‌های جدید';

  @override
  String get nextcloudServerSettingsExplanation =>
      'این تنظیمات Notes روی کارخواه‌های دیگر هم اثر می‌گذارد. تغییر مسیر فایل‌ها را جابه‌جا نمی‌کند؛ تغییر پسوند نام یادداشت‌های موجود را تغییر نمی‌دهد.';

  @override
  String get nextcloudSettingsSaved => 'تنظیمات سرور ذخیره شد';

  @override
  String get nextcloudSettingsNormalized =>
      'با مقادیر نرمال‌شدهٔ سرور ذخیره شد';

  @override
  String get nextcloudPendingUpload => 'بارگذاری پیوست در انتظار است';

  @override
  String nextcloudServerCheck(String time) {
    return 'آخرین بررسی سرور: $time';
  }

  @override
  String get nextcloudSettingsLoading => 'در حال بارگیری تنظیمات سرور';

  @override
  String get nextcloudSettingsSaving => 'در حال ذخیره تنظیمات سرور';

  @override
  String get nextcloudPreviousLocalEdit => 'ویرایش محلی قبلی';

  @override
  String get nextcloudUsePreviousEdit => 'استفاده از ویرایش قبلی';

  @override
  String get quickOpen => 'باز کردن سریع';

  @override
  String get notesAll => 'همه یادداشت‌ها';

  @override
  String get notesUncategorized => 'بدون دسته';

  @override
  String get notesRecovery => 'بازیابی';

  @override
  String get notesRecentlyEdited => 'تازه ویرایش‌شده';

  @override
  String get notesOldestEdited => 'قدیمی‌ترین ویرایش';

  @override
  String get notesTitleAscending => 'عنوان صعودی';

  @override
  String get notesTitleDescending => 'عنوان نزولی';

  @override
  String get notesMove => 'انتقال به دسته';

  @override
  String get notesRemoveFavorite => 'حذف از علاقه‌مندی‌ها';

  @override
  String get notesOffline => 'در دسترس کردن آفلاین';

  @override
  String get notesOfflineRemove => 'حذف نگهداری آفلاین';

  @override
  String get notesIndexing => 'در حال نمایه‌سازی یادداشت‌ها…';

  @override
  String get notesSearchHelp =>
      'واژه‌ها با AND ترکیب می‌شوند. از \"عبارت نقل‌شده\" و title: و category: استفاده کنید.';

  @override
  String get notesSourceLocation => 'موقعیت در منبع';

  @override
  String get notesRecoveryHelp =>
      'فقط یادداشت‌های محلی نگهداری‌شده و تاریخچه محلی. زباله‌دان و تاریخچه سرور در دسترس نیست.';

  @override
  String get notesImport => 'وارد کردن یادداشت‌ها';

  @override
  String get notesExport => 'صادر کردن یادداشت‌ها';

  @override
  String get notesImportDistinct => 'وارد کردن به عنوان یادداشت جدا';

  @override
  String get notesAvailableOffline => 'در دسترس آفلاین';

  @override
  String get notesIncomplete => 'ناقص';

  @override
  String get notesSelected => 'یادداشت‌های انتخاب‌شده';

  @override
  String get notesNoHistory =>
      'نسخه نگهداری‌شده‌ای نیست. تاریخچه ممکن است غیرفعال، منقضی یا پاک شده باشد.';

  @override
  String get notesTextAvailable => 'متن به صورت محلی در دسترس است';

  @override
  String get notesLocalVersion => 'نسخهٔ کاری محلی';

  @override
  String get notesAttachments => 'پیوست‌ها';

  @override
  String get notesSkipped => 'رد شد';

  @override
  String get notesFailed => 'ناموفق';

  @override
  String get notesCompleted => 'تکمیل شد';

  @override
  String get notesImportNew => 'شروع وارد کردن جدید';

  @override
  String get notesImportResume => 'ادامه وارد کردن متوقف‌شده';

  @override
  String get notesImportAlreadyImported => 'قبلاً در این عملیات وارد شده است';

  @override
  String get references => 'ارجاع‌ها';

  @override
  String get referenceIncoming => 'ورودی';

  @override
  String get referenceOutgoing => 'خروجی';

  @override
  String get referenceChooseTarget => 'انتخاب مقصد پیوند';

  @override
  String get referenceWholeDocument => 'کل سند';

  @override
  String get referenceSourceLocation => 'مکان منبع';

  @override
  String get referenceTargetLocation => 'مکان مقصد';

  @override
  String get referenceResolved => 'حل‌شده';

  @override
  String get referenceMissing => 'یافت نشد';

  @override
  String get referenceAmbiguous => 'مبهم';

  @override
  String get referenceUnavailable => 'در این زمینه در دسترس نیست';

  @override
  String get referenceUnsupported => 'پشتیبانی نمی‌شود';

  @override
  String get referenceNoPortableId =>
      'این مقصد نشانی قابل‌انتقال و تأییدشده‌ای برای یادداشت ندارد.';

  @override
  String get wsIncludeLines => 'شامل کردن خط‌ها';

  @override
  String get wsIncludeSymbol => 'شامل کردن نماد';

  @override
  String get wsEmphasizeLines => 'برجسته کردن خط‌های نمایش داده‌شده';

  @override
  String get wsPropertiesReadOnly => 'ویژگی‌ها در این نما فقط خواندنی هستند.';

  @override
  String get wsPropertiesProtected =>
      'این عنصر محافظت شده است. منبع آن را ویرایش کنید.';

  @override
  String get wsPropertiesConflict =>
      'سند یا عنصر تغییر کرد. پیش‌نویس را برگردانید و دوباره انتخاب کنید.';

  @override
  String get wsPropertiesUnresolved => 'مرجع اکنون قابل حل نیست.';

  @override
  String get wsUseDefault => 'استفاده از پیش‌فرض';

  @override
  String get wsPropertiesSelection => 'یک عنصر را انتخاب کنید.';

  @override
  String get wsImageDisplay => 'نمایش تصویر';

  @override
  String get wsImageThumbnail => 'تصویر بندانگشتی قابل کلیک';

  @override
  String get wsEnabled => 'فعال';

  @override
  String get wsDisabled => 'غیرفعال';

  @override
  String get wsWidth => 'عرض';

  @override
  String get wsHeight => 'ارتفاع';

  @override
  String get wsPropertiesInactive =>
      'این ویژگی تنها با فعال بودن جمع‌شدن در انتشار اثر دارد.';

  @override
  String get wsNavigationAll => 'همه عناصر دارای عنوان';

  @override
  String get wsNavigationNone => 'بدون پیمایش';

  @override
  String get wsNavigationCustom => 'پیمایش سفارشی';

  @override
  String get wsTitleOverride => 'بازنویسی عنوان';

  @override
  String get wsCompactLayout => 'فشرده';

  @override
  String get wsWideLayout => 'عریض';

  @override
  String get wsCodeSourceConflict =>
      'پیش از تنظیم src، کد نوشته‌شده در این بلوک را منتقل یا حذف کنید. Writerside بلوک کد غیرخالی با ارجاع منبع را نمی‌پذیرد.';

  @override
  String get wsInherited => 'ارث‌بری از فهرست';

  @override
  String get wsExternalImageSize =>
      'Writerside اندازه تصاویر خارجی را به‌طور قابل اتکا تنظیم نمی‌کند. اندازه‌های موجود قابل بررسی و حذف هستند.';

  @override
  String get wsPropertiesNotSerialized =>
      'این تغییر در متن منبع اعمال نشد. پیش‌نویس حفظ شده است.';

  @override
  String get wsListItem => 'مورد فهرست';

  @override
  String get wsSourceFile => 'فایل منبع';

  @override
  String get wsLinkTarget => 'مقصد پیوند';

  @override
  String get wsPreviewImage => 'تصویر پیش‌نمایش';

  @override
  String get wsIncludedElement => 'عنصر گنجانده‌شده';

  @override
  String get wsHelpModule => 'ماژول راهنما';

  @override
  String get wsActionId => 'شناسهٔ عمل';

  @override
  String get wsKeymapHelpInstance => 'نمونهٔ راهنمای نگاشت کلید';

  @override
  String get wsShowInSource => 'نمایش در منبع';

  @override
  String get wsOriginElement => 'بازنویسی عنصر';

  @override
  String get wsOriginAncestor => 'عنصر والد';

  @override
  String get wsOriginModule => 'پیش‌فرض ماژول';

  @override
  String get wsOriginBuiltIn => 'پیش‌فرض داخلی';

  @override
  String get wsOriginUnresolved => 'حل‌نشده';

  @override
  String wsEffectiveProperty(String value, String origin) {
    return 'مقدار مؤثر: $value — $origin';
  }

  @override
  String get wsElementSelector => 'عنصر';

  @override
  String wsGeneratedAnchorValue(String anchor) {
    return 'تولیدشده: $anchor';
  }

  @override
  String wsDefaultProperty(String value) {
    return 'پیش‌فرض: $value';
  }

  @override
  String wsDefaultPropertyOrigin(String value, String origin) {
    return 'پیش‌فرض: $value · $origin';
  }

  @override
  String wsResolvedProperty(String value) {
    return 'مقدار حل‌شده: $value';
  }

  @override
  String get wsPropertyUnresolved => 'حل‌نشده';

  @override
  String get wsModule => 'ماژول';

  @override
  String get wsParent => 'عنصر والد';

  @override
  String get wsListType => 'نوع فهرست';

  @override
  String get wsStartingNumber => 'شمارهٔ آغاز';

  @override
  String get wsListSorting => 'مرتب‌سازی';

  @override
  String get wsLetteredList => 'فهرست حروفی';

  @override
  String get wsCheckboxList => 'فهرست کادرهای انتخاب';

  @override
  String get wsMarkerlessList => 'فهرست بدون نشانگر';

  @override
  String get wsAscending => 'صعودی';

  @override
  String get wsDescending => 'نزولی';

  @override
  String get wsNoSorting => 'بدون مرتب‌سازی';

  @override
  String get wsAsWritten => 'همان‌طور که نوشته شده';

  @override
  String get wsSentenceCase => 'حالت حروف جمله';

  @override
  String get wsTitleCase => 'حالت حروف عنوان';

  @override
  String get wsLowerCase => 'حروف کوچک';

  @override
  String get wsUpperCase => 'حروف بزرگ';

  @override
  String get wsNativeMarkers => 'نشانگرهای Markdown';

  @override
  String wsListMarkerStart(String number) {
    return 'نشانگر آغاز: $number';
  }

  @override
  String wsListLevel(String level) {
    return 'سطح $level';
  }

  @override
  String get wsModuleCapsIgnored =>
      'سازندهٔ ثابت قواعد <caps> ماژول را نادیده می‌گیرد. از ویژگی caps محلی یا default-property استفاده کنید.';

  @override
  String get wsInsertElements => 'درج عناصر';

  @override
  String get wsAdmonitionsAndQuotes => 'یادآوری‌ها و نقل‌قول‌ها';

  @override
  String get wsSemanticText => 'متن معنایی';

  @override
  String get wsPropertiesUnavailable =>
      'عنصر بررسی‌شده در دسترس نیست. برای ادامه عنصری را بررسی کنید.';

  @override
  String get searchDocumentsCategory => 'سندها';

  @override
  String get searchTopicsCategory => 'موضوع‌ها';

  @override
  String get searchCurrentDocument => 'سند کنونی';

  @override
  String get searchCurrentWorkspace => 'فضای کاری کنونی';

  @override
  String get browseNotes => 'مرور یادداشت‌های Nextcloud';

  @override
  String get searchActionsCommand => 'جستجوی کنش‌ها';

  @override
  String get searchDocumentsCommand => 'جستجوی سندها';

  @override
  String get searchTopicsCommand => 'جستجوی موضوع‌ها';

  @override
  String get searchRecentCommand => 'جستجوی موارد اخیر';

  @override
  String get searchResourceUnavailable => 'این منبع در دسترس نیست.';

  @override
  String get notesSync => 'همگام‌سازی یادداشت‌ها';

  @override
  String get searchInWorkspace => 'جستجو در فضای کاری';

  @override
  String get searchCategory => 'دستهٔ جستجو';

  @override
  String get clearHistorySearchScope => 'جستجو در تاریخچهٔ سندها';

  @override
  String get searchInDocument => 'جستجو در سند';

  @override
  String get searchDocumentHint => 'جستجو در این سند…';

  @override
  String get searchWorkspaceHint => 'جستجو در این فضای کاری…';

  @override
  String get searchOutlineHint => 'جستجوی عنوان‌ها…';

  @override
  String get searchHistoryHint => 'جستجو در تاریخچهٔ محلی…';

  @override
  String get searchEnterText => 'متن جستجو را وارد کنید';

  @override
  String get searchAccountUnavailable => 'حساب در دسترس نیست';

  @override
  String get searchDocumentsHint => 'جستجوی سندها…';

  @override
  String get searchTopicsHint => 'جستجوی موضوع‌ها…';

  @override
  String get searchRecentHint => 'جستجوی موارد اخیر…';

  @override
  String get searchActionsHint => 'جستجوی کنش‌ها…';

  @override
  String get searchRequiresNotesWorkspace =>
      'به فضای کاری یادداشت‌ها نیاز دارد';

  @override
  String get searchSidebarLabel => 'جستجو:';

  @override
  String get searchDocumentTextCategory => 'متن سند';

  @override
  String get searchWorkspaceTextCategory => 'متن فضای کاری';

  @override
  String get searchHeadingsCategory => 'عنوان‌ها';

  @override
  String get shortcutUnassigned => 'تخصیص داده نشده';

  @override
  String get shortcutPressKeys => 'یک ترکیب کلید را فشار دهید…';

  @override
  String get shortcutRecord => 'ثبت میان‌بر';

  @override
  String get shortcutRestoreAll => 'بازیابی همهٔ پیش‌فرض‌ها';

  @override
  String get shortcutRestoreAllQuestion =>
      'میان‌برهای پیش‌فرض همهٔ کنش‌ها بازیابی شوند؟ تخصیص‌های سفارشی حذف می‌شوند.';

  @override
  String get settingsSaveFailed =>
      'ذخیرهٔ تنظیمات ممکن نشد. برای حفظ تغییرات پس از راه‌اندازی مجدد، دوباره تلاش کنید.';

  @override
  String get shortcutSaveFailed =>
      'میان‌برها فعال‌اند اما ذخیره نشدند. برای حفظ آن‌ها پس از راه‌اندازی مجدد، دوباره ذخیره کنید.';

  @override
  String get shortcutRetry => 'تلاش دوباره برای ذخیره';

  @override
  String get shortcutChanged =>
      'تخصیص‌ها تغییر کرده‌اند. میان‌برهای فعلی را بررسی و دوباره تلاش کنید.';

  @override
  String get shortcutInvalid => 'این ترکیب را نمی‌توان در این زمینه تخصیص داد.';

  @override
  String get shortcutSystemWarning =>
      'ممکن است میزکار از این ترکیب استفاده کند. BusyMark نمی‌تواند میان‌برهای سیستم را بازنویسی کند.';

  @override
  String get shortcutConflicts => 'این میان‌بر با کنش‌های زیر تداخل دارد:';

  @override
  String get shortcutRemove => 'حذف تخصیص';

  @override
  String get shortcutRestoreDefault => 'بازیابی پیش‌فرض';

  @override
  String get shortcutAssign => 'تخصیص';

  @override
  String get shortcutReassign => 'تخصیص مجدد';

  @override
  String get shortcutContextApplication => 'برنامه';

  @override
  String get shortcutContextDocument => 'نماهای سند';

  @override
  String get shortcutContextEditor => 'ویرایشگر و منبع';

  @override
  String get shortcutContextWritersideSource => 'منبع Writerside';

  @override
  String get shortcutContextWorkspace => 'پیمایش فضای کاری';

  @override
  String get shortcutContextTree => 'درخت‌های نوار کناری';

  @override
  String get searchHeadingsCommand => 'جستجوی عنوان‌ها';

  @override
  String get shortcutFixed => 'توسط ویرایشگر مدیریت می‌شود؛ قابل تنظیم نیست.';

  @override
  String get shortcutDefaultConflict =>
      'میان‌بر پیش‌فرض با تخصیص سفارشی تداخل دارد.';

  @override
  String get shortcutCurrentBinding => 'میان‌بر فعلی';

  @override
  String get shortcutProposedBinding => 'میان‌بر پیشنهادی';

  @override
  String get notesActions => 'کنش‌های یادداشت‌ها';

  @override
  String get noteActions => 'کنش‌های یادداشت';

  @override
  String get noteProperties => 'ویژگی‌های یادداشت';

  @override
  String get notesExportAll => 'صادر کردن یادداشت‌ها · همه یادداشت‌ها…';

  @override
  String get notesExportCategory => 'صادر کردن یادداشت‌ها · دسته‌بندی…';

  @override
  String get notesOfflineAll => 'در دسترس کردن آفلاین · همه یادداشت‌ها';

  @override
  String get notesOfflineCategory => 'در دسترس کردن آفلاین · دسته‌بندی';

  @override
  String get notesOfflineRemoveAll => 'حذف نگهداری آفلاین · همه یادداشت‌ها';

  @override
  String get notesOfflineRemoveCategory => 'حذف نگهداری آفلاین · دسته‌بندی';

  @override
  String get notesOfflinePause => 'مکث بارگیری‌ها';

  @override
  String get notesOfflineResume => 'ادامهٔ بارگیری‌ها';

  @override
  String get notesOfflineKeep => 'در دسترس کردن آفلاین';

  @override
  String get notesOfflineRetentionHelp =>
      'حذف این نیازمندی محتوای نهان‌شده را نگه می‌دارد. نیازمندی دسته یا حساب ممکن است همچنان یادداشت را نگه دارد.';

  @override
  String get notesOfflineBroader =>
      'این یادداشت به‌دلیل نیازمندی دسته یا حساب نیز نگهداری می‌شود.';

  @override
  String get notesOfflineExternal =>
      'رسانهٔ خارجی به اتصال نیاز دارد. BusyMark متن یادداشت و پیوست‌های پشتیبانی‌شدهٔ Notes را نگه می‌دارد.';

  @override
  String get notesEmptyAll => 'هنوز یادداشتی نیست. یک یادداشت بسازید.';

  @override
  String get notesEmptyFavorites => 'یادداشت دلخواهی نیست.';

  @override
  String get notesEmptyCategory => 'در این دسته یادداشتی نیست.';

  @override
  String get notesEmptyUncategorized => 'یادداشت بدون دسته‌ای نیست.';

  @override
  String get notesEmptyRecovery => 'یادداشت نگهداری‌شده‌ای برای بازیابی نیست.';

  @override
  String get notesLoadFailed => 'Nextcloud Notes · ناموفق. تلاش دوباره';

  @override
  String get notesOperationFailed =>
      'عملیات کامل نشد. پیش‌نویس نگهداری شده است. ذخیره و تعارض‌ها را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get notesInspectionFailed => 'پیوست‌ها · ناموفق. تلاش دوباره';

  @override
  String get notesStartingConnection => 'در حال آغاز اتصال Nextcloud…';

  @override
  String get notesVerifyingConnection => 'در حال بررسی دسترسی به یادداشت‌ها…';

  @override
  String get notesCancellingConnection => 'در حال لغو ورود و پاک‌سازی…';

  @override
  String get notesRemovingConnection => 'در حال حذف حساب محلی…';

  @override
  String get notesRemovedWarning =>
      'حساب محلی Nextcloud حذف شد. لغو گذرواژهٔ برنامه تأیید نشد. گذرواژهٔ BusyMark را در تنظیمات امنیتی Nextcloud حذف کنید.';

  @override
  String get notesBuffersNotSaved =>
      'همهٔ یادداشت‌های باز به‌صورت محلی ذخیره نشدند. ذخیره، تعارض‌ها یا نرمال‌سازی را در فضای کار بررسی کنید. تغییرات محلی ممکن است هنوز به همگام‌سازی با Nextcloud نیاز داشته باشند.';

  @override
  String get notesSettingsLeave =>
      'پیش از خروج تغییرات تنظیمات Nextcloud ذخیره شوند؟';

  @override
  String get notesSettingsLeaveHelp =>
      'تنظیمات Notes سرور · تغییرات ذخیره‌نشده';

  @override
  String get notesSettingsReload => 'بارگیری دوبارهٔ تنظیمات کارساز…';

  @override
  String get notesSettingsReloadHelp =>
      'بارگیری دوباره پیش‌نویس را با تنظیمات فعلی Nextcloud جایگزین می‌کند. پیش‌نویس دور ریخته و دوباره بارگیری شود؟';

  @override
  String get notesSettingsRefreshFailed =>
      'Nextcloud تنظیمات را پذیرفت ولی تازه‌سازی یادداشت‌ها ناموفق بود. مقادیر نمایش‌داده‌شده تأییدشدهٔ کارسازند. از یادداشت‌ها دوباره تازه‌سازی کنید.';

  @override
  String get notesUnavailable =>
      'بدون اتصال · متن به صورت محلی در دسترس است · ذخیرهٔ محلی · در انتظار همگام‌سازی';

  @override
  String get notesStorageFull =>
      'فضای Nextcloud پر است. در کارساز جا باز کنید و دوباره تلاش کنید.';

  @override
  String get notesRejected =>
      'Nextcloud این تغییر را نپذیرفت. یادداشت را بررسی کنید و پیش از تلاش دوباره نسخه‌ای محلی ذخیره کنید.';

  @override
  String get notesThrottled =>
      'Nextcloud درخواست انتظار کرد. همگام‌سازی پس از پایان مهلت دوباره ادامه می‌یابد.';

  @override
  String get notesRecoveryRequired => 'تداخل‌ها · مقایسه';

  @override
  String get notesScanning => 'در حال بررسی پرونده‌ها…';

  @override
  String get notesCancelling => 'در حال لغو… منتظر پایان عملیات جاری.';

  @override
  String get notesCancelled => 'لغو شد';

  @override
  String get notesPartial => 'تا حدی کامل شد';

  @override
  String get notesTransferFailed => 'ناموفق. تلاش دوباره';

  @override
  String get notesImportPartialHelp =>
      'موارد قبلی ممکن است از پیش محلی ذخیره شده باشند. همین درون‌ریزی را ادامه دهید تا تکراری ایجاد نشود.';

  @override
  String get notesNotStarted => 'آغاز نشده';

  @override
  String get notesCreated => 'ایجاد شد';

  @override
  String get notesRemoteDeleteUnavailable =>
      'نشانی سرور · پشتیبانی نمی‌شود · حذف · پیوست‌ها';

  @override
  String get notesCurrentText => 'متن محلی نگهداری‌شدهٔ کنونی';

  @override
  String get notesRecovering => 'در حال بازیابی به‌عنوان یادداشت تازه…';

  @override
  String get notesReadOnlyHelp =>
      'فقط خواندنی · علاقه‌مندی‌ها · ذخیرهٔ نسخهٔ محلی…';

  @override
  String get notesSort => 'مرتب‌سازی یادداشت‌ها';

  @override
  String get notesPathRelative =>
      'مسیر پوشهٔ یادداشت‌ها نسبت به فضای ذخیره‌سازی Nextcloud شماست.';

  @override
  String get notesSettingsStale =>
      'تنظیمات در Nextcloud تغییر کرده‌اند. پیش از جایگزینی پیش‌نویس، مقادیر کارساز را دوباره بارگیری و بررسی کنید.';

  @override
  String get notesDownloadsPaused => 'بارگیری‌ها مکث شده‌اند';

  @override
  String get notesExportNotPublished => 'هیچ برون‌بری منتشر نشد.';

  @override
  String get notesKeyringUnavailable =>
      'قفل دسته‌کلید میزکار را باز کنید و دوباره تلاش کنید.';

  @override
  String get notesConnectFailed =>
      'اتصال به یادداشت‌های Nextcloud ناموفق بود. نشانی کارساز را بررسی و دوباره تلاش کنید.';

  @override
  String get notesAccountMismatch =>
      'به همان حساب Nextcloud وارد شوید. برای اتصال به حساب دیگر ابتدا این حساب را حذف کنید.';

  @override
  String get notesLocalRemovalFailed =>
      'پاک‌سازی حساب محلی ناموفق بود. حساب برای تلاش دوبارهٔ حذف نگه داشته شده است.';

  @override
  String get notesTransferring => 'در حال انتقال یادداشت‌ها…';

  @override
  String get notesTechnicalDetails => 'جزئیات فنی';

  @override
  String get notesPauseRequirement => 'مکث نیازمندی آفلاین';

  @override
  String get notesResumeRequirement => 'ادامهٔ نیازمندی آفلاین';

  @override
  String get gitReturnToDocument => 'بازگشت به سند';

  @override
  String gitSnapshotLabel(String revision, String path) {
    return 'تصویر فقط‌خواندنی · $revision · $path';
  }

  @override
  String get gitNonUtf8FilenameMessage =>
      'نام این پرونده دارای بایت‌های غیر UTF-8 است. بازبینی و مرحله‌بندی Git همچنان در دسترس است؛ ویرایشگر سند به نام پروندهٔ UTF-8 نیاز دارد.';

  @override
  String get gitUiMergeInProgress => 'پیوستن به پیشرفت';

  @override
  String get gitUiRebaseInProgress => 'بازگشت به پیشرفت';

  @override
  String get gitUiCherryPickInProgress => 'چرمی در حال پیشرفت';

  @override
  String get gitUiRevertInProgress => 'بازگشت به پیشرفت';

  @override
  String get gitUiPatchApplicationInProgress =>
      'پیاده سازی پچ در حال پیشرفت است';

  @override
  String get gitUiSquashMergeResultAwaitingCommit =>
      'بازی Squash Fusion در انتظار پیروزی';

  @override
  String get gitUiUnresolvedIndexConflicts => 'اختلافات شاخص حل نشده';

  @override
  String get gitUiUnresolvedConflicts => ' · • مشکلات حل نشده';

  @override
  String get gitUiReviewOperation => 'بررسی عملیات';

  @override
  String get gitUiRefresh => 'تازه‌سازی';

  @override
  String get gitUiCreateNamedStash => 'ایجاد نام استاش';

  @override
  String get gitUiCreateStash => 'ایجاد ذخیرهٔ موقت…';

  @override
  String get gitUiNoStashes => 'بدون استیشن';

  @override
  String get gitUiSelectAStashToInspectItsChanges =>
      'انتخاب یک استش برای بررسی تغییرات آن';

  @override
  String get gitUiStashedUntrackedFiles => 'دانلود فایل های ناشناخته';

  @override
  String get gitUiInspectStashedUntrackedFiles => 'بازرسی فایل های ناشناخته...';

  @override
  String get gitUiReinstateTheStashSStagedIndexStateWhenApplying =>
      'حالت مرحله ای / شاخص را در هنگام استفاده مجددا تنظیم کنید.';

  @override
  String get gitUiApplyAndRetain => 'استفاده و نگهداری';

  @override
  String get gitUiPop => 'پاپ...';

  @override
  String get gitUiCreateBranch => 'ایجاد شاخه…';

  @override
  String get gitUiDropStash => 'حذف ذخیرهٔ موقت…';

  @override
  String get gitUiBranchFromStash => 'ایجاد شاخه از ذخیرهٔ موقت';

  @override
  String get gitUiCreateSwitchToABranchAtTheStashSOriginal =>
      'ایجاد / سوئیچ به یک شاخه در پایه اصلی استش، سپس آن را اعمال کنید. استش اصلی برای حذف صریح بعدی حفظ می شود.';

  @override
  String gitUiArg0ThisStash(String arg0) {
    return '$arg0 این استش؟';
  }

  @override
  String get gitUiTheOriginalStashIsRetainedIfApplyingConflicts =>
      'در صورتی که درگیری ها رخ دهد، اسلاید اصلی حفظ می شود.';

  @override
  String get gitUiDeletesThisStashEntryItsChangesAreNotApplied =>
      'این پست را حذف کنید.تغییرهای آن اعمال نمی شود.';

  @override
  String get gitUiResolveTheUnmergedFilesGitHasNoStashContinueOr =>
      'تعارض پرونده‌های ادغام‌نشده را حل کنید. Git فرمان ادامه یا لغو برای stash ندارد؛ ذخیرهٔ موقت اصلی باقی می‌ماند.';

  @override
  String get gitUiStashNameMessage => 'نام / پیام';

  @override
  String get gitUiStashContentAndResultingIndex => 'محتوای استش و شاخص نتیجه';

  @override
  String get gitUiStashTrackedWorkingAndStagedChanges =>
      'STASH ردیابی کار و تغییرات مرحله ای';

  @override
  String get gitUiStashChangesLeaveStagedChangesInPlaceKeepIndex =>
      'ذخیرهٔ موقت تغییرات با حفظ تغییرات نمایه در جای خود (--keep-index)';

  @override
  String get gitUiStashOnlyStagedChangesStaged =>
      'ذخیرهٔ موقت فقط تغییرات نمایه (--staged)';

  @override
  String get gitUiIncludeUntrackedFiles => 'شامل فایل های ردیابی نشده';

  @override
  String get gitUiAllEligiblePathsInThisRepository =>
      'تمام مسیرهای واجد شرایط در این ذخیره سازی';

  @override
  String get gitUiNoEligibleChangesForTheseStashOptions =>
      'هیچ تغییری برای این گزینه ها قابل قبول نیست.';

  @override
  String get gitUiSelectAtLeastOneEligiblePath =>
      'حداقل یک مسیر مناسب را انتخاب کنید.';

  @override
  String get gitUiCreateStash2 => 'ایجاد ذخیرهٔ موقت';

  @override
  String get gitUiCreateWorktree => 'کارآفرینی ایجاد کنید...';

  @override
  String get gitUiCreateACommitBeforeCreatingAWorktreeAtHEAD =>
      'پیش از ساخت درخت کاری در HEAD، یک ثبت ایجاد کنید.';

  @override
  String get gitUiDetachedHEAD => 'HEAD جداشده';

  @override
  String get gitUiCurrent => 'در حال حاضر ·';

  @override
  String get gitUiLocked => 'قفل شده';

  @override
  String get gitUiOpenInBusyStack => 'باز در BusyStack ·';

  @override
  String get gitUiStatusNotInspected => 'وضعیت بازرسی نشده';

  @override
  String get gitUiDirty => 'کثیف';

  @override
  String get gitUiClean => 'بدون تغییر';

  @override
  String get gitUiOpenWorkingFolder => 'باز کردن پوشه کار';

  @override
  String get gitUiMoveWorktree => 'حرکت کارآفرینی...';

  @override
  String get gitUiUnlock => 'باز کردن';

  @override
  String get gitUiLock => 'قفل';

  @override
  String get gitUiRemoveCleanWorktree => 'کارگاه های تمیز را از بین ببرید...';

  @override
  String get gitUiReviewRemovalIncludingLocalChanges =>
      'بررسی حذف شامل تغییرات محلی ...';

  @override
  String get gitUiNewWorktreeFolderName => 'نام جدید پوشه کار';

  @override
  String get gitUiNewWorktreeBranch => 'شاخه جدید کارگر';

  @override
  String gitUiCreateArg0Arg1WithANewLocalBranchAtArg2(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'ایجاد $arg0/$arg1 با یک شاخه محلی جدید در $arg2 ($arg3).';
  }

  @override
  String get gitUiDestinationFolderName => 'نام پوشه مقصد';

  @override
  String get gitUiRemoveWorktree => 'کارگر را حذف کنید؟';

  @override
  String
  get gitUiExplicitlyDiscardAllLocalTrackedUntrackedChangesInThisWorktree =>
      'به صراحت تمام تغییرات ردیابی / ردیابی محلی را در این کارگاه حذف کنید.کارگاه های قفل شده / در استفاده محافظت می شوند.';

  @override
  String get gitUiGitRefusesRemovalIfThereAreLocalChangesUntrackedFiles =>
      'Git حذف را رد می کند اگر تغییرات محلی، فایل های ردیابی نشده یا یک قفل وجود داشته باشد.';

  @override
  String get gitUiDiscardLocalWorktreeContentsAndRemove =>
      'حذف محتوای محلی و حذف آن';

  @override
  String get gitUiRemoveCleanWorktree2 => 'پاک کردن کارگر';

  @override
  String
  get gitUiExplicitlyRecurseIntoNestedSubmodulesForUpdatesSynchronization =>
      'به صراحت به زیرمجموعه های نست شده برای به روز رسانی / همگام سازی بازگردید';

  @override
  String get gitUiNoRecordedSubmodules => 'هیچ زیرمجموعه ثبت نشده';

  @override
  String get gitUiNotInitialized => 'آغاز نشده';

  @override
  String gitUiParentGitlinkArg0CheckedOutArg1(String arg0, String arg1) {
    return 'اشاره‌گر زیرماژول در والد: $arg0\nنسخهٔ فعال: $arg1\n';
  }

  @override
  String get gitUiDirtyNestedRepository => 'ذخیره سازی کثیف کثیف';

  @override
  String get gitUiCleanNestedRepository => 'تمیز کردن ذخیره سازی';

  @override
  String get gitUiNestedStatusUnavailable => 'وضعیت ناشناخته در دسترس';

  @override
  String get gitUiEnterNestedRepository => 'ورود به رستوران';

  @override
  String get gitUiInitializeConfiguration => 'ابتدا تنظیمات';

  @override
  String get gitUiUpdateToParentSRecordedCommit =>
      'به روز رسانی به ثبت نام پدر و مادر...';

  @override
  String get gitUiFollowConfiguredRemoteBranch =>
      'از شاخه های دوردست تنظیم شده پیروی کنید';

  @override
  String get gitUiSynchronizeConfiguredURLs => 'URL ها را همگام سازی کنید.';

  @override
  String get gitUiStageCurrentSubmodulePointerInParent =>
      'مرحله فعلی شاخص زیرمجموعه در پدر و مادر';

  @override
  String get gitUiParentAndSubmoduleCommitsPushesAndDirtyStateRemainSeparate =>
      'پدر و مادر و زیرمجموعه ها، فشارها و وضعیت کثیف از هم جدا می شوند. مرور آنها را آغاز یا به روز نمی کند.';

  @override
  String gitUiFetchAndCheckOutTheConfiguredRemoteBranchSCommit(String arg0) {
    return 'فشرده شوید و بررسی کنید که شاخه از راه دور تنظیم شده است. این متفاوت از gitlink ثبت شده والدین است. Recursive: $arg0.';
  }

  @override
  String gitUiInitializeAsNeededAndCheckOutExactlyArg0RecursiveArg1(
    String arg0,
    String arg1,
  ) {
    return 'در صورت نیاز مقداردهی اولیه کنید و دقیقاً نسخهٔ $arg0 را فعال کنید. بازگشتی: $arg1.';
  }

  @override
  String gitUiApplyTheReviewedSubmoduleConfigurationOperationRecursiveArg0(
    String arg0,
  ) {
    return 'این کار را انجام دهید: $arg0.';
  }

  @override
  String get gitUiApplySubmoduleOperation => 'استفاده از زیرمجموعه';

  @override
  String get gitUiInspectARecordedRevisionOrCreateARecoveryBranchReflog =>
      'بازرسی یک بازنگری ضبط شده یا ایجاد یک شاخه بازسازی. Reflog به طور خودسرانه محتوای ناخوشایند یا ناخوشایند را باز نمی گرداند.';

  @override
  String get gitUiSelectAReflogEntry => 'گزینه Reflog را انتخاب کنید';

  @override
  String get gitUiPreviousPage => 'صفحه قبلی';

  @override
  String get gitUiNextPage => 'صفحه بعدی';

  @override
  String get gitUiRecoveryBranchName => 'نام شاخه بازسازی';

  @override
  String gitUiCreatesABranchAtArg0WorkingFilesAndTheCurrent(String arg0) {
    return 'ایجاد شاخه در $arg0؛ فایل های کاری و شاخه فعلی بدون تغییر است.';
  }

  @override
  String get gitUiCreateRecoveryBranch => 'بازسازی بخش بازسازی...';

  @override
  String get gitUiReadOnlyRecoverySnapshot => 'خواندن فقط بهبودی snapshot';

  @override
  String get gitUiInspectSnapshot => 'بررسی snapshot...';

  @override
  String get gitUiReviewReset => 'بازبینی بازنشانی…';

  @override
  String gitUiPageArg0(String arg0) {
    return 'صفحه $arg0';
  }

  @override
  String get gitUiAGitTextHistoryMustOwnItsEditableField =>
      'یک تاریخچه متن Git باید دارای میدان ویرایش آن باشد.';

  @override
  String get gitUiEditHEADIndexWorkingTree =>
      'ویرایش HEAD | نمایه | درخت کاری…';

  @override
  String
  get gitUiTheReviewedIndexOrWorkingContentChangedRefreshThisComparison =>
      'شاخص مورد بررسی یا محتوای کار تغییر کرده است.این مقایسه را قبل از ردیف باز کنید.';

  @override
  String get gitUiRefreshComparison => 'مقایسه تمیز';

  @override
  String get gitUiPreviousChangedFile => 'قبلی تغییر فایل';

  @override
  String get gitUiNextChangedFile => 'بعدی تغییر فایل';

  @override
  String get gitUiPreviousDifference => 'تفاوت قبلی';

  @override
  String get gitUiNextDifference => 'بعدی تفاوت';

  @override
  String get gitUiComparisonMode => 'روش مقایسه';

  @override
  String get gitUiSideBySide => 'طرف به طرف';

  @override
  String get gitUiUnified => 'اتحاد';

  @override
  String get gitUiDiffDisplayOptions => 'گزینه های نمایش دیف';

  @override
  String get gitUiWrap => 'شکستن سطر';

  @override
  String get gitUiWords => 'کلمات';

  @override
  String get gitUiCollapseContext => 'جمع کردن زمینه';

  @override
  String get gitUiIgnoreWhitespace => 'نادیده گرفتن فضای سفید';

  @override
  String get gitUiSearchComparison => 'جستجو مقایسه';

  @override
  String get gitUiSearch => 'جستجو';

  @override
  String get gitUiCloseSearch => 'جستجو نزدیک';

  @override
  String get gitUiStagingActions => 'عملیات نمایه';

  @override
  String get gitUiStagingActions2 => 'عملیات نمایه…';

  @override
  String get gitUiUnstageSelectedChangedLines =>
      'برداشتن خط‌های تغییرکردهٔ انتخابی از نمایه';

  @override
  String get gitUiStageSelectedChangedLines =>
      'افزودن خط‌های تغییرکردهٔ انتخابی به نمایه';

  @override
  String get gitUiUnstageWholeFile => 'برداشتن کل پرونده از نمایه';

  @override
  String get gitUiStageWholeFile => 'افزودن کل پرونده به نمایه';

  @override
  String gitUiArg0WhitespaceOnlyChangedLinesHiddenShowExactChanges(
    String arg0,
  ) {
    return '$arg0 whitespace-only changed lines hidden · نمایش تغییرات دقیق';
  }

  @override
  String gitUiArg0ChangedLinesSelectedDisplaySettingsNeverAlterTheStaged(
    String arg0,
  ) {
    return '$arg0 خط تغییریافته انتخاب شده است.';
  }

  @override
  String get gitUiReadOnlyComparisonCopyTextOrAdjustDisplaySettings =>
      'مقایسهٔ فقط‌خواندنی · متن را کپی کنید یا نمایش را تنظیم کنید.';

  @override
  String get gitUiNoFinalNewline => ' · هیچ خبر نهایی';

  @override
  String gitUiArg0Arg1Arg2BytesArg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0 · $arg1 · $arg2 بایت$arg3';
  }

  @override
  String get gitUiTextComparisonIsUnavailableForTheseContents =>
      'مقایسه متن برای این محتوا در دسترس نیست.';

  @override
  String get gitUiThisComparisonExceedsTheBoundedTextReviewLimitTheContents =>
      'این مقایسه از حد محدود بررسی متن فراتر می رود.محتویات یکسان اعلام نشده است.';

  @override
  String get gitUiTheComparedContentsAreIdentical =>
      'محتوای مقایسه شده یکسان است.';

  @override
  String get gitUiUnstage => 'بی اعتمادی';

  @override
  String get gitUiStage => 'مرحله';

  @override
  String gitUiArg0ChangedLine(String arg0) {
    return '$arg0 تغییر خط';
  }

  @override
  String get gitUiContext => 'زمینه';

  @override
  String get gitUiExpandUnchangedContext => 'گسترش یک زمینه غیر قابل تغییر';

  @override
  String get gitUiUnstageThisHunk => 'برداشتن این قطعه از نمایه';

  @override
  String get gitUiStageThisHunk => 'افزودن این قطعه به نمایه';

  @override
  String gitUiEditStagedContentArg0(String arg0) {
    return 'ویرایش محتوا · $arg0';
  }

  @override
  String get gitUiWritingReviewedIndexResult =>
      'نوشته هایی با برچسب Index Results';

  @override
  String get gitUiHead => 'HEAD';

  @override
  String get gitUiIndex => 'نمایه';

  @override
  String get gitUiWorkingTree => 'درخت کاری';

  @override
  String gitUiHeadArg0(String arg0) {
    return 'HEAD · $arg0';
  }

  @override
  String get gitUiIndexEditableUTF8Blob => 'شاخص · ویرایش UTF-8 blob';

  @override
  String get gitUiUndo => 'واگرد';

  @override
  String get gitUiRedo => 'انجام دوباره';

  @override
  String get gitUiReloadIndexReview => 'بازنگری شاخص ها؟';

  @override
  String get gitUiReloadTheCurrentHEADIndexAndWorkingVersionsThisReplaces =>
      'نسخه‌های کنونی HEAD، نمایه و فایل کاری دوباره بارگیری می‌شوند. پیش‌نویس ذخیره‌نشدهٔ ویرایشگر نمایه جایگزین می‌شود.';

  @override
  String get gitUiReplaceDraftAndReload => 'جایگزین طرح و بارگذاری مجدد';

  @override
  String get gitUiReloadVersions => 'دانلود نسخه های...';

  @override
  String get gitUiWriteEditedResultToThisIndexEntry =>
      'نوشتن نتایج ویرایش شده به این ورودی شاخص';

  @override
  String get gitUiWorkingFilesRemainOnDiskReviewTheEditedIndexBefore =>
      'فایل های کار در دیسک باقی می ماند. بررسی شاخص ویرایش شده قبل از اعمال.';

  @override
  String get gitUiReviewIndexTextFormatChanges => 'تغییرات در فهرست متن';

  @override
  String gitUiUpdateOnlyTheReviewedIndexEntryForArg0Arg1(
    String arg0,
    String arg1,
  ) {
    return 'به روز رسانی فقط ورودی شاخص مورد بررسی برای $arg0. $arg1';
  }

  @override
  String get gitUiWriteReviewedIndexResult => 'نتایج شاخص بررسی شده';

  @override
  String get gitUiTheEditedResultChangedDuringFormatReviewReviewItAgain =>
      'نتایج ویرایش شده در طول بررسی فرمت تغییر کرده است.';

  @override
  String get gitUiSynchronizeScrolling => 'همگام سازی اسکریپت';

  @override
  String get gitUiReadOnlyRevisionContent => 'خواندن فقط محتوای اصلاحی';

  @override
  String get gitUiEditableIndexContent => 'محتوای شاخص';

  @override
  String get gitUiTheRequestedRevisionIsOutsideTheCurrentFiltersResetFilters =>
      'ویزای مورد نظر خارج از فیلترهای فعلی است ویزای مجدد برای افشای آن.';

  @override
  String get gitUiFilterLog => 'فیلتر Log';

  @override
  String get gitUiFilters => 'فیلترها...';

  @override
  String gitUiFiltersCount(String count) {
    return 'فیلترها ($count)';
  }

  @override
  String get gitUiMessage => 'پیام…';

  @override
  String get gitUiAuthor => 'نویسنده…';

  @override
  String get gitUiPath => 'مسیر...';

  @override
  String get gitUiDate => 'تاریخ...';

  @override
  String get gitUiMessageFilter => 'پیام فیلتر';

  @override
  String get gitUiAuthorFilter => 'نویسنده فیلتر';

  @override
  String get gitUiPathFilter => 'فیلتر مسیر';

  @override
  String get gitUiMessage2 => 'پیام';

  @override
  String get gitUiAuthor2 => 'نویسنده';

  @override
  String get gitUiPath2 => 'مسیر';

  @override
  String get gitUiDateFilter => 'فیلتر بر اساس تاریخ…';

  @override
  String get gitUiResetFilters => 'فیلترهای بازسازی';

  @override
  String get gitUiRefreshLog => 'تمیز کردن رگ';

  @override
  String get gitUiGoToCommitReference =>
      'به یاد داشته باشید که در این مورد / ارجاع ...';

  @override
  String get gitUiBackToHEAD => 'بازگشت به HEAD';

  @override
  String get gitUiOrderedCherryPick => 'گزینش ثبت‌ها به ترتیب مشخص';

  @override
  String gitUiReviewCherryPickArg0(String arg0) {
    return 'بررسی چرمی ($arg0) ...';
  }

  @override
  String get gitUiCompareTwoSelectedRevisions => 'مقایسه دو بررسی انتخاب شده';

  @override
  String get gitUiToggleBranchesPane => 'برچسب های ارشیو: پان';

  @override
  String get gitUiFilterBranchesAndTags => 'فیلتر شاخه ها و برچسب ها';

  @override
  String gitUiCommitArg0(String arg0) {
    return 'دانلود نرم افزار $arg0';
  }

  @override
  String get gitUiCommitDetails => 'جزئیات کامیت';

  @override
  String gitUiReferenceArg0(String arg0) {
    return 'بایگانی برچسب ها: $arg0';
  }

  @override
  String get gitUiSelectThisCommit => 'انتخاب این ثبت';

  @override
  String get gitUiBranchOrTag => 'شاخه یا برچسب';

  @override
  String get gitUiAllReferences => 'همه ارجاعات';

  @override
  String get gitUiLocal => 'محلی';

  @override
  String get gitUiRemote => 'مخزن دوردست';

  @override
  String get gitUiTags => 'برچسب‌ها';

  @override
  String get gitUiNoCommitsMatchTheCurrentFilters =>
      'هیچ تعهدی با فیلترهای فعلی مطابقت ندارد.';

  @override
  String get gitUiObjectID => 'موضوع ID';

  @override
  String get gitUiSubjectReferences => 'موضوع / ارجاع';

  @override
  String get gitUiDate2 => 'تاریخ';

  @override
  String get gitUiGitCommits => 'ثبت‌های Git';

  @override
  String get gitUiParents => 'ثبت‌های والد';

  @override
  String gitUiArg0Parents(String arg0) {
    return '$arg0 والدین';
  }

  @override
  String get gitUiLoadMoreCommits => 'اضافه کردن تعهدات';

  @override
  String get gitUiLoadingChangedFiles => 'دانلود فایل های تغییر یافته';

  @override
  String get gitUiNoChangedFiles => 'فایل های تغییر نکرده';

  @override
  String get gitUiSelectACommit => 'انتخاب یک تعهد';

  @override
  String gitUiCompareParentArg0Arg1(String arg0, String arg1) {
    return 'مقایسه پدر و مادر $arg0: $arg1';
  }

  @override
  String get gitUiChangedFiles => 'پرونده‌های تغییرکرده';

  @override
  String gitUiAuthorArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'نویسنده: $arg0 <$arg1> $arg2';
  }

  @override
  String gitUiCommitterArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'ثبت‌کننده: $arg0 <$arg1>\n$arg2';
  }

  @override
  String get gitUiShallowPartialBoundaryAParentObjectIsUnavailable =>
      'محدوده شلوغ / جزئی: یک موضوع مادری در دسترس نیست.';

  @override
  String get gitUiParentIsOutsideThisPageOrAShallowBoundary =>
      'پدر و مادر خارج از این صفحه یا یک مرز ضعیف هستند.';

  @override
  String gitUiParentArg0(String arg0) {
    return 'ثبت والد $arg0';
  }

  @override
  String get gitUiCommitActions => 'اقدامات متعهد...';

  @override
  String get gitUiEmptyTree => 'درخت خالی';

  @override
  String get gitUiCreateBranch2 => 'ایجاد شاخه';

  @override
  String get gitUiCreateTag => 'ایجاد برچسب';

  @override
  String get gitUiCompareRevisions => 'مقایسه بررسی ها';

  @override
  String get gitUiOpenSnapshot => 'snapshot باز';

  @override
  String get gitUiRevertCommit => 'بازگشت به تعهد';

  @override
  String get gitUiInteractiveRebaseAfterThisBoundary =>
      'تبادل نظر پس از این مرز';

  @override
  String get gitUiResetCurrentBranch => 'بازنشانی شاخهٔ فعلی';

  @override
  String get gitUiGoToCommitReference2 => 'به تعهد / ارجاع';

  @override
  String get gitUiEnterACommitIDOrReferenceToRevealInLog =>
      'وارد کردن یک ID یا مرجع برای افشای در سوابق.';

  @override
  String get gitUiTheRequestedRevisionIsUnavailable =>
      'بازنگری درخواست شده در دسترس نیست.';

  @override
  String
  get gitUiRepositoryMetadataIsReadOnlyBranchInspectionAndComparisonRemain =>
      'داده های ذخیره سازی فقط خوانده می شود.مراجعه شاخه و مقایسه در دسترس باقی می ماند.';

  @override
  String get gitUiWorkingFilesAreUnavailableOrReadOnlyBranchSwitchingAnd =>
      'فایل های کاری در دسترس نیستند یا فقط خوانده می شوند.تبدیل شاخه و ادغام در دسترس نیستند.';

  @override
  String get gitUiSearchBranchesAndTags => 'جست‌وجوی شاخه‌ها و برچسب‌ها';

  @override
  String get gitUiNewBranch => 'شاخهٔ جدید…';

  @override
  String get gitUiLocalBranches => 'شاخه‌های محلی';

  @override
  String get gitUiRemoteBranches => 'شاخه‌های دوردست';

  @override
  String gitUiTracksArg0(String arg0) {
    return 'تریلر $arg0';
  }

  @override
  String gitUiCheckedOutAtArg0(String arg0) {
    return 'بررسی در $arg0';
  }

  @override
  String get gitUiRefreshingBranchMetadata => 'فایلهای خنک کننده';

  @override
  String gitUiSwitchToArg0(String arg0) {
    return 'دانلود نرم افزار $arg0';
  }

  @override
  String get gitUiOpenOccupiedWorktree => 'کارگاه باز اشغالگر';

  @override
  String get gitUiCreateLocalTrackingBranch => 'ایجاد یک شاخه ردیابی محلی';

  @override
  String get gitUiCompareToCurrentHEAD => 'مقایسه با HEAD فعلی';

  @override
  String get gitUiMergeIntoCurrentBranch => 'در حال حاضر در بخش...';

  @override
  String get gitUiRename => 'نام...';

  @override
  String get gitUiChangeUpstream => 'تغییر در ارتقاء...';

  @override
  String get gitUiDelete => 'حذف...';

  @override
  String get gitUiDeleteFromRemote => 'حذف از فاصله...';

  @override
  String gitUiActionsForArg0(String arg0) {
    return 'بازی $arg0';
  }

  @override
  String get gitUiLocalBranchName => 'نام شاخه محلی';

  @override
  String gitUiCreateAtArg0TheNewBranchWillBeCheckedOut(String arg0) {
    return 'ایجاد در $arg0. شاخه جدید بررسی خواهد شد.';
  }

  @override
  String gitUiTheLocalBranchWillTrackArg0AndBeCheckedOut(String arg0) {
    return 'شاخه محلی $arg0 را ردیابی می کند و بررسی می شود.';
  }

  @override
  String get gitUiChooseRemoteForDeletion => 'انتخاب فاصله برای حذف';

  @override
  String get gitUiDeleteRemoteReference => 'حذف مرجع از راه دور';

  @override
  String gitUiMergeArg0IntoArg1(String arg0, String arg1) {
    return 'ترکیب $arg0 به $arg1';
  }

  @override
  String gitUiRenameArg0(String arg0) {
    return 'نام : $arg0';
  }

  @override
  String gitUiUpstreamForArg0(String arg0) {
    return 'دانلود بازی $arg0';
  }

  @override
  String get gitUiNoUpstream => 'بدون بالادست';

  @override
  String gitUiDeleteArg0(String arg0) {
    return 'حذف $arg0؟';
  }

  @override
  String gitUiArg0TargetArg1LocalDeletionOnlyAnUnmergedBranchIs(
    String arg0,
    String arg1,
  ) {
    return '$arg0 هدف از حذف محلی $arg1 تنها.';
  }

  @override
  String get gitUiDelete2 => 'حذف';

  @override
  String gitUiDeleteUnmergedBranchArg0(String arg0) {
    return 'از بین بردن شاخه های ناشناخته $arg0؟';
  }

  @override
  String gitUiArg0GitReportsThisBranchIsNotFullyMergedExplicitly(String arg0) {
    return '$arg0 Git گزارش این شاخه به طور کامل ادغام نشده است. به وضوح پس از بررسی تعهدات آن، مرجع محلی را حذف کنید؛ کپی های از راه دور تغییر نمی کنند.';
  }

  @override
  String get gitUiDeleteUnmergedLocalBranch => 'حذف شاخه های محلی ناپایدار';

  @override
  String gitUiDestinationArg0Arg1(String arg0, String arg1) {
    return 'مقصد: $arg0 · $arg1';
  }

  @override
  String get gitUiSourceBranchOrTag => 'منبع شاخه یا برچسب';

  @override
  String get gitUiMergePolicy => 'سیاست ترکیبی';

  @override
  String get gitUiFastForwardWhenPossible => 'در صورت امکان به جلو حرکت کنید';

  @override
  String get gitUiAlwaysCreateAMergeCommit => 'همیشه یک تعهد مشترک ایجاد کنید';

  @override
  String get gitUiFastForwardOnly => 'فقط به جلو';

  @override
  String get gitUiSquashIntoStagedChanges => 'تغییر در مرحله مرحله ای';

  @override
  String get gitUiStopBeforeCreatingTheMergeCommit =>
      'قبل از ایجاد ترکیب متوقف شوید';

  @override
  String get gitUiFastForwardIsDisabledSoHEADCannotMoveBeforeReview =>
      'پیش‌روی سریع غیرفعال است تا HEAD پیش از بازبینی جابه‌جا نشود.';

  @override
  String get gitUiLeavesStagedChangesForASeparateCommitThisIsNot =>
      'تغییرات مرحله ای برای یک تعهد جداگانه؛ این یک ادغام مداوم نیست.';

  @override
  String get gitUiConflictsRemainAvailableInTheSharedResolutionWorkspace =>
      'اختلافات در فضای کاری حل و فصل مشترک در دسترس باقی می ماند.';

  @override
  String get gitUiAddRemote => 'اضافه کردن فاصله...';

  @override
  String gitUiFetchArg0PushArg1(String arg0, String arg1) {
    return 'فشرده سازی: $arg0 Push: $arg1';
  }

  @override
  String get gitUiRemoveRemote => 'از راه دور...';

  @override
  String get gitUiChangeFetchURL => 'تغییر در URL...';

  @override
  String get gitUiAddPushDestination => 'اضافه کردن مقصد...';

  @override
  String get gitUiRemovePushDestination => 'هدف قرار دادن فشار...';

  @override
  String gitUiManageArg0(String arg0) {
    return 'مدیریت $arg0';
  }

  @override
  String get gitUiRemoteName => 'نام دور';

  @override
  String get gitUiNewRemoteName => 'نام دوردست جدید';

  @override
  String get gitUiRepositoryURLOrLocalSource => 'URL یا منبع محلی';

  @override
  String get gitUiEnterTheExactReviewedDestinationToRemove =>
      'وارد مقصد دقیق مورد بررسی برای حذف.';

  @override
  String get gitUiCredentialsAreSuppliedByConfiguredHelpersOrAPrivatePrompt =>
      'اعتبارات توسط دستیاران تنظیم شده یا یک پمپ خصوصی ارائه می شود.';

  @override
  String gitUiRemoveRemoteArg0(String arg0) {
    return 'حذف از راه دور $arg0؟';
  }

  @override
  String
  get gitUiRemovesLocalRemoteConfigurationAndTrackingReferencesItDoesNot =>
      'حذف تنظیمات از راه دور محلی و ردیابی ارجاعات. آن را حذف ذخیره سازی سرور نیست.';

  @override
  String get gitUiRemoveRemote2 => 'حذف فاصله';

  @override
  String get gitUiCommitScopeEntireRepository =>
      'بایگانی برچسب ها: کل ذخیره سازی';

  @override
  String get gitUiCachedTracking => 'ردیابی پنهان';

  @override
  String get gitUiAmendLastCommit => 'اصلاح آخرین ثبت';

  @override
  String get gitUiConfiguredHooksAndSigningAreRespected =>
      'تگ ها و امضاها مورد احترام قرار می گیرند.';

  @override
  String get gitUiRewritesTheSelectedHEADCommitRemoteTrackingCannotProveIt =>
      'ثبت انتخاب‌شدهٔ HEAD را بازنویسی می‌کند. ردیابی دوردست ثابت نمی‌کند که منتشر نشده است.';

  @override
  String get gitUiRepository => 'مخزن';

  @override
  String gitUiDetachedArg0(String arg0) {
    return 'دانلود بازی $arg0';
  }

  @override
  String get gitUiLog => 'تاریخچه';

  @override
  String get gitUiRepositoryActions => 'عملیات مخزن';

  @override
  String gitUiCachedTrackingUpstreamAheadAheadBehindBehind(
    String upstream,
    String ahead,
    String behind,
  ) {
    return 'ردیابی ذخیره‌شده · $upstream · $ahead جلو · $behind عقب';
  }

  @override
  String get gitUiBareRepositoryNoWorkingTreeOpenLogToInspectIts =>
      'فقط ذخیره سازی · هیچ درخت کار. باز کردن سوابق برای بررسی تاریخچه آن.';

  @override
  String get gitUiReadOnlyRepositoryStagingAndCommitsAreUnavailable =>
      'فقط خواندن ذخیره سازی · ردیابی و تعهدات در دسترس نیست.';

  @override
  String get gitUiRepositoryStatusUnavailable =>
      'وضعیت ذخیره سازی غیر قابل دسترس';

  @override
  String gitUiAmendRevision(String revision) {
    return 'تغییر $revision';
  }

  @override
  String get gitUiAddSignOffTrailer => 'افزودن پایان‌نوشت تأیید';

  @override
  String get gitUiUseConfiguredSigningPolicy =>
      'استفاده از سیاست ثبت نام تنظیم شده';

  @override
  String get gitUiCryptographicallySignThisCommit =>
      'به صورت رمزگذاری شده این تعهد را امضا کنید.';

  @override
  String get gitUiDoNotSignThisCommit => 'این تعهد را امضا نکنید';

  @override
  String get gitUiRecentCommitMessages => 'پیام های اخیر...';

  @override
  String get gitUiUseConfiguredCommitTemplate => 'استفاده از قالب های متعهد...';

  @override
  String get gitUiAuthorIdentityAndConfiguredHooks =>
      'هویت نویسنده و هویت پیکربندی...';

  @override
  String get gitUiDraftMessage => 'برنامه پیام...';

  @override
  String get gitUiCommitOptions => 'گزینه‌های ثبت';

  @override
  String gitUiDraftRetainedInMemorySavingItFailedArg0(String arg0) {
    return 'طراحی در حافظه حفظ شده؛ نجات آن شکست خورده است.$arg0';
  }

  @override
  String get gitUiCommitMessage => 'پیام ثبت';

  @override
  String get gitUiGitOperationInProgress => 'عملیات در حال پیشرفت است';

  @override
  String get gitUiCancel => 'لغو';

  @override
  String get gitUiAmendStaged => 'تغییرات در مرحله';

  @override
  String gitUiCommitStagedCount(String count) {
    return 'ثبت تغییرات آماده‌شده ($count)';
  }

  @override
  String get gitUiCommitAndPush => 'ثبت و ارسال';

  @override
  String get gitUiNoReadableCommitTemplateIsConfigured =>
      'هیچ قالبی برای خواندن تنظیم نشده است.';

  @override
  String get gitUiCommitIdentityAndHooks => 'تعهد به هویت و هاکس';

  @override
  String get gitUiRecentMessages => 'پیام های اخیر';

  @override
  String get gitUiReplaceMessageDraft => 'جایگزین کردن طرح پیام؟';

  @override
  String get gitUiReplaceTheExistingCommitMessageWithTheSelectedMessage =>
      'آیا پیامی را با پیامی که انتخاب کرده اید جایگزین کنید؟';

  @override
  String get gitUiReplaceDraft => 'جایگزین طرح';

  @override
  String gitUiLocalCommitArg0Exists(String arg0) {
    return 'کمیک محلی $arg0 وجود دارد.';
  }

  @override
  String gitUiLocalCommitArg0ExistsReviewLogBeforeAttemptingAnotherCommit(
    String arg0,
  ) {
    return '$arg0 وجود دارد. بررسی قبل از تلاش برای دیگر تعهد. طرح پیام حفظ شده است.';
  }

  @override
  String get gitUiCommitAuthorName => 'نام نویسنده';

  @override
  String get gitUiCommitAuthorEmail => 'ارسال ایمیل نویسنده';

  @override
  String get gitUiConfiguredDefault => 'فرآیند فرآیند';

  @override
  String get gitUiOpenpgp => 'OpenPGP';

  @override
  String gitUiSigningArg0Arg1(String arg0, String arg1) {
    return 'امضا: $arg0 · $arg1';
  }

  @override
  String gitUiConfiguredHooksArg0(String arg0) {
    return 'برچسب ها: $arg0';
  }

  @override
  String get gitUiASignOffTrailerIsAStatementInTheMessage =>
      'پایان‌نوشت تأیید، بیانی در پیام است و با امضای رمزنگاری‌شده تفاوت دارد. هویت فقط در تنظیمات محلی این مخزن ذخیره می‌شود؛ پیش‌نویس حفظ می‌شود.';

  @override
  String get gitUiSaveRepositoryIdentity => 'حفظ هویت ذخیره سازی';

  @override
  String get gitUiStaged => 'آمادهٔ ثبت';

  @override
  String get gitUiUntracked => 'ردیابی‌نشده';

  @override
  String get gitUiUnstaged => 'آماده‌نشده';

  @override
  String get gitUiConflicts => 'تعارض‌ها';

  @override
  String get gitUiNoChanges => 'تغییری وجود ندارد';

  @override
  String get gitUiRepositoryChangeTree => 'تغییر درخت';

  @override
  String get gitUiChanges => 'تغییرات';

  @override
  String gitUiGroupCount(String group, String count) {
    return '$group ($count)';
  }

  @override
  String get gitUiExpand => 'گسترش';

  @override
  String get gitUiCollapse => 'سقوط';

  @override
  String get gitUiUnstageFile => 'برداشتن پرونده از نمایه';

  @override
  String get gitUiStageFile => 'افزودن پرونده به نمایه';

  @override
  String get gitUiExpandGroup => 'گروه گسترش';

  @override
  String get gitUiCollapseGroup => 'گروه سقوط';

  @override
  String get gitUiReviewDifference => 'بررسی تفاوت';

  @override
  String get gitUiUnstageSelectedFiles => 'برداشتن پرونده‌های انتخابی از نمایه';

  @override
  String get gitUiStageSelectedFiles => 'افزودن پرونده‌های انتخابی به نمایه';

  @override
  String get gitUiFileHistoryAndBlame => 'تاریخچه و مقصر...';

  @override
  String get gitUiDeleteUntrackedFile => 'حذف فایل های غیر قابل ردیابی';

  @override
  String get gitUiDiscardUnstagedChange =>
      'تغییرات ناپایدار را از دست ندهید...';

  @override
  String get gitUiFileHistory => 'تاریخچهٔ پرونده';

  @override
  String gitUiDiscardUnstagedArg0(String arg0) {
    return 'دانلود بازی $arg0';
  }

  @override
  String gitUiArg0BytesArg1ReplacesWorkingContentWithTheIndexOr(
    String arg0,
    String arg1,
  ) {
    return 'بایت های $arg0 · $arg1 محتوای کار را با شاخص جایگزین می کند یا این فایل ردیابی نشده را حذف می کند.';
  }

  @override
  String get gitUiDeleteUntrackedFile2 => 'حذف فایل های غیر قابل ردیابی';

  @override
  String get gitUiDiscardWorkingChange => 'عدم تغییر شغل';

  @override
  String gitUiDeleteREMOTEReferenceArg0(String arg0) {
    return 'حذف مرجع REMOTE $arg0';
  }

  @override
  String get gitUiThisRemovesTheReferenceOnEveryActualPushDestinationListed =>
      'این امر مرجع هر مقصد واقعی را که در زیر ذکر شده است حذف می کند. شاخه های محلی / برچسب ها حفظ می شوند. راهنمایی های پیش بینی شده توسط این بررسی تعیین می شود.';

  @override
  String get gitUiReferenceDoesNotExist => 'ارجاع وجود ندارد';

  @override
  String gitUiArg0ExpectedTipArg1(String arg0, String arg1) {
    return '$arg0 توصیه: $arg1';
  }

  @override
  String get gitUiRemoteDeletionCompleted => 'حذف از راه دور به پایان رسید.';

  @override
  String gitUiDeleteArg0FromTheRemote(String arg0) {
    return 'حذف $arg0 از راه دور؟';
  }

  @override
  String get gitUiTheExactDestinationTipsShownAboveWillBeRemovedAny =>
      'راهنمای دقیق مقصد که در بالا نشان داده شده حذف خواهد شد. هر گونه تغییر راهنمای از راه دور عملیات را برای بررسی بعدی متوقف می کند.';

  @override
  String get gitUiReviewAndDeleteFromRemote => 'بررسی و حذف از راه دور';

  @override
  String get gitUiDestinationReference => 'مرجع مقصد';

  @override
  String get gitUiReviewDestinations => 'بررسی مقصد';

  @override
  String get gitUiNewRemoteBranch => 'شاخه های دور';

  @override
  String gitUiArg0Arg1ExpectedArg2(String arg0, String arg1, String arg2) {
    return '$arg0\n$arg1 · مورد انتظار: $arg2';
  }

  @override
  String get gitUiADestinationHasCommitsThatAreUnavailableLocallyFetchThat =>
      'یک مقصد دارای تعهداتی است که در محلی در دسترس نیست. فیتچ که قبل از بررسی تاریخچه خروجی، مقصد را بررسی کرد.';

  @override
  String get gitUiFetchReviewedDestination => 'فیتچ مقصد بررسی شده';

  @override
  String get gitUiChooseADestinationAndReviewTheOutgoingCommits =>
      'یک مقصد را انتخاب کنید و قراردادهای خارج شده را بررسی کنید.';

  @override
  String get gitUiNoOutgoingCommits => 'هیچ تعهدی خارج نمی شود';

  @override
  String get gitUiSelectAnOutgoingCommit => 'انتخاب یک تعهد خارج';

  @override
  String get gitUiLoadMoreOutgoingCommits => 'تعهدات اضافی را انجام دهید';

  @override
  String get gitUiSetThisDestinationAsUpstream =>
      'این مقصد را به عنوان upstream تنظیم کنید';

  @override
  String get gitUiChooseExactTagsToPublish =>
      'برچسب های دقیق را انتخاب کنید تا منتشر شود';

  @override
  String get gitUiTagsNone => 'بایگانی برچسب ها: هیچ';

  @override
  String gitUiTagsArg0Selected(String arg0) {
    return 'برچسب ها: $arg0 انتخاب شده';
  }

  @override
  String gitUiPublishExactlyArg0(String arg0) {
    return 'بایگانی برچسب ها: $arg0';
  }

  @override
  String get gitUiPushCompletedTheLocalCommitRemainsAvailableInLog =>
      'فشار تمام شده است.مجموعه محلی در دسترس باقی می ماند.';

  @override
  String get gitUiForceRequiresTheExactDestinationTipsShownInThisReview =>
      'ارسال اجباری فقط با تطبیق دقیق سرِ مراجع مقصد با موارد این بازبینی مجاز است.';

  @override
  String get gitUiForceWithReviewedLease =>
      'با اجاره مجددا مورد بررسی قرار گرفت...';

  @override
  String get gitUiPush => 'ارسال';

  @override
  String get gitUiForcePushWithReviewedLeases =>
      'فشار با اجاره های بازنگری شده';

  @override
  String gitUiRewriteArg0OnlyIfEveryRemoteDestinationStillHasThe(String arg0) {
    return '$arg0 را فقط در صورتی که هر مقصد از راه دور هنوز نقطه دقیق بالا را داشته باشد، دوباره بنویسید.\n';
  }

  @override
  String get gitUiOtherPeopleMayAlreadyUseThisHistoryABackgroundFetch =>
      'ممکن است دیگران از این تاریخچه استفاده کنند. واکشی پس‌زمینه این شرط ایمنی را تجدید نمی‌کند.';

  @override
  String get gitUiForceWithLease => 'قدرت با اجاره';

  @override
  String
  get gitUiTheRemoteOutcomeIsUncertainReviewDestinationsAgainBeforeAnother =>
      'نتایج از راه دور ناشناخته است. بررسی مقصد دوباره قبل از فشار دیگر.';

  @override
  String gitUiParentArg0Arg1(String arg0, String arg1) {
    return 'ثبت والد $arg0 · $arg1';
  }

  @override
  String get gitUiRemoteToFetch => 'فاصله تا فیتش';

  @override
  String get gitUiPruneDeletedRemoteTrackingBranches =>
      'حذف شاخه های ردیابی از راه دور';

  @override
  String
  get gitUiFetchUpdatesRemoteTrackingInformationWithoutReplacingWorkingFiles =>
      'FETCH اطلاعات ردیابی از راه دور را بدون جایگزینی فایل های کاری به روز می کند.';

  @override
  String get gitUiFetch => 'واکشی';

  @override
  String get gitUiSourceRemote => 'منبع دور';

  @override
  String get gitUiSourceBranch => 'منبع شاخه';

  @override
  String get gitUiReviewedStrategy => 'استراتژی بررسی';

  @override
  String get gitUiMerge => 'ادغام';

  @override
  String get gitUiRebase => 'بازپایه‌گذاری';

  @override
  String get gitUiStopIfTheDestinationCannotFastForwardNeverMergeOr =>
      'اگر مقصد نمی تواند به سرعت به جلو حرکت کند، متوقف شود؛ هرگز ادغام یا عقب نشینی نکنید.';

  @override
  String get gitUiMergeWithAMergeCommitIncludingWhenFastForwardIs =>
      'ترکیب با یک تعهد ادغام، از جمله زمانی که سریع جلو امکان پذیر است.';

  @override
  String get gitUiMergeAllowFastForwardWhenPossible =>
      'به همین دلیل است که در صورت امکان به سرعت به جلو حرکت کنید.';

  @override
  String get gitUiRebaseLocalHistoryWhilePreservingLocalMergeCommits =>
      'تاریخ محلی را در حالی که حفظ تعهدات جمع آوری محلی بازگردانید.';

  @override
  String get gitUiRebaseLocalCommitsAsALinearHistory =>
      'به عنوان یک تاریخ خطی، رویکردهای محلی را رد کنید.';

  @override
  String get gitUiGitIsConfiguredForInteractiveRebaseSelectAPullStrategy =>
      'Git برای تخفیف تعاملی تنظیم شده است.در اینجا به صراحت یک استراتژی کشیدن را انتخاب کنید یا برای بررسی یک طرح، تخفیف را باز کنید.';

  @override
  String get gitUiUseReviewedOrdinaryRebaseForThisPull =>
      'استفاده از ربات معمولی برای این کشش';

  @override
  String get gitUiOptions => 'گزینه ها';

  @override
  String get gitUiAlwaysCreateAMergeCommitNoFastForward =>
      'همیشه یک تعهد مشترک ایجاد کنید (نه سریع)';

  @override
  String get gitUiPreserveLocalMergeCommits => 'حفظ تعهدات جمع آوری محلی';

  @override
  String get gitUiLocalChangesMayPreventPullReviewCommitThemOrExplicitly =>
      'تغییرات محلی ممکن است مانع از کشیدن شوند. بررسی / سفارش آنها و یا به صراحت ایجاد یک چرخش.';

  @override
  String get gitUiStashes => 'ذخیره‌های موقت';

  @override
  String get gitUiCreateOrReviewStash => 'ایجاد و یا بررسی Stash ...';

  @override
  String get gitUiPullWithSelectedStrategy => 'با استراتژی انتخاب شده';

  @override
  String get gitUiRepositoryURLOrLocalGitSource => 'URL یا منبع Git محلی';

  @override
  String get gitUiHttpsSSHOrLocalPath => 'HTTPS، SSH یا مسیر محلی';

  @override
  String get gitUiFolderToInitialize => 'بایگانی برچسب ها: initialize';

  @override
  String get gitUiFinalCloneDestination => 'مقصد کلون نهایی';

  @override
  String get gitUiChoose => 'انتخاب...';

  @override
  String get gitUiCreatesGitMetadataOnlyExistingFilesAreNotStagedOr =>
      'ایجاد فقط متادیت های Git. فایل های موجود در حال اجرا و یا انجام نمی شود.';

  @override
  String get gitUiTheFinalDestinationMustBeAbsentOrEmptyExistingUser =>
      'مقصد نهایی باید وجود نداشته باشد یا خالی باشد. داده‌های موجود کاربر هرگز بازنویسی نمی‌شوند.';

  @override
  String get gitUiInitialBranchBlankUsesEffectiveGitPolicy =>
      'شاخه اولیه · بلانک از سیاست های Git موثر استفاده می کند';

  @override
  String get gitUiSelectedBranchOptional => 'برچسب های ارشیو: انتخابی';

  @override
  String get gitUiExplicitlyInitializeUpdateSubmodulesRecursively =>
      'به طور صریح شروع / به روز رسانی زیر ماژول ها به طور تکراری';

  @override
  String get gitUiPreparingGitOperation => 'در حال آماده سازی عملیات...';

  @override
  String get gitUiThisAttemptCreated => 'این تلاش ایجاد شده است';

  @override
  String get gitUiTheDestinationExistedBeforeThisAttempt =>
      'هدف قبل از این تلاش وجود داشت:';

  @override
  String get gitUiTheDirectoryRemainsForInspectionReviewItBeforeAnotherClone =>
      'دایرکتوری برای بازرسی باقی مانده است. قبل از تلاش دیگر برای کلون، آن را بررسی کنید.';

  @override
  String get gitUiNoDestinationDirectoryRemains =>
      'هیچ دایرکتوری مقصد باقی نمانده است.';

  @override
  String get gitUiCancelProcess => 'لغو فرآیند';

  @override
  String get gitUiInitialize => 'مقداردهی اولیه';

  @override
  String get gitUiClone => 'همتاسازی';

  @override
  String get gitUiChooseNewBase => 'انتخاب پایهٔ جدید';

  @override
  String get gitUiChooseUpstreamBoundary => 'انتخاب مرز بالادست';

  @override
  String get gitUiNewBase => 'پایهٔ جدید';

  @override
  String get gitUiUpstreamBoundaryExcluded => 'مرز بالادست · مستثنا';

  @override
  String get gitUiSameAsUpstreamBoundary => 'همان مرز بالادست';

  @override
  String get gitUiChooseBranchTagOrCommit => 'انتخاب شاخه، برچسب یا ثبت…';

  @override
  String get gitUiUseUpstreamAsNewBase =>
      'استفاده از Upstream به عنوان پایه جدید';

  @override
  String get gitUiChooseAValidBranchTagOrCommitFromLog =>
      'یک شاخه معتبر را انتخاب کنید، برچسب گذاری کنید یا از Log وارد شوید.';

  @override
  String get gitUiTheFirstRetainedCommitInABranchBlockCannotSquash =>
      'اولین ثبت باقی‌مانده در بلوک شاخه نمی‌تواند squash یا fixup باشد؛ ثبت قبلی برای ادغام وجود ندارد.';

  @override
  String gitUiBranchBlockArg0(String arg0) {
    return 'بلوک شاخه $arg0\n';
  }

  @override
  String get gitUiRewordWillRequestANewMessage =>
      '[Reword یک پیام جدید درخواست خواهد کرد]\n';

  @override
  String get gitUiPlannedCommitMessages => 'برنامه ریزی برای ارسال پیام ها';

  @override
  String
  get gitUiOriginalCombinedMessagePreviewGitRequestsTheFinalRewordSquash =>
      'پیش نمایش پیام اصلی / ترکیبی · Git درخواست پیام های نهایی reword / squash';

  @override
  String gitUiResultArg0Arg1(String arg0, String arg1) {
    return 'دانلود بازی $arg0 $arg1';
  }

  @override
  String gitUiCurrentBranchBranch(String branch) {
    return 'شاخهٔ فعلی: $branch';
  }

  @override
  String get gitUiDetachedHEAD2 => 'HEAD جداشده';

  @override
  String
  get gitUiRebaseRewritesCommitIdentitiesRemoteTrackingInformationCannotProveHistory =>
      'بازپایه‌گذاری شناسهٔ ثبت‌ها را بازنویسی می‌کند. اطلاعات ردیابی دوردست ثابت نمی‌کند که تاریخچه هرگز منتشر نشده است.';

  @override
  String get gitUiIncludeRootCommits => 'شامل ثبت‌های ریشه';

  @override
  String get gitUiMergeCommits => 'تعهدات ترکیبی';

  @override
  String get gitUiFlattenHistory => 'خطی‌سازی تاریخچه';

  @override
  String get gitUiPreserveBranchStructure => 'حفظ ساختار شاخه‌ها';

  @override
  String get gitUiAutosquash => 'ادغام خودکار';

  @override
  String get gitUiPrepareGitPlan => 'آماده‌سازی برنامهٔ Git';

  @override
  String gitUiCommitsToReplayCount(String count) {
    return 'ثبت‌های قابل اعمال مجدد: $count';
  }

  @override
  String get gitUiIncludesAllRootCommitsReachableFromThisBranch =>
      'شامل تمام تعهدات ریشه ای که از این شاخه قابل دسترس هستند.';

  @override
  String gitUiCommitsAfterBoundaryWillBeReplayedOntoBaseTheBoundary(
    String boundary,
    String base,
  ) {
    return 'ثبت‌های پس از $boundary روی $base بازاجرا می‌شوند؛ خودِ ثبت مرزی شامل نمی‌شود.';
  }

  @override
  String get gitUiRoot => 'ریشه';

  @override
  String get gitUiGitBranchLabelResetMergeStructure =>
      'Git شاخه / برچسب / بازسازی / ساختار مخلوط';

  @override
  String get gitUiChooseAnExplicitOldBoundaryOrRootModeThenPrepare =>
      'یک حالت مرزی یا ریشه قدیمی را انتخاب کنید و سپس طرح را آماده کنید.';

  @override
  String get gitUiMoveUp => 'انتقال به بالا';

  @override
  String get gitUiMoveDown => 'انتقال به پایین';

  @override
  String get gitUiResetPlan => 'بازنشانی برنامه';

  @override
  String gitUiBranchBlockArg02(String arg0) {
    return ' · بلوک شاخه $arg0';
  }

  @override
  String get gitUiSelectACommitForDetailsAndChangedFiles =>
      'انتخاب سفارش برای جزئیات و فایل های تغییر یافته';

  @override
  String get gitUiPreviewCombinedCommitMessages => 'پیش نمایش پیامی مشترک...';

  @override
  String get gitUiAltMovesTheSelectedCommitUnrelatedBranchReferencesWillNot =>
      'Alt+ ↑/↓ حرکت می کند کمیته انتخاب شده.مراجعات شاخه غیر مرتبط به طور خودکار به روز نخواهد شد.';

  @override
  String get gitUiCancelPlan => 'برنامه لغو';

  @override
  String get gitUiStartReviewedRebase => 'بازپایه‌گذاری بازبینی‌شده شروع شود؟';

  @override
  String gitUiRewriteArg0PlannedCommitsOnArg1DroppedCommitsRemainVisibly(
    String arg0,
    String arg1,
  ) {
    return '$arg0 برنامه های برنامه ریزی شده را در $arg1 دوباره بنویسید.';
  }

  @override
  String get gitUiStartRebase => 'شروع بازپایه‌گذاری';

  @override
  String get gitUiNoContinuingGitOperation => 'بدون ادامه عملیات Git';

  @override
  String get gitUiStoppedForEditingAmend => ' · برای ویرایش / اصلاح متوقف شد';

  @override
  String get gitUiTheseAreUnmergedIndexEntriesPossiblyFromAStashApplication =>
      'اینها ورودی های شاخصی ناپایدار هستند، احتمالا از یک برنامه استش. گیت هیچ ادامه استش یا دستور انقراض ندارد.';

  @override
  String get gitUiEditTheWorkingFilesStageAndAmendTheCurrentCommit =>
      'فایل های کاری را ویرایش کنید، مرحله را تغییر دهید و تعهد فعلی را تغییر دهید، سپس این تخفیف را ادامه دهید.';

  @override
  String gitUiArg0Arg1UnmergedStagesArg2(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return '$arg0$arg1 · مرحله‌های ادغام‌نشدهٔ نمایه $arg2';
  }

  @override
  String get gitUiTheIndexHasNoUnresolvedEntries =>
      'این شاخص هیچ ورودی حل نشده ای ندارد.';

  @override
  String get gitUiKeepTheCurrentCommitAsAnEmptyCommit =>
      'تعهد فعلی را به عنوان تعهد خالی نگه دارید';

  @override
  String get gitUiTheRealIndexHasNoStagedChangesCreateAnExplicit =>
      'شاخص واقعی هیچ تغییری در مرحله ندارد. ایجاد یک تعهد صریح خالی، سپس ادامه ردیابی اگر آن را فعال باقی می ماند.';

  @override
  String get gitUiKeepEmptyCommit => 'بامامامامامامامامامامامامامامامام...';

  @override
  String get gitUiGitWillTryToReturnToTheOperationSStarting =>
      'Git تلاش می‌کند به نقطهٔ شروع عملیات برگردد. بازیابی محتوای قبلیِ خارج از نمایه، ردیابی‌نشده یا ذخیره‌نشده تضمین نمی‌شود.';

  @override
  String get gitUiSkipTheCurrentCommitAndContinueWithTheNextPlanned =>
      'تعهد فعلی را رها کنید و با تعهد بعدی برنامه ریزی کنید.';

  @override
  String
  get gitUiForgetThisOperationSBookkeepingWhileRetainingTheCurrentFiles =>
      'فراموش کردن ذخیره سازی این عملیات در حالی که ذخیره فایل های فعلی و شاخص.';

  @override
  String gitUiContinueArg0(String arg0) {
    return 'دانلود بازی $arg0';
  }

  @override
  String get gitUiReloadConflictVersions => 'دانلود نسخه های متناقض';

  @override
  String get gitUiReplaceTheUnsavedResultDraftWithTheCurrentWorkingFile =>
      'طرح نتایج ذخیره نشده را با فایل کار فعلی جایگزین کنید محتوای کار ذخیره شده حفظ می شود.';

  @override
  String get gitUiLoadingConflictVersions => 'نسخه های متناقض...';

  @override
  String get gitUiLoadingConflict => 'بارگیری درگیری';

  @override
  String get gitUiBaseLeft => 'پایه سمت چپ';

  @override
  String get gitUiBaseRight => 'پایه درست';

  @override
  String get gitUiNoBaseEntryForThisConflict =>
      'هیچ پایه ای برای این درگیری وجود ندارد.';

  @override
  String get gitUiAcceptEntireLeftFile => 'تمام فایل های چپ را می پذیریم.';

  @override
  String get gitUiAcceptEntireRightFile => 'پذیرش تمام پروندهٔ سمت راست…';

  @override
  String get gitUiPreviousConflictRegion => 'منطقه پیشین درگیری';

  @override
  String get gitUiNextConflictRegion => 'منطقه درگیری بعدی';

  @override
  String get gitUiManualResolution => 'رزولوشن دستی';

  @override
  String gitUiRegionArg0Arg1Arg2Reviewed(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return 'منطقه $arg0/$arg1 · $arg2 بررسی شده';
  }

  @override
  String
  get gitUiSourceAlignmentExceededTheTextComparisonLimitSourcePanesRemain =>
      'هماهنگی منبع از محدودیت مقایسه متن فراتر رفته است؛ پانل های منبع برای بررسی دستی در دسترس باقی می مانند.';

  @override
  String get gitUiAcceptLeftRegion => 'پذیرش منطقه چپ';

  @override
  String get gitUiAcceptRightRegion => 'منطقه مناسب را قبول کنید';

  @override
  String get gitUiKeepManualResultForRegion =>
      'نتایج دستی را برای منطقه حفظ کنید';

  @override
  String get gitUiApplyGitSNonConflictingChanges =>
      'آیا تغییرات غیر متناقض Git اعمال می شود؟';

  @override
  String get gitUiReplaceTheCurrentResultDraftWithGitSMergePreview =>
      'طرح نتایج فعلی را با پیش نمایش ترکیب Git جایگزین کنید.این نسخه نسخه های نتایج دستی را که ذخیره نشده اند، حذف می کند؛ فایل کار تا زمانی که ذخیره نشده است، تغییر نکرده است.';

  @override
  String get gitUiUseMergePreview => 'استفاده از پیش نمایش';

  @override
  String get gitUiApplyNonConflictingChanges =>
      'تغییراتی که غیرقابل تضاد است...';

  @override
  String get gitUiLeftSource => 'منبع چپ';

  @override
  String get gitUiResult => 'نتیجه';

  @override
  String get gitUiRightSource => 'منبع صحیح';

  @override
  String get gitUiStage2 => 'مرحله 2';

  @override
  String get gitUiStage3 => 'مرحله 3';

  @override
  String
  get gitUiConflictVersionsAreUnavailableRefreshToReviewTheirCurrentState =>
      'نسخه های درگیری در دسترس نیستند.برای بررسی وضعیت فعلی آنها، بازسازی کنید.';

  @override
  String get gitUiResultSavedToDiskTheIndexStillDeterminesWhetherThis =>
      'نتایج به دیسک ذخیره شده است.این شاخص هنوز هم تعیین می کند که آیا این فایل حل شده است.';

  @override
  String get gitUiSaveResultDraft => 'ذخیرهٔ پیش‌نویس نتیجه';

  @override
  String get gitUiApplyResultAndStageResolution =>
      'اعمال نتیجه و افزودن رفع تعارض به نمایه';

  @override
  String get gitUiResultEditableUTF8WorkingContent =>
      'نتایج · ویرایشگر UTF-8 محتوای کار';

  @override
  String get gitUiEditableConflictResult => 'نتیجه گیری درگیری';

  @override
  String gitUiLeftArg0Arg1RightArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'چپ: $arg0 · $arg1\nراست: $arg2 · $arg3';
  }

  @override
  String get gitUiChooseContentDeletionOrASubmoduleCommitExplicitlyNoBinary =>
      'انتخاب محتوا، حذف، و یا یک زیرمجموعه به صراحت انجام می شود.هیچ داده های باینری به عنوان متن ویرایش شده رمزگذاری نمی شود.';

  @override
  String get gitUiUseEntireLeftContent => 'استفاده از محتوای کامل...';

  @override
  String get gitUiUseEntireRightContent => 'استفاده از تمام محتوای سمت راست…';

  @override
  String get gitUiDeleteThisPath => 'این مسیر را حذف کنید...';

  @override
  String get gitUiResolvedSubmoduleCommit => 'حل و فصل زیرمجموع';

  @override
  String get gitUiStageThisExactGitlinkInTheParentThisDoesNot =>
      'این لینک دقیق را در مادربزرگ قرار دهید.این موضوع زیرمودول را بررسی یا انجام نمی دهد.';

  @override
  String get gitUiSetResolvedGitlink => 'راه حل Gitlink...';

  @override
  String gitUiBaseStageArg0(String arg0) {
    return 'پایه → مرحله $arg0';
  }

  @override
  String get gitUiTheResultWasEditedKeepTheManualResultOrSelect =>
      'نتایج ویرایش شده است.برای حفظ نتایج دستی یا انتخاب یک منطقه نامتغییر.';

  @override
  String gitUiApplyArg0Resolution(String arg0) {
    return 'راه‌حل «$arg0» اعمال شود؟';
  }

  @override
  String get gitUiStageTheChosenGitlinkCommitInTheParentTheSubmodule =>
      'مرحله انتخاب شده gitlink متعهد در مادربزرگ. چک کردن زیر ماژول و فایل های آن جایگزین نمی شود.';

  @override
  String gitUiReplacesTheEntireWorkingPathArg0AndStagesTheDecision(
    String arg0,
  ) {
    return 'جایگزین کل مسیر کار $arg0 و مرحله تصمیم گیری. محتوای کار فعلی و هر طرح نتیجه ناپدید خواهد شد.';
  }

  @override
  String get gitUiApplyEntireFileDecision => 'تصمیم گیری کل فایل';

  @override
  String get gitUiStageThisConflictResolution => 'آیا این مسئله حل اختلاف است؟';

  @override
  String gitUiUseTheEntireEditedResultAsArg0GitRecordsThe(
    String arg0,
    String arg1,
  ) {
    return 'استفاده از کل نتایج ویرایش شده به عنوان $arg0. Git ثبت مسیر حل شده در هنگام آن است. بررسی تمام محتوای مورد نظر اول.$arg1';
  }

  @override
  String get gitUiApplyAndStage => 'اعمال و افزودن به نمایه';

  @override
  String get gitUiReviewResultTextFormatChanges => 'بررسی نتایج متن تغییر فرمت';

  @override
  String get gitUiSaveReviewedResult => 'نتایج بررسی شده را ذخیره کنید';

  @override
  String
  get gitUiNativeGitTableAccessibilityIsUnavailableRetryAfterReconnectingThe =>
      'دسترسی به میز Git نادر در دسترس نیست پس از اتصال مجدد به برنامه بازگردانید.';

  @override
  String get gitUiSans => 'بدون';

  @override
  String get gitUiSelect => 'انتخاب';

  @override
  String get gitUiContextMenu => 'منوی زمینه';

  @override
  String get gitUiCopyText => 'کپی متن';

  @override
  String get gitUiLoadingRow => 'بارگذاری خط';

  @override
  String get gitUiRetry => 'تلاش مجدد';

  @override
  String get gitUiGitMessage => 'ارسال پیام';

  @override
  String get gitUiCancelPrompt => 'لغو فوری';

  @override
  String get gitUiUseMessageAndContinue => 'ارسال پیام و ادامه مطلب';

  @override
  String get gitUiRespondPrivately => 'پاسخ به خصوصی';

  @override
  String gitUiViewPreferencesCouldNotBeSavedArg0(String arg0) {
    return 'مشاهده ترجیحات نمی تواند ذخیره شود: $arg0';
  }

  @override
  String gitUiCommitDraftStorageArg0(String arg0) {
    return 'ذخیره سازی طرح: $arg0';
  }

  @override
  String gitUiViewPreferencesCouldNotBeReadArg0(String arg0) {
    return 'مشاهده ترجیحات نمی تواند خوانده شود: $arg0';
  }

  @override
  String gitUiCommitDraftWasRetainedInMemoryButCouldNotBe(String arg0) {
    return 'طرح تعهد در حافظه حفظ شد اما نمی توانست نجات یابد: $arg0';
  }

  @override
  String get gitUiTheReviewedRepositoryIsReadOnlyForThisOperationHistory =>
      'ذخیره سازی مورد بررسی فقط برای این عملیات خوانده می شود تاریخچه و بازرسی محتوا در دسترس باقی می ماند.';

  @override
  String gitUiGitReturnedArg0TheApplicationCouldNotRefreshItsDocuments(
    String arg0,
    String arg1,
  ) {
    return 'Git $arg0 را بازگرداند.این برنامه نمی توانست اسناد خود را تجدید کند: $arg1';
  }

  @override
  String get gitUiSelectCommitInLog => 'انتخاب ثبت از تاریخچه…';

  @override
  String get gitUiCurrentBranch => 'شاخهٔ فعلی';

  @override
  String get gitUiNoMatchingBranchesOrTagsSelectACommitInLog =>
      'هیچ شاخه یا برچسب مطابقت ندارد.در Log یک تعهد را انتخاب کنید.';

  @override
  String get gitUiBranches => 'شاخه‌ها';

  @override
  String get gitUiPushCommits => 'ارسال ثبت‌ها';

  @override
  String gitUiPullIntoArg0(String arg0) {
    return 'دانلود نرم افزار $arg0';
  }

  @override
  String gitUiResolveArg0(String arg0) {
    return 'راه حل $arg0';
  }

  @override
  String get gitUiCurrentOperation => 'عملیات فعلی';

  @override
  String get gitUiRebaseCommits => 'بازپایه‌گذاری ثبت‌ها';

  @override
  String get gitUiFetch2 => 'واکشی…';

  @override
  String get gitUiPull => 'دریافت و ادغام…';

  @override
  String get gitUiPush2 => 'ارسال…';

  @override
  String get gitUiBranches2 => 'شاخه‌ها…';

  @override
  String get gitUiManageRemotes => 'مدیریت مخزن‌های دوردست…';

  @override
  String gitUiMergeIntoArg0(String arg0) {
    return 'در این مطلب به $arg0 می پردازیم.';
  }

  @override
  String get gitUiRebase2 => 'بازپایه‌گذاری…';

  @override
  String get gitUiConflictsAndCurrentOperation => 'درگیری ها و عملیات فعلی...';

  @override
  String get gitUiStashes2 => 'ذخیره‌های موقت…';

  @override
  String get gitUiWorktrees => 'درخت‌های کاری…';

  @override
  String get gitUiSubmodules => 'زیرماژول‌ها…';

  @override
  String get gitUiReflogAndRecovery => 'بازتاب مراجع و بازیابی…';

  @override
  String get gitUiCloneRepository => 'همتاسازی مخزن…';

  @override
  String get gitUiRevokeRepositoryTrust => 'لغو اعتماد به مخزن';

  @override
  String get gitUiWaitingForRepositoryStatus => 'منتظر وضعیت ذخیره سازی';

  @override
  String get gitUiRepositoryStatusUnavailableRefresh =>
      'وضعیت ذخیره سازی در دسترس نیست؛ تازه';

  @override
  String get gitUiManageRemotes2 => 'مدیریت مخزن‌های دوردست';

  @override
  String gitUiMergeIntoArg02(String arg0) {
    return 'به $arg0 پیوست';
  }

  @override
  String get gitUiWorktrees2 => 'درخت‌های کاری';

  @override
  String get gitUiSubmodules2 => 'زیرماژول‌ها';

  @override
  String get gitUiReflogAndRecovery2 => 'بازتاب مراجع و بازیابی';

  @override
  String gitUiCloneRepositoryArg0(String arg0) {
    return 'مخزن کلون · $arg0';
  }

  @override
  String get gitUiApply => 'اعمال';

  @override
  String get gitUiResizeGitPanes => 'بازگرداندن Git Panes';

  @override
  String gitUiArg0Percent(String arg0) {
    return '$arg0 درصد';
  }

  @override
  String gitUiExitStatusStatus(String status) {
    return 'وضعیت خروجی: $status';
  }

  @override
  String get gitUiRepositoryChangedRefreshAndReviewBeforeTryingAgain =>
      'بازسازی و بازسازی و بازسازی قبل از تلاش مجدد';

  @override
  String get gitUiAnotherOperationHoldsTheRepositoryOrIndexLockWaitThen =>
      'یکی دیگر از عملیات ها، ذخیره سازی یا قفل شاخص را نگه می دارد. منتظر بمانید، سپس تمیز کنید.';

  @override
  String get gitUiRepositoryTrustIsRequiredForThisOperation =>
      'برای این کار نیاز به اعتماد به نفس است.';

  @override
  String get gitUiTheGitServiceDisconnectedReconnectAndReconcileTheRepository =>
      'سرویس Git از هم جدا شده است.بازگشت و هماهنگی ذخیره سازی.';

  @override
  String
  get gitUiTheInstalledGitExecutableCannotSupportThisOperationReviewIts =>
      'Git executable نصب شده نمی تواند این عملیات را پشتیبانی کند. بررسی نیازهای زمان اجرا آن در زیر.';

  @override
  String get gitUiThisRepositoryIsReadOnlyForTheRequestedOperationReview =>
      'این ذخیره سازی فقط برای عملیات درخواست شده خوانده می شود.مراجعه و تاریخچه در دسترس باقی می ماند.';

  @override
  String
  get gitUiTheOperationNeedsReconciliationReviewTheResultingRepositoryOrRemote =>
      'این عملیات نیاز به آشتی دارد و قبل از تکرار آن، ذخیره سازی یا وضعیت از راه دور را بررسی می کند.';

  @override
  String get gitUiGitAuthenticationFailedReviewTheCredentialHelperOrUnlockThe =>
      'Git authentication failed. بررسی کمک کننده اعتباربخشی یا باز کردن کلید تنظیم شده.';

  @override
  String get gitUiSshHostVerificationFailedReviewTheHostIdentityThroughYour =>
      'بررسی هویت میزبان از طریق ابزارهای SSH تنظیم شده شما.';

  @override
  String get gitUiCommitSigningFailedOrWasCancelledReviewTheSigningKey =>
      'تعهد امضای شکست خورده یا لغو شده است. بررسی کلید امضای، عامل و ابزار امضای تنظیم شده.';

  @override
  String get gitUiSetARepositoryAuthorNameAndEmailThenReturnTo =>
      'نام نویسنده و ایمیل ذخیره سازی را تنظیم کنید و سپس به طرح پیام ذخیره شده بازگردید.';

  @override
  String get gitUiGitRejectedTheReviewedUpdateRefreshAndReviewTheActual =>
      'Git به روز رسانی مورد بررسی را رد کرد.به روز رسانی و بررسی مقصد واقعی قبل از تلاش دوباره.';

  @override
  String get gitUiWorkingOrStagedChangesPreventThisOperationReviewCommitOr =>
      'کار یا تغییرات مرحله ای مانع از این عمل می شود. بررسی، تعهد یا به صراحت آنها را تعلیق کنید.';

  @override
  String get gitUiARequiredGitObjectIsUnavailableReviewShallowOrPartial =>
      'یک مورد مورد نیاز Git در دسترس نیست. بررسی محدودیت های ضخیم یا جزئی و در صورت لزوم به صراحت.';

  @override
  String gitUiGitOperationFailedArg0(String arg0) {
    return 'گیت عملیات شکست خورده: $arg0';
  }

  @override
  String get gitUiDiagnostics => 'تشخیص';

  @override
  String get gitUiAuthorizeGitInspection => 'گواهینامه بازرسی...';

  @override
  String get gitUiCopyDiagnostics => 'کپی تشخیص';

  @override
  String get gitUiActions => 'عملیات';

  @override
  String gitUiBranchAtArg0(String arg0) {
    return 'برچسب ها: $arg0';
  }

  @override
  String get gitUiCreatesALocalBranchWithoutCheckingItOut =>
      'ایجاد یک شاخه محلی بدون بررسی آن.';

  @override
  String gitUiTagArg0(String arg0) {
    return 'بایگانی برچسب ها: $arg0';
  }

  @override
  String gitUiReadOnlySnapshotArg0(String arg0) {
    return 'عکس های جدید از $arg0';
  }

  @override
  String get gitUiCherryPickCommits => 'اعمال ثبت‌ها با cherry-pick';

  @override
  String get gitUiRevertCommits => 'تعهدات بازگشت';

  @override
  String get gitUiCompareToFullRevisionID => 'مقایسه با ID بازنگری کامل';

  @override
  String gitUiTreeComparisonDirectionArg0TheRevisionEnteredHere(String arg0) {
    return 'جهت مقایسه درخت: $arg0 → بازنگری در اینجا وارد شده است.';
  }

  @override
  String get gitUiEnterAFullValidObjectID => 'یک ID کامل معتبر را وارد کنید.';

  @override
  String gitUiArg0Arg1TreeComparison(String arg0, String arg1) {
    return '$arg0 → $arg1 · مقایسه درخت';
  }

  @override
  String gitUiResetArg0ToArg1(String arg0, String arg1) {
    return '$arg0 را به $arg1 تنظیم کنید';
  }

  @override
  String
  get gitUiMovesHEADCurrentBranchReflogDoesNotRecoverArbitraryUntracked =>
      'HEAD/شاخهٔ کنونی را جابه‌جا می‌کند. reflog هر محتوای ردیابی‌نشده یا ذخیره‌نشده‌ای را بازیابی نمی‌کند.';

  @override
  String get gitUiMoveHEADKeepIndexAndWorkingFiles =>
      'جابجایی HEAD با حفظ نمایه و پرونده‌های کاری.';

  @override
  String get gitUiMoveHEADAndReplaceIndexKeepWorkingFiles =>
      'جابجایی HEAD و جایگزینی نمایه با حفظ پرونده‌های کاری.';

  @override
  String
  get gitUiReplaceHEADIndexAndTrackedWorkingFilesMayOverwriteObstructing =>
      'جایگزینی HEAD، نمایه و پرونده‌های کاریِ ردیابی‌شده؛ پرونده‌های ردیابی‌نشدهٔ مزاحم ممکن است بازنویسی شوند.';

  @override
  String get gitUiReplaceHEADIndexAndEligibleFilesRefuseIfLocalChanges =>
      'جایگزینی HEAD، نمایه و پرونده‌های مناسب؛ در صورت از دست رفتن تغییرات محلی، عملیات رد می‌شود.';

  @override
  String gitUiResetWithArg0(String arg0) {
    return 'با استفاده از $arg0';
  }

  @override
  String gitUiArg0Arg1ReviewTheSelectedModeSEffectsBeforeApplying(
    String arg0,
    String arg1,
  ) {
    return '$arg0 → $arg1 بررسی اثرات حالت انتخاب شده قبل از استفاده.';
  }

  @override
  String gitUiResetArg0(String arg0) {
    return 'بازسازی $arg0';
  }

  @override
  String gitUiTargetArg0(String arg0) {
    return 'هدف $arg0';
  }

  @override
  String get gitUiTagName => 'نام برچسب';

  @override
  String get gitUiAnnotatedTag => 'برچسب توضیح‌دار';

  @override
  String get gitUiCryptographicSigning => 'امضای رمزنگاری‌شده';

  @override
  String get gitUiConfiguredPolicy => 'سیاست های تنظیم شده';

  @override
  String get gitUiSignThisTag => 'این برچسب را ثبت کنید';

  @override
  String get gitUiDoNotSign => 'امضا نکنید';

  @override
  String get gitUiTagMessage => 'Tag پیام';

  @override
  String get gitUiCreatesTheTagLocallyPublishSelectedTagsExplicitlyInPush =>
      'برچسب را به صورت محلی ایجاد کنید. برچسب های انتخاب شده را به طور صریح در بررسی Push منتشر کنید.';

  @override
  String gitUiCompleteTreesArg0Arg1(String arg0, String arg1) {
    return 'درختان کامل: $arg0 → $arg1';
  }

  @override
  String get gitUiNextChangedFilePage => 'صفحه بعدی تغییر فایل';

  @override
  String get gitUiReadOnlyRepositorySnapshotOpeningAFileNeverChecksOut =>
      'یک فایل را باز کنید هرگز این ویرایش را بررسی نمی کند.';

  @override
  String get gitUiOpenReadOnlyVersion => 'نسخه خواندن باز';

  @override
  String get gitUiRestoreThisPathWaitingForRepositoryStatus =>
      'بازگرداندن این مسیر... · منتظر وضعیت ذخیره سازی';

  @override
  String get gitUiRestoreThisPath => 'این مسیر را بازگردانید...';

  @override
  String gitUiHistoryArg0(String arg0) {
    return 'تاریخچه · $arg0';
  }

  @override
  String gitUiRestoreArg0(String arg0) {
    return 'بازسازی $arg0؟';
  }

  @override
  String gitUiReplaceThisWorkingPathWithRevisionArg0ExistingStagedContent(
    String arg0,
  ) {
    return 'جایگزین این مسیر کار با بررسی $arg0. محتوای مرحله ای موجود حفظ می شود.';
  }

  @override
  String get gitUiRestoreWorkingFile => 'بازگرداندن فایل های کاری';

  @override
  String gitUiFileHistoryFollowsRenamesArg0(String arg0) {
    return 'تاریخچه فایل ها با نام های دیگر روبرو می شود · $arg0';
  }

  @override
  String get gitUiBlameCommittedContent => 'آخرین تغییر خطوط · محتوای ثبت‌شده';

  @override
  String get gitUiBlame => 'آخرین تغییر خطوط…';

  @override
  String gitUiArg0WorkingTree(String arg0) {
    return '$arg0 درخت کار';
  }

  @override
  String get gitUiOpenReadOnlyHistoricalFile =>
      'باز کردن فایل های تاریخی خوانده شده';

  @override
  String get gitUiCompareToCurrentFile => 'مقایسه با فایل فعلی';

  @override
  String get gitUiCompareToParent => 'مقایسه با پدر و مادر';

  @override
  String gitUiCommittedArg0UnsavedEditorContentIsNotPartOfThese(String arg0) {
    return 'متعهد $arg0 · محتوای ناشناخته ویرایشگر بخشی از این یادداشت ها نیست';
  }

  @override
  String gitUiHistoryFromArg0(String arg0) {
    return 'تاریخچه از $arg0';
  }

  @override
  String get gitUiBoundary => ' · مرزها';

  @override
  String gitUiArg0Arg1OriginalLineArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0  $arg1\nخط اصلی $arg2$arg3';
  }

  @override
  String get gitUiPreviousLines => 'خطوط قبلی';

  @override
  String get gitUiNextLines => 'خطوط بعدی';

  @override
  String gitUiExplicitApplicationOrderDestinationArg0(String arg0) {
    return 'سفارش درخواست مشخصی · مقصد $arg0';
  }

  @override
  String get gitUiAddFullCommitObjectID => 'اضافه کردن کامل Commit Object ID';

  @override
  String get gitUiAddReviewedCommit => 'اضافه کردن تعهدات مورد بررسی...';

  @override
  String get gitUiMoveEarlier => 'حرکت زودتر';

  @override
  String get gitUiMoveLater => 'حرکت بعدا';

  @override
  String get gitUiRemoveFromReviewedSequence => 'حذف از ردیف بررسی شده';

  @override
  String get gitUiApplyChangesWithoutCreatingCommits =>
      'تغییرات بدون ایجاد تعهدات';

  @override
  String get gitUiUseThisExplicitMainlineParentForMergeCommits =>
      'استفاده از این پدر و مادر اصلی صریح برای تعهدات ادغام';

  @override
  String get gitUiEmptyOrAlreadyAppliedCommitsMayStopGitForAn =>
      'تعهدات خالی یا در حال حاضر اعمال می شود ممکن است Git را برای یک تصمیم صریح یا ادامه متوقف کند.';

  @override
  String get gitUiRevertInReviewedOrder => 'بازگرداندن در دستور بازنگری';

  @override
  String get gitUiCherryPickInReviewedOrder => 'چای در سفارش بررسی شده';

  @override
  String get gitUiReturnToFiles => 'بازگشت به فایل ها';

  @override
  String get gitUiGit => 'Git';

  @override
  String get gitUiCommit => 'ثبت تغییرات';

  @override
  String get gitUiBackToCommit => 'بازگشت به تعهد';

  @override
  String get gitUiSelectAChangeToReview => 'تغییر را برای بررسی انتخاب کنید';

  @override
  String get gitUiLoadingBranch => 'شاخه بارگذاری...';

  @override
  String get gitUiBranchUnavailable => 'شاخه در دسترس نیست';

  @override
  String get gitUiUnbornHEAD => 'HEAD بدون ثبت';

  @override
  String gitUiDetachedHEADRevision(String revision) {
    return 'HEAD جداشده · $revision';
  }

  @override
  String get gitUiContinueAction => 'ادامه';

  @override
  String get gitUiPick => 'نگه‌داشتن';

  @override
  String get gitUiReword => 'تغییر پیام';

  @override
  String get gitUiEdit => 'ویرایش';

  @override
  String get gitUiSquash => 'ادغام ثبت‌ها';

  @override
  String get gitUiFixup => 'ادغام بدون پیام';

  @override
  String get gitUiDrop => 'حذف از برنامه';

  @override
  String get gitUiAbort => 'لغو عملیات';

  @override
  String get gitUiSkip => 'رد کردن';

  @override
  String get gitUiQuit => 'عملیات خارج';

  @override
  String get gitUiSoft => 'نرم';

  @override
  String get gitUiMixed => 'ترکیبی';

  @override
  String get gitUiHard => 'سخت';

  @override
  String get gitUiKeep => 'حفظ';

  @override
  String get gitUiCreate => 'ایجاد';

  @override
  String get gitUiApplyStash => 'اعمال ذخیرهٔ موقت';

  @override
  String get gitUiPopStash => 'اعمال و حذف ذخیره در صورت موفقیت';

  @override
  String get gitUiDropStashAction => 'حذف ذخیرهٔ موقت';

  @override
  String get gitUiEditedResult => 'نتایج ویرایش';

  @override
  String get gitUiLeftContent => 'محتوای چپ';

  @override
  String get gitUiRightContent => 'محتوای مناسب';

  @override
  String get gitUiDeletePath => 'مسیر حذف';

  @override
  String get gitUiSubmoduleCommit => 'زیرمجموعه تعهد';

  @override
  String get gitUiPresentContent => 'محتوای موجود';

  @override
  String get gitUiAbsentContent => 'غیبت';

  @override
  String get gitUiBinaryContent => 'محتوای باینری';

  @override
  String get gitUiTooLargeContent => 'محتوای فراتر از حد نمایش';

  @override
  String get gitUiUnavailableContent => 'محتوای غیر قابل دسترس';

  @override
  String get gitUiGitlinkContent => 'زیرمجموعه Pointer';

  @override
  String get gitUiSymlinkContent => 'لینک نمادین';

  @override
  String get gitUiNoOperation => 'بدون عمل';

  @override
  String get gitUiCherryPickOperation => 'گزینش ثبت';

  @override
  String get gitUiRevertOperation => 'ثبت معکوس';

  @override
  String get gitUiApplyMailboxOperation => 'استفاده از patches';

  @override
  String get gitUiSquashOperation => 'همبستگی Squash';

  @override
  String get gitUiUnmergedOperation => 'شاخص های ناشناخته';

  @override
  String get gitUiWaitingForPromptPhase => 'منتظر پاسخ شما';

  @override
  String get gitUiStoppedPhase => 'توقف برای بررسی';

  @override
  String get gitUiCompletedPhase => 'تکمیل شد';

  @override
  String get gitUiFailedPhase => 'ناموفق';

  @override
  String get gitUiCancelledPhase => 'لغو شد';

  @override
  String get gitUiUncertainPhase => 'نتیجه نیاز به آشتی دارد';

  @override
  String gitUiStageVersion(String stage) {
    return 'فاز جنگ $stage';
  }

  @override
  String get gitUiGitMergePreview => 'Git merge پیش نمایش';

  @override
  String get gitUiNormalizedWorking => 'درخت کار · به حالت عادی می رود';

  @override
  String gitUiPercentValue(String value) {
    return '$value درصد';
  }

  @override
  String gitUiOperationActionQuestion(String action, String operation) {
    return '$operation · $action؟';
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
  String get gitUiUtf8Bom => 'UTF-8 با علامت بایت سفارش (BOM)';

  @override
  String get gitUiUtf8NoBom => 'UTF-8 بدون علامت بایت سفارش (BOM)';

  @override
  String get gitUiAddsBom =>
      'این ویرایش یک علامت سفارش بایت UTF-8 (BOM) را در ابتدای فایل اضافه می کند.';

  @override
  String get gitUiRemovesBom =>
      'این ویرایش علامت سفارش بایت UTF-8 (BOM) را از شروع فایل حذف می کند.';

  @override
  String get gitUiNoLineTerminators => 'هیچ خط ترمیناتور';

  @override
  String gitUiLineEndings(String format) {
    return 'پایان‌خط $format';
  }

  @override
  String gitUiMixedLineEndings(String formats) {
    return 'پایان خط مخلوط ($formats)';
  }

  @override
  String gitUiNoFinalLf(String format) {
    return '$format · هیچ LF نهایی';
  }

  @override
  String gitUiLineEndingChange(String before, String after) {
    return 'خط پایان فرمت از $before به $after تغییر می کند.';
  }

  @override
  String get gitUiGitFailure => 'جراحی Git شکست خورده است. بررسی تشخیص زیر.';

  @override
  String get gitUiAbortInline => 'لغو عملیات';

  @override
  String get gitUiSkipInline => 'رد کردن';

  @override
  String get gitUiQuitInline => 'ترک';

  @override
  String get gitUiMergeInline => 'ادغام';

  @override
  String get gitUiRebaseInline => 'بازپایه‌گذاری';

  @override
  String get gitUiCherryPickInline => 'گزینش ثبت';

  @override
  String get gitUiRevertInline => 'ثبت معکوس';

  @override
  String get gitUiApplyMailboxInline => 'بایگانی بایگانی';

  @override
  String get gitUiSquashInline => 'ادغام ثبت‌ها';

  @override
  String get gitUiUnmergedInline => 'ناپایدار';

  @override
  String get gitHostFetch => 'واکشی';

  @override
  String get gitHostRefreshGitStatus => 'وضعیت Git را باز کنید';

  @override
  String get gitHostCommitStaged => 'تعهد به تعهد';

  @override
  String get gitHostGitBranches => 'شاخه ها';

  @override
  String get gitHostReviewPush => 'بررسی push';

  @override
  String get gitHostGit => 'Git';

  @override
  String get gitHostGitOperationsApplyToThisEntireRepositoryAndMay =>
      'عملیات Git برای کل این ذخیره سازی اعمال می شود و می تواند ابزارهای تنظیم شده، فیلترها، اعتباربخشی و امضای آن را اجرا کند.';

  @override
  String get gitHostContentUnavailable => 'محتوای غیر قابل دسترس';

  @override
  String get gitHostInitializeRepository => 'راه‌اندازی مخزن';

  @override
  String get gitHostCloneRepository => 'همتاسازی مخزن';

  @override
  String get gitHostInitializeHere => 'در اینجا شروع کنید...';

  @override
  String get gitHostCloneRepository2 => 'همتاسازی مخزن…';

  @override
  String get gitHostGitLog => 'تاریخچهٔ Git';

  @override
  String get gitUiAbsentPlaceholder => '( عدم حضور )';

  @override
  String get gitUiUnborn => 'ناپدید';

  @override
  String gitUiRebasedHistoryRevision(String revision) {
    return 'تاریخچهٔ بازپایه‌گذاری‌شده · $revision';
  }

  @override
  String gitUiCurrentHistoryRevision(String revision) {
    return 'تاریخچهٔ فعلی · $revision';
  }

  @override
  String gitUiReplayedCommitRevision(String revision) {
    return 'ثبت در حال بازاجرا · $revision';
  }

  @override
  String gitUiIncomingContentRevision(String revision) {
    return 'محتوای ورودی · $revision';
  }

  @override
  String get gitUiContentConflict => 'تناقض محتوا';

  @override
  String get gitUiSubmoduleConflict => 'اختلافات زیرمجموعه';

  @override
  String get gitUiSymlinkConflict => 'ربط نمادین درگیری';

  @override
  String get gitUiAddAddConflict => 'اضافه شده در هر دو طرف';

  @override
  String get gitUiModifyDeleteConflict => 'تغییر / حذف یا تغییر نام / حذف';

  @override
  String gitUiConflictIdentity(String path, String kind) {
    return '$path · $kind';
  }

  @override
  String get gitUiDiscardUnsavedIndexDraft =>
      'پیش‌نویس ذخیره‌نشدهٔ نمایه کنار گذاشته شود؟';

  @override
  String get gitUiClosingTheIndexEditorDiscardsOnlyItsDraft =>
      'با بستن ویرایشگر نمایه فقط پیش‌نویس آن کنار گذاشته می‌شود. نمایه و پروندهٔ کاری تغییر نمی‌کنند.';

  @override
  String get gitUiDiscardIndexDraft => 'کنار گذاشتن پیش‌نویس نمایه';

  @override
  String get gitUiDiscardUnsavedConflictDraft =>
      'نتیجهٔ ذخیره‌نشدهٔ تعارض کنار گذاشته شود؟';

  @override
  String get gitUiClosingTheConflictEditorDiscardsOnlyItsDraft =>
      'با بستن ویرایشگر تعارض فقط پیش‌نویس ذخیره‌نشدهٔ نتیجه کنار گذاشته می‌شود. محتوای کاری ذخیره‌شده و نمایه تغییری نمی‌کنند.';

  @override
  String get gitUiDiscardConflictDraft => 'کنار گذاشتن پیش‌نویس تعارض';

  @override
  String get gitUiOpenCurrentFile => 'باز کردن فایل کنونی';

  @override
  String get gitUiPreviousSearchMatch => 'نتیجهٔ جستجوی قبلی';

  @override
  String get gitUiNextSearchMatch => 'نتیجهٔ جستجوی بعدی';

  @override
  String gitUiSearchMatchPosition(String current, String count) {
    return 'نتیجهٔ $current از $count';
  }

  @override
  String gitUiSearchResultsLimited(String count) {
    return 'نخستین $count نتیجه نمایش داده می‌شود. برای بررسی بیشتر، جستجو را محدود کنید.';
  }

  @override
  String get gitUiRevealRevisionWithoutFilters => 'نمایش بازبینی بدون فیلتر';

  @override
  String get gitUiRestoreHistoryFilters => 'بازیابی فیلترهای تاریخچه';

  @override
  String get gitUiShowAllAffectedFiles => 'نمایش همهٔ فایل‌های تحت تأثیر';

  @override
  String get gitUiGraphLanes => 'مسیرهای نمودار';

  @override
  String gitUiRebaseArg0OntoArg1(String arg0, String arg1) {
    return 'بازپایه‌گذاری $arg0 روی $arg1';
  }

  @override
  String get gitUiChangedLine => 'خط تغییرکرده';

  @override
  String get gitUiCopyHeadRegionIntoIndexDraft =>
      'کپی ناحیهٔ HEAD به پیش‌نویس نمایه';

  @override
  String get gitUiCopyWorkingRegionIntoIndexDraft =>
      'کپی ناحیهٔ کاری به پیش‌نویس نمایه';

  @override
  String get gitUiUpdatingConflictRegions =>
      'در حال به‌روزرسانی ناحیه‌های تعارض';

  @override
  String gitUiRemainingConflictMarkers(String count) {
    return 'ناحیه‌های نتیجه با نشانگر تعارض: $count';
  }

  @override
  String get gitUiIgnoreLeftRegion => 'نادیده گرفتن پیشنهاد چپ';

  @override
  String get gitUiIgnoreRightRegion => 'نادیده گرفتن پیشنهاد راست';

  @override
  String get gitUiIndexAppliedNewerDraftPreserved =>
      'پیش‌نویس ارسال‌شده در نمایه نوشته شد. متن جدیدتر هنوز در این ویرایشگر است. پیش از اعمال آن، نسخه‌های کنونی را دوباره بارگذاری و بررسی کنید.';

  @override
  String get gitUiNewerConflictDraftRetained =>
      'نتیجهٔ ارسال‌شده ذخیره شد. پیش‌نویس جدیدتر نتیجه هنوز ذخیره نشده است.';

  @override
  String get gitUiNoFileHistoryForThisPathAndRevision =>
      'برای این مسیر و بازبینی تاریخچهٔ فایل در دسترس نیست.';

  @override
  String get gitUiReviewSavedIndexAndKeepDraft =>
      'بازبینی نمایهٔ ذخیره‌شده و نگه‌داشتن پیش‌نویس';

  @override
  String get gitUiIndexSourcesChangedSinceApply =>
      'نمایهٔ ذخیره‌شده یا منابع آن تغییر کرده است. پیش‌نویس جدیدتر حفظ شده است؛ پیش از اعمال آن، این تغییرات را جداگانه بازبینی کنید.';

  @override
  String get gitUiReviewSavedMessage => 'بررسی پیام ذخیره‌شده';

  @override
  String get gitUiSavedMessage => 'پیام ذخیره‌شده';

  @override
  String get gitUiKeepThisMessage => 'نگه داشتن این پیام';

  @override
  String get gitUiUseSavedMessage => 'استفاده از پیام ذخیره‌شده';

  @override
  String get gitUiCommitDraftChangedInAnotherWindow =>
      'این پیام در پنجرهٔ دیگری تغییر کرده است. پیش از جایگزینی، پیام ذخیره‌شده را بررسی کنید.';

  @override
  String get gitUiDiscardUnsavedCommitMessages =>
      'پیام‌های ذخیره‌نشدهٔ ثبت کنار گذاشته شوند؟';

  @override
  String get gitUiMessagesCouldNotBeSavedStayInThisWindow =>
      'پیام‌هایی که ذخیره نشدند هنوز در این پنجره هستند. کنار گذاشتن آن‌ها نسخه‌های ذخیره‌شده را تغییر نمی‌دهد.';

  @override
  String get gitUiDiscardCommitMessages => 'کنار گذاشتن پیام‌ها';

  @override
  String get gitUiRemoveFilter => 'حذف فیلتر';

  @override
  String get gitUiNoCommitsYet => 'هنوز کامیتی وجود ندارد';

  @override
  String get gitUiNativeMenuUnavailable =>
      'سرویس منوی بومی در دسترس نیست. دوباره تلاش کنید.';

  @override
  String get gitWorkspaceRootRequired =>
      'برای استفاده از Git در این فضای کاری، ریشهٔ درخت کاری مخزن را باز کنید.';

  @override
  String gitLocalTrackingDescription(
    String upstream,
    String ahead,
    String behind,
  ) {
    return '$upstream · $ahead جلوتر، $behind عقب‌تر. اطلاعات پیگیری راه دور شناخته‌شدهٔ محلی؛ بررسی زندهٔ سرور نیست.';
  }

  @override
  String get gitUiCommitter => 'ثبت‌کننده';

  @override
  String get gitUiStageSelectedLines => 'افزودن خط‌های انتخابی به نمایه';

  @override
  String get gitUiUnstageSelectedLines => 'برداشتن خط‌های انتخابی از نمایه';

  @override
  String get gitUiEditIndexInThreeWayView => 'ویرایش نمایه در نمای سه‌طرفه…';

  @override
  String get gitUiViewCommitDetails => 'نمایش جزئیات کامیت…';

  @override
  String get gitUiCopyCommitHash => 'کپی هش کامیت';

  @override
  String get gitUiCommitHash => 'هش کامیت';

  @override
  String get gitUiCommitReferences => 'ارجاع‌ها';

  @override
  String get gitUiCopyCommitMessage => 'کپی پیام کامیت';

  @override
  String get gitUiSelectAnotherCommit => 'انتخاب کامیت';

  @override
  String get gitUiGitLog => 'تاریخچهٔ Git';

  @override
  String get gitUiOperationsRequireTrust =>
      'عملیات Git به اعتماد به فضای کاری نیاز دارد.';

  @override
  String get gitUiTrustWorkspace => 'اعتماد به فضای کاری';

  @override
  String get gitUiCloseOtherTabs => 'بستن زبانه‌های دیگر';

  @override
  String get gitUiCloseAllTabs => 'بستن همهٔ زبانه‌ها';

  @override
  String get gitUiFileUnchanged => 'بدون تغییر';

  @override
  String get gitUiFileAdded => 'افزوده‌شده';

  @override
  String get gitUiFileModified => 'تغییریافته';

  @override
  String get gitUiFileDeleted => 'حذف‌شده';

  @override
  String get gitUiFileRenamed => 'تغییرنام‌یافته';

  @override
  String get gitUiFileCopied => 'کپی‌شده';

  @override
  String get gitUiFileConflicted => 'دارای تعارض';

  @override
  String get gitUiFileIgnored => 'نادیده‌گرفته‌شده';

  @override
  String get gitUiFileTypeChanged => 'نوع تغییر کرده';

  @override
  String gitUiFileStatusStaged(String status) {
    return '$status، در نمایه';
  }

  @override
  String gitUiFileStatusUnstaged(String status) {
    return '$status، خارج از نمایه';
  }

  @override
  String gitUiFileStatusHistorical(String status) {
    return '$status در این کامیت';
  }

  @override
  String get gitUiSelectAnotherBranch => 'انتخاب شاخه';

  @override
  String get selectInstance => 'انتخاب نمونه';

  @override
  String get referenceScope => 'محدوده';

  @override
  String get referenceNoActiveDocument => 'سند فعالی وجود ندارد';

  @override
  String get referenceNoResults => 'ارجاعی یافت نشد';

  @override
  String gitUiDirectoryChanges(
    String immediate,
    String descendant,
    String deleted,
  ) {
    return 'تغییرات Git: $immediate مستقیماً در این پوشه، $descendant در زیرپوشه‌ها؛ $deleted حذف‌شده. مسیرها را در تغییرات Git بررسی کنید.';
  }

  @override
  String get gitUiHideSidebarPanel => 'پنهان کردن پنل کناری';

  @override
  String get gitUiShowSidebarPanel => 'نمایش پنل کناری';

  @override
  String get audio => 'صدای ضبط‌شده';

  @override
  String get audioRemotePermission => 'پخش صدای راه دور مجاز باشد؟';

  @override
  String get audioAllowForDocument => 'اجازه در این سند';

  @override
  String get audioRetry => 'تلاش دوباره برای پخش';

  @override
  String get audioPause => 'مکث';

  @override
  String get audioPlay => 'پخش';

  @override
  String get audioPlaybackFailure =>
      'صدا پخش نشد. فایل، اتصال یا کُدک را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get audioPosition => 'موقعیت پخش';

  @override
  String get audioUnmute => 'وصل کردن صدا';

  @override
  String get audioMute => 'قطع صدا';

  @override
  String get audioVolume => 'بلندی صدا';

  @override
  String get audioPlaybackRate => 'سرعت پخش';

  @override
  String get audioLoop => 'تکرار';

  @override
  String get insertAudio => 'درج صدا';

  @override
  String get audioFile => 'انتخاب فایل صوتی';

  @override
  String get audioUrl => 'نشانی HTTPS صدا';

  @override
  String get audioStaleTarget => 'سند اصلی تغییر کرده است. صدا درج نشد.';

  @override
  String get audioMarkup => 'نشانه‌گذاری صدا در HTML';

  @override
  String get speech => 'گفتار';

  @override
  String get readAloud => 'بلند بخوان';

  @override
  String get speechProvider => 'ارائه‌دهندهٔ تولید گفتار';

  @override
  String get speechSystem => 'تولید گفتار سیستم';

  @override
  String get speechModel => 'مدل تولید گفتار';

  @override
  String get speechVoice => 'صدا';

  @override
  String get speechLanguage => 'زبان گفتار';

  @override
  String get speechSpeed => 'سرعت تولید گفتار';

  @override
  String get speechPitch => 'زیر و بمی صدا';

  @override
  String get speechRefresh => 'یافتن موتورهای گفتار و صداها';

  @override
  String get speechCredentialStoreUnavailable =>
      'BusyMark نتوانست به سرویس امن اطلاعات ورود دسترسی پیدا کند.';

  @override
  String get speechCredentialKeyInvalid =>
      'یک کلید API معتبر برای تولید گفتار وارد کنید.';

  @override
  String get speechCredentialKeyRequired =>
      'پیش از درخواست تولید گفتار، یک کلید API معتبر از ارائه‌دهنده را در تنظیمات گفتار ذخیره کنید.';

  @override
  String get speechScope => 'محدودهٔ خواندن';

  @override
  String get speechSelection => 'بخش انتخاب‌شده';

  @override
  String get speechBlock => 'بلوک فعلی';

  @override
  String get speechSection => 'بخش فعلی';

  @override
  String get speechDocument => 'کل سند';

  @override
  String get speechOmissions => 'محتوای خوانده‌نشده';

  @override
  String get speechNoText => 'متنی برای خواندن در این محدوده وجود ندارد.';

  @override
  String get speechCloudConsent =>
      'متن نمایش‌داده‌شده به ارائه‌دهندهٔ ابری انتخاب‌شده فرستاده می‌شود. حتی در صورت لغو درخواست، ممکن است هزینه‌ای منظور شود.';

  @override
  String get speechSample => 'تولید نمونهٔ صدا';

  @override
  String get speechSampleText =>
      'این یک نمونهٔ کوتاه از صدای BusyMark است. سرعت خواندن و صدا بر اساس تنظیمات گفتار انتخاب‌شده تعیین می‌شوند.';

  @override
  String get speechUnavailable => 'موتور تولید گفتار انتخاب‌شده در دسترس نیست.';

  @override
  String get speechSynthesizing => 'در حال تولید صدا';

  @override
  String get speechSaveAudio => 'ذخیرهٔ صدا';

  @override
  String get speechGenerated => 'گفتار تولیدشده';

  @override
  String get speechHeadings => 'خواندن عنوان‌ها';

  @override
  String get speechCodeBlocks => 'خواندن بلوک‌های کد';

  @override
  String get speechInlineCode => 'خواندن کد درون‌خطی';

  @override
  String get speechTables => 'خواندن جدول‌ها';

  @override
  String get speechQuotes => 'خواندن نقل‌قول‌ها';

  @override
  String get speechImages => 'خواندن توضیحات تصاویر';

  @override
  String get speechFootnotes => 'خواندن پانویس‌ها';

  @override
  String get speechLinks => 'پیوندها';

  @override
  String get speechLinksLabel => 'خواندن متن پیوندها';

  @override
  String get speechLinksUrl => 'خواندن متن و نشانی پیوندها';

  @override
  String get speechLinksSkip => 'رد شدن از پیوندها';

  @override
  String get speechBlockPause => 'مکث بعد از بند به میلی‌ثانیه';

  @override
  String get speechSectionPause => 'مکث بعد از عنوان به میلی‌ثانیه';

  @override
  String get speechFilename => 'نام فایل صدای تولیدشده';

  @override
  String get speechWav => 'فایل صوتی WAV';

  @override
  String get speechCancelJob => 'لغو تولید گفتار';

  @override
  String get speechStop => 'توقف خواندن';

  @override
  String get speechUnknownLocality =>
      'صدای سیستمی انتخاب‌شده ممکن است از یک سرویس شبکه استفاده کند. اجازه دارد متن نمایش‌داده‌شده را بخواند؟';

  @override
  String get speechLocalOnly => 'تولید گفتار محلی';

  @override
  String get speechCloud => 'تولید گفتار ابری';

  @override
  String get speechStyle => 'سبک صدا';

  @override
  String get speechPiperModel => 'مدل صدای Piper (.onnx)';

  @override
  String get speechPiperImport => 'انتخاب مدل Piper';

  @override
  String get speechAudioReady => 'صدا برای پخش یا ذخیره آماده است.';

  @override
  String get speechReadComplete => 'خواندن پایان یافت.';

  @override
  String get speechProgress => 'پیشرفت تولید گفتار';

  @override
  String get speechTaskDone => 'کار انجام شده است.';

  @override
  String get speechTaskOpen => 'کار انجام نشده است.';

  @override
  String get speechMathOmitted => 'عبارت‌های ریاضی';

  @override
  String get speechMediaOmitted => 'رسانه‌های موجود';

  @override
  String get speechHiddenOmitted => 'محتوای پنهان یا پشتیبانی‌نشده';

  @override
  String get speechSelectionUnmapped =>
      'بخشی از متن انتخاب‌شده را نمی‌توان با اطمینان به متن منبع نسبت داد.';

  @override
  String resourceInstalledSize(String size) {
    return 'نصب‌شده · $size';
  }

  @override
  String get resourceUpdate => 'به‌روزرسانی';

  @override
  String get resourceRepair => 'نصب دوباره';

  @override
  String get resourceIncompatible => 'نصب نامعتبر یا ناسازگار';

  @override
  String get resourceLicenseAndSource => 'مجوز و منبع';

  @override
  String get speechPiperInstall => 'نصب یک صدای Piper';

  @override
  String get speechPreviousSegment => 'قطعهٔ قبلی';

  @override
  String get speechNextSegment => 'قطعهٔ بعدی';

  @override
  String get diagnosticMarkdownAudioInvalidStructure =>
      'بررسی کنید که عنصر audio برچسب پایانی داشته باشد و هر source مستقیماً درون audio قرار بگیرد.';

  @override
  String get diagnosticMarkdownAudioInvalidAttribute =>
      'مقدار ویژگی audio را بررسی کنید. مقادیر معتبر برای preload عبارت‌اند از none، metadata و auto. مقادیر معتبر برای crossorigin عبارت‌اند از anonymous و use-credentials.';

  @override
  String get diagnosticWritersideAudioUnsupported =>
      'Writerside از نشانه‌گذاری تعاملی صدا پشتیبانی نمی‌کند. صدای ضبط‌شده را در پوشهٔ منابع بگذارید و پیوندی به آن اضافه کنید.';

  @override
  String get audioChooseFile => 'انتخاب فایل صوتی';

  @override
  String get audioNoteAttachment =>
      'فایل صوتی به‌عنوان پیوست به یادداشت افزوده می‌شود.';

  @override
  String get audioFilePermission => 'اجازهٔ دسترسی به این فایل صوتی';

  @override
  String get audioInvalidUrl =>
      'نشانی معتبر HTTPS بدون اطلاعات ورود وارد کنید.';

  @override
  String get audioInvalidMarkup => 'یک عنصر کامل audio در HTML وارد کنید.';

  @override
  String get audioCannotResolve =>
      'این فایل صوتی خارج از پوشهٔ مجاز سند است یا در دسترس نیست.';

  @override
  String get audioExternalOpen => 'باز کردن صدا در برنامه‌ای دیگر';

  @override
  String get audioShowFolder => 'نمایش در پوشه';

  @override
  String get audioRemove => 'حذف صدا';

  @override
  String get speechProviderPricing => 'تعرفه‌های ارائه‌دهنده';

  @override
  String get speechBillingUncertain =>
      'درخواست قبلی ممکن است هزینه داشته باشد. پیش از تلاش دوباره، مصرف را نزد ارائه‌دهنده بررسی کنید.';

  @override
  String get speechNoUsage => 'ارائه‌دهنده شمارش کاملی از مصرف ارائه نکرد.';

  @override
  String get speechReportedUsage => 'مصرف گزارش‌شده از طرف ارائه‌دهنده';

  @override
  String speechInputCharacters(int count) {
    return 'نویسه‌های ورودی: ⁨$count⁩';
  }

  @override
  String speechInputTokens(int count) {
    return 'توکن‌های ورودی: ⁨$count⁩';
  }

  @override
  String speechOutputTokens(int count) {
    return 'توکن‌های خروجی: ⁨$count⁩';
  }

  @override
  String get audioOptions => 'گزینه‌ها';

  @override
  String get apiKeyChecking => 'در حال بررسی کلید API…';

  @override
  String get apiKeyNotConfigured => 'کلید API تنظیم نشده است';

  @override
  String get apiKeyConfigured => 'کلید API تنظیم شده است';

  @override
  String get apiKeyUnavailable => 'دسترسی به کلید API ذخیره‌شده ممکن نیست';

  @override
  String get apiKeyShared =>
      'هوش مصنوعی و گفتار از یک کلید API استفاده می‌کنند.';

  @override
  String get apiKeySaveFailed =>
      'BusyMark نتوانست کلید API را به‌صورت امن ذخیره کند.';

  @override
  String get apiKeyRemoveFailed =>
      'BusyMark نتوانست کلید API ذخیره‌شده را حذف کند.';

  @override
  String get aiOpenSettings => 'باز کردن تنظیمات هوش مصنوعی';

  @override
  String get aiSharedContentPreview =>
      'محتوا برای تغییر و اشتراک‌گذاری با هوش مصنوعی';

  @override
  String aiInstructionTooLong(int max) {
    return 'دستور باید حداکثر $max نویسه داشته باشد.';
  }

  @override
  String get speechNarrationPreview => 'پیش‌نمایش متن خواندنی';

  @override
  String get speechProviderNotConfigured =>
      'این ارائه‌دهندهٔ گفتار پیکربندی نشده است.';

  @override
  String get openSpeechSettings => 'باز کردن تنظیمات گفتار';

  @override
  String speechModelDiscoveryIssue(String reason) {
    return 'یافتن مدل‌ها ممکن نشد: $reason';
  }

  @override
  String speechVoiceDiscoveryIssue(String reason) {
    return 'یافتن صداها ممکن نشد: $reason';
  }

  @override
  String get speechDiscoveryNoModels => 'هیچ مدل سازگار تولید گفتاری پیدا نشد.';

  @override
  String get speechDiscoveryNoVoices => 'هیچ صدایی در دسترس نیست.';

  @override
  String get speechDiscoveryInvalidResponse =>
      'ارائه‌دهنده به درخواست شناسایی پاسخ نامعتبری داد.';

  @override
  String get speechDiscoveryPagination =>
      'ارائه‌دهنده اطلاعات صفحه‌بندی نامعتبری برگرداند.';

  @override
  String get speechDiscoveryTimeout => 'مهلت درخواست شناسایی به پایان رسید.';

  @override
  String get speechDiscoveryCredentialRejected =>
      'ارائه‌دهنده کلید API را نپذیرفت.';

  @override
  String get speechDiscoveryRateLimit =>
      'به سقف تعداد درخواست‌ها یا سهمیهٔ ارائه‌دهنده رسیده‌اید.';

  @override
  String get speechDiscoveryUnavailable =>
      'ارائه‌دهنده در حال حاضر در دسترس نیست.';

  @override
  String get speechDiscoveryResponseTooLarge =>
      'حجم پاسخ شناسایی از حد مجاز بیشتر بود.';

  @override
  String get speechProviderChecking => 'در حال بررسی ارائه‌دهندهٔ گفتار…';

  @override
  String get speechProviderUnverified => 'ارائه‌دهنده هنوز تأیید نشده است.';

  @override
  String get speechDiscoveryComplete => 'امکانات تولید گفتار شناسایی شدند.';
}
