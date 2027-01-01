// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment, deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Estonian (`et`).
class AppLocalizationsEt extends AppLocalizations {
  AppLocalizationsEt([String locale = 'et']) : super(locale);

  @override
  String get bookmarks => 'Järjehoidjad';

  @override
  String get addBookmark => 'Lisa järjehoidja';

  @override
  String get bookmarkListNew => 'Uus järjehoidjate loend';

  @override
  String get bookmarkEdit => 'Muuda järjehoidjat';

  @override
  String get bookmarkList => 'Järjehoidjate loend';

  @override
  String get bookmarkDefault => 'Järjehoidjate vaikeloend';

  @override
  String get bookmarkGeneral => 'Üldine';

  @override
  String get bookmarkDescription => 'Kirjeldus (valikuline)';

  @override
  String get addAction => 'Lisa';

  @override
  String get bookmarkNameConflict => 'Selle nimega loend on juba olemas.';

  @override
  String bookmarkLine(int line) {
    return 'Rida $line';
  }

  @override
  String get resourceName => 'Nimi';

  @override
  String get refreshAction => 'Värskenda';

  @override
  String get moveUp => 'Liiguta üles';

  @override
  String get moveDown => 'Liiguta alla';

  @override
  String get unresolved => 'Lahendamata';

  @override
  String get bookmarkPosition => 'Märgi asukoht';

  @override
  String get bookmarkSetDefault => 'Määra vaikeloendiks';

  @override
  String get bookmarkGoTo => 'Mine järjehoidja juurde';

  @override
  String get bookmarkDetails => 'Järjehoidja üksikasjad';

  @override
  String get bookmarkCreated => 'Loodud';

  @override
  String get bookmarkUpdated => 'Uuendatud';

  @override
  String get bookmarkDateUnknown => 'Pole salvestatud';

  @override
  String get bookmarkTarget => 'Sihtkoht';

  @override
  String get editAction => 'Muuda';

  @override
  String get bookmarkChange => 'Muuda sihtkohta';

  @override
  String get bookmarkRemove => 'Eemalda järjehoidja';

  @override
  String get bookmarkRemoveMissing => 'Eemalda puuduvad järjehoidjad';

  @override
  String get bookmarkUnavailable => 'Pole saadaval';

  @override
  String get bookmarkCopy => 'Kopeeri loendisse';

  @override
  String get bookmarkFailure => 'Järjehoidjate uuendamine ebaõnnestus.';

  @override
  String get bookmarkAdded => 'Järjehoidja lisatud';

  @override
  String get bookmarkSearch => 'Otsi järjehoidjaid';

  @override
  String get clipboardView => 'Vaata';

  @override
  String get clipboardAddExisting => 'Lisa olemasolevale';

  @override
  String get clipboardMarkdownFile => 'Markdown-fail';

  @override
  String get clipboardNote => 'Nextcloudi märge';

  @override
  String get clipboardTopic => 'Writerside’i teema';

  @override
  String get clipboardProject => 'Writerside’i projekt';

  @override
  String get clipboardCopy => 'Kopeeri lõikelauale';

  @override
  String get clipboardRemove => 'Eemalda ajaloost';

  @override
  String get clipboardPosition => 'Lisamise asukoht';

  @override
  String get clipboardBeginning => 'Algus';

  @override
  String get clipboardEnd => 'Lõpp';

  @override
  String get clipboardBrowse => 'Sirvi…';

  @override
  String get searchClipboard => 'Otsi lõikelaua ajaloost';

  @override
  String get saveAsEllipsis => 'Salvesta nimega…';

  @override
  String get shortcutSaveAsDescription =>
      'Salvesta praegune Markdowni dokument uude asukohta';

  @override
  String get documentSaved => 'Salvestatud';

  @override
  String get documentModified => 'Muudetud';

  @override
  String get documentSaving => 'Salvestamine…';

  @override
  String get documentNotSaved => 'Salvestamata';

  @override
  String get documentSaveFailed => 'Salvestamine nurjus';

  @override
  String get documentSaveConflict => 'Konflikt';

  @override
  String get documentFileMissing => 'Fail puudub';

  @override
  String get documentSaveUnverified => 'Faili olek teadmata';

  @override
  String get documentSavedLocally => 'Kohalikult salvestatud';

  @override
  String get documentSyncPending => 'Sünkroonimine ootel';

  @override
  String get documentSyncFailed => 'Sünkroonimine nurjus';

  @override
  String get saveAsSeparateMarkdown =>
      'Vali eraldi Markdowni fail, mis pole juba avatud.';

  @override
  String get notesNewFromRetainedText => 'Uus märge säilitatud tekstist';

  @override
  String get notesAccountThrottled =>
      'Nextcloud palus pausi. Oota enne uuesti sisselogimist.';

  @override
  String get notesSettingsRefreshing =>
      'Notes värskendamine pärast seadete kinnitamist';

  @override
  String get notesExportOperationFailed =>
      'Eksport nurjus enne avaldamist. Kontrolli allikat ja sihtkohta ning ekspordi uuesti.';

  @override
  String get notesRecoveryCreatedNotOpened =>
      'Taastatud märge on salvestatud, kuid ei avanenud. Lahenda ootel redaktori- või omaduste muudatused ning ava see olemasolev märge.';

  @override
  String get notesSettingsPendingNotes =>
      'Ootel märkmed, konfliktid või ebakindlad loomised takistavad muudatust. Sünkrooni või vaata need Notes’is üle ning salvesta säilitatud seadete mustand uuesti.';

  @override
  String get notesSettingsPendingAttachments =>
      'Ootel manuste toimingud takistavad muudatust. Vaata manused Notes’is üle ning salvesta säilitatud seadete mustand uuesti.';

  @override
  String get notesAccountServerAddress =>
      'Kasuta Nextcloudi kanoonilist HTTPS-aadressi ja logi uuesti sisse. Aadressi või ümbersuunamist ei saanud kinnitada.';

  @override
  String get notesAccountUnsupported =>
      'Notes pole saadaval või API pole toetatud. Luba Nextcloud Notes API põhiversiooniga 1, alamversiooniga 4 või uuemaga.';

  @override
  String get notesAccountAuthorizeAgain =>
      'Nextcloud lükkas pääsuandmed tagasi. Volita konto uuesti või ühenda uuesti.';

  @override
  String get notesAccountCheckForbidden =>
      'Nextcloud keelas Notes’i võimaluste kontrolli. Palu administraatoril see lubada ja proovi uuesti.';

  @override
  String get notesAccountMalformed =>
      'Nextcloudi vastust ei saanud kinnitada. Kontrolli serveri paigaldust ja logi uuesti sisse.';

  @override
  String get notesAccountTimedOut =>
      'Sisselogimise aeg sai läbi. Alusta uuesti ja lõpeta volitamine brauseris.';

  @override
  String get notesAccountBrowserUnavailable =>
      'Süsteemi brauser ei avanenud. Kontrolli vaikebrauserit ja logi uuesti sisse.';

  @override
  String get notesAccountNetwork =>
      'Nextcloudiga ei saadud ühendust. Kontrolli võrku ja serverit ning logi uuesti sisse.';

  @override
  String get notesAccountRejected =>
      'Nextcloud lükkas võimaluste päringu tagasi. Kontrolli administraatoriga ligipääsu ja proovi uuesti.';

  @override
  String get notesAccountFailed =>
      'Konto seadistamine nurjus. Proovi uuesti sisse logida.';

  @override
  String get notesTransferSourceChanged =>
      'Allikas muutus pärast ülevaatust. Vaata praegune fail üle või loo uus hetktõmmis.';

  @override
  String get notesTransferUnreadable =>
      'Allikat ei saanud lugeda. Kontrolli faili või kausta ligipääsu ja vaata uuesti üle.';

  @override
  String get notesTransferInvalidSnapshot =>
      'Hetktõmmis on vigane või toetamata. Vali kehtiv BusyMark Notes’i hetktõmmis või Markdown-allikas.';

  @override
  String get notesTransferMediaLimit =>
      'Meedia ületab impordi mahupiiri. Vähenda vastava kirje meediat ja vaata uuesti üle.';

  @override
  String get notesTransferUnsafeSource =>
      'Allikas sisaldab ohtlikku teed. Vali failid allikakausta seest ja vaata uuesti üle.';

  @override
  String get notesTransferDestination =>
      'Eksporti ei saanud kirjutada. Kontrolli sihtkoha ligipääsu ja vaba ruumi ning proovi uuesti.';

  @override
  String get notesTransferOperationFailed =>
      'Edastus ei lõppenud. Vaata vastavad kirjed üle ja proovi uuesti. Varem imporditud kirjed on salvestatud.';

  @override
  String get notesExportPublishedWithOmissions =>
      'Eksport on saadaval koos väljajättudega';

  @override
  String get notesBatchUnchanged => 'Soovitud väärtused olid juba määratud.';

  @override
  String get notesBatchReadOnly =>
      'Märge on kirjutuskaitstud. Kaitstud omadusi muuta ei saa; lemmikuks märkimine on lubatud.';

  @override
  String get notesBatchReviewChanged =>
      'Märge muutus pärast ülevaatust. Vaata selle praegune olek enne toimingu kordamist üle.';

  @override
  String get notesBatchMissing =>
      'Märge pole enam saadaval. Värskenda loendit ja vaata sihtkirjed uuesti üle.';

  @override
  String get notesBatchStorage =>
      'Kohalik salvestamine nurjus. Kontrolli andmeruumi ja proovi seda kirjet uuesti; õnnestunud kirjed on salvestatud.';

  @override
  String get notesBatchDeleteHelp =>
      'BusyMark kontrollib ja kustutab iga märkme eraldi. Serveris olevad märkmed vajavad ühendust.';

  @override
  String get notesBatchDeleteHistoryFailed =>
      'BusyMark ei saanud märget paiksesse ajalukku salvestada. Märge jäeti alles.';

  @override
  String get notesBatchDeleteUncertain =>
      'Nextcloud ei kinnitanud kustutamist. Enne uut katset värskenda märget ja vaata see üle.';

  @override
  String get notesRemoteReviewChanged =>
      'Serveri märge muutus. Liitmise mustand säilis. Vaata uus võrdlus üle ja vali lahendus uuesti.';

  @override
  String get notesReviewRemote =>
      'Olen serveri praeguse versiooni üle vaadanud';

  @override
  String get wsModuleCapsNotPublished => 'Mooduli suurtähereeglit ei avaldata.';

  @override
  String get wsTitleOverridesAction => 'Eksemplari ja sisukorra pealkirjad…';

  @override
  String get wsHeadingNotPublished => 'See koostaja ei avalda seda.';

  @override
  String get wsMarkdownInstanceTitleLimitation =>
      'Kinnitatud koostaja ei avalda Markdowni teemade instantsipealkirju. Olemasolev märgistus säilitatakse; vaata lähteteksti.';

  @override
  String get wsTopicIdentity => 'Teema ID';

  @override
  String get wsElementAnchor => 'Elemendi ankur';

  @override
  String get wsHeadingText => 'Pealkirja tekst';

  @override
  String get wsDefaultTitle => 'Vaikepealkiri';

  @override
  String get wsTopicNavigation => 'Teema navigeerimine';

  @override
  String get wsHeadingOptions => 'Pealkirja atribuudid';

  @override
  String get wsDocumentOptions => 'Dokumendi sätted';

  @override
  String get wsSettingsPresent => 'Koostatud sätted olemas';

  @override
  String get wsTitleOverrideExplanation =>
      'Asendab avaldatud pealkirja; pealkirja tekst ei muutu.';

  @override
  String get wsIgnoreVariables => 'Käsitle muutujaid sõnasõnalise tekstina';

  @override
  String get wsIgnoreVariablesExplanation =>
      'Lubamisel ei asendata muutujalaadset teksti.';

  @override
  String get wsInstanceSelection => 'Spikri instantsid';

  @override
  String get wsInstanceExplanation =>
      'Vali väljundid nimede, rühmade, loendite, välistuste või avaldistega.';

  @override
  String get wsFilterExplanation =>
      'Filtreerib korduvkasutatavat sisu tingimuste järgi; ei vali spikri instantsi.';

  @override
  String get wsContextHelp => 'Kontekstispikri ID';

  @override
  String get wsCapitalization => 'Suur- ja väiketähed';

  @override
  String get wsLibraryTopic => 'Teegi teema';

  @override
  String get wsLastModified => 'Viimati muudetud';

  @override
  String get wsMissingTopicHeading => 'Teema H1 puudub. Lisa see lähtetekstis.';

  @override
  String get wsMultipleTopicHeadings =>
      'Esimene H1 määrab teema pealkirja. Hilisemad H1-d on eraldi pealkirjad.';

  @override
  String get wsTopicIdentityMismatch =>
      'Juure id erineb failinimest tulenevast teema ID-st. Nimeta teemafail ümber või vaata lähteteksti.';

  @override
  String get wsUnsupportedProperties =>
      'Toetamata atribuudid säilitatakse. Vaata neid lähtetekstis.';

  @override
  String get wsGeneratedAnchor => 'Loodud ankur; väärtus loob ülekirjutuse.';

  @override
  String get wsHeadingBuilderLimitation =>
      'Kinnitatud koostaja ei avalda H1 atribuute. Need kuuluvad pealkirjale, mitte XML-juurele.';

  @override
  String get closeOtherTabs => 'Sulge teised vahelehed';

  @override
  String get tocTopicFromTemplate => 'Teema mallist...';

  @override
  String get tocSaveAsTemplate => 'Salvesta mallina';

  @override
  String get tocTemplateDialog => 'Loo teema mallist';

  @override
  String get tocTemplatesEditor => 'Faili- ja koodimallid';

  @override
  String get tocEditTemplates => 'Muuda malle...';

  @override
  String get tocCreateCustomTemplate => 'Loo kohandatud mall...';

  @override
  String get tocTemplateCreated => 'Mall loodud';

  @override
  String get tocTemplateDefault => 'Vaikimisi';

  @override
  String get tocTemplateCustom => 'Kohandatud';

  @override
  String get tocTemplateFilename => 'Failinimi:';

  @override
  String get tocTemplateMarkdown => 'Markdown (.md)';

  @override
  String get tocTemplateXml => 'XML (.topic)';

  @override
  String get tocTemplatesInternal => 'Sisemised';

  @override
  String get tocTemplateUnnamed => 'Nimetu';

  @override
  String get tocTemplateNew => 'Uus mall...';

  @override
  String get tocTemplateName => 'Nimi:';

  @override
  String get tocTemplateExtension => 'Laiend:';

  @override
  String get tocTemplateLoadError =>
      'Malle ei saanud laadida. Olemasolevaid malle pole muudetud.';

  @override
  String get tocTemplateSaveError =>
      'Malle ei saanud salvestada. Muudatused on siin endiselt alles.';

  @override
  String get tocTemplateConflict =>
      'Malle muudeti teises aknas. Tühista ja ava redaktor uuesti.';

  @override
  String get tocTemplateDuplicateName =>
      'Selle nime ja laiendiga mall on juba olemas.';

  @override
  String get tocTemplateFormat => 'Vorming:';

  @override
  String get tocTemplateReset => 'Lähtesta';

  @override
  String get tocTemplateRetry => 'Proovi uuesti';

  @override
  String tocRemoveElementsDialog(int count) {
    return 'Eemalda $count sisukorraelementi';
  }

  @override
  String get tocRemoveElementsRetainFiles =>
      'Nende sisukorraelementidega seotud lähtefaile ei kustutata.';

  @override
  String get tocOk => 'OK';

  @override
  String get tocSelectExistingTopic =>
      'Vali praegusesse eksemplari lisatav teema';

  @override
  String get tocGroupName => 'Rühma nimi';

  @override
  String get tocMoveLineUp => 'Liiguta rida üles';

  @override
  String get tocMoveLineDown => 'Liiguta rida alla';

  @override
  String get tocEmptyMdTopic => 'Tühi MD-teema';

  @override
  String get tocEmptyXmlTopic => 'Tühi XML-teema';

  @override
  String get tocCopySpecial => 'Erikopeerimine';

  @override
  String tocCopyFileName(String name) {
    return 'Teemafaili nimi \'$name\'';
  }

  @override
  String get tocCopyFilePath => 'Teemafaili tee';

  @override
  String tocCopyTopicTitle(String title) {
    return 'Teema pealkiri \'$title\'';
  }

  @override
  String tocCopyElementId(String id) {
    return 'Sisukorra elemendi ID \'$id\'';
  }

  @override
  String get tocCopyFileNameUnavailable => 'Teemafaili nimi';

  @override
  String get tocCopyTopicTitleUnavailable => 'Teema pealkiri';

  @override
  String get tocCopyElementIdUnavailable => 'Sisukorra elemendi ID';

  @override
  String get tocEditTitleAction => 'Muuda pealkirja...';

  @override
  String get tocEditTitleDialog => 'Muuda pealkirja';

  @override
  String get tocRemoveElementAction => 'Eemalda sisukorra element...';

  @override
  String get tocSetHomePage => 'Määra avaleheks';

  @override
  String tocGoToElement(String fileName) {
    return 'Mine sisukorra elemendi juurde failis \'$fileName\'';
  }

  @override
  String get tocSynchronize => 'Sünkrooni sisukord ja redaktor';

  @override
  String get tocEmptyGroupAction => 'Tühi rühm';

  @override
  String get tocNewEmptyGroup => 'Uus tühi rühm';

  @override
  String get tocGroupAction => 'Rühmita';

  @override
  String get tocNewGroup => 'Uus rühm';

  @override
  String get tocSortChildren => 'Sordi alamteemad tähestikuliselt';

  @override
  String get tocLinkTopicFiles => 'Lingi teemafailid sisukorraga...';

  @override
  String get addLocalMarkdownFiles => 'Lisa kohalikud Markdown-failid';

  @override
  String get tocTitleField => 'Sisukorra pealkiri:';

  @override
  String get tocTopicTitleField => 'Teema pealkiri:';

  @override
  String get tocAdvancedSettings => 'Täpsemad seaded';

  @override
  String tocInstanceTitleField(String instanceId) {
    return 'Pealkiri eksemplarile \'$instanceId\':';
  }

  @override
  String get tocOnlyTitleField => 'Ainult sisukorra pealkiri:';

  @override
  String get tocInstanceTitleExplanation =>
      'Kasutatakse ainult praeguse eksemplari jaoks. Vaikimisi päritakse teema pealkirjast.';

  @override
  String get tocOnlyTitleExplanation =>
      'Kasutatakse ainult sisukorras. Vaikimisi päritakse teema pealkirjast või eksemplaripõhisest pealkirjast, kui see on määratud. Pealkirjade selgitused leiate';

  @override
  String get tocTitleDocumentationLink => 'siit';

  @override
  String get tocFindUsages => 'Otsi';

  @override
  String get tocRefactorMenu => 'Refaktoreeri';

  @override
  String get tocSafeDelete => 'Turvaline kustutamine';

  @override
  String get tocDuplicate => 'Dubleeri';

  @override
  String get tocDuplicateFilename => 'Teemafaili nimi:';

  @override
  String get tocDuplicateDialog => 'Dubleeri teema';

  @override
  String get pdfTitlePage => 'Tiitelleht';

  @override
  String get pdfIncludeTitlePage => 'Lisa tiitelleht';

  @override
  String get pdfTitlePageNote =>
      'Sellel lehel pole päist, jalust ega nähtavat leheküljenumbrit.';

  @override
  String get pdfTitlePageTitle => 'Pealkiri';

  @override
  String get pdfTitlePageSubtitle => 'Alapealkiri';

  @override
  String get pdfTitlePageAuthor => 'Autor';

  @override
  String get pdfTitlePageOrganization => 'Organisatsioon';

  @override
  String get pdfTitlePageVersion => 'Versioon';

  @override
  String get pdfTitlePageDate => 'Kuupäev';

  @override
  String get pdfTitlePageTitleRequired => 'Sisesta tiitellehe pealkiri.';

  @override
  String get pdfTocSectionNote =>
      'Algab eraldi lehelt ja võib hõlmata mitut lehte.';

  @override
  String get appTitle => 'BusyMark';

  @override
  String get appSubtitle =>
      'Markdowni failide ja Writerside’iga ühilduvate dokumentatsiooniprojektide redaktor.';

  @override
  String get aboutBusyMark => 'Teave BusyMarki kohta';

  @override
  String get aboutTagline =>
      'Tööruum Markdowni dokumentide, Nextcloud Notesi ja Writerside’i projektide jaoks.';

  @override
  String get aboutAppInformation => 'Rakenduse teave';

  @override
  String get aboutLicenseLabel => 'Litsents';

  @override
  String get aboutLicenseName => 'Apache License 2.0';

  @override
  String get aboutWebsite => 'Veebisait';

  @override
  String get aboutSourceCode => 'Lähtekood';

  @override
  String get reportIssue => 'Teata probleemist';

  @override
  String get feedbackCategory => 'Kategooria';

  @override
  String get feedbackChooseCategory => 'Vali kategooria';

  @override
  String get feedbackCategoryProblem => 'Probleem või viga';

  @override
  String get feedbackCategoryFeature => 'Funktsioonisoov';

  @override
  String get feedbackCategoryPrivacySecurity => 'Privaatsus- või turvamure';

  @override
  String get feedbackCategoryUsability => 'Kasutatavusmure';

  @override
  String get feedbackCategoryOther => 'Muu';

  @override
  String get feedbackSubject => 'Teema';

  @override
  String get feedbackMessage => 'Üksikasjalik sõnum';

  @override
  String get feedbackReplyEmail =>
      'E-posti aadress vastuse saamiseks (valikuline)';

  @override
  String get feedbackIncludeTechnicalDetails => 'Lisa tehnilised andmed';

  @override
  String get feedbackTechnicalDetailsDisclosure =>
      'Kui see on lubatud, lisatakse ainult Linuxi operatsioonisüsteemi versioon ja BusyMarki rakenduse lokaat. Logisid, faile, kontoandmeid ega muid diagnostikaandmeid ei lisata.';

  @override
  String get feedbackSubmit => 'Saada';

  @override
  String get feedbackSubmitting => 'Saatmine…';

  @override
  String get feedbackCategoryRequired => 'Vali kategooria.';

  @override
  String get feedbackSubjectLength => 'Teema peab olema 3–120 märki pikk.';

  @override
  String get feedbackMessageLength => 'Sõnum peab olema 10–5000 märki pikk.';

  @override
  String get feedbackReplyEmailInvalid =>
      'Sisesta kehtiv e-posti aadress või jäta see väli tühjaks.';

  @override
  String get feedbackConnectionFailure =>
      'BusyMark ei saanud ühendust luua. Kontrolli internetiühendust ja proovi uuesti.';

  @override
  String get feedbackTimeoutFailure => 'Päring aegus. Proovi uuesti.';

  @override
  String get feedbackRateLimitedFailure =>
      'Selle ühenduse kaudu saadeti liiga palju teateid. Oota ja proovi uuesti.';

  @override
  String get feedbackRejectedFailure =>
      'Server lükkas teate tagasi. Kontrolli vormivälju ja proovi uuesti.';

  @override
  String get feedbackServerFailure =>
      'Server ei saanud teadet vastu võtta. Proovi hiljem uuesti.';

  @override
  String feedbackSuccess(String id) {
    return 'Tagasiside saadetud. Viite ID: $id';
  }

  @override
  String get advanced => 'Täpsemad sätted';

  @override
  String get addToGit => 'Lisa Giti';

  @override
  String get appearance => 'Välimus';

  @override
  String get apply => 'Rakenda';

  @override
  String get back => 'Tagasi';

  @override
  String get bottomLeft => 'All vasakul';

  @override
  String get bottomRight => 'All paremal';

  @override
  String get cancel => 'Tühista';

  @override
  String get choose => 'Vali';

  @override
  String get chooseLocation => 'Vali asukoht';

  @override
  String get copy => 'Kopeeri';

  @override
  String get copyPlainText => 'Kopeeri lihttekstina';

  @override
  String get clipboardCopyFailed => 'Valikut ei saanud lõikelauale kopeerida.';

  @override
  String get copyName => 'Kopeeri nimi';

  @override
  String get copyFileName => 'Kopeeri failinimi';

  @override
  String get copyPath => 'Kopeeri tee';

  @override
  String get create => 'Loo';

  @override
  String get creating => 'Loomine…';

  @override
  String get cut => 'Lõika';

  @override
  String get promoteSection => 'Tõsta jaotise taset';

  @override
  String get demoteSection => 'Langeta jaotise taset';

  @override
  String get moveSectionUp => 'Liiguta jaotis üles';

  @override
  String get moveSectionDown => 'Liiguta jaotis alla';

  @override
  String get confirmDeleteSectionTitle => 'Kas kustutada jaotis?';

  @override
  String confirmDeleteSectionMessage(String name) {
    return 'Kas kustutada „$name” ja kogu selle jaotise sisu? Seda toimingut ei saa tagasi võtta.';
  }

  @override
  String get darkTheme => 'Tume';

  @override
  String get delete => 'Kustuta';

  @override
  String get discard => 'Hülga';

  @override
  String get editor => 'Redaktor';

  @override
  String get file => 'Fail';

  @override
  String get fileHistory => 'Faili ajalugu';

  @override
  String get folder => 'Kaust';

  @override
  String get insert => 'Lisa';

  @override
  String get keyboardShortcuts => 'Kiirklahvid';

  @override
  String get commandUnavailableInContext =>
      'See käsk pole praeguses kontekstis saadaval.';

  @override
  String get lightTheme => 'Hele';

  @override
  String get mainMenu => 'Peamenüü';

  @override
  String get fullScreen => 'Täisekraan';

  @override
  String get markdown => 'Markdown';

  @override
  String get newResource => 'Uus';

  @override
  String get open => 'Ava';

  @override
  String get openInFiles => 'Ava failihalduris';

  @override
  String get pathActions => 'Failitee toimingud';

  @override
  String get outline => 'Liigendus';

  @override
  String get overwrite => 'Kirjuta üle';

  @override
  String get paste => 'Aseta';

  @override
  String get reading => 'Lugemisvaade';

  @override
  String get removeFromRecent => 'Eemalda hiljutiste seast';

  @override
  String get recent => 'Hiljutised';

  @override
  String get redo => 'Tee uuesti';

  @override
  String get save => 'Salvesta';

  @override
  String get search => 'Otsi';

  @override
  String get selectAll => 'Vali kõik';

  @override
  String get settings => 'Sätted';

  @override
  String get source => 'Lähtekood';

  @override
  String get split => 'Kaksikvaade';

  @override
  String get systemTheme => 'Süsteem';

  @override
  String get theme => 'Kujundus';

  @override
  String get appLanguage => 'Keel';

  @override
  String get systemLanguage => 'Süsteemi keel';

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
  String get toggleSidebar => 'Külgpaneel';

  @override
  String get topLeft => 'Ülal vasakul';

  @override
  String get topRight => 'Ülal paremal';

  @override
  String get undo => 'Võta tagasi';

  @override
  String get validate => 'Valideeri';

  @override
  String get validation => 'Valideerimine';

  @override
  String get viewMode => 'Vaaterežiim';

  @override
  String get welcome => 'Tere tulemast';

  @override
  String get writerside => 'Writerside';

  @override
  String get xml => 'XML';

  @override
  String get fileTypeMarkdown => 'Markdown';

  @override
  String get fileTypeImages => 'Pildid';

  @override
  String get openMarkdownFile => 'Ava Markdowni fail';

  @override
  String get markdownFileExtensions => '.md või .markdown';

  @override
  String get openFolderOrWritersideProject =>
      'Ava kaust või Writerside’i projekt';

  @override
  String get markdownFolderOrWritersideProject =>
      'Markdowni kaust või Writerside’iga ühilduv projekt';

  @override
  String get noOpenFile => 'Ühtegi faili pole avatud';

  @override
  String get shortcutDeleteTreeItemDescription =>
      'Kustuta failivaates valitud üksus või eemalda valitud teema sisukorrast';

  @override
  String get shortcutGroupGeneral => 'Üldine';

  @override
  String get home => 'Avaleht';

  @override
  String get openMenu => 'Avamismenüü';

  @override
  String get newNextcloudNote => 'Uus Nextcloudi märge';

  @override
  String get shortcutNewDocument => 'Uue ressursi menüü';

  @override
  String get shortcutNewDocumentDescription => 'Kuva ressursside loomise menüü';

  @override
  String get shortcutOpenDescription => 'Kuva ressursside avamise menüü';

  @override
  String get shortcutSaveDescription => 'Salvesta praegune dokument';

  @override
  String get shortcutSearchDescription => 'Otsi praegusest tööruumist';

  @override
  String get shortcutKeyboardShortcutsDescription =>
      'Kohanda rakenduse kiirklahve';

  @override
  String get shortcutSyntaxReferenceDescription => 'Ava süntaksiviide';

  @override
  String get shortcutSettingsDescription => 'Ava BusyMarki sätted';

  @override
  String get shortcutNextTab => 'Järgmine vahekaart';

  @override
  String get shortcutNextTabDescription =>
      'Liigu järgmisele avatud vahekaardile';

  @override
  String get shortcutPreviousTab => 'Eelmine vahekaart';

  @override
  String get shortcutPreviousTabDescription =>
      'Liigu eelmisele avatud vahekaardile';

  @override
  String get shortcutCloseTab => 'Sulge vahekaart';

  @override
  String get shortcutCloseTabDescription => 'Sulge aktiivne vahekaart';

  @override
  String get shortcutCloseAllTabs => 'Sulge kõik vahekaardid';

  @override
  String get shortcutCloseAllTabsDescription => 'Sulge kõik avatud vahekaardid';

  @override
  String get shortcutGroupTextEditing => 'Teksti redigeerimine';

  @override
  String get shortcutSelectAllDescription =>
      'Vali lähtekoodirežiimis kogu tekst; redaktorirežiimis vajuta kaks korda, et valida kõik plokid';

  @override
  String get shortcutCutDescription => 'Lõika valitud tekst';

  @override
  String get shortcutCopyDescription => 'Kopeeri valitud tekst';

  @override
  String get shortcutPasteDescription => 'Aseta lõikelaualt';

  @override
  String get shortcutPastePlainTextDescription =>
      'Aseta lõikelaua tekst vorminduseta';

  @override
  String get shortcutUndoDescription => 'Võta viimane muudatus tagasi';

  @override
  String get shortcutRedoDescription => 'Taasta viimati tagasivõetud muudatus';

  @override
  String get shortcutInsertIndentation => 'Sisesta taane';

  @override
  String get shortcutInsertIndentationDescription =>
      'Sisesta kursori asukohta taane';

  @override
  String get shortcutOutdentSource => 'Vähenda lähtekoodi taanet';

  @override
  String get shortcutOutdentSourceDescription =>
      'Eemalda lähtekoodirežiimis üks taandetase';

  @override
  String get shortcutEscape => 'Sulge otsing või tühista plokkide valik';

  @override
  String get shortcutEscapeDescription =>
      'Sulge tööruumi otsing või tühista plokkide valik redaktorirežiimis';

  @override
  String get shortcutGroupFormatting => 'Vormindamine';

  @override
  String get shortcutBoldDescription =>
      'Lülita valitud tekstil paks kiri sisse või välja';

  @override
  String get shortcutItalicDescription =>
      'Lülita valitud teksti kursiivvormindus sisse või välja';

  @override
  String get shortcutUnderlineDescription =>
      'Lülita valitud teksti allajoonimine sisse või välja';

  @override
  String get shortcutLinkDescription => 'Lisa või muuda linki';

  @override
  String get shortcutInlineCodeDescription =>
      'Lülita valitud teksti reasisene koodivormindus sisse või välja';

  @override
  String get shortcutStrikethroughDescription =>
      'Lülita valitud teksti läbikriipsutus sisse või välja';

  @override
  String get shortcutGroupBlocks => 'Plokid';

  @override
  String get shortcutParagraphDescription => 'Muuda praegune plokk lõiguks';

  @override
  String get shortcutHeading1Description =>
      'Muuda praegune plokk 1. taseme pealkirjaks';

  @override
  String get shortcutHeading2Description =>
      'Muuda praegune plokk 2. taseme pealkirjaks';

  @override
  String get shortcutHeading3Description =>
      'Muuda praegune plokk 3. taseme pealkirjaks';

  @override
  String get shortcutHeading4Description =>
      'Muuda praegune plokk 4. taseme pealkirjaks';

  @override
  String get shortcutHeading5Description =>
      'Muuda praegune plokk 5. taseme pealkirjaks';

  @override
  String get shortcutHeading6Description =>
      'Muuda praegune plokk 6. taseme pealkirjaks';

  @override
  String get shortcutGroupLists => 'Loendid';

  @override
  String get numberedList => 'Nummerdatud loend';

  @override
  String get shortcutNumberedListDescription =>
      'Lülita nummerdatud loendi vormindus sisse või välja';

  @override
  String get bulletedList => 'Täpploend';

  @override
  String get shortcutBulletedListDescription =>
      'Lülita täpploendi vormindus sisse või välja';

  @override
  String get checklist => 'Kontrollnimekiri';

  @override
  String get shortcutChecklistDescription =>
      'Lülita kontrollnimekirja vormindus sisse või välja';

  @override
  String get shortcutGroupSidebar => 'Külgpaneel';

  @override
  String get contentViewMenu => 'Sisuvaade';

  @override
  String get sidebarViewMenu => 'Külgriba vaade';

  @override
  String get createMarkdownFile => 'Loo Markdowni fail';

  @override
  String get createMarkdownFileDescription =>
      'Alusta salvestamata kohalikku Markdowni dokumenti';

  @override
  String get createWritersideProject => 'Loo Writerside’i projekt';

  @override
  String get createWritersideProjectDescription =>
      'Alusta kohalikku Writerside’iga ühilduvat projekti';

  @override
  String get defaultProjectName => 'Dokumentatsioon';

  @override
  String get defaultInstanceName => 'Kasutusjuhend';

  @override
  String get defaultStartTopicTitle => 'Alustamine';

  @override
  String get projectName => 'Projekti nimi';

  @override
  String get directoryName => 'Kataloogi nimi';

  @override
  String get instanceName => 'Eksemplari nimi';

  @override
  String get instanceId => 'Eksemplari ID';

  @override
  String get startTopicTitle => 'Avalehteema pealkiri';

  @override
  String get location => 'Asukoht';

  @override
  String get projectNameRequired => 'Projekti nimi on nõutav.';

  @override
  String get directoryNameRequired => 'Kataloogi nimi on nõutav.';

  @override
  String get useSingleSafeDirectoryName => 'Kasuta üht ohutut katalooginime.';

  @override
  String get useLowercaseIdentifier =>
      'Kasuta väiketähtedest, numbritest, allkriipsudest või sidekriipsudest koosnevat identifikaatorit.';

  @override
  String get startTopicTitleRequired => 'Avalehteema pealkiri on nõutav.';

  @override
  String get createWritersideProjectFailed =>
      'Writerside’i projekti loomine nurjus.';

  @override
  String get settingsTitle => 'BusyMarki sätted';

  @override
  String get autoSave => 'Automaatne salvestamine';

  @override
  String get autoSaveDescription =>
      'Salvesta failimuudatused pärast lühikest tegevusetust automaatselt.';

  @override
  String get wordWrap => 'Reamurdmine';

  @override
  String get wordWrapDescription =>
      'Murrab pikad read redaktori laiusele, selle asemel et horisontaalselt kerida.';

  @override
  String get editorFontSize => 'Redaktori fondi suurus';

  @override
  String get validateOnEdit => 'Valideeri muutmisel';

  @override
  String get clearRecentWorkspaces => 'Tühjenda hiljutiste kirjete loend';

  @override
  String get editingButtonsPosition => 'Redigeerimisnuppude asukoht';

  @override
  String get editingButtonsPositionDescription =>
      'Vali, kus kuvatakse hõljuvad WYSIWYG-redigeerimisnupud.';

  @override
  String get editingButtonsDirection => 'Redigeerimisnuppude paigutussuund';

  @override
  String get editingButtonsDirectionDescription =>
      'Vali, kas hõljuvad WYSIWYG-redigeerimisnupud paigutatakse horisontaalselt või vertikaalselt.';

  @override
  String get horizontal => 'Horisontaalne';

  @override
  String get vertical => 'Vertikaalne';

  @override
  String get privacy => 'Privaatsus';

  @override
  String get allowRemoteImages => 'Laadi välispildid';

  @override
  String get allowRemoteImagesDescription =>
      'Luba Markdowni eelvaatel ja redaktoril laadida pilte HTTP- ja HTTPS-aadressidelt.';

  @override
  String get clearRemoteImagePermissions => 'Kustuta tööruumide pildiõigused';

  @override
  String get clearRemoteImagePermissionsDescription =>
      'Unusta kõik tööruumide kaugpiltide õigused.';

  @override
  String get clearGitWorkspaceTrust =>
      'Tühjenda usaldatud Giti tööruumide loend';

  @override
  String get clearGitWorkspaceTrustDescription =>
      'Küsi varem usaldatud tööruumides Giti funktsioonide lubamisel uuesti kinnitust.';

  @override
  String get settingsEditingButtonsSectionTitle => 'Redigeerimisnupud';

  @override
  String get spellingDictionaries => 'Õigekirjasõnastikud';

  @override
  String get spellingDictionariesDescription =>
      'Õigekirjasõnastike installimine ja haldamine';

  @override
  String get settingsDictionariesSectionTitle => 'Sõnastikud';

  @override
  String get availableSpellingDictionaries => 'Saadaolevad sõnastikud';

  @override
  String get customSpellingDictionaries => 'Kohandatud sõnastikud';

  @override
  String get spellingDictionaryProblems => 'Sõnastikuprobleemid';

  @override
  String get settingsWindowSectionTitle => 'Aken';

  @override
  String get settingsReopenWorkspaceOnStartupTitle =>
      'Eelmise tööruumi taasavamine käivitamisel';

  @override
  String get settingsReopenWorkspaceOnStartupDescription =>
      'Ava BusyMarki käivitamisel eelmise seansi tööruum ja vahekaardid.';

  @override
  String get settingsConfirmCloseWithUnsavedChangesTitle =>
      'Küsi salvestamata muudatuste korral enne sulgemist kinnitust';

  @override
  String get settingsConfirmCloseWithUnsavedChangesDescription =>
      'Küsi enne BusyMarki sulgemist kinnitust, kui dokumentides on salvestamata muudatusi.';

  @override
  String get closeUnsavedChangesTitle => 'Salvestamata muudatused';

  @override
  String get closeUnsavedChangesSingleMessage =>
      'Selles dokumendis on salvestamata muudatusi. Kas salvestada muudatused enne BusyMarki sulgemist?';

  @override
  String closeUnsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dokumendis on salvestamata muudatusi. Kas salvestada muudatused enne BusyMarki sulgemist?',
      one:
          'Ühes dokumendis on salvestamata muudatusi. Kas salvestada muudatused enne BusyMarki sulgemist?',
      zero: 'Kas salvestada muudatused enne BusyMarki sulgemist?',
    );
    return '$_temp0';
  }

  @override
  String get closeUnsavedChangesCancel => 'Tühista';

  @override
  String get closeUnsavedChangesDiscard => 'Hülga';

  @override
  String get closeUnsavedChangesSave => 'Salvesta';

  @override
  String get currentFile => 'praegune fail';

  @override
  String get unsavedChanges => 'Salvestamata muudatused';

  @override
  String unsavedChangesMessage(String fileName) {
    return 'Failis $fileName on salvestamata muudatusi. Kas salvestada need enne jätkamist?';
  }

  @override
  String unsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dokumendil on salvestamata muudatusi. Salvestage need enne jätkamist.',
      one:
          '1 dokumendil on salvestamata muudatusi. Salvestage see enne jätkamist.',
    );
    return '$_temp0';
  }

  @override
  String get fileChangedOnDisk => 'Faili on kettal muudetud';

  @override
  String get fileChangedOnDiskMessage =>
      'Seda faili on pärast avamist kettal muudetud. Kas kirjutada see üle?';

  @override
  String get untitledMarkdownFileName => 'Nimetu.md';

  @override
  String get unorderedList => 'Järjestamata loend';

  @override
  String get orderedList => 'Järjestatud loend';

  @override
  String get taskList => 'Ülesandeloend';

  @override
  String get toggleTaskChecked => 'Märgi ülesanne tehtuks või tegemata';

  @override
  String get indentListItem => 'Suurenda loendiüksuse taanet';

  @override
  String get outdentListItem => 'Vähenda loendiüksuse taanet';

  @override
  String get blockquote => 'Plokktsitaat';

  @override
  String get codeBlock => 'Koodiplokk';

  @override
  String get codeBlockLanguage => 'Koodiploki keel';

  @override
  String get image => 'Pilt';

  @override
  String get video => 'Video';

  @override
  String get openVideo => 'Esita videot';

  @override
  String get pauseVideo => 'Peata video';

  @override
  String get videoUnavailable => 'Video pole saadaval';

  @override
  String get videoPreview => 'Video eelvaade';

  @override
  String get diagnosticWritersideVideoMissingSource =>
      'Videol puudub atribuut src.';

  @override
  String diagnosticWritersideVideoUnsupportedSource(String source) {
    return 'Toetamata videoallikas: $source';
  }

  @override
  String diagnosticWritersideVideoMissingFile(String source) {
    return 'Videofaili pole olemas: $source';
  }

  @override
  String diagnosticWritersideVideoMissingPreview(String preview) {
    return 'Video eelvaatepilti pole olemas: $preview';
  }

  @override
  String get inlineImage => 'Reasisene pilt';

  @override
  String get table => 'Tabel';

  @override
  String get htmlBlock => 'HTML-plokk';

  @override
  String get htmlContentDefault => 'HTML-sisu';

  @override
  String get shortcutHtmlBlockDescription => 'Lisa või muuda HTML-plokki';

  @override
  String get renderedHtml => 'Kuvatud HTML';

  @override
  String get editHtml => 'Muuda HTML-i';

  @override
  String get htmlSource => 'HTML-lähtekood';

  @override
  String get thematicBreak => 'Eraldusjoon';

  @override
  String get bold => 'Paks kiri';

  @override
  String get italic => 'Kursiiv';

  @override
  String get underline => 'Allajoonimine';

  @override
  String get strikethrough => 'Läbikriipsutus';

  @override
  String get inlineCode => 'Reasisene kood';

  @override
  String get link => 'Link';

  @override
  String get hardLineBreak => 'Sundreavahetus';

  @override
  String get insertBlankLine => 'Lisa tühi rida';

  @override
  String get textStyle => 'Tekstilaad';

  @override
  String get paragraph => 'Lõik';

  @override
  String get heading1 => 'Pealkiri 1';

  @override
  String get heading2 => 'Pealkiri 2';

  @override
  String get heading3 => 'Pealkiri 3';

  @override
  String get heading4 => 'Pealkiri 4';

  @override
  String get heading5 => 'Pealkiri 5';

  @override
  String get heading6 => 'Pealkiri 6';

  @override
  String headingLevelAbbreviation(int level) {
    return 'H$level';
  }

  @override
  String get deleteTable => 'Kustuta tabel';

  @override
  String tableColumnNumber(int columnNumber) {
    return 'Veerg $columnNumber';
  }

  @override
  String get insertColumnLeft => 'Lisa veerg vasakule';

  @override
  String get insertColumnRight => 'Lisa veerg paremale';

  @override
  String get deleteColumn => 'Kustuta veerg';

  @override
  String get tableAlignmentUnspecified => 'Joondus: määramata';

  @override
  String get tableAlignmentLeft => 'Joondus: vasakule';

  @override
  String get tableAlignmentCenter => 'Joondus: keskele';

  @override
  String get tableAlignmentRight => 'Joondus: paremale';

  @override
  String tableRowNumber(int rowNumber) {
    return 'Rida $rowNumber';
  }

  @override
  String get insertRowAbove => 'Lisa rida ülespoole';

  @override
  String get insertRowBelow => 'Lisa rida allapoole';

  @override
  String get deleteRow => 'Kustuta rida';

  @override
  String get tableHeaderHint => 'Päis';

  @override
  String get tableCellHint => 'Lahter';

  @override
  String get language => 'Keel';

  @override
  String get hideEditingButtons => 'Peida redigeerimisnupud';

  @override
  String get showEditingButtons => 'Kuva redigeerimisnupud';

  @override
  String get altText => 'Asetekst';

  @override
  String get editorPlaceholderText => 'tekst';

  @override
  String get editorPlaceholderCode => 'kood';

  @override
  String get editorPlaceholderAltText => 'asetekst';

  @override
  String get describeTheImage => 'Kirjelda pilti';

  @override
  String get columns => 'Veerud';

  @override
  String get rows => 'Read';

  @override
  String tableHeaderNumber(int columnNumber) {
    return 'Päis $columnNumber';
  }

  @override
  String get tableCellDefault => 'Lahter';

  @override
  String get noImageSource => 'Pildiallikas puudub';

  @override
  String get remoteImageBlocked => 'Välispilt on blokeeritud';

  @override
  String get remoteImageBlockedTooltip =>
      'Välispilt on blokeeritud. Laadimisvalikute nägemiseks klõpsa.';

  @override
  String get remoteImagesBlockedTitle => 'Välispildid on blokeeritud';

  @override
  String get remoteImagesBlockedMessage =>
      'See dokument viitab internetis olevatele piltidele. Nende laadimine võib avaldada pildi majutajale teie võrguteavet.';

  @override
  String get loadThisRemoteImage => 'Laadi see pilt';

  @override
  String get remoteImageMoreOptions => 'Rohkem valikuid…';

  @override
  String get remoteImageMoreOptionsTitle => 'Kaugpiltide õigused';

  @override
  String get loadRemoteImagesInDocument => 'Laadi selle dokumendi pildid';

  @override
  String get remoteImageUntilClose => 'Kuni selle dokumendi sulgemiseni.';

  @override
  String remoteImageWorkspacePermissionDetail(String workspace) {
    return 'Lubab kaugpildid tööruumis $workspace, kuni kustutad tööruumide õigused privaatsusseadetes.';
  }

  @override
  String get remoteImageGlobalPermissionDetail =>
      'Lubab kaugpildid kogu BusyMarkis, kuni lülitad selle privaatsusseadetes välja.';

  @override
  String get remoteImageGlobalSettingsDetail =>
      'Luba kaugpildid kogu BusyMarkis. Tööruumide õigusi hallatakse eraldi.';

  @override
  String get loadRemoteImagesForWorkspace => 'Luba selles tööruumis alati';

  @override
  String get alwaysLoadRemoteImages => 'Laadi välispildid alati';

  @override
  String get hideSidebar => 'Peida külgriba';

  @override
  String get showSidebar => 'Näita külgriba';

  @override
  String get showPreview => 'Kuva eelvaade';

  @override
  String get hidePreview => 'Peida eelvaade';

  @override
  String get workspaceKindUnsavedMarkdown => 'Salvestamata Markdowni fail';

  @override
  String get workspaceKindSingleMarkdown => 'Üksik Markdowni fail';

  @override
  String get workspaceKindMarkdownFolder => 'Markdowni kaust';

  @override
  String get workspaceKindWritersideModule => 'Writerside’i moodul';

  @override
  String get problems => 'Probleemid';

  @override
  String diagnosticCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diagnostikateadet',
      one: '1 diagnostikateade',
      zero: 'Diagnostikateateid pole',
    );
    return '$_temp0';
  }

  @override
  String get files => 'Failid';

  @override
  String get toc => 'Sisukord';

  @override
  String get tocActions => 'Sisukorra toimingud';

  @override
  String get markdownUnsaved => 'Markdown – salvestamata';

  @override
  String workspaceDetail(String kind, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faili',
      one: '1 fail',
    );
    return '$kind – $_temp0';
  }

  @override
  String get noFiles => 'Faile pole';

  @override
  String get newFile => 'Uus fail';

  @override
  String get noWritersideToc => 'Writerside’i sisukord puudub';

  @override
  String get tocSection => 'Sisukorra jaotis';

  @override
  String get newTopic => 'Uus teema';

  @override
  String get newChildTopic => 'Uus alamteema';

  @override
  String get newSiblingTopic => 'Uus teema';

  @override
  String get renameTopicFile => 'Nimeta teemafail ümber';

  @override
  String get topicPlacement => 'Paigutus sisukorras';

  @override
  String get tocRoot => 'Sisukorra juurtasemel';

  @override
  String get afterSelectedTopic => 'Valitud teema järel';

  @override
  String get insideSelectedTopic => 'Valitud teema all';

  @override
  String get pasteAfterTopic => 'Aseta järele';

  @override
  String get pasteAsChildTopic => 'Aseta alamteemaks';

  @override
  String get removeFromToc => 'Eemalda sisukorrast';

  @override
  String get confirmRemoveFromTocTitle => 'Kas eemaldada sisukorrast?';

  @override
  String confirmRemoveFromTocMessage(String name) {
    return 'Kas eemaldada „$name” sellest sisukorrast? Teemafail säilitatakse.';
  }

  @override
  String get confirmDeleteTopicTitle => 'Kas kustutada teemafail?';

  @override
  String confirmDeleteTopicMessage(String name) {
    return 'Kas kustutada „$name” ja eemaldada see kõigist sisukordadest? Seda toimingut ei saa tagasi võtta.';
  }

  @override
  String get safeDeleteTopicFile => 'Kustuta teemafail turvaliselt…';

  @override
  String get removeTocElement => 'Eemalda sisukorraelement';

  @override
  String get removeTocElements => 'Eemalda sisukorraelemendid';

  @override
  String get reviewUsages => 'Vaata kasutuskohad üle';

  @override
  String get deleteTopicFile => 'Kustuta teemafail';

  @override
  String get removeAction => 'Eemalda';

  @override
  String topicRemovalSummary(String topic) {
    return 'Kas eemaldada sisukorra element „$topic”? Sisukorraga seotud lähtefaili ei kustutata.';
  }

  @override
  String safeDeleteTopicSummary(String topic) {
    return 'Kustuta „$topic” ja uuenda kogu Writerside’i projektis turvaliselt sellele viitavad kohad.';
  }

  @override
  String childTopicsPromoted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alamteemat liigub ühe taseme võrra üles.',
      one: '1 alamteema liigub ühe taseme võrra üles.',
    );
    return '$_temp0';
  }

  @override
  String get topicIsHomePageRemovalWarning =>
      'See teema on selle eksemplari avaleht. Vali teine avaleht enne selle eemaldamist sisukorrast.';

  @override
  String get newHomePage => 'Uus avaleht';

  @override
  String get chooseHomePage => 'Vali avaleht';

  @override
  String get noHomePageReplacement =>
      'Lisa või lingi sellele eksemplarile teine sobiv teema enne selle avalehe eemaldamist.';

  @override
  String get topicIsStartPageRemovalWarning =>
      'See teema on eksemplari avaleht. Määra teine avaleht enne selle lähtefaili kustutamist.';

  @override
  String topicUsagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leiti $count kasutuskohta.',
      one: 'Leiti $count kasutuskoht.',
    );
    return '$_temp0';
  }

  @override
  String get noBreakingTopicUsages =>
      'Ei leitud viiteid, mis selle toimingu tõttu katkeksid.';

  @override
  String get topicUsagesFound =>
      'BusyMark leidis järgmised viited sellele teemale.';

  @override
  String get topicUsageTocElements => 'Sisukorraelemendid';

  @override
  String get topicUsageStartPages => 'Avalehed';

  @override
  String get topicUsageTopicLinks => 'Teemalingid';

  @override
  String get topicUsageIncludes => 'Kaasamiselemendid';

  @override
  String usageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kasutuskohta',
      one: '1 kasutuskoht',
    );
    return '$_temp0';
  }

  @override
  String get refactoringOptions => 'Refaktoreerimise valikud';

  @override
  String get updateUsagesAutomatically => 'Uuenda kasutuskohad automaatselt';

  @override
  String get updateUsagesAutomaticallyDescription =>
      'Eemalda sisukorraviited ja kaasamiselemendid ning säilita linkide tekst.';

  @override
  String get manualUsageUpdatesRequired =>
      'Mõnda kasutuskohta tuleb enne refaktoreerimist käsitsi muuta.';

  @override
  String get setRedirectTo => 'Määra ümbersuunamine:';

  @override
  String get noRedirectDescription => 'Ära suuna vana avaldatud lehte ümber.';

  @override
  String get redirectTarget => 'Ümbersuunamise sihtkoht';

  @override
  String get remainingUsagesBlockRemoval =>
      'Enne jätkamist vaata üle ja uuenda ülejäänud kasutuskohad või luba automaatne uuendamine, kui see on saadaval.';

  @override
  String usagesOfTopic(String topic) {
    return 'Teema „$topic” kasutuskohad';
  }

  @override
  String get noUsagesFound => 'Kasutuskohti ei leitud';

  @override
  String get outsideSelectedInstance => 'väljaspool valitud eksemplari';

  @override
  String get doRefactor => 'Refaktoreeri';

  @override
  String get preview => 'Eelvaade';

  @override
  String get topicRenamePreviewTitle => 'Ümbernimetamise eelvaade';

  @override
  String topicRenamePathChange(String oldPath, String newPath) {
    return 'Tee: $oldPath → $newPath';
  }

  @override
  String topicRenameIdChange(String oldId, String newId) {
    return 'Teema ID: $oldId → $newId';
  }

  @override
  String topicRenameUrlChange(String instance, String oldName, String newName) {
    return 'Eksemplar $instance: $oldName → $newName';
  }

  @override
  String get topicRenameAffectedFiles => 'Mõjutatud failid';

  @override
  String get orphanTopicTitle => 'Teemafaili ei kasutata enam';

  @override
  String get keepTopicFile => 'Säilita teemafail';

  @override
  String orphanTopicMessage(String topic) {
    return '„$topic” pole selles Writerside’i projektis enam kusagil kasutusel. Kustuta fail või säilita see mõnes teises eksemplaris kasutamiseks.';
  }

  @override
  String get defaultNewTopicTitle => 'Uus teema';

  @override
  String get topicTitle => 'Teema pealkiri';

  @override
  String get fileName => 'Faili nimi';

  @override
  String get topicTitleRequired => 'Teema pealkiri on nõutav.';

  @override
  String get fileNameRequired => 'Faili nimi on nõutav.';

  @override
  String get rename => 'Nimeta ümber';

  @override
  String get confirmDeleteFileTitle => 'Kas kustutada fail?';

  @override
  String get confirmDeleteFolderTitle => 'Kas kustutada kaust?';

  @override
  String confirmDeleteFileMessage(String name) {
    return 'Kas kustutada „$name”? Seda toimingut ei saa tagasi võtta.';
  }

  @override
  String confirmDeleteFolderMessage(String name) {
    return 'Kas kustutada „$name” ja kõik selles olevad failid? Seda toimingut ei saa tagasi võtta.';
  }

  @override
  String get useSingleSafeFileName => 'Kasuta üht ohutut failinime.';

  @override
  String useExpectedExtension(String extension) {
    return 'Kasuta valitud vormingu puhul laiendit $extension.';
  }

  @override
  String get useIdentifierCharacters =>
      'Kasuta laiendi ees ainult tähti, numbreid, allkriipse või sidekriipse.';

  @override
  String get topicIdAlreadyExists => 'Teema ID on juba olemas.';

  @override
  String get createWritersideTopicFailed =>
      'Writerside’i teema loomine nurjus.';

  @override
  String get noOutline => 'Liigendus puudub';

  @override
  String expandKind(String kind) {
    return 'Laienda: $kind';
  }

  @override
  String collapseKind(String kind) {
    return 'Ahenda: $kind';
  }

  @override
  String get foldKindSection => 'jaotis';

  @override
  String get foldKindList => 'loend';

  @override
  String get foldKindQuote => 'tsitaat';

  @override
  String get foldKindTag => 'märgend';

  @override
  String get sourceSearchPreviousMatch => 'Eelmine vaste';

  @override
  String get sourceSearchNextMatch => 'Järgmine vaste';

  @override
  String get sourceSearchReplacement => 'Asenda väärtusega';

  @override
  String get sourceSearchReplaceCurrent => 'Asenda praegune vaste';

  @override
  String get sourceSearchReplaceAndFindNext => 'Asenda ja leia järgmine';

  @override
  String get sourceSearchReplaceAll => 'Asenda kõik';

  @override
  String get workspaceReplace => 'Asenda tööruumis';

  @override
  String get reviewReplacements => 'Vaata asendused üle';

  @override
  String get applyReplacements => 'Rakenda asendused';

  @override
  String get skippedFiles => 'Vahele jäetud failid';

  @override
  String get workspaceReplaceDirtyBuffer => 'Salvestamata redaktori sisu';

  @override
  String get workspaceReplaceDiskContent => 'Kettale salvestatud sisu';

  @override
  String selectFileMatches(int count) {
    return 'Vali kõik $count vastet';
  }

  @override
  String workspaceReplaceApplied(int matches, int files, int skipped) {
    return 'Asendati $matches vastet $files failis; vahele jäeti $skipped.';
  }

  @override
  String documentFormatWithFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · Lõpus on reavahetus';
  }

  @override
  String documentFormatWithoutFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · Lõpus pole reavahetust';
  }

  @override
  String get normalizeLineEndings => 'Normaliseeri reavahetused';

  @override
  String get mixedLineEndingsSavePrompt =>
      'See dokument sisaldab eri tüüpi reavahetusi. Vali vorming.';

  @override
  String workspaceReplaceMixedLineEndings(String fileName) {
    return 'Fail $fileName kasutab eri tüüpi reavahetusi. Vali enne asendamist vorming.';
  }

  @override
  String get workspaceReplaceIssueOversized => 'Liiga suur fail jäeti vahele.';

  @override
  String get workspaceReplaceIssueUnreadable =>
      'Fail, mida ei saanud lugeda, jäeti vahele.';

  @override
  String get workspaceReplaceIssueInvalidUtf8 =>
      'Fail, mis pole korrektne UTF-8, jäeti vahele.';

  @override
  String get workspaceReplaceIssueTruncated => 'Asenduste eelvaade kärbiti.';

  @override
  String get workspaceReplaceIssueFileChanged =>
      'Pärast eelvaadet muutunud fail jäeti vahele.';

  @override
  String get workspaceReplaceIssueBufferChanged =>
      'Pärast eelvaadet muutunud redaktoripuhver jäeti vahele.';

  @override
  String get workspaceReplaceIssueNormalizationRequired =>
      'Vali enne asendamist LF- või CRLF-normaliseerimine.';

  @override
  String get workspaceReplaceIssuePartialConflict =>
      'Tagasivõtmine peatati, sest faili muudeti samal ajal. Mõned asendused võivad alles jääda; väljatõrjutud sisu säilitati alloleval teel.';

  @override
  String get workspaceReplaceIssueApplyFailed =>
      'Asendusi ei rakendatud, sest läbivaadatud kogumit ei saanud turvaliselt salvestada.';

  @override
  String externalChangesTitle(String fileName) {
    return 'Välised muudatused — $fileName';
  }

  @override
  String get externalFileDeleted => 'See fail kustutati kettalt.';

  @override
  String get externalFileChanged =>
      'See fail muutus kettal ajal, kui sul on salvestamata muudatusi.';

  @override
  String recoveredDocumentReview(String fileName) {
    return 'Faili $fileName salvestamata sisu taastati. Vaadake see üle ning salvestage, salvestage nimega või hüljake.';
  }

  @override
  String get compare => 'Võrdle';

  @override
  String get reloadFromDisk => 'Laadi kettalt uuesti';

  @override
  String get keepMine => 'Säilita minu versioon';

  @override
  String get saveAs => 'Salvesta nimega';

  @override
  String get workspaceSearchIncomplete =>
      'Kuvatakse ainult osa tulemustest. Kuva rohkem või kitsenda otsingut.';

  @override
  String get workspaceSearchShowMore => 'Kuva rohkem tulemusi';

  @override
  String get workspaceSearchSkippedFiles =>
      'Otsing pole täielik. Need failid on suuremad kui 1 MiB või neid ei saanud lugeda:';

  @override
  String get sourceLargeFileFeaturesPaused =>
      'Suur fail: esiletõstmine ja voltimine on peatatud';

  @override
  String get nothingToRead => 'Pole midagi lugeda';

  @override
  String get admonition => 'Märkusplokk';

  @override
  String get quote => 'Tsitaat';

  @override
  String get note => 'Märkus';

  @override
  String get tip => 'Näpunäide';

  @override
  String get warning => 'Hoiatus';

  @override
  String get tabs => 'Vahekaardid';

  @override
  String get tab => 'Vahekaart';

  @override
  String get procedure => 'Protseduur';

  @override
  String get step => 'Samm';

  @override
  String get topic => 'Teema';

  @override
  String get chapter => 'Peatükk';

  @override
  String couldNotOpenTarget(String target) {
    return 'Sihtkoha „$target” avamine nurjus';
  }

  @override
  String linkTargetNotFound(String targetPath) {
    return 'Lingi sihtkohta ei leitud: $targetPath';
  }

  @override
  String get cannotOpenFileTypeInEditor =>
      'Seda failitüüpi ei saa redaktoris avada';

  @override
  String anchorNotFound(String anchor) {
    return 'Ankrut ei leitud: $anchor';
  }

  @override
  String get noProblemsFound => 'Probleeme ei leitud';

  @override
  String get noResults => 'Tulemusi pole';

  @override
  String searchResultLine(String relativePath, int lineNumber) {
    return '$relativePath – rida $lineNumber';
  }

  @override
  String get untitledResult => 'Pealkirjata tulemus';

  @override
  String get documentKindMarkdownFile => 'Markdowni fail';

  @override
  String get documentKindWritersideMarkdownTopic =>
      'Writerside’i Markdowni teema';

  @override
  String get documentKindWritersideXmlTopic => 'Writerside’i XML-teema';

  @override
  String get documentKindWritersideTree => 'Writerside’i puu';

  @override
  String get documentKindConfigurationFile => 'Konfiguratsioonifail';

  @override
  String get documentKindVariablesFile => 'Muutujate fail';

  @override
  String get documentKindCategoriesFile => 'Kategooriate fail';

  @override
  String get documentKindResourceFile => 'Ressursifail';

  @override
  String workspaceErrorRecentWorkspaceUpdateFailed(String error) {
    return 'Hiljutisi üksusi ei saanud uuendada: $error.';
  }

  @override
  String workspaceErrorOpenFailed(String error) {
    return 'Avamine nurjus: $error';
  }

  @override
  String workspaceErrorCreateWritersideProjectFailed(String error) {
    return 'Writerside’i projekti loomine nurjus: $error';
  }

  @override
  String workspaceErrorCreateWritersideTopicFailed(String error) {
    return 'Writerside’i teema loomine nurjus: $error';
  }

  @override
  String workspaceErrorCouldNotOpenFile(String error) {
    return 'Faili avamine nurjus: $error';
  }

  @override
  String get workspaceErrorChooseWhereToSaveMarkdown =>
      'Vali selle Markdowni faili salvestuskoht.';

  @override
  String get workspaceErrorSaveBlockedFileChangedOnDisk =>
      'Salvestamine blokeeriti: faili on kettal muudetud.';

  @override
  String workspaceErrorSaveFailed(String error) {
    return 'Salvestamine nurjus: $error';
  }

  @override
  String workspaceErrorFileOperationFailed(String error) {
    return 'Failitoiming nurjus: $error';
  }

  @override
  String workspaceErrorValidationFailed(String error) {
    return 'Valideerimine nurjus: $error';
  }

  @override
  String workspaceRecoveryRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Taastati $count salvestamata dokumenti. Kontrolli igaüht enne salvestamist või hülgamist.',
      one:
          'Taastati 1 salvestamata dokumendi. Kontrolli see enne salvestamist või hülgamist.',
    );
    return '$_temp0';
  }

  @override
  String get workspaceRecoveryWriteFailed =>
      'Taasteandmete salvestamine nurjus. Kui BusyMark ootamatult sulgub, võivad viimased muudatused kaotsi minna.';

  @override
  String get workspaceRecoveryRetry => 'Proovi uuesti';

  @override
  String workspaceRecoveryDamaged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count kahjustunud taastamiskirjet ei õnnestunud taastada. Kehtivad taastamiskirjed jäävad alles.',
      one:
          'Ühte kahjustunud taastamiskirjet ei õnnestunud taastada. Algne taastamisfail on ülevaatuseks alles jäetud.',
    );
    return '$_temp0';
  }

  @override
  String errorPathDoesNotExist(String path) {
    return 'Teed pole olemas: $path';
  }

  @override
  String errorTargetDirectoryNotEmpty(String path) {
    return 'Sihtkataloog on juba olemas ega ole tühi: $path';
  }

  @override
  String errorTargetPathNotDirectory(String path) {
    return 'Sihttee on juba olemas ega ole kataloog: $path';
  }

  @override
  String errorGeneratedFileAlreadyExists(String path) {
    return 'Loodav fail on juba olemas: $path';
  }

  @override
  String get errorParentDirectoryRequired => 'Ülemkataloog on nõutav.';

  @override
  String errorParentDirectoryMissing(String path) {
    return 'Ülemkataloogi pole olemas: $path';
  }

  @override
  String errorDirectoryMissing(String path) {
    return 'Kataloogi pole olemas: $path';
  }

  @override
  String errorPathAlreadyExists(String path) {
    return 'Tee on juba olemas: $path';
  }

  @override
  String get errorFileNameRequired => 'Faili nimi on nõutav.';

  @override
  String get errorFileNameUnsafe => 'Failinimi peab olema üks ohutu teeosa.';

  @override
  String get errorFileOperationInvalidTarget =>
      'Kausta ei saa iseendasse teisaldada.';

  @override
  String get errorFileOperationOutsideRoot =>
      'Failitoiming peab jääma tööruumi piiresse.';

  @override
  String get errorFileOperationRoot =>
      'Tööruumi juurkausta ei saa failipuus muuta.';

  @override
  String get errorProjectNameRequired => 'Projekti nimi on nõutav.';

  @override
  String get errorDirectoryNameRequired => 'Kataloogi nimi on nõutav.';

  @override
  String get errorDirectoryNameUnsafe =>
      'Katalooginimi peab olema üks ohutu teeosa.';

  @override
  String get errorInstanceIdInvalid =>
      'Eksemplari ID peab algama väiketähega ning sisaldama ainult väiketähti, numbreid, allkriipse ja sidekriipse.';

  @override
  String get errorTopicFileInvalid =>
      'Teemafaili nimi peab olema Markdowni failinimi ilma kataloogieraldajateta.';

  @override
  String get errorTopicTitleRequired => 'Teema pealkiri on nõutav.';

  @override
  String errorWritersideModuleRootMissing(String path) {
    return 'Writerside’i mooduli juurkausta pole olemas: $path';
  }

  @override
  String get errorWritersideModuleNotOpen =>
      'Teema loomiseks peab Writerside’i moodul olema avatud.';

  @override
  String get errorWritersideInstanceTreeMissing =>
      'Writerside’i moodulil puudub eksemplaripuu.';

  @override
  String errorWritersideTreeFileMissing(String path) {
    return 'Writerside’i puufaili pole olemas: $path';
  }

  @override
  String errorTopicIdAlreadyExists(String topicId) {
    return 'Teema ID „$topicId” on selles abimoodulis juba olemas.';
  }

  @override
  String errorTopicFileAlreadyExists(String path) {
    return 'Teemafail on juba olemas: $path';
  }

  @override
  String errorReferenceTopicMissing(String topic) {
    return 'Viidatud teemat pole valitud puus: $topic';
  }

  @override
  String get errorWritersideTocNodeMissing =>
      'Valitud sisukorra kirjet pole enam olemas.';

  @override
  String get errorWritersideTocInvalidMove =>
      'Sisukorra kirjet ei saa teisaldada iseenda ega ühegi oma alamkirje alla.';

  @override
  String errorWritersideStartTopicDelete(String topic) {
    return 'Avaleht $topic ei saa kustutada. Vali esmalt teine avaleht.';
  }

  @override
  String get errorWritersideSafeDeleteRequired =>
      'Writerside’i teemafaili kustutamiseks kasuta turvalist kustutamist.';

  @override
  String get errorWritersideTopicUsageScanFailed =>
      'Teema kasutuskohtade kontrolli ei saanud lõpule viia. Ühtegi faili ei muudetud.';

  @override
  String get errorWritersideTopicUsagesRemain =>
      'Mõned teema kasutuskohad vajavad veel tähelepanu. Vaata need enne jätkamist üle.';

  @override
  String get errorWritersideRedirectInvalid =>
      'Valitud ümbersuunamise sihtkoht ei ole enam kehtiv. Vali see uuesti.';

  @override
  String errorWritersideRollbackFailed(String paths) {
    return 'Teema eemaldamist ei saanud täielikult tagasi pöörata. Enne jätkamist vaata üle järgmised asukohad: $paths';
  }

  @override
  String errorWritersideTopicRenameIncompleteProjectIndex(
    String module,
    String count,
    String paths,
  ) {
    return 'Ümbernimetamine ei saa kõiki projektiviiteid ohutult uuendada, sest moodulis $module jäi sõelumata $count teemafaili: $paths';
  }

  @override
  String get errorWritersideTopicRenameProjectBuffersDirty =>
      'Writerside’i projektifailides on salvestamata muudatusi. Lahenda need ja koosta uus ümbernimetamise eelvaade.';

  @override
  String get errorWritersideTopicRenameProjectInventoryChanged =>
      'Writerside’i projekti moodulite komplekt muutus. Koosta enne refaktoreerimist uus ümbernimetamise eelvaade.';

  @override
  String get errorTopicsRootUnsafe =>
      'Teemade juurkaust peab olema ohutu suhteline kataloog.';

  @override
  String get errorTopicFileNameUnsafe =>
      'Teemafaili nimi peab olema üks ohutu teeosa.';

  @override
  String errorTopicFileExtensionMismatch(String extension) {
    return 'Teemafaili laiend peab vastama valitud vormingule ($extension).';
  }

  @override
  String get errorTopicFileNameInvalid =>
      'Teemafaili nimi tohib sisaldada ainult tähti, numbreid, allkriipse ja sidekriipse.';

  @override
  String errorUnknown(String code) {
    return 'Tundmatu viga: $code';
  }

  @override
  String diagnosticWorkspaceFileStatFailed(String error) {
    return 'Faili metaandmete lugemine nurjus: $error';
  }

  @override
  String get diagnosticWorkspaceScanSkipped =>
      'Tuvastati suur tööruum. Rakenduse reageerimisvõime säilitamiseks jäeti osa faile vahele.';

  @override
  String diagnosticWorkspaceScanInspectFailed(String error) {
    return 'Tööruumi kirje kontrollimine nurjus: $error';
  }

  @override
  String get diagnosticWorkspaceFileTooLarge =>
      'Fail ületab beetaversiooni automaatse parsimise mahupiirangu.';

  @override
  String diagnosticWorkspaceFileReadFailed(String error) {
    return 'Markdowni faili lugemine nurjus: $error';
  }

  @override
  String get diagnosticMarkdownAttributeMalformed =>
      'Writerside’i pealkirja atribuudiplokk on vigane.';

  @override
  String diagnosticMarkdownHeadingDuplicateId(String id) {
    return 'Pealkirja ID „$id” esineb mitu korda.';
  }

  @override
  String get diagnosticWritersideTopicH1ConvertedToChapter =>
      'Täiendavaid kõrgeima taseme H1-pealkirju käsitletakse peatükkidena.';

  @override
  String get diagnosticWritersideMarkdownTopicMissingTitle =>
      'Writerside’i Markdowni teemal pole H1- ega metaandmeploki pealkirja.';

  @override
  String get diagnosticWritersideXmlTopicMissingTitle =>
      'XML-teemal puudub pealkiri.';

  @override
  String diagnosticWritersideTopicFileMissingTitle(String fileName) {
    return 'Teemal „$fileName” puudub pealkiri.';
  }

  @override
  String get diagnosticMarkdownFrontMatterMalformed =>
      'Metaandmeplokk pole suletud.';

  @override
  String get diagnosticMarkdownRawHtmlUnsafe => 'Ebaturvaline HTML-element.';

  @override
  String diagnosticMarkdownLinkUnresolvedTarget(String targetPath) {
    return 'Lingi sihtkohta pole olemas: $targetPath';
  }

  @override
  String diagnosticMarkdownLinkUnresolvedAnchor(String anchor) {
    return 'Ankrut „$anchor” pole olemas.';
  }

  @override
  String diagnosticMarkdownImageMissingAlt(String destination) {
    return 'Pildil „$destination” puudub asetekst.';
  }

  @override
  String diagnosticMarkdownImageMissingFile(String destination) {
    return 'Pilti pole olemas: $destination';
  }

  @override
  String diagnosticInvalidXml(String message) {
    return 'Vigane XML: $message';
  }

  @override
  String get diagnosticWritersideConfigInvalidRoot =>
      'Faili writerside.cfg juurelement peab olema <ihp>.';

  @override
  String get diagnosticWritersideConfigMissingSnippetsSrc =>
      'Deklaratsioonil snippets puudub atribuut src.';

  @override
  String get diagnosticWritersideConfigMissingInstanceGroupsSrc =>
      'Deklaratsioonil instance-groups puudub atribuut src.';

  @override
  String diagnosticWritersideConfigInvalidKeymapsMode(String mode) {
    return 'Atribuudi keymaps-mode väärtust ei toetata: $mode';
  }

  @override
  String get diagnosticWritersideConfigMissingInstanceSrc =>
      'Eksemplari deklaratsioonil puudub atribuut src.';

  @override
  String get diagnosticWritersideConfigMissingInstance =>
      'Failis writerside.cfg pole registreeritud ühtegi eksemplari.';

  @override
  String get diagnosticWritersideTreeInvalidRoot =>
      '.tree-faili juurelement peab olema <instance-profile>.';

  @override
  String get diagnosticWritersideTreeMissingId =>
      'Eksemplariprofiilil puudub atribuut id.';

  @override
  String diagnosticWritersideTreeIdMismatch(String id) {
    return 'Puufaili tüvinimi ei vasta eksemplari ID-le „$id”.';
  }

  @override
  String get diagnosticWritersideTreeMissingStartPage =>
      'Eksemplaril, mis pole teek, puudub atribuut start-page.';

  @override
  String diagnosticWritersideStartPageMissing(String startPage) {
    return 'Avalehte „$startPage” pole olemas.';
  }

  @override
  String diagnosticWritersideTreeDuplicateTopic(String topic) {
    return 'Teema „$topic” esineb selle eksemplari sisukorras mitu korda.';
  }

  @override
  String get diagnosticWritersideVariableMalformedDeclaration =>
      'Muutuja deklaratsioonil peavad olema atribuudid name ja value.';

  @override
  String diagnosticWritersideVariableDuplicateName(String name) {
    return 'Muutuja „$name” on deklareeritud mitu korda.';
  }

  @override
  String get diagnosticWritersideCategoryMissingId =>
      'Kategoorial puudub atribuut id.';

  @override
  String diagnosticWritersideCategoryDuplicateId(String id) {
    return 'Kategooria „$id” on deklareeritud mitu korda.';
  }

  @override
  String diagnosticWritersideCategoryDuplicateOrder(String order) {
    return 'Kategooria järjekord „$order” on deklareeritud mitu korda.';
  }

  @override
  String get diagnosticWritersideTopicInvalidRoot =>
      '.topic-faili juurelement peab olema <topic>.';

  @override
  String get diagnosticWritersideTopicMissingRootId =>
      'XML-teema juurelemendil puudub atribuut id.';

  @override
  String diagnosticWritersideTopicRootIdMismatch(String id, String expectedId) {
    return 'XML-teema juurelemendi ID „$id” peab vastama failinimele „$expectedId”.';
  }

  @override
  String diagnosticWritersideTopicDuplicateElementId(String elementId) {
    return 'Elemendi ID „$elementId” esineb mitu korda.';
  }

  @override
  String get diagnosticWritersideTopicAnchorMissingHref =>
      'Elemendil <a> puudub atribuut href.';

  @override
  String get diagnosticWritersideConfigMissing =>
      'Writerside’i režiim nõuab faili writerside.cfg.';

  @override
  String diagnosticWritersideConfigMissingBuildConfigDirectory(
    String relativePath,
  ) {
    return 'Seadistatud koostekonfiguratsiooni kataloog puudub: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingApiSpecificationsDirectory(
    String relativePath,
  ) {
    return 'Seadistatud API-spetsifikatsioonide kataloog puudub: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingSnippetsDirectory(
    String relativePath,
  ) {
    return 'Seadistatud koodilõikude kataloog puudub: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingVarsFile(String relativePath) {
    return 'Seadistatud muutujate fail puudub: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingCategoriesFile(String relativePath) {
    return 'Seadistatud kategooriate fail puudub: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceGroupsFile(
    String relativePath,
  ) {
    return 'Seadistatud eksemplarirühmade fail puudub: $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceTree(String source) {
    return 'Registreeritud eksemplaripuu faili „$source” pole olemas.';
  }

  @override
  String diagnosticWritersideTopicReadFailed(String error) {
    return 'Teemafaili lugemine nurjus: $error';
  }

  @override
  String diagnosticWritersideDefaultTopicsDirectoryMissing(
    String relativePath,
  ) {
    return 'Vaikimisi teemakataloog puudub: $relativePath';
  }

  @override
  String diagnosticWritersideTopicsDirectoryMissing(String relativePath) {
    return 'Seadistatud teemakataloog puudub: $relativePath';
  }

  @override
  String diagnosticWritersideImagesDirectoryMissing(String relativePath) {
    return 'Seadistatud pildikataloog puudub: $relativePath';
  }

  @override
  String diagnosticWritersideTopicDuplicateId(String id) {
    return 'Elemendi ID „$id” esineb mitu korda.';
  }

  @override
  String diagnosticWritersideWebFileNameInvalid(
    String instanceId,
    String webFileName,
    String topic,
  ) {
    return 'Eksemplar \"$instanceId\" avaldab teema \"$topic\" jaoks sobimatu veebifailinime \"$webFileName\".';
  }

  @override
  String diagnosticWritersideWebFileNameCollision(
    String instanceId,
    String webFileName,
    String firstTopic,
    String secondTopic,
  ) {
    return 'Eksemplar \"$instanceId\" avaldab nii \"$firstTopic\" kui ka \"$secondTopic\" nimega \"$webFileName\".';
  }

  @override
  String diagnosticWritersideTreeMissingTopic(String topic) {
    return 'Sisukord viitab puuduvale teemale „$topic”.';
  }

  @override
  String diagnosticWritersideTreeInvalidHref(String href) {
    return 'Väline href-aadress „$href” on vigane.';
  }

  @override
  String diagnosticWritersideVariableUnresolved(String name) {
    return 'Muutujat „%$name%” pole deklareeritud.';
  }

  @override
  String diagnosticWritersideTopicLinkUnresolved(String destination) {
    return 'Teemalink „$destination” ei viita olemasolevale teemale.';
  }

  @override
  String diagnosticWritersideAnchorUnresolved(
    String anchor,
    String targetName,
  ) {
    return 'Ankrut „$anchor” pole sihtkohas „$targetName”.';
  }

  @override
  String get diagnosticWritersideIncludeMissingFrom =>
      'Elemendil <include> puudub atribuut from.';

  @override
  String diagnosticWritersideIncludeSourceMissing(String from) {
    return 'Kaasatavat allikat „$from” pole olemas.';
  }

  @override
  String diagnosticWritersideIncludeElementMissing(
    String elementId,
    String from,
  ) {
    return 'Kaasatavat elementi „$elementId” pole allikas „$from”.';
  }

  @override
  String diagnosticWritersideCategoryUnresolved(String ref) {
    return 'Seealso-kategooriat „$ref” pole deklareeritud.';
  }

  @override
  String diagnosticWritersideTopicAmbiguousReference(String reference) {
    return 'Teemaviide „$reference” pole ühene.';
  }

  @override
  String diagnosticUnknown(String code) {
    return 'Tundmatu diagnostikateade: $code';
  }

  @override
  String get close => 'Sulge';

  @override
  String get git => 'Git';

  @override
  String get gitDiff => 'Giti erinevused';

  @override
  String get gitShowDiff => 'Kuva erinevused';

  @override
  String gitDiffHunkRange(String oldRange, String newRange) {
    return 'vana $oldRange → uus $newRange';
  }

  @override
  String get gitDiffNoLines => 'ridu pole';

  @override
  String get gitUnavailableTitle => 'Git pole saadaval';

  @override
  String gitUnavailableMessage(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'other':
          'Paigalda Git või seadista BusyMark kasutama saadaolevat Giti täitmisfaili. $reason',
    });
    return '$_temp0';
  }

  @override
  String get gitOperationsRequireTrust =>
      'Giti toimingud nõuavad tööruumi usaldamist.';

  @override
  String get gitManageBranches => 'Halda harusid';

  @override
  String get gitTrustRequiredTitle => 'Kas usaldada seda tööruumi Giti jaoks?';

  @override
  String get gitTrustRequiredMessage =>
      'BusyMark saab usalduseta uurida piiratud hoidla metaandmeid. Usaldamine lubab selle hoidla Giti toimingud, mis võivad käivitada seadistatud haake, filtreid, mandaadiabilisi ja allkirjastamistööriistu.';

  @override
  String get gitTrustWorkspace => 'Usalda tööruumi';

  @override
  String get gitNotRepositoryTitle => 'Pole Giti hoidla';

  @override
  String get gitNotRepositoryMessage => 'See tööruum ei asu Giti hoidlas.';

  @override
  String get gitInitializeRepository => 'Loo Giti hoidla';

  @override
  String get gitDetachedHead => 'Eraldatud HEAD';

  @override
  String gitDetachedHeadAt(String commit) {
    return 'Eraldatud HEAD commitil $commit';
  }

  @override
  String get gitNoUpstream => 'Upstream-haru puudub';

  @override
  String gitAheadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saatmata commiti',
      one: '1 saatmata commit',
    );
    return '$_temp0';
  }

  @override
  String gitBehindCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tõmbamata commiti',
      one: '1 tõmbamata commit',
    );
    return '$_temp0';
  }

  @override
  String get gitClean => 'Muudatusi pole';

  @override
  String get gitConflicts => 'Konfliktid';

  @override
  String get gitChanges => 'Muudatused';

  @override
  String get gitStaged => 'Indekseeritud';

  @override
  String get gitUnstaged => 'Indekseerimata';

  @override
  String get gitHistory => 'Ajalugu';

  @override
  String get gitBranches => 'Harud';

  @override
  String get gitActions => 'Giti toimingud';

  @override
  String get gitPull => 'Pull';

  @override
  String get gitFetch => 'Hangi';

  @override
  String get gitPush => 'Push';

  @override
  String get gitCommit => 'Commit';

  @override
  String get gitSelectForCommit => 'Lisa fail indeksisse';

  @override
  String get gitRemoveFromCommit => 'Eemalda fail indeksist';

  @override
  String get gitDiscard => 'Hülga';

  @override
  String get gitOpenFile => 'Ava fail';

  @override
  String get gitMarkResolved => 'Märgi lahendatuks';

  @override
  String get gitUntracked => 'Jälgimata failid';

  @override
  String get gitCommitMessage => 'Commiti sõnum';

  @override
  String get gitCommitSelectedFiles => 'Valitud failid';

  @override
  String get gitCommitNoSelectedFiles =>
      'Lisa enne commiti loomist vähemalt üks fail indeksisse.';

  @override
  String gitStagedFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indekseeritud faili',
      one: '1 indekseeritud fail',
    );
    return '$_temp0';
  }

  @override
  String get gitOutsideWorkspace => 'Väljaspool tööruumi';

  @override
  String get gitCommitMessageRequired => 'Sisesta commiti sõnum.';

  @override
  String get gitCreateBranch => 'Loo haru';

  @override
  String get gitNewBranch => 'Uus haru';

  @override
  String get gitBranchName => 'Haru nimi';

  @override
  String get gitSwitchBranch => 'Vaheta';

  @override
  String get gitNoChanges => 'Muudatusi pole';

  @override
  String get gitNoHistory => 'Ajalugu puudub';

  @override
  String get gitNoBranches => 'Harusid pole';

  @override
  String get gitNoDiff => 'Kuvatavaid erinevusi pole';

  @override
  String get gitBinaryFile => 'Binaarfail. BusyMark ei kuva binaarpaiku.';

  @override
  String gitBinaryFileInfo(int size) {
    return 'Kahendfail ($size baiti). BusyMark ei kuva kahendpaiku.';
  }

  @override
  String get gitUnsavedChangesBanner =>
      'Redaktori salvestamata muudatusi ei kaasata enne salvestamist.';

  @override
  String get gitConfirmDiscardTitle => 'Kas hüljata Giti muudatused?';

  @override
  String gitConfirmDiscardTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Valitud jälgitavate failide kõiki indekseeritud ja indekseerimata muudatusi taastatakse HEAD-ile.',
      one:
          'Valitud jälgitava faili kõiki indekseeritud ja indekseerimata muudatusi taastatakse HEAD-ile.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardUntracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Valitud jälgimata failid kustutatakse.',
      one: 'Valitud jälgimata fail kustutatakse.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardMixed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Valitud failid taastatakse või kustutatakse vastavalt nende Giti olekule.',
      one:
          'Valitud fail taastatakse või kustutatakse vastavalt selle Giti olekule.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmSwitchBranchTitle(String branch) {
    return 'Kas minna üle harule „$branch”?';
  }

  @override
  String get gitConfirmSwitchBranchMessage =>
      'Pärast haru vahetamist laadib BusyMark tööruumi kettalt uuesti.';

  @override
  String get gitConfirmPushSetUpstreamTitle => 'Kas määrata upstream-haru?';

  @override
  String gitConfirmPushSetUpstreamMessage(String branch) {
    return 'Sellel harul pole upstream-haru. Kui seadistatud on täpselt üks kaughoidla, saab BusyMark haru „$branch” sinna saata ja määrata selle upstream-haruks.';
  }

  @override
  String get gitProjectHistory => 'Projekti ajalugu';

  @override
  String get gitFileHistory => 'Faili ajalugu';

  @override
  String get gitFileHistoryRequiresOpenFile =>
      'Failiajalugu nõuab avatud Markdowni faili.';

  @override
  String get gitLoadMore => 'Laadi veel';

  @override
  String get gitChangesInCommit => 'Selle sissekande muudatused';

  @override
  String get gitCompareWithCurrent => 'Võrdle praeguse versiooniga';

  @override
  String get gitRestoreVersion => 'Taasta see versioon';

  @override
  String get gitConfirmRestoreTitle => 'Kas taastada see failiversioon?';

  @override
  String get gitConfirmRestoreMessage =>
      'BusyMark asendab praeguse tööpuu faili valitud sissekande versiooniga. Taastatud fail jääb indekseerimata.';

  @override
  String get gitCommitActions => 'Sissekande toimingud';

  @override
  String get gitResetCurrentBranchToHere => 'Lähtesta praegune haru siia…';

  @override
  String gitResetCurrentBranchTitle(String branch, String commit) {
    return 'Kas lähtestada $branch sissekandele $commit?';
  }

  @override
  String gitResetCurrentBranchMessage(String branch, String commit) {
    return 'See liigutab haru $branch sissekandele $commit. Vali, kuidas Git indeksit ja tööpuud uuendab.';
  }

  @override
  String get gitReset => 'Lähtesta';

  @override
  String get gitResetModeSoft => 'Soft';

  @override
  String get gitResetModeSoftDescription =>
      'Liiguta ainult haru. Jäta indeks ja tööpuu muutmata; erinevused valitud sissekandest jäävad indekseerituks.';

  @override
  String get gitResetModeMixed => 'Mixed';

  @override
  String get gitResetModeMixedDescription =>
      'Liiguta haru ja lähtesta indeks. Jäta tööpuu muutmata, nii et erinevused jäävad indekseerimata.';

  @override
  String get gitResetModeHard => 'Hard';

  @override
  String get gitResetModeHardDescription =>
      'Liiguta haru ning lähtesta indeks ja tööpuu. Jälgitavad muudatused hüljatakse; toimingut takistavad jälgimata failid võidakse kustutada.';

  @override
  String get gitResetModeKeep => 'Keep';

  @override
  String get gitResetModeKeepDescription =>
      'Liiguta haru ja lähtesta jälgitavad failid, säilitades kohalikud muudatused. Git katkestab, kui need muudatused on lähtestamisega vastuolus.';

  @override
  String gitAdditionsDeletions(int additions, int deletions) {
    return '+$additions -$deletions';
  }

  @override
  String get fileActions => 'Failitoimingud';

  @override
  String get actions => 'Toimingud';

  @override
  String get gitStatusAdded => 'Lisatud';

  @override
  String get gitStatusDeleted => 'Kustutatud';

  @override
  String get gitStatusRenamed => 'Ümbernimetatud';

  @override
  String get gitStatusCopied => 'Kopeeritud';

  @override
  String get gitStatusUntracked => 'Jälgimata';

  @override
  String get gitStatusConflicted => 'Konfliktis';

  @override
  String get gitStatusIgnored => 'Eiratud';

  @override
  String get gitStatusTypeChanged => 'Tüüp muutunud';

  @override
  String get gitStatusModified => 'Muudetud';

  @override
  String get gitStatusUnknown => 'Tundmatu';

  @override
  String get gitErrorUnavailable => 'Git pole saadaval.';

  @override
  String get gitErrorNotRepository => 'See tööruum pole Giti hoidla.';

  @override
  String get gitErrorUnsafePath => 'BusyMark blokeeris ebaturvalise Giti tee.';

  @override
  String get gitErrorInvalidBranchName => 'Sisesta sobiv haru nimi.';

  @override
  String get gitErrorNoRemote => 'Ühtegi Giti kaughoidlat pole seadistatud.';

  @override
  String get gitErrorNoUpstream => 'Upstream-haru pole seadistatud.';

  @override
  String get gitErrorMultipleRemotes =>
      'Seadistatud on mitu kaughoidlat. Vali upstream-haru mõne muu tööriistaga; see BusyMarki versioon seda ei võimalda.';

  @override
  String get gitErrorDirtyWorkspace =>
      'Enne haru vahetamist salvesta või hülga BusyMarki redaktori muudatused.';

  @override
  String get gitErrorResetDirtyWorkspace =>
      'Salvesta või hülga BusyMarki redaktori muudatused enne praeguse haru lähtestamist.';

  @override
  String get gitErrorRestoreStagedFile =>
      'Eemalda fail enne varasema versiooni taastamist indeksist.';

  @override
  String get gitErrorResetDetachedHead =>
      'Enne lähtestamist võta kasutusele mõni haru.';

  @override
  String get gitErrorDiverged =>
      'Haru ajalugu on lahknenud. Lahenda ühendamine või ümberbaasimine mõne muu tööriistaga; see BusyMarki versioon seda ei võimalda.';

  @override
  String get gitErrorAuthorIdentity =>
      'Git vajab enne sissekande loomist autori nime ja e-posti aadressi.';

  @override
  String get gitAuthorIdentityTitle => 'Giti autori identiteet';

  @override
  String get gitAuthorIdentityMessage =>
      'Sisesta identiteet, mille Git peaks sissekannetele lisama. BusyMark salvestab selle ja proovib sissekannet uuesti.';

  @override
  String get gitAuthorName => 'Nimi';

  @override
  String get gitAuthorEmail => 'E-post';

  @override
  String get gitAuthorIdentityGlobal => 'Kasuta kõigis hoidlates';

  @override
  String get gitAuthorIdentityGlobalDescription =>
      'Snapi paigalduses kehtib see BusyMarkis avatud hoidlatele.';

  @override
  String get gitSaveIdentityAndCommit => 'Salvesta ja loo sissekanne';

  @override
  String get gitErrorAuthentication => 'Giti autentimine nurjus.';

  @override
  String get gitErrorNetwork => 'Giti võrgutoiming nurjus.';

  @override
  String get gitErrorConflict => 'Git teatas lahendamata konfliktidest.';

  @override
  String get gitErrorCommandFailed => 'Giti käsk nurjus.';

  @override
  String get syntaxReference => 'Süntaksiviide';

  @override
  String get syntaxReferenceMarkdownBlocks => 'Markdowni plokid';

  @override
  String get syntaxReferenceMarkdownBlocksDescription =>
      'Markdowni lähtekoodis ja eelvaates toetatud plokkstruktuurid.';

  @override
  String get syntaxReferenceInlineFormatting => 'Reasisene Markdown';

  @override
  String get syntaxReferenceInlineFormattingDescription =>
      'Vormindus, mida saab kasutada lõikudes, loendiüksustes ja tabelilahtrites.';

  @override
  String get syntaxReferenceRawHtmlBlocks => 'Töötlemata HTML-plokid';

  @override
  String get syntaxReferenceRawHtmlBlocksDescription =>
      'Turvalised plokitaseme HTML-märgendid, mis kuvatakse BusyMarki eelvaatevidinate kaudu.';

  @override
  String get syntaxReferenceRawHtmlInline =>
      'Reasisesed töötlemata HTML-märgendid';

  @override
  String get syntaxReferenceRawHtmlInlineDescription =>
      'Turvalised reasisesed HTML-märgendid, mis kuvatakse märgendeid endid näitamata.';

  @override
  String get syntaxReferenceHeadings => 'Pealkirjad';

  @override
  String get syntaxReferenceParagraphs => 'Lõigud';

  @override
  String get syntaxReferenceLists => 'Loendid';

  @override
  String get syntaxReferenceHtmlContainers => 'Konteinerid';

  @override
  String get syntaxReferenceHtmlTextBlocks => 'Tekstiplokid';

  @override
  String get syntaxReferenceHtmlFigures => 'Joonised ja pildid';

  @override
  String get syntaxReferenceHtmlPreformatted => 'Eelvormindatud kood';

  @override
  String get syntaxReferenceHtmlDisclosure => 'Laiendatavad plokid';

  @override
  String get syntaxReferenceHtmlDescriptionLists => 'Kirjeldusloendid';

  @override
  String get syntaxReferenceHtmlFormattingTags => 'Vormindusmärgendid';

  @override
  String get syntaxReferenceHtmlInlineCodeTags => 'Reasisesed koodimärgendid';

  @override
  String get syntaxReferenceHtmlNeutralInlineTags =>
      'Semantilised tekstimärgendid';

  @override
  String get syntaxReferenceSanitizedPreviewDescription =>
      'Lubatud HTML teisendatakse BusyMarki eelvaateplokkideks; seda ei kuvata brauseris.';

  @override
  String get syntaxReferenceSourcePreservedDescription =>
      'Redigeerimata töötlemata HTML salvestatakse lähdetekstina täpselt algsel kujul.';

  @override
  String get syntaxReferenceMarkdownInsideHtmlDescription =>
      'Töötlemata HTML-is olevad Markdowni vormindusmärgid kuvatakse lihttekstina.';

  @override
  String get syntaxReferenceBlockedContentDescription =>
      'Skriptid, stiilid, raamid, vormid, SVG, MathML, sündmused ja ebaturvalised atribuudid blokeeritakse.';

  @override
  String get syntaxReferenceSafeUrlsDescription =>
      'Linkides on lubatud HTTP-, HTTPS-, mailto- ja tel-skeemiga URL-id ning suhtelised ja fragmendi-URL-id; ebaturvalised skeemid blokeeritakse.';

  @override
  String get syntaxReferenceCategory => 'Kategooria';

  @override
  String get syntaxReferenceCategoryHtml => 'HTML';

  @override
  String get syntaxReferenceCategoryDiagramsAndApi => 'Diagrammid ja API';

  @override
  String get syntaxReferenceCategoryMathematics => 'Matemaatika';

  @override
  String get syntaxReferenceExample => 'Näide';

  @override
  String get syntaxReferenceIdentifiers => 'Identifikaatorid ja aliased';

  @override
  String get syntaxReferenceScope => 'Ulatus';

  @override
  String get syntaxReferenceLimitation => 'BusyMarki piirang';

  @override
  String get syntaxReferenceOfficialDocumentation => 'Ametlik dokumentatsioon';

  @override
  String get syntaxReferenceScopeWritersideMarkdown =>
      'Ainult Writerside Markdown';

  @override
  String get syntaxReferenceScopeWritersideMarkdownAndXml =>
      'Ainult Writerside Markdown ja Writerside XML';

  @override
  String get syntaxReferenceMarkdownDescription =>
      'Põhilised Markdowni vormid, mida BusyMark võimaldab kirjutada ja eelvaadata.';

  @override
  String get syntaxReferenceParagraphExample => 'Tekstilõik.';

  @override
  String get syntaxReferenceTableLimitation =>
      'Tabelid kasutavad GitHub Flavored Markdowni püstkriipsusüntaksit.';

  @override
  String get syntaxReferenceHardBreakIdentifiers =>
      'kaks tühikut rea lõpus, \\, <br>';

  @override
  String get syntaxReferenceHtmlDescription =>
      'BusyMark aktsepteerib Markdowni lähtekoodis piiratud turvalist toor-HTML-i alamhulka.';

  @override
  String get syntaxReferenceDiagramsDescription =>
      'Piiratud Mermaid-, PlantUML-, D2- ja OpenAPI-plokid töötavad Markdowni lähtekoodis. Plokiidentifikaatorid ei ole tõstutundlikud ja BusyMark säilitab algse kirjapildi.';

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
      'Kasuta piiratud YAML- või JSON-sisu. BusyMark ei käsitle suvalist terviklikku YAML- või JSON-dokumenti OpenAPI viitena.';

  @override
  String get syntaxReferenceSemanticDiagramBlocks =>
      'Semantilised diagrammi koodiplokid';

  @override
  String get syntaxReferenceSemanticDiagramLimitation =>
      'Semantilised code-block- ja src-vormid toetavad Mermaidi, PlantUML-i ja D2-te, mitte OpenAPI-t, ning ainult Writerside\'i projektides.';

  @override
  String get syntaxReferenceReferencedDiagramSource =>
      'Viidatud diagrammiallikas';

  @override
  String get syntaxReferenceReferencedDiagramLimitation =>
      'Teed peavad olema suhtelised ja jääma avatud Writerside\'i projekti sisse; piiratud vorm koos src-ga on ainult Writerside Markdowni jaoks.';

  @override
  String get syntaxReferenceMathematicsDescription =>
      'BusyMark toetab TeX-i avaldisi, mitte terviklikke TeX-i või LaTeX-i dokumente.';

  @override
  String get syntaxReferenceInlineMath => 'Reasisene matemaatika';

  @override
  String get syntaxReferenceGithubMath =>
      'GitHubi matemaatika dollari- ja graavimärgiga';

  @override
  String get syntaxReferenceDisplayMath => 'Plokina matemaatika';

  @override
  String get syntaxReferenceMathFence => 'math-plokk';

  @override
  String get syntaxReferenceTexFence => 'tex-plokk';

  @override
  String get syntaxReferenceMathDelimitersLimitation =>
      'BusyMark ei tuvasta \\(...\\) ega \\[...\\] Markdowni matemaatika eraldajatena.';

  @override
  String get syntaxReferenceTexFenceLimitation =>
      'Väljaspool Writerside\'i režiimi jääb tex-plokk tavaliseks koodiplokiks.';

  @override
  String get syntaxReferenceWritersideMathElement =>
      'Writerside\'i math-element';

  @override
  String get syntaxReferenceWritersideMathElementLimitation =>
      'math-element on semantiline Writerside\'i süntaks, mitte lubatud toor-HTML-i MathML.';

  @override
  String get syntaxReferenceSemanticTexBlock => 'Semantiline TeX-i koodiplokk';

  @override
  String get syntaxReferenceWritersideDescription =>
      'Neid valitud laiendusi tõlgendatakse ainult avatud Writerside\'i projektides.';

  @override
  String get syntaxReferenceAdmonitionBlockquote => 'Märkuse plokktsitaat';

  @override
  String get syntaxReferenceAdmonitionLimitation =>
      'Tavaline plokktsitaat on Writerside Markdownis nõuanne; tavalises Markdownis jääb see tavaliseks tsitaadiks.';

  @override
  String get syntaxReferenceSemanticAdmonitions => 'Semantilised märkused';

  @override
  String get syntaxReferenceSemanticMarkupLimitation =>
      'Tavaline Markdown ei tõlgenda neid Writerside\'i semantilisi elemente.';

  @override
  String get syntaxReferenceCollapsibleHeading => 'Ahendatav pealkiri';

  @override
  String get syntaxReferenceCollapsibleCode => 'Ahendatav koodiplokk';

  @override
  String get syntaxReferenceSemanticCollapsibles =>
      'Semantiline ahendatav sisu';

  @override
  String get syntaxReferenceSemanticCollapsiblesLimitation =>
      'BusyMark toetab ahendatavaid chapter-, procedure-, code-block- ja definitsiooniloendi vorme, mitte kogu Writerside\'i kataloogi.';

  @override
  String get syntaxReferenceSemanticCodeBlocks =>
      'Semantilised koodiplokid matemaatika ja diagrammide jaoks';

  @override
  String get syntaxReferenceVideo => 'Writerside\'i video';

  @override
  String get syntaxReferenceVideoLimitation =>
      'Kohalik video kasutab kohalikku preview-src-pilti; majutatud allikad peavad olema toetatud YouTube\'i või Vimeo HTTPS-aadressid.';

  @override
  String get exportAsPdf => 'Ekspordi PDF-ina';

  @override
  String get pdfExportDescription =>
      'Vali viimistletud ja iseseisva PDF-i leheküljendus.';

  @override
  String get pdfRemoteImagesNote =>
      'Kaugpilte eksportimisel alla ei laadita. Kohalikud pildid lisatakse, kui need on saadaval.';

  @override
  String get pdfPageSize => 'Lehe suurus';

  @override
  String get pdfPageSizeA4 => 'A4';

  @override
  String get pdfPageSizeLetter => 'USA Letter';

  @override
  String get pdfOrientation => 'Paigutus';

  @override
  String get pdfPortrait => 'Püstpaigutus';

  @override
  String get pdfLandscape => 'Rõhtpaigutus';

  @override
  String get pdfMargins => 'Veerised';

  @override
  String get pdfMarginNarrow => 'Kitsad';

  @override
  String get pdfMarginNormal => 'Tavalised';

  @override
  String get pdfMarginWide => 'Laiad';

  @override
  String get pdfIncludePageNumbers => 'Lisa leheküljenumbrid';

  @override
  String get export => 'Ekspordi';

  @override
  String get exportFormat => 'Väljundvorming';

  @override
  String get exportingPdf => 'PDF-i eksportimine…';

  @override
  String get fileTypePdf => 'PDF-dokument';

  @override
  String pdfExported(String fileName) {
    return '$fileName eksporditi.';
  }

  @override
  String pdfExportedWithWarnings(String fileName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hoiatusaga',
      one: '1 hoiatusuga',
    );
    return '$fileName eksporditi $_temp0.';
  }

  @override
  String get pdfExportUnavailable =>
      'PDF-i ekspordikomponent puudub. Paigalda BusyMark uuesti ja proovi veel kord.';

  @override
  String get pdfExportTimedOut =>
      'PDF-i eksport võttis liiga kaua aega ja peatati.';

  @override
  String get pdfExportFailed =>
      'BusyMark ei saanud seda dokumenti PDF-ina eksportida.';

  @override
  String get visualizationRendering => 'Renderdamine…';

  @override
  String get visualizationStale => 'Kuvatakse viimast kehtivat renderdust';

  @override
  String get visualizationShowSource => 'Kuva lähtekood';

  @override
  String get visualizationShowRender => 'Kuva renderdus';

  @override
  String get visualizationFitWidth => 'Mahuta laiusele';

  @override
  String get visualizationSaveImage => 'Salvesta pilt';

  @override
  String get visualizationCopyImage => 'Kopeeri pilt';

  @override
  String get visualizationImageCopied => 'Pilt on kopeeritud';

  @override
  String get visualizationOpenApiReference => 'Ava API viitedokumentatsioon';

  @override
  String get visualizationValid => 'Kehtiv';

  @override
  String get visualizationInvalid => 'Kehtetu';

  @override
  String get visualizationServers => 'Serverid';

  @override
  String get visualizationPaths => 'Teed';

  @override
  String get visualizationOperations => 'Toimingud';

  @override
  String get visualizationTags => 'Sildid';

  @override
  String get visualizationNoOperations => 'Sobivaid toiminguid pole';

  @override
  String get visualizationSearchOperations => 'Otsi toiminguid';

  @override
  String get visualizationRenderFailed =>
      'Seda visualiseeringut ei saanud renderdada.';

  @override
  String get visualizationRetry => 'Proovi uuesti';

  @override
  String visualizationSaved(String fileName) {
    return '$fileName on salvestatud';
  }

  @override
  String get shortcutExportPdfDescription =>
      'Ekspordi aktiivne dokument või Writerside’i moodul PDF-ina.';

  @override
  String get instances => 'Eksemplarid';

  @override
  String get newInstance => 'Uus eksemplar';

  @override
  String get newTocLibrary => 'Uus sisukorrateek';

  @override
  String get editInstance => 'Muuda eksemplari';

  @override
  String get openTocFile => 'Ava sisukorrafail';

  @override
  String get createInstance => 'Loo eksemplar';

  @override
  String get createTocLibrary => 'Loo sisukorrateek';

  @override
  String get instanceContent => 'Sisu';

  @override
  String get instanceContentSource => 'Loo allikast';

  @override
  String get emptyInstance => 'Tühi eksemplar';

  @override
  String get markdownFiles => 'Kohalikud Markdowni failid';

  @override
  String get chooseMarkdownFolder => 'Vali Markdowni kaust';

  @override
  String get errorWritersideInstanceImportSourceRequired =>
      'Vali Markdowni faile sisaldav kaust.';

  @override
  String get instanceAppearance => 'Välimus';

  @override
  String get instanceColor => 'Ikooni värv';

  @override
  String get instanceVersion => 'Versioon';

  @override
  String instanceVersionInherited(String version) {
    return 'Kui see väli on tühi, on projekti versioon $version.';
  }

  @override
  String get instanceWebPath => 'Veebitee';

  @override
  String get instanceStatus => 'Olek';

  @override
  String get instanceStatusRelease => 'Väljalase';

  @override
  String get instanceStatusEap => 'Varajane juurdepääs';

  @override
  String get instanceStatusDeprecated => 'Aegunud';

  @override
  String get allowSearchEngineIndexing => 'Luba otsingumootoritel indekseerida';

  @override
  String get allowSearchEngineIndexingDescription =>
      'Luba välistel otsingumootoritel seda väljundit indekseerida.';

  @override
  String get offlineArtifact => 'Võrguühenduseta pakett';

  @override
  String get offlineArtifactDescription =>
      'Paki ressursid kaasa, et loodud dokumentatsioon oleks iseseisev.';

  @override
  String get instanceOutputSettings => 'Väljundi sätted';

  @override
  String get markdownImportSource => 'Markdowni allikas';

  @override
  String get markdownImportFiles => 'Markdowni failid';

  @override
  String get selectNone => 'Tühista kõik valikud';

  @override
  String markdownFilesFound(int count) {
    return 'Leiti $count Markdowni faili';
  }

  @override
  String get noMarkdownFilesFound =>
      'Sellest kaustast ei leitud Markdowni faile.';

  @override
  String get copyReferencedMedia => 'Kopeeri viidatud meedia';

  @override
  String get copyReferencedMediaDescription =>
      'Kopeeri valitud failides viidatud kohalikud pildid ja videod ning säilita suhtelised teed.';

  @override
  String get instanceIdRenameWarningTitle =>
      'Kas nimetada eksemplari ID ümber?';

  @override
  String instanceIdRenameWarning(String oldId, String newId) {
    return 'BusyMark nimetab .tree-faili ümber ja värskendab Writerside’i projekti viited ID-lt „$oldId” ID-le „$newId”. Avaldamisskripte ei muudeta ja need tuleb eraldi värskendada.';
  }

  @override
  String get renameAndUpdateReferences => 'Nimeta ümber ja värskenda viited';

  @override
  String get tocLibraryDescription =>
      'Sisukorrateek talletab korduskasutatavaid jaotisi ega loo oma väljundit.';

  @override
  String get defaultTocLibraryName => 'Ühine sisukord';

  @override
  String get instanceColorAutomatic => 'Automaatne';

  @override
  String get instanceColorBlue => 'Sinine';

  @override
  String get instanceColorGreen => 'Roheline';

  @override
  String get instanceColorOrange => 'Oranž';

  @override
  String get instanceColorPurple => 'Lilla';

  @override
  String get instanceColorRed => 'Punane';

  @override
  String get instanceColorTeal => 'Sinakasroheline';

  @override
  String get instanceColorYellow => 'Kollane';

  @override
  String get errorWritersideInstanceNameRequired => 'Sisesta eksemplari nimi.';

  @override
  String errorWritersideInstanceIdExists(String id) {
    return 'ID-ga „$id” eksemplar on juba olemas.';
  }

  @override
  String errorWritersideInstanceTreeExists(String path) {
    return 'Eksemplaripuu on juba olemas: $path';
  }

  @override
  String errorWritersideInstanceImportSourceMissing(String path) {
    return 'Markdowni lähtekausta pole olemas: $path';
  }

  @override
  String get errorWritersideInstanceImportSelectionRequired =>
      'Vali importimiseks vähemalt üks Markdowni fail.';

  @override
  String errorWritersideInstanceImportFileInvalid(String path) {
    return 'See pole valitud allika sees asuv loetav Markdowni fail: $path';
  }

  @override
  String errorWritersideInstanceImportTargetExists(String path) {
    return 'Import kirjutaks olemasoleva projektifaili üle: $path';
  }

  @override
  String get errorWritersideInstanceFilesChanged =>
      'Eksemplari failid on kettal muutunud. Vaata need üle ja proovi uuesti.';

  @override
  String errorWritersideInstanceRollbackFailed(String paths) {
    return 'BusyMark ei saanud eksemplari muudatust täielikult tagasi võtta. Vaata enne jätkamist üle need failid: $paths';
  }

  @override
  String get errorWritersideInstanceLibraryImport =>
      'Sisukorrateeki ei saa Markdowni teemasid importida.';

  @override
  String get errorWritersideInstanceWebPathInvalid =>
      'Veebitee peab olema ühel real.';

  @override
  String get errorWritersideInstanceConfigurationInvalid =>
      'Writerside’i eksemplari konfiguratsioon ei kehti. Paranda diagnostikateated ja proovi uuesti.';

  @override
  String get errorWritersideInstanceTemporaryFile =>
      'BusyMark ei saanud eksemplari muudatusi turvaliselt ette valmistada.';

  @override
  String diagnosticWritersideTreeInvalidStatus(String status) {
    return 'Tundmatu eksemplari olek „$status”. Kasuta väärtust release, eap või deprecated.';
  }

  @override
  String diagnosticWritersideDuplicateInstanceId(String id) {
    return 'Eksemplari ID-d „$id” kasutab mitu puufaili.';
  }

  @override
  String get diagnosticWritersideBuildProfilesInvalidRoot =>
      'Faili buildprofiles.xml juurelement peab olema <buildprofiles>.';

  @override
  String diagnosticWritersideBuildProfilesInvalidBoolean(
    String name,
    String value,
  ) {
    return 'Väärtuse $name väärtus „$value” peab olema true või false.';
  }

  @override
  String get diagnosticWritersideBuildProfileMissingInstance =>
      'Element <build-profile> peab määrama eksemplari ID.';

  @override
  String get diagnosticWritersideTreeInvalidInclude =>
      'Puu element <include> peab määrama nii atribuudi from kui ka element-id.';

  @override
  String get diagnosticWritersideTreeMissingSnippetId =>
      'Puu element <snippet> peab määrama atribuudi id.';

  @override
  String get diagnosticWritersideTreeInvalidCrossInstanceReference =>
      'Eksemplariülene sisukorraviide peab määrama nii atribuudi ref kui ka in.';

  @override
  String get diagnosticWritersideTreeConflictingTargets =>
      'Sisukorraelement ei saa sihtida korraga mitut teemat, viidet, linki ega ümbersuunamist.';

  @override
  String diagnosticWritersideTreeDuplicateElementId(String id) {
    return 'Puuelemendi ID „$id” on määratud mitu korda.';
  }

  @override
  String get diagnosticWritersideInstanceGroupsInvalidRoot =>
      'Eksemplarirühmade faili juurelement peab olema <instance-groups>.';

  @override
  String get diagnosticWritersideInstanceGroupInvalid =>
      'Eksemplarirühm peab määrama mittetühja ID ja eksemplaride loendi.';

  @override
  String diagnosticWritersideInstanceGroupDuplicateId(String id) {
    return 'Eksemplarirühma ID „$id” on määratud mitu korda.';
  }

  @override
  String diagnosticWritersideExternalTreeInclude(
    String source,
    String id,
    String origin,
  ) {
    return 'Sisukorra kaasamine „$source#$id” kuulub välisesse moodulisse „$origin” ja seda ei saa selles tööruumis laiendada.';
  }

  @override
  String diagnosticWritersideTreeIncludeElementMissing(
    String source,
    String id,
  ) {
    return 'Puuelementi „$id” pole registreeritud puus „$source”.';
  }

  @override
  String diagnosticWritersideTreeCircularInclude(String source, String id) {
    return 'Puu kaasamine „$source#$id” tekitab tsükli.';
  }

  @override
  String diagnosticWritersideUnknownInstanceGroup(String group) {
    return 'Eksemplari tingimus viitab tundmatule rühmale „@$group”.';
  }

  @override
  String diagnosticWritersideReferenceInstanceMissing(String instance) {
    return 'Eksemplariülene viide sihib tundmatut eksemplari „$instance”.';
  }

  @override
  String diagnosticWritersideReferenceTopicMissing(
    String topic,
    String instance,
  ) {
    return 'Teemat „$topic” pole viidatud eksemplaris „$instance”.';
  }

  @override
  String get download => 'Laadi alla';

  @override
  String get exportWritersideAsPdf => 'Ekspordi Writerside PDF-ina';

  @override
  String get writersidePdfContent => 'Ekspordi sisu';

  @override
  String get writersidePdfPage => 'Lehekülg';

  @override
  String get exportingWritersidePdf => 'Writerside’i PDF-i eksportimine…';

  @override
  String get ai => 'TI';

  @override
  String get aiLocalOllama => 'Kohalik Ollama';

  @override
  String get aiDisabled => 'Keelatud';

  @override
  String get aiExplicitEditingDescription =>
      'Tehisintellektiga redigeerimine käivitatakse ainult selgesõnaliselt. BusyMark saadab valitud teenusepakkujale üksnes kuvatud konteksti ega rakenda ettepanekut ilma ülevaatuseta.';

  @override
  String get aiProvider => 'TI-teenuse pakkuja';

  @override
  String get aiDefaultProvider => 'Vaikimisi teenusepakkuja';

  @override
  String get aiConfigureProvider => 'Seadista teenusepakkujat';

  @override
  String get aiChooseProvider => 'Vali TI-teenuse pakkuja';

  @override
  String get aiOllamaEndpoint => 'Ollama lõpp-punkt';

  @override
  String get aiOllamaModel => 'Ollama mudel';

  @override
  String get aiTestConnection => 'Testi ühendust';

  @override
  String get aiTestingConnection => 'Testimine…';

  @override
  String aiConnectionReady(int count) {
    return 'Ühendatud. Leiti $count installitud mudelit.';
  }

  @override
  String get aiNoModels => 'Mudelit pole valitud.';

  @override
  String get aiConnectionFailed =>
      'BusyMark ei saanud tehisintellekti tekstiloomet kontrollida.';

  @override
  String get aiConfigureFirst =>
      'Luba jaotises Sätted → TI teenusepakkuja ning kontrolli mudelit.';

  @override
  String get aiEditWithAi => 'Redigeeri TI abil';

  @override
  String get aiRefineWithAi => 'Täiusta TI abil';

  @override
  String get aiInstruction => 'Juhis';

  @override
  String get aiChangeTarget => 'Muudetav sisu';

  @override
  String get aiSharedContext => 'Jagatav kontekst';

  @override
  String get aiTargetSelection => 'Valitud sisu';

  @override
  String get aiTargetInsertAfterBlock => 'Lisa praeguse ploki järele';

  @override
  String get aiTargetCurrentBlock => 'Praegune plokk';

  @override
  String get aiTargetCurrentSection => 'Praegune jaotis';

  @override
  String get aiTargetCompleteDocument => 'Kogu dokument';

  @override
  String get aiContextNone => 'Dokumendi kontekst puudub';

  @override
  String get aiContextSelection => 'Valitud sisu';

  @override
  String get aiContextCurrentBlock => 'Praegune plokk';

  @override
  String get aiContextCurrentSection => 'Praegune jaotis';

  @override
  String get aiContextCompleteDocument => 'Kogu dokument';

  @override
  String get aiGenerating => 'Ettepaneku loomine…';

  @override
  String get aiProposal => 'TI ettepanek';

  @override
  String get aiGenerateProposal => 'Loo ettepanek';

  @override
  String aiContextDisclosure(int count) {
    return 'Valitud teenusepakkuja saab kuvatud kontekstist $count märki.';
  }

  @override
  String get aiOriginal => 'Algtekst';

  @override
  String get aiSuggested => 'Ettepanek';

  @override
  String get aiApplyProposal => 'Rakenda ettepanek';

  @override
  String aiTokenUsage(int input, int output) {
    return '$input sisendtokenit · $output väljundtokenit';
  }

  @override
  String get aiStaleProposal =>
      'Dokumenti muudeti ettepaneku loomise ajal. Käivita toiming uuesti.';

  @override
  String get gitAiStagedChangesChanged =>
      'Indekseeritud muudatused muutusid selle commit-sõnumi loomise ajal. Käivita toiming uuesti.';

  @override
  String get aiViewContext => 'Kuva saadetud kontekst';

  @override
  String get aiReviewExactContent => 'Vaata täpne sisu üle';

  @override
  String get aiContentToChange => 'Muudetav sisu';

  @override
  String get aiContentSentToAi => 'TI-le saadetav sisu';

  @override
  String get aiApiKey => 'API-võti';

  @override
  String get aiApiKeyEnterHint => 'Sisesta teenusepakkuja API-võti';

  @override
  String get aiReplaceApiKey => 'Asenda API-võti';

  @override
  String get aiSaveApiKey => 'Lisa API-võti';

  @override
  String get aiRemoveApiKey => 'Eemalda API-võti';

  @override
  String get aiCredentialSaved =>
      'API-võti salvestati süsteemi mandaadihoidlasse.';

  @override
  String get aiCredentialRemoved => 'Salvestatud API-võti eemaldati.';

  @override
  String get aiModelRouting => 'Mudeli valimine';

  @override
  String get aiAutomaticRouting => 'Automaatselt ülesande järgi';

  @override
  String get aiFixedModelRouting => 'Kasuta valitud mudelit';

  @override
  String get aiPreferredModel => 'Eelistatud mudel';

  @override
  String get aiModel => 'Mudel';

  @override
  String aiUsageThisMonth(int requests, int input, int output) {
    return '$requests päringut · $input sisendmärgendit · $output väljundmärgendit';
  }

  @override
  String aiCloudConsentTitle(String provider) {
    return 'Kas saata sisu teenusele $provider?';
  }

  @override
  String aiCloudConsentEnable(String provider) {
    return 'Luba $provider';
  }

  @override
  String get aiCloudConsentMessage =>
      'Saadetakse ainult igas TI ülevaatusdialoogis kuvatud sisu. Päringud on olekuta, ettepanekud vajavad ülevaatust ja API-võti salvestatakse Linuxi süsteemi mandaadihoidlasse.';

  @override
  String aiCloudConsentRequired(String provider) {
    return 'Kinnita esmalt jaotises Sätted → TI andmete jagamine teenusega $provider.';
  }

  @override
  String aiGenerationVerified(String model, int count) {
    return 'Tekstiloome mudeliga $model on kontrollitud. Saadaval on $count ühilduvat mudelit.';
  }

  @override
  String get aiColdStartObserved => 'Tuvastati kohaliku mudeli külmkäivitus.';

  @override
  String get aiNoCompatibleModels =>
      'Ühilduvat tekstiloome mudelit ei ole saadaval.';

  @override
  String get aiEnableProvider => 'Luba esmalt TI teenusepakkuja.';

  @override
  String get aiDraftCommitMessage => 'Koosta sissekande sõnumi mustand';

  @override
  String get aiDrafting => 'Mustandi koostamine…';

  @override
  String get aiDraftWithAi => 'Koosta TI-ga mustand';

  @override
  String diagnosticMarkdownHeadingSkippedLevel(int level, int previousLevel) {
    return 'Taseme $level pealkiri järgneb tasemele $previousLevel; kontrolli jaotiste pesastust.';
  }

  @override
  String get diagnosticMarkdownLinkEmptyText =>
      'Lingi tekst on tühi; lisa ligipääsetav nimi, mis kirjeldab selle otstarvet.';

  @override
  String diagnosticMarkdownLinkReviewText(String text) {
    return 'Kontrolli, kas lingi tekst „$text” kirjeldab kontekstis selle otstarvet.';
  }

  @override
  String get diagnosticMarkdownTableEmptyHeader =>
      'Tabelipäised peavad veerge kirjeldama; täida kõik tühjad päised.';

  @override
  String get mathRenderFailed => 'Matemaatilist avaldist ei saanud kuvada.';

  @override
  String get inlineMath => 'Reasisene matemaatika';

  @override
  String get displayMath => 'Plokina matemaatika';

  @override
  String get goToDeclaration => 'Mine deklaratsiooni juurde';

  @override
  String get findUsages => 'Otsi kasutusi';

  @override
  String get cannotRenameSymbol =>
      'Sümbolit ei saa turvaliselt ümber nimetada. Kontrolli nime ja värskenda viidet enne uuesti proovimist.';

  @override
  String get renameTopicFileInstead =>
      'Teema ID-d tuletatakse failinimedest. Kasuta sisukorras või failide külgribal käsku „Nimeta teemafail ümber“.';

  @override
  String get keyboardLayout => 'Klaviatuuripaigutus';

  @override
  String get diagnosticWritersideUnsupported =>
      'Toetamata või vigane sisu kuvatakse lähtekoodina.';

  @override
  String diagnosticWritersideSource(String reference, String reason) {
    return 'Allikat „$reference” ei saa lahendada: $reason';
  }

  @override
  String diagnosticWritersideLink(String destination) {
    return 'Lingi siht pole selles eksemplaris saadaval: $destination';
  }

  @override
  String diagnosticWritersideSchema(
    String element,
    String attribute,
    String reason,
  ) {
    return 'Vigane Writerside’i märgistus: $element, $attribute. $reason';
  }

  @override
  String get diagnosticWritersideLlmsTxt =>
      'Kasuta <llms-txt>true</llms-txt> või <llms-txt>false</llms-txt>; single-file ei ole enam toetatud.';

  @override
  String diagnosticWritersideReference(String kind, String reference) {
    return '$kind ei saa lahendada: $reference';
  }

  @override
  String get exportAsHtml => 'Ekspordi HTML-ina…';

  @override
  String get fileTypeHtml => 'HTML-dokument';

  @override
  String get exportingHtml => 'HTML-i eksportimine…';

  @override
  String get htmlExported => 'HTML-i eksport on valmis';

  @override
  String get htmlExportFailed => 'HTML-i eksport ebaõnnestus';

  @override
  String get htmlKeepAssetsTogether =>
      'Hoia eksporti kopeerides HTML-fail ja selle ressursikaust koos.';

  @override
  String get htmlInstanceDescription =>
      'Ekspordi üks eksemplar lingitud võrguühenduseta lehtedena. Vali eraldi väljundkaustale nimi.';

  @override
  String get htmlInstance => 'Eksemplar';

  @override
  String get htmlOwnedDirectoryOnly =>
      'Asendada saab ainult BusyMarki HTML-ekspordiga loodud kausta. Muudetud ja kõrvalised failid säilitatakse.';

  @override
  String get showInFolder => 'Näita kaustas';

  @override
  String sortTableColumn(String column) {
    return 'Sordi $column';
  }

  @override
  String get exportReset => 'Taasta vaikeväärtused';

  @override
  String get exportToc => 'Lisa sisukord';

  @override
  String get exportTocDepth => 'Sisukorra sügavus';

  @override
  String get exportNumberHeadings => 'Nummerda pealkirjad';

  @override
  String get exportLegal => 'US Legal';

  @override
  String get exportCustom => 'Kohandatud';

  @override
  String get exportPageWidth => 'Lehe laius (mm)';

  @override
  String get exportPageHeight => 'Lehe kõrgus (mm)';

  @override
  String get exportMarginTop => 'Ülaveeris (mm)';

  @override
  String get exportMarginRight => 'Paremveeris (mm)';

  @override
  String get exportMarginBottom => 'Alaveeris (mm)';

  @override
  String get exportMarginLeft => 'Vasakveeris (mm)';

  @override
  String get exportTypography => 'Tüpograafia';

  @override
  String get exportSans => 'Seriifideta';

  @override
  String get exportSerif => 'Seriifidega';

  @override
  String get exportBodySize => 'Põhiteksti suurus';

  @override
  String get exportCodeSize => 'Koodi suurus';

  @override
  String get exportRunningText => 'Päis ja jalus';

  @override
  String get exportHeader => 'Päis';

  @override
  String get exportFooter => 'Jalus';

  @override
  String get exportNone => 'Puudub';

  @override
  String get exportDocumentTitle => 'Dokumendi pealkiri';

  @override
  String get exportBottomLeft => 'All vasakul';

  @override
  String get exportBottomCenter => 'All keskel';

  @override
  String get exportBottomRight => 'All paremal';

  @override
  String get exportFirstPage => 'Näita päist ja jalust esimesel lehel';

  @override
  String get exportAccent => 'Rõhu-/lingivärv';

  @override
  String get exportTheme => 'Teema';

  @override
  String get exportAutomatic => 'Automaatne';

  @override
  String get exportLayout => 'Paigutus';

  @override
  String get exportContentWidth => 'Sisu suurim laius';

  @override
  String get exportOutput => 'Väljund';

  @override
  String get exportPackaging => 'Pakendamine';

  @override
  String get exportSingleFile => 'Üks HTML-fail';

  @override
  String get exportAssetsDirectory => 'HTML + ressursikaust';

  @override
  String get exportRemoteAudioPlayback => 'Luba välise HTTPS-heli esitamine';

  @override
  String get exportRemoteAudioPlaybackNote =>
      'Väline heli vajab võrguühendust. Võrguühenduseta ekspordis säilivad salvestiste lingid.';

  @override
  String get exportCustomCss => 'Kohandatud laadileht…';

  @override
  String get exportRemoveCss => 'Eemalda kohandatud laadileht';

  @override
  String get exportCssNote =>
      'Vali soovi korral UTF-8 CSS-fail (kuni 256 KiB). Importimine, ressursside URL-id ning käivitatav või paojadadega CSS pole lubatud. Laadid järgnevad BusyMarki laadidele. Võrguressursse ei laadita.';

  @override
  String get exportSitePackagingNote =>
      'Writerside säilitab eraldi lingitud teemalehed. Ühe faili režiim manustab ressursid igale lehele.';

  @override
  String get exportInvalidGeometry =>
      'Jäta pärast veeriseid sisule vähemalt 20 mm laiust ja kõrgust.';

  @override
  String get exportInvalidColor => 'Sisesta värv kujul #RRGGBB.';

  @override
  String get exportInvalidCss =>
      'Vali loetav UTF-8 .css-fail kuni 256 KiB, ilma importide, ressursside URL-ide, HTML-i ning käivitatava või paojadadega CSS-ita.';

  @override
  String get clipboardHistory => 'Kleepimiskredi ajalugu';

  @override
  String get clipboardHistoryDescription =>
      'Ava sessiooni-spetsiifiline kleepimiskredi ajalugu.';

  @override
  String get clipboardCurrent => 'Praegune kleepimiskredi';

  @override
  String get clipboardCurrentExternal =>
      'Praegune kleepimiskredi teistest rakendusest';

  @override
  String clipboardDestination(String name) {
    return 'Kleepi $name';
  }

  @override
  String get clipboardSessionOnly =>
      'Salvestatud ainult sellele BusyMark sessioonile.';

  @override
  String get clipboardNoItems => 'Kleepimiskredi ajalugu on tühi.';

  @override
  String get clipboardDisabled =>
      'Kleepimiskredi ajalugu on peatatud seadetes.';

  @override
  String get clipboardUnavailable =>
      'Praegune kleepimiskredi sisu pole saadaval või toetatud.';

  @override
  String get clipboardTooLarge =>
      'See kleepimiskredi element on liiga suur, et seda säilitada.';

  @override
  String get clipboardPastePlainText => 'Kleepi kui tavatekst';

  @override
  String get clipboardClearAll => 'Puhasta kleepimiskredi ajalugu';

  @override
  String get clipboardEntryText => 'Tekst';

  @override
  String get clipboardEntryRichText => 'Rikas tekst';

  @override
  String get clipboardEntryImage => 'Pilt';

  @override
  String clipboardOrigin(String name) {
    return 'Kleepitud $name';
  }

  @override
  String get localHistory => 'Paikne ajalugu';

  @override
  String get localHistoryEllipsis => 'Paikne ajalugu…';

  @override
  String get localHistoryDescription =>
      'Näita salvestatud ja automaatseid paikseid versioone sellele dokumendile.';

  @override
  String get findLocalHistoryEllipsis => 'Leia kohalikust ajaloost…';

  @override
  String get findLocalHistoryDescription =>
      'Otsi kohalises ajaloos ja versioonide sisu.';

  @override
  String get localHistoryNoDocuments => 'Mida ei ole kohalist ajaloos.';

  @override
  String get localHistoryNoRevisions =>
      'Selle dokumendil pole kohalist ajaloos.';

  @override
  String get localHistorySelectedRevision => 'Valitud versioon';

  @override
  String get localHistoryCurrentEditor => 'Praegune redaktoori sisu';

  @override
  String get localHistoryCurrentDisk => 'Praegune sisu faile';

  @override
  String get localHistoryMissingFile => 'Algne fail puudub.';

  @override
  String get localHistoryRestoreRevision => 'Taasta versioon';

  @override
  String get localHistoryRestoreOriginalLocation => 'Taasta algsele asukohale';

  @override
  String get localHistoryRestoreNewLocation => 'Taasta uuele asukohale…';

  @override
  String get localHistoryRestoreChange => 'Taasta muudatus';

  @override
  String get markdownMoveFailed =>
      'Faili ei saanud teisaldada. Kontrolli lähte- ja sihtkohta ning proovi uuesti.';

  @override
  String get localHistoryComparisonFailed =>
      'Neid versioone ei saanud võrrelda.';

  @override
  String get localHistoryRestoreUnavailable =>
      'Seda muudatust ei saa taastada, kuna võrdlemine pole enam kehtiv.';

  @override
  String get localHistoryComparisonSimplified =>
      'See suur võrdlemine on lihtsustatud. Eraldi muudatuste taastamine pole võimalik.';

  @override
  String localHistoryOlderChange(String text) {
    return 'Vana versiooni muudatus: $text';
  }

  @override
  String localHistoryCurrentChange(String text) {
    return 'Praeguse versiooni muudatus: $text';
  }

  @override
  String get localHistoryDeleted => 'Hävitatud';

  @override
  String get localHistoryUntitled => 'Nimetamata';

  @override
  String get localHistoryClearDocument => 'Kaustade ajaloo kustutada';

  @override
  String get localHistoryClearAll => 'Kõik kohalikud ajaloo kustutada';

  @override
  String get localHistoryClearDocumentTitle =>
      'Kas soovite kustutada dokumendi ajaloo?';

  @override
  String get localHistoryClearAllTitle =>
      'Kas soovite kustutada kõik kohaliku aja?';

  @override
  String get localHistoryClearConfirmation =>
      'See eemaldab püsivalt salvestatud versioonid. Seda toimingut ei saa tagasi pöörata.';

  @override
  String get localHistoryWarningIndexRebuilt =>
      'Kohalik ajaloo indeks oli kahjustatud ja taastati tervete versioonide abil.';

  @override
  String localHistoryWarningUnsupportedFormat(String version) {
    return 'See kohalik ajaloo salvestus kasutab tugimat format $version.';
  }

  @override
  String localHistoryWarningUnavailable(String detail) {
    return 'Kohalik ajaloo pole saadaval: $detail';
  }

  @override
  String get localHistoryWarningRecordingDisabled =>
      'Salvestamine on välja lülitatud või see tee on eemaldatud. Lülitage salvestamine uuesti sisse enne taastamist.';

  @override
  String localHistoryWarningPathChange(String detail) {
    return 'Kohalik ajaloo ei suutnud salvestada teed: $detail';
  }

  @override
  String localHistoryWarningDeletedPath(String detail) {
    return 'Kohalik ajaloo ei suutnud säilitada kustutatud teed: $detail';
  }

  @override
  String get localHistoryWarningRevisionMissing =>
      'Valitud versioon on kadunud või kahjustatud.';

  @override
  String localHistoryWarningRevisionRead(String detail) {
    return 'Valitud versiooni ei saa lugeda: $detail';
  }

  @override
  String localHistoryWarningCapture(String detail) {
    return 'Kohalik ajaloo ei suutnud seda versiooni salvestada: $detail';
  }

  @override
  String localHistoryRevisionAt(String reason, String timestamp) {
    return '$reason – $timestamp';
  }

  @override
  String get localHistoryReasonBaseline => 'Alusversioon';

  @override
  String get localHistoryReasonSaved => 'Salvestatud';

  @override
  String get localHistoryReasonAutomaticCheckpoint =>
      'Automaatne kontrollpunkt';

  @override
  String get localHistoryReasonBeforeReload => 'Enne laadimist';

  @override
  String get localHistoryReasonBeforeDiscard => 'Enne kõrvaldamist';

  @override
  String get localHistoryReasonBeforeRestore => 'Enne taastamist';

  @override
  String get localHistoryReasonBeforeDelete => 'Enne kustutamist';

  @override
  String get localHistoryReasonExternalChange => 'Väline muudatus';

  @override
  String get settingsHistory => 'Ajalugu';

  @override
  String get settingsClipboardHistoryTitle => 'Salvesta klipi ajalugu';

  @override
  String get settingsClipboardHistoryDescription =>
      'Hoiab salvestatud ja edukalt kopeeritud sisu ainult selle BusyMark sessiooni jaoks.';

  @override
  String get settingsLocalHistoryTitle => 'Salvesta kohalik ajalugu';

  @override
  String get settingsLocalHistoryDescription =>
      'Salvesta dokumendi versioonid selle seadmele taastamiseks ja võrdlemiseks.';

  @override
  String get settingsHistoryCheckpoint => 'Automaatne kontrollpunkte intervall';

  @override
  String get settingsHistoryRetention => 'Säilitamise aeg';

  @override
  String get settingsHistoryStorage => 'Maksimaalne salvestamine';

  @override
  String get settingsHistoryExcludedPaths => 'Exkludeeritud teed';

  @override
  String get settingsHistoryExcludedPathsHint => 'Üks absoluutne tee per rida';

  @override
  String settingsSecondsValue(int value) {
    return '$value sekundid';
  }

  @override
  String settingsDaysValue(int value) {
    return '$value päevad';
  }

  @override
  String settingsMebibytesValue(int value) {
    return '$value MiB';
  }

  @override
  String get spelling => 'Õigekiri';

  @override
  String get automaticSpelling => 'Automaatne õigekirjakontroll';

  @override
  String get defaultSpellingLanguage => 'Vaikimisi õigekirjakeel';

  @override
  String get projectSpellingLanguage => 'Projekti õigekirjakontrolli keel';

  @override
  String get chooseSpellingLanguage => 'Vali õigekirjakeel';

  @override
  String get spellingLanguageUnsetStatus => 'Keel…';

  @override
  String get spellingOffStatus => 'Õigekirjakontroll väljas';

  @override
  String get checkSpelling => 'Kontrolli õigekirja';

  @override
  String get ignoreSpellingOnce => 'Eira üks kord';

  @override
  String get ignoreSpellingDocument => 'Eira selles dokumendis kõiki';

  @override
  String get addPersonalSpellingWord => 'Lisa isiklikku sõnastikku';

  @override
  String get addProjectSpellingWord => 'Lisa projekti sõnastikku';

  @override
  String get inheritSpellingLanguage => 'Kasuta projekti või rakenduse keelt';

  @override
  String get disableDocumentSpelling => 'Ära kontrolli õigekirja';

  @override
  String get importSpellingDictionary => 'Impordi sõnastik';

  @override
  String get personalSpellingDictionary => 'Isiklik sõnastik';

  @override
  String get projectSpellingDictionary => 'Projekti sõnastik';

  @override
  String get noSpellingErrors => 'Õigekirjavigu pole';

  @override
  String get noSpellingSuggestions => 'Õigekirjasoovitusi pole';

  @override
  String get spellingWordCheckFailed => 'Seda sõna ei saanud kontrollida';

  @override
  String get spellingCheckFailed => 'Õigekirjakontroll nurjus';

  @override
  String get spellingSettingsLoadFailed =>
      'Õigekirjakontrolli sätteid ei õnnestunud laadida';

  @override
  String get retrySpellingSettings => 'Laadi õigekirjakontrolli sätted uuesti';

  @override
  String get spellingCheckIncomplete => 'Õigekirjakontroll on pooleli';

  @override
  String get spellingDictionaryNotInstalled => 'Sõnastik pole installitud';

  @override
  String spellingDictionaryNotInstalledForLanguage(String dictionary) {
    return '$dictionary sõnastik pole installitud';
  }

  @override
  String spellingDictionaryNotInstalledWithSize(String size) {
    return 'Pole installitud · $size';
  }

  @override
  String get spellingDictionaryInstalled => 'Installitud';

  @override
  String get installSpellingDictionary => 'Installi sõnastik';

  @override
  String get removeSpellingDictionary => 'Eemalda sõnastik';

  @override
  String get cancelSpellingDictionaryInstall =>
      'Katkesta sõnastiku allalaadimine';

  @override
  String get retrySpellingDictionaryInstall =>
      'Proovi sõnastikku uuesti installida';

  @override
  String spellingDictionaryDownloading(String size) {
    return 'Allalaadimine: $size…';
  }

  @override
  String get spellingDictionaryValidating => 'Sõnastiku kontrollimine…';

  @override
  String get spellingDictionaryInstallFailed =>
      'Sõnastiku installimine nurjus — uuesti proovimiseks vali see';

  @override
  String spellingDictionaryInstallPrompt(String dictionary, String size) {
    return 'Kas installida $dictionary ($size)? Pärast installimist on see võrguühenduseta saadaval, kuni selle eemaldad.';
  }

  @override
  String get spellingDictionaryUnavailable => 'Sõnastik pole saadaval';

  @override
  String get spellingChecking => 'Õigekirja kontrollimine…';

  @override
  String exportInvalidRange(String field, String minimum, String maximum) {
    return '$field: sisesta arv vahemikus $minimum kuni $maximum.';
  }

  @override
  String get spellingDictionaryRecoveryConflict =>
      'Õigekirjasõnastikku muudeti väliselt. Taastekoopia säilitati.';

  @override
  String get windowMinimize => 'Minimeeri';

  @override
  String get windowMaximize => 'Maksimeeri';

  @override
  String get windowRestore => 'Taasta';

  @override
  String get nextcloudNotes => 'Nextcloud Notes';

  @override
  String get nextcloudConnect => 'Ühenda';

  @override
  String get nextcloudReconnect => 'Ühenda uuesti';

  @override
  String get nextcloudDisconnect => 'Katkesta ühendus';

  @override
  String get nextcloudServer => 'Serveri aadress';

  @override
  String get nextcloudSignInBrowser => 'Lõpeta sisselogimine brauseris.';

  @override
  String get nextcloudFavorites => 'Lemmikud';

  @override
  String get nextcloudNewNote => 'Uus märge';

  @override
  String get nextcloudSavedLocally =>
      'Salvestatud kohalikult · sünkroonimine ootel';

  @override
  String get nextcloudSyncing => 'Sünkroonimine';

  @override
  String get nextcloudSynced => 'Sünkroonitud';

  @override
  String get nextcloudOffline => 'Ühenduseta';

  @override
  String get nextcloudLocked => 'Serveri lukustatud';

  @override
  String get nextcloudReconnectRequired => 'Vajalik uus ühendus';

  @override
  String get nextcloudCreationUncertain => 'Loomise tulemus on ebakindel';

  @override
  String get nextcloudReadOnly => 'Kirjutuskaitstud';

  @override
  String get nextcloudTakeRemote => 'Kasuta serveri versiooni';

  @override
  String get nextcloudMerge => 'Ühenda sisu';

  @override
  String get nextcloudDeleteNote => 'Kustutada märge?';

  @override
  String get nextcloudWorkspaceReplaceUnavailable =>
      'Tööruumi asendamine pole Nextcloud Notesi jaoks saadaval. Asenda igas märkmes eraldi.';

  @override
  String get nextcloudSaveLocalCopy => 'Salvesta kohalik koopia…';

  @override
  String get nextcloudDisconnectWarning =>
      'Konto eemaldamine kustutab sellest seadmest puhverdatud märkmed ja ootel muudatused. Sünkrooni esmalt, et töö serveris säiliks.';

  @override
  String get nextcloudAttachmentRetryWarning =>
      'Kui eelmine üleslaadimine õnnestus, võib uus katse jätta serverisse kasutamata manuse.';

  @override
  String get nextcloudAttachmentReference => 'Manuse viide serveris';

  @override
  String get nextcloudAddAttachment => 'Lisa manus…';

  @override
  String get nextcloudDeleteAttachmentWarning =>
      'Manuse kustutamine muudab selle lingid märkmes kättesaamatuks. Säilitatud andmed saab taastada kohalikust ajaloost.';

  @override
  String get nextcloudChooseConflictingAttributes =>
      'Valige iga vastuolulise atribuudi väärtus.';

  @override
  String get nextcloudUseServerNote => 'Kasuta seda serverimärkust';

  @override
  String get nextcloudUseServerNoteExplanation =>
      'Seob mustandi valitud serverimärkusega ja sünkroonib seejärel säilitatud kohalikud muudatused. Päringu vastavus ei kinnita märkuse loojat.';

  @override
  String get nextcloudExactCandidate =>
      'Täpne päringu vaste; identiteet on kinnitamata.';

  @override
  String get nextcloudPossibleCandidate =>
      'Võimalik puhastatud päringu vaste; identiteet on kinnitamata.';

  @override
  String get nextcloudSelectCandidate => 'Vali ülevaatamiseks serverimärkus';

  @override
  String get nextcloudCreateSeparate => 'Loo eraldi märkus';

  @override
  String get nextcloudCreateSeparateWarning =>
      'Esimene päring võis serveris juba märkuse luua. See loob eraldi märkuse koos säilitatud kohaliku tööga. Võimalikke duplikaate ei kustutata.';

  @override
  String get wsSemanticFormats => 'Semantiline vormindus';

  @override
  String get wsUiControl => 'Kasutajaliidese juhtelement';

  @override
  String get wsFilePath => 'Fail / Tee';

  @override
  String get wsUiPath => 'Kasutajaliidese tee';

  @override
  String get wsDefinitionList => 'Definitsiooniloend';

  @override
  String get wsIncludeContent => 'Lisa korduskasutatav sisu';

  @override
  String get wsVariableReference => 'Muutuja viide';

  @override
  String get wsConvertList => 'Teisenda loend protseduuriks';

  @override
  String get wsElementProperties => 'Elemendi omadused';

  @override
  String get wsTopicProperties => 'Teema omadused';

  @override
  String get wsCollapsible => 'Ahendatav';

  @override
  String get wsPublishedState => 'Avaldatud algolek';

  @override
  String get wsExpanded => 'Laiendatud';

  @override
  String get wsCollapsed => 'Ahendatud';

  @override
  String get wsCollapsedTitle => 'Ahendatud pealkiri';

  @override
  String get wsTerm => 'Termin';

  @override
  String get wsListLayout => 'Loendi paigutus';

  @override
  String get wsSyncGroup => 'Sünkroonimisrühm';

  @override
  String get wsTabKey => 'Vahelehe võti';

  @override
  String get wsSwitcherLabel => 'Lüliti silt';

  @override
  String get wsNavigationElements => 'Navigeerimise elemendid';

  @override
  String get wsNavigationDepth => 'Navigeerimise sügavus';

  @override
  String get wsAddItem => 'Lisa element';

  @override
  String get wsStep => 'Samm';

  @override
  String get wsPropertyInvalid => 'Vigane omaduse väärtus';

  @override
  String get wsFilter => 'Sisufilter';

  @override
  String get wsIdentifier => 'Elemendi ID';

  @override
  String get wsTldr => 'Kokkuvõte (TLDR)';

  @override
  String get wsFullLayout => 'Täislaius';

  @override
  String get wsMediumLayout => 'Keskmine (1:2)';

  @override
  String get wsNarrowLayout => 'Kitsas terminiveerg';

  @override
  String get wsTitle => 'Pealkiri';

  @override
  String get wsSwitcherKey => 'Valikulüliti võti';

  @override
  String get nextcloudServerSettings => 'Serveri Notesi seaded';

  @override
  String get nextcloudNotesPath => 'Märkmete kausta tee';

  @override
  String get nextcloudFileSuffix => 'Uute märkmete faililaiend';

  @override
  String get nextcloudServerSettingsExplanation =>
      'Need Notesi seaded mõjutavad teisi kliente. Tee muutmine ei teisalda faile; laiendi muutmine ei nimeta olemasolevaid märkmeid ümber.';

  @override
  String get nextcloudSettingsSaved => 'Serveri seaded salvestatud';

  @override
  String get nextcloudSettingsNormalized =>
      'Salvestatud serveri normaliseeritud väärtustega';

  @override
  String get nextcloudPendingUpload => 'Manuse üleslaadimine ootel';

  @override
  String nextcloudServerCheck(String time) {
    return 'Viimane serverikontroll: $time';
  }

  @override
  String get nextcloudSettingsLoading => 'Serveri seadete laadimine';

  @override
  String get nextcloudSettingsSaving => 'Serveri seadete salvestamine';

  @override
  String get nextcloudPreviousLocalEdit => 'Eelmine kohalik muudatus';

  @override
  String get nextcloudUsePreviousEdit => 'Kasuta eelmist muudatust';

  @override
  String get quickOpen => 'Kiiravamine';

  @override
  String get notesAll => 'Kõik märkmed';

  @override
  String get notesUncategorized => 'Kategooriata';

  @override
  String get notesRecovery => 'Taastamine';

  @override
  String get notesRecentlyEdited => 'Hiljuti muudetud';

  @override
  String get notesOldestEdited => 'Vanim muutmine';

  @override
  String get notesTitleAscending => 'Pealkiri A–Z';

  @override
  String get notesTitleDescending => 'Pealkiri Z–A';

  @override
  String get notesMove => 'Teisalda kategooriasse';

  @override
  String get notesRemoveFavorite => 'Eemalda lemmik';

  @override
  String get notesOffline => 'Tee võrguta kättesaadavaks';

  @override
  String get notesOfflineRemove => 'Eemalda võrguta säilitamine';

  @override
  String get notesIndexing => 'Märkmete indekseerimine…';

  @override
  String get notesSearchHelp =>
      'Mõisted ühendatakse JA abil. Kasuta \"tsiteeritud fraase\", title: ja category:.';

  @override
  String get notesSourceLocation => 'Lähtekoht';

  @override
  String get notesRecoveryHelp =>
      'Ainult säilitatud kohalikud märkmed ja kohalik ajalugu. Serveri prügikast ja ajalugu pole saadaval.';

  @override
  String get notesImport => 'Impordi märkmed';

  @override
  String get notesExport => 'Ekspordi märkmed';

  @override
  String get notesImportDistinct => 'Impordi eraldi märkmena';

  @override
  String get notesAvailableOffline => 'Võrguta saadaval';

  @override
  String get notesIncomplete => 'Mittetäielik';

  @override
  String get notesSelected => 'Valitud märkmed';

  @override
  String get notesNoHistory =>
      'Säilitatud versioone pole. Ajalugu võib olla keelatud, aegunud või kustutatud.';

  @override
  String get notesTextAvailable => 'Tekst on kohalikult saadaval';

  @override
  String get notesLocalVersion => 'Kohalik tööversioon';

  @override
  String get notesAttachments => 'Manused';

  @override
  String get notesSkipped => 'Vahele jäetud';

  @override
  String get notesFailed => 'Ebaõnnestus';

  @override
  String get notesCompleted => 'Lõpetatud';

  @override
  String get notesImportNew => 'Alusta uut importimist';

  @override
  String get notesImportResume => 'Jätka katkestatud importimist';

  @override
  String get notesImportAlreadyImported => 'Selles toimingus juba imporditud';

  @override
  String get references => 'Viited';

  @override
  String get referenceIncoming => 'Sissetulevad';

  @override
  String get referenceOutgoing => 'Väljaminevad';

  @override
  String get referenceChooseTarget => 'Vali lingi siht';

  @override
  String get referenceWholeDocument => 'Kogu dokument';

  @override
  String get referenceSourceLocation => 'Allika asukoht';

  @override
  String get referenceTargetLocation => 'Sihtkoha asukoht';

  @override
  String get referenceResolved => 'Lahendatud';

  @override
  String get referenceMissing => 'Puudub';

  @override
  String get referenceAmbiguous => 'Mitmetähenduslik';

  @override
  String get referenceUnavailable => 'Selles kontekstis pole saadaval';

  @override
  String get referenceUnsupported => 'Pole toetatud';

  @override
  String get referenceNoPortableId =>
      'Sellel sihtkohal pole kinnitatud teisaldatavat märkme URL-i.';

  @override
  String get wsIncludeLines => 'Kaasa read';

  @override
  String get wsIncludeSymbol => 'Kaasa sümbol';

  @override
  String get wsEmphasizeLines => 'Tõsta kuvatud read esile';

  @override
  String get wsPropertiesReadOnly =>
      'Selles vaates on omadused kirjutuskaitstud.';

  @override
  String get wsPropertiesProtected => 'Element on kaitstud. Muuda lähtekoodi.';

  @override
  String get wsPropertiesConflict =>
      'Dokument või element muutus. Taasta mustand ja vali uuesti.';

  @override
  String get wsPropertiesUnresolved => 'Viidet ei saa praegu lahendada.';

  @override
  String get wsUseDefault => 'Kasuta vaikeväärtust';

  @override
  String get wsPropertiesSelection => 'Vali üks element.';

  @override
  String get wsImageDisplay => 'Pildi kuvamine';

  @override
  String get wsImageThumbnail => 'Klõpsatav pisipilt';

  @override
  String get wsEnabled => 'Lubatud';

  @override
  String get wsDisabled => 'Keelatud';

  @override
  String get wsWidth => 'Laius';

  @override
  String get wsHeight => 'Kõrgus';

  @override
  String get wsPropertiesInactive =>
      'Omadus toimib ainult avaldatud ahendamise korral.';

  @override
  String get wsNavigationAll => 'Kõik pealkirjaga elemendid';

  @override
  String get wsNavigationNone => 'Navigeerimine puudub';

  @override
  String get wsNavigationCustom => 'Kohandatud navigeerimine';

  @override
  String get wsTitleOverride => 'Pealkirja ülekirjutus';

  @override
  String get wsCompactLayout => 'Kompaktne';

  @override
  String get wsWideLayout => 'Lai';

  @override
  String get wsCodeSourceConflict =>
      'Enne src määramist teisalda või eemalda sellesse plokki kirjutatud kood. Writerside ei luba lähteviitega mittetühja koodiplokki.';

  @override
  String get wsInherited => 'Päri loendilt';

  @override
  String get wsExternalImageSize =>
      'Writerside ei määra väliste piltide mõõtmeid usaldusväärselt. Olemasolevaid mõõtmeid saab vaadata ja eemaldada.';

  @override
  String get wsPropertiesNotSerialized =>
      'Muudatust ei rakendatud lähtetekstile. Mustand on alles.';

  @override
  String get wsListItem => 'Loendiüksus';

  @override
  String get wsSourceFile => 'Lähtefail';

  @override
  String get wsLinkTarget => 'Lingi siht';

  @override
  String get wsPreviewImage => 'Eelvaatepilt';

  @override
  String get wsIncludedElement => 'Kaasatud element';

  @override
  String get wsHelpModule => 'Abimoodul';

  @override
  String get wsActionId => 'Toimingu ID';

  @override
  String get wsKeymapHelpInstance => 'Klahvikaardi abieksemplar';

  @override
  String get wsShowInSource => 'Näita lähtekoodis';

  @override
  String get wsOriginElement => 'Elemendi ülekirjutus';

  @override
  String get wsOriginAncestor => 'Ülemelement';

  @override
  String get wsOriginModule => 'Mooduli vaikeväärtus';

  @override
  String get wsOriginBuiltIn => 'Sisseehitatud vaikeväärtus';

  @override
  String get wsOriginUnresolved => 'Lahendamata';

  @override
  String wsEffectiveProperty(String value, String origin) {
    return 'Tegelik: $value — $origin';
  }

  @override
  String get wsElementSelector => 'Element';

  @override
  String wsGeneratedAnchorValue(String anchor) {
    return 'Genereeritud: $anchor';
  }

  @override
  String wsDefaultProperty(String value) {
    return 'Vaikimisi: $value';
  }

  @override
  String wsDefaultPropertyOrigin(String value, String origin) {
    return 'Vaikimisi: $value · $origin';
  }

  @override
  String wsResolvedProperty(String value) {
    return 'Lahendatud: $value';
  }

  @override
  String get wsPropertyUnresolved => 'Lahendamata';

  @override
  String get wsModule => 'Moodul';

  @override
  String get wsParent => 'Ülemelement';

  @override
  String get wsListType => 'Loendi tüüp';

  @override
  String get wsStartingNumber => 'Algusnumber';

  @override
  String get wsListSorting => 'Sortimine';

  @override
  String get wsLetteredList => 'Tähtedega loend';

  @override
  String get wsCheckboxList => 'Märkeruutudega loend';

  @override
  String get wsMarkerlessList => 'Markeriteta loend';

  @override
  String get wsAscending => 'Kasvav';

  @override
  String get wsDescending => 'Kahanev';

  @override
  String get wsNoSorting => 'Sortimata';

  @override
  String get wsAsWritten => 'Nagu kirjutatud';

  @override
  String get wsSentenceCase => 'Lause tähesuurus';

  @override
  String get wsTitleCase => 'Pealkirja tähesuurus';

  @override
  String get wsLowerCase => 'Väiketähed';

  @override
  String get wsUpperCase => 'Suurtähed';

  @override
  String get wsNativeMarkers => 'Markdowni markerid';

  @override
  String wsListMarkerStart(String number) {
    return 'Algusmarker: $number';
  }

  @override
  String wsListLevel(String level) {
    return 'Tase $level';
  }

  @override
  String get wsModuleCapsIgnored =>
      'Fikseeritud koostaja eirab mooduli <caps>-reegleid. Kasuta kohalikku caps-atribuuti või default-property sätet.';

  @override
  String get wsInsertElements => 'Lisa elemendid';

  @override
  String get wsAdmonitionsAndQuotes => 'Märkused ja tsitaadid';

  @override
  String get wsSemanticText => 'Semantiline tekst';

  @override
  String get wsPropertiesUnavailable =>
      'Vaadeldav element pole saadaval. Jätkamiseks vali element.';

  @override
  String get searchDocumentsCategory => 'Dokumendid';

  @override
  String get searchTopicsCategory => 'Teemad';

  @override
  String get searchCurrentDocument => 'Praegune dokument';

  @override
  String get searchCurrentWorkspace => 'Praegune tööruum';

  @override
  String get browseNotes => 'Sirvi Nextcloudi märkmeid';

  @override
  String get searchActionsCommand => 'Otsi toiminguid';

  @override
  String get searchDocumentsCommand => 'Otsi dokumente';

  @override
  String get searchTopicsCommand => 'Otsi teemasid';

  @override
  String get searchRecentCommand => 'Otsi hiljutisi';

  @override
  String get searchResourceUnavailable => 'See ressurss pole saadaval.';

  @override
  String get notesSync => 'Sünkrooni märkmed';

  @override
  String get searchInWorkspace => 'Otsi tööalast';

  @override
  String get searchCategory => 'Otsingu kategooria';

  @override
  String get clearHistorySearchScope => 'Otsi dokumentide ajaloost';

  @override
  String get searchInDocument => 'Otsi dokumendist';

  @override
  String get searchDocumentHint => 'Otsi sellest dokumendist…';

  @override
  String get searchWorkspaceHint => 'Otsi sellest tööruumist…';

  @override
  String get searchOutlineHint => 'Otsi pealkirju…';

  @override
  String get searchHistoryHint => 'Otsi kohalikust ajaloost…';

  @override
  String get searchEnterText => 'Sisesta otsitav tekst';

  @override
  String get searchAccountUnavailable => 'Konto pole saadaval';

  @override
  String get searchDocumentsHint => 'Otsi dokumente…';

  @override
  String get searchTopicsHint => 'Otsi teemasid…';

  @override
  String get searchRecentHint => 'Otsi hiljutisi…';

  @override
  String get searchActionsHint => 'Otsi toiminguid…';

  @override
  String get searchRequiresNotesWorkspace => 'Vajab märkmete tööruumi';

  @override
  String get searchSidebarLabel => 'Otsi:';

  @override
  String get searchDocumentTextCategory => 'Dokumendi tekst';

  @override
  String get searchWorkspaceTextCategory => 'Tööala tekst';

  @override
  String get searchHeadingsCategory => 'Pealkirjad';

  @override
  String get shortcutUnassigned => 'Määramata';

  @override
  String get shortcutPressKeys => 'Vajuta klahvikombinatsiooni…';

  @override
  String get shortcutRecord => 'Salvesta kiirklahv';

  @override
  String get shortcutRestoreAll => 'Taasta kõik vaikeväärtused';

  @override
  String get shortcutRestoreAllQuestion =>
      'Kas taastada kõigi toimingute vaikekiirklahvid? Kohandatud määrangud eemaldatakse.';

  @override
  String get settingsSaveFailed =>
      'Seadeid ei õnnestunud salvestada. Proovi uuesti, et muudatused säiliksid pärast taaskäivitamist.';

  @override
  String get shortcutSaveFailed =>
      'Kiirklahvid on aktiivsed, kuid neid ei saanud salvestada. Proovi uuesti, et säilitada need pärast taaskäivitamist.';

  @override
  String get shortcutRetry => 'Proovi salvestamist uuesti';

  @override
  String get shortcutChanged =>
      'Määrangud on muutunud. Vaata praegused kiirklahvid üle ja proovi uuesti.';

  @override
  String get shortcutInvalid =>
      'Seda kombinatsiooni ei saa selles kontekstis määrata.';

  @override
  String get shortcutSystemWarning =>
      'Töölaud võib seda kombinatsiooni kasutada. BusyMark ei saa süsteemi kiirklahve alistada.';

  @override
  String get shortcutConflicts =>
      'See kiirklahv kattub järgmiste toimingutega:';

  @override
  String get shortcutRemove => 'Eemalda määrang';

  @override
  String get shortcutRestoreDefault => 'Taasta vaikeväärtus';

  @override
  String get shortcutAssign => 'Määra';

  @override
  String get shortcutReassign => 'Määra ümber';

  @override
  String get shortcutContextApplication => 'Rakendus';

  @override
  String get shortcutContextDocument => 'Dokumendivaated';

  @override
  String get shortcutContextEditor => 'Redaktor ja lähtekood';

  @override
  String get shortcutContextWritersideSource => 'Writerside’i lähtekood';

  @override
  String get shortcutContextWorkspace => 'Tööala navigeerimine';

  @override
  String get shortcutContextTree => 'Külgriba puud';

  @override
  String get searchHeadingsCommand => 'Otsi pealkirju';

  @override
  String get shortcutFixed => 'Redaktori hallatav; pole seadistatav.';

  @override
  String get shortcutDefaultConflict =>
      'Vaikimisi otsetee on vastuolus kohandatud määranguga.';

  @override
  String get shortcutCurrentBinding => 'Praegune otsetee';

  @override
  String get shortcutProposedBinding => 'Pakutud otsetee';

  @override
  String get notesActions => 'Märkmete toimingud';

  @override
  String get noteActions => 'Märkme toimingud';

  @override
  String get noteProperties => 'Märkme omadused';

  @override
  String get notesExportAll => 'Ekspordi märkmed · Kõik märkmed…';

  @override
  String get notesExportCategory => 'Ekspordi märkmed · Kategooria…';

  @override
  String get notesOfflineAll => 'Tee võrguta kättesaadavaks · Kõik märkmed';

  @override
  String get notesOfflineCategory => 'Tee võrguta kättesaadavaks · Kategooria';

  @override
  String get notesOfflineRemoveAll =>
      'Eemalda võrguta säilitamine · Kõik märkmed';

  @override
  String get notesOfflineRemoveCategory =>
      'Eemalda võrguta säilitamine · Kategooria';

  @override
  String get notesOfflinePause => 'Peata allalaadimised';

  @override
  String get notesOfflineResume => 'Jätka allalaadimisi';

  @override
  String get notesOfflineKeep => 'Tee võrguta kättesaadavaks';

  @override
  String get notesOfflineRetentionHelp =>
      'Selle nõude eemaldamine jätab vahemälu alles. Kategooria või konto nõue võib märget endiselt säilitada.';

  @override
  String get notesOfflineBroader =>
      'Seda märget säilitatakse ka kategooria või konto nõude tõttu.';

  @override
  String get notesOfflineExternal =>
      'Väline meedia vajab ühendust. BusyMark säilitab märkmete teksti ja toetatud Notesi manused.';

  @override
  String get notesEmptyAll => 'Märkmeid veel pole. Alustamiseks loo märge.';

  @override
  String get notesEmptyFavorites => 'Lemmikmärkmeid pole.';

  @override
  String get notesEmptyCategory => 'Selles kategoorias pole märkmeid.';

  @override
  String get notesEmptyUncategorized => 'Kategooriata märkmeid pole.';

  @override
  String get notesEmptyRecovery => 'Taastamiseks säilitatud märkmeid pole.';

  @override
  String get notesLoadFailed => 'Nextcloud Notes · Ebaõnnestus. Proovi uuesti';

  @override
  String get notesOperationFailed =>
      'Toiming ei lõppenud. Mustand on alles. Kontrolli salvestamist ja konflikte ning proovi uuesti.';

  @override
  String get notesInspectionFailed => 'Manused · Ebaõnnestus. Proovi uuesti';

  @override
  String get notesStartingConnection => 'Nextcloudi ühenduse alustamine…';

  @override
  String get notesVerifyingConnection => 'Märkmete ligipääsu kontrollimine…';

  @override
  String get notesCancellingConnection =>
      'Sisselogimise tühistamine ja puhastamine…';

  @override
  String get notesRemovingConnection => 'Kohaliku konto eemaldamine…';

  @override
  String get notesRemovedWarning =>
      'Kohalik Nextcloudi konto eemaldati. Rakenduse parooli tühistamist ei kinnitatud. Eemalda BusyMarki parool Nextcloudi turvaseadetest.';

  @override
  String get notesBuffersNotSaved =>
      'Kõiki avatud märkmeid ei saanud kohalikult salvestada. Kontrolli tööruumis salvestamist, konflikte või normaliseerimist. Kohalikud muudatused võivad veel vajada Nextcloudiga sünkroonimist.';

  @override
  String get notesSettingsLeave =>
      'Kas salvestada Nextcloudi seadete muudatused enne lahkumist?';

  @override
  String get notesSettingsLeaveHelp =>
      'Serveri Notesi seaded · Salvestamata muudatused';

  @override
  String get notesSettingsReload => 'Laadi serveri seaded uuesti…';

  @override
  String get notesSettingsReloadHelp =>
      'Uuesti laadimine asendab mustandi Nextcloudi praeguste seadetega. Kas loobuda mustandist ja laadida uuesti?';

  @override
  String get notesSettingsRefreshFailed =>
      'Nextcloud kinnitas seaded, kuid märkmete värskendamine ebaõnnestus. Kuvatakse serveri kinnitatud väärtused. Proovi märkmete värskendamist uuesti.';

  @override
  String get notesUnavailable =>
      'Ühenduseta · Tekst on kohalikult saadaval · Salvestatud kohalikult · sünkroonimine ootel';

  @override
  String get notesStorageFull =>
      'Nextcloudi salvestusruum on täis. Vabasta serveris ruumi ja proovi uuesti.';

  @override
  String get notesRejected =>
      'Nextcloud lükkas muudatuse tagasi. Kontrolli märget ja salvesta enne uut katset kohalik koopia.';

  @override
  String get notesThrottled =>
      'Nextcloud palus oodata. Sünkroonimine jätkub pärast ooteaja lõppu.';

  @override
  String get notesRecoveryRequired => 'Konfliktid · Võrdle';

  @override
  String get notesScanning => 'Failide uurimine…';

  @override
  String get notesCancelling => 'Tühistamine… Praeguse toimingu lõpu ootamine.';

  @override
  String get notesCancelled => 'Tühistatud';

  @override
  String get notesPartial => 'Osaliselt lõpetatud';

  @override
  String get notesTransferFailed => 'Ebaõnnestus. Proovi uuesti';

  @override
  String get notesImportPartialHelp =>
      'Varasemad üksused võivad olla juba kohalikult salvestatud. Jätka sama importi, et vältida duplikaate.';

  @override
  String get notesNotStarted => 'Alustamata';

  @override
  String get notesCreated => 'Loodud';

  @override
  String get notesRemoteDeleteUnavailable =>
      'Serveri aadress · Pole toetatud · Kustuta · Manused';

  @override
  String get notesCurrentText => 'Praegu säilitatud tekst';

  @override
  String get notesRecovering => 'Taastamine uue märkmena…';

  @override
  String get notesReadOnlyHelp =>
      'Kirjutuskaitstud · Lemmikud · Salvesta kohalik koopia…';

  @override
  String get notesSort => 'Sordi märkmeid';

  @override
  String get notesPathRelative =>
      'Märkmete kaustatee on suhteline sinu Nextcloudi salvestusruumi suhtes.';

  @override
  String get notesSettingsStale =>
      'Seaded muutusid Nextcloudis. Laadi serveri väärtused uuesti ja vaata üle enne mustandi asendamist.';

  @override
  String get notesDownloadsPaused => 'Allalaadimised peatatud';

  @override
  String get notesExportNotPublished => 'Eksporti ei avaldatud.';

  @override
  String get notesKeyringUnavailable =>
      'Ava töölaua võtmehoidla ja proovi uuesti.';

  @override
  String get notesConnectFailed =>
      'Nextcloudi märkmetega ei saanud ühendust. Kontrolli serveri aadressi ja proovi uuesti.';

  @override
  String get notesAccountMismatch =>
      'Logi sisse samale Nextcloudi kontole. Teise konto ühendamiseks eemalda esmalt see konto.';

  @override
  String get notesLocalRemovalFailed =>
      'Kohaliku konto puhastamine ebaõnnestus. Konto on alles, et saaksid eemaldamist korrata.';

  @override
  String get notesTransferring => 'Märkmete teisaldamine…';

  @override
  String get notesTechnicalDetails => 'Tehnilised üksikasjad';

  @override
  String get notesPauseRequirement => 'Peata võrguühenduseta säilitamise nõue';

  @override
  String get notesResumeRequirement =>
      'Jätka võrguühenduseta säilitamise nõuet';

  @override
  String get gitReturnToDocument => 'Tagasi dokumendi juurde';

  @override
  String gitSnapshotLabel(String revision, String path) {
    return 'Kirjutuskaitstud hetktõmmis · $revision · $path';
  }

  @override
  String get gitNonUtf8FilenameMessage =>
      'Failinimi sisaldab baite, mis pole UTF-8. Giti ülevaatus ja indekseerimine on endiselt saadaval; dokumendiredaktor vajab UTF-8-failinime.';

  @override
  String get gitUiMergeInProgress => 'Käimasolev ühendamine';

  @override
  String get gitUiRebaseInProgress => 'Käimasolev baas';

  @override
  String get gitUiCherryPickInProgress => 'Kirsiork on käimas';

  @override
  String get gitUiRevertInProgress => 'Reverteerimine';

  @override
  String get gitUiPatchApplicationInProgress => 'Käimasolev taotlus';

  @override
  String get gitUiSquashMergeResultAwaitingCommit =>
      'Squash ühendamise tulemus ootab kohustuse';

  @override
  String get gitUiUnresolvedIndexConflicts => 'Lahendamata indeksikonfliktid';

  @override
  String get gitUiUnresolvedConflicts => ' · lahendamata konfliktid';

  @override
  String get gitUiReviewOperation => 'Läbivaatamistoiming';

  @override
  String get gitUiRefresh => 'Värskenda';

  @override
  String get gitUiCreateNamedStash => 'Loo nimeline peidupaik';

  @override
  String get gitUiCreateStash => 'Peida muudatused…';

  @override
  String get gitUiNoStashes => 'Ei mingeid peidikuid.';

  @override
  String get gitUiSelectAStashToInspectItsChanges =>
      'Valige varu, et kontrollida selle muudatusi';

  @override
  String get gitUiStashedUntrackedFiles => 'Jälitamata failid';

  @override
  String get gitUiInspectStashedUntrackedFiles =>
      'Kontrolli peidetud jälgimata faile...';

  @override
  String get gitUiReinstateTheStashSStagedIndexStateWhenApplying =>
      'Reinstate the stash\'s lavastatud/index state when application';

  @override
  String get gitUiApplyAndRetain => 'Rakendada ja säilitada';

  @override
  String get gitUiPop => 'Paps...';

  @override
  String get gitUiCreateBranch => 'Loo haru…';

  @override
  String get gitUiDropStash => 'Kustuta peidetud muudatused…';

  @override
  String get gitUiBranchFromStash => 'Loo haru peidetud muudatustest';

  @override
  String get gitUiCreateSwitchToABranchAtTheStashSOriginal =>
      'Loo / switch filiaali juures stash\'s esialgse baasi, seejärel rakendada seda. Originaal stash on säilitada selge hilisema kustutamise.';

  @override
  String gitUiArg0ThisStash(String arg0) {
    return '$arg0 see peidupaik?';
  }

  @override
  String get gitUiTheOriginalStashIsRetainedIfApplyingConflicts =>
      'Konfliktide rakendamisel säilitatakse algne peidupaik.';

  @override
  String get gitUiDeletesThisStashEntryItsChangesAreNotApplied =>
      'Kustutab kirje. Selle muudatusi ei rakendata.';

  @override
  String get gitUiResolveTheUnmergedFilesGitHasNoStashContinueOr =>
      'Lahenda ühendamata failid. Gitil pole peidetud muudatuste jätkamis- ega katkestamiskäsku; algne peidetud muudatuste kirje säilib.';

  @override
  String get gitUiStashNameMessage => 'Varraste nimi/sõnum';

  @override
  String get gitUiStashContentAndResultingIndex =>
      'Lihvisisaldus ja sellest tulenev indeks';

  @override
  String get gitUiStashTrackedWorkingAndStagedChanges =>
      'Stash jälgis tööd ja lavastatud muutusi';

  @override
  String get gitUiStashChangesLeaveStagedChangesInPlaceKeepIndex =>
      'Peida muudatused, säilita indeksi sisu paigal (--keep-index)';

  @override
  String get gitUiStashOnlyStagedChangesStaged =>
      'Peida ainult indeksi muudatused (--staged)';

  @override
  String get gitUiIncludeUntrackedFiles => 'Jälitamata failide kaasamine';

  @override
  String get gitUiAllEligiblePathsInThisRepository =>
      'Kõik selles hoidlas asuvad sobivad teed';

  @override
  String get gitUiNoEligibleChangesForTheseStashOptions =>
      'Nende varude valikute puhul ei ole võimalik muudatusi teha.';

  @override
  String get gitUiSelectAtLeastOneEligiblePath =>
      'Valige vähemalt üks sobiv tee.';

  @override
  String get gitUiCreateStash2 => 'Peida muudatused';

  @override
  String get gitUiCreateWorktree => 'Loo tööpuu...';

  @override
  String get gitUiCreateACommitBeforeCreatingAWorktreeAtHEAD =>
      'Loo sissekanne enne tööpuu loomist HEAD-i juurde.';

  @override
  String get gitUiDetachedHEAD => 'Lahutatud HEAD';

  @override
  String get gitUiCurrent => 'Aktiivne ·';

  @override
  String get gitUiLocked => 'Lukustatud ·';

  @override
  String get gitUiOpenInBusyStack => 'Avamine hõivatud olekus ·';

  @override
  String get gitUiStatusNotInspected => 'Kontrollimata olek';

  @override
  String get gitUiDirty => 'Räpane';

  @override
  String get gitUiClean => 'Muudatusi pole';

  @override
  String get gitUiOpenWorkingFolder => 'Töökataloogi avamine';

  @override
  String get gitUiMoveWorktree => 'Liiguta tööpuud...';

  @override
  String get gitUiUnlock => 'Ava lukk';

  @override
  String get gitUiLock => 'Lukusta';

  @override
  String get gitUiRemoveCleanWorktree => 'Eemalda puhas tööpuu...';

  @override
  String get gitUiReviewRemovalIncludingLocalChanges =>
      'Vaata väljajätmist, kaasa arvatud kohalikke muudatusi...';

  @override
  String get gitUiNewWorktreeFolderName => 'Uus tööpuu kataloogi nimi';

  @override
  String get gitUiNewWorktreeBranch => 'Uus tööpuu oks';

  @override
  String gitUiCreateArg0Arg1WithANewLocalBranchAtArg2(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'Loo $arg0/$arg1 uue kohaliku haruga aadressil $arg2 ($arg3).';
  }

  @override
  String get gitUiDestinationFolderName => 'Sihtkataloogi nimi';

  @override
  String get gitUiRemoveWorktree => 'Kas eemaldada tööpuu?';

  @override
  String
  get gitUiExplicitlyDiscardAllLocalTrackedUntrackedChangesInThisWorktree =>
      'Lukustatud/kasutuses olevad tööpuud jäävad kaitstuks.';

  @override
  String get gitUiGitRefusesRemovalIfThereAreLocalChangesUntrackedFiles =>
      'Git keeldub eemaldamisest, kui on toimunud kohalikud muudatused, jälgimata failid või lukk.';

  @override
  String get gitUiDiscardLocalWorktreeContentsAndRemove =>
      'Kõrvalda kohalik tööpuu sisu ja eemalda';

  @override
  String get gitUiRemoveCleanWorktree2 => 'Eemalda puhas tööpuu';

  @override
  String
  get gitUiExplicitlyRecurseIntoNestedSubmodulesForUpdatesSynchronization =>
      'Selgelt rekurseeruda pesastatud alammoodulid uuendused / sünkroniseerimine';

  @override
  String get gitUiNoRecordedSubmodules => 'Salvestatud alammoodulid puuduvad';

  @override
  String get gitUiNotInitialized => 'ei ole lähtestatud';

  @override
  String gitUiParentGitlinkArg0CheckedOutArg1(String arg0, String arg1) {
    return 'Parent gitlink: $arg0 Tutvutud: $arg1\n';
  }

  @override
  String get gitUiDirtyNestedRepository => 'Räpane pesahoidla';

  @override
  String get gitUiCleanNestedRepository => 'Pesahoidla puhastamine';

  @override
  String get gitUiNestedStatusUnavailable => 'Nested status puudub';

  @override
  String get gitUiEnterNestedRepository => 'Sisesta pesahoidla';

  @override
  String get gitUiInitializeConfiguration => 'Seadistamine';

  @override
  String get gitUiUpdateToParentSRecordedCommit =>
      'Uuenda registreeritud lapsevanematele...';

  @override
  String get gitUiFollowConfiguredRemoteBranch =>
      'Järgi seadistatud võrguharu...';

  @override
  String get gitUiSynchronizeConfiguredURLs =>
      'Konfigureeritud URL- ide sünkroniseerimine...';

  @override
  String get gitUiStageCurrentSubmodulePointerInParent =>
      'Aktiivse alamooduli etapi osuti vanemas';

  @override
  String get gitUiParentAndSubmoduleCommitsPushesAndDirtyStateRemainSeparate =>
      'Vanem ja alamoodul kohustub, surub, ja määrdunud olekut jääda eraldi. Sirvimine ei initsialiseeri ega uuenda neid.';

  @override
  String gitUiFetchAndCheckOutTheConfiguredRemoteBranchSCommit(String arg0) {
    return 'Tõmba ja kontrolli, kuidas määratud kaugharud toimivad. See erineb registreeritud gitlinkidest. Rekursiivne: $arg0.';
  }

  @override
  String gitUiInitializeAsNeededAndCheckOutExactlyArg0RecursiveArg1(
    String arg0,
    String arg1,
  ) {
    return 'Initsialiseerida vastavalt vajadusele ja kontrollida täpselt $arg0. Rekursiivne: $arg1.';
  }

  @override
  String gitUiApplyTheReviewedSubmoduleConfigurationOperationRecursiveArg0(
    String arg0,
  ) {
    return 'Rakendab muudetud alammooduli seadistuse toimingut. Rekursiivne: $arg0.';
  }

  @override
  String get gitUiApplySubmoduleOperation => 'Alammooduli rakendamine';

  @override
  String get gitUiInspectARecordedRevisionOrCreateARecoveryBranchReflog =>
      'Kontrollige salvestatud versiooni või luua taastamise filiaal. Reflog ei taasta suvalise salvestamata või kontrollimata sisu.';

  @override
  String get gitUiSelectAReflogEntry => 'Vali reflog kirje';

  @override
  String get gitUiPreviousPage => 'Eelmine lehekülg';

  @override
  String get gitUiNextPage => 'Järgmine lehekülg';

  @override
  String get gitUiRecoveryBranchName => 'Recovery Filiaali nimi';

  @override
  String gitUiCreatesABranchAtArg0WorkingFilesAndTheCurrent(String arg0) {
    return 'Loob haru $arg0; tööfailid ja praegune haru on muutumatud.';
  }

  @override
  String get gitUiCreateRecoveryBranch => 'Loo taastav haru...';

  @override
  String get gitUiReadOnlyRecoverySnapshot => 'Loe ainult taastumispilt';

  @override
  String get gitUiInspectSnapshot => 'Kontrolli pilti...';

  @override
  String get gitUiReviewReset => 'Vaata lähtestamine üle…';

  @override
  String gitUiPageArg0(String arg0) {
    return 'Lehekülg $arg0';
  }

  @override
  String get gitUiAGitTextHistoryMustOwnItsEditableField =>
      'Git teksti ajalugu peab omama oma redigeeritav väli.';

  @override
  String get gitUiEditHEADIndexWorkingTree => 'Muuda HEAD | Indeks | Tööpuu…';

  @override
  String
  get gitUiTheReviewedIndexOrWorkingContentChangedRefreshThisComparison =>
      'Läbivaadatud indeks või töösisu muutus. Värskenda seda võrdlust enne lavastamist.';

  @override
  String get gitUiRefreshComparison => 'Värskenda võrdlust';

  @override
  String get gitUiPreviousChangedFile => 'Eelmine muudetud fail';

  @override
  String get gitUiNextChangedFile => 'Järgmine muudetud fail';

  @override
  String get gitUiPreviousDifference => 'Eelmine erinevus';

  @override
  String get gitUiNextDifference => 'Järgmine erinevus';

  @override
  String get gitUiComparisonMode => 'Võrdlusrežiim';

  @override
  String get gitUiSideBySide => 'Külg külje kõrval';

  @override
  String get gitUiUnified => 'Ühtlustunud';

  @override
  String get gitUiDiffDisplayOptions => 'Erinevuse näitamise valikud';

  @override
  String get gitUiWrap => 'Mälu';

  @override
  String get gitUiWords => 'Sõnad';

  @override
  String get gitUiCollapseContext => 'Ahenda kontekst';

  @override
  String get gitUiIgnoreWhitespace => 'Tühikute eiramine';

  @override
  String get gitUiSearchComparison => 'Otsingu võrdlus';

  @override
  String get gitUiSearch => 'Otsi';

  @override
  String get gitUiCloseSearch => 'Sulge otsing';

  @override
  String get gitUiStagingActions => 'Indeksi toimingud';

  @override
  String get gitUiStagingActions2 => 'Indeksi toimingud…';

  @override
  String get gitUiUnstageSelectedChangedLines =>
      'Eemalda valitud muudetud read indeksist';

  @override
  String get gitUiStageSelectedChangedLines =>
      'Lisa valitud muudetud read indeksisse';

  @override
  String get gitUiUnstageWholeFile => 'Eemalda kogu fail indeksist';

  @override
  String get gitUiStageWholeFile => 'Lisa kogu fail indeksisse';

  @override
  String gitUiArg0WhitespaceOnlyChangedLinesHiddenShowExactChanges(
    String arg0,
  ) {
    return '$arg0 ainult tühimärkidega muudetud read peidetud · Täpsete muudatuste näitamine';
  }

  @override
  String gitUiArg0ChangedLinesSelectedDisplaySettingsNeverAlterTheStaged(
    String arg0,
  ) {
    return 'Valitud on $arg0 muudetud rida.';
  }

  @override
  String get gitUiReadOnlyComparisonCopyTextOrAdjustDisplaySettings =>
      'Kirjutuskaitstud võrdlus · Kopeeri teksti või muuda kuvaseadeid.';

  @override
  String get gitUiNoFinalNewline => ' · lõplik uus rida puudub';

  @override
  String gitUiArg0Arg1Arg2BytesArg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0 · $arg1 · $arg2 baites$arg3';
  }

  @override
  String get gitUiTextComparisonIsUnavailableForTheseContents =>
      'Teksti võrdlus ei ole nende sisude puhul kättesaadav.';

  @override
  String get gitUiThisComparisonExceedsTheBoundedTextReviewLimitTheContents =>
      'See võrdlus ületab teksti piiratud läbivaatamise piiri. Sisu ei ole tunnistatud identseks.';

  @override
  String get gitUiTheComparedContentsAreIdentical =>
      'Võrdluse sisu on identne.';

  @override
  String get gitUiUnstage => 'Lavastamata';

  @override
  String get gitUiStage => 'Etapp';

  @override
  String gitUiArg0ChangedLine(String arg0) {
    return '$arg0 muudetud rida';
  }

  @override
  String get gitUiContext => 'Kontekst';

  @override
  String get gitUiExpandUnchangedContext => 'Laienda muutmata konteksti';

  @override
  String get gitUiUnstageThisHunk => 'Eemalda see plokk indeksist';

  @override
  String get gitUiStageThisHunk => 'Lisa see plokk indeksisse';

  @override
  String gitUiEditStagedContentArg0(String arg0) {
    return 'Muuda etapi sisu · $arg0';
  }

  @override
  String get gitUiWritingReviewedIndexResult =>
      'Läbivaadatud indeksi tulemuse kirjutamine';

  @override
  String get gitUiHead => 'HEAD';

  @override
  String get gitUiIndex => 'Indeks';

  @override
  String get gitUiWorkingTree => 'Tööpuu';

  @override
  String gitUiHeadArg0(String arg0) {
    return 'HEAD · $arg0';
  }

  @override
  String get gitUiIndexEditableUTF8Blob => 'Indeks · redigeeritav UTF-8 blob';

  @override
  String get gitUiUndo => 'Võta tagasi';

  @override
  String get gitUiRedo => 'Tee uuesti';

  @override
  String get gitUiReloadIndexReview => 'Uuesti laadida indeksi ülevaade?';

  @override
  String get gitUiReloadTheCurrentHEADIndexAndWorkingVersionsThisReplaces =>
      'Laadi praegused HEAD-i, indeksi ja tööversioonid uuesti. See asendab indeksiredaktori salvestamata mustandi.';

  @override
  String get gitUiReplaceDraftAndReload => 'Asenda mustand ja laadi uuesti';

  @override
  String get gitUiReloadVersions => 'Laadi versioonid uuesti...';

  @override
  String get gitUiWriteEditedResultToThisIndexEntry =>
      'Redigeeritud tulemuse kirjutamine sellesse indeksikirjesse';

  @override
  String get gitUiWorkingFilesRemainOnDiskReviewTheEditedIndexBefore =>
      'Tööfailid jäävad kettale. Enne rakendamist vaata redigeeritud indeks üle.';

  @override
  String get gitUiReviewIndexTextFormatChanges =>
      'Indeksi tekstivormingu muutmine';

  @override
  String gitUiUpdateOnlyTheReviewedIndexEntryForArg0Arg1(
    String arg0,
    String arg1,
  ) {
    return 'Uuenda ainult $arg0 läbivaadatud indeksikirjet. $arg1';
  }

  @override
  String get gitUiWriteReviewedIndexResult =>
      'Kirjuta läbi vaadatud indeksi tulemus';

  @override
  String get gitUiTheEditedResultChangedDuringFormatReviewReviewItAgain =>
      'Redigeeritud tulemus muutus vormingu läbivaatamise ajal. Vaata uuesti üle.';

  @override
  String get gitUiSynchronizeScrolling => 'Ürituse sünkroniseerimine';

  @override
  String get gitUiReadOnlyRevisionContent =>
      'Ainult lugemiseks mõeldud versiooni sisu';

  @override
  String get gitUiEditableIndexContent => 'Redigeeritava indeksi sisu';

  @override
  String get gitUiTheRequestedRevisionIsOutsideTheCurrentFiltersResetFilters =>
      'Soovitud versioon on väljaspool aktiivseid filtreid. Selle avamiseks lähtesta filtrid.';

  @override
  String get gitUiFilterLog => 'Filtri logi';

  @override
  String get gitUiFilters => 'Filtrid...';

  @override
  String gitUiFiltersCount(String count) {
    return 'Filtrid ($count)...';
  }

  @override
  String get gitUiMessage => 'Sõnum…';

  @override
  String get gitUiAuthor => 'Autor…';

  @override
  String get gitUiPath => 'Asukoht...';

  @override
  String get gitUiDate => 'Kuupäev…';

  @override
  String get gitUiMessageFilter => 'Kirjafilter';

  @override
  String get gitUiAuthorFilter => 'Autorifilter';

  @override
  String get gitUiPathFilter => 'Teefilter';

  @override
  String get gitUiMessage2 => 'Sõnum';

  @override
  String get gitUiAuthor2 => 'Autor';

  @override
  String get gitUiPath2 => 'Asukoht';

  @override
  String get gitUiDateFilter => 'Kuupäevafilter…';

  @override
  String get gitUiResetFilters => 'Lähtesta filtrid';

  @override
  String get gitUiRefreshLog => 'Värskenda logi';

  @override
  String get gitUiGoToCommitReference => 'Mine, et pühenduda/ viidata...';

  @override
  String get gitUiBackToHEAD => 'Tagasi HEAD-i juurde';

  @override
  String get gitUiOrderedCherryPick => 'Cherry-pick valitud järjekorras';

  @override
  String gitUiReviewCherryPickArg0(String arg0) {
    return 'Review kirss-pick ($arg0)...';
  }

  @override
  String get gitUiCompareTwoSelectedRevisions =>
      'Võrdle kahte valitud parandust...';

  @override
  String get gitUiToggleBranchesPane => 'Lülitab harude paneeli sisse ja välja';

  @override
  String get gitUiFilterBranchesAndTags => 'Filter oksad ja sildid';

  @override
  String gitUiCommitArg0(String arg0) {
    return 'Kommuteerimine $arg0';
  }

  @override
  String get gitUiCommitDetails => 'Kinnituse üksikasjad';

  @override
  String gitUiReferenceArg0(String arg0) {
    return 'Viide: $arg0';
  }

  @override
  String get gitUiSelectThisCommit => 'Vali see sissekanne';

  @override
  String get gitUiBranchOrTag => 'Haru või silt';

  @override
  String get gitUiAllReferences => 'Kõik viited';

  @override
  String get gitUiLocal => 'Kohalik';

  @override
  String get gitUiRemote => 'Kaughoidla';

  @override
  String get gitUiTags => 'Sildid';

  @override
  String get gitUiNoCommitsMatchTheCurrentFilters =>
      'Praegused filtrid ei sobi kokku.';

  @override
  String get gitUiObjectID => 'Objekti ID';

  @override
  String get gitUiSubjectReferences => 'Teema/viited';

  @override
  String get gitUiDate2 => 'Kuupäev';

  @override
  String get gitUiGitCommits => 'Giti kommitid';

  @override
  String get gitUiParents => 'Eellased';

  @override
  String gitUiArg0Parents(String arg0) {
    return '$arg0 vanemad';
  }

  @override
  String get gitUiLoadMoreCommits => 'Laadi rohkem kohustusi';

  @override
  String get gitUiLoadingChangedFiles => 'Muudetud failide laadimine';

  @override
  String get gitUiNoChangedFiles => 'Muudetud faile pole';

  @override
  String get gitUiSelectACommit => 'Pühendumise valimine';

  @override
  String gitUiCompareParentArg0Arg1(String arg0, String arg1) {
    return 'Võrdle eelmist $arg0: $arg1';
  }

  @override
  String get gitUiChangedFiles => 'Muudetud failid';

  @override
  String gitUiAuthorArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'Autor: $arg0 < $arg1> $arg2';
  }

  @override
  String gitUiCommitterArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'Kombineer: $arg0 < $arg1> $arg2';
  }

  @override
  String get gitUiShallowPartialBoundaryAParentObjectIsUnavailable =>
      'Madal/osaline piir: vanemobjekt ei ole kättesaadav.';

  @override
  String get gitUiParentIsOutsideThisPageOrAShallowBoundary =>
      'Vanem on väljaspool seda lehekülge või madala piiri.';

  @override
  String gitUiParentArg0(String arg0) {
    return 'Eellassissekanne $arg0';
  }

  @override
  String get gitUiCommitActions => 'Pane toime...';

  @override
  String get gitUiEmptyTree => 'tühi puu';

  @override
  String get gitUiCreateBranch2 => 'Loo haru';

  @override
  String get gitUiCreateTag => 'Loo silt';

  @override
  String get gitUiCompareRevisions => 'Võrdle parandusi';

  @override
  String get gitUiOpenSnapshot => 'Ava pilt';

  @override
  String get gitUiRevertCommit => 'Taaskäivita sissekanne';

  @override
  String get gitUiInteractiveRebaseAfterThisBoundary =>
      'Interaktiivne rebane pärast seda piiri';

  @override
  String get gitUiResetCurrentBranch => 'Lähtesta praegune haru';

  @override
  String get gitUiGoToCommitReference2 => 'Mine pühendu/viida';

  @override
  String get gitUiEnterACommitIDOrReferenceToRevealInLog =>
      'Sisesta sissekande ID või viide logis avaldamisele.';

  @override
  String get gitUiTheRequestedRevisionIsUnavailable =>
      'Soovitud läbivaatamine ei ole kättesaadav.';

  @override
  String
  get gitUiRepositoryMetadataIsReadOnlyBranchInspectionAndComparisonRemain =>
      'Hoidla metaandmed on ainult lugemiseks. Harustiku kontroll ja võrdlus on endiselt saadaval.';

  @override
  String get gitUiWorkingFilesAreUnavailableOrReadOnlyBranchSwitchingAnd =>
      'Tööfailid ei ole kättesaadavad või on ainult lugemiseks. Haru vahetamine ja ühendamine ei ole võimalik.';

  @override
  String get gitUiSearchBranchesAndTags => 'Otsi harusid ja silte';

  @override
  String get gitUiNewBranch => 'Uus haru…';

  @override
  String get gitUiLocalBranches => 'Kohalikud harud';

  @override
  String get gitUiRemoteBranches => 'Kaugharud';

  @override
  String gitUiTracksArg0(String arg0) {
    return 'Rajad $arg0';
  }

  @override
  String gitUiCheckedOutAtArg0(String arg0) {
    return '$arg0';
  }

  @override
  String get gitUiRefreshingBranchMetadata => 'Haru metaandmete värskendamine';

  @override
  String gitUiSwitchToArg0(String arg0) {
    return 'Lülitumine $arg0- ile';
  }

  @override
  String get gitUiOpenOccupiedWorktree => 'Avatud okupeeritud tööpuu';

  @override
  String get gitUiCreateLocalTrackingBranch => 'Loo kohalik jälitusharu...';

  @override
  String get gitUiCompareToCurrentHEAD => 'Võrdle praeguse HEAD-iga';

  @override
  String get gitUiMergeIntoCurrentBranch => 'Ühenda praegusesse harusse...';

  @override
  String get gitUiRename => 'Nimeta ümber...';

  @override
  String get gitUiChangeUpstream => 'Muuda ülesvoolu...';

  @override
  String get gitUiDelete => 'Kustuta...';

  @override
  String get gitUiDeleteFromRemote => 'Kustuta võrgust...';

  @override
  String gitUiActionsForArg0(String arg0) {
    return '$arg0 toimingud';
  }

  @override
  String get gitUiLocalBranchName => 'Kohaliku haru nimi';

  @override
  String gitUiCreateAtArg0TheNewBranchWillBeCheckedOut(String arg0) {
    return 'Loo $arg0. Märgitakse uus haru.';
  }

  @override
  String gitUiTheLocalBranchWillTrackArg0AndBeCheckedOut(String arg0) {
    return 'Kohalik filiaal jälgib $arg0 ja kontrollitakse.';
  }

  @override
  String get gitUiChooseRemoteForDeletion => 'Kustutamiseks vali võrgus';

  @override
  String get gitUiDeleteRemoteReference => 'Kustuta kaugviide';

  @override
  String gitUiMergeArg0IntoArg1(String arg0, String arg1) {
    return '$arg0 ühendamine $arg1- ga';
  }

  @override
  String gitUiRenameArg0(String arg0) {
    return 'Nimeta ümber $arg0';
  }

  @override
  String gitUiUpstreamForArg0(String arg0) {
    return '$arg0 ülesvoolu';
  }

  @override
  String get gitUiNoUpstream => 'Ülesvoolu haru puudub';

  @override
  String gitUiDeleteArg0(String arg0) {
    return 'Kas kustutada $arg0?';
  }

  @override
  String gitUiArg0TargetArg1LocalDeletionOnlyAnUnmergedBranchIs(
    String arg0,
    String arg1,
  ) {
    return '$arg0 Target $arg1 Ainult kohalik kustutamine. Ühendamata filiaal on keeldutud.';
  }

  @override
  String get gitUiDelete2 => 'Kustuta';

  @override
  String gitUiDeleteUnmergedBranchArg0(String arg0) {
    return 'Kas kustutada ühendamata haru $arg0?';
  }

  @override
  String gitUiArg0GitReportsThisBranchIsNotFullyMergedExplicitly(String arg0) {
    return '$arg0 git teatab, et see haru ei ole täielikult ühendatud. Kustuta selgelt kohalik viide pärast selle ülevaatamist, kaugkoopiaid ei muudeta.';
  }

  @override
  String get gitUiDeleteUnmergedLocalBranch =>
      'Kustuta ühendamata kohalik haru';

  @override
  String gitUiDestinationArg0Arg1(String arg0, String arg1) {
    return 'Sihtkoht: $arg0 · $arg1';
  }

  @override
  String get gitUiSourceBranchOrTag => 'Lähteharu või silt';

  @override
  String get gitUiMergePolicy => 'Liida reegel';

  @override
  String get gitUiFastForwardWhenPossible => 'Kui võimalik, siis kerige edasi';

  @override
  String get gitUiAlwaysCreateAMergeCommit => 'Alati luuakse ühendamine';

  @override
  String get gitUiFastForwardOnly => 'Ainult edasi';

  @override
  String get gitUiSquashIntoStagedChanges => 'Squash astmelisteks muutusteks';

  @override
  String get gitUiStopBeforeCreatingTheMergeCommit =>
      'Peata enne ühendamise sooritamist';

  @override
  String get gitUiFastForwardIsDisabledSoHEADCannotMoveBeforeReview =>
      'Edasikerimine on keelatud, et HEAD ei liiguks enne ülevaatust.';

  @override
  String get gitUiLeavesStagedChangesForASeparateCommitThisIsNot =>
      'Jätab etapiviisilised muudatused eraldi kohustuse jaoks, see ei ole jätkuv ühendamine.';

  @override
  String get gitUiConflictsRemainAvailableInTheSharedResolutionWorkspace =>
      'Konfliktid on endiselt kättesaadavad ühise kriisilahenduse tööpiirkonnas.';

  @override
  String get gitUiAddRemote => 'Lisa võrgus...';

  @override
  String gitUiFetchArg0PushArg1(String arg0, String arg1) {
    return 'Tõmbe: $arg0 Push: $arg1';
  }

  @override
  String get gitUiRemoveRemote => 'Eemalda võrgust...';

  @override
  String get gitUiChangeFetchURL => 'Muuda tõmbamise URL- i...';

  @override
  String get gitUiAddPushDestination => 'Lisa surutav sihtpunkt...';

  @override
  String get gitUiRemovePushDestination => 'Eemalda vajutamise sihtkoht...';

  @override
  String gitUiManageArg0(String arg0) {
    return '$arg0 haldamine';
  }

  @override
  String get gitUiRemoteName => 'Kaugnimi';

  @override
  String get gitUiNewRemoteName => 'Uus võrgunimi';

  @override
  String get gitUiRepositoryURLOrLocalSource =>
      'Hoidla URL või kohalik allikas';

  @override
  String get gitUiEnterTheExactReviewedDestinationToRemove =>
      'Sisesta eemaldatav täpne läbivaadatav sihtkoht.';

  @override
  String get gitUiCredentialsAreSuppliedByConfiguredHelpersOrAPrivatePrompt =>
      'Usaldusväärsusi pakuvad määratud abilised või privaatne kiirteave.';

  @override
  String gitUiRemoveRemoteArg0(String arg0) {
    return 'Kas eemaldada võrgust $arg0?';
  }

  @override
  String
  get gitUiRemovesLocalRemoteConfigurationAndTrackingReferencesItDoesNot =>
      'Eemaldab kohaliku võrguseadistuse ja jälitusviited. See ei kustuta serveri hoidlat.';

  @override
  String get gitUiRemoveRemote2 => 'Eemalda võrgust';

  @override
  String get gitUiCommitScopeEntireRepository =>
      'Säilitage ulatus: kogu hoidla';

  @override
  String get gitUiCachedTracking => 'Lõksuga jälitamine';

  @override
  String get gitUiAmendLastCommit => 'Muuda viimast sissekannet';

  @override
  String get gitUiConfiguredHooksAndSigningAreRespected =>
      'Seadistatud konksud ja signeerimine on lubatud.';

  @override
  String get gitUiRewritesTheSelectedHEADCommitRemoteTrackingCannotProveIt =>
      'Kirjutab valitud HEAD-i sissekande ümber. Kaugjälgimine ei tõesta, et see on avaldamata.';

  @override
  String get gitUiRepository => 'Hoidla';

  @override
  String gitUiDetachedArg0(String arg0) {
    return 'Eemaldatud $arg0';
  }

  @override
  String get gitUiLog => 'Ajalugu';

  @override
  String get gitUiRepositoryActions => 'Hoidla toimingud';

  @override
  String gitUiCachedTrackingUpstreamAheadAheadBehindBehind(
    String upstream,
    String ahead,
    String behind,
  ) {
    return 'Vahemälus jälgimisandmed · $upstream · $ahead ees · $behind taga';
  }

  @override
  String get gitUiBareRepositoryNoWorkingTreeOpenLogToInspectIts =>
      'Avar hoidla · ei tööta puu. Ava logi ajaloo kontrollimiseks.';

  @override
  String get gitUiReadOnlyRepositoryStagingAndCommitsAreUnavailable =>
      'Lugeda ainult hoidla · lavastamine ja toimetused on kättesaamatu.';

  @override
  String get gitUiRepositoryStatusUnavailable =>
      'Hoidla staatus ei ole kättesaadav';

  @override
  String gitUiAmendRevision(String revision) {
    return 'Muuta $revision';
  }

  @override
  String get gitUiAddSignOffTrailer => 'Lisa kinnituslõpp';

  @override
  String get gitUiUseConfiguredSigningPolicy =>
      'Seadistatud signeerimisreegli kasutamine';

  @override
  String get gitUiCryptographicallySignThisCommit =>
      'Krüptograafiliselt allkirjastage see kohustus';

  @override
  String get gitUiDoNotSignThisCommit => 'Ära kirjuta sellele kohustusele alla';

  @override
  String get gitUiRecentCommitMessages =>
      'Hiljutised kirjad... @ info: whatsthis';

  @override
  String get gitUiUseConfiguredCommitTemplate =>
      'Kasutatakse seadistatud eraldamismall...';

  @override
  String get gitUiAuthorIdentityAndConfiguredHooks =>
      'Autori identiteet ja konfigureeritud konksud...';

  @override
  String get gitUiDraftMessage => 'Sõnumi mustand...';

  @override
  String get gitUiCommitOptions => 'Sissekande valikud';

  @override
  String gitUiDraftRetainedInMemorySavingItFailedArg0(String arg0) {
    return 'Mälusse jäetud mustand; selle salvestamine nurjus. $arg0';
  }

  @override
  String get gitUiCommitMessage => 'Sissekande sõnum';

  @override
  String get gitUiGitOperationInProgress => 'Käimasolev žitt';

  @override
  String get gitUiCancel => 'Loobu';

  @override
  String get gitUiAmendStaged => 'Muuta astmeliselt';

  @override
  String gitUiCommitStagedCount(String count) {
    return 'Kommiti indeksis olev ($count)';
  }

  @override
  String get gitUiCommitAndPush => 'Tee sissekanne ja lükka';

  @override
  String get gitUiNoReadableCommitTemplateIsConfigured =>
      'Lugematu sissekande mall ei ole seadistatud.';

  @override
  String get gitUiCommitIdentityAndHooks =>
      'Sisselogimise identiteet ja konksud';

  @override
  String get gitUiRecentMessages => 'Viimased kirjad';

  @override
  String get gitUiReplaceMessageDraft => 'Kas asendada kirja kavand?';

  @override
  String get gitUiReplaceTheExistingCommitMessageWithTheSelectedMessage =>
      'Kas asendada olemasolev teade valitud sõnumiga?';

  @override
  String get gitUiReplaceDraft => 'Asenda mustand';

  @override
  String gitUiLocalCommitArg0Exists(String arg0) {
    return 'Kohalik pühendumine $arg0 on olemas.';
  }

  @override
  String gitUiLocalCommitArg0ExistsReviewLogBeforeAttemptingAnotherCommit(
    String arg0,
  ) {
    return 'Kohalik sissekanne $arg0 on olemas. Enne teise sissekande tegemist vaata logi üle. Sõnumi projekt on alles.';
  }

  @override
  String get gitUiCommitAuthorName => 'Kirjuta autori nimi';

  @override
  String get gitUiCommitAuthorEmail => 'Kirjuta kiri';

  @override
  String get gitUiConfiguredDefault => 'seadistatud vaikimisi';

  @override
  String get gitUiOpenpgp => 'OpenPGP';

  @override
  String gitUiSigningArg0Arg1(String arg0, String arg1) {
    return 'Allkirjastamine: $arg0 · $arg1';
  }

  @override
  String gitUiConfiguredHooksArg0(String arg0) {
    return 'Konksude seadistamine: $arg0';
  }

  @override
  String get gitUiASignOffTrailerIsAStatementInTheMessage =>
      'Kinnituslõpp on sõnumis olev avaldus, mitte krüptograafiline allkiri. Identiteet salvestatakse ainult selle hoidla kohalikku seadistusse; mustand säilib.';

  @override
  String get gitUiSaveRepositoryIdentity => 'Hoidla identiteedi salvestamine';

  @override
  String get gitUiStaged => 'Indeksis';

  @override
  String get gitUiUntracked => 'Jälgimata';

  @override
  String get gitUiUnstaged => 'Indeksisse lisamata';

  @override
  String get gitUiConflicts => 'Konfliktid';

  @override
  String get gitUiNoChanges => 'Muudatusi pole';

  @override
  String get gitUiRepositoryChangeTree => 'Hoidla vahetuspuu';

  @override
  String get gitUiChanges => 'Muudatused';

  @override
  String gitUiGroupCount(String group, String count) {
    return '$group ($count)';
  }

  @override
  String get gitUiExpand => 'Laienda';

  @override
  String get gitUiCollapse => 'Varja';

  @override
  String get gitUiUnstageFile => 'Eemalda fail indeksist';

  @override
  String get gitUiStageFile => 'Lisa fail indeksisse';

  @override
  String get gitUiExpandGroup => 'Laienda grupp';

  @override
  String get gitUiCollapseGroup => 'Kollaps grupp';

  @override
  String get gitUiReviewDifference => 'Läbivaatamise erinevus';

  @override
  String get gitUiUnstageSelectedFiles => 'Eemalda valitud failid indeksist';

  @override
  String get gitUiStageSelectedFiles => 'Lisa valitud failid indeksisse';

  @override
  String get gitUiFileHistoryAndBlame => 'Failide ajalugu ja süü...';

  @override
  String get gitUiDeleteUntrackedFile => 'Kustuta jälgimata fail...';

  @override
  String get gitUiDiscardUnstagedChange => 'Kustuta lavastamata muudatus...';

  @override
  String get gitUiFileHistory => 'Faili ajalugu';

  @override
  String gitUiDiscardUnstagedArg0(String arg0) {
    return 'Hävitada lavastamata $arg0?';
  }

  @override
  String gitUiArg0BytesArg1ReplacesWorkingContentWithTheIndexOr(
    String arg0,
    String arg1,
  ) {
    return '$arg0 baite · $arg1 Asendab töösisu indeksiga või kustutab selle jälgimata faili. Säilitatakse etapistatud sisu. Kõigepealt tuleb vaadata salvestamata masinadokumendid.';
  }

  @override
  String get gitUiDeleteUntrackedFile2 => 'Kustuta jälgimata fail';

  @override
  String get gitUiDiscardWorkingChange => 'Kõrvalda töömuudatus';

  @override
  String gitUiDeleteREMOTEReferenceArg0(String arg0) {
    return 'Kustuta REMOTE viide $arg0';
  }

  @override
  String get gitUiThisRemovesTheReferenceOnEveryActualPushDestinationListed =>
      'See eemaldab viite igale allpool loetletud tegelikule tõukesihtkohale. Säilitatakse kohalikud harud/sildid. Oodatavad nõuanded määratakse kindlaks käesoleva ülevaatega.';

  @override
  String get gitUiReferenceDoesNotExist => 'Viidet ei ole olemas';

  @override
  String gitUiArg0ExpectedTipArg1(String arg0, String arg1) {
    return '$arg0 Oodatud vihje: $arg1';
  }

  @override
  String get gitUiRemoteDeletionCompleted => 'Kaug- kustutamine lõpetatud.';

  @override
  String gitUiDeleteArg0FromTheRemote(String arg0) {
    return 'Kas kustutada serverist $arg0?';
  }

  @override
  String get gitUiTheExactDestinationTipsShownAboveWillBeRemovedAny =>
      'Täpsed ülal näidatud sihtotsikud eemaldatakse. Iga muudetud kaugnipp peatab operatsiooni uueks läbivaatamiseks.';

  @override
  String get gitUiReviewAndDeleteFromRemote => 'Vaata ja kustuta võrgust...';

  @override
  String get gitUiDestinationReference => 'Sihtkoha viide';

  @override
  String get gitUiReviewDestinations => 'Läbivaatamissihtkohad';

  @override
  String get gitUiNewRemoteBranch => 'uus kaugharu';

  @override
  String gitUiArg0Arg1ExpectedArg2(String arg0, String arg1, String arg2) {
    return '$arg0\n$arg1 · oodatud: $arg2';
  }

  @override
  String get gitUiADestinationHasCommitsThatAreUnavailableLocallyFetchThat =>
      'Sihtmärk on kohustatud, mis ei ole kohapeal kättesaadav. Tõmba, et läbivaadatud sihtkoht enne ülevaatamist väljaminev ajalugu.';

  @override
  String get gitUiFetchReviewedDestination => 'Tõsta läbi vaadatud sihtkoht';

  @override
  String get gitUiChooseADestinationAndReviewTheOutgoingCommits =>
      'Valige sihtkoht ja kontrollige väljuvaid kohustusi.';

  @override
  String get gitUiNoOutgoingCommits => 'Väljaminevad kohustused puuduvad';

  @override
  String get gitUiSelectAnOutgoingCommit => 'Väljamineva kohustuse valimine';

  @override
  String get gitUiLoadMoreOutgoingCommits =>
      'Laadi rohkem väljaminevaid kohustusi';

  @override
  String get gitUiSetThisDestinationAsUpstream =>
      'Määra see sihtkoht ülesvoolu';

  @override
  String get gitUiChooseExactTagsToPublish =>
      'Täpsete siltide valimine avaldamiseks';

  @override
  String get gitUiTagsNone => 'Sildid: puuduvad';

  @override
  String gitUiTagsArg0Selected(String arg0) {
    return 'Sildid: $arg0 valitud';
  }

  @override
  String gitUiPublishExactlyArg0(String arg0) {
    return 'Avaldada täpselt: $arg0';
  }

  @override
  String get gitUiPushCompletedTheLocalCommitRemainsAvailableInLog =>
      'Vajuta lõpetatud. Kohalik kohustus on saadaval logis.';

  @override
  String get gitUiForceRequiresTheExactDestinationTipsShownInThisReview =>
      'Sundlükkamine nõuab täpselt siin üle vaadatud sihtviidete tippe.';

  @override
  String get gitUiForceWithReviewedLease => 'Jõud läbivaadatud rendiga...';

  @override
  String get gitUiPush => 'Lükka';

  @override
  String get gitUiForcePushWithReviewedLeases =>
      'Jõud suruda läbi vaadatud liisingutega?';

  @override
  String gitUiRewriteArg0OnlyIfEveryRemoteDestinationStillHasThe(String arg0) {
    return 'Kirjuta $arg0 ümber ainult siis, kui igal kaugsihtkohal on veel ülal näidatud täpne ots.\n';
  }

  @override
  String get gitUiOtherPeopleMayAlreadyUseThisHistoryABackgroundFetch =>
      'Teised võivad seda ajalugu juba kasutada. Taustal toomine ei uuenda seda turvatingimust.';

  @override
  String get gitUiForceWithLease => 'Renditud jõud';

  @override
  String
  get gitUiTheRemoteOutcomeIsUncertainReviewDestinationsAgainBeforeAnother =>
      'Kaugtulemus on ebakindel. Vaata uuesti sihtkohtadesse enne teise tõuke.';

  @override
  String gitUiParentArg0Arg1(String arg0, String arg1) {
    return 'Vanem $arg0 · $arg1';
  }

  @override
  String get gitUiRemoteToFetch => 'Tõmbatav võrgus';

  @override
  String get gitUiPruneDeletedRemoteTrackingBranches =>
      'Pruunid kustutatud kaugseire oksad';

  @override
  String
  get gitUiFetchUpdatesRemoteTrackingInformationWithoutReplacingWorkingFiles =>
      'Uuenduste tõmbamine kaugjälgimise infosse ilma tööfaile asendamata.';

  @override
  String get gitUiFetch => 'Too';

  @override
  String get gitUiSourceRemote => 'Lähte kauglevi';

  @override
  String get gitUiSourceBranch => 'Allikas';

  @override
  String get gitUiReviewedStrategy => 'Läbivaadatud strateegia';

  @override
  String get gitUiMerge => 'Ühenda';

  @override
  String get gitUiRebase => 'Paiguta ümber';

  @override
  String get gitUiStopIfTheDestinationCannotFastForwardNeverMergeOr =>
      'Peata, kui sihtkoht ei saa edasi liikuda, mitte kunagi ei ühine ega taasalusta.';

  @override
  String get gitUiMergeWithAMergeCommitIncludingWhenFastForwardIs =>
      'Ühendamine ühendamisega, kaasa arvatud siis, kui on võimalik edasi kerida.';

  @override
  String get gitUiMergeAllowFastForwardWhenPossible =>
      'Ühenda; võimaldab võimaluse korral kerida edasi.';

  @override
  String get gitUiRebaseLocalHistoryWhilePreservingLocalMergeCommits =>
      'Kohaliku ajaloo taastamine kohaliku ühendamise säilitamise ajal kohustab.';

  @override
  String get gitUiRebaseLocalCommitsAsALinearHistory =>
      'Kohalike kohustuste taastamine on lineaarne ajalugu.';

  @override
  String get gitUiGitIsConfiguredForInteractiveRebaseSelectAPullStrategy =>
      'Git on seadistatud interaktiivseks rebaseks. Siin saab valida tõmbamisstrateegia või tõmmata ja avada rebase... plaani läbivaatamiseks.';

  @override
  String get gitUiUseReviewedOrdinaryRebaseForThisPull =>
      'Selle tõmmise korral kasutatakse läbivaadatud tavalist rebast';

  @override
  String get gitUiOptions => 'Valikud';

  @override
  String get gitUiAlwaysCreateAMergeCommitNoFastForward =>
      'Alati luua ühendamise kohustuse (no kerida)';

  @override
  String get gitUiPreserveLocalMergeCommits =>
      'Kohaliku ühendamise säilitamine';

  @override
  String get gitUiLocalChangesMayPreventPullReviewCommitThemOrExplicitly =>
      'Kohalikud muudatused võivad takistada tõmbamist. Vaata neid üle või pane need otseselt kokku.';

  @override
  String get gitUiStashes => 'Peidetud muudatused';

  @override
  String get gitUiCreateOrReviewStash => 'Loo või vaata kraami...';

  @override
  String get gitUiPullWithSelectedStrategy => 'Valitud strateegia tõmbamine';

  @override
  String get gitUiRepositoryURLOrLocalGitSource =>
      'Hoidla URL või kohalik Git allikas';

  @override
  String get gitUiHttpsSSHOrLocalPath => 'HTTPS, SSH või kohalik asukoht';

  @override
  String get gitUiFolderToInitialize => 'Initsialiseeritav kataloog';

  @override
  String get gitUiFinalCloneDestination => 'Kloonide lõppsihtkoht';

  @override
  String get gitUiChoose => 'Vali...';

  @override
  String get gitUiCreatesGitMetadataOnlyExistingFilesAreNotStagedOr =>
      'Loob ainult git metaandmed. Olemasolevaid faile ei ole lavastatud ega toimetatud.';

  @override
  String get gitUiTheFinalDestinationMustBeAbsentOrEmptyExistingUser =>
      'Lõppsiht peab puuduma või olema tühi. Olemasolevaid kasutajaandmeid ei kirjutata kunagi üle.';

  @override
  String get gitUiInitialBranchBlankUsesEffectiveGitPolicy =>
      'Esialgne haru · tühi kasutab efektiivset Git\' i reeglit';

  @override
  String get gitUiSelectedBranchOptional => 'Valitud haru · vabatahtlik';

  @override
  String get gitUiExplicitlyInitializeUpdateSubmodulesRecursively =>
      'Submodules recursively initsialiseeri/update';

  @override
  String get gitUiPreparingGitOperation => 'Ettevalmistus Git operatsiooni...';

  @override
  String get gitUiThisAttemptCreated => 'See katse on loodud';

  @override
  String get gitUiTheDestinationExistedBeforeThisAttempt =>
      'Sihtpunkt oli olemas enne seda katset:';

  @override
  String get gitUiTheDirectoryRemainsForInspectionReviewItBeforeAnotherClone =>
      'Kataloog jääb ülevaatuseks, vaata see üle enne kloonimiskatset.';

  @override
  String get gitUiNoDestinationDirectoryRemains => 'Sihtkataloogi ei ole veel.';

  @override
  String get gitUiCancelProcess => 'Katkesta protsess';

  @override
  String get gitUiInitialize => 'Algväärtusta';

  @override
  String get gitUiClone => 'Klooni';

  @override
  String get gitUiChooseNewBase => 'Vali uus alus';

  @override
  String get gitUiChooseUpstreamBoundary => 'Vali ülesvoolu piir';

  @override
  String get gitUiNewBase => 'Uus alus';

  @override
  String get gitUiUpstreamBoundaryExcluded => 'Ülesvoolu piir · välja jäetud';

  @override
  String get gitUiSameAsUpstreamBoundary => 'Sama mis ülesvoolu piir';

  @override
  String get gitUiChooseBranchTagOrCommit => 'Vali haru, silt või sissekanne…';

  @override
  String get gitUiUseUpstreamAsNewBase => 'Kasutatakse uue alusena ülesvoolu';

  @override
  String get gitUiChooseAValidBranchTagOrCommitFromLog =>
      'Valib õige haru, sildi või sooritab toimingu logist.';

  @override
  String get gitUiTheFirstRetainedCommitInABranchBlockCannotSquash =>
      'Haruploki esimene allesjäetav sissekanne ei saa olla squash ega fixup: sellele ei eelne sihtsissekannet.';

  @override
  String gitUiBranchBlockArg0(String arg0) {
    return 'Branch blokaad $arg0\n';
  }

  @override
  String get gitUiRewordWillRequestANewMessage =>
      '[Märkus nõuab uut sõnumit]\n';

  @override
  String get gitUiPlannedCommitMessages => 'Kavandatavad sõnumid';

  @override
  String
  get gitUiOriginalCombinedMessagePreviewGitRequestsTheFinalRewordSquash =>
      'Originaal/kombineeritud teate eelvaatlus · Git soovib viimast ümbersõnastamist/lükkamist';

  @override
  String gitUiResultArg0Arg1(String arg0, String arg1) {
    return 'Tulemus $arg0 $arg1';
  }

  @override
  String gitUiCurrentBranchBranch(String branch) {
    return 'Praegune haru: $branch';
  }

  @override
  String get gitUiDetachedHEAD2 => 'Lahutatud HEAD';

  @override
  String
  get gitUiRebaseRewritesCommitIdentitiesRemoteTrackingInformationCannotProveHistory =>
      'Ümberpaigutamine muudab sissekannete identiteeti. Kaugharude jälgimisandmed ei tõesta, et ajalugu pole kunagi avaldatud.';

  @override
  String get gitUiIncludeRootCommits => 'Kaasa juursissekanded';

  @override
  String get gitUiMergeCommits => 'Ühenda kohustused';

  @override
  String get gitUiFlattenHistory => 'Muuda ajalugu lineaarseks';

  @override
  String get gitUiPreserveBranchStructure => 'Säilita harude struktuur';

  @override
  String get gitUiAutosquash => 'Automaatne liitmine';

  @override
  String get gitUiPrepareGitPlan => 'Valmista Git-plaan';

  @override
  String gitUiCommitsToReplayCount(String count) {
    return 'Uuesti rakendatavad kommitid: $count';
  }

  @override
  String get gitUiIncludesAllRootCommitsReachableFromThisBranch =>
      'Kaasa arvatud kõik juured, mis on sellelt harult kättesaadavad.';

  @override
  String gitUiCommitsAfterBoundaryWillBeReplayedOntoBaseTheBoundary(
    String boundary,
    String base,
  ) {
    return 'Sissekanded pärast $boundary rakendatakse uuesti alusele $base; piirsissekanne ise on välja jäetud.';
  }

  @override
  String get gitUiRoot => 'Juur';

  @override
  String get gitUiGitBranchLabelResetMergeStructure =>
      'Tsirkooniumi haru/märgis/taastatud/ühendatud struktuur';

  @override
  String get gitUiChooseAnExplicitOldBoundaryOrRootModeThenPrepare =>
      'Valige selgesõnaline vana piir või juurrežiim, seejärel valmistage ette plaan.';

  @override
  String get gitUiMoveUp => 'Liiguta üles';

  @override
  String get gitUiMoveDown => 'Liiguta alla';

  @override
  String get gitUiResetPlan => 'Lähtesta plaan';

  @override
  String gitUiBranchBlockArg02(String arg0) {
    return ' · harublokk $arg0';
  }

  @override
  String get gitUiSelectACommitForDetailsAndChangedFiles =>
      'Üksikasjade ja muudetud failide jaoks kohustuse valimine';

  @override
  String get gitUiPreviewCombinedCommitMessages =>
      'Eelvaatlus ühendatud kirjad...';

  @override
  String get gitUiAltMovesTheSelectedCommitUnrelatedBranchReferencesWillNot =>
      'Alt+↑/↓ liigutab valitud toimingut. Seotud haruviiteid automaatselt ei uuendata.';

  @override
  String get gitUiCancelPlan => 'Tühista plaan';

  @override
  String get gitUiStartReviewedRebase => 'Kas alustada ülevaadatud rebase’i?';

  @override
  String gitUiRewriteArg0PlannedCommitsOnArg1DroppedCommitsRemainVisibly(
    String arg0,
    String arg1,
  ) {
    return 'Kirjuta $arg0 planeeritud kohustub $arg1. Visatud kohustused jäävad nähtavalt märgitud selles plaanis kuni sa alustad.';
  }

  @override
  String get gitUiStartRebase => 'Alusta ümberpaigutamist';

  @override
  String get gitUiNoContinuingGitOperation => 'Ei jätkata žit- toimingut';

  @override
  String get gitUiStoppedForEditingAmend =>
      ' · peatatud redigeerimiseks/muutmiseks';

  @override
  String get gitUiTheseAreUnmergedIndexEntriesPossiblyFromAStashApplication =>
      'Need on ühendamata indeksikirjed, võimalik, et ka varurakendusest. Gitil pole enam midagi varuda või katkestada käsku.';

  @override
  String get gitUiEditTheWorkingFilesStageAndAmendTheCurrentCommit =>
      'Redigeeri töötavaid faile, lava ja muuda aktiivseid kohustusi, seejärel jätka selle baasiga.';

  @override
  String gitUiArg0Arg1UnmergedStagesArg2(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return '$arg0$arg1 · ühendamata indeksiastmed $arg2';
  }

  @override
  String get gitUiTheIndexHasNoUnresolvedEntries =>
      'Indeksil pole lahendamata kirjeid.';

  @override
  String get gitUiKeepTheCurrentCommitAsAnEmptyCommit =>
      'Praeguse kohustuse säilitamine tühja kohustusena';

  @override
  String get gitUiTheRealIndexHasNoStagedChangesCreateAnExplicit =>
      'Tegelikul indeksil ei ole astmelisi muudatusi. Loo selgesõnaline tühi kohustus, seejärel jätka järjestuse kasutamist, kui see jääb aktiivseks.';

  @override
  String get gitUiKeepEmptyCommit => 'Hoidke tühi pühendus...';

  @override
  String get gitUiGitWillTryToReturnToTheOperationSStarting =>
      'Git proovib naasta toimingu alguspunkti. Varasema indeksisse lisamata, jälgimata ja salvestamata sisu taastamine pole tagatud.';

  @override
  String get gitUiSkipTheCurrentCommitAndContinueWithTheNextPlanned =>
      'Jäta praegune kohustus vahele ja jätka järgmise plaaniga.';

  @override
  String
  get gitUiForgetThisOperationSBookkeepingWhileRetainingTheCurrentFiles =>
      'Unusta see operatsioon, mille käigus säilitatakse aktiivsed failid ja indeks.';

  @override
  String gitUiContinueArg0(String arg0) {
    return 'Jätka $arg0';
  }

  @override
  String get gitUiReloadConflictVersions =>
      'Kas laadida konflikti versioonid uuesti?';

  @override
  String get gitUiReplaceTheUnsavedResultDraftWithTheCurrentWorkingFile =>
      'Asendab salvestamata tulemuse projekti aktiivse tööfailiga. Salvestatud töösisu säilitatakse.';

  @override
  String get gitUiLoadingConflictVersions =>
      'Konfliktiversioonide laadimine...';

  @override
  String get gitUiLoadingConflict => 'Konflikti laadimine';

  @override
  String get gitUiBaseLeft => 'Baas → vasak';

  @override
  String get gitUiBaseRight => 'Baas → paremale';

  @override
  String get gitUiNoBaseEntryForThisConflict =>
      'Konflikti baassissekanne puudub';

  @override
  String get gitUiAcceptEntireLeftFile =>
      'Aktsepteeritakse kogu vasakut faili...';

  @override
  String get gitUiAcceptEntireRightFile => 'Võta vastu kogu parempoolne fail…';

  @override
  String get gitUiPreviousConflictRegion => 'Eelmine konfliktipiirkond';

  @override
  String get gitUiNextConflictRegion => 'Järgmine konfliktipiirkond';

  @override
  String get gitUiManualResolution => 'Käsitsi eraldusvõime';

  @override
  String gitUiRegionArg0Arg1Arg2Reviewed(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return '$arg0/$arg1 · $arg2 review';
  }

  @override
  String
  get gitUiSourceAlignmentExceededTheTextComparisonLimitSourcePanesRemain =>
      'Allika joondamine ületas teksti võrdluspiiri; lähtepaneelid on saadaval käsitsi läbivaatamiseks.';

  @override
  String get gitUiAcceptLeftRegion => 'Vasakpoolne piirkond';

  @override
  String get gitUiAcceptRightRegion => 'Nõustu õige piirkonnaga';

  @override
  String get gitUiKeepManualResultForRegion =>
      'Säilitada piirkonna käsitsi saadud tulemus';

  @override
  String get gitUiApplyGitSNonConflictingChanges =>
      'Kas rakendada Git\'si mittekonflikte?';

  @override
  String get gitUiReplaceTheCurrentResultDraftWithGitSMergePreview =>
      'Asendab aktiivse tulemuse projekti Git\' s ühendamise eelvaatlusega. See jätab salvestamata käsitsi salvestamata tulemuse redigeerimise. Tööfaili ei muudeta kuni Salvesta.';

  @override
  String get gitUiUseMergePreview => 'Ühendamise eelvaatluse kasutamine';

  @override
  String get gitUiApplyNonConflictingChanges =>
      'Rakenda mittekonfliktid muudatused...';

  @override
  String get gitUiLeftSource => 'Vasak allikas';

  @override
  String get gitUiResult => 'Tulemus';

  @override
  String get gitUiRightSource => 'Õige allikas';

  @override
  String get gitUiStage2 => 'etapp';

  @override
  String get gitUiStage3 => 'etapp';

  @override
  String
  get gitUiConflictVersionsAreUnavailableRefreshToReviewTheirCurrentState =>
      'Konfliktide versioonid ei ole kättesaadavad. Värskenda nende praeguse oleku läbivaatamiseks.';

  @override
  String get gitUiResultSavedToDiskTheIndexStillDeterminesWhetherThis =>
      'Tulemus salvestatud kettale. Indeks määrab ikka veel, kas see fail on lahendatud.';

  @override
  String get gitUiSaveResultDraft => 'Salvesta tulemuse mustand';

  @override
  String get gitUiApplyResultAndStageResolution =>
      'Rakenda tulemus ja lisa lahendus indeksisse';

  @override
  String get gitUiResultEditableUTF8WorkingContent =>
      'Tulemus · redigeeritav UTF-8 töötav sisu';

  @override
  String get gitUiEditableConflictResult => 'Redigeeritava konflikti tulemus';

  @override
  String gitUiLeftArg0Arg1RightArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'Vasakul: $arg0 · $arg1\nParemal: $arg2 · $arg3';
  }

  @override
  String get gitUiChooseContentDeletionOrASubmoduleCommitExplicitlyNoBinary =>
      'Sisu, kustutamise või alammooduli valimine kohustab selgesõnaliselt. Kahekomponentseid andmeid ei dekodeerita redigeeritava tekstina.';

  @override
  String get gitUiUseEntireLeftContent => 'Kasuta kogu vasakult sisu...';

  @override
  String get gitUiUseEntireRightContent => 'Kasuta kogu parempoolset sisu…';

  @override
  String get gitUiDeleteThisPath => 'Kustuta see asukoht...';

  @override
  String get gitUiResolvedSubmoduleCommit => 'Lahendatud alammoodul';

  @override
  String get gitUiStageThisExactGitlinkInTheParentThisDoesNot =>
      'See gitlinki täpne etapp vanemas. See ei märgi allmoodulit ega soorita alammoodulit.';

  @override
  String get gitUiSetResolvedGitlink => 'Määra lahendatud gitlink...';

  @override
  String gitUiBaseStageArg0(String arg0) {
    return 'Baas → etapp $arg0';
  }

  @override
  String get gitUiTheResultWasEditedKeepTheManualResultOrSelect =>
      'Tulemus muudeti. Jäta käsitsi tulemus alles või vali mõni muu muutmata piirkond.';

  @override
  String gitUiApplyArg0Resolution(String arg0) {
    return 'Kas rakendada lahendus „$arg0“?';
  }

  @override
  String get gitUiStageTheChosenGitlinkCommitInTheParentTheSubmodule =>
      'Valitud gitlinki saatmise etapp vanemas. Alammooduli väljavõtet ja selle faile ei asendata.';

  @override
  String gitUiReplacesTheEntireWorkingPathArg0AndStagesTheDecision(
    String arg0,
  ) {
    return 'Asendab kogu töötee $arg0 ja lõpetab otsuse. Praegune töösisu ja salvestamata tulemuse eelnõu jäetakse kõrvale.';
  }

  @override
  String get gitUiApplyEntireFileDecision => 'Rakenda kogu faili otsus';

  @override
  String get gitUiStageThisConflictResolution =>
      'Lavastada see konflikti lahendamine?';

  @override
  String gitUiUseTheEntireEditedResultAsArg0GitRecordsThe(
    String arg0,
    String arg1,
  ) {
    return 'Kasuta kogu redigeeritud Tulemust $arg0. Git salvestab tee, mis on lahendatud, kui see on lavastatud. Vaata kõigepealt üle kogu soovitud sisu. $arg1';
  }

  @override
  String get gitUiApplyAndStage => 'Rakenda ja lisa indeksisse';

  @override
  String get gitUiReviewResultTextFormatChanges =>
      'Tulemusteksti vormingu muutmine';

  @override
  String get gitUiSaveReviewedResult => 'Salvesta läbi vaadatud tulemus';

  @override
  String
  get gitUiNativeGitTableAccessibilityIsUnavailableRetryAfterReconnectingThe =>
      'Kohalik Git tabeli ligipääs ei ole kättesaadav. Proovi pärast rakenduse taasühendamist uuesti.';

  @override
  String get gitUiSans => 'SansCity in Newfoundland Canada';

  @override
  String get gitUiSelect => 'Vali';

  @override
  String get gitUiContextMenu => 'Kontekstimenüü';

  @override
  String get gitUiCopyText => 'Kopeeri tekst';

  @override
  String get gitUiLoadingRow => 'Laadimisrida';

  @override
  String get gitUiRetry => 'Proovi uuesti';

  @override
  String get gitUiGitMessage => 'Git sõnum';

  @override
  String get gitUiCancelPrompt => 'Tühista käsk';

  @override
  String get gitUiUseMessageAndContinue => 'Kasuta teadet ja jätka';

  @override
  String get gitUiRespondPrivately => 'Vasta privaatselt';

  @override
  String gitUiViewPreferencesCouldNotBeSavedArg0(String arg0) {
    return 'Vaate eelistusi pole võimalik salvestada: $arg0';
  }

  @override
  String gitUiCommitDraftStorageArg0(String arg0) {
    return 'Salvesta: $arg0';
  }

  @override
  String gitUiViewPreferencesCouldNotBeReadArg0(String arg0) {
    return 'Vaade Eelistused ei saa lugeda: $arg0';
  }

  @override
  String gitUiCommitDraftWasRetainedInMemoryButCouldNotBe(String arg0) {
    return 'Kombes mustand oli säilitada mälu, kuid ei saa salvestada: $arg0';
  }

  @override
  String get gitUiTheReviewedRepositoryIsReadOnlyForThisOperationHistory =>
      'Läbivaadatud hoidla on ainult lugemiseks selle operatsiooni jaoks. Ajalugu ja sisu kontroll on veel saadaval.';

  @override
  String gitUiGitReturnedArg0TheApplicationCouldNotRefreshItsDocuments(
    String arg0,
    String arg1,
  ) {
    return 'Git tagastatud $arg0. Rakendus ei suutnud oma dokumente värskendada: $arg1';
  }

  @override
  String get gitUiSelectCommitInLog => 'Vali sissekanne ajaloost…';

  @override
  String get gitUiCurrentBranch => 'Praegune haru';

  @override
  String get gitUiNoMatchingBranchesOrTagsSelectACommitInLog =>
      'Ei sobi harusid ega silte. Vali sisselogimine.';

  @override
  String get gitUiBranches => 'Harud';

  @override
  String get gitUiPushCommits => 'Lükka sissekanded';

  @override
  String gitUiPullIntoArg0(String arg0) {
    return 'Tõmba $arg0';
  }

  @override
  String gitUiResolveArg0(String arg0) {
    return '$arg0 lahustamine';
  }

  @override
  String get gitUiCurrentOperation => 'Aktiivne toiming';

  @override
  String get gitUiRebaseCommits => 'Paiguta sissekanded ümber';

  @override
  String get gitUiFetch2 => 'Too…';

  @override
  String get gitUiPull => 'Tõmba…';

  @override
  String get gitUiPush2 => 'Lükka…';

  @override
  String get gitUiBranches2 => 'Harud…';

  @override
  String get gitUiManageRemotes => 'Halda kaughoidlaid…';

  @override
  String gitUiMergeIntoArg0(String arg0) {
    return 'Ühenda $arg0...';
  }

  @override
  String get gitUiRebase2 => 'Paiguta ümber…';

  @override
  String get gitUiConflictsAndCurrentOperation =>
      'Konfliktid ja praegune operatsioon...';

  @override
  String get gitUiStashes2 => 'Peidetud muudatused…';

  @override
  String get gitUiWorktrees => 'Tööpuud…';

  @override
  String get gitUiSubmodules => 'Alammoodulid…';

  @override
  String get gitUiReflogAndRecovery => 'Reflog ja taastamine…';

  @override
  String get gitUiCloneRepository => 'Klooni hoidla…';

  @override
  String get gitUiRevokeRepositoryTrust => 'Tühista hoidla usaldamine';

  @override
  String get gitUiWaitingForRepositoryStatus => 'Hoidla oleku ootamine';

  @override
  String get gitUiRepositoryStatusUnavailableRefresh =>
      'Hoidla olek ei ole kättesaadav; värskenda';

  @override
  String get gitUiManageRemotes2 => 'Halda kaughoidlaid';

  @override
  String gitUiMergeIntoArg02(String arg0) {
    return 'Ühenda $arg0- i';
  }

  @override
  String get gitUiWorktrees2 => 'Tööpuud';

  @override
  String get gitUiSubmodules2 => 'Alammoodulid';

  @override
  String get gitUiReflogAndRecovery2 => 'Reflog ja taastamine';

  @override
  String gitUiCloneRepositoryArg0(String arg0) {
    return 'Kloonihoidla · $arg0';
  }

  @override
  String get gitUiApply => 'Rakenda';

  @override
  String get gitUiResizeGitPanes => 'Git- paneelide suuruse muutmine';

  @override
  String gitUiArg0Percent(String arg0) {
    return '$arg0 protsent';
  }

  @override
  String gitUiExitStatusStatus(String status) {
    return 'Väljumise staatus: $status';
  }

  @override
  String get gitUiRepositoryChangedRefreshAndReviewBeforeTryingAgain =>
      'Hoidla muutus. Värskenda ja vaadata enne proovimist uuesti.';

  @override
  String get gitUiAnotherOperationHoldsTheRepositoryOrIndexLockWaitThen =>
      'Veel üks toiming hoiab hoidlat või indeksilukku. Oota, siis uuenda.';

  @override
  String get gitUiRepositoryTrustIsRequiredForThisOperation =>
      'Selle operatsiooni jaoks on vajalik usaldus.';

  @override
  String get gitUiTheGitServiceDisconnectedReconnectAndReconcileTheRepository =>
      'Git teenus lahti ühendatud. Ühendada ja lepitada hoidla.';

  @override
  String
  get gitUiTheInstalledGitExecutableCannotSupportThisOperationReviewIts =>
      'Paigaldatud git käivitatav ei saa seda toimingut toetada. Vaata selle tööaega puudutavaid nõudeid allpool.';

  @override
  String get gitUiThisRepositoryIsReadOnlyForTheRequestedOperationReview =>
      'See hoidla on ainult lugemiseks soovitud toimingu jaoks. Ülevaatamine ja ajalugu on endiselt saadaval.';

  @override
  String
  get gitUiTheOperationNeedsReconciliationReviewTheResultingRepositoryOrRemote =>
      'Operatsioon vajab leppimist. Enne selle kordamist vaata üle saadud hoidla või kaugolek.';

  @override
  String get gitUiGitAuthenticationFailedReviewTheCredentialHelperOrUnlockThe =>
      'Git autentimine nurjus. Kontrolli abilist või ava seadistatud võtmerõngas.';

  @override
  String get gitUiSshHostVerificationFailedReviewTheHostIdentityThroughYour =>
      'SSH masina kontroll nurjus. Kontrolli masina identiteeti oma seadistatud SSH tööriistade kaudu.';

  @override
  String get gitUiCommitSigningFailedOrWasCancelledReviewTheSigningKey =>
      'Kirjutamine nurjus või tühistati. Kontrolli signeerimisklahvi, agenti ja seadistatud signeerimisvahendit.';

  @override
  String get gitUiSetARepositoryAuthorNameAndEmailThenReturnTo =>
      'Määrab hoidla autori nime ja e- posti, seejärel naaseb salvestatud sõnumi projekti.';

  @override
  String get gitUiGitRejectedTheReviewedUpdateRefreshAndReviewTheActual =>
      'Git tagasi uuendatud värskendus. Värskenda ja vaata tegelik sihtkoht enne proovimist uuesti.';

  @override
  String get gitUiWorkingOrStagedChangesPreventThisOperationReviewCommitOr =>
      'Töötamine või etapiline muudatused vältida seda operatsiooni. Review, kohustuse või selgesõnaliselt peidab neid.';

  @override
  String get gitUiARequiredGitObjectIsUnavailableReviewShallowOrPartial =>
      'Nõutav git objekt ei ole saadaval. Vaadata üle madalad või osalise hoidla piirid ja tõmmata selgesõnaliselt, kui vaja.';

  @override
  String gitUiGitOperationFailedArg0(String arg0) {
    return 'Git operatsioon nurjus: $arg0';
  }

  @override
  String get gitUiDiagnostics => 'Diagnostika';

  @override
  String get gitUiAuthorizeGitInspection => 'Luba Git inspektsioon...';

  @override
  String get gitUiCopyDiagnostics => 'Koopiadiagnostika';

  @override
  String get gitUiActions => 'Toimingud';

  @override
  String gitUiBranchAtArg0(String arg0) {
    return '$arg0 filiaal';
  }

  @override
  String get gitUiCreatesALocalBranchWithoutCheckingItOut =>
      'Loob kohaliku haru ilma seda kontrollimata.';

  @override
  String gitUiTagArg0(String arg0) {
    return 'Silt $arg0';
  }

  @override
  String gitUiReadOnlySnapshotArg0(String arg0) {
    return 'Ainult lugemisega pilt · $arg0';
  }

  @override
  String get gitUiCherryPickCommits => 'Rakenda kommitid cherry-pick abil';

  @override
  String get gitUiRevertCommits => 'Tühista kohustused';

  @override
  String get gitUiCompareToFullRevisionID => 'Võrdle täieliku versiooni ID- ga';

  @override
  String gitUiTreeComparisonDirectionArg0TheRevisionEnteredHere(String arg0) {
    return 'Puu võrdlussuund: $arg0 → siia sisestatud versioon.';
  }

  @override
  String get gitUiEnterAFullValidObjectID =>
      'Sisesta täielik kehtiv objekti ID.';

  @override
  String gitUiArg0Arg1TreeComparison(String arg0, String arg1) {
    return '$arg0 → $arg1 · puu võrdlus';
  }

  @override
  String gitUiResetArg0ToArg1(String arg0, String arg1) {
    return 'Lähtesta $arg0- iks $arg1';
  }

  @override
  String
  get gitUiMovesHEADCurrentBranchReflogDoesNotRecoverArbitraryUntracked =>
      'Liigutab HEAD-i/praegust haru. Reflog ei taasta suvalist jälgimata või salvestamata sisu.';

  @override
  String get gitUiMoveHEADKeepIndexAndWorkingFiles =>
      'Liiguta HEAD-i; säilita indeks ja tööfailid.';

  @override
  String get gitUiMoveHEADAndReplaceIndexKeepWorkingFiles =>
      'Liiguta HEAD-i ja asenda indeks; säilita tööfailid.';

  @override
  String
  get gitUiReplaceHEADIndexAndTrackedWorkingFilesMayOverwriteObstructing =>
      'Asenda HEAD, indeks ja jälgitavad tööfailid; ette jäävad jälgimata failid võidakse üle kirjutada.';

  @override
  String get gitUiReplaceHEADIndexAndEligibleFilesRefuseIfLocalChanges =>
      'Asenda HEAD, indeks ja sobivad failid; keeldu, kui kohalikud muudatused läheksid kaotsi.';

  @override
  String gitUiResetWithArg0(String arg0) {
    return 'Lähtesta $arg0?';
  }

  @override
  String gitUiArg0Arg1ReviewTheSelectedModeSEffectsBeforeApplying(
    String arg0,
    String arg1,
  ) {
    return '$arg0 → $arg1 Enne kasutamist vaadake üle valitud režiimi mõjud.';
  }

  @override
  String gitUiResetArg0(String arg0) {
    return 'Lähtesta $arg0';
  }

  @override
  String gitUiTargetArg0(String arg0) {
    return 'Sihtmärk $arg0';
  }

  @override
  String get gitUiTagName => 'Sildi nimi';

  @override
  String get gitUiAnnotatedTag => 'Märkusega silt';

  @override
  String get gitUiCryptographicSigning => 'Krüptograafiline allkirjastamine';

  @override
  String get gitUiConfiguredPolicy => 'Seadistatud reegel';

  @override
  String get gitUiSignThisTag => 'Kirjuta see silt alla';

  @override
  String get gitUiDoNotSign => 'Ärge kirjutage alla.';

  @override
  String get gitUiTagMessage => 'Sildisõnum';

  @override
  String get gitUiCreatesTheTagLocallyPublishSelectedTagsExplicitlyInPush =>
      'Loob sildi kohalikult. Avaldab valitud sildid selgesõnaliselt Push review\' s.';

  @override
  String gitUiCompleteTreesArg0Arg1(String arg0, String arg1) {
    return 'Täielik puud: $arg0 → $arg1';
  }

  @override
  String get gitUiNextChangedFilePage => 'Järgmine muudetud faili lehekülg';

  @override
  String get gitUiReadOnlyRepositorySnapshotOpeningAFileNeverChecksOut =>
      'Ainult lugemisega hoidla pilt. Faili avamine ei kontrolli kunagi seda versiooni.';

  @override
  String get gitUiOpenReadOnlyVersion =>
      'Ava ainult lugemiseks mõeldud versioon';

  @override
  String get gitUiRestoreThisPathWaitingForRepositoryStatus =>
      'Taasta see asukoht... · Hoidla oleku ootamine';

  @override
  String get gitUiRestoreThisPath => 'Taasta see tee...';

  @override
  String gitUiHistoryArg0(String arg0) {
    return 'Ajalugu · $arg0';
  }

  @override
  String gitUiRestoreArg0(String arg0) {
    return 'Taasta $arg0?';
  }

  @override
  String gitUiReplaceThisWorkingPathWithRevisionArg0ExistingStagedContent(
    String arg0,
  ) {
    return 'Asendab selle töötee versiooniga $arg0. Säilitatakse olemasolev astmeline sisu.';
  }

  @override
  String get gitUiRestoreWorkingFile => 'Taasta tööfail';

  @override
  String gitUiFileHistoryFollowsRenamesArg0(String arg0) {
    return 'Failide ajalugu järgneb ümbernimetamisele · $arg0';
  }

  @override
  String get gitUiBlameCommittedContent => 'Ridade päritolu · salvestatud sisu';

  @override
  String get gitUiBlame => 'Ridade päritolu…';

  @override
  String gitUiArg0WorkingTree(String arg0) {
    return '$arg0 → Tööpuu';
  }

  @override
  String get gitUiOpenReadOnlyHistoricalFile =>
      'Ava ainult lugemisega seotud ajalooline fail';

  @override
  String get gitUiCompareToCurrentFile => 'Võrreldes aktiivse failiga';

  @override
  String get gitUiCompareToParent => 'Võrreldes vanemaga...';

  @override
  String gitUiCommittedArg0UnsavedEditorContentIsNotPartOfThese(String arg0) {
    return 'Säästmata redaktori sisu $arg0 · ei ole nende annotatsioonide osa';
  }

  @override
  String gitUiHistoryFromArg0(String arg0) {
    return 'Ajalugu $arg0-ist';
  }

  @override
  String get gitUiBoundary => ' · Piir';

  @override
  String gitUiArg0Arg1OriginalLineArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0  $arg1\nAlgne rida $arg2$arg3';
  }

  @override
  String get gitUiPreviousLines => 'Varasemad read';

  @override
  String get gitUiNextLines => 'Järgmised read';

  @override
  String gitUiExplicitApplicationOrderDestinationArg0(String arg0) {
    return 'Selge rakenduse järjekord · sihtkoht $arg0';
  }

  @override
  String get gitUiAddFullCommitObjectID => 'Lisa objekti ID';

  @override
  String get gitUiAddReviewedCommit => 'Lisa ülevaadatud kohustus...';

  @override
  String get gitUiMoveEarlier => 'Liigu varem';

  @override
  String get gitUiMoveLater => 'Liigu hiljem';

  @override
  String get gitUiRemoveFromReviewedSequence => 'Eemalda läbivaadatud jadast';

  @override
  String get gitUiApplyChangesWithoutCreatingCommits =>
      'Muudatuste rakendamine ilma kohustusteta';

  @override
  String get gitUiUseThisExplicitMainlineParentForMergeCommits =>
      'Kasuta see selgesõnaline põhiliini vanem ühendamisel';

  @override
  String get gitUiEmptyOrAlreadyAppliedCommitsMayStopGitForAn =>
      'Tühi või juba rakendatud kohustused võivad peatada Git selgesõnaline vahelejätmine või jätkamise otsus.';

  @override
  String get gitUiRevertInReviewedOrder =>
      'Taaskäivita uuesti läbi vaadatud järjekorras';

  @override
  String get gitUiCherryPickInReviewedOrder =>
      'Kirsiork läbi vaadatud järjekorras';

  @override
  String get gitUiReturnToFiles => 'Tagastamine failidesse';

  @override
  String get gitUiGit => 'Git';

  @override
  String get gitUiCommit => 'Tee sissekanne';

  @override
  String get gitUiBackToCommit => 'Tagasi algusse';

  @override
  String get gitUiSelectAChangeToReview => 'Vali ülevaatatav muudatus';

  @override
  String get gitUiLoadingBranch => 'Haru laadimine...';

  @override
  String get gitUiBranchUnavailable => 'Haru ei ole kättesaadav';

  @override
  String get gitUiUnbornHEAD => 'Sissekandeta HEAD';

  @override
  String gitUiDetachedHEADRevision(String revision) {
    return 'Lahutatud HEAD · $revision';
  }

  @override
  String get gitUiContinueAction => 'Jätka';

  @override
  String get gitUiPick => 'Võta';

  @override
  String get gitUiReword => 'Muuda sõnumit';

  @override
  String get gitUiEdit => 'Muuda';

  @override
  String get gitUiSquash => 'Liida kokku';

  @override
  String get gitUiFixup => 'Liida sõnumita';

  @override
  String get gitUiDrop => 'Jäta välja';

  @override
  String get gitUiAbort => 'Katkesta';

  @override
  String get gitUiSkip => 'Jäta vahele';

  @override
  String get gitUiQuit => 'Välju operatsioonist';

  @override
  String get gitUiSoft => 'Pehme';

  @override
  String get gitUiMixed => 'Segatud';

  @override
  String get gitUiHard => 'Range';

  @override
  String get gitUiKeep => 'Säilita';

  @override
  String get gitUiCreate => 'Loo';

  @override
  String get gitUiApplyStash => 'Rakenda peidetud muudatused';

  @override
  String get gitUiPopStash => 'Rakenda ja edu korral eemalda';

  @override
  String get gitUiDropStashAction => 'Kustuta peidetud muudatused';

  @override
  String get gitUiEditedResult => 'Muudetud tulemus';

  @override
  String get gitUiLeftContent => 'Vasakpoolne sisu';

  @override
  String get gitUiRightContent => 'Õige sisu';

  @override
  String get gitUiDeletePath => 'Kustuta asukoht';

  @override
  String get gitUiSubmoduleCommit => 'Alammoodul seotakse';

  @override
  String get gitUiPresentContent => 'Saadaolev sisu';

  @override
  String get gitUiAbsentContent => 'Puudub';

  @override
  String get gitUiBinaryContent => 'Binaarsisaldus';

  @override
  String get gitUiTooLargeContent => 'Sisu ületab kuvamispiiri';

  @override
  String get gitUiUnavailableContent => 'Mittekättesaadav sisu';

  @override
  String get gitUiGitlinkContent => 'Alammooduli osuti';

  @override
  String get gitUiSymlinkContent => 'Sümbolviit';

  @override
  String get gitUiNoOperation => 'Operatsioon puudub';

  @override
  String get gitUiCherryPickOperation => 'Nopi sissekanne';

  @override
  String get gitUiRevertOperation => 'Pööra sissekanne tagasi';

  @override
  String get gitUiApplyMailboxOperation => 'Plaastri rakendamine';

  @override
  String get gitUiSquashOperation => 'Squash\'i ühendamine';

  @override
  String get gitUiUnmergedOperation => 'Ühendamata indeks';

  @override
  String get gitUiWaitingForPromptPhase => 'Ootab vastust';

  @override
  String get gitUiStoppedPhase => 'Peatatud läbivaatamiseks';

  @override
  String get gitUiCompletedPhase => 'Lõpetatud';

  @override
  String get gitUiFailedPhase => 'Ebaõnnestus';

  @override
  String get gitUiCancelledPhase => 'Tühistatud';

  @override
  String get gitUiUncertainPhase => 'Tulemus nõuab võrdlemist';

  @override
  String gitUiStageVersion(String stage) {
    return 'Konfliktietapp $stage';
  }

  @override
  String get gitUiGitMergePreview => 'Ühendamise eelvaatlus';

  @override
  String get gitUiNormalizedWorking => 'Tööpuu · Git normaliseeritud';

  @override
  String gitUiPercentValue(String value) {
    return '$value protsent';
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
  String get gitUiUtf8Bom => 'UTF-8 baidijärjekorra märgiga (BOM)';

  @override
  String get gitUiUtf8NoBom => 'UTF-8 ilma baidimärgita (BOM)';

  @override
  String get gitUiAddsBom =>
      'See muudatus lisab faili algusesse UTF-8 baidijärjekorra märgi (BOM).';

  @override
  String get gitUiRemovesBom =>
      'Redigeerimine eemaldab faili algusest UTF- 8 baidijärjekorra märgi (BOM).';

  @override
  String get gitUiNoLineTerminators => 'Reaterminaatorid puuduvad';

  @override
  String gitUiLineEndings(String format) {
    return '$format realõpud';
  }

  @override
  String gitUiMixedLineEndings(String formats) {
    return 'Segaliini lõpp ($formats)';
  }

  @override
  String gitUiNoFinalLf(String format) {
    return '$format · ei ole lõplik LF';
  }

  @override
  String gitUiLineEndingChange(String before, String after) {
    return 'Realõpu vorming muutub $before- st $after- iks. Lõikepuhvri tekst võib kasutada originaalfailist erinevaid realõpmeid.';
  }

  @override
  String get gitUiGitFailure =>
      'Kihvt operatsioon nurjus. Vaata allpool esitatud diagnostikat.';

  @override
  String get gitUiAbortInline => 'Katkesta';

  @override
  String get gitUiSkipInline => 'Jäta vahele';

  @override
  String get gitUiQuitInline => 'lõpeta';

  @override
  String get gitUiMergeInline => 'Ühenda';

  @override
  String get gitUiRebaseInline => 'Paiguta ümber';

  @override
  String get gitUiCherryPickInline => 'Nopi sissekanne';

  @override
  String get gitUiRevertInline => 'Pööra sissekanne tagasi';

  @override
  String get gitUiApplyMailboxInline => 'appliedMailbox';

  @override
  String get gitUiSquashInline => 'Liida kokku';

  @override
  String get gitUiUnmergedInline => 'ühendamata';

  @override
  String get gitHostFetch => 'Too';

  @override
  String get gitHostRefreshGitStatus => 'Värskenda žiti olekut';

  @override
  String get gitHostCommitStaged => 'Ennast sisse seatud';

  @override
  String get gitHostGitBranches => 'Git oksad';

  @override
  String get gitHostReviewPush => 'Ülevaatamispush';

  @override
  String get gitHostGit => 'Git';

  @override
  String get gitHostGitOperationsApplyToThisEntireRepositoryAndMay =>
      'Git toimingud kehtivad kogu selle hoidla ja võib käivitada oma konksud, filtrid, voli- ja signeerimistööriistad.';

  @override
  String get gitHostContentUnavailable => 'Sisu ei ole kättesaadav';

  @override
  String get gitHostInitializeRepository => 'Loo Giti hoidla';

  @override
  String get gitHostCloneRepository => 'Klooni hoidla';

  @override
  String get gitHostInitializeHere => 'Siin initsialiseeritakse...';

  @override
  String get gitHostCloneRepository2 => 'Klooni hoidla…';

  @override
  String get gitHostGitLog => 'Git logi';

  @override
  String get gitUiAbsentPlaceholder => 'abv';

  @override
  String get gitUiUnborn => 'sündimata';

  @override
  String gitUiRebasedHistoryRevision(String revision) {
    return 'Ümberpaigutatud ajalugu · $revision';
  }

  @override
  String gitUiCurrentHistoryRevision(String revision) {
    return 'Praegune ajalugu · $revision';
  }

  @override
  String gitUiReplayedCommitRevision(String revision) {
    return 'Uuesti rakendatav sissekanne · $revision';
  }

  @override
  String gitUiIncomingContentRevision(String revision) {
    return 'Saabuv sisu · $revision';
  }

  @override
  String get gitUiContentConflict => 'Sisukonflikt';

  @override
  String get gitUiSubmoduleConflict => 'Alammooduli konflikt';

  @override
  String get gitUiSymlinkConflict => 'Sümboli linkide konflikt';

  @override
  String get gitUiAddAddConflict => 'Lisatud mõlemale poolele';

  @override
  String get gitUiModifyDeleteConflict =>
      'Muudetud/välja jäetud või ümber nimetatud/välja jäetud';

  @override
  String gitUiConflictIdentity(String path, String kind) {
    return '$path · $kind';
  }

  @override
  String get gitUiDiscardUnsavedIndexDraft =>
      'Kas hüljata salvestamata indeksi mustand?';

  @override
  String get gitUiClosingTheIndexEditorDiscardsOnlyItsDraft =>
      'Indeksiredaktori sulgemine hülgab ainult selle mustandi. Indeks ja tööfail jäävad muutmata.';

  @override
  String get gitUiDiscardIndexDraft => 'Hülga indeksi mustand';

  @override
  String get gitUiDiscardUnsavedConflictDraft =>
      'Kas loobuda salvestamata konflikti tulemusest?';

  @override
  String get gitUiClosingTheConflictEditorDiscardsOnlyItsDraft =>
      'Konfliktiredaktori sulgemisel hüljatakse ainult salvestamata tulemuse mustand. Salvestatud tööfaili sisu ja indeks ei muutu.';

  @override
  String get gitUiDiscardConflictDraft => 'Hülga konflikti mustand';

  @override
  String get gitUiOpenCurrentFile => 'Ava praegune fail';

  @override
  String get gitUiPreviousSearchMatch => 'Eelmine otsingutulemus';

  @override
  String get gitUiNextSearchMatch => 'Järgmine otsingutulemus';

  @override
  String gitUiSearchMatchPosition(String current, String count) {
    return 'Tulemus $current/$count';
  }

  @override
  String gitUiSearchResultsLimited(String count) {
    return 'Kuvatakse esimesed $count tulemust. Rohkemate ülevaatamiseks täpsusta otsingut.';
  }

  @override
  String get gitUiRevealRevisionWithoutFilters =>
      'Näita revisjoni ilma filtriteta';

  @override
  String get gitUiRestoreHistoryFilters => 'Taasta ajaloo filtrid';

  @override
  String get gitUiShowAllAffectedFiles => 'Näita kõiki mõjutatud faile';

  @override
  String get gitUiGraphLanes => 'Graafi rajad';

  @override
  String gitUiRebaseArg0OntoArg1(String arg0, String arg1) {
    return 'Paiguta $arg0 ümber alusele $arg1';
  }

  @override
  String get gitUiChangedLine => 'Muudetud rida';

  @override
  String get gitUiCopyHeadRegionIntoIndexDraft =>
      'Kopeeri HEAD-i piirkond indeksi mustandisse';

  @override
  String get gitUiCopyWorkingRegionIntoIndexDraft =>
      'Kopeeri tööfaili piirkond indeksi mustandisse';

  @override
  String get gitUiUpdatingConflictRegions => 'Konfliktipiirkondade uuendamine';

  @override
  String gitUiRemainingConflictMarkers(String count) {
    return 'Konfliktimarkeritega tulemuspiirkondi: $count';
  }

  @override
  String get gitUiIgnoreLeftRegion => 'Eira vasakpoolset soovitust';

  @override
  String get gitUiIgnoreRightRegion => 'Eira parempoolset soovitust';

  @override
  String get gitUiIndexAppliedNewerDraftPreserved =>
      'Esitatud mustand kirjutati indeksisse. Uuem tekst on endiselt selles redaktoris. Enne selle rakendamist laadi praegused versioonid uuesti ja vaata üle.';

  @override
  String get gitUiNewerConflictDraftRetained =>
      'Esitatud tulemus salvestati. Uuem tulemuse mustand on endiselt salvestamata.';

  @override
  String get gitUiNoFileHistoryForThisPathAndRevision =>
      'Selle tee ja revisjoni kohta pole failiajalugu.';

  @override
  String get gitUiReviewSavedIndexAndKeepDraft =>
      'Vaata salvestatud indeks üle ja säilita mustand';

  @override
  String get gitUiIndexSourcesChangedSinceApply =>
      'Salvestatud indeks või selle allikad on muutunud. Uuem mustand säilitatakse; vaata need muudatused enne rakendamist eraldi üle.';

  @override
  String get gitUiReviewSavedMessage => 'Vaata salvestatud sõnum üle';

  @override
  String get gitUiSavedMessage => 'Salvestatud sõnum';

  @override
  String get gitUiKeepThisMessage => 'Säilita see sõnum';

  @override
  String get gitUiUseSavedMessage => 'Kasuta salvestatud sõnumit';

  @override
  String get gitUiCommitDraftChangedInAnotherWindow =>
      'Seda sõnumit muudeti teises aknas. Enne asendamist vaata salvestatud sõnum üle.';

  @override
  String get gitUiDiscardUnsavedCommitMessages =>
      'Kas loobuda salvestamata commit’i sõnumitest?';

  @override
  String get gitUiMessagesCouldNotBeSavedStayInThisWindow =>
      'Sõnumid, mida ei saanud salvestada, on endiselt selles aknas. Nendest loobumine ei muuda salvestatud versioone.';

  @override
  String get gitUiDiscardCommitMessages => 'Loobu sõnumitest';

  @override
  String get gitUiRemoveFilter => 'Eemalda filter';

  @override
  String get gitUiNoCommitsYet => 'Kinnitusi veel pole';

  @override
  String get gitUiNativeMenuUnavailable =>
      'Süsteemne menüüteenus pole saadaval. Proovi uuesti.';

  @override
  String get gitWorkspaceRootRequired =>
      'Git’i kasutamiseks selles tööruumis ava hoidla tööpuu juurkataloog.';

  @override
  String gitLocalTrackingDescription(
    String upstream,
    String ahead,
    String behind,
  ) {
    return '$upstream · $ahead ees, $behind taga. Kohalikult teadaolev kaugharu jälgimisteave; mitte serveri reaalajas kontroll.';
  }

  @override
  String get gitUiCommitter => 'Kinnitaja';

  @override
  String get gitUiStageSelectedLines => 'Lisa valitud read indeksisse';

  @override
  String get gitUiUnstageSelectedLines => 'Eemalda valitud read indeksist';

  @override
  String get gitUiEditIndexInThreeWayView =>
      'Muuda indeksit kolme poole vaates…';

  @override
  String get gitUiViewCommitDetails => 'Vaata kinnituse üksikasju…';

  @override
  String get gitUiCopyCommitHash => 'Kopeeri kinnituse räsi';

  @override
  String get gitUiCommitHash => 'Kinnituse räsi';

  @override
  String get gitUiCommitReferences => 'Viited';

  @override
  String get gitUiCopyCommitMessage => 'Kopeeri kinnituse sõnum';

  @override
  String get gitUiSelectAnotherCommit => 'Vali sissekanne';

  @override
  String get gitUiGitLog => 'Git logi';

  @override
  String get gitUiOperationsRequireTrust =>
      'Giti toimingud nõuavad tööruumi usaldamist.';

  @override
  String get gitUiTrustWorkspace => 'Usalda tööruumi';

  @override
  String get gitUiCloseOtherTabs => 'Sulge teised vahelehed';

  @override
  String get gitUiCloseAllTabs => 'Sule kõik vahelehed';

  @override
  String get gitUiFileUnchanged => 'Muutmata';

  @override
  String get gitUiFileAdded => 'Lisatud';

  @override
  String get gitUiFileModified => 'Muudetud';

  @override
  String get gitUiFileDeleted => 'Kustutatud';

  @override
  String get gitUiFileRenamed => 'Ümber nimetatud';

  @override
  String get gitUiFileCopied => 'Kopeeritud';

  @override
  String get gitUiFileConflicted => 'Konfliktis';

  @override
  String get gitUiFileIgnored => 'Eiratud';

  @override
  String get gitUiFileTypeChanged => 'Tüüp muudetud';

  @override
  String gitUiFileStatusStaged(String status) {
    return '$status, indeksis';
  }

  @override
  String gitUiFileStatusUnstaged(String status) {
    return '$status, indeksisse lisamata';
  }

  @override
  String gitUiFileStatusHistorical(String status) {
    return '$status selles commit’is';
  }

  @override
  String get gitUiSelectAnotherBranch => 'Vali haru';

  @override
  String get selectInstance => 'Vali eksemplar';

  @override
  String get referenceScope => 'Ulatus';

  @override
  String get referenceNoActiveDocument => 'Aktiivne dokument puudub';

  @override
  String get referenceNoResults => 'Viiteid ei leitud';

  @override
  String gitUiDirectoryChanges(
    String immediate,
    String descendant,
    String deleted,
  ) {
    return 'Giti muudatused: $immediate otse selles kaustas, $descendant alamkaustades; $deleted kustutatud. Vaata teid Giti muudatuste vaates.';
  }

  @override
  String get gitUiHideSidebarPanel => 'Peida külgpaneel';

  @override
  String get gitUiShowSidebarPanel => 'Kuva külgpaneel';

  @override
  String get audio => 'Helisalvestis';

  @override
  String get audioRemotePermission => 'Kas lubada väline heli?';

  @override
  String get audioAllowForDocument => 'Luba selles dokumendis';

  @override
  String get audioRetry => 'Proovi heli uuesti esitada';

  @override
  String get audioPause => 'Peata ajutiselt';

  @override
  String get audioPlay => 'Esita';

  @override
  String get audioPlaybackFailure =>
      'Heli esitamine ebaõnnestus. Kontrolli faili, ühendust või koodekit ja proovi uuesti.';

  @override
  String get audioPosition => 'Esituskoht';

  @override
  String get audioUnmute => 'Lülita heli sisse';

  @override
  String get audioMute => 'Vaigista';

  @override
  String get audioVolume => 'Helitugevus';

  @override
  String get audioPlaybackRate => 'Esituskiirus';

  @override
  String get audioLoop => 'Korda esitust';

  @override
  String get insertAudio => 'Lisa heli';

  @override
  String get audioFile => 'Vali helifail';

  @override
  String get audioUrl => 'Heli HTTPS-aadress';

  @override
  String get audioStaleTarget => 'Algne dokument on muutunud. Heli ei lisatud.';

  @override
  String get audioMarkup => 'Heli HTML-märgendus';

  @override
  String get speech => 'Kõnesüntees';

  @override
  String get readAloud => 'Loe ette';

  @override
  String get speechProvider => 'Kõnesünteesi teenusepakkuja';

  @override
  String get speechSystem => 'Süsteemi kõnesüntees';

  @override
  String get speechModel => 'Kõnesünteesimudel';

  @override
  String get speechVoice => 'Hääl';

  @override
  String get speechLanguage => 'Kõnesünteesi keel';

  @override
  String get speechSpeed => 'Sünteesikiirus';

  @override
  String get speechPitch => 'Häälekõrgus';

  @override
  String get speechRefresh => 'Otsi sünteesimootoreid ja hääli';

  @override
  String get speechCredentialStoreUnavailable =>
      'BusyMark ei saanud turvalisele mandaaditeenusele juurde pääseda.';

  @override
  String get speechCredentialKeyInvalid =>
      'Sisesta kehtiv kõnesünteesi API-võti.';

  @override
  String get speechCredentialKeyRequired =>
      'Enne kõnesünteesi taotlemist salvesta kõne seadetes teenusepakkuja kehtiv API-võti.';

  @override
  String get speechScope => 'Ettelugemise ulatus';

  @override
  String get speechSelection => 'Valik';

  @override
  String get speechBlock => 'Praegune plokk';

  @override
  String get speechSection => 'Praegune jaotis';

  @override
  String get speechDocument => 'Kogu dokument';

  @override
  String get speechOmissions => 'Väljajäetud sisu';

  @override
  String get speechNoText => 'Selles osas pole etteloetavat teksti.';

  @override
  String get speechCloudConsent =>
      'Kuvatud tekst saadetakse valitud pilveteenuse pakkujale. Tasu võib rakenduda ka päringu tühistamisel.';

  @override
  String get speechSample => 'Loo häälenäidis';

  @override
  String get speechSampleText =>
      'See on lühike BusyMarki häälenäidis. Lugemiskiirus ja hääl vastavad valitud kõnesünteesi seadetele.';

  @override
  String get speechUnavailable => 'Valitud kõnesünteesimootor pole saadaval.';

  @override
  String get speechSynthesizing => 'Heli sünteesimine';

  @override
  String get speechSaveAudio => 'Salvesta heli';

  @override
  String get speechGenerated => 'Sünteesitud ettelugemine';

  @override
  String get speechHeadings => 'Loe pealkirjad ette';

  @override
  String get speechCodeBlocks => 'Loe koodiplokid ette';

  @override
  String get speechInlineCode => 'Loe tekstisisene kood ette';

  @override
  String get speechTables => 'Loe tabelid ette';

  @override
  String get speechQuotes => 'Loe tsitaadid ette';

  @override
  String get speechImages => 'Loe pildikirjeldused ette';

  @override
  String get speechFootnotes => 'Loe allmärkused ette';

  @override
  String get speechLinks => 'Lingid';

  @override
  String get speechLinksLabel => 'Loe lingitekstid ette';

  @override
  String get speechLinksUrl => 'Loe lingitekstid ja aadressid ette';

  @override
  String get speechLinksSkip => 'Jäta lingid vahele';

  @override
  String get speechBlockPause => 'Lõigupaus millisekundites';

  @override
  String get speechSectionPause => 'Pealkirjapaus millisekundites';

  @override
  String get speechFilename => 'Loodud heli failinimi';

  @override
  String get speechWav => 'WAV-helifail';

  @override
  String get speechCancelJob => 'Tühista süntees';

  @override
  String get speechStop => 'Lõpeta ettelugemine';

  @override
  String get speechUnknownLocality =>
      'Valitud süsteemihääl võib kasutada võrguteenust. Kas lubada sellel kuvatud tekst ette lugeda?';

  @override
  String get speechLocalOnly => 'Kohalik kõnesüntees';

  @override
  String get speechCloud => 'Kõnesüntees pilves';

  @override
  String get speechStyle => 'Kõnestiil';

  @override
  String get speechPiperModel => 'Piperi häälemudel (.onnx)';

  @override
  String get speechPiperImport => 'Vali Piperi mudel';

  @override
  String get speechAudioReady =>
      'Heli on esitamiseks või salvestamiseks valmis.';

  @override
  String get speechReadComplete => 'Ettelugemine on lõppenud.';

  @override
  String get speechProgress => 'Sünteesi edenemine';

  @override
  String get speechTaskDone => 'Lõpetatud ülesanne.';

  @override
  String get speechTaskOpen => 'Lõpetamata ülesanne.';

  @override
  String get speechMathOmitted => 'Matemaatikavalemid';

  @override
  String get speechMediaOmitted => 'Olemasolev meedia';

  @override
  String get speechHiddenOmitted => 'Peidetud või toetamata sisu';

  @override
  String get speechSelectionUnmapped =>
      'Osa valitud tekstist ei saanud kindlalt lähtekohaga seostada.';

  @override
  String resourceInstalledSize(String size) {
    return 'Paigaldatud · $size';
  }

  @override
  String get resourceUpdate => 'Uuenda';

  @override
  String get resourceRepair => 'Paigalda uuesti';

  @override
  String get resourceIncompatible => 'Vigane või ühildumatu paigaldus';

  @override
  String get resourceLicenseAndSource => 'Litsents ja allikas';

  @override
  String get speechPiperInstall => 'Paigalda Piperi hääl';

  @override
  String get speechPreviousSegment => 'Eelmine tekstilõik';

  @override
  String get speechNextSegment => 'Järgmine tekstilõik';

  @override
  String get diagnosticMarkdownAudioInvalidStructure =>
      'Kontrolli, et audio-elemendil oleks lõpumärgend ja iga source-element oleks vahetult audio-elemendi sees.';

  @override
  String get diagnosticMarkdownAudioInvalidAttribute =>
      'Kontrolli audio atribuudi väärtust. Preload lubab väärtusi none, metadata ja auto. Crossorigin lubab väärtusi anonymous ja use-credentials.';

  @override
  String get diagnosticWritersideAudioUnsupported =>
      'Writerside ei toeta interaktiivset heli märgendust. Paiguta salvestis ressursikausta ja lisa ressursi link.';

  @override
  String get audioChooseFile => 'Vali helifail';

  @override
  String get audioNoteAttachment => 'Helifail lisatakse märkme manusena.';

  @override
  String get audioFilePermission => 'Luba sellele helifailile juurdepääs';

  @override
  String get audioInvalidUrl =>
      'Sisesta kehtiv HTTPS-aadress ilma sisselogimisandmeteta.';

  @override
  String get audioInvalidMarkup => 'Sisesta üks täielik HTML-i audio-element.';

  @override
  String get audioCannotResolve =>
      'See helifail asub väljaspool dokumendile lubatud kausta või pole saadaval.';

  @override
  String get audioExternalOpen => 'Ava heli teises rakenduses';

  @override
  String get audioShowFolder => 'Kuva kaustas';

  @override
  String get audioRemove => 'Eemalda heli';

  @override
  String get speechProviderPricing => 'Teenusepakkuja hinnakiri';

  @override
  String get speechBillingUncertain =>
      'Eelmine päring võis olla tasuline. Enne uuesti proovimist kontrolli teenusepakkuja kasutusandmeid.';

  @override
  String get speechNoUsage =>
      'Teenusepakkuja ei esitanud täielikke kasutusandmeid.';

  @override
  String get speechReportedUsage => 'Teenusepakkuja esitatud kasutusandmed';

  @override
  String speechInputCharacters(int count) {
    return '$count sisendmärki';
  }

  @override
  String speechInputTokens(int count) {
    return '$count sisendtokenit';
  }

  @override
  String speechOutputTokens(int count) {
    return '$count väljundtokenit';
  }

  @override
  String get audioOptions => 'Valikud';

  @override
  String get apiKeyChecking => 'API-võtme kontrollimine…';

  @override
  String get apiKeyNotConfigured => 'API-võti on seadistamata';

  @override
  String get apiKeyConfigured => 'API-võti on seadistatud';

  @override
  String get apiKeyUnavailable => 'Salvestatud API-võtmele ei pääse ligi';

  @override
  String get apiKeyShared =>
      'Tehisaru ja kõnesüntees kasutavad sama API-võtit.';

  @override
  String get apiKeySaveFailed =>
      'BusyMark ei saanud API-võtit turvaliselt salvestada.';

  @override
  String get apiKeyRemoveFailed =>
      'BusyMark ei saanud salvestatud API-võtit eemaldada.';

  @override
  String get aiOpenSettings => 'Ava tehisaru seaded';

  @override
  String get aiSharedContentPreview => 'Muudetav ja tehisaruga jagatav sisu';

  @override
  String aiInstructionTooLong(int max) {
    return 'Kasuta juhises kuni $max tähemärki.';
  }

  @override
  String get speechNarrationPreview => 'Etteloetava teksti eelvaade';

  @override
  String get speechProviderNotConfigured =>
      'See kõnesünteesi teenusepakkuja on seadistamata.';

  @override
  String get openSpeechSettings => 'Ava kõnesünteesi seaded';

  @override
  String speechModelDiscoveryIssue(String reason) {
    return 'Mudelite otsing nurjus: $reason';
  }

  @override
  String speechVoiceDiscoveryIssue(String reason) {
    return 'Häälte otsing nurjus: $reason';
  }

  @override
  String get speechDiscoveryNoModels =>
      'Ühilduvaid kõnesünteesi mudeleid ei leitud.';

  @override
  String get speechDiscoveryNoVoices => 'Hääli pole saadaval.';

  @override
  String get speechDiscoveryInvalidResponse =>
      'Teenusepakkuja tagastas vigase otsinguvastuse.';

  @override
  String get speechDiscoveryPagination =>
      'Teenusepakkuja tagastas vigase leheküljeteabe.';

  @override
  String get speechDiscoveryTimeout => 'Otsingu päring aegus.';

  @override
  String get speechDiscoveryCredentialRejected =>
      'Teenusepakkuja lükkas API-võtme tagasi.';

  @override
  String get speechDiscoveryRateLimit =>
      'Teenusepakkuja päringupiir või kasutuskvoot on täis.';

  @override
  String get speechDiscoveryUnavailable =>
      'Teenusepakkuja ei ole praegu saadaval.';

  @override
  String get speechDiscoveryResponseTooLarge =>
      'Otsinguvastus ületas lubatud mahu.';

  @override
  String get speechProviderChecking =>
      'Kõnesünteesi teenusepakkuja kontrollimine…';

  @override
  String get speechProviderUnverified =>
      'Teenusepakkujat pole veel kontrollitud.';

  @override
  String get speechDiscoveryComplete =>
      'Kõnesünteesi võimalused on tuvastatud.';
}
