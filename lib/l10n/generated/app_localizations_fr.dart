// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment, deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get bookmarks => 'Signets';

  @override
  String get addBookmark => 'Ajouter un signet';

  @override
  String get bookmarkListNew => 'Nouvelle liste de signets';

  @override
  String get bookmarkEdit => 'Modifier le signet';

  @override
  String get bookmarkList => 'Liste de signets';

  @override
  String get bookmarkDefault => 'Liste de signets par défaut';

  @override
  String get bookmarkGeneral => 'Général';

  @override
  String get bookmarkDescription => 'Description (facultative)';

  @override
  String get addAction => 'Ajouter';

  @override
  String get bookmarkNameConflict => 'Une liste de ce nom existe déjà.';

  @override
  String bookmarkLine(int line) {
    return 'Ligne $line';
  }

  @override
  String get resourceName => 'Nom';

  @override
  String get refreshAction => 'Actualiser';

  @override
  String get moveUp => 'Monter';

  @override
  String get moveDown => 'Descendre';

  @override
  String get unresolved => 'Non résolu';

  @override
  String get bookmarkPosition => 'Marquer la position';

  @override
  String get bookmarkSetDefault => 'Définir par défaut';

  @override
  String get bookmarkGoTo => 'Aller au signet';

  @override
  String get bookmarkDetails => 'Détails du signet';

  @override
  String get bookmarkCreated => 'Création';

  @override
  String get bookmarkUpdated => 'Mise à jour';

  @override
  String get bookmarkDateUnknown => 'Non enregistrée';

  @override
  String get bookmarkTarget => 'Cible';

  @override
  String get editAction => 'Modifier';

  @override
  String get bookmarkChange => 'Modifier la cible';

  @override
  String get bookmarkRemove => 'Supprimer le signet';

  @override
  String get bookmarkRemoveMissing => 'Supprimer les signets manquants';

  @override
  String get bookmarkUnavailable => 'Indisponible';

  @override
  String get bookmarkCopy => 'Copier vers une liste';

  @override
  String get bookmarkFailure => 'Impossible de mettre à jour les signets.';

  @override
  String get bookmarkAdded => 'Signet ajouté';

  @override
  String get bookmarkSearch => 'Rechercher des signets';

  @override
  String get clipboardView => 'Afficher';

  @override
  String get clipboardAddExisting => 'Ajouter à un élément existant';

  @override
  String get clipboardMarkdownFile => 'Fichier Markdown';

  @override
  String get clipboardNote => 'Note Nextcloud';

  @override
  String get clipboardTopic => 'Rubrique Writerside';

  @override
  String get clipboardProject => 'Projet Writerside';

  @override
  String get clipboardCopy => 'Copier dans le presse-papiers';

  @override
  String get clipboardRemove => 'Retirer de l’historique';

  @override
  String get clipboardPosition => 'Position d’insertion';

  @override
  String get clipboardBeginning => 'Début';

  @override
  String get clipboardEnd => 'Fin';

  @override
  String get clipboardBrowse => 'Parcourir…';

  @override
  String get searchClipboard =>
      'Rechercher dans l’historique du presse-papiers';

  @override
  String get saveAsEllipsis => 'Enregistrer sous…';

  @override
  String get shortcutSaveAsDescription =>
      'Enregistrer le document Markdown actuel dans un nouvel emplacement';

  @override
  String get documentSaved => 'Enregistré';

  @override
  String get documentModified => 'Modifié';

  @override
  String get documentSaving => 'Enregistrement…';

  @override
  String get documentNotSaved => 'Non enregistré';

  @override
  String get documentSaveFailed => 'Échec de l’enregistrement';

  @override
  String get documentSaveConflict => 'Conflit';

  @override
  String get documentFileMissing => 'Fichier manquant';

  @override
  String get documentSaveUnverified => 'État du fichier inconnu';

  @override
  String get documentSavedLocally => 'Enregistré localement';

  @override
  String get documentSyncPending => 'Synchronisation en attente';

  @override
  String get documentSyncFailed => 'Échec de la synchronisation';

  @override
  String get saveAsSeparateMarkdown =>
      'Choisissez un fichier Markdown distinct qui n’est pas déjà ouvert.';

  @override
  String get notesNewFromRetainedText =>
      'Nouvelle note à partir du texte conservé';

  @override
  String get notesAccountThrottled =>
      'Nextcloud demande une pause. Attendez avant de relancer la connexion.';

  @override
  String get notesSettingsRefreshing =>
      'Actualisation de Notes après confirmation des paramètres';

  @override
  String get notesExportOperationFailed =>
      'L’export a échoué avant publication. Vérifiez la source et la destination, puis réessayez.';

  @override
  String get notesRecoveryCreatedNotOpened =>
      'La note récupérée est enregistrée, mais son ouverture a échoué. Réglez les modifications en attente dans l’éditeur ou les propriétés, puis ouvrez cette note.';

  @override
  String get notesSettingsPendingNotes =>
      'Des notes en attente, conflits ou créations incertaines bloquent ce changement. Synchronisez ou examinez-les dans Notes, puis réessayez ce brouillon conservé.';

  @override
  String get notesSettingsPendingAttachments =>
      'Des opérations de pièces jointes bloquent ce changement. Examinez-les dans Notes, puis réessayez ce brouillon de paramètres conservé.';

  @override
  String get notesAccountServerAddress =>
      'Utilisez l’adresse HTTPS canonique de Nextcloud et relancez la connexion. L’adresse ou la redirection n’a pas pu être vérifiée.';

  @override
  String get notesAccountUnsupported =>
      'Notes est indisponible ou son API incompatible. Activez Nextcloud Notes avec l’API majeure 1, mineure 4 ou ultérieure.';

  @override
  String get notesAccountAuthorizeAgain =>
      'Nextcloud a refusé les identifiants. Autorisez à nouveau ce compte ou reconnectez-le.';

  @override
  String get notesAccountCheckForbidden =>
      'Nextcloud a interdit la vérification des fonctionnalités Notes. Demandez son autorisation à l’administrateur, puis réessayez.';

  @override
  String get notesAccountMalformed =>
      'La réponse Nextcloud n’a pas pu être vérifiée. Vérifiez l’installation du serveur, puis relancez la connexion.';

  @override
  String get notesAccountTimedOut =>
      'La connexion a expiré. Relancez-la et terminez l’autorisation dans le navigateur.';

  @override
  String get notesAccountBrowserUnavailable =>
      'Impossible d’ouvrir le navigateur système. Vérifiez le navigateur par défaut, puis relancez la connexion.';

  @override
  String get notesAccountNetwork =>
      'Nextcloud est injoignable. Vérifiez la connexion et le serveur, puis réessayez.';

  @override
  String get notesAccountRejected =>
      'Nextcloud a refusé la demande de fonctionnalités. Vérifiez l’accès avec l’administrateur, puis réessayez.';

  @override
  String get notesAccountFailed =>
      'La configuration du compte a échoué. Réessayez de vous connecter.';

  @override
  String get notesTransferSourceChanged =>
      'La source a changé depuis son examen. Examinez le fichier actuel ou créez un nouvel instantané avant de réessayer.';

  @override
  String get notesTransferUnreadable =>
      'Impossible de lire la source. Vérifiez l’accès au fichier ou au dossier, puis examinez-la à nouveau.';

  @override
  String get notesTransferInvalidSnapshot =>
      'Instantané invalide ou incompatible. Choisissez un instantané BusyMark Notes valide ou une source Markdown.';

  @override
  String get notesTransferMediaLimit =>
      'Les médias dépassent la limite d’importation. Réduisez ceux de l’élément concerné avant de le réexaminer.';

  @override
  String get notesTransferUnsafeSource =>
      'La source contient un chemin non sûr. Choisissez des fichiers dans le dossier source, puis réexaminez-les.';

  @override
  String get notesTransferDestination =>
      'Impossible d’écrire l’export. Vérifiez l’accès et l’espace libre à destination, puis réessayez.';

  @override
  String get notesTransferOperationFailed =>
      'Le transfert a échoué. Examinez les éléments concernés et réessayez. Les éléments déjà importés restent enregistrés.';

  @override
  String get notesExportPublishedWithOmissions =>
      'Export disponible avec des omissions';

  @override
  String get notesBatchUnchanged =>
      'Les valeurs demandées étaient déjà définies.';

  @override
  String get notesBatchReadOnly =>
      'Cette note est en lecture seule. Ses propriétés protégées ne peuvent pas changer ; le favori reste modifiable.';

  @override
  String get notesBatchReviewChanged =>
      'Cette note a changé depuis son examen. Examinez son état actuel avant de réappliquer l’action.';

  @override
  String get notesBatchMissing =>
      'Cette note n’est plus disponible. Actualisez la liste et vérifiez les cibles.';

  @override
  String get notesBatchStorage =>
      'Échec de l’enregistrement local. Vérifiez le stockage et réessayez cet élément ; les éléments réussis restent enregistrés.';

  @override
  String get notesBatchDeleteHelp =>
      'BusyMark vérifie et supprime chaque note séparément. Les notes présentes sur le serveur nécessitent une connexion.';

  @override
  String get notesBatchDeleteHistoryFailed =>
      'BusyMark n’a pas pu enregistrer la note dans l’historique local. La note a été conservée.';

  @override
  String get notesBatchDeleteUncertain =>
      'Nextcloud n’a pas confirmé la suppression. Actualisez et vérifiez cette note avant de réessayer.';

  @override
  String get notesRemoteReviewChanged =>
      'La note du serveur a changé. Votre brouillon de fusion est conservé. Examinez la comparaison actualisée et choisissez à nouveau la résolution.';

  @override
  String get notesReviewRemote => 'J’ai examiné la version actuelle du serveur';

  @override
  String get wsModuleCapsNotPublished =>
      'La casse du module n’est pas publiée.';

  @override
  String get wsTitleOverridesAction => 'Titres de l’instance et du sommaire…';

  @override
  String get wsHeadingNotPublished => 'Non publié par ce générateur.';

  @override
  String get wsMarkdownInstanceTitleLimitation =>
      'Le constructeur fixé ne publie pas les titres par instance des sujets Markdown. Le balisage existant est conservé ; consultez la source.';

  @override
  String get wsTopicIdentity => 'ID du sujet';

  @override
  String get wsElementAnchor => 'Ancre de l’élément';

  @override
  String get wsHeadingText => 'Texte du titre';

  @override
  String get wsDefaultTitle => 'Titre par défaut';

  @override
  String get wsTopicNavigation => 'Navigation du sujet';

  @override
  String get wsHeadingOptions => 'Attributs du titre';

  @override
  String get wsDocumentOptions => 'Paramètres du document';

  @override
  String get wsSettingsPresent => 'Paramètres explicites présents';

  @override
  String get wsTitleOverrideExplanation =>
      'Remplace le titre publié ; le texte du titre reste inchangé.';

  @override
  String get wsIgnoreVariables => 'Traiter les variables littéralement';

  @override
  String get wsIgnoreVariablesExplanation =>
      'Si activé, le texte ressemblant à une variable n’est pas substitué.';

  @override
  String get wsInstanceSelection => 'Instances d’aide';

  @override
  String get wsInstanceExplanation =>
      'Sélectionnez les sorties d’aide par noms, groupes, listes, exclusions ou expressions.';

  @override
  String get wsFilterExplanation =>
      'Filtre le contenu réutilisable selon des critères ; ne sélectionne pas une instance d’aide.';

  @override
  String get wsContextHelp => 'ID d’aide contextuelle';

  @override
  String get wsCapitalization => 'Casse';

  @override
  String get wsLibraryTopic => 'Sujet de bibliothèque';

  @override
  String get wsLastModified => 'Dernière modification';

  @override
  String get wsMissingTopicHeading =>
      'Aucun H1 de sujet. Ajoutez-le dans la source.';

  @override
  String get wsMultipleTopicHeadings =>
      'Le premier H1 définit le titre du sujet. Les autres H1 sont des titres distincts.';

  @override
  String get wsTopicIdentityMismatch =>
      'L’id racine diffère de l’ID issu du nom du fichier. Utilisez Renommer le fichier du sujet ou consultez la source.';

  @override
  String get wsUnsupportedProperties =>
      'Les attributs non pris en charge sont conservés. Consultez-les dans la source.';

  @override
  String get wsGeneratedAnchor =>
      'Ancre générée ; saisir une valeur crée un remplacement.';

  @override
  String get wsHeadingBuilderLimitation =>
      'Le constructeur fixé ne publie pas les attributs H1. Ils appartiennent au titre, pas à la racine XML.';

  @override
  String get closeOtherTabs => 'Fermer les autres onglets';

  @override
  String get tocTopicFromTemplate => 'Sujet à partir d’un modèle...';

  @override
  String get tocSaveAsTemplate => 'Enregistrer comme modèle';

  @override
  String get tocTemplateDialog => 'Créer un sujet à partir d’un modèle';

  @override
  String get tocTemplatesEditor => 'Modèles de fichiers et de code';

  @override
  String get tocEditTemplates => 'Modifier les modèles...';

  @override
  String get tocCreateCustomTemplate => 'Créer un modèle personnalisé...';

  @override
  String get tocTemplateCreated => 'Modèle créé';

  @override
  String get tocTemplateDefault => 'Par défaut';

  @override
  String get tocTemplateCustom => 'Personnalisés';

  @override
  String get tocTemplateFilename => 'Nom du fichier :';

  @override
  String get tocTemplateMarkdown => 'Markdown (.md)';

  @override
  String get tocTemplateXml => 'XML (.topic)';

  @override
  String get tocTemplatesInternal => 'Internes';

  @override
  String get tocTemplateUnnamed => 'Sans nom';

  @override
  String get tocTemplateNew => 'Nouveau modèle...';

  @override
  String get tocTemplateName => 'Nom :';

  @override
  String get tocTemplateExtension => 'Extension :';

  @override
  String get tocTemplateLoadError =>
      'Impossible de charger les modèles. Les modèles existants n’ont pas été modifiés.';

  @override
  String get tocTemplateSaveError =>
      'Impossible d’enregistrer les modèles. Vos modifications sont toujours disponibles ici.';

  @override
  String get tocTemplateConflict =>
      'Les modèles ont changé dans une autre fenêtre. Annulez et rouvrez l’éditeur.';

  @override
  String get tocTemplateDuplicateName =>
      'Un modèle portant ce nom et cette extension existe déjà.';

  @override
  String get tocTemplateFormat => 'Format :';

  @override
  String get tocTemplateReset => 'Réinitialiser';

  @override
  String get tocTemplateRetry => 'Réessayer';

  @override
  String tocRemoveElementsDialog(int count) {
    return 'Retirer $count éléments de la table des matières';
  }

  @override
  String get tocRemoveElementsRetainFiles =>
      'Les fichiers source associés à ces éléments de la table des matières ne seront pas supprimés.';

  @override
  String get tocOk => 'OK';

  @override
  String get tocSelectExistingTopic =>
      'Sélectionner un sujet à ajouter à l’instance actuelle';

  @override
  String get tocGroupName => 'Nom du groupe';

  @override
  String get tocMoveLineUp => 'Déplacer la ligne vers le haut';

  @override
  String get tocMoveLineDown => 'Déplacer la ligne vers le bas';

  @override
  String get tocEmptyMdTopic => 'Sujet MD vide';

  @override
  String get tocEmptyXmlTopic => 'Sujet XML vide';

  @override
  String get tocCopySpecial => 'Copie spéciale';

  @override
  String tocCopyFileName(String name) {
    return 'Nom du fichier du sujet \'$name\'';
  }

  @override
  String get tocCopyFilePath => 'Chemin du fichier du sujet';

  @override
  String tocCopyTopicTitle(String title) {
    return 'Titre du sujet \'$title\'';
  }

  @override
  String tocCopyElementId(String id) {
    return 'ID de l’élément de la table des matières \'$id\'';
  }

  @override
  String get tocCopyFileNameUnavailable => 'Nom du fichier du sujet';

  @override
  String get tocCopyTopicTitleUnavailable => 'Titre du sujet';

  @override
  String get tocCopyElementIdUnavailable =>
      'ID de l’élément de la table des matières';

  @override
  String get tocEditTitleAction => 'Modifier le titre...';

  @override
  String get tocEditTitleDialog => 'Modifier le titre';

  @override
  String get tocRemoveElementAction =>
      'Retirer l’élément de la table des matières...';

  @override
  String get tocSetHomePage => 'Définir comme page d’accueil';

  @override
  String tocGoToElement(String fileName) {
    return 'Accéder à l’élément de la table des matières dans « $fileName »';
  }

  @override
  String get tocSynchronize =>
      'Synchroniser la table des matières et l’éditeur';

  @override
  String get tocEmptyGroupAction => 'Groupe vide';

  @override
  String get tocNewEmptyGroup => 'Nouveau groupe vide';

  @override
  String get tocGroupAction => 'Grouper';

  @override
  String get tocNewGroup => 'Nouveau groupe';

  @override
  String get tocSortChildren =>
      'Trier les sujets enfants par ordre alphabétique';

  @override
  String get tocLinkTopicFiles =>
      'Lier des fichiers de sujets à la table des matières...';

  @override
  String get addLocalMarkdownFiles => 'Ajouter des fichiers Markdown locaux';

  @override
  String get tocTitleField => 'Titre dans la table des matières:';

  @override
  String get tocTopicTitleField => 'Titre du sujet:';

  @override
  String get tocAdvancedSettings => 'Paramètres avancés';

  @override
  String tocInstanceTitleField(String instanceId) {
    return 'Titre pour « $instanceId »:';
  }

  @override
  String get tocOnlyTitleField => 'Titre propre à la table des matières:';

  @override
  String get tocInstanceTitleExplanation =>
      'Utilisé uniquement pour l’instance actuelle. Hérité par défaut du titre du sujet.';

  @override
  String get tocOnlyTitleExplanation =>
      'Utilisé uniquement dans la table des matières. Hérité par défaut du titre du sujet ou du titre propre à l’instance, s’il est défini. Les titres sont expliqués';

  @override
  String get tocTitleDocumentationLink => 'ici';

  @override
  String get tocFindUsages => 'Rechercher';

  @override
  String get tocRefactorMenu => 'Refactoriser';

  @override
  String get tocSafeDelete => 'Suppression sécurisée';

  @override
  String get tocDuplicate => 'Dupliquer';

  @override
  String get tocDuplicateFilename => 'Nom du fichier du sujet:';

  @override
  String get tocDuplicateDialog => 'Dupliquer le sujet';

  @override
  String get pdfTitlePage => 'Page de titre';

  @override
  String get pdfIncludeTitlePage => 'Inclure une page de titre';

  @override
  String get pdfTitlePageNote =>
      'Cette page ne comporte ni en-tête, ni pied de page, ni numéro de page visible.';

  @override
  String get pdfTitlePageTitle => 'Titre';

  @override
  String get pdfTitlePageSubtitle => 'Sous-titre';

  @override
  String get pdfTitlePageAuthor => 'Auteur';

  @override
  String get pdfTitlePageOrganization => 'Organisation';

  @override
  String get pdfTitlePageVersion => 'Version';

  @override
  String get pdfTitlePageDate => 'Date';

  @override
  String get pdfTitlePageTitleRequired =>
      'Saisissez un titre pour la page de titre.';

  @override
  String get pdfTocSectionNote =>
      'Commence sur une page distincte et peut occuper plusieurs pages.';

  @override
  String get appTitle => 'BusyMark';

  @override
  String get appSubtitle =>
      'Éditeur de fichiers Markdown et de projets de documentation compatibles avec Writerside.';

  @override
  String get aboutBusyMark => 'À propos de BusyMark';

  @override
  String get aboutTagline =>
      'Espace de travail pour les documents Markdown, Nextcloud Notes et les projets Writerside.';

  @override
  String get aboutAppInformation => 'Informations sur l’application';

  @override
  String get aboutLicenseLabel => 'Licence';

  @override
  String get aboutLicenseName => 'Apache License 2.0';

  @override
  String get aboutWebsite => 'Site web';

  @override
  String get aboutSourceCode => 'Code source';

  @override
  String get reportIssue => 'Signaler un problème';

  @override
  String get feedbackCategory => 'Catégorie';

  @override
  String get feedbackChooseCategory => 'Choisir une catégorie';

  @override
  String get feedbackCategoryProblem => 'Problème ou bogue';

  @override
  String get feedbackCategoryFeature => 'Demande de fonctionnalité';

  @override
  String get feedbackCategoryPrivacySecurity =>
      'Problème de confidentialité ou de sécurité';

  @override
  String get feedbackCategoryUsability => 'Problème d’utilisabilité';

  @override
  String get feedbackCategoryOther => 'Autre';

  @override
  String get feedbackSubject => 'Objet';

  @override
  String get feedbackMessage => 'Message détaillé';

  @override
  String get feedbackReplyEmail => 'Adresse e-mail de réponse (facultatif)';

  @override
  String get feedbackIncludeTechnicalDetails =>
      'Inclure les détails techniques';

  @override
  String get feedbackTechnicalDetailsDisclosure =>
      'Lorsque cette option est activée, seuls la version du système d’exploitation Linux et les paramètres régionaux de l’application BusyMark sont ajoutés. Aucun journal, fichier, donnée de compte ou autre diagnostic n’est joint.';

  @override
  String get feedbackSubmit => 'Envoyer';

  @override
  String get feedbackSubmitting => 'Envoi…';

  @override
  String get feedbackCategoryRequired => 'Choisissez une catégorie.';

  @override
  String get feedbackSubjectLength =>
      'L’objet doit comporter entre 3 et 120 caractères.';

  @override
  String get feedbackMessageLength =>
      'Le message doit comporter entre 10 et 5 000 caractères.';

  @override
  String get feedbackReplyEmailInvalid =>
      'Saisissez une adresse e-mail valide ou laissez ce champ vide.';

  @override
  String get feedbackConnectionFailure =>
      'BusyMark n’a pas pu se connecter. Vérifiez votre connexion Internet et réessayez.';

  @override
  String get feedbackTimeoutFailure => 'La requête a expiré. Réessayez.';

  @override
  String get feedbackRateLimitedFailure =>
      'Trop de rapports ont été envoyés depuis cette connexion. Attendez puis réessayez.';

  @override
  String get feedbackRejectedFailure =>
      'Le serveur a refusé le signalement. Vérifiez les champs du formulaire et réessayez.';

  @override
  String get feedbackServerFailure =>
      'Le serveur n’a pas pu accepter le rapport. Réessayez plus tard.';

  @override
  String feedbackSuccess(String id) {
    return 'Commentaires envoyés. Identifiant de référence : $id';
  }

  @override
  String get advanced => 'Avancé';

  @override
  String get addToGit => 'Ajouter à Git';

  @override
  String get appearance => 'Apparence';

  @override
  String get apply => 'Appliquer';

  @override
  String get back => 'Retour';

  @override
  String get bottomLeft => 'En bas à gauche';

  @override
  String get bottomRight => 'En bas à droite';

  @override
  String get cancel => 'Annuler';

  @override
  String get choose => 'Choisir';

  @override
  String get chooseLocation => 'Choisir un emplacement';

  @override
  String get copy => 'Copier';

  @override
  String get copyPlainText => 'Copier en texte brut';

  @override
  String get clipboardCopyFailed =>
      'Impossible de copier la sélection dans le presse-papiers.';

  @override
  String get copyName => 'Copier le nom';

  @override
  String get copyFileName => 'Copier le nom du fichier';

  @override
  String get copyPath => 'Copier le chemin';

  @override
  String get create => 'Créer';

  @override
  String get creating => 'Création en cours…';

  @override
  String get cut => 'Couper';

  @override
  String get promoteSection => 'Promouvoir la section';

  @override
  String get demoteSection => 'Rétrograder la section';

  @override
  String get moveSectionUp => 'Déplacer la section vers le haut';

  @override
  String get moveSectionDown => 'Déplacer la section vers le bas';

  @override
  String get confirmDeleteSectionTitle => 'Supprimer la section ?';

  @override
  String confirmDeleteSectionMessage(String name) {
    return 'Supprimer « $name » et tout le contenu de sa section ? Cette action est irréversible.';
  }

  @override
  String get darkTheme => 'Sombre';

  @override
  String get delete => 'Supprimer';

  @override
  String get discard => 'Abandonner';

  @override
  String get editor => 'Éditeur';

  @override
  String get file => 'Fichier';

  @override
  String get fileHistory => 'Historique du fichier';

  @override
  String get folder => 'Dossier';

  @override
  String get insert => 'Insérer';

  @override
  String get keyboardShortcuts => 'Raccourcis clavier';

  @override
  String get commandUnavailableInContext =>
      'Cette commande n’est pas disponible dans le contexte actuel.';

  @override
  String get lightTheme => 'Clair';

  @override
  String get mainMenu => 'Menu principal';

  @override
  String get fullScreen => 'Plein écran';

  @override
  String get markdown => 'Markdown';

  @override
  String get newResource => 'Nouveau';

  @override
  String get open => 'Ouvrir';

  @override
  String get openInFiles => 'Ouvrir dans Fichiers';

  @override
  String get pathActions => 'Actions sur le chemin';

  @override
  String get outline => 'Plan';

  @override
  String get overwrite => 'Écraser';

  @override
  String get paste => 'Coller';

  @override
  String get reading => 'Lecture';

  @override
  String get removeFromRecent => 'Retirer des éléments récents';

  @override
  String get recent => 'Récents';

  @override
  String get redo => 'Refaire';

  @override
  String get save => 'Enregistrer';

  @override
  String get search => 'Rechercher';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get settings => 'Paramètres';

  @override
  String get source => 'Source';

  @override
  String get split => 'Double';

  @override
  String get systemTheme => 'Système';

  @override
  String get theme => 'Thème';

  @override
  String get appLanguage => 'Langue';

  @override
  String get systemLanguage => 'Système';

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
  String get toggleSidebar => 'Panneau latéral';

  @override
  String get topLeft => 'En haut à gauche';

  @override
  String get topRight => 'En haut à droite';

  @override
  String get undo => 'Annuler';

  @override
  String get validate => 'Valider';

  @override
  String get validation => 'Validation';

  @override
  String get viewMode => 'Mode d’affichage';

  @override
  String get welcome => 'Bienvenue';

  @override
  String get writerside => 'Writerside';

  @override
  String get xml => 'XML';

  @override
  String get fileTypeMarkdown => 'Markdown';

  @override
  String get fileTypeImages => 'Images';

  @override
  String get openMarkdownFile => 'Ouvrir un fichier Markdown';

  @override
  String get markdownFileExtensions => '.md ou .markdown';

  @override
  String get openFolderOrWritersideProject =>
      'Ouvrir un dossier ou un projet Writerside';

  @override
  String get markdownFolderOrWritersideProject =>
      'Dossier Markdown ou projet compatible avec Writerside';

  @override
  String get noOpenFile => 'Aucun fichier ouvert';

  @override
  String get shortcutDeleteTreeItemDescription =>
      'Supprimer l’élément sélectionné dans « Fichiers » ou retirer le sujet sélectionné de la table des matières';

  @override
  String get shortcutGroupGeneral => 'Général';

  @override
  String get home => 'Accueil';

  @override
  String get openMenu => 'Menu Ouvrir';

  @override
  String get newNextcloudNote => 'Nouvelle note Nextcloud';

  @override
  String get shortcutNewDocument => 'Menu Nouveau';

  @override
  String get shortcutNewDocumentDescription =>
      'Afficher le menu de création de ressources';

  @override
  String get shortcutOpenDescription =>
      'Afficher le menu d’ouverture de ressources';

  @override
  String get shortcutSaveDescription => 'Enregistrer le document actuel';

  @override
  String get shortcutSearchDescription =>
      'Rechercher dans l’espace de travail actuel';

  @override
  String get shortcutKeyboardShortcutsDescription =>
      'Personnaliser les raccourcis clavier de l’application';

  @override
  String get shortcutSyntaxReferenceDescription =>
      'Ouvrir la référence de syntaxe';

  @override
  String get shortcutSettingsDescription => 'Ouvrir les paramètres de BusyMark';

  @override
  String get shortcutNextTab => 'Onglet suivant';

  @override
  String get shortcutNextTabDescription => 'Passer à l’onglet ouvert suivant';

  @override
  String get shortcutPreviousTab => 'Onglet précédent';

  @override
  String get shortcutPreviousTabDescription =>
      'Passer à l’onglet ouvert précédent';

  @override
  String get shortcutCloseTab => 'Fermer l’onglet';

  @override
  String get shortcutCloseTabDescription => 'Fermer l’onglet actif';

  @override
  String get shortcutCloseAllTabs => 'Fermer tous les onglets';

  @override
  String get shortcutCloseAllTabsDescription =>
      'Fermer tous les onglets ouverts';

  @override
  String get shortcutGroupTextEditing => 'Édition de texte';

  @override
  String get shortcutSelectAllDescription =>
      'En mode Source, sélectionner tout le texte ; en mode Éditeur, appuyer deux fois pour sélectionner tous les blocs';

  @override
  String get shortcutCutDescription => 'Couper le texte sélectionné';

  @override
  String get shortcutCopyDescription => 'Copier le texte sélectionné';

  @override
  String get shortcutPasteDescription => 'Coller depuis le presse-papiers';

  @override
  String get shortcutPastePlainTextDescription =>
      'Coller le texte du presse-papiers sans mise en forme';

  @override
  String get shortcutUndoDescription => 'Annuler la dernière modification';

  @override
  String get shortcutRedoDescription =>
      'Refaire la dernière modification annulée';

  @override
  String get shortcutInsertIndentation => 'Insérer un retrait';

  @override
  String get shortcutInsertIndentationDescription =>
      'Insérer un retrait à l’emplacement du curseur';

  @override
  String get shortcutOutdentSource => 'Diminuer le retrait du code source';

  @override
  String get shortcutOutdentSourceDescription =>
      'Supprimer un niveau de retrait en mode Source';

  @override
  String get shortcutEscape =>
      'Fermer la recherche ou désélectionner les blocs';

  @override
  String get shortcutEscapeDescription =>
      'Fermer la recherche dans l’espace de travail ou désélectionner des blocs en mode Éditeur';

  @override
  String get shortcutGroupFormatting => 'Mise en forme';

  @override
  String get shortcutBoldDescription =>
      'Activer ou désactiver le gras pour le texte sélectionné';

  @override
  String get shortcutItalicDescription =>
      'Activer ou désactiver l’italique pour le texte sélectionné';

  @override
  String get shortcutUnderlineDescription =>
      'Activer ou désactiver le soulignement pour le texte sélectionné';

  @override
  String get shortcutLinkDescription => 'Insérer ou modifier un lien';

  @override
  String get shortcutInlineCodeDescription =>
      'Activer ou désactiver le code en ligne pour le texte sélectionné';

  @override
  String get shortcutStrikethroughDescription =>
      'Activer ou désactiver le barré pour le texte sélectionné';

  @override
  String get shortcutGroupBlocks => 'Blocs';

  @override
  String get shortcutParagraphDescription =>
      'Définir le bloc actuel comme paragraphe';

  @override
  String get shortcutHeading1Description =>
      'Définir le bloc actuel comme titre 1';

  @override
  String get shortcutHeading2Description =>
      'Définir le bloc actuel comme titre 2';

  @override
  String get shortcutHeading3Description =>
      'Définir le bloc actuel comme titre 3';

  @override
  String get shortcutHeading4Description =>
      'Définir le bloc actuel comme titre 4';

  @override
  String get shortcutHeading5Description =>
      'Définir le bloc actuel comme titre 5';

  @override
  String get shortcutHeading6Description =>
      'Définir le bloc actuel comme titre 6';

  @override
  String get shortcutGroupLists => 'Listes';

  @override
  String get numberedList => 'Liste numérotée';

  @override
  String get shortcutNumberedListDescription =>
      'Activer ou désactiver la liste numérotée';

  @override
  String get bulletedList => 'Liste à puces';

  @override
  String get shortcutBulletedListDescription =>
      'Activer ou désactiver la liste à puces';

  @override
  String get checklist => 'Liste de tâches';

  @override
  String get shortcutChecklistDescription =>
      'Activer ou désactiver la liste de tâches';

  @override
  String get shortcutGroupSidebar => 'Barre latérale';

  @override
  String get contentViewMenu => 'Vue du contenu';

  @override
  String get sidebarViewMenu => 'Vue du panneau latéral';

  @override
  String get createMarkdownFile => 'Créer un fichier Markdown';

  @override
  String get createMarkdownFileDescription =>
      'Démarrer un document Markdown local non enregistré';

  @override
  String get createWritersideProject => 'Créer un projet Writerside';

  @override
  String get createWritersideProjectDescription =>
      'Démarrer un projet local compatible avec Writerside';

  @override
  String get defaultProjectName => 'Documentation';

  @override
  String get defaultInstanceName => 'Guide de l’utilisateur';

  @override
  String get defaultStartTopicTitle => 'Premiers pas';

  @override
  String get projectName => 'Nom du projet';

  @override
  String get directoryName => 'Nom du répertoire';

  @override
  String get instanceName => 'Nom de l’instance';

  @override
  String get instanceId => 'ID d’instance';

  @override
  String get startTopicTitle => 'Titre du sujet de départ';

  @override
  String get location => 'Emplacement';

  @override
  String get projectNameRequired => 'Le nom du projet est obligatoire.';

  @override
  String get directoryNameRequired => 'Le nom du répertoire est obligatoire.';

  @override
  String get useSingleSafeDirectoryName =>
      'Utilisez un seul nom de répertoire valide, sans séparateur de chemin.';

  @override
  String get useLowercaseIdentifier =>
      'Utilisez un identifiant en minuscules composé de lettres, de chiffres, de traits de soulignement ou de traits d’union.';

  @override
  String get startTopicTitleRequired =>
      'Le titre du sujet de départ est obligatoire.';

  @override
  String get createWritersideProjectFailed =>
      'Impossible de créer le projet Writerside.';

  @override
  String get settingsTitle => 'Paramètres de BusyMark';

  @override
  String get autoSave => 'Enregistrement automatique';

  @override
  String get autoSaveDescription =>
      'Enregistrer automatiquement les modifications après une courte période d’inactivité.';

  @override
  String get wordWrap => 'Retour à la ligne automatique';

  @override
  String get wordWrapDescription =>
      'Ajuster les lignes longues à la largeur de l’éditeur plutôt que de les faire défiler horizontalement.';

  @override
  String get editorFontSize => 'Taille de la police de l’éditeur';

  @override
  String get validateOnEdit => 'Valider pendant la modification';

  @override
  String get clearRecentWorkspaces => 'Effacer l’historique récent';

  @override
  String get editingButtonsPosition => 'Position des boutons d’édition';

  @override
  String get editingButtonsPositionDescription =>
      'Choisissez l’emplacement des boutons d’édition WYSIWYG flottants.';

  @override
  String get editingButtonsDirection => 'Orientation des boutons d’édition';

  @override
  String get editingButtonsDirectionDescription =>
      'Choisissez si les boutons d’édition WYSIWYG flottants sont disposés horizontalement ou verticalement.';

  @override
  String get horizontal => 'Horizontale';

  @override
  String get vertical => 'Verticale';

  @override
  String get privacy => 'Confidentialité';

  @override
  String get allowRemoteImages => 'Charger les images distantes';

  @override
  String get allowRemoteImagesDescription =>
      'Autoriser le chargement d’images depuis des URL HTTP et HTTPS dans l’aperçu Markdown et l’éditeur.';

  @override
  String get clearRemoteImagePermissions =>
      'Effacer les autorisations d’images des espaces de travail';

  @override
  String get clearRemoteImagePermissionsDescription =>
      'Oublier toutes les autorisations d’images distantes des espaces de travail.';

  @override
  String get clearGitWorkspaceTrust =>
      'Effacer les espaces de travail Git approuvés';

  @override
  String get clearGitWorkspaceTrustDescription =>
      'Demander confirmation avant d’activer les fonctions Git pour les espaces de travail précédemment approuvés.';

  @override
  String get settingsEditingButtonsSectionTitle => 'Boutons d’édition';

  @override
  String get spellingDictionaries => 'Dictionnaires orthographiques';

  @override
  String get spellingDictionariesDescription =>
      'Installer et gérer les dictionnaires orthographiques';

  @override
  String get settingsDictionariesSectionTitle => 'Dictionnaires';

  @override
  String get availableSpellingDictionaries => 'Dictionnaires disponibles';

  @override
  String get customSpellingDictionaries => 'Dictionnaires personnalisés';

  @override
  String get spellingDictionaryProblems => 'Problèmes de dictionnaires';

  @override
  String get settingsWindowSectionTitle => 'Fenêtre';

  @override
  String get settingsReopenWorkspaceOnStartupTitle =>
      'Rouvrir l’espace de travail précédent au démarrage';

  @override
  String get settingsReopenWorkspaceOnStartupDescription =>
      'Ouvrir l’espace de travail et les onglets de la session précédente au démarrage de BusyMark.';

  @override
  String get settingsConfirmCloseWithUnsavedChangesTitle =>
      'Confirmer avant de fermer avec des modifications non enregistrées';

  @override
  String get settingsConfirmCloseWithUnsavedChangesDescription =>
      'Demander confirmation avant de fermer BusyMark lorsque des documents comportent des modifications non enregistrées.';

  @override
  String get closeUnsavedChangesTitle => 'Modifications non enregistrées';

  @override
  String get closeUnsavedChangesSingleMessage =>
      'Ce document contient des modifications non enregistrées. Enregistrer les modifications avant de fermer BusyMark ?';

  @override
  String closeUnsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count documents contiennent des modifications non enregistrées. Enregistrer les modifications avant de fermer BusyMark ?',
      one:
          '1 document contient des modifications non enregistrées. Enregistrer les modifications avant de fermer BusyMark ?',
      zero: 'Enregistrer les modifications avant de fermer BusyMark ?',
    );
    return '$_temp0';
  }

  @override
  String get closeUnsavedChangesCancel => 'Annuler';

  @override
  String get closeUnsavedChangesDiscard => 'Ne pas enregistrer';

  @override
  String get closeUnsavedChangesSave => 'Enregistrer';

  @override
  String get currentFile => 'fichier actuel';

  @override
  String get unsavedChanges => 'Modifications non enregistrées';

  @override
  String unsavedChangesMessage(String fileName) {
    return 'Des modifications non enregistrées sont présentes dans $fileName. Les enregistrer avant de continuer ?';
  }

  @override
  String unsavedChangesMultipleMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count documents contiennent des modifications non enregistrées. Enregistrez-les avant de continuer.',
      one:
          '1 document contient des modifications non enregistrées. Enregistrez-le avant de continuer.',
    );
    return '$_temp0';
  }

  @override
  String get fileChangedOnDisk => 'Fichier modifié sur le disque';

  @override
  String get fileChangedOnDiskMessage =>
      'Ce fichier a été modifié sur le disque depuis son ouverture. L’écraser ?';

  @override
  String get untitledMarkdownFileName => 'Sans titre.md';

  @override
  String get unorderedList => 'Liste non ordonnée';

  @override
  String get orderedList => 'Liste ordonnée';

  @override
  String get taskList => 'Liste de tâches';

  @override
  String get toggleTaskChecked => 'Cocher/décocher la tâche';

  @override
  String get indentListItem => 'Augmenter le retrait de l’élément de liste';

  @override
  String get outdentListItem => 'Réduire le retrait de l’élément de liste';

  @override
  String get blockquote => 'Bloc de citation';

  @override
  String get codeBlock => 'Bloc de code';

  @override
  String get codeBlockLanguage => 'Langage du bloc de code';

  @override
  String get image => 'Image';

  @override
  String get video => 'Vidéo';

  @override
  String get openVideo => 'Lire la vidéo';

  @override
  String get pauseVideo => 'Mettre la vidéo en pause';

  @override
  String get videoUnavailable => 'Vidéo indisponible';

  @override
  String get videoPreview => 'Aperçu de la vidéo';

  @override
  String get diagnosticWritersideVideoMissingSource =>
      'L’attribut src de la vidéo est manquant.';

  @override
  String diagnosticWritersideVideoUnsupportedSource(String source) {
    return 'Source vidéo non prise en charge : $source';
  }

  @override
  String diagnosticWritersideVideoMissingFile(String source) {
    return 'Le fichier vidéo n’existe pas : $source';
  }

  @override
  String diagnosticWritersideVideoMissingPreview(String preview) {
    return 'L’image d’aperçu de la vidéo n’existe pas : $preview';
  }

  @override
  String get inlineImage => 'Image en ligne';

  @override
  String get table => 'Tableau';

  @override
  String get htmlBlock => 'Bloc HTML';

  @override
  String get htmlContentDefault => 'Contenu HTML';

  @override
  String get shortcutHtmlBlockDescription => 'Insérer ou modifier un bloc HTML';

  @override
  String get renderedHtml => 'HTML rendu';

  @override
  String get editHtml => 'Modifier le HTML';

  @override
  String get htmlSource => 'Source HTML';

  @override
  String get thematicBreak => 'Séparateur horizontal';

  @override
  String get bold => 'Gras';

  @override
  String get italic => 'Italique';

  @override
  String get underline => 'Souligné';

  @override
  String get strikethrough => 'Barré';

  @override
  String get inlineCode => 'Code en ligne';

  @override
  String get link => 'Lien';

  @override
  String get hardLineBreak => 'Saut de ligne forcé';

  @override
  String get insertBlankLine => 'Insérer une ligne vide';

  @override
  String get textStyle => 'Style de texte';

  @override
  String get paragraph => 'Paragraphe';

  @override
  String get heading1 => 'Titre 1';

  @override
  String get heading2 => 'Titre 2';

  @override
  String get heading3 => 'Titre 3';

  @override
  String get heading4 => 'Titre 4';

  @override
  String get heading5 => 'Titre 5';

  @override
  String get heading6 => 'Titre 6';

  @override
  String headingLevelAbbreviation(int level) {
    return 'H$level';
  }

  @override
  String get deleteTable => 'Supprimer le tableau';

  @override
  String tableColumnNumber(int columnNumber) {
    return 'Colonne $columnNumber';
  }

  @override
  String get insertColumnLeft => 'Insérer une colonne à gauche';

  @override
  String get insertColumnRight => 'Insérer une colonne à droite';

  @override
  String get deleteColumn => 'Supprimer la colonne';

  @override
  String get tableAlignmentUnspecified => 'Alignement : non spécifié';

  @override
  String get tableAlignmentLeft => 'Alignement : gauche';

  @override
  String get tableAlignmentCenter => 'Alignement : centre';

  @override
  String get tableAlignmentRight => 'Alignement : droite';

  @override
  String tableRowNumber(int rowNumber) {
    return 'Ligne $rowNumber';
  }

  @override
  String get insertRowAbove => 'Insérer une ligne au-dessus';

  @override
  String get insertRowBelow => 'Insérer une ligne en dessous';

  @override
  String get deleteRow => 'Supprimer la ligne';

  @override
  String get tableHeaderHint => 'En-tête';

  @override
  String get tableCellHint => 'Cellule';

  @override
  String get language => 'Langue';

  @override
  String get hideEditingButtons => 'Masquer les boutons d’édition';

  @override
  String get showEditingButtons => 'Afficher les boutons d’édition';

  @override
  String get altText => 'Texte alternatif';

  @override
  String get editorPlaceholderText => 'texte';

  @override
  String get editorPlaceholderCode => 'code';

  @override
  String get editorPlaceholderAltText => 'texte alternatif';

  @override
  String get describeTheImage => 'Décrire l’image';

  @override
  String get columns => 'Colonnes';

  @override
  String get rows => 'Lignes';

  @override
  String tableHeaderNumber(int columnNumber) {
    return 'En-tête $columnNumber';
  }

  @override
  String get tableCellDefault => 'Cellule';

  @override
  String get noImageSource => 'Aucune source d’image';

  @override
  String get remoteImageBlocked => 'Image distante bloquée';

  @override
  String get remoteImageBlockedTooltip =>
      'Image distante bloquée. Cliquez pour voir les options de chargement.';

  @override
  String get remoteImagesBlockedTitle => 'Les images distantes sont bloquées';

  @override
  String get remoteImagesBlockedMessage =>
      'Ce document fait référence à des images sur Internet. Leur chargement peut révéler des informations réseau à l’hôte des images.';

  @override
  String get loadThisRemoteImage => 'Charger cette image';

  @override
  String get remoteImageMoreOptions => 'Plus d’options…';

  @override
  String get remoteImageMoreOptionsTitle =>
      'Autorisations des images distantes';

  @override
  String get loadRemoteImagesInDocument => 'Charger les images de ce document';

  @override
  String get remoteImageUntilClose => 'Jusqu’à la fermeture de ce document.';

  @override
  String remoteImageWorkspacePermissionDetail(String workspace) {
    return 'Autorise les images distantes dans $workspace jusqu’à l’effacement des autorisations dans les paramètres de confidentialité.';
  }

  @override
  String get remoteImageGlobalPermissionDetail =>
      'Autorise les images distantes dans tout BusyMark jusqu’à la désactivation de cette option dans les paramètres de confidentialité.';

  @override
  String get remoteImageGlobalSettingsDetail =>
      'Autorise les images distantes dans tout BusyMark. Les autorisations des espaces de travail sont gérées séparément.';

  @override
  String get loadRemoteImagesForWorkspace =>
      'Toujours autoriser dans cet espace de travail';

  @override
  String get alwaysLoadRemoteImages => 'Toujours charger les images distantes';

  @override
  String get hideSidebar => 'Masquer le panneau latéral';

  @override
  String get showSidebar => 'Afficher le panneau latéral';

  @override
  String get showPreview => 'Afficher l’aperçu';

  @override
  String get hidePreview => 'Masquer l’aperçu';

  @override
  String get workspaceKindUnsavedMarkdown => 'Fichier Markdown non enregistré';

  @override
  String get workspaceKindSingleMarkdown => 'Fichier Markdown unique';

  @override
  String get workspaceKindMarkdownFolder => 'Dossier Markdown';

  @override
  String get workspaceKindWritersideModule => 'Module Writerside';

  @override
  String get problems => 'Problèmes';

  @override
  String diagnosticCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diagnostics',
      one: '1 diagnostic',
      zero: 'Aucun diagnostic',
    );
    return '$_temp0';
  }

  @override
  String get files => 'Fichiers';

  @override
  String get toc => 'Table des matières';

  @override
  String get tocActions => 'Actions sur la table des matières';

  @override
  String get markdownUnsaved => 'Markdown – non enregistré';

  @override
  String workspaceDetail(String kind, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$kind – $_temp0';
  }

  @override
  String get noFiles => 'Aucun fichier';

  @override
  String get newFile => 'Nouveau fichier';

  @override
  String get noWritersideToc => 'Aucune table des matières Writerside';

  @override
  String get tocSection => 'Section de la table des matières';

  @override
  String get newTopic => 'Nouveau sujet';

  @override
  String get newChildTopic => 'Nouveau sous-sujet';

  @override
  String get newSiblingTopic => 'Nouveau sujet';

  @override
  String get renameTopicFile => 'Renommer le fichier du sujet';

  @override
  String get topicPlacement => 'Emplacement dans la table des matières';

  @override
  String get tocRoot => 'À la racine de la table des matières';

  @override
  String get afterSelectedTopic => 'Après le sujet sélectionné';

  @override
  String get insideSelectedTopic => 'Dans le sujet sélectionné';

  @override
  String get pasteAfterTopic => 'Coller après';

  @override
  String get pasteAsChildTopic => 'Coller comme sous-sujet';

  @override
  String get removeFromToc => 'Retirer de la table des matières';

  @override
  String get confirmRemoveFromTocTitle => 'Retirer de la table des matières ?';

  @override
  String confirmRemoveFromTocMessage(String name) {
    return 'Retirer $name de cette table des matières ? Le fichier du sujet sera conservé.';
  }

  @override
  String get confirmDeleteTopicTitle => 'Supprimer le fichier du sujet ?';

  @override
  String confirmDeleteTopicMessage(String name) {
    return 'Supprimer $name et le retirer de toutes les tables des matières ? Cette action est irréversible.';
  }

  @override
  String get safeDeleteTopicFile =>
      'Supprimer le fichier du sujet en toute sécurité…';

  @override
  String get removeTocElement => 'Retirer l’élément de la table des matières';

  @override
  String get removeTocElements =>
      'Retirer les éléments de la table des matières';

  @override
  String get reviewUsages => 'Examiner les utilisations';

  @override
  String get deleteTopicFile => 'Supprimer le fichier du sujet';

  @override
  String get removeAction => 'Retirer';

  @override
  String topicRemovalSummary(String topic) {
    return 'Supprimer l’élément « $topic » de la table des matières ? Le fichier source associé ne sera pas supprimé.';
  }

  @override
  String safeDeleteTopicSummary(String topic) {
    return 'Supprimez « $topic » et mettez à jour ses références en toute sécurité dans l’ensemble de ce projet Writerside.';
  }

  @override
  String childTopicsPromoted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sujets enfants remonteront d’un niveau.',
      one: '1 sujet enfant remontera d’un niveau.',
    );
    return '$_temp0';
  }

  @override
  String get topicIsHomePageRemovalWarning =>
      'Ce sujet est la page d’accueil de cette instance. Choisissez une autre page d’accueil avant de le retirer de la table des matières.';

  @override
  String get newHomePage => 'Nouvelle page d’accueil';

  @override
  String get chooseHomePage => 'Choisir une page d’accueil';

  @override
  String get noHomePageReplacement =>
      'Ajoutez ou liez un autre sujet admissible à cette instance avant de retirer sa page d’accueil.';

  @override
  String get topicIsStartPageRemovalWarning =>
      'Ce sujet est la page d’accueil d’une instance. Définissez une autre page d’accueil avant de supprimer son fichier source.';

  @override
  String topicUsagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count utilisations trouvées.',
      one: '$count utilisation trouvée.',
    );
    return '$_temp0';
  }

  @override
  String get noBreakingTopicUsages =>
      'Aucune référence susceptible de ne plus fonctionner n’a été trouvée.';

  @override
  String get topicUsagesFound =>
      'BusyMark a trouvé les références suivantes à ce sujet.';

  @override
  String get topicUsageTocElements => 'Éléments de la table des matières';

  @override
  String get topicUsageStartPages => 'Pages d’accueil';

  @override
  String get topicUsageTopicLinks => 'Liens vers le sujet';

  @override
  String get topicUsageIncludes => 'Inclusions';

  @override
  String usageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count utilisations',
      one: '1 utilisation',
    );
    return '$_temp0';
  }

  @override
  String get refactoringOptions => 'Options de refactorisation';

  @override
  String get updateUsagesAutomatically =>
      'Mettre à jour les utilisations automatiquement';

  @override
  String get updateUsagesAutomaticallyDescription =>
      'Retirer les références des tables des matières et les inclusions, et conserver le texte des liens.';

  @override
  String get manualUsageUpdatesRequired =>
      'Certaines utilisations nécessitent des modifications manuelles avant cette refactorisation.';

  @override
  String get setRedirectTo => 'Rediriger vers :';

  @override
  String get noRedirectDescription =>
      'Ne pas rediriger l’ancienne page publiée.';

  @override
  String get redirectTarget => 'Cible de la redirection';

  @override
  String get remainingUsagesBlockRemoval =>
      'Examinez et mettez à jour les utilisations restantes avant de continuer, ou activez les mises à jour automatiques lorsqu’elles sont disponibles.';

  @override
  String usagesOfTopic(String topic) {
    return 'Utilisations de $topic';
  }

  @override
  String get noUsagesFound => 'Aucune utilisation trouvée.';

  @override
  String get outsideSelectedInstance => 'En dehors de l’instance sélectionnée';

  @override
  String get doRefactor => 'Refactoriser';

  @override
  String get preview => 'Aperçu';

  @override
  String get topicRenamePreviewTitle => 'Aperçu du renommage';

  @override
  String topicRenamePathChange(String oldPath, String newPath) {
    return 'Chemin : $oldPath → $newPath';
  }

  @override
  String topicRenameIdChange(String oldId, String newId) {
    return 'ID du sujet : $oldId → $newId';
  }

  @override
  String topicRenameUrlChange(String instance, String oldName, String newName) {
    return 'Instance $instance : $oldName → $newName';
  }

  @override
  String get topicRenameAffectedFiles => 'Fichiers concernés';

  @override
  String get orphanTopicTitle => 'Le fichier du sujet n’est plus utilisé';

  @override
  String get keepTopicFile => 'Conserver le fichier du sujet';

  @override
  String orphanTopicMessage(String topic) {
    return '« $topic » n’est plus utilisé nulle part dans ce projet Writerside. Supprimez le fichier ou conservez-le pour l’utiliser dans une autre instance.';
  }

  @override
  String get defaultNewTopicTitle => 'Nouveau sujet';

  @override
  String get topicTitle => 'Titre du sujet';

  @override
  String get fileName => 'Nom de fichier';

  @override
  String get topicTitleRequired => 'Le titre du sujet est obligatoire.';

  @override
  String get fileNameRequired => 'Le nom de fichier est obligatoire.';

  @override
  String get rename => 'Renommer';

  @override
  String get confirmDeleteFileTitle => 'Supprimer le fichier ?';

  @override
  String get confirmDeleteFolderTitle => 'Supprimer le dossier ?';

  @override
  String confirmDeleteFileMessage(String name) {
    return 'Supprimer $name ? Cette action est irréversible.';
  }

  @override
  String confirmDeleteFolderMessage(String name) {
    return 'Supprimer $name et tous les fichiers qu’il contient ? Cette action est irréversible.';
  }

  @override
  String get useSingleSafeFileName =>
      'Utilisez un seul nom de fichier valide, sans séparateur de chemin.';

  @override
  String useExpectedExtension(String extension) {
    return 'Utilisez l’extension $extension pour le format sélectionné.';
  }

  @override
  String get useIdentifierCharacters =>
      'Utilisez des lettres, des chiffres, des traits de soulignement ou des traits d’union avant l’extension.';

  @override
  String get topicIdAlreadyExists => 'L’ID de sujet existe déjà.';

  @override
  String get createWritersideTopicFailed =>
      'Impossible de créer le sujet Writerside.';

  @override
  String get noOutline => 'Aucun plan';

  @override
  String expandKind(String kind) {
    return 'Développer la $kind';
  }

  @override
  String collapseKind(String kind) {
    return 'Réduire la $kind';
  }

  @override
  String get foldKindSection => 'section';

  @override
  String get foldKindList => 'liste';

  @override
  String get foldKindQuote => 'citation';

  @override
  String get foldKindTag => 'balise';

  @override
  String get sourceSearchPreviousMatch => 'Occurrence précédente';

  @override
  String get sourceSearchNextMatch => 'Occurrence suivante';

  @override
  String get sourceSearchReplacement => 'Remplacer par';

  @override
  String get sourceSearchReplaceCurrent =>
      'Remplacer la correspondance actuelle';

  @override
  String get sourceSearchReplaceAndFindNext =>
      'Remplacer et rechercher le suivant';

  @override
  String get sourceSearchReplaceAll => 'Tout remplacer';

  @override
  String get workspaceReplace => 'Remplacer dans l’espace de travail';

  @override
  String get reviewReplacements => 'Vérifier les remplacements';

  @override
  String get applyReplacements => 'Appliquer les remplacements';

  @override
  String get skippedFiles => 'Fichiers ignorés';

  @override
  String get workspaceReplaceDirtyBuffer =>
      'Contenu non enregistré de l’éditeur';

  @override
  String get workspaceReplaceDiskContent => 'Contenu enregistré sur le disque';

  @override
  String selectFileMatches(int count) {
    return 'Sélectionner les $count occurrences';
  }

  @override
  String workspaceReplaceApplied(int matches, int files, int skipped) {
    return '$matches occurrences remplacées dans $files fichiers ; $skipped ignorées.';
  }

  @override
  String documentFormatWithFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · Saut de ligne final';
  }

  @override
  String documentFormatWithoutFinalNewline(String encoding, String lineEnding) {
    return '$encoding · $lineEnding · Aucun saut de ligne final';
  }

  @override
  String get normalizeLineEndings => 'Normaliser les fins de ligne';

  @override
  String get mixedLineEndingsSavePrompt =>
      'Ce document contient plusieurs types de fins de ligne. Choisissez un format.';

  @override
  String workspaceReplaceMixedLineEndings(String fileName) {
    return '$fileName utilise plusieurs types de fins de ligne. Choisissez le format avant le remplacement.';
  }

  @override
  String get workspaceReplaceIssueOversized =>
      'Un fichier trop volumineux a été ignoré.';

  @override
  String get workspaceReplaceIssueUnreadable =>
      'Un fichier illisible a été ignoré.';

  @override
  String get workspaceReplaceIssueInvalidUtf8 =>
      'Un fichier dont l’encodage UTF-8 est incorrect a été ignoré.';

  @override
  String get workspaceReplaceIssueTruncated =>
      'L’aperçu des remplacements a été tronqué.';

  @override
  String get workspaceReplaceIssueFileChanged =>
      'Un fichier modifié après l’aperçu a été ignoré.';

  @override
  String get workspaceReplaceIssueBufferChanged =>
      'Un tampon d’éditeur modifié après l’aperçu a été ignoré.';

  @override
  String get workspaceReplaceIssueNormalizationRequired =>
      'Choisissez la normalisation LF ou CRLF avant le remplacement.';

  @override
  String get workspaceReplaceIssuePartialConflict =>
      'L’annulation a été interrompue car le fichier a été modifié simultanément. Certains remplacements peuvent subsister ; le contenu déplacé a été conservé à l’emplacement ci-dessous.';

  @override
  String get workspaceReplaceIssueApplyFailed =>
      'Aucun remplacement n’a été appliqué, car l’ensemble vérifié n’a pas pu être enregistré en toute sécurité.';

  @override
  String externalChangesTitle(String fileName) {
    return 'Modifications externes — $fileName';
  }

  @override
  String get externalFileDeleted => 'Ce fichier a été supprimé du disque.';

  @override
  String get externalFileChanged =>
      'Ce fichier a été modifié sur le disque alors que vous avez des modifications non enregistrées.';

  @override
  String recoveredDocumentReview(String fileName) {
    return 'Le contenu non enregistré de $fileName a été récupéré. Vérifiez-le, puis enregistrez-le, enregistrez-le sous un autre nom ou ignorez-le.';
  }

  @override
  String get compare => 'Comparer';

  @override
  String get reloadFromDisk => 'Recharger depuis le disque';

  @override
  String get keepMine => 'Conserver ma version';

  @override
  String get saveAs => 'Enregistrer sous';

  @override
  String get workspaceSearchIncomplete =>
      'Seule une partie des résultats est affichée. Affichez-en davantage ou affinez la recherche.';

  @override
  String get workspaceSearchShowMore => 'Afficher plus de résultats';

  @override
  String get workspaceSearchSkippedFiles =>
      'La recherche est incomplète. Ces fichiers dépassent 1 MiB ou n’ont pas pu être lus :';

  @override
  String get sourceLargeFileFeaturesPaused =>
      'Fichier volumineux : la coloration et le repliage sont suspendus';

  @override
  String get nothingToRead => 'Aucun contenu à lire';

  @override
  String get admonition => 'Encadré';

  @override
  String get quote => 'Citation';

  @override
  String get note => 'Note';

  @override
  String get tip => 'Astuce';

  @override
  String get warning => 'Avertissement';

  @override
  String get tabs => 'Onglets';

  @override
  String get tab => 'Onglet';

  @override
  String get procedure => 'Procédure';

  @override
  String get step => 'Étape';

  @override
  String get topic => 'Sujet';

  @override
  String get chapter => 'Chapitre';

  @override
  String couldNotOpenTarget(String target) {
    return 'Impossible d’ouvrir $target';
  }

  @override
  String linkTargetNotFound(String targetPath) {
    return 'Cible du lien introuvable : $targetPath';
  }

  @override
  String get cannotOpenFileTypeInEditor =>
      'Impossible d’ouvrir ce type de fichier dans l’éditeur';

  @override
  String anchorNotFound(String anchor) {
    return 'Ancre introuvable : $anchor';
  }

  @override
  String get noProblemsFound => 'Aucun problème trouvé';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String searchResultLine(String relativePath, int lineNumber) {
    return '$relativePath – ligne $lineNumber';
  }

  @override
  String get untitledResult => 'Résultat sans titre';

  @override
  String get documentKindMarkdownFile => 'Fichier Markdown';

  @override
  String get documentKindWritersideMarkdownTopic => 'Sujet Writerside Markdown';

  @override
  String get documentKindWritersideXmlTopic => 'Sujet Writerside XML';

  @override
  String get documentKindWritersideTree => 'Arborescence Writerside';

  @override
  String get documentKindConfigurationFile => 'Fichier de configuration';

  @override
  String get documentKindVariablesFile => 'Fichier de variables';

  @override
  String get documentKindCategoriesFile => 'Fichier de catégories';

  @override
  String get documentKindResourceFile => 'Fichier de ressources';

  @override
  String workspaceErrorRecentWorkspaceUpdateFailed(String error) {
    return 'Impossible de mettre à jour les éléments récents : $error.';
  }

  @override
  String workspaceErrorOpenFailed(String error) {
    return 'Échec de l’ouverture : $error';
  }

  @override
  String workspaceErrorCreateWritersideProjectFailed(String error) {
    return 'Impossible de créer le projet Writerside : $error';
  }

  @override
  String workspaceErrorCreateWritersideTopicFailed(String error) {
    return 'Impossible de créer le sujet Writerside : $error';
  }

  @override
  String workspaceErrorCouldNotOpenFile(String error) {
    return 'Impossible d’ouvrir le fichier : $error';
  }

  @override
  String get workspaceErrorChooseWhereToSaveMarkdown =>
      'Choisissez où enregistrer ce fichier Markdown.';

  @override
  String get workspaceErrorSaveBlockedFileChangedOnDisk =>
      'Enregistrement bloqué : le fichier a été modifié sur le disque.';

  @override
  String workspaceErrorSaveFailed(String error) {
    return 'Échec de l’enregistrement : $error';
  }

  @override
  String workspaceErrorFileOperationFailed(String error) {
    return 'Échec de l’opération sur le fichier : $error';
  }

  @override
  String workspaceErrorValidationFailed(String error) {
    return 'Échec de la validation : $error';
  }

  @override
  String workspaceRecoveryRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count documents non enregistrés ont été récupérés. Vérifiez chacun avant de l’enregistrer ou de l’ignorer.',
      one:
          '1 document non enregistré a été récupéré. Vérifiez-le avant de l’enregistrer ou de l’ignorer.',
    );
    return '$_temp0';
  }

  @override
  String get workspaceRecoveryWriteFailed =>
      'Impossible d’enregistrer les données de récupération. Si BusyMark se ferme de manière inattendue, les dernières modifications risquent d’être perdues.';

  @override
  String get workspaceRecoveryRetry => 'Réessayer';

  @override
  String workspaceRecoveryDamaged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count enregistrements de récupération endommagés n’ont pas pu être restaurés. Les enregistrements de récupération valides restent disponibles.',
      one:
          'Un enregistrement de récupération endommagé n’a pas pu être restauré. Le fichier de récupération d’origine a été conservé pour inspection.',
    );
    return '$_temp0';
  }

  @override
  String errorPathDoesNotExist(String path) {
    return 'Le chemin n’existe pas : $path';
  }

  @override
  String errorTargetDirectoryNotEmpty(String path) {
    return 'Le répertoire cible existe déjà et n’est pas vide : $path';
  }

  @override
  String errorTargetPathNotDirectory(String path) {
    return 'Le chemin cible existe déjà et n’est pas un répertoire : $path';
  }

  @override
  String errorGeneratedFileAlreadyExists(String path) {
    return 'Le fichier généré existe déjà : $path';
  }

  @override
  String get errorParentDirectoryRequired =>
      'Le répertoire parent est obligatoire.';

  @override
  String errorParentDirectoryMissing(String path) {
    return 'Le répertoire parent n’existe pas : $path';
  }

  @override
  String errorDirectoryMissing(String path) {
    return 'Le répertoire n’existe pas : $path';
  }

  @override
  String errorPathAlreadyExists(String path) {
    return 'Le chemin existe déjà : $path';
  }

  @override
  String get errorFileNameRequired => 'Le nom de fichier est requis.';

  @override
  String get errorFileNameUnsafe =>
      'Le nom de fichier doit être un seul segment de chemin sûr.';

  @override
  String get errorFileOperationInvalidTarget =>
      'Impossible de déplacer un dossier dans lui-même.';

  @override
  String get errorFileOperationOutsideRoot =>
      'L’opération sur le fichier doit rester dans l’espace de travail.';

  @override
  String get errorFileOperationRoot =>
      'La racine de l’espace de travail ne peut pas être modifiée depuis l’arborescence.';

  @override
  String get errorProjectNameRequired => 'Le nom du projet est obligatoire.';

  @override
  String get errorDirectoryNameRequired =>
      'Le nom du répertoire est obligatoire.';

  @override
  String get errorDirectoryNameUnsafe =>
      'Le nom du répertoire doit être un seul segment de chemin valide.';

  @override
  String get errorInstanceIdInvalid =>
      'L’ID d’instance doit commencer par une lettre minuscule et contenir uniquement des lettres minuscules, des chiffres, des traits de soulignement et des traits d’union.';

  @override
  String get errorTopicFileInvalid =>
      'Le nom du fichier de sujet doit être un nom de fichier Markdown sans séparateurs de chemin.';

  @override
  String get errorTopicTitleRequired => 'Le titre du sujet est obligatoire.';

  @override
  String errorWritersideModuleRootMissing(String path) {
    return 'La racine du module Writerside n’existe pas : $path';
  }

  @override
  String get errorWritersideModuleNotOpen =>
      'Un module Writerside doit être ouvert pour créer un sujet.';

  @override
  String get errorWritersideInstanceTreeMissing =>
      'Le module Writerside n’a pas d’arborescence d’instance.';

  @override
  String errorWritersideTreeFileMissing(String path) {
    return 'Le fichier d’arborescence Writerside n’existe pas : $path';
  }

  @override
  String errorTopicIdAlreadyExists(String topicId) {
    return 'L’ID de sujet « $topicId » existe déjà dans ce module d’aide.';
  }

  @override
  String errorTopicFileAlreadyExists(String path) {
    return 'Le fichier de sujet existe déjà : $path';
  }

  @override
  String errorReferenceTopicMissing(String topic) {
    return 'Le sujet de référence n’est pas présent dans l’arborescence sélectionnée : $topic';
  }

  @override
  String get errorWritersideTocNodeMissing =>
      'L’entrée sélectionnée de la table des matières n’existe plus.';

  @override
  String get errorWritersideTocInvalidMove =>
      'Une entrée de la table des matières ne peut pas être déplacée dans elle-même ni dans l’un de ses descendants.';

  @override
  String errorWritersideStartTopicDelete(String topic) {
    return 'La page d’accueil $topic ne peut pas être supprimée. Choisissez d’abord une autre page d’accueil.';
  }

  @override
  String get errorWritersideSafeDeleteRequired =>
      'Utilisez la suppression sécurisée pour les fichiers de sujet Writerside.';

  @override
  String get errorWritersideTopicUsageScanFailed =>
      'L’analyse des utilisations du sujet n’a pas pu aboutir. Aucun fichier n’a été modifié.';

  @override
  String get errorWritersideTopicUsagesRemain =>
      'Certaines utilisations du sujet nécessitent encore votre intervention. Examinez-les avant de continuer.';

  @override
  String get errorWritersideRedirectInvalid =>
      'La cible de redirection sélectionnée n’est plus valide. Sélectionnez-la de nouveau.';

  @override
  String errorWritersideRollbackFailed(String paths) {
    return 'La suppression du sujet n’a pas pu être entièrement annulée. Vérifiez ces chemins avant de continuer : $paths';
  }

  @override
  String errorWritersideTopicRenameIncompleteProjectIndex(
    String module,
    String count,
    String paths,
  ) {
    return 'Le renommage ne peut pas mettre à jour toutes les références du projet en toute sécurité, car $count fichier(s) de rubrique du module $module n’ont pas été analysés : $paths';
  }

  @override
  String get errorWritersideTopicRenameProjectBuffersDirty =>
      'Des fichiers du projet Writerside contiennent des modifications non enregistrées. Résolvez-les et préparez un nouvel aperçu du renommage.';

  @override
  String get errorWritersideTopicRenameProjectInventoryChanged =>
      'L’ensemble des modules du projet Writerside a changé. Préparez un nouvel aperçu du renommage avant la refactorisation.';

  @override
  String get errorTopicsRootUnsafe =>
      'La racine des sujets doit être un répertoire relatif valide.';

  @override
  String get errorTopicFileNameUnsafe =>
      'Le nom du fichier de sujet doit être un seul segment de chemin valide.';

  @override
  String errorTopicFileExtensionMismatch(String extension) {
    return 'L’extension du fichier de sujet doit correspondre au format sélectionné ($extension).';
  }

  @override
  String get errorTopicFileNameInvalid =>
      'Le nom du fichier de sujet doit contenir uniquement des lettres, des chiffres, des traits de soulignement et des traits d’union.';

  @override
  String errorUnknown(String code) {
    return 'Erreur inconnue : $code';
  }

  @override
  String diagnosticWorkspaceFileStatFailed(String error) {
    return 'Impossible de lire les métadonnées du fichier : $error';
  }

  @override
  String get diagnosticWorkspaceScanSkipped =>
      'Espace de travail volumineux détecté. Certains fichiers ont été ignorés pour que l’application reste réactive.';

  @override
  String diagnosticWorkspaceScanInspectFailed(String error) {
    return 'Impossible d’inspecter l’entrée de l’espace de travail : $error';
  }

  @override
  String get diagnosticWorkspaceFileTooLarge =>
      'Le fichier dépasse la limite d’analyse automatique de la version bêta.';

  @override
  String diagnosticWorkspaceFileReadFailed(String error) {
    return 'Impossible de lire le fichier Markdown : $error';
  }

  @override
  String get diagnosticMarkdownAttributeMalformed =>
      'Bloc d’attributs de titre Writerside mal formé.';

  @override
  String diagnosticMarkdownHeadingDuplicateId(String id) {
    return 'ID de titre en double : « $id ».';
  }

  @override
  String get diagnosticWritersideTopicH1ConvertedToChapter =>
      'Les titres H1 de premier niveau supplémentaires sont traités comme des chapitres.';

  @override
  String get diagnosticWritersideMarkdownTopicMissingTitle =>
      'Le sujet Markdown Writerside n’a pas de titre H1 ni de titre dans le front matter.';

  @override
  String get diagnosticWritersideXmlTopicMissingTitle =>
      'Le sujet XML n’a pas de titre.';

  @override
  String diagnosticWritersideTopicFileMissingTitle(String fileName) {
    return 'Le sujet « $fileName » n’a pas de titre.';
  }

  @override
  String get diagnosticMarkdownFrontMatterMalformed =>
      'Le front matter n’est pas fermé.';

  @override
  String get diagnosticMarkdownRawHtmlUnsafe => 'Élément HTML non sûr.';

  @override
  String diagnosticMarkdownLinkUnresolvedTarget(String targetPath) {
    return 'La cible du lien n’existe pas : $targetPath';
  }

  @override
  String diagnosticMarkdownLinkUnresolvedAnchor(String anchor) {
    return 'L’ancre « $anchor » n’existe pas.';
  }

  @override
  String diagnosticMarkdownImageMissingAlt(String destination) {
    return 'L’image « $destination » ne contient pas de texte alternatif.';
  }

  @override
  String diagnosticMarkdownImageMissingFile(String destination) {
    return 'L’image n’existe pas : $destination';
  }

  @override
  String diagnosticInvalidXml(String message) {
    return 'XML non valide : $message';
  }

  @override
  String get diagnosticWritersideConfigInvalidRoot =>
      'La racine de writerside.cfg doit être <ihp>.';

  @override
  String get diagnosticWritersideConfigMissingSnippetsSrc =>
      'L’élément snippets n’a pas d’attribut src.';

  @override
  String get diagnosticWritersideConfigMissingInstanceGroupsSrc =>
      'L’élément instance-groups n’a pas d’attribut src.';

  @override
  String diagnosticWritersideConfigInvalidKeymapsMode(String mode) {
    return 'Mode de raccourcis clavier non pris en charge : $mode';
  }

  @override
  String get diagnosticWritersideConfigMissingInstanceSrc =>
      'La déclaration d’instance n’a pas d’attribut src.';

  @override
  String get diagnosticWritersideConfigMissingInstance =>
      'writerside.cfg ne déclare aucune instance.';

  @override
  String get diagnosticWritersideTreeInvalidRoot =>
      'La racine .tree doit être <instance-profile>.';

  @override
  String get diagnosticWritersideTreeMissingId =>
      'Le profil d’instance n’a pas d’attribut id.';

  @override
  String diagnosticWritersideTreeIdMismatch(String id) {
    return 'Le nom de base du fichier d’arborescence ne correspond pas à l’ID d’instance « $id ».';
  }

  @override
  String get diagnosticWritersideTreeMissingStartPage =>
      'Une instance qui n’est pas une bibliothèque n’a pas d’attribut start-page.';

  @override
  String diagnosticWritersideStartPageMissing(String startPage) {
    return 'La page de démarrage « $startPage » n’existe pas.';
  }

  @override
  String diagnosticWritersideTreeDuplicateTopic(String topic) {
    return 'Le sujet « $topic » apparaît plusieurs fois dans cette table des matières d’instance.';
  }

  @override
  String get diagnosticWritersideVariableMalformedDeclaration =>
      'La déclaration de variable doit avoir un nom et une valeur.';

  @override
  String diagnosticWritersideVariableDuplicateName(String name) {
    return 'La variable « $name » est déclarée plusieurs fois.';
  }

  @override
  String get diagnosticWritersideCategoryMissingId =>
      'La catégorie n’a pas d’ID.';

  @override
  String diagnosticWritersideCategoryDuplicateId(String id) {
    return 'La catégorie « $id » est déclarée plusieurs fois.';
  }

  @override
  String diagnosticWritersideCategoryDuplicateOrder(String order) {
    return 'L’ordre de catégorie « $order » est déclaré plusieurs fois.';
  }

  @override
  String get diagnosticWritersideTopicInvalidRoot =>
      'La racine .topic doit être <topic>.';

  @override
  String get diagnosticWritersideTopicMissingRootId =>
      'Le sujet XML n’a pas d’ID racine.';

  @override
  String diagnosticWritersideTopicRootIdMismatch(String id, String expectedId) {
    return 'L’ID racine du sujet XML « $id » doit correspondre au nom de fichier « $expectedId ».';
  }

  @override
  String diagnosticWritersideTopicDuplicateElementId(String elementId) {
    return 'L’ID d’élément « $elementId » apparaît plusieurs fois.';
  }

  @override
  String get diagnosticWritersideTopicAnchorMissingHref =>
      'L’élément <a> n’a pas d’attribut href.';

  @override
  String get diagnosticWritersideConfigMissing =>
      'Le mode Writerside nécessite writerside.cfg.';

  @override
  String diagnosticWritersideConfigMissingBuildConfigDirectory(
    String relativePath,
  ) {
    return 'Le répertoire configuré pour la compilation est introuvable : $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingApiSpecificationsDirectory(
    String relativePath,
  ) {
    return 'Le répertoire des spécifications d’API configuré est introuvable : $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingSnippetsDirectory(
    String relativePath,
  ) {
    return 'Le répertoire des extraits configuré est introuvable : $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingVarsFile(String relativePath) {
    return 'Le fichier de variables configuré est introuvable : $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingCategoriesFile(String relativePath) {
    return 'Le fichier de catégories configuré est introuvable : $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceGroupsFile(
    String relativePath,
  ) {
    return 'Le fichier de groupes d’instances configuré est introuvable : $relativePath';
  }

  @override
  String diagnosticWritersideConfigMissingInstanceTree(String source) {
    return 'L’arborescence d’instance enregistrée « $source » est introuvable.';
  }

  @override
  String diagnosticWritersideTopicReadFailed(String error) {
    return 'Impossible de lire le fichier de sujet : $error';
  }

  @override
  String diagnosticWritersideDefaultTopicsDirectoryMissing(
    String relativePath,
  ) {
    return 'Le répertoire des sujets par défaut est introuvable : $relativePath';
  }

  @override
  String diagnosticWritersideTopicsDirectoryMissing(String relativePath) {
    return 'Le répertoire des sujets configuré est introuvable : $relativePath';
  }

  @override
  String diagnosticWritersideImagesDirectoryMissing(String relativePath) {
    return 'Le répertoire des images configuré est introuvable : $relativePath';
  }

  @override
  String diagnosticWritersideTopicDuplicateId(String id) {
    return 'L’ID d’élément « $id » apparaît plusieurs fois.';
  }

  @override
  String diagnosticWritersideWebFileNameInvalid(
    String instanceId,
    String webFileName,
    String topic,
  ) {
    return 'L’instance \"$instanceId\" publie le nom de fichier web non valide \"$webFileName\" pour le sujet \"$topic\".';
  }

  @override
  String diagnosticWritersideWebFileNameCollision(
    String instanceId,
    String webFileName,
    String firstTopic,
    String secondTopic,
  ) {
    return 'L’instance \"$instanceId\" publie \"$firstTopic\" et \"$secondTopic\" sous le nom \"$webFileName\".';
  }

  @override
  String diagnosticWritersideTreeMissingTopic(String topic) {
    return 'La table des matières fait référence à un sujet manquant : « $topic ».';
  }

  @override
  String diagnosticWritersideTreeInvalidHref(String href) {
    return 'L’attribut href externe « $href » n’est pas valide.';
  }

  @override
  String diagnosticWritersideVariableUnresolved(String name) {
    return 'La variable « %$name% » n’est pas déclarée.';
  }

  @override
  String diagnosticWritersideTopicLinkUnresolved(String destination) {
    return 'Le lien vers le sujet « $destination » ne peut pas être résolu.';
  }

  @override
  String diagnosticWritersideAnchorUnresolved(
    String anchor,
    String targetName,
  ) {
    return 'L’ancre « $anchor » n’existe pas dans « $targetName ».';
  }

  @override
  String get diagnosticWritersideIncludeMissingFrom =>
      'L’élément <include> n’a pas d’attribut from.';

  @override
  String diagnosticWritersideIncludeSourceMissing(String from) {
    return 'La source d’inclusion « $from » n’existe pas.';
  }

  @override
  String diagnosticWritersideIncludeElementMissing(
    String elementId,
    String from,
  ) {
    return 'L’élément d’inclusion « $elementId » n’existe pas dans « $from ».';
  }

  @override
  String diagnosticWritersideCategoryUnresolved(String ref) {
    return 'La catégorie seealso « $ref » n’est pas déclarée.';
  }

  @override
  String diagnosticWritersideTopicAmbiguousReference(String reference) {
    return 'La référence de sujet « $reference » est ambiguë.';
  }

  @override
  String diagnosticUnknown(String code) {
    return 'Diagnostic inconnu : $code';
  }

  @override
  String get close => 'Fermer';

  @override
  String get git => 'Git';

  @override
  String get gitDiff => 'Diff Git';

  @override
  String get gitShowDiff => 'Afficher le diff';

  @override
  String gitDiffHunkRange(String oldRange, String newRange) {
    return 'ancien $oldRange → nouveau $newRange';
  }

  @override
  String get gitDiffNoLines => 'aucune ligne';

  @override
  String get gitUnavailableTitle => 'Git est indisponible';

  @override
  String gitUnavailableMessage(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'other':
          'Installez Git ou configurez BusyMark pour utiliser un exécutable Git disponible. $reason',
    });
    return '$_temp0';
  }

  @override
  String get gitOperationsRequireTrust =>
      'Les opérations Git nécessitent de faire confiance à cet espace de travail.';

  @override
  String get gitManageBranches => 'Gérer les branches';

  @override
  String get gitTrustRequiredTitle =>
      'Faire confiance à cet espace de travail pour Git ?';

  @override
  String get gitTrustRequiredMessage =>
      'BusyMark peut examiner certaines métadonnées du dépôt sans lui faire confiance. Accorder votre confiance active les opérations Git pour ce dépôt, qui peuvent exécuter les hooks, filtres, assistants d’identification et outils de signature configurés.';

  @override
  String get gitTrustWorkspace => 'Faire confiance à l’espace de travail';

  @override
  String get gitNotRepositoryTitle => 'Pas un dépôt Git';

  @override
  String get gitNotRepositoryMessage =>
      'Cet espace de travail ne se trouve pas dans un dépôt Git.';

  @override
  String get gitInitializeRepository => 'Initialiser le dépôt';

  @override
  String get gitDetachedHead => 'HEAD détachée';

  @override
  String gitDetachedHeadAt(String commit) {
    return 'Détachée sur $commit';
  }

  @override
  String get gitNoUpstream => 'Aucune branche en amont';

  @override
  String gitAheadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commits non poussés',
      one: '1 commit non poussé',
    );
    return '$_temp0';
  }

  @override
  String gitBehindCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commits à récupérer',
      one: '1 commit à récupérer',
    );
    return '$_temp0';
  }

  @override
  String get gitClean => 'Propre';

  @override
  String get gitConflicts => 'Conflits';

  @override
  String get gitChanges => 'Modifications';

  @override
  String get gitStaged => 'Indexés';

  @override
  String get gitUnstaged => 'Non indexés';

  @override
  String get gitHistory => 'Historique';

  @override
  String get gitBranches => 'Branches';

  @override
  String get gitActions => 'Actions Git';

  @override
  String get gitPull => 'Pull';

  @override
  String get gitFetch => 'Récupérer';

  @override
  String get gitPush => 'Push';

  @override
  String get gitCommit => 'Commit';

  @override
  String get gitSelectForCommit => 'Indexer le fichier';

  @override
  String get gitRemoveFromCommit => 'Désindexer le fichier';

  @override
  String get gitDiscard => 'Abandonner';

  @override
  String get gitOpenFile => 'Ouvrir le fichier';

  @override
  String get gitMarkResolved => 'Marquer comme résolu';

  @override
  String get gitUntracked => 'Fichiers non suivis';

  @override
  String get gitCommitMessage => 'Message de commit';

  @override
  String get gitCommitSelectedFiles => 'Fichiers sélectionnés';

  @override
  String get gitCommitNoSelectedFiles =>
      'Indexez au moins un fichier avant de créer le commit.';

  @override
  String gitStagedFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers indexés',
      one: '1 fichier indexé',
    );
    return '$_temp0';
  }

  @override
  String get gitOutsideWorkspace => 'Hors de l’espace de travail';

  @override
  String get gitCommitMessageRequired => 'Saisissez un message de commit.';

  @override
  String get gitCreateBranch => 'Créer une branche';

  @override
  String get gitNewBranch => 'Nouvelle branche';

  @override
  String get gitBranchName => 'Nom de la branche';

  @override
  String get gitSwitchBranch => 'Changer';

  @override
  String get gitNoChanges => 'Aucune modification';

  @override
  String get gitNoHistory => 'Aucun historique';

  @override
  String get gitNoBranches => 'Aucune branche';

  @override
  String get gitNoDiff => 'Aucun diff à afficher';

  @override
  String get gitBinaryFile =>
      'Fichier binaire. BusyMark n’affiche pas les patchs binaires.';

  @override
  String gitBinaryFileInfo(int size) {
    return 'Fichier binaire ($size octets). BusyMark n’affiche pas les correctifs binaires.';
  }

  @override
  String get gitUnsavedChangesBanner =>
      'Les modifications non enregistrées de l’éditeur ne sont incluses qu’après leur enregistrement.';

  @override
  String get gitConfirmDiscardTitle => 'Abandonner les modifications Git ?';

  @override
  String gitConfirmDiscardTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Toutes les modifications indexées et non indexées des fichiers suivis sélectionnés seront restaurées vers HEAD.',
      one:
          'Toutes les modifications indexées et non indexées du fichier suivi sélectionné seront restaurées vers HEAD.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardUntracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les fichiers non suivis sélectionnés seront supprimés.',
      one: 'Le fichier non suivi sélectionné sera supprimé.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmDiscardMixed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les fichiers sélectionnés seront restaurés ou supprimés selon leur état Git.',
      one:
          'Le fichier sélectionné sera restauré ou supprimé selon son état Git.',
    );
    return '$_temp0';
  }

  @override
  String gitConfirmSwitchBranchTitle(String branch) {
    return 'Passer à $branch ?';
  }

  @override
  String get gitConfirmSwitchBranchMessage =>
      'BusyMark rechargera l’espace de travail depuis le disque après le changement de branche par Git.';

  @override
  String get gitConfirmPushSetUpstreamTitle => 'Définir la branche en amont ?';

  @override
  String gitConfirmPushSetUpstreamMessage(String branch) {
    return 'Cette branche n’a pas de branche en amont. BusyMark peut pousser $branch et définir sa branche en amont lorsqu’un seul dépôt distant est configuré.';
  }

  @override
  String get gitProjectHistory => 'Historique du projet';

  @override
  String get gitFileHistory => 'Historique du fichier';

  @override
  String get gitFileHistoryRequiresOpenFile =>
      'L’historique du fichier nécessite un fichier Markdown ouvert.';

  @override
  String get gitLoadMore => 'Charger plus';

  @override
  String get gitChangesInCommit => 'Modifications de ce commit';

  @override
  String get gitCompareWithCurrent => 'Comparer avec la version actuelle';

  @override
  String get gitRestoreVersion => 'Restaurer cette version';

  @override
  String get gitConfirmRestoreTitle => 'Restaurer cette version du fichier ?';

  @override
  String get gitConfirmRestoreMessage =>
      'BusyMark remplacera le fichier actuel de l’arbre de travail par la version sélectionnée du commit. Le fichier restauré restera non indexé.';

  @override
  String get gitCommitActions => 'Actions du commit';

  @override
  String get gitResetCurrentBranchToHere =>
      'Réinitialiser la branche actuelle ici…';

  @override
  String gitResetCurrentBranchTitle(String branch, String commit) {
    return 'Réinitialiser $branch sur $commit ?';
  }

  @override
  String gitResetCurrentBranchMessage(String branch, String commit) {
    return 'Cette action déplace la branche $branch sur le commit $commit. Choisissez comment Git met à jour l’index et l’arbre de travail.';
  }

  @override
  String get gitReset => 'Réinitialiser';

  @override
  String get gitResetModeSoft => 'Soft';

  @override
  String get gitResetModeSoftDescription =>
      'Déplacer uniquement la branche. Conserver l’index et l’arbre de travail ; les différences par rapport au commit sélectionné restent indexées.';

  @override
  String get gitResetModeMixed => 'Mixed';

  @override
  String get gitResetModeMixedDescription =>
      'Déplacer la branche et réinitialiser l’index. Conserver l’arbre de travail, en laissant les différences non indexées.';

  @override
  String get gitResetModeHard => 'Hard';

  @override
  String get gitResetModeHardDescription =>
      'Déplacer la branche et réinitialiser l’index et l’arbre de travail. Les modifications suivies sont abandonnées ; les fichiers non suivis qui bloquent l’opération peuvent être supprimés.';

  @override
  String get gitResetModeKeep => 'Keep';

  @override
  String get gitResetModeKeepDescription =>
      'Déplacer la branche et réinitialiser les fichiers suivis tout en conservant les modifications locales. Git abandonne si elles entrent en conflit avec la réinitialisation.';

  @override
  String gitAdditionsDeletions(int additions, int deletions) {
    return '+$additions -$deletions';
  }

  @override
  String get fileActions => 'Actions sur le fichier';

  @override
  String get actions => 'Actions';

  @override
  String get gitStatusAdded => 'Ajouté';

  @override
  String get gitStatusDeleted => 'Supprimé';

  @override
  String get gitStatusRenamed => 'Renommé';

  @override
  String get gitStatusCopied => 'Copié';

  @override
  String get gitStatusUntracked => 'Non suivi';

  @override
  String get gitStatusConflicted => 'En conflit';

  @override
  String get gitStatusIgnored => 'Ignoré';

  @override
  String get gitStatusTypeChanged => 'Type modifié';

  @override
  String get gitStatusModified => 'Modifié';

  @override
  String get gitStatusUnknown => 'Inconnu';

  @override
  String get gitErrorUnavailable => 'Git est indisponible.';

  @override
  String get gitErrorNotRepository =>
      'Cet espace de travail n’est pas un dépôt Git.';

  @override
  String get gitErrorUnsafePath => 'BusyMark a bloqué un chemin Git non sûr.';

  @override
  String get gitErrorInvalidBranchName => 'Saisissez un nom de branche valide.';

  @override
  String get gitErrorNoRemote => 'Aucun dépôt Git distant n’est configuré.';

  @override
  String get gitErrorNoUpstream => 'Aucune branche en amont n’est configurée.';

  @override
  String get gitErrorMultipleRemotes =>
      'Plusieurs dépôts distants sont configurés. Choisissez une branche en amont en dehors de cette version de BusyMark.';

  @override
  String get gitErrorDirtyWorkspace =>
      'Enregistrez ou abandonnez les modifications de l’éditeur BusyMark avant de changer de branche.';

  @override
  String get gitErrorResetDirtyWorkspace =>
      'Enregistrez ou abandonnez les modifications de l’éditeur BusyMark avant de réinitialiser la branche actuelle.';

  @override
  String get gitErrorRestoreStagedFile =>
      'Retirez le fichier de l’index avant de restaurer une version antérieure.';

  @override
  String get gitErrorResetDetachedHead =>
      'Basculez sur une branche avant de la réinitialiser.';

  @override
  String get gitErrorDiverged =>
      'La branche a divergé. Résolvez la fusion ou le rebasage en dehors de cette version de BusyMark.';

  @override
  String get gitErrorAuthorIdentity =>
      'Git a besoin d’un nom et d’une adresse e-mail d’auteur avant de pouvoir valider.';

  @override
  String get gitAuthorIdentityTitle => 'Identité de l’auteur Git';

  @override
  String get gitAuthorIdentityMessage =>
      'Saisissez l’identité que Git doit enregistrer dans les validations. BusyMark l’enregistrera et réessaiera cette validation.';

  @override
  String get gitAuthorName => 'Nom';

  @override
  String get gitAuthorEmail => 'E-mail';

  @override
  String get gitAuthorIdentityGlobal => 'Utiliser pour tous les dépôts';

  @override
  String get gitAuthorIdentityGlobalDescription =>
      'Avec l’installation Snap, ce réglage s’applique aux dépôts ouverts dans BusyMark.';

  @override
  String get gitSaveIdentityAndCommit => 'Enregistrer et valider';

  @override
  String get gitErrorAuthentication => 'L’authentification Git a échoué.';

  @override
  String get gitErrorNetwork => 'L’opération réseau Git a échoué.';

  @override
  String get gitErrorConflict => 'Git a signalé des conflits non résolus.';

  @override
  String get gitErrorCommandFailed => 'La commande Git a échoué.';

  @override
  String get syntaxReference => 'Référence de syntaxe';

  @override
  String get syntaxReferenceMarkdownBlocks => 'Blocs Markdown';

  @override
  String get syntaxReferenceMarkdownBlocksDescription =>
      'Structures de blocs prises en charge dans la source Markdown et l’aperçu.';

  @override
  String get syntaxReferenceInlineFormatting => 'Markdown en ligne';

  @override
  String get syntaxReferenceInlineFormattingDescription =>
      'Mise en forme utilisable dans les paragraphes, listes et cellules de tableau.';

  @override
  String get syntaxReferenceRawHtmlBlocks => 'Blocs HTML bruts';

  @override
  String get syntaxReferenceRawHtmlBlocksDescription =>
      'Balises HTML de bloc sûres rendues par les widgets d’aperçu BusyMark.';

  @override
  String get syntaxReferenceRawHtmlInline => 'Balises HTML brutes en ligne';

  @override
  String get syntaxReferenceRawHtmlInlineDescription =>
      'Balises HTML en ligne sûres rendues sans afficher les balises littérales.';

  @override
  String get syntaxReferenceHeadings => 'Titres';

  @override
  String get syntaxReferenceParagraphs => 'Paragraphes';

  @override
  String get syntaxReferenceLists => 'Listes';

  @override
  String get syntaxReferenceHtmlContainers => 'Conteneurs';

  @override
  String get syntaxReferenceHtmlTextBlocks => 'Blocs de texte';

  @override
  String get syntaxReferenceHtmlFigures => 'Figures et images';

  @override
  String get syntaxReferenceHtmlPreformatted => 'Code préformaté';

  @override
  String get syntaxReferenceHtmlDisclosure => 'Blocs dépliables';

  @override
  String get syntaxReferenceHtmlDescriptionLists => 'Listes de description';

  @override
  String get syntaxReferenceHtmlFormattingTags => 'Balises de mise en forme';

  @override
  String get syntaxReferenceHtmlInlineCodeTags => 'Balises de code en ligne';

  @override
  String get syntaxReferenceHtmlNeutralInlineTags =>
      'Balises de texte sémantique';

  @override
  String get syntaxReferenceSanitizedPreviewDescription =>
      'Le HTML autorisé est converti en blocs d’aperçu BusyMark et n’est pas rendu dans un navigateur.';

  @override
  String get syntaxReferenceSourcePreservedDescription =>
      'Le HTML brut non modifié est enregistré exactement comme texte source.';

  @override
  String get syntaxReferenceMarkdownInsideHtmlDescription =>
      'Les marqueurs Markdown dans le HTML brut sont affichés comme texte littéral.';

  @override
  String get syntaxReferenceBlockedContentDescription =>
      'Les scripts, styles, cadres, formulaires, SVG, MathML, événements et attributs dangereux sont bloqués.';

  @override
  String get syntaxReferenceSafeUrlsDescription =>
      'Les liens acceptent http, https, mailto, tel, les URL relatives et les fragments ; les schémas dangereux sont bloqués.';

  @override
  String get syntaxReferenceCategory => 'Catégorie';

  @override
  String get syntaxReferenceCategoryHtml => 'HTML';

  @override
  String get syntaxReferenceCategoryDiagramsAndApi => 'Diagrammes et API';

  @override
  String get syntaxReferenceCategoryMathematics => 'Mathématiques';

  @override
  String get syntaxReferenceExample => 'Exemple';

  @override
  String get syntaxReferenceIdentifiers => 'Identifiants et alias';

  @override
  String get syntaxReferenceScope => 'Portée';

  @override
  String get syntaxReferenceLimitation => 'Limite de BusyMark';

  @override
  String get syntaxReferenceOfficialDocumentation => 'Documentation officielle';

  @override
  String get syntaxReferenceScopeWritersideMarkdown =>
      'Markdown Writerside uniquement';

  @override
  String get syntaxReferenceScopeWritersideMarkdownAndXml =>
      'Markdown Writerside et XML Writerside uniquement';

  @override
  String get syntaxReferenceMarkdownDescription =>
      'Les formes Markdown essentielles que BusyMark peut créer et prévisualiser.';

  @override
  String get syntaxReferenceParagraphExample => 'Un paragraphe de texte.';

  @override
  String get syntaxReferenceTableLimitation =>
      'Les tableaux utilisent la syntaxe à barres verticales de GitHub Flavored Markdown.';

  @override
  String get syntaxReferenceHardBreakIdentifiers =>
      'deux espaces en fin de ligne, \\, <br>';

  @override
  String get syntaxReferenceHtmlDescription =>
      'BusyMark accepte un sous-ensemble sûr et ciblé de HTML brut dans la source Markdown.';

  @override
  String get syntaxReferenceDiagramsDescription =>
      'Les blocs délimités Mermaid, PlantUML, D2 et OpenAPI fonctionnent dans la source Markdown. Les identifiants de bloc sont insensibles à la casse et BusyMark conserve leur orthographe d’origine.';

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
      'Utilisez du contenu YAML ou JSON dans un bloc délimité. BusyMark ne considère pas un document YAML ou JSON complet quelconque comme une référence OpenAPI.';

  @override
  String get syntaxReferenceSemanticDiagramBlocks =>
      'Blocs de code sémantiques pour diagrammes';

  @override
  String get syntaxReferenceSemanticDiagramLimitation =>
      'Les formes sémantiques code-block et src prennent en charge Mermaid, PlantUML et D2, mais pas OpenAPI, et uniquement dans les projets Writerside.';

  @override
  String get syntaxReferenceReferencedDiagramSource =>
      'Source de diagramme référencée';

  @override
  String get syntaxReferenceReferencedDiagramLimitation =>
      'Les chemins doivent être relatifs et rester dans le projet Writerside ouvert ; la forme bloc délimité avec src est réservée au Markdown Writerside.';

  @override
  String get syntaxReferenceMathematicsDescription =>
      'BusyMark prend en charge les expressions TeX, pas les documents TeX ou LaTeX complets.';

  @override
  String get syntaxReferenceInlineMath => 'Formule en ligne';

  @override
  String get syntaxReferenceGithubMath =>
      'Formule GitHub avec dollar et accent grave';

  @override
  String get syntaxReferenceDisplayMath => 'Formule affichée';

  @override
  String get syntaxReferenceMathFence => 'Bloc délimité math';

  @override
  String get syntaxReferenceTexFence => 'Bloc délimité tex';

  @override
  String get syntaxReferenceMathDelimitersLimitation =>
      'BusyMark ne reconnaît pas \\(...\\) ni \\[...\\] comme délimiteurs mathématiques Markdown.';

  @override
  String get syntaxReferenceTexFenceLimitation =>
      'En dehors du mode Writerside, un bloc tex reste un bloc de code ordinaire.';

  @override
  String get syntaxReferenceWritersideMathElement => 'Élément math Writerside';

  @override
  String get syntaxReferenceWritersideMathElementLimitation =>
      'L’élément math est une syntaxe sémantique Writerside, et non du MathML HTML brut autorisé.';

  @override
  String get syntaxReferenceSemanticTexBlock => 'Bloc de code TeX sémantique';

  @override
  String get syntaxReferenceWritersideDescription =>
      'Ces extensions ciblées ne sont interprétées que dans les projets Writerside ouverts.';

  @override
  String get syntaxReferenceAdmonitionBlockquote => 'Citation d’avertissement';

  @override
  String get syntaxReferenceAdmonitionLimitation =>
      'Une citation simple est un conseil en Markdown Writerside ; elle reste une citation ordinaire en Markdown ordinaire.';

  @override
  String get syntaxReferenceSemanticAdmonitions => 'Avertissements sémantiques';

  @override
  String get syntaxReferenceSemanticMarkupLimitation =>
      'Le Markdown ordinaire n’interprète pas ces éléments sémantiques Writerside.';

  @override
  String get syntaxReferenceCollapsibleHeading => 'Titre repliable';

  @override
  String get syntaxReferenceCollapsibleCode => 'Bloc de code repliable';

  @override
  String get syntaxReferenceSemanticCollapsibles =>
      'Contenu sémantique repliable';

  @override
  String get syntaxReferenceSemanticCollapsiblesLimitation =>
      'BusyMark prend en charge les formes repliables chapter, procedure, code-block et liste de définitions, pas l’intégralité du catalogue Writerside.';

  @override
  String get syntaxReferenceSemanticCodeBlocks =>
      'Blocs de code sémantiques pour les formules et diagrammes';

  @override
  String get syntaxReferenceVideo => 'Vidéo Writerside';

  @override
  String get syntaxReferenceVideoLimitation =>
      'Une vidéo locale utilise une image preview-src locale ; les sources hébergées doivent être des URL HTTPS YouTube ou Vimeo prises en charge.';

  @override
  String get exportAsPdf => 'Exporter en PDF';

  @override
  String get pdfExportDescription =>
      'Choisissez la mise en page pour obtenir un PDF soigné et autonome.';

  @override
  String get pdfRemoteImagesNote =>
      'Les images distantes ne sont pas téléchargées pendant l’exportation. Les images locales sont incluses lorsqu’elles sont disponibles.';

  @override
  String get pdfPageSize => 'Format de page';

  @override
  String get pdfPageSizeA4 => 'A4';

  @override
  String get pdfPageSizeLetter => 'Lettre';

  @override
  String get pdfOrientation => 'Orientation';

  @override
  String get pdfPortrait => 'Portrait';

  @override
  String get pdfLandscape => 'Paysage';

  @override
  String get pdfMargins => 'Marges';

  @override
  String get pdfMarginNarrow => 'Étroites';

  @override
  String get pdfMarginNormal => 'Normales';

  @override
  String get pdfMarginWide => 'Larges';

  @override
  String get pdfIncludePageNumbers => 'Inclure les numéros de page';

  @override
  String get export => 'Exporter';

  @override
  String get exportFormat => 'Format de sortie';

  @override
  String get exportingPdf => 'Exportation du PDF…';

  @override
  String get fileTypePdf => 'Document PDF';

  @override
  String pdfExported(String fileName) {
    return '$fileName a été exporté.';
  }

  @override
  String pdfExportedWithWarnings(String fileName, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avertissements',
      one: '1 avertissement',
    );
    return '$fileName a été exporté avec $_temp0.';
  }

  @override
  String get pdfExportUnavailable =>
      'Le composant d’exportation PDF est manquant. Réinstallez BusyMark et réessayez.';

  @override
  String get pdfExportTimedOut =>
      'L’exportation PDF a pris trop de temps et a été arrêtée.';

  @override
  String get pdfExportFailed =>
      'BusyMark n’a pas pu exporter ce document en PDF.';

  @override
  String get visualizationRendering => 'Rendu en cours…';

  @override
  String get visualizationStale => 'Affichage du dernier rendu valide';

  @override
  String get visualizationShowSource => 'Afficher la source';

  @override
  String get visualizationShowRender => 'Afficher le rendu';

  @override
  String get visualizationFitWidth => 'Ajuster à la largeur';

  @override
  String get visualizationSaveImage => 'Enregistrer l’image';

  @override
  String get visualizationCopyImage => 'Copier l’image';

  @override
  String get visualizationImageCopied => 'Image copiée';

  @override
  String get visualizationOpenApiReference => 'Ouvrir la référence de l’API';

  @override
  String get visualizationValid => 'Valide';

  @override
  String get visualizationInvalid => 'Invalide';

  @override
  String get visualizationServers => 'Serveurs';

  @override
  String get visualizationPaths => 'Chemins';

  @override
  String get visualizationOperations => 'Opérations';

  @override
  String get visualizationTags => 'Étiquettes';

  @override
  String get visualizationNoOperations => 'Aucune opération correspondante';

  @override
  String get visualizationSearchOperations => 'Rechercher des opérations';

  @override
  String get visualizationRenderFailed =>
      'Impossible de générer cette visualisation.';

  @override
  String get visualizationRetry => 'Réessayer';

  @override
  String visualizationSaved(String fileName) {
    return 'Fichier enregistré : $fileName';
  }

  @override
  String get shortcutExportPdfDescription =>
      'Exporter le document actif ou le module Writerside en PDF.';

  @override
  String get instances => 'Instances';

  @override
  String get newInstance => 'Nouvelle instance';

  @override
  String get newTocLibrary => 'Nouvelle bibliothèque de sommaire';

  @override
  String get editInstance => 'Modifier l’instance';

  @override
  String get openTocFile => 'Ouvrir le fichier de table des matières';

  @override
  String get createInstance => 'Créer une instance';

  @override
  String get createTocLibrary => 'Créer une bibliothèque de sommaire';

  @override
  String get instanceContent => 'Contenu';

  @override
  String get instanceContentSource => 'Créer à partir de';

  @override
  String get emptyInstance => 'Instance vide';

  @override
  String get markdownFiles => 'Fichiers Markdown locaux';

  @override
  String get chooseMarkdownFolder => 'Choisir un dossier Markdown';

  @override
  String get errorWritersideInstanceImportSourceRequired =>
      'Choisissez un dossier contenant des fichiers Markdown.';

  @override
  String get instanceAppearance => 'Apparence';

  @override
  String get instanceColor => 'Couleur de l’icône';

  @override
  String get instanceVersion => 'Version';

  @override
  String instanceVersionInherited(String version) {
    return 'Si ce champ est vide, la version du projet $version est utilisée.';
  }

  @override
  String get instanceWebPath => 'Chemin web';

  @override
  String get instanceStatus => 'État';

  @override
  String get instanceStatusRelease => 'Version stable';

  @override
  String get instanceStatusEap => 'Accès anticipé';

  @override
  String get instanceStatusDeprecated => 'Obsolète';

  @override
  String get allowSearchEngineIndexing =>
      'Autoriser l’indexation par les moteurs de recherche';

  @override
  String get allowSearchEngineIndexingDescription =>
      'Autoriser les moteurs de recherche externes à indexer cette sortie.';

  @override
  String get offlineArtifact => 'Artefact hors ligne';

  @override
  String get offlineArtifactDescription =>
      'Regrouper les ressources pour que la documentation générée soit autonome.';

  @override
  String get instanceOutputSettings => 'Paramètres de sortie';

  @override
  String get markdownImportSource => 'Source Markdown';

  @override
  String get markdownImportFiles => 'Fichiers Markdown';

  @override
  String get selectNone => 'Ne rien sélectionner';

  @override
  String markdownFilesFound(int count) {
    return '$count fichier(s) Markdown trouvé(s)';
  }

  @override
  String get noMarkdownFilesFound =>
      'Aucun fichier Markdown n’a été trouvé dans ce dossier.';

  @override
  String get copyReferencedMedia => 'Copier les médias référencés';

  @override
  String get copyReferencedMediaDescription =>
      'Copier les images et vidéos locales référencées par les fichiers sélectionnés en conservant les chemins relatifs.';

  @override
  String get instanceIdRenameWarningTitle =>
      'Renommer l’identifiant de l’instance ?';

  @override
  String instanceIdRenameWarning(String oldId, String newId) {
    return 'BusyMark renommera le fichier .tree et mettra à jour les références du projet Writerside de « $oldId » vers « $newId ». Les scripts de publication ne sont pas modifiés et doivent être mis à jour séparément.';
  }

  @override
  String get renameAndUpdateReferences =>
      'Renommer et mettre à jour les références';

  @override
  String get tocLibraryDescription =>
      'Une bibliothèque de sommaire stocke des sections réutilisables et ne produit pas sa propre sortie.';

  @override
  String get defaultTocLibraryName => 'Sommaire partagé';

  @override
  String get instanceColorAutomatic => 'Automatique';

  @override
  String get instanceColorBlue => 'Bleu';

  @override
  String get instanceColorGreen => 'Vert';

  @override
  String get instanceColorOrange => 'Orange';

  @override
  String get instanceColorPurple => 'Violet';

  @override
  String get instanceColorRed => 'Rouge';

  @override
  String get instanceColorTeal => 'Sarcelle';

  @override
  String get instanceColorYellow => 'Jaune';

  @override
  String get errorWritersideInstanceNameRequired =>
      'Saisissez un nom d’instance.';

  @override
  String errorWritersideInstanceIdExists(String id) {
    return 'Une instance avec l’identifiant « $id » existe déjà.';
  }

  @override
  String errorWritersideInstanceTreeExists(String path) {
    return 'L’arbre de l’instance existe déjà : $path';
  }

  @override
  String errorWritersideInstanceImportSourceMissing(String path) {
    return 'Le dossier source Markdown n’existe pas : $path';
  }

  @override
  String get errorWritersideInstanceImportSelectionRequired =>
      'Sélectionnez au moins un fichier Markdown à importer.';

  @override
  String errorWritersideInstanceImportFileInvalid(String path) {
    return 'Ce fichier n’est pas un fichier Markdown lisible dans la source sélectionnée : $path';
  }

  @override
  String errorWritersideInstanceImportTargetExists(String path) {
    return 'L’importation écraserait un fichier de projet existant : $path';
  }

  @override
  String get errorWritersideInstanceFilesChanged =>
      'Les fichiers de l’instance ont changé sur le disque. Vérifiez-les et réessayez.';

  @override
  String errorWritersideInstanceRollbackFailed(String paths) {
    return 'BusyMark n’a pas pu annuler complètement la modification de l’instance. Vérifiez ces fichiers avant de continuer : $paths';
  }

  @override
  String get errorWritersideInstanceLibraryImport =>
      'Une bibliothèque TOC ne peut pas importer de sujets Markdown.';

  @override
  String get errorWritersideInstanceWebPathInvalid =>
      'Le chemin web doit tenir sur une seule ligne.';

  @override
  String get errorWritersideInstanceConfigurationInvalid =>
      'La configuration de l’instance Writerside n’est pas valide. Corrigez ses diagnostics et réessayez.';

  @override
  String get errorWritersideInstanceTemporaryFile =>
      'BusyMark n’a pas pu préparer les modifications de l’instance en toute sécurité.';

  @override
  String diagnosticWritersideTreeInvalidStatus(String status) {
    return 'État d’instance inconnu « $status ». Utilisez release, eap ou deprecated.';
  }

  @override
  String diagnosticWritersideDuplicateInstanceId(String id) {
    return 'L’identifiant d’instance « $id » est utilisé par plusieurs fichiers d’arbre.';
  }

  @override
  String get diagnosticWritersideBuildProfilesInvalidRoot =>
      'buildprofiles.xml doit avoir un élément racine <buildprofiles>.';

  @override
  String diagnosticWritersideBuildProfilesInvalidBoolean(
    String name,
    String value,
  ) {
    return 'La valeur $name « $value » doit être true ou false.';
  }

  @override
  String get diagnosticWritersideBuildProfileMissingInstance =>
      'Un élément <build-profile> doit indiquer un identifiant d’instance.';

  @override
  String get diagnosticWritersideTreeInvalidInclude =>
      'Un élément <include> d’arbre doit indiquer à la fois from et element-id.';

  @override
  String get diagnosticWritersideTreeMissingSnippetId =>
      'Un élément <snippet> d’arbre doit indiquer un id.';

  @override
  String get diagnosticWritersideTreeInvalidCrossInstanceReference =>
      'Une référence de sommaire entre instances doit indiquer à la fois ref et in.';

  @override
  String get diagnosticWritersideTreeConflictingTargets =>
      'Un élément de sommaire ne peut pas cibler plusieurs sujets, références, liens ou redirections.';

  @override
  String diagnosticWritersideTreeDuplicateElementId(String id) {
    return 'L’identifiant d’élément d’arbre « $id » est déclaré plusieurs fois.';
  }

  @override
  String get diagnosticWritersideInstanceGroupsInvalidRoot =>
      'Le fichier de groupes d’instances doit avoir un élément racine <instance-groups>.';

  @override
  String get diagnosticWritersideInstanceGroupInvalid =>
      'Un groupe d’instances doit indiquer un id et une liste d’instances non vides.';

  @override
  String diagnosticWritersideInstanceGroupDuplicateId(String id) {
    return 'L’identifiant de groupe d’instances « $id » est déclaré plusieurs fois.';
  }

  @override
  String diagnosticWritersideExternalTreeInclude(
    String source,
    String id,
    String origin,
  ) {
    return 'L’inclusion de sommaire « $source#$id » appartient au module externe « $origin » et ne peut pas être développée dans cet espace de travail.';
  }

  @override
  String diagnosticWritersideTreeIncludeElementMissing(
    String source,
    String id,
  ) {
    return 'L’élément d’arbre « $id » n’existe pas dans l’arbre enregistré « $source ».';
  }

  @override
  String diagnosticWritersideTreeCircularInclude(String source, String id) {
    return 'L’inclusion d’arbre « $source#$id » crée un cycle.';
  }

  @override
  String diagnosticWritersideUnknownInstanceGroup(String group) {
    return 'La condition d’instance référence le groupe inconnu « @$group ».';
  }

  @override
  String diagnosticWritersideReferenceInstanceMissing(String instance) {
    return 'La référence entre instances cible l’instance inconnue « $instance ».';
  }

  @override
  String diagnosticWritersideReferenceTopicMissing(
    String topic,
    String instance,
  ) {
    return 'Le sujet « $topic » n’est pas dans l’instance référencée « $instance ».';
  }

  @override
  String get download => 'Télécharger';

  @override
  String get exportWritersideAsPdf => 'Exporter Writerside au format PDF';

  @override
  String get writersidePdfContent => 'Contenu de l’exportation';

  @override
  String get writersidePdfPage => 'Page';

  @override
  String get exportingWritersidePdf => 'Exportation du PDF Writerside…';

  @override
  String get ai => 'IA';

  @override
  String get aiLocalOllama => 'Ollama local';

  @override
  String get aiDisabled => 'Désactivé';

  @override
  String get aiExplicitEditingDescription =>
      'L’édition par IA est déclenchée explicitement. BusyMark envoie uniquement le contexte affiché au fournisseur sélectionné et n’applique jamais une proposition sans validation.';

  @override
  String get aiProvider => 'Fournisseur d’IA';

  @override
  String get aiDefaultProvider => 'Fournisseur par défaut';

  @override
  String get aiConfigureProvider => 'Configurer le fournisseur';

  @override
  String get aiChooseProvider => 'Choisir un fournisseur d’IA';

  @override
  String get aiOllamaEndpoint => 'Point de terminaison Ollama';

  @override
  String get aiOllamaModel => 'Modèle Ollama';

  @override
  String get aiTestConnection => 'Tester la connexion';

  @override
  String get aiTestingConnection => 'Test en cours…';

  @override
  String aiConnectionReady(int count) {
    return 'Connecté. $count modèle(s) installé(s) trouvé(s).';
  }

  @override
  String get aiNoModels => 'Aucun modèle sélectionné.';

  @override
  String get aiConnectionFailed =>
      'BusyMark n’a pas pu vérifier la génération de texte par IA.';

  @override
  String get aiConfigureFirst =>
      'Activez un fournisseur d’IA et vérifiez un modèle dans Paramètres → IA.';

  @override
  String get aiEditWithAi => 'Modifier avec l’IA';

  @override
  String get aiRefineWithAi => 'Améliorer avec l’IA';

  @override
  String get aiInstruction => 'Consigne';

  @override
  String get aiChangeTarget => 'Contenu à modifier';

  @override
  String get aiSharedContext => 'Contexte partagé';

  @override
  String get aiTargetSelection => 'Contenu sélectionné';

  @override
  String get aiTargetInsertAfterBlock => 'Insérer après le bloc actuel';

  @override
  String get aiTargetCurrentBlock => 'Bloc actuel';

  @override
  String get aiTargetCurrentSection => 'Section actuelle';

  @override
  String get aiTargetCompleteDocument => 'Document complet';

  @override
  String get aiContextNone => 'Aucun contexte du document';

  @override
  String get aiContextSelection => 'Contenu sélectionné';

  @override
  String get aiContextCurrentBlock => 'Bloc actuel';

  @override
  String get aiContextCurrentSection => 'Section actuelle';

  @override
  String get aiContextCompleteDocument => 'Document complet';

  @override
  String get aiGenerating => 'Génération de la proposition…';

  @override
  String get aiProposal => 'Proposition de l’IA';

  @override
  String get aiGenerateProposal => 'Générer la proposition';

  @override
  String aiContextDisclosure(int count) {
    return 'Le fournisseur sélectionné recevra $count caractères du contexte affiché.';
  }

  @override
  String get aiOriginal => 'Texte d’origine';

  @override
  String get aiSuggested => 'Suggestion';

  @override
  String get aiApplyProposal => 'Appliquer la proposition';

  @override
  String aiTokenUsage(int input, int output) {
    return '$input jetons d’entrée · $output jetons de sortie';
  }

  @override
  String get aiStaleProposal =>
      'Le document a changé pendant la génération de cette proposition. Relancez l’action.';

  @override
  String get gitAiStagedChangesChanged =>
      'Les modifications indexées ont changé pendant la génération de ce message de commit. Relancez l’action.';

  @override
  String get aiViewContext => 'Afficher le contexte envoyé';

  @override
  String get aiReviewExactContent => 'Vérifier le contenu exact';

  @override
  String get aiContentToChange => 'Contenu à modifier';

  @override
  String get aiContentSentToAi => 'Contenu envoyé à l’IA';

  @override
  String get aiApiKey => 'Clé API';

  @override
  String get aiApiKeyEnterHint => 'Saisissez une clé API du fournisseur';

  @override
  String get aiReplaceApiKey => 'Remplacer la clé API';

  @override
  String get aiSaveApiKey => 'Ajouter une clé API';

  @override
  String get aiRemoveApiKey => 'Supprimer la clé API';

  @override
  String get aiCredentialSaved =>
      'La clé API a été enregistrée dans le trousseau d’identifiants du système.';

  @override
  String get aiCredentialRemoved => 'La clé API enregistrée a été supprimée.';

  @override
  String get aiModelRouting => 'Sélection du modèle';

  @override
  String get aiAutomaticRouting => 'Automatique selon la tâche';

  @override
  String get aiFixedModelRouting => 'Utiliser le modèle sélectionné';

  @override
  String get aiPreferredModel => 'Modèle préféré';

  @override
  String get aiModel => 'Modèle';

  @override
  String aiUsageThisMonth(int requests, int input, int output) {
    return '$requests requêtes · $input jetons d’entrée · $output jetons de sortie';
  }

  @override
  String aiCloudConsentTitle(String provider) {
    return 'Envoyer du contenu à $provider ?';
  }

  @override
  String aiCloudConsentEnable(String provider) {
    return 'Activer $provider';
  }

  @override
  String get aiCloudConsentMessage =>
      'Seul le contenu affiché dans chaque boîte de dialogue de validation de l’IA est envoyé. Les requêtes sont sans état, les propositions doivent être validées et la clé API est conservée dans le trousseau d’identifiants du système Linux.';

  @override
  String aiCloudConsentRequired(String provider) {
    return 'Confirmez d’abord le partage de données avec $provider dans Paramètres → IA.';
  }

  @override
  String aiGenerationVerified(String model, int count) {
    return 'Génération vérifiée avec $model. $count modèles compatibles disponibles.';
  }

  @override
  String get aiColdStartObserved =>
      'Un démarrage à froid du modèle local a été détecté.';

  @override
  String get aiNoCompatibleModels =>
      'Aucun modèle de génération de texte compatible n’est disponible.';

  @override
  String get aiEnableProvider => 'Activez d’abord un fournisseur d’IA.';

  @override
  String get aiDraftCommitMessage => 'Rédiger un message de commit';

  @override
  String get aiDrafting => 'Rédaction…';

  @override
  String get aiDraftWithAi => 'Rédiger avec l’IA';

  @override
  String diagnosticMarkdownHeadingSkippedLevel(int level, int previousLevel) {
    return 'Le titre de niveau $level suit le niveau $previousLevel ; vérifiez l’imbrication des sections.';
  }

  @override
  String get diagnosticMarkdownLinkEmptyText =>
      'Le texte du lien est vide ; fournissez un nom accessible qui décrit son objectif.';

  @override
  String diagnosticMarkdownLinkReviewText(String text) {
    return 'Vérifiez si le texte du lien « $text » décrit son objectif dans le contexte.';
  }

  @override
  String get diagnosticMarkdownTableEmptyHeader =>
      'Les en-têtes de tableau doivent identifier leurs colonnes ; complétez chaque en-tête vide.';

  @override
  String get mathRenderFailed =>
      'Impossible d’afficher l’expression mathématique.';

  @override
  String get inlineMath => 'Formule en ligne';

  @override
  String get displayMath => 'Formule en bloc';

  @override
  String get goToDeclaration => 'Aller à la déclaration';

  @override
  String get findUsages => 'Rechercher les utilisations';

  @override
  String get cannotRenameSymbol =>
      'Impossible de renommer ce symbole en toute sécurité. Vérifiez son nom et actualisez la référence avant de réessayer.';

  @override
  String get renameTopicFileInstead =>
      'Les ID de sujet proviennent de leur nom de fichier. Utilisez « Renommer le fichier de sujet » dans la table des matières ou la barre latérale Fichiers.';

  @override
  String get keyboardLayout => 'Disposition du clavier';

  @override
  String get diagnosticWritersideUnsupported =>
      'Le contenu non pris en charge ou mal formé est affiché sous forme de source.';

  @override
  String diagnosticWritersideSource(String reference, String reason) {
    return 'Impossible de résoudre la source « $reference » : $reason';
  }

  @override
  String diagnosticWritersideLink(String destination) {
    return 'La cible du lien est indisponible dans cette instance : $destination';
  }

  @override
  String diagnosticWritersideSchema(
    String element,
    String attribute,
    String reason,
  ) {
    return 'Balisage Writerside invalide : $element, $attribute. $reason';
  }

  @override
  String get diagnosticWritersideLlmsTxt =>
      'Utilisez <llms-txt>true</llms-txt> ou <llms-txt>false</llms-txt> ; single-file n’est plus pris en charge.';

  @override
  String diagnosticWritersideReference(String kind, String reference) {
    return 'Impossible de résoudre $kind : $reference';
  }

  @override
  String get exportAsHtml => 'Exporter au format HTML…';

  @override
  String get fileTypeHtml => 'Document HTML';

  @override
  String get exportingHtml => 'Exportation HTML…';

  @override
  String get htmlExported => 'Exportation HTML terminée';

  @override
  String get htmlExportFailed => 'Échec de l’exportation HTML';

  @override
  String get htmlKeepAssetsTogether =>
      'Lors de la copie, conservez le fichier HTML et son dossier de ressources ensemble.';

  @override
  String get htmlInstanceDescription =>
      'Exportez une instance sous forme de pages liées hors ligne. Choisissez un nom pour un dossier de sortie dédié.';

  @override
  String get htmlInstance => 'Instance';

  @override
  String get htmlOwnedDirectoryOnly =>
      'Seul un dossier créé par l’exportation HTML de BusyMark peut être remplacé. Les fichiers modifiés ou étrangers seront conservés.';

  @override
  String get showInFolder => 'Afficher dans le dossier';

  @override
  String sortTableColumn(String column) {
    return 'Trier $column';
  }

  @override
  String get exportReset => 'Rétablir les valeurs par défaut';

  @override
  String get exportToc => 'Inclure une table des matières';

  @override
  String get exportTocDepth => 'Profondeur de la table';

  @override
  String get exportNumberHeadings => 'Numéroter les titres';

  @override
  String get exportLegal => 'US Legal';

  @override
  String get exportCustom => 'Personnalisé';

  @override
  String get exportPageWidth => 'Largeur de page (mm)';

  @override
  String get exportPageHeight => 'Hauteur de page (mm)';

  @override
  String get exportMarginTop => 'Marge supérieure (mm)';

  @override
  String get exportMarginRight => 'Marge droite (mm)';

  @override
  String get exportMarginBottom => 'Marge inférieure (mm)';

  @override
  String get exportMarginLeft => 'Marge gauche (mm)';

  @override
  String get exportTypography => 'Typographie';

  @override
  String get exportSans => 'Sans empattement';

  @override
  String get exportSerif => 'Avec empattement';

  @override
  String get exportBodySize => 'Taille du texte';

  @override
  String get exportCodeSize => 'Taille du code';

  @override
  String get exportRunningText => 'En-tête et pied de page';

  @override
  String get exportHeader => 'En-tête';

  @override
  String get exportFooter => 'Pied de page';

  @override
  String get exportNone => 'Aucun';

  @override
  String get exportDocumentTitle => 'Titre du document';

  @override
  String get exportBottomLeft => 'En bas à gauche';

  @override
  String get exportBottomCenter => 'En bas au centre';

  @override
  String get exportBottomRight => 'En bas à droite';

  @override
  String get exportFirstPage =>
      'Afficher l’en-tête et le pied sur la première page';

  @override
  String get exportAccent => 'Couleur d’accent / des liens';

  @override
  String get exportTheme => 'Thème';

  @override
  String get exportAutomatic => 'Automatique';

  @override
  String get exportLayout => 'Mise en page';

  @override
  String get exportContentWidth => 'Largeur maximale du contenu';

  @override
  String get exportOutput => 'Sortie';

  @override
  String get exportPackaging => 'Conditionnement';

  @override
  String get exportSingleFile => 'Fichier HTML unique';

  @override
  String get exportAssetsDirectory => 'HTML + dossier de ressources';

  @override
  String get exportRemoteAudioPlayback =>
      'Autoriser la lecture audio HTTPS externe';

  @override
  String get exportRemoteAudioPlaybackNote =>
      'Les fichiers audio externes nécessitent une connexion réseau. Les exports hors connexion conservent les liens vers ces enregistrements.';

  @override
  String get exportCustomCss => 'Feuille de style personnalisée…';

  @override
  String get exportRemoveCss => 'Retirer la feuille de style';

  @override
  String get exportCssNote =>
      'Choisissez un fichier CSS UTF-8 facultatif (256 KiB maximum). Les imports, URL de ressources et CSS exécutable ou échappé sont refusés. Les styles suivent ceux de BusyMark. Aucune ressource distante n’est téléchargée.';

  @override
  String get exportSitePackagingNote =>
      'Writerside conserve des pages liées distinctes. Le mode fichier unique intègre les ressources dans chaque page.';

  @override
  String get exportInvalidGeometry =>
      'Laissez au moins 20 mm de largeur et de hauteur de contenu après les marges.';

  @override
  String get exportInvalidColor => 'Saisissez une couleur au format #RRGGBB.';

  @override
  String get exportInvalidCss =>
      'Choisissez un fichier .css UTF-8 lisible de 256 KiB maximum, sans imports, URL de ressources, HTML ni CSS exécutable ou échappé.';

  @override
  String get clipboardHistory => 'Historique de la presse-papiers';

  @override
  String get clipboardHistoryDescription =>
      'Ouvrir l\'historique de la presse-papiers local à la session.';

  @override
  String get clipboardCurrent => 'Presse-papiers actuel';

  @override
  String get clipboardCurrentExternal =>
      'Presse-papiers actuel provenant d\'une autre application';

  @override
  String clipboardDestination(String name) {
    return 'Coller dans $name';
  }

  @override
  String get clipboardSessionOnly =>
      'Stocké uniquement pour cette session BusyMark.';

  @override
  String get clipboardNoItems => 'L\'historique de la presse-papiers est vide.';

  @override
  String get clipboardDisabled =>
      'La collection d\'Historique de la presse-papiers est désactivée dans les paramètres.';

  @override
  String get clipboardUnavailable =>
      'Le contenu actuel du presse-papiers n\'est pas disponible ou non pris en charge.';

  @override
  String get clipboardTooLarge =>
      'Cet élément du presse-papiers est trop grand pour être conservé.';

  @override
  String get clipboardPastePlainText => 'Coller en texte brut';

  @override
  String get clipboardClearAll => 'Effacer l\'historique du presse-papiers';

  @override
  String get clipboardEntryText => 'Texte';

  @override
  String get clipboardEntryRichText => 'Texte enrichi';

  @override
  String get clipboardEntryImage => 'Image du presse-papiers';

  @override
  String clipboardOrigin(String name) {
    return 'Copié depuis $name';
  }

  @override
  String get localHistory => 'Historique local';

  @override
  String get localHistoryEllipsis => 'Historique local…';

  @override
  String get localHistoryDescription =>
      'Afficher les révisions locales enregistrées et automatiques pour le document actuel.';

  @override
  String get findLocalHistoryEllipsis => 'Rechercher dans l\'Historique Local…';

  @override
  String get findLocalHistoryDescription =>
      'Rechercher les documents et le contenu des révisions dans l\'Historique Local.';

  @override
  String get localHistoryNoDocuments => 'Aucun document n\'a Historique Local.';

  @override
  String get localHistoryNoRevisions =>
      'Ce document n\'a pas de révisions dans l\'Historique Local.';

  @override
  String get localHistorySelectedRevision => 'Révision sélectionnée';

  @override
  String get localHistoryCurrentEditor => 'Contenu de l\'éditeur actuel';

  @override
  String get localHistoryCurrentDisk => 'Contenu actuel sur le disque';

  @override
  String get localHistoryMissingFile => 'Le fichier original est manquant.';

  @override
  String get localHistoryRestoreRevision => 'Restaurer la version';

  @override
  String get localHistoryRestoreOriginalLocation =>
      'Restaurer à l\'emplacement original';

  @override
  String get localHistoryRestoreNewLocation =>
      'Restaurer à un nouvel emplacement…';

  @override
  String get localHistoryRestoreChange => 'Restaurer la modification';

  @override
  String get markdownMoveFailed =>
      'Impossible de déplacer le fichier. Vérifiez la source et la destination, puis réessayez.';

  @override
  String get localHistoryComparisonFailed =>
      'Impossible de comparer ces versions.';

  @override
  String get localHistoryRestoreUnavailable =>
      'Cette modification ne peut pas être restaurée car la comparaison n\'est plus à jour.';

  @override
  String get localHistoryComparisonSimplified =>
      'Cette comparaison importante est simplifiée. Restaurer des modifications individuelles n\'est pas possible.';

  @override
  String localHistoryOlderChange(String text) {
    return 'Modification de la version plus ancienne: $text';
  }

  @override
  String localHistoryCurrentChange(String text) {
    return 'Modification du contenu actuel: $text';
  }

  @override
  String get localHistoryDeleted => 'Supprimé';

  @override
  String get localHistoryUntitled => 'Sans titre';

  @override
  String get localHistoryClearDocument =>
      'Effacer l\'historique de ce document';

  @override
  String get localHistoryClearAll => 'Effacer l\'historique local';

  @override
  String get localHistoryClearDocumentTitle =>
      'Effacer l\'historique du document ?';

  @override
  String get localHistoryClearAllTitle => 'Effacer l\'historique local ?';

  @override
  String get localHistoryClearConfirmation =>
      'Cela supprime définitivement les révisions stockées. Cette action ne peut pas être annulée.';

  @override
  String get localHistoryWarningIndexRebuilt =>
      'L\'index de l\'historique local a été endommagé et reconstruit à partir de révisions intactes.';

  @override
  String localHistoryWarningUnsupportedFormat(String version) {
    return 'Ce magasin d\'historique local utilise un format non pris en charge $version.';
  }

  @override
  String localHistoryWarningUnavailable(String detail) {
    return 'L\'historique local n\'est pas disponible : $detail';
  }

  @override
  String get localHistoryWarningRecordingDisabled =>
      'L\'enregistrement est désactivé ou ce chemin est exclu. Réactivez l\'enregistrement avant de restaurer.';

  @override
  String localHistoryWarningPathChange(String detail) {
    return 'L\'historique local n\'a pas pu enregistrer le changement de chemin : $detail';
  }

  @override
  String localHistoryWarningDeletedPath(String detail) {
    return 'L\'historique local n\'a pas pu conserver le chemin supprimé: $detail';
  }

  @override
  String get localHistoryWarningRevisionMissing =>
      'La révision sélectionnée est manquante ou corrompue.';

  @override
  String localHistoryWarningRevisionRead(String detail) {
    return 'La révision sélectionnée ne peut pas être lue: $detail';
  }

  @override
  String localHistoryWarningCapture(String detail) {
    return 'L\'historique local n\'a pas pu capturer cette révision: $detail';
  }

  @override
  String localHistoryRevisionAt(String reason, String timestamp) {
    return '$reason – $timestamp';
  }

  @override
  String get localHistoryReasonBaseline => 'Base';

  @override
  String get localHistoryReasonSaved => 'Sauvegardé';

  @override
  String get localHistoryReasonAutomaticCheckpoint =>
      'Point de contrôle automatique';

  @override
  String get localHistoryReasonBeforeReload => 'Avant rechargement';

  @override
  String get localHistoryReasonBeforeDiscard => 'Avant suppression';

  @override
  String get localHistoryReasonBeforeRestore => 'Avant la restauration';

  @override
  String get localHistoryReasonBeforeDelete => 'Avant la suppression';

  @override
  String get localHistoryReasonExternalChange => 'Changement externe';

  @override
  String get settingsHistory => 'Historique';

  @override
  String get settingsClipboardHistoryTitle =>
      'Collecter l\'historique du presse-papier';

  @override
  String get settingsClipboardHistoryDescription =>
      'Conserver le contenu copié et correctement collé uniquement pour cette session BusyMark.';

  @override
  String get settingsLocalHistoryTitle => 'Enregistrer l\'historique local';

  @override
  String get settingsLocalHistoryDescription =>
      'Stocker les révisions du document sur cet appareil pour la récupération et la comparaison.';

  @override
  String get settingsHistoryCheckpoint =>
      'Intervalle de sauvegarde automatique';

  @override
  String get settingsHistoryRetention => 'Période de conservation';

  @override
  String get settingsHistoryStorage => 'Stockage maximal';

  @override
  String get settingsHistoryExcludedPaths => 'Chemins exclus';

  @override
  String get settingsHistoryExcludedPathsHint => 'Un chemin absolu par ligne';

  @override
  String settingsSecondsValue(int value) {
    return '$value secondes';
  }

  @override
  String settingsDaysValue(int value) {
    return '$value jours';
  }

  @override
  String settingsMebibytesValue(int value) {
    return '$value MiB';
  }

  @override
  String get spelling => 'Orthographe';

  @override
  String get automaticSpelling => 'Vérification orthographique automatique';

  @override
  String get defaultSpellingLanguage => 'Langue orthographique par défaut';

  @override
  String get projectSpellingLanguage => 'Langue de correction du projet';

  @override
  String get chooseSpellingLanguage => 'Choisir la langue orthographique';

  @override
  String get spellingLanguageUnsetStatus => 'Langue…';

  @override
  String get spellingOffStatus => 'Orthographe désactivée';

  @override
  String get checkSpelling => 'Vérifier l’orthographe';

  @override
  String get ignoreSpellingOnce => 'Ignorer une fois';

  @override
  String get ignoreSpellingDocument => 'Tout ignorer dans ce document';

  @override
  String get addPersonalSpellingWord => 'Ajouter au dictionnaire personnel';

  @override
  String get addProjectSpellingWord => 'Ajouter au dictionnaire du projet';

  @override
  String get inheritSpellingLanguage =>
      'Utiliser la langue du projet ou de l’application';

  @override
  String get disableDocumentSpelling => 'Ne pas vérifier l’orthographe';

  @override
  String get importSpellingDictionary => 'Importer un dictionnaire';

  @override
  String get personalSpellingDictionary => 'Dictionnaire personnel';

  @override
  String get projectSpellingDictionary => 'Dictionnaire du projet';

  @override
  String get noSpellingErrors => 'Aucune faute d’orthographe';

  @override
  String get noSpellingSuggestions => 'Aucune suggestion orthographique';

  @override
  String get spellingWordCheckFailed => 'Impossible de vérifier ce mot';

  @override
  String get spellingCheckFailed => 'Échec de la vérification orthographique';

  @override
  String get spellingSettingsLoadFailed =>
      'Impossible de charger les paramètres de correction orthographique';

  @override
  String get retrySpellingSettings =>
      'Réessayer de charger les paramètres de correction orthographique';

  @override
  String get spellingCheckIncomplete =>
      'La vérification orthographique est incomplète';

  @override
  String get spellingDictionaryNotInstalled => 'Dictionnaire non installé';

  @override
  String spellingDictionaryNotInstalledForLanguage(String dictionary) {
    return 'Le dictionnaire $dictionary n’est pas installé';
  }

  @override
  String spellingDictionaryNotInstalledWithSize(String size) {
    return 'Non installé · $size';
  }

  @override
  String get spellingDictionaryInstalled => 'Installé';

  @override
  String get installSpellingDictionary => 'Installer le dictionnaire';

  @override
  String get removeSpellingDictionary => 'Supprimer le dictionnaire';

  @override
  String get cancelSpellingDictionaryInstall =>
      'Annuler le téléchargement du dictionnaire';

  @override
  String get retrySpellingDictionaryInstall =>
      'Réessayer l’installation du dictionnaire';

  @override
  String spellingDictionaryDownloading(String size) {
    return 'Téléchargement de $size…';
  }

  @override
  String get spellingDictionaryValidating => 'Validation du dictionnaire…';

  @override
  String get spellingDictionaryInstallFailed =>
      'Échec de l’installation — sélectionnez pour réessayer';

  @override
  String spellingDictionaryInstallPrompt(String dictionary, String size) {
    return 'Installer $dictionary ($size) ? Après installation, il restera disponible hors ligne jusqu’à sa suppression.';
  }

  @override
  String get spellingDictionaryUnavailable => 'Dictionnaire indisponible';

  @override
  String get spellingChecking => 'Vérification de l’orthographe…';

  @override
  String exportInvalidRange(String field, String minimum, String maximum) {
    return '$field : saisissez un nombre entre $minimum et $maximum.';
  }

  @override
  String get spellingDictionaryRecoveryConflict =>
      'Le dictionnaire orthographique a été modifié en externe. Une copie de récupération a été conservée.';

  @override
  String get windowMinimize => 'Réduire';

  @override
  String get windowMaximize => 'Agrandir';

  @override
  String get windowRestore => 'Restaurer';

  @override
  String get nextcloudNotes => 'Nextcloud Notes';

  @override
  String get nextcloudConnect => 'Se connecter';

  @override
  String get nextcloudReconnect => 'Se reconnecter';

  @override
  String get nextcloudDisconnect => 'Se déconnecter';

  @override
  String get nextcloudServer => 'URL du serveur';

  @override
  String get nextcloudSignInBrowser =>
      'Terminez la connexion dans votre navigateur.';

  @override
  String get nextcloudFavorites => 'Favoris';

  @override
  String get nextcloudNewNote => 'Nouvelle note';

  @override
  String get nextcloudSavedLocally =>
      'Enregistré localement · synchronisation en attente';

  @override
  String get nextcloudSyncing => 'Synchronisation';

  @override
  String get nextcloudSynced => 'Synchronisé';

  @override
  String get nextcloudOffline => 'Hors ligne';

  @override
  String get nextcloudLocked => 'Verrouillé par le serveur';

  @override
  String get nextcloudReconnectRequired => 'Reconnexion nécessaire';

  @override
  String get nextcloudCreationUncertain => 'Résultat de création incertain';

  @override
  String get nextcloudReadOnly => 'Lecture seule';

  @override
  String get nextcloudTakeRemote => 'Utiliser la version distante';

  @override
  String get nextcloudMerge => 'Fusionner';

  @override
  String get nextcloudDeleteNote => 'Supprimer la note ?';

  @override
  String get nextcloudWorkspaceReplaceUnavailable =>
      'Le remplacement dans l’espace de travail est indisponible pour Nextcloud Notes. Remplacez dans chaque note.';

  @override
  String get nextcloudSaveLocalCopy => 'Enregistrer une copie locale…';

  @override
  String get nextcloudDisconnectWarning =>
      'Supprimer ce compte efface ses notes en cache et ses modifications en attente sur cet appareil. Synchronisez d’abord pour conserver le travail en attente sur le serveur.';

  @override
  String get nextcloudAttachmentRetryWarning =>
      'Si l’envoi précédent a réussi, réessayer peut laisser une pièce jointe inutilisée sur le serveur.';

  @override
  String get nextcloudAttachmentReference =>
      'Référence de la pièce jointe sur le serveur';

  @override
  String get nextcloudAddAttachment => 'Ajouter une pièce jointe…';

  @override
  String get nextcloudDeleteAttachmentWarning =>
      'Supprimer cette pièce jointe rend ses liens dans la note indisponibles. Les données conservées peuvent être récupérées dans l’historique local.';

  @override
  String get nextcloudChooseConflictingAttributes =>
      'Choisissez chaque attribut en conflit.';

  @override
  String get nextcloudUseServerNote => 'Utiliser cette note du serveur';

  @override
  String get nextcloudUseServerNoteExplanation =>
      'Lie ce brouillon à la note sélectionnée sur le serveur, puis synchronise les modifications locales conservées. Une requête identique ne confirme pas qui a créé la note.';

  @override
  String get nextcloudExactCandidate =>
      'Correspondance exacte avec la requête ; identité non confirmée.';

  @override
  String get nextcloudPossibleCandidate =>
      'Correspondance possible après normalisation ; identité non confirmée.';

  @override
  String get nextcloudSelectCandidate =>
      'Sélectionner une note du serveur à examiner';

  @override
  String get nextcloudCreateSeparate => 'Créer une note distincte';

  @override
  String get nextcloudCreateSeparateWarning =>
      'La première requête a peut-être déjà créé une note sur le serveur. Ceci crée une note distincte avec votre travail local conservé. Aucun doublon supposé ne sera supprimé.';

  @override
  String get wsSemanticFormats => 'Mise en forme sémantique';

  @override
  String get wsUiControl => 'Contrôle d’interface';

  @override
  String get wsFilePath => 'Fichier / Chemin';

  @override
  String get wsUiPath => 'Chemin d’interface';

  @override
  String get wsDefinitionList => 'Liste de définitions';

  @override
  String get wsIncludeContent => 'Inclure du contenu réutilisable';

  @override
  String get wsVariableReference => 'Référence de variable';

  @override
  String get wsConvertList => 'Convertir la liste en procédure';

  @override
  String get wsElementProperties => 'Propriétés de l’élément';

  @override
  String get wsTopicProperties => 'Propriétés du sujet';

  @override
  String get wsCollapsible => 'Repliable';

  @override
  String get wsPublishedState => 'État initial publié';

  @override
  String get wsExpanded => 'Développé';

  @override
  String get wsCollapsed => 'Replié';

  @override
  String get wsCollapsedTitle => 'Titre replié';

  @override
  String get wsTerm => 'Terme';

  @override
  String get wsListLayout => 'Disposition de la liste';

  @override
  String get wsSyncGroup => 'Groupe de synchronisation';

  @override
  String get wsTabKey => 'Clé de l’onglet';

  @override
  String get wsSwitcherLabel => 'Libellé du sélecteur';

  @override
  String get wsNavigationElements => 'Éléments de navigation';

  @override
  String get wsNavigationDepth => 'Profondeur de navigation';

  @override
  String get wsAddItem => 'Ajouter un élément';

  @override
  String get wsStep => 'Étape';

  @override
  String get wsPropertyInvalid => 'Valeur de propriété non valide';

  @override
  String get wsFilter => 'Filtre';

  @override
  String get wsIdentifier => 'ID de l’élément';

  @override
  String get wsTldr => 'Résumé (TLDR)';

  @override
  String get wsFullLayout => 'Pleine largeur';

  @override
  String get wsMediumLayout => 'Moyen (1:2)';

  @override
  String get wsNarrowLayout => 'Terme étroit';

  @override
  String get wsTitle => 'Titre';

  @override
  String get wsSwitcherKey => 'Clé du sélecteur';

  @override
  String get nextcloudServerSettings => 'Paramètres Notes du serveur';

  @override
  String get nextcloudNotesPath => 'Chemin du dossier de notes';

  @override
  String get nextcloudFileSuffix => 'Extension des nouvelles notes';

  @override
  String get nextcloudServerSettingsExplanation =>
      'Ces paramètres Notes du serveur affectent les autres clients. Changer le chemin ne déplace pas les fichiers ; changer l’extension ne renomme pas les notes existantes.';

  @override
  String get nextcloudSettingsSaved => 'Paramètres serveur enregistrés';

  @override
  String get nextcloudSettingsNormalized =>
      'Enregistré avec les valeurs normalisées par le serveur';

  @override
  String get nextcloudPendingUpload => 'Envoi de pièce jointe en attente';

  @override
  String nextcloudServerCheck(String time) {
    return 'Dernière vérification du serveur : $time';
  }

  @override
  String get nextcloudSettingsLoading => 'Chargement des paramètres du serveur';

  @override
  String get nextcloudSettingsSaving =>
      'Enregistrement des paramètres du serveur';

  @override
  String get nextcloudPreviousLocalEdit => 'Modification locale précédente';

  @override
  String get nextcloudUsePreviousEdit => 'Utiliser la modification précédente';

  @override
  String get quickOpen => 'Ouverture rapide';

  @override
  String get notesAll => 'Toutes les notes';

  @override
  String get notesUncategorized => 'Sans catégorie';

  @override
  String get notesRecovery => 'Récupération';

  @override
  String get notesRecentlyEdited => 'Modifiées récemment';

  @override
  String get notesOldestEdited => 'Modifiées les plus anciennes';

  @override
  String get notesTitleAscending => 'Titre A–Z';

  @override
  String get notesTitleDescending => 'Titre Z–A';

  @override
  String get notesMove => 'Déplacer vers une catégorie';

  @override
  String get notesRemoveFavorite => 'Retirer des favoris';

  @override
  String get notesOffline => 'Rendre disponible hors ligne';

  @override
  String get notesOfflineRemove => 'Retirer la conservation hors ligne';

  @override
  String get notesIndexing => 'Indexation des notes…';

  @override
  String get notesSearchHelp =>
      'Les termes utilisent ET. Utilisez \"des expressions\", title: et category:.';

  @override
  String get notesSourceLocation => 'Emplacement source';

  @override
  String get notesRecoveryHelp =>
      'Notes locales conservées et historique local uniquement. La corbeille et l’historique du serveur sont indisponibles.';

  @override
  String get notesImport => 'Importer des notes';

  @override
  String get notesExport => 'Exporter des notes';

  @override
  String get notesImportDistinct => 'Importer comme une note distincte';

  @override
  String get notesAvailableOffline => 'Disponible hors ligne';

  @override
  String get notesIncomplete => 'Incomplet';

  @override
  String get notesSelected => 'Notes sélectionnées';

  @override
  String get notesNoHistory =>
      'Aucune révision conservée. L’historique peut être désactivé, expiré ou effacé.';

  @override
  String get notesTextAvailable => 'Texte disponible localement';

  @override
  String get notesLocalVersion => 'Version de travail locale';

  @override
  String get notesAttachments => 'Pièces jointes';

  @override
  String get notesSkipped => 'Ignoré';

  @override
  String get notesFailed => 'Échec';

  @override
  String get notesCompleted => 'Terminé';

  @override
  String get notesImportNew => 'Démarrer une nouvelle importation';

  @override
  String get notesImportResume => 'Reprendre l’importation interrompue';

  @override
  String get notesImportAlreadyImported => 'Déjà importé dans cette opération';

  @override
  String get references => 'Références';

  @override
  String get referenceIncoming => 'Entrantes';

  @override
  String get referenceOutgoing => 'Sortantes';

  @override
  String get referenceChooseTarget => 'Choisir la cible du lien';

  @override
  String get referenceWholeDocument => 'Document entier';

  @override
  String get referenceSourceLocation => 'Emplacement source';

  @override
  String get referenceTargetLocation => 'Emplacement cible';

  @override
  String get referenceResolved => 'Résolue';

  @override
  String get referenceMissing => 'Manquante';

  @override
  String get referenceAmbiguous => 'Ambiguë';

  @override
  String get referenceUnavailable => 'Indisponible dans ce contexte';

  @override
  String get referenceUnsupported => 'Non prise en charge';

  @override
  String get referenceNoPortableId =>
      'Cette cible ne possède pas d’URL de note portable vérifiée.';

  @override
  String get wsIncludeLines => 'Inclure les lignes';

  @override
  String get wsIncludeSymbol => 'Inclure le symbole';

  @override
  String get wsEmphasizeLines => 'Surligner les lignes affichées';

  @override
  String get wsPropertiesReadOnly =>
      'Propriétés en lecture seule dans cette vue.';

  @override
  String get wsPropertiesProtected =>
      'Cet élément est protégé. Modifiez sa source.';

  @override
  String get wsPropertiesConflict =>
      'Le document ou élément a changé. Annulez le brouillon et sélectionnez de nouveau.';

  @override
  String get wsPropertiesUnresolved =>
      'La référence ne peut pas être résolue actuellement.';

  @override
  String get wsUseDefault => 'Utiliser la valeur par défaut';

  @override
  String get wsPropertiesSelection => 'Sélectionnez un seul élément.';

  @override
  String get wsImageDisplay => 'Affichage de l’image';

  @override
  String get wsImageThumbnail => 'Miniature cliquable';

  @override
  String get wsEnabled => 'Activé';

  @override
  String get wsDisabled => 'Désactivé';

  @override
  String get wsWidth => 'Largeur';

  @override
  String get wsHeight => 'Hauteur';

  @override
  String get wsPropertiesInactive =>
      'Sans repli publié, cette propriété est sans effet.';

  @override
  String get wsNavigationAll => 'Tous les éléments avec titre';

  @override
  String get wsNavigationNone => 'Aucune navigation';

  @override
  String get wsNavigationCustom => 'Navigation personnalisée';

  @override
  String get wsTitleOverride => 'Remplacer le titre';

  @override
  String get wsCompactLayout => 'Disposition compacte';

  @override
  String get wsWideLayout => 'Large';

  @override
  String get wsCodeSourceConflict =>
      'Déplacez ou supprimez le code écrit dans ce bloc avant de définir src. Writerside refuse un bloc de code non vide avec une référence source.';

  @override
  String get wsInherited => 'Hériter de la liste';

  @override
  String get wsExternalImageSize =>
      'Writerside ne dimensionne pas de manière fiable les images externes. Les dimensions existantes restent consultables et supprimables.';

  @override
  String get wsPropertiesNotSerialized =>
      'Cette modification n’a pas été appliquée à la source. Le brouillon a été conservé.';

  @override
  String get wsListItem => 'Élément de liste';

  @override
  String get wsSourceFile => 'Fichier source';

  @override
  String get wsLinkTarget => 'Cible du lien';

  @override
  String get wsPreviewImage => 'Image d’aperçu';

  @override
  String get wsIncludedElement => 'Élément inclus';

  @override
  String get wsHelpModule => 'Module d’aide';

  @override
  String get wsActionId => 'ID d’action';

  @override
  String get wsKeymapHelpInstance => 'Instance d’aide du clavier';

  @override
  String get wsShowInSource => 'Afficher dans Source';

  @override
  String get wsOriginElement => 'Valeur de l’élément';

  @override
  String get wsOriginAncestor => 'Élément parent';

  @override
  String get wsOriginModule => 'Valeur par défaut du module';

  @override
  String get wsOriginBuiltIn => 'Valeur intégrée par défaut';

  @override
  String get wsOriginUnresolved => 'Non résolu';

  @override
  String wsEffectiveProperty(String value, String origin) {
    return 'Effectif : $value — $origin';
  }

  @override
  String get wsElementSelector => 'Élément';

  @override
  String wsGeneratedAnchorValue(String anchor) {
    return 'Généré : $anchor';
  }

  @override
  String wsDefaultProperty(String value) {
    return 'Par défaut : $value';
  }

  @override
  String wsDefaultPropertyOrigin(String value, String origin) {
    return 'Par défaut : $value · $origin';
  }

  @override
  String wsResolvedProperty(String value) {
    return 'Résolu : $value';
  }

  @override
  String get wsPropertyUnresolved => 'Non résolu';

  @override
  String get wsModule => 'Module';

  @override
  String get wsParent => 'Élément parent';

  @override
  String get wsListType => 'Type de liste';

  @override
  String get wsStartingNumber => 'Numéro de départ';

  @override
  String get wsListSorting => 'Tri';

  @override
  String get wsLetteredList => 'Liste alphabétique';

  @override
  String get wsCheckboxList => 'Liste à cases à cocher';

  @override
  String get wsMarkerlessList => 'Liste sans marqueurs';

  @override
  String get wsAscending => 'Croissant';

  @override
  String get wsDescending => 'Décroissant';

  @override
  String get wsNoSorting => 'Sans tri';

  @override
  String get wsAsWritten => 'Tel qu’écrit';

  @override
  String get wsSentenceCase => 'Casse de phrase';

  @override
  String get wsTitleCase => 'Casse de titre';

  @override
  String get wsLowerCase => 'Minuscules';

  @override
  String get wsUpperCase => 'Majuscules';

  @override
  String get wsNativeMarkers => 'Marqueurs Markdown';

  @override
  String wsListMarkerStart(String number) {
    return 'Premier marqueur : $number';
  }

  @override
  String wsListLevel(String level) {
    return 'Niveau $level';
  }

  @override
  String get wsModuleCapsIgnored =>
      'Le compilateur fixé ignore les règles <caps> du module. Utilisez un attribut caps local ou default-property.';

  @override
  String get wsInsertElements => 'Insérer des éléments';

  @override
  String get wsAdmonitionsAndQuotes => 'Avertissements et citations';

  @override
  String get wsSemanticText => 'Texte sémantique';

  @override
  String get wsPropertiesUnavailable =>
      'L’élément inspecté est indisponible. Inspectez un élément pour continuer.';

  @override
  String get searchDocumentsCategory => 'Documents';

  @override
  String get searchTopicsCategory => 'Rubriques';

  @override
  String get searchCurrentDocument => 'Document actuel';

  @override
  String get searchCurrentWorkspace => 'Espace de travail actuel';

  @override
  String get browseNotes => 'Parcourir les notes Nextcloud';

  @override
  String get searchActionsCommand => 'Rechercher des actions';

  @override
  String get searchDocumentsCommand => 'Rechercher des documents';

  @override
  String get searchTopicsCommand => 'Rechercher des rubriques';

  @override
  String get searchRecentCommand => 'Rechercher les éléments récents';

  @override
  String get searchResourceUnavailable => 'Cette ressource est indisponible.';

  @override
  String get notesSync => 'Synchroniser les notes';

  @override
  String get searchInWorkspace => 'Rechercher dans l’espace de travail';

  @override
  String get searchCategory => 'Catégorie de recherche';

  @override
  String get clearHistorySearchScope =>
      'Rechercher dans l’historique des documents';

  @override
  String get searchInDocument => 'Rechercher dans le document';

  @override
  String get searchDocumentHint => 'Rechercher dans ce document…';

  @override
  String get searchWorkspaceHint => 'Rechercher dans cet espace de travail…';

  @override
  String get searchOutlineHint => 'Rechercher des titres…';

  @override
  String get searchHistoryHint => 'Rechercher dans l’historique local…';

  @override
  String get searchEnterText => 'Saisissez du texte à rechercher';

  @override
  String get searchAccountUnavailable => 'Compte indisponible';

  @override
  String get searchDocumentsHint => 'Rechercher des documents…';

  @override
  String get searchTopicsHint => 'Rechercher des rubriques…';

  @override
  String get searchRecentHint => 'Rechercher les éléments récents…';

  @override
  String get searchActionsHint => 'Rechercher des actions…';

  @override
  String get searchRequiresNotesWorkspace =>
      'Nécessite un espace de travail Notes';

  @override
  String get searchSidebarLabel => 'Rechercher:';

  @override
  String get searchDocumentTextCategory => 'Texte du document';

  @override
  String get searchWorkspaceTextCategory => 'Texte de l’espace de travail';

  @override
  String get searchHeadingsCategory => 'Titres';

  @override
  String get shortcutUnassigned => 'Non attribué';

  @override
  String get shortcutPressKeys => 'Appuyez sur une combinaison de touches…';

  @override
  String get shortcutRecord => 'Enregistrer un raccourci';

  @override
  String get shortcutRestoreAll => 'Rétablir tous les raccourcis';

  @override
  String get shortcutRestoreAllQuestion =>
      'Rétablir les raccourcis par défaut de toutes les actions ? Les affectations personnalisées seront supprimées.';

  @override
  String get settingsSaveFailed =>
      'Impossible d’enregistrer les paramètres. Réessayez pour conserver vos modifications après le redémarrage.';

  @override
  String get shortcutSaveFailed =>
      'Les raccourcis sont actifs mais n’ont pas été sauvegardés. Réessayez pour les conserver après redémarrage.';

  @override
  String get shortcutRetry => 'Réessayer la sauvegarde';

  @override
  String get shortcutChanged =>
      'Les affectations ont changé. Vérifiez les raccourcis actuels et réessayez.';

  @override
  String get shortcutInvalid =>
      'Cette combinaison ne peut pas être attribuée dans ce contexte.';

  @override
  String get shortcutSystemWarning =>
      'Cette combinaison peut être utilisée par votre bureau. BusyMark ne peut pas remplacer les raccourcis système.';

  @override
  String get shortcutConflicts =>
      'Ce raccourci entre en conflit avec ces actions :';

  @override
  String get shortcutRemove => 'Supprimer l’affectation';

  @override
  String get shortcutRestoreDefault => 'Rétablir le raccourci par défaut';

  @override
  String get shortcutAssign => 'Attribuer';

  @override
  String get shortcutReassign => 'Réattribuer';

  @override
  String get shortcutContextApplication => 'Application entière';

  @override
  String get shortcutContextDocument => 'Vues du document';

  @override
  String get shortcutContextEditor => 'Éditeur et source';

  @override
  String get shortcutContextWritersideSource => 'Source Writerside';

  @override
  String get shortcutContextWorkspace => 'Navigation de l’espace de travail';

  @override
  String get shortcutContextTree => 'Arborescences latérales';

  @override
  String get searchHeadingsCommand => 'Rechercher des titres';

  @override
  String get shortcutFixed => 'Géré par l’éditeur ; non configurable.';

  @override
  String get shortcutDefaultConflict =>
      'Le raccourci par défaut entre en conflit avec une affectation personnalisée.';

  @override
  String get shortcutCurrentBinding => 'Raccourci actuel';

  @override
  String get shortcutProposedBinding => 'Raccourci proposé';

  @override
  String get notesActions => 'Actions des notes';

  @override
  String get noteActions => 'Actions de la note';

  @override
  String get noteProperties => 'Propriétés de la note';

  @override
  String get notesExportAll => 'Exporter des notes · Toutes les notes…';

  @override
  String get notesExportCategory => 'Exporter des notes · Catégorie…';

  @override
  String get notesOfflineAll =>
      'Rendre disponible hors ligne · Toutes les notes';

  @override
  String get notesOfflineCategory => 'Rendre disponible hors ligne · Catégorie';

  @override
  String get notesOfflineRemoveAll =>
      'Retirer la conservation hors ligne · Toutes les notes';

  @override
  String get notesOfflineRemoveCategory =>
      'Retirer la conservation hors ligne · Catégorie';

  @override
  String get notesOfflinePause => 'Suspendre les téléchargements';

  @override
  String get notesOfflineResume => 'Reprendre les téléchargements';

  @override
  String get notesOfflineKeep => 'Rendre disponible hors ligne';

  @override
  String get notesOfflineRetentionHelp =>
      'Retirer cette exigence conserve le contenu en cache. Une exigence de catégorie ou de compte peut encore conserver cette note.';

  @override
  String get notesOfflineBroader =>
      'Cette note est aussi conservée par une exigence de catégorie ou de compte.';

  @override
  String get notesOfflineExternal =>
      'Les médias externes nécessitent une connexion. BusyMark conserve le texte des notes et les pièces jointes Notes prises en charge.';

  @override
  String get notesEmptyAll => 'Aucune note. Créez-en une pour commencer.';

  @override
  String get notesEmptyFavorites => 'Aucune note favorite.';

  @override
  String get notesEmptyCategory => 'Aucune note dans cette catégorie.';

  @override
  String get notesEmptyUncategorized => 'Aucune note sans catégorie.';

  @override
  String get notesEmptyRecovery => 'Aucune note conservée à récupérer.';

  @override
  String get notesLoadFailed => 'Nextcloud Notes · Échec. Réessayer';

  @override
  String get notesOperationFailed =>
      'L’opération a échoué. Votre brouillon est conservé. Vérifiez l’enregistrement et les conflits avant de réessayer.';

  @override
  String get notesInspectionFailed => 'Pièces jointes · Échec. Réessayer';

  @override
  String get notesStartingConnection => 'Démarrage de la connexion Nextcloud…';

  @override
  String get notesVerifyingConnection => 'Vérification de l’accès aux notes…';

  @override
  String get notesCancellingConnection =>
      'Annulation de la connexion et nettoyage…';

  @override
  String get notesRemovingConnection => 'Suppression du compte local…';

  @override
  String get notesRemovedWarning =>
      'Le compte Nextcloud local a été supprimé. La révocation du mot de passe d’application n’a pas été confirmée. Supprimez le mot de passe de BusyMark dans les paramètres de sécurité Nextcloud.';

  @override
  String get notesBuffersNotSaved =>
      'Toutes les notes ouvertes n’ont pas pu être enregistrées localement. Vérifiez l’enregistrement, les conflits ou la normalisation dans l’espace de travail. Des changements locaux peuvent encore nécessiter une synchronisation Nextcloud.';

  @override
  String get notesSettingsLeave =>
      'Enregistrer les modifications des paramètres Nextcloud avant de quitter ?';

  @override
  String get notesSettingsLeaveHelp =>
      'Paramètres Notes du serveur · Modifications non enregistrées';

  @override
  String get notesSettingsReload => 'Recharger les paramètres du serveur…';

  @override
  String get notesSettingsReloadHelp =>
      'Le rechargement remplace votre brouillon par les paramètres actuels de Nextcloud. Abandonner le brouillon et recharger ?';

  @override
  String get notesSettingsRefreshFailed =>
      'Nextcloud a accepté les paramètres, mais l’actualisation des notes a échoué. Les valeurs affichées sont confirmées par le serveur. Réessayez l’actualisation depuis Notes.';

  @override
  String get notesUnavailable =>
      'Hors ligne · Texte disponible localement · Enregistré localement · synchronisation en attente';

  @override
  String get notesStorageFull =>
      'Le stockage Nextcloud est plein. Libérez de l’espace sur le serveur et réessayez.';

  @override
  String get notesRejected =>
      'Nextcloud a rejeté cette modification. Vérifiez la note et enregistrez une copie locale avant de réessayer.';

  @override
  String get notesThrottled =>
      'Nextcloud a demandé d’attendre. La synchronisation reprendra à l’expiration du délai.';

  @override
  String get notesRecoveryRequired => 'Conflits · Comparer';

  @override
  String get notesScanning => 'Analyse des fichiers…';

  @override
  String get notesCancelling =>
      'Annulation… En attente de la fin de l’opération en cours.';

  @override
  String get notesCancelled => 'Annulé';

  @override
  String get notesPartial => 'Partiellement terminé';

  @override
  String get notesTransferFailed => 'Échec. Réessayer';

  @override
  String get notesImportPartialHelp =>
      'Des éléments précédents peuvent déjà être enregistrés localement. Reprenez cette importation pour continuer sans les dupliquer.';

  @override
  String get notesNotStarted => 'Non démarré';

  @override
  String get notesCreated => 'Créé';

  @override
  String get notesRemoteDeleteUnavailable =>
      'URL du serveur · Non prise en charge · Supprimer · Pièces jointes';

  @override
  String get notesCurrentText => 'Texte actuellement conservé';

  @override
  String get notesRecovering => 'Récupération dans une nouvelle note…';

  @override
  String get notesReadOnlyHelp =>
      'Lecture seule · Favoris · Enregistrer une copie locale…';

  @override
  String get notesSort => 'Trier les notes';

  @override
  String get notesPathRelative =>
      'Le chemin du dossier des notes est relatif à votre stockage Nextcloud.';

  @override
  String get notesSettingsStale =>
      'Les paramètres ont changé sur Nextcloud. Rechargez et vérifiez les valeurs du serveur avant de remplacer le brouillon.';

  @override
  String get notesDownloadsPaused => 'Téléchargements suspendus';

  @override
  String get notesExportNotPublished => 'Aucune exportation n’a été publiée.';

  @override
  String get notesKeyringUnavailable =>
      'Déverrouillez le trousseau du bureau et réessayez.';

  @override
  String get notesConnectFailed =>
      'Connexion à Nextcloud Notes impossible. Vérifiez l’adresse du serveur et réessayez.';

  @override
  String get notesAccountMismatch =>
      'Connectez-vous au même compte Nextcloud. Supprimez d’abord ce compte pour en connecter un autre.';

  @override
  String get notesLocalRemovalFailed =>
      'Le nettoyage local a échoué. Le compte est conservé pour permettre une nouvelle tentative de suppression.';

  @override
  String get notesTransferring => 'Transfert des notes…';

  @override
  String get notesTechnicalDetails => 'Détails techniques';

  @override
  String get notesPauseRequirement => 'Suspendre l’exigence hors ligne';

  @override
  String get notesResumeRequirement => 'Reprendre l’exigence hors ligne';

  @override
  String get gitReturnToDocument => 'Revenir au document';

  @override
  String gitSnapshotLabel(String revision, String path) {
    return 'Instantané en lecture seule · $revision · $path';
  }

  @override
  String get gitNonUtf8FilenameMessage =>
      'Ce nom de fichier contient des octets non UTF-8. La révision et l’indexation Git restent disponibles ; l’éditeur de documents exige un nom de fichier UTF-8.';

  @override
  String get gitUiMergeInProgress => 'Fusion en cours';

  @override
  String get gitUiRebaseInProgress => 'Rebase en cours';

  @override
  String get gitUiCherryPickInProgress => 'Cerise-pick en cours';

  @override
  String get gitUiRevertInProgress => 'Réinitialiser en cours';

  @override
  String get gitUiPatchApplicationInProgress => 'Application par lots en cours';

  @override
  String get gitUiSquashMergeResultAwaitingCommit =>
      'Résultat de fusion Squash en attente de validation';

  @override
  String get gitUiUnresolvedIndexConflicts => 'Conflits index non résolus';

  @override
  String get gitUiUnresolvedConflicts => ' · Conflits non résolus';

  @override
  String get gitUiReviewOperation => 'Examen des opérations';

  @override
  String get gitUiRefresh => 'Actualiser';

  @override
  String get gitUiCreateNamedStash => 'Créer une réserve nommée';

  @override
  String get gitUiCreateStash => 'Créer un remisage…';

  @override
  String get gitUiNoStashes => 'Pas d\'échafaudages';

  @override
  String get gitUiSelectAStashToInspectItsChanges =>
      'Sélectionnez une cachette pour inspecter ses modifications';

  @override
  String get gitUiStashedUntrackedFiles => 'Fichiers détraqués';

  @override
  String get gitUiInspectStashedUntrackedFiles =>
      'Inspecter les fichiers non traqués...';

  @override
  String get gitUiReinstateTheStashSStagedIndexStateWhenApplying =>
      'Rétablir l\'état de la cachette par étape/index lors de l\'application';

  @override
  String get gitUiApplyAndRetain => 'Appliquer et conserver';

  @override
  String get gitUiPop => 'Papa...';

  @override
  String get gitUiCreateBranch => 'Créer une branche…';

  @override
  String get gitUiDropStash => 'Supprimer le remisage…';

  @override
  String get gitUiBranchFromStash => 'Créer une branche depuis le remisage';

  @override
  String get gitUiCreateSwitchToABranchAtTheStashSOriginal =>
      'Créer/switcher une branche à la base d\'origine de la cachette, puis l\'appliquer. La cache d\'origine est conservée pour une suppression ultérieure explicite.';

  @override
  String gitUiArg0ThisStash(String arg0) {
    return '$arg0 cette cachette ?';
  }

  @override
  String get gitUiTheOriginalStashIsRetainedIfApplyingConflicts =>
      'La réserve originale est conservée en cas de conflit.';

  @override
  String get gitUiDeletesThisStashEntryItsChangesAreNotApplied =>
      'Supprime cette entrée de cachette. Ses modifications ne sont pas appliquées.';

  @override
  String get gitUiResolveTheUnmergedFilesGitHasNoStashContinueOr =>
      'Résolvez les fichiers non fusionnés. Git ne propose ni continuation ni abandon pour un remisage ; le remisage d’origine est conservé.';

  @override
  String get gitUiStashNameMessage => 'Nom/message de l\'emplacement';

  @override
  String get gitUiStashContentAndResultingIndex =>
      'Contenu de la réserve et index résultant';

  @override
  String get gitUiStashTrackedWorkingAndStagedChanges =>
      'Stash suivi du travail et des changements échelonnés';

  @override
  String get gitUiStashChangesLeaveStagedChangesInPlaceKeepIndex =>
      'Remiser les modifications en laissant l’index en place (--keep-index)';

  @override
  String get gitUiStashOnlyStagedChangesStaged =>
      'Remiser uniquement les modifications indexées (--staged)';

  @override
  String get gitUiIncludeUntrackedFiles => 'Inclure les fichiers non suivis';

  @override
  String get gitUiAllEligiblePathsInThisRepository =>
      'Tous les chemins éligibles dans ce dépôt';

  @override
  String get gitUiNoEligibleChangesForTheseStashOptions =>
      'Aucun changement admissible pour ces options de réserve.';

  @override
  String get gitUiSelectAtLeastOneEligiblePath =>
      'Sélectionnez au moins un chemin admissible.';

  @override
  String get gitUiCreateStash2 => 'Créer un remisage';

  @override
  String get gitUiCreateWorktree => 'Créer un worktree...';

  @override
  String get gitUiCreateACommitBeforeCreatingAWorktreeAtHEAD =>
      'Créez un commit avant de créer un arbre de travail sur HEAD.';

  @override
  String get gitUiDetachedHEAD => 'HEAD détachée';

  @override
  String get gitUiCurrent => 'Actuellement ·';

  @override
  String get gitUiLocked => 'Verrouillés';

  @override
  String get gitUiOpenInBusyStack => 'Ouvrir dans BusyStack ·';

  @override
  String get gitUiStatusNotInspected => 'Statut non inspecté';

  @override
  String get gitUiDirty => 'C\'est sale.';

  @override
  String get gitUiClean => 'Propre';

  @override
  String get gitUiOpenWorkingFolder => 'Ouvrir le dossier de travail';

  @override
  String get gitUiMoveWorktree => 'Déplacer l\'arbre de travail...';

  @override
  String get gitUiUnlock => 'Déverrouillage';

  @override
  String get gitUiLock => 'Verrouillage';

  @override
  String get gitUiRemoveCleanWorktree =>
      'Enlever l\'arbre de travail propre...';

  @override
  String get gitUiReviewRemovalIncludingLocalChanges =>
      'Examiner l\'enlèvement, y compris les changements locaux...';

  @override
  String get gitUiNewWorktreeFolderName => 'Nouveau nom de dossier Worktree';

  @override
  String get gitUiNewWorktreeBranch =>
      'Nouvelle branche de l\'arbre de travail';

  @override
  String gitUiCreateArg0Arg1WithANewLocalBranchAtArg2(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'Créer $arg0/$arg1 avec une nouvelle branche locale à $arg2 ($arg3).';
  }

  @override
  String get gitUiDestinationFolderName => 'Nom du dossier de destination';

  @override
  String get gitUiRemoveWorktree => 'Enlever l\'arbre de travail ?';

  @override
  String
  get gitUiExplicitlyDiscardAllLocalTrackedUntrackedChangesInThisWorktree =>
      'Éliminez explicitement tous les changements locaux suivis/non suivis dans cet arbre de travail. Les arbres de travail verrouillés/en usage restent protégés.';

  @override
  String get gitUiGitRefusesRemovalIfThereAreLocalChangesUntrackedFiles =>
      'Git refuse la suppression s\'il y a des modifications locales, des fichiers non suivis ou un verrou.';

  @override
  String get gitUiDiscardLocalWorktreeContentsAndRemove =>
      'Jeter le contenu local de l\'arbre de travail et supprimer';

  @override
  String get gitUiRemoveCleanWorktree2 =>
      'Supprimer l\'arbre de travail propre';

  @override
  String
  get gitUiExplicitlyRecurseIntoNestedSubmodulesForUpdatesSynchronization =>
      'Récurser explicitement dans les sous-modules imbriqués pour les mises à jour/synchronisation';

  @override
  String get gitUiNoRecordedSubmodules => 'Pas de sous-modules enregistrés';

  @override
  String get gitUiNotInitialized => 'non initialisée';

  @override
  String gitUiParentGitlinkArg0CheckedOutArg1(String arg0, String arg1) {
    return 'Parent gitlink: $arg0 Checked out: $arg1\n';
  }

  @override
  String get gitUiDirtyNestedRepository => 'Dépôt imbriqué sale';

  @override
  String get gitUiCleanNestedRepository => 'Nettoyer le dépôt imbriqué';

  @override
  String get gitUiNestedStatusUnavailable => 'Statut de nid non disponible';

  @override
  String get gitUiEnterNestedRepository => 'Entrez le dépôt imbriqué';

  @override
  String get gitUiInitializeConfiguration => 'Initialiser la configuration';

  @override
  String get gitUiUpdateToParentSRecordedCommit =>
      'Mettre à jour le commit enregistré par parent...';

  @override
  String get gitUiFollowConfiguredRemoteBranch =>
      'Suivez la branche distante configurée...';

  @override
  String get gitUiSynchronizeConfiguredURLs =>
      'Synchroniser les URLs configurées...';

  @override
  String get gitUiStageCurrentSubmodulePointerInParent =>
      'Pointeur courant du sous-module dans le parent';

  @override
  String get gitUiParentAndSubmoduleCommitsPushesAndDirtyStateRemainSeparate =>
      'Parent et sous-module commit, pousse et état sale restent séparés. La navigation ne les initialise pas ou ne les met pas à jour.';

  @override
  String gitUiFetchAndCheckOutTheConfiguredRemoteBranchSCommit(String arg0) {
    return 'Saisissez et vérifiez le commit de la branche distante configurée. Cela diffère du gitlink enregistré par parent. Recursive: $arg0.';
  }

  @override
  String gitUiInitializeAsNeededAndCheckOutExactlyArg0RecursiveArg1(
    String arg0,
    String arg1,
  ) {
    return 'Initialiser au besoin et vérifier exactement $arg0. Recursive: $arg1.';
  }

  @override
  String gitUiApplyTheReviewedSubmoduleConfigurationOperationRecursiveArg0(
    String arg0,
  ) {
    return 'Appliquer l\'opération de configuration des sous-modules examinés. Recursive: $arg0.';
  }

  @override
  String get gitUiApplySubmoduleOperation =>
      'Appliquer l\'opération sous-module';

  @override
  String get gitUiInspectARecordedRevisionOrCreateARecoveryBranchReflog =>
      'Inspecter une révision enregistrée ou créer une branche de récupération. Reflog ne récupère pas de contenu non enregistré ou non suivi arbitraire.';

  @override
  String get gitUiSelectAReflogEntry => 'Sélectionnez une entrée de reflog';

  @override
  String get gitUiPreviousPage => 'Page précédente';

  @override
  String get gitUiNextPage => 'Page suivante';

  @override
  String get gitUiRecoveryBranchName => 'Nom de la branche de récupération';

  @override
  String gitUiCreatesABranchAtArg0WorkingFilesAndTheCurrent(String arg0) {
    return 'Crée une branche à $arg0; les fichiers de travail et la branche actuelle sont inchangés.';
  }

  @override
  String get gitUiCreateRecoveryBranch =>
      'Créer une branche de récupération...';

  @override
  String get gitUiReadOnlyRecoverySnapshot =>
      'Snapshot de récupération en lecture seule';

  @override
  String get gitUiInspectSnapshot => 'Inspecter le instantané...';

  @override
  String get gitUiReviewReset => 'Examiner la réinitialisation…';

  @override
  String gitUiPageArg0(String arg0) {
    return 'Page $arg0';
  }

  @override
  String get gitUiAGitTextHistoryMustOwnItsEditableField =>
      'Un historique de texte Git doit posséder son champ modifiable.';

  @override
  String get gitUiEditHEADIndexWorkingTree =>
      'Modifier HEAD | Index | Arbre de travail…';

  @override
  String
  get gitUiTheReviewedIndexOrWorkingContentChangedRefreshThisComparison =>
      'L\'index révisé ou le contenu de travail ont changé. Rafraîchir cette comparaison avant la mise en scène.';

  @override
  String get gitUiRefreshComparison => 'Actualisation de la comparaison';

  @override
  String get gitUiPreviousChangedFile => 'Fichier précédent modifié';

  @override
  String get gitUiNextChangedFile => 'Prochain fichier modifié';

  @override
  String get gitUiPreviousDifference => 'Différence précédente';

  @override
  String get gitUiNextDifference => 'Différence suivante';

  @override
  String get gitUiComparisonMode => 'Mode de comparaison';

  @override
  String get gitUiSideBySide => 'Côte à côte';

  @override
  String get gitUiUnified => 'Unifié';

  @override
  String get gitUiDiffDisplayOptions => 'Options d\'affichage de la diff';

  @override
  String get gitUiWrap => 'Enveloppe';

  @override
  String get gitUiWords => 'Mots';

  @override
  String get gitUiCollapseContext => 'Réduire le contexte';

  @override
  String get gitUiIgnoreWhitespace => 'Ignorer l\'espace blanc';

  @override
  String get gitUiSearchComparison => 'Comparaison de la recherche';

  @override
  String get gitUiSearch => 'Rechercher';

  @override
  String get gitUiCloseSearch => 'Fermer la recherche';

  @override
  String get gitUiStagingActions => 'Actions d’indexation';

  @override
  String get gitUiStagingActions2 => 'Actions d’indexation…';

  @override
  String get gitUiUnstageSelectedChangedLines =>
      'Désindexer les lignes modifiées sélectionnées';

  @override
  String get gitUiStageSelectedChangedLines =>
      'Indexer les lignes modifiées sélectionnées';

  @override
  String get gitUiUnstageWholeFile => 'Désindexer tout le fichier';

  @override
  String get gitUiStageWholeFile => 'Indexer tout le fichier';

  @override
  String gitUiArg0WhitespaceOnlyChangedLinesHiddenShowExactChanges(
    String arg0,
  ) {
    return '$arg0 lignes changées uniquement dans l\'espace blanc cachées · Afficher les changements exacts';
  }

  @override
  String gitUiArg0ChangedLinesSelectedDisplaySettingsNeverAlterTheStaged(
    String arg0,
  ) {
    return '$arg0 lignes modifiées sélectionnées.';
  }

  @override
  String get gitUiReadOnlyComparisonCopyTextOrAdjustDisplaySettings =>
      'Comparaison en lecture seule · Copiez le texte ou ajustez l’affichage.';

  @override
  String get gitUiNoFinalNewline => ' · pas de nouvelle ligne finale';

  @override
  String gitUiArg0Arg1Arg2BytesArg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0 · $arg1 · $arg2 octets$arg3';
  }

  @override
  String get gitUiTextComparisonIsUnavailableForTheseContents =>
      'La comparaison de texte n\'est pas disponible pour ces contenus.';

  @override
  String get gitUiThisComparisonExceedsTheBoundedTextReviewLimitTheContents =>
      'Cette comparaison dépasse la limite limite de révision du texte. Le contenu n\'a pas été déclaré identique.';

  @override
  String get gitUiTheComparedContentsAreIdentical =>
      'Le contenu comparé est identique.';

  @override
  String get gitUiUnstage => 'Déballage';

  @override
  String get gitUiStage => 'Étape';

  @override
  String gitUiArg0ChangedLine(String arg0) {
    return '$arg0 a changé de ligne';
  }

  @override
  String get gitUiContext => 'Contexte';

  @override
  String get gitUiExpandUnchangedContext => 'Élargir le contexte inchangé';

  @override
  String get gitUiUnstageThisHunk => 'Désindexer ce bloc';

  @override
  String get gitUiStageThisHunk => 'Indexer ce bloc';

  @override
  String gitUiEditStagedContentArg0(String arg0) {
    return 'Modifier le contenu par étapes · $arg0';
  }

  @override
  String get gitUiWritingReviewedIndexResult =>
      'Rédiger le résultat de l\'index révisé';

  @override
  String get gitUiHead => 'HEAD';

  @override
  String get gitUiIndex => 'Index';

  @override
  String get gitUiWorkingTree => 'Arbre de travail';

  @override
  String gitUiHeadArg0(String arg0) {
    return 'HEAD · $arg0';
  }

  @override
  String get gitUiIndexEditableUTF8Blob => 'Index · édition UTF-8 blob';

  @override
  String get gitUiUndo => 'Annuler';

  @override
  String get gitUiRedo => 'Refaire';

  @override
  String get gitUiReloadIndexReview => 'Recharger l\'examen de l\'index?';

  @override
  String get gitUiReloadTheCurrentHEADIndexAndWorkingVersionsThisReplaces =>
      'Recharger les versions actuelles de HEAD, de l’index et de travail. Le brouillon non enregistré de l’éditeur d’index sera remplacé.';

  @override
  String get gitUiReplaceDraftAndReload =>
      'Remplacer le projet et le recharger';

  @override
  String get gitUiReloadVersions => 'Recharger les versions...';

  @override
  String get gitUiWriteEditedResultToThisIndexEntry =>
      'Écrire le résultat édité à cette entrée d\'index';

  @override
  String get gitUiWorkingFilesRemainOnDiskReviewTheEditedIndexBefore =>
      'Les fichiers de travail restent sur disque. Consultez l\'index édité avant de postuler.';

  @override
  String get gitUiReviewIndexTextFormatChanges =>
      'Révision des modifications de format de texte de l\'index';

  @override
  String gitUiUpdateOnlyTheReviewedIndexEntryForArg0Arg1(
    String arg0,
    String arg1,
  ) {
    return 'Mettre à jour uniquement l\'entrée d\'index examinée pour $arg0. $arg1';
  }

  @override
  String get gitUiWriteReviewedIndexResult =>
      'Rédiger le résultat de l\'index révisé';

  @override
  String get gitUiTheEditedResultChangedDuringFormatReviewReviewItAgain =>
      'Le résultat modifié a changé lors de l\'examen du format.';

  @override
  String get gitUiSynchronizeScrolling => 'Synchroniser le défilement';

  @override
  String get gitUiReadOnlyRevisionContent =>
      'Contenu de révision en lecture seule';

  @override
  String get gitUiEditableIndexContent => 'Contenu de l\'index modifiable';

  @override
  String get gitUiTheRequestedRevisionIsOutsideTheCurrentFiltersResetFilters =>
      'La révision demandée est en dehors des filtres actuels. Réinitialiser les filtres pour la révéler.';

  @override
  String get gitUiFilterLog => 'Journal des filtres';

  @override
  String get gitUiFilters => 'Filtres...';

  @override
  String gitUiFiltersCount(String count) {
    return 'Filtres ($count)...';
  }

  @override
  String get gitUiMessage => 'Message…';

  @override
  String get gitUiAuthor => 'Auteur…';

  @override
  String get gitUiPath => 'Chemin...';

  @override
  String get gitUiDate => 'Date...';

  @override
  String get gitUiMessageFilter => 'Filtre de message';

  @override
  String get gitUiAuthorFilter => 'Filtre d\'auteur';

  @override
  String get gitUiPathFilter => 'Filtre de trajectoire';

  @override
  String get gitUiMessage2 => 'Message';

  @override
  String get gitUiAuthor2 => 'Auteur';

  @override
  String get gitUiPath2 => 'Voie';

  @override
  String get gitUiDateFilter => 'Filtre de date...';

  @override
  String get gitUiResetFilters => 'Réinitialiser les filtres';

  @override
  String get gitUiRefreshLog => 'Rafraîchir le journal';

  @override
  String get gitUiGoToCommitReference => 'Aller à commit/référence...';

  @override
  String get gitUiBackToHEAD => 'Retour à HEAD';

  @override
  String get gitUiOrderedCherryPick => 'Cherry-pick dans l’ordre choisi';

  @override
  String gitUiReviewCherryPickArg0(String arg0) {
    return 'Revue de cerise-pick ($arg0)...';
  }

  @override
  String get gitUiCompareTwoSelectedRevisions =>
      'Comparer deux révisions sélectionnées...';

  @override
  String get gitUiToggleBranchesPane => 'Couper le panneau des branches';

  @override
  String get gitUiFilterBranchesAndTags => 'Filter les branches et les balises';

  @override
  String gitUiCommitArg0(String arg0) {
    return 'Commit $arg0';
  }

  @override
  String get gitUiCommitDetails => 'Détails du commit';

  @override
  String gitUiReferenceArg0(String arg0) {
    return 'Référence: $arg0';
  }

  @override
  String get gitUiSelectThisCommit => 'Sélectionner ce commit';

  @override
  String get gitUiBranchOrTag => 'Branche ou étiquette';

  @override
  String get gitUiAllReferences => 'Toutes les références';

  @override
  String get gitUiLocal => 'Local';

  @override
  String get gitUiRemote => 'Distant';

  @override
  String get gitUiTags => 'Étiquettes';

  @override
  String get gitUiNoCommitsMatchTheCurrentFilters =>
      'Aucun commit ne correspond aux filtres actuels.';

  @override
  String get gitUiObjectID => 'ID de l\'objet';

  @override
  String get gitUiSubjectReferences => 'Objet / références';

  @override
  String get gitUiDate2 => 'Date';

  @override
  String get gitUiGitCommits => 'Commits Git';

  @override
  String get gitUiParents => 'Commits parents';

  @override
  String gitUiArg0Parents(String arg0) {
    return 'Parents de $arg0';
  }

  @override
  String get gitUiLoadMoreCommits => 'Charger plus de commits';

  @override
  String get gitUiLoadingChangedFiles => 'Chargement des fichiers modifiés';

  @override
  String get gitUiNoChangedFiles => 'Aucun fichier modifié';

  @override
  String get gitUiSelectACommit => 'Sélectionner un commit';

  @override
  String gitUiCompareParentArg0Arg1(String arg0, String arg1) {
    return 'Comparer parent $arg0: $arg1';
  }

  @override
  String get gitUiChangedFiles => 'Fichiers modifiés';

  @override
  String gitUiAuthorArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'Auteur: $arg0 <$arg1> $arg2';
  }

  @override
  String gitUiCommitterArg0Arg1Arg2(String arg0, String arg1, String arg2) {
    return 'Commutateur: $arg0 <$arg1> $arg2';
  }

  @override
  String get gitUiShallowPartialBoundaryAParentObjectIsUnavailable =>
      'Limite faible/partielle : un objet parent n\'est pas disponible.';

  @override
  String get gitUiParentIsOutsideThisPageOrAShallowBoundary =>
      'Parent est à l\'extérieur de cette page ou une limite peu profonde.';

  @override
  String gitUiParentArg0(String arg0) {
    return 'Commit parent $arg0';
  }

  @override
  String get gitUiCommitActions => 'Commettre des actions...';

  @override
  String get gitUiEmptyTree => 'arbre vide';

  @override
  String get gitUiCreateBranch2 => 'Créer une branche';

  @override
  String get gitUiCreateTag => 'Créer une étiquette';

  @override
  String get gitUiCompareRevisions => 'Comparer les révisions';

  @override
  String get gitUiOpenSnapshot => 'Ouvrir l\' instantané';

  @override
  String get gitUiRevertCommit => 'Réinitialiser le commit';

  @override
  String get gitUiInteractiveRebaseAfterThisBoundary =>
      'Rebase interactive après cette limite';

  @override
  String get gitUiResetCurrentBranch => 'Réinitialiser la branche actuelle';

  @override
  String get gitUiGoToCommitReference2 => 'Aller à commit/référence';

  @override
  String get gitUiEnterACommitIDOrReferenceToRevealInLog =>
      'Saisissez un identifiant de commit ou une référence pour révéler dans Log.';

  @override
  String get gitUiTheRequestedRevisionIsUnavailable =>
      'La révision demandée n\'est pas disponible.';

  @override
  String
  get gitUiRepositoryMetadataIsReadOnlyBranchInspectionAndComparisonRemain =>
      'Les métadonnées du répertoire sont en lecture seule. L\'inspection et la comparaison de la Direction générale demeurent disponibles.';

  @override
  String get gitUiWorkingFilesAreUnavailableOrReadOnlyBranchSwitchingAnd =>
      'Les fichiers de travail sont indisponibles ou en lecture seule. La commutation et la fusion de branches ne sont pas disponibles.';

  @override
  String get gitUiSearchBranchesAndTags => 'Rechercher branches et étiquettes';

  @override
  String get gitUiNewBranch => 'Nouvelle branche…';

  @override
  String get gitUiLocalBranches => 'Branches locales';

  @override
  String get gitUiRemoteBranches => 'Branches distantes';

  @override
  String gitUiTracksArg0(String arg0) {
    return 'Voies $arg0';
  }

  @override
  String gitUiCheckedOutAtArg0(String arg0) {
    return 'Vérifié à $arg0';
  }

  @override
  String get gitUiRefreshingBranchMetadata =>
      'Rafraîchir les métadonnées de la branche';

  @override
  String gitUiSwitchToArg0(String arg0) {
    return 'Passez à $arg0';
  }

  @override
  String get gitUiOpenOccupiedWorktree => 'Ouvrir l\'arbre de travail occupé';

  @override
  String get gitUiCreateLocalTrackingBranch =>
      'Créer une branche de suivi locale...';

  @override
  String get gitUiCompareToCurrentHEAD => 'Comparer à HEAD actuel';

  @override
  String get gitUiMergeIntoCurrentBranch =>
      'Fusionner dans la branche actuelle...';

  @override
  String get gitUiRename => 'Renommer...';

  @override
  String get gitUiChangeUpstream => 'Changez en amont...';

  @override
  String get gitUiDelete => 'Supprimer...';

  @override
  String get gitUiDeleteFromRemote => 'Supprimer de la télécommande...';

  @override
  String gitUiActionsForArg0(String arg0) {
    return 'Actions pour $arg0';
  }

  @override
  String get gitUiLocalBranchName => 'Nom de la branche locale';

  @override
  String gitUiCreateAtArg0TheNewBranchWillBeCheckedOut(String arg0) {
    return 'Créer à $arg0. La nouvelle branche sera cochée.';
  }

  @override
  String gitUiTheLocalBranchWillTrackArg0AndBeCheckedOut(String arg0) {
    return 'La branche locale suivra $arg0 et sera vérifiée.';
  }

  @override
  String get gitUiChooseRemoteForDeletion =>
      'Choisissez distant pour la suppression';

  @override
  String get gitUiDeleteRemoteReference => 'Supprimer la référence distante';

  @override
  String gitUiMergeArg0IntoArg1(String arg0, String arg1) {
    return 'Fusionner $arg0 dans $arg1';
  }

  @override
  String gitUiRenameArg0(String arg0) {
    return 'Renommer $arg0';
  }

  @override
  String gitUiUpstreamForArg0(String arg0) {
    return 'En amont pour $arg0';
  }

  @override
  String get gitUiNoUpstream => 'Aucun amont';

  @override
  String gitUiDeleteArg0(String arg0) {
    return 'Supprimer $arg0?';
  }

  @override
  String gitUiArg0TargetArg1LocalDeletionOnlyAnUnmergedBranchIs(
    String arg0,
    String arg1,
  ) {
    return '$arg0 Target $arg1 Suppression locale seulement. Une branche non fusionnée est refusée.';
  }

  @override
  String get gitUiDelete2 => 'Supprimer';

  @override
  String gitUiDeleteUnmergedBranchArg0(String arg0) {
    return 'Supprimer la branche non fusionnée $arg0?';
  }

  @override
  String gitUiArg0GitReportsThisBranchIsNotFullyMergedExplicitly(String arg0) {
    return '$arg0 Git signale que cette branche n\'est pas complètement fusionnée. Supprimez explicitement la référence locale après avoir examiné ses commits; les copies distantes sont inchangées.';
  }

  @override
  String get gitUiDeleteUnmergedLocalBranch =>
      'Supprimer la branche locale non fusionnée';

  @override
  String gitUiDestinationArg0Arg1(String arg0, String arg1) {
    return 'Destination: $arg0 · $arg1';
  }

  @override
  String get gitUiSourceBranchOrTag => 'Branche ou étiquette source';

  @override
  String get gitUiMergePolicy => 'Politique de fusion';

  @override
  String get gitUiFastForwardWhenPossible =>
      'Avancer rapidement lorsque c\'est possible';

  @override
  String get gitUiAlwaysCreateAMergeCommit =>
      'Toujours créer un commit de fusion';

  @override
  String get gitUiFastForwardOnly => 'Avancer seulement';

  @override
  String get gitUiSquashIntoStagedChanges =>
      'Squash dans les changements échelonnés';

  @override
  String get gitUiStopBeforeCreatingTheMergeCommit =>
      'Arrêter avant de créer le commit de fusion';

  @override
  String get gitUiFastForwardIsDisabledSoHEADCannotMoveBeforeReview =>
      'L’avance rapide est désactivée afin que HEAD ne bouge pas avant la vérification.';

  @override
  String get gitUiLeavesStagedChangesForASeparateCommitThisIsNot =>
      'Quittant les modifications mises en scène pour un commit séparé; ce n\'est pas une fusion continue.';

  @override
  String get gitUiConflictsRemainAvailableInTheSharedResolutionWorkspace =>
      'Les conflits demeurent dans l\'espace de travail à résolution partagée.';

  @override
  String get gitUiAddRemote => 'Ajouter une télécommande...';

  @override
  String gitUiFetchArg0PushArg1(String arg0, String arg1) {
    return 'Récupération: $arg0 Poussée: $arg1';
  }

  @override
  String get gitUiRemoveRemote => 'Supprimer la télécommande...';

  @override
  String get gitUiChangeFetchURL => 'Modifier l\'URL de recherche...';

  @override
  String get gitUiAddPushDestination => 'Ajouter une destination push...';

  @override
  String get gitUiRemovePushDestination => 'Supprimer la destination push...';

  @override
  String gitUiManageArg0(String arg0) {
    return 'Gérer $arg0';
  }

  @override
  String get gitUiRemoteName => 'Nom distant';

  @override
  String get gitUiNewRemoteName => 'Nouveau nom distant';

  @override
  String get gitUiRepositoryURLOrLocalSource => 'URL du dépôt ou source locale';

  @override
  String get gitUiEnterTheExactReviewedDestinationToRemove =>
      'Entrez la destination exacte à supprimer.';

  @override
  String get gitUiCredentialsAreSuppliedByConfiguredHelpersOrAPrivatePrompt =>
      'Les lettres de créances sont fournies par des aides configurées ou par un service privé.';

  @override
  String gitUiRemoveRemoteArg0(String arg0) {
    return 'Supprimer $arg0 à distance?';
  }

  @override
  String
  get gitUiRemovesLocalRemoteConfigurationAndTrackingReferencesItDoesNot =>
      'Supprime la configuration locale distante et les références de suivi. Il ne supprime pas le dépôt serveur.';

  @override
  String get gitUiRemoveRemote2 => 'Supprimer la télécommande';

  @override
  String get gitUiCommitScopeEntireRepository =>
      'Portée de la commande : dépôt entier';

  @override
  String get gitUiCachedTracking => 'Suivi des caches';

  @override
  String get gitUiAmendLastCommit => 'Modifier le dernier commit';

  @override
  String get gitUiConfiguredHooksAndSigningAreRespected =>
      'Les crochets configurés et la signature sont respectés.';

  @override
  String get gitUiRewritesTheSelectedHEADCommitRemoteTrackingCannotProveIt =>
      'Réécrit le commit HEAD sélectionné. Le suivi distant ne prouve pas qu’il n’a pas été publié.';

  @override
  String get gitUiRepository => 'Dépôt';

  @override
  String gitUiDetachedArg0(String arg0) {
    return '$arg0 détaché';
  }

  @override
  String get gitUiLog => 'Historique';

  @override
  String get gitUiRepositoryActions => 'Actions du dépôt';

  @override
  String gitUiCachedTrackingUpstreamAheadAheadBehindBehind(
    String upstream,
    String ahead,
    String behind,
  ) {
    return 'Suivi en cache · $upstream · $ahead en avance · $behind en retard';
  }

  @override
  String get gitUiBareRepositoryNoWorkingTreeOpenLogToInspectIts =>
      'Bare dépôt · pas d\'arbre de travail. Ouvrez un journal pour inspecter son historique.';

  @override
  String get gitUiReadOnlyRepositoryStagingAndCommitsAreUnavailable =>
      'Le dépôt en lecture seule · la mise en place et les commits ne sont pas disponibles.';

  @override
  String get gitUiRepositoryStatusUnavailable => 'État du dépôt non disponible';

  @override
  String gitUiAmendRevision(String revision) {
    return 'Modifier $revision';
  }

  @override
  String get gitUiAddSignOffTrailer => 'Ajouter une mention de validation';

  @override
  String get gitUiUseConfiguredSigningPolicy =>
      'Utiliser la politique de signature configurée';

  @override
  String get gitUiCryptographicallySignThisCommit =>
      'Cryptographiquement signer ce commit';

  @override
  String get gitUiDoNotSignThisCommit => 'Ne signez pas ce commit';

  @override
  String get gitUiRecentCommitMessages => 'Messages de commit récents...';

  @override
  String get gitUiUseConfiguredCommitTemplate =>
      'Utiliser un modèle de commit configuré...';

  @override
  String get gitUiAuthorIdentityAndConfiguredHooks =>
      'Identité de l\'auteur et crochets configurés...';

  @override
  String get gitUiDraftMessage => 'Ébauche du message...';

  @override
  String get gitUiCommitOptions => 'Options de commit';

  @override
  String gitUiDraftRetainedInMemorySavingItFailedArg0(String arg0) {
    return 'Projet conservé en mémoire ; sa sauvegarde a échoué. $arg0';
  }

  @override
  String get gitUiCommitMessage => 'Message de commit';

  @override
  String get gitUiGitOperationInProgress => 'Opération Git en cours';

  @override
  String get gitUiCancel => 'Annuler';

  @override
  String get gitUiAmendStaged => 'Modifier par étape';

  @override
  String gitUiCommitStagedCount(String count) {
    return 'Commiter l’index ($count)';
  }

  @override
  String get gitUiCommitAndPush => 'Valider et pousser';

  @override
  String get gitUiNoReadableCommitTemplateIsConfigured =>
      'Aucun modèle de commit lisible n\'est configuré.';

  @override
  String get gitUiCommitIdentityAndHooks =>
      'Commettre l\'identité et les crochets';

  @override
  String get gitUiRecentMessages => 'Messages récents';

  @override
  String get gitUiReplaceMessageDraft => 'Remplacer le texte du message ?';

  @override
  String get gitUiReplaceTheExistingCommitMessageWithTheSelectedMessage =>
      'Remplacer le message de commit existant par le message sélectionné ?';

  @override
  String get gitUiReplaceDraft => 'Remplacer le projet';

  @override
  String gitUiLocalCommitArg0Exists(String arg0) {
    return 'Local commit $arg0 existe.';
  }

  @override
  String gitUiLocalCommitArg0ExistsReviewLogBeforeAttemptingAnotherCommit(
    String arg0,
  ) {
    return 'Local commit $arg0 existe. Examiner le journal avant de tenter une autre commit. L\'ébauche du message a été conservée.';
  }

  @override
  String get gitUiCommitAuthorName => 'Commettre le nom de l\'auteur';

  @override
  String get gitUiCommitAuthorEmail => 'Commettre l\'email de l\'auteur';

  @override
  String get gitUiConfiguredDefault => 'configuré par défaut';

  @override
  String get gitUiOpenpgp => 'OpenPGP';

  @override
  String gitUiSigningArg0Arg1(String arg0, String arg1) {
    return 'Signature: $arg0 · $arg1';
  }

  @override
  String gitUiConfiguredHooksArg0(String arg0) {
    return 'Crochets configurés : $arg0';
  }

  @override
  String get gitUiASignOffTrailerIsAStatementInTheMessage =>
      'La mention de validation est une déclaration dans le message, distincte d’une signature cryptographique. L’identité est enregistrée uniquement dans la configuration locale du dépôt ; le brouillon est conservé.';

  @override
  String get gitUiSaveRepositoryIdentity => 'Enregistrer l\'identité du dépôt';

  @override
  String get gitUiStaged => 'Indexés';

  @override
  String get gitUiUntracked => 'Non suivis';

  @override
  String get gitUiUnstaged => 'Non indexés';

  @override
  String get gitUiConflicts => 'Conflits';

  @override
  String get gitUiNoChanges => 'Aucune modification';

  @override
  String get gitUiRepositoryChangeTree => 'Arbre de changement de dépôt';

  @override
  String get gitUiChanges => 'Modifications';

  @override
  String gitUiGroupCount(String group, String count) {
    return '$group ($count)';
  }

  @override
  String get gitUiExpand => 'Élargir';

  @override
  String get gitUiCollapse => 'Effondré';

  @override
  String get gitUiUnstageFile => 'Désindexer le fichier';

  @override
  String get gitUiStageFile => 'Indexer le fichier';

  @override
  String get gitUiExpandGroup => 'Élargir le groupe';

  @override
  String get gitUiCollapseGroup => 'Groupe d \' effondrement';

  @override
  String get gitUiReviewDifference => 'Différence de révision';

  @override
  String get gitUiUnstageSelectedFiles =>
      'Désindexer les fichiers sélectionnés';

  @override
  String get gitUiStageSelectedFiles => 'Indexer les fichiers sélectionnés';

  @override
  String get gitUiFileHistoryAndBlame => 'Historique du dossier et blâme...';

  @override
  String get gitUiDeleteUntrackedFile => 'Supprimer le fichier non suivi...';

  @override
  String get gitUiDiscardUnstagedChange =>
      'Jeter le changement non mis en scène...';

  @override
  String get gitUiFileHistory => 'Historique du fichier';

  @override
  String gitUiDiscardUnstagedArg0(String arg0) {
    return 'Jeter $arg0 non scénarisé?';
  }

  @override
  String gitUiArg0BytesArg1ReplacesWorkingContentWithTheIndexOr(
    String arg0,
    String arg1,
  ) {
    return '$arg0 octets · $arg1 Remplace le contenu de travail par l\'index, ou supprime ce fichier non suivi. Le contenu échelonné est conservé. Les documents hôtes non enregistrés doivent d\'abord être examinés.';
  }

  @override
  String get gitUiDeleteUntrackedFile2 => 'Supprimer le fichier non suivi';

  @override
  String get gitUiDiscardWorkingChange => 'Jeter le changement de travail';

  @override
  String gitUiDeleteREMOTEReferenceArg0(String arg0) {
    return 'Supprimer la référence REMOTE $arg0';
  }

  @override
  String get gitUiThisRemovesTheReferenceOnEveryActualPushDestinationListed =>
      'Cela supprime la référence sur chaque destination push réelle listée ci-dessous. Les branches/étiquettes locales sont conservées. Les conseils attendus sont fixés par cet examen.';

  @override
  String get gitUiReferenceDoesNotExist => 'la référence n\'existe pas';

  @override
  String gitUiArg0ExpectedTipArg1(String arg0, String arg1) {
    return '$arg0 Conseil attendu: $arg1';
  }

  @override
  String get gitUiRemoteDeletionCompleted => 'Suppression à distance terminée.';

  @override
  String gitUiDeleteArg0FromTheRemote(String arg0) {
    return 'Supprimer $arg0 de la télécommande?';
  }

  @override
  String get gitUiTheExactDestinationTipsShownAboveWillBeRemovedAny =>
      'Les conseils de destination exacts indiqués ci-dessus seront supprimés. Toute pointe à distance modifiée arrête l\'opération pour un autre examen.';

  @override
  String get gitUiReviewAndDeleteFromRemote =>
      'Revoir et supprimer de la télécommande...';

  @override
  String get gitUiDestinationReference => 'Référence de destination';

  @override
  String get gitUiReviewDestinations => 'Revoir les destinations';

  @override
  String get gitUiNewRemoteBranch => 'nouvelle branche distante';

  @override
  String gitUiArg0Arg1ExpectedArg2(String arg0, String arg1, String arg2) {
    return '$arg0\n$arg1 · attendu : $arg2';
  }

  @override
  String get gitUiADestinationHasCommitsThatAreUnavailableLocallyFetchThat =>
      'Une destination s\'est engagée à ne pas être disponible localement. Cherchez la destination examinée avant de passer en revue l\'historique sortant.';

  @override
  String get gitUiFetchReviewedDestination => 'Demande de destination examinée';

  @override
  String get gitUiChooseADestinationAndReviewTheOutgoingCommits =>
      'Choisissez une destination et revoyez les commits sortants.';

  @override
  String get gitUiNoOutgoingCommits => 'Pas de commits sortants';

  @override
  String get gitUiSelectAnOutgoingCommit => 'Sélectionnez un commit sortant';

  @override
  String get gitUiLoadMoreOutgoingCommits => 'Charger plus de commits sortants';

  @override
  String get gitUiSetThisDestinationAsUpstream =>
      'Définissez cette destination comme en amont';

  @override
  String get gitUiChooseExactTagsToPublish =>
      'Choisissez les étiquettes exactes à publier';

  @override
  String get gitUiTagsNone => 'Étiquettes : aucune';

  @override
  String gitUiTagsArg0Selected(String arg0) {
    return 'Mots-clés : $arg0 sélectionné';
  }

  @override
  String gitUiPublishExactlyArg0(String arg0) {
    return 'Publier exactement : $arg0';
  }

  @override
  String get gitUiPushCompletedTheLocalCommitRemainsAvailableInLog =>
      'Push terminé. Le commit local reste disponible dans Log.';

  @override
  String get gitUiForceRequiresTheExactDestinationTipsShownInThisReview =>
      'Le forçage exige exactement les révisions de destination affichées dans cette revue.';

  @override
  String get gitUiForceWithReviewedLease => 'La force avec un bail révisé...';

  @override
  String get gitUiPush => 'Pousser';

  @override
  String get gitUiForcePushWithReviewedLeases =>
      'Pousser la force avec des baux révisés ?';

  @override
  String gitUiRewriteArg0OnlyIfEveryRemoteDestinationStillHasThe(String arg0) {
    return 'Réécrire $arg0 seulement si chaque destination distante a toujours l\'astuce exacte indiquée ci-dessus.\n';
  }

  @override
  String get gitUiOtherPeopleMayAlreadyUseThisHistoryABackgroundFetch =>
      'D’autres personnes utilisent peut-être déjà cet historique. Une récupération en arrière-plan ne renouvelle pas cette condition de sécurité.';

  @override
  String get gitUiForceWithLease => 'Force avec bail';

  @override
  String
  get gitUiTheRemoteOutcomeIsUncertainReviewDestinationsAgainBeforeAnother =>
      'Le résultat à distance est incertain. Revoyez les destinations avant une autre poussée.';

  @override
  String gitUiParentArg0Arg1(String arg0, String arg1) {
    return 'Parent $arg0 · $arg1';
  }

  @override
  String get gitUiRemoteToFetch => 'Remote à récupérer';

  @override
  String get gitUiPruneDeletedRemoteTrackingBranches =>
      'Prune a supprimé les branches de suivi à distance';

  @override
  String
  get gitUiFetchUpdatesRemoteTrackingInformationWithoutReplacingWorkingFiles =>
      'Recherchez les mises à jour de l\'information de suivi à distance sans remplacer les fichiers de travail.';

  @override
  String get gitUiFetch => 'Récupérer';

  @override
  String get gitUiSourceRemote => 'Source distante';

  @override
  String get gitUiSourceBranch => 'Branche source';

  @override
  String get gitUiReviewedStrategy => 'Stratégie révisée';

  @override
  String get gitUiMerge => 'Fusionner';

  @override
  String get gitUiRebase => 'Rebaser';

  @override
  String get gitUiStopIfTheDestinationCannotFastForwardNeverMergeOr =>
      'Arrêter si la destination ne peut pas accélérer; ne jamais fusionner ou rebaser.';

  @override
  String get gitUiMergeWithAMergeCommitIncludingWhenFastForwardIs =>
      'Fusionner avec un commit de fusion, y compris lorsque le transfert rapide est possible.';

  @override
  String get gitUiMergeAllowFastForwardWhenPossible =>
      'Fusionner; permettre d\'avancer rapidement lorsque c\'est possible.';

  @override
  String get gitUiRebaseLocalHistoryWhilePreservingLocalMergeCommits =>
      'Rebaser l\'historique local tout en préservant les commits de fusion locale.';

  @override
  String get gitUiRebaseLocalCommitsAsALinearHistory =>
      'Rebase commits locaux comme une histoire linéaire.';

  @override
  String get gitUiGitIsConfiguredForInteractiveRebaseSelectAPullStrategy =>
      'Git est configuré pour une rebase interactive. Sélectionnez une stratégie de traction explicitement ici, ou récupérer et ouvrir Rebase... pour revoir un plan.';

  @override
  String get gitUiUseReviewedOrdinaryRebaseForThisPull =>
      'Utilisation revue de la base ordinaire pour cette traction';

  @override
  String get gitUiOptions => 'Options';

  @override
  String get gitUiAlwaysCreateAMergeCommitNoFastForward =>
      'Toujours créer un commit de fusion (pas d\'avancée rapide)';

  @override
  String get gitUiPreserveLocalMergeCommits =>
      'Préserver les commits de fusion locale';

  @override
  String get gitUiLocalChangesMayPreventPullReviewCommitThemOrExplicitly =>
      'Les modifications locales peuvent empêcher le tirage. Examiner/commettre ou créer explicitement une cachette.';

  @override
  String get gitUiStashes => 'Remisages';

  @override
  String get gitUiCreateOrReviewStash => 'Créer ou revoir une cachette...';

  @override
  String get gitUiPullWithSelectedStrategy =>
      'Tirer avec la stratégie sélectionnée';

  @override
  String get gitUiRepositoryURLOrLocalGitSource =>
      'URL du dépôt ou source Git locale';

  @override
  String get gitUiHttpsSSHOrLocalPath => 'HTTPS, SSH ou chemin local';

  @override
  String get gitUiFolderToInitialize => 'Dossier à initialiser';

  @override
  String get gitUiFinalCloneDestination => 'Destination finale du clone';

  @override
  String get gitUiChoose => 'Choisissez...';

  @override
  String get gitUiCreatesGitMetadataOnlyExistingFilesAreNotStagedOr =>
      'Création de métadonnées Git uniquement. Les fichiers existants ne sont ni mis en scène ni engagés.';

  @override
  String get gitUiTheFinalDestinationMustBeAbsentOrEmptyExistingUser =>
      'La destination finale doit être absente ou vide. Les données existantes ne sont jamais écrasées.';

  @override
  String get gitUiInitialBranchBlankUsesEffectiveGitPolicy =>
      'Branche initiale · blanc utilise une politique Git efficace';

  @override
  String get gitUiSelectedBranchOptional =>
      'Branche sélectionnée · optionnelle';

  @override
  String get gitUiExplicitlyInitializeUpdateSubmodulesRecursively =>
      'Initialiser/mettre à jour explicitement les sous-modules de façon récursive';

  @override
  String get gitUiPreparingGitOperation => 'Préparation de l\'opération Git...';

  @override
  String get gitUiThisAttemptCreated => 'Cette tentative créée';

  @override
  String get gitUiTheDestinationExistedBeforeThisAttempt =>
      'La destination existait avant cette tentative:';

  @override
  String get gitUiTheDirectoryRemainsForInspectionReviewItBeforeAnotherClone =>
      'L\'annuaire reste à inspecter, et l\'examiner avant une autre tentative de clone.';

  @override
  String get gitUiNoDestinationDirectoryRemains =>
      'Aucun répertoire de destination ne reste.';

  @override
  String get gitUiCancelProcess => 'Annuler le processus';

  @override
  String get gitUiInitialize => 'Initialiser';

  @override
  String get gitUiClone => 'Cloner';

  @override
  String get gitUiChooseNewBase => 'Choisir la nouvelle base';

  @override
  String get gitUiChooseUpstreamBoundary => 'Choisir la limite amont';

  @override
  String get gitUiNewBase => 'Nouvelle base';

  @override
  String get gitUiUpstreamBoundaryExcluded => 'Limite amont · exclue';

  @override
  String get gitUiSameAsUpstreamBoundary => 'Identique à la limite amont';

  @override
  String get gitUiChooseBranchTagOrCommit =>
      'Choisir une branche, une étiquette ou un commit…';

  @override
  String get gitUiUseUpstreamAsNewBase =>
      'Utiliser en amont comme nouvelle base';

  @override
  String get gitUiChooseAValidBranchTagOrCommitFromLog =>
      'Choisissez une branche, une balise ou un commit valide dans Log.';

  @override
  String get gitUiTheFirstRetainedCommitInABranchBlockCannotSquash =>
      'Le premier commit conservé d’un bloc de branche ne peut pas être regroupé par squash ou fixup : aucun commit cible ne le précède.';

  @override
  String gitUiBranchBlockArg0(String arg0) {
    return 'Bloc de branche $arg0\n';
  }

  @override
  String get gitUiRewordWillRequestANewMessage =>
      '[Reword demandera un nouveau message]\n';

  @override
  String get gitUiPlannedCommitMessages => 'Messages de validation prévus';

  @override
  String
  get gitUiOriginalCombinedMessagePreviewGitRequestsTheFinalRewordSquash =>
      'Prévisualisation du message original/combiné · Git demande le reword/squash final des messages';

  @override
  String gitUiResultArg0Arg1(String arg0, String arg1) {
    return 'Résultat $arg0 $arg1';
  }

  @override
  String gitUiCurrentBranchBranch(String branch) {
    return 'Branche actuelle: $branch';
  }

  @override
  String get gitUiDetachedHEAD2 => 'HEAD détachée';

  @override
  String
  get gitUiRebaseRewritesCommitIdentitiesRemoteTrackingInformationCannotProveHistory =>
      'Le rebase réécrit l’identité des commits. Le suivi distant ne prouve pas que l’historique n’a jamais été publié.';

  @override
  String get gitUiIncludeRootCommits => 'Inclure les commits racines';

  @override
  String get gitUiMergeCommits => 'Fusionner les commits';

  @override
  String get gitUiFlattenHistory => 'Linéariser l’historique';

  @override
  String get gitUiPreserveBranchStructure =>
      'Conserver la structure des branches';

  @override
  String get gitUiAutosquash => 'Regroupement automatique';

  @override
  String get gitUiPrepareGitPlan => 'Préparer le plan Git';

  @override
  String gitUiCommitsToReplayCount(String count) {
    return 'Commits à réappliquer : $count';
  }

  @override
  String get gitUiIncludesAllRootCommitsReachableFromThisBranch =>
      'Comprend tous les commits root accessibles depuis cette branche.';

  @override
  String gitUiCommitsAfterBoundaryWillBeReplayedOntoBaseTheBoundary(
    String boundary,
    String base,
  ) {
    return 'Les commits après $boundary seront réappliqués sur $base ; le commit limite lui-même est exclu.';
  }

  @override
  String get gitUiRoot => 'Racine';

  @override
  String get gitUiGitBranchLabelResetMergeStructure =>
      'Branche/étiquette/reset/structure de la fusion Git';

  @override
  String get gitUiChooseAnExplicitOldBoundaryOrRootModeThenPrepare =>
      'Choisissez une ancienne limite ou un mode racine explicite, puis préparez le plan.';

  @override
  String get gitUiMoveUp => 'Monter';

  @override
  String get gitUiMoveDown => 'Descendre';

  @override
  String get gitUiResetPlan => 'Réinitialiser le plan';

  @override
  String gitUiBranchBlockArg02(String arg0) {
    return ' · bloc de branche $arg0';
  }

  @override
  String get gitUiSelectACommitForDetailsAndChangedFiles =>
      'Sélectionnez un commit pour les détails et les fichiers modifiés';

  @override
  String get gitUiPreviewCombinedCommitMessages =>
      'Prévisualiser les messages de commit combinés...';

  @override
  String get gitUiAltMovesTheSelectedCommitUnrelatedBranchReferencesWillNot =>
      'Alt+↑/↓ déplace le commit sélectionné. Les références de branche non liées ne seront pas mises à jour automatiquement.';

  @override
  String get gitUiCancelPlan => 'Annuler le plan';

  @override
  String get gitUiStartReviewedRebase => 'Démarrer le rebase vérifié ?';

  @override
  String gitUiRewriteArg0PlannedCommitsOnArg1DroppedCommitsRemainVisibly(
    String arg0,
    String arg1,
  ) {
    return 'Réécrire les commits prévus $arg0 sur $arg1. Les commits supprimés restent visiblement marqués dans ce plan jusqu\'à ce que vous commenciez.';
  }

  @override
  String get gitUiStartRebase => 'Démarrer le rebase';

  @override
  String get gitUiNoContinuingGitOperation => 'Pas d\'opération continue Git';

  @override
  String get gitUiStoppedForEditingAmend =>
      ' · Arrêt de l\'édition/modification';

  @override
  String get gitUiTheseAreUnmergedIndexEntriesPossiblyFromAStashApplication =>
      'Ce sont des entrées d\'index non fusionnées, peut-être à partir d\'une application de cachette. Git n\'a pas de commande de cachette continue ou d\'avorter.';

  @override
  String get gitUiEditTheWorkingFilesStageAndAmendTheCurrentCommit =>
      'Modifiez les fichiers de travail, étapez et modifiez le commit courant, puis continuez cette rebase.';

  @override
  String gitUiArg0Arg1UnmergedStagesArg2(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return '$arg0$arg1 · étapes d’index non fusionnées $arg2';
  }

  @override
  String get gitUiTheIndexHasNoUnresolvedEntries =>
      'L\'indice n\'a pas d\'entrées non résolues.';

  @override
  String get gitUiKeepTheCurrentCommitAsAnEmptyCommit =>
      'Conserver le commit courant comme un commit vide';

  @override
  String get gitUiTheRealIndexHasNoStagedChangesCreateAnExplicit =>
      'L\'index réel n\'a pas de changement par étape. Créez un commit explicite vide, puis continuez le séquenceur s\'il reste actif.';

  @override
  String get gitUiKeepEmptyCommit => 'Garder le commit vide...';

  @override
  String get gitUiGitWillTryToReturnToTheOperationSStarting =>
      'Git tentera de revenir au point de départ de l’opération. La récupération des contenus préexistants non indexés, non suivis ou non enregistrés n’est pas garantie.';

  @override
  String get gitUiSkipTheCurrentCommitAndContinueWithTheNextPlanned =>
      'Sautez le commit actuel et continuez avec le prochain commit prévu.';

  @override
  String
  get gitUiForgetThisOperationSBookkeepingWhileRetainingTheCurrentFiles =>
      'Oubliez cette opération de tenue de livres tout en conservant les fichiers et index actuels.';

  @override
  String gitUiContinueArg0(String arg0) {
    return 'Continuer $arg0';
  }

  @override
  String get gitUiReloadConflictVersions =>
      'Recharger les versions de conflits ?';

  @override
  String get gitUiReplaceTheUnsavedResultDraftWithTheCurrentWorkingFile =>
      'Remplacer le brouillon de résultat non enregistré par le fichier de travail actuel. Le contenu de travail sauvegardé est conservé.';

  @override
  String get gitUiLoadingConflictVersions =>
      'Chargement des versions de conflit...';

  @override
  String get gitUiLoadingConflict => 'Chargement du conflit';

  @override
  String get gitUiBaseLeft => 'Base → gauche';

  @override
  String get gitUiBaseRight => 'Base → droite';

  @override
  String get gitUiNoBaseEntryForThisConflict =>
      'Pas d\'entrée de base pour ce conflit';

  @override
  String get gitUiAcceptEntireLeftFile =>
      'Accepter le fichier de gauche entier...';

  @override
  String get gitUiAcceptEntireRightFile =>
      'Accepter tout le fichier de droite…';

  @override
  String get gitUiPreviousConflictRegion => 'Ancienne région de conflit';

  @override
  String get gitUiNextConflictRegion => 'Prochaine région de conflit';

  @override
  String get gitUiManualResolution => 'Résolution manuelle';

  @override
  String gitUiRegionArg0Arg1Arg2Reviewed(
    String arg0,
    String arg1,
    String arg2,
  ) {
    return 'Région $arg0/$arg1 · $arg2 examiné';
  }

  @override
  String
  get gitUiSourceAlignmentExceededTheTextComparisonLimitSourcePanesRemain =>
      'L\'alignement de la source a dépassé la limite de comparaison du texte; les panneaux de source restent disponibles pour examen manuel.';

  @override
  String get gitUiAcceptLeftRegion => 'Accepter la région de gauche';

  @override
  String get gitUiAcceptRightRegion => 'Accepter la bonne région';

  @override
  String get gitUiKeepManualResultForRegion =>
      'Garder le résultat manuel pour la région';

  @override
  String get gitUiApplyGitSNonConflictingChanges =>
      'Appliquez les changements non conflictuels de Git?';

  @override
  String get gitUiReplaceTheCurrentResultDraftWithGitSMergePreview =>
      'Remplacer le brouillon de résultat actuel par l\'aperçu de fusion de Git. Ceci rejette les modifications de résultat manuel non enregistrées; le fichier de travail est inchangé jusqu\'à Enregistrer.';

  @override
  String get gitUiUseMergePreview => 'Utiliser l\'aperçu de fusion';

  @override
  String get gitUiApplyNonConflictingChanges =>
      'Appliquer des changements non conflictuels...';

  @override
  String get gitUiLeftSource => 'Source gauche';

  @override
  String get gitUiResult => 'Résultat';

  @override
  String get gitUiRightSource => 'Source droite';

  @override
  String get gitUiStage2 => 'Étape 2';

  @override
  String get gitUiStage3 => 'Étape 3';

  @override
  String
  get gitUiConflictVersionsAreUnavailableRefreshToReviewTheirCurrentState =>
      'Les versions de conflit ne sont pas disponibles. Rafraîchir pour revoir leur état actuel.';

  @override
  String get gitUiResultSavedToDiskTheIndexStillDeterminesWhetherThis =>
      'Résultat enregistré sur disque. L\'index détermine toujours si ce fichier est résolu.';

  @override
  String get gitUiSaveResultDraft => 'Enregistrer le brouillon du résultat';

  @override
  String get gitUiApplyResultAndStageResolution =>
      'Appliquer le résultat et indexer la résolution';

  @override
  String get gitUiResultEditableUTF8WorkingContent =>
      'Résultat · contenu de travail modifiable UTF-8';

  @override
  String get gitUiEditableConflictResult => 'Résultat du conflit modifiable';

  @override
  String gitUiLeftArg0Arg1RightArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return 'Gauche : $arg0 · $arg1\nDroite : $arg2 · $arg3';
  }

  @override
  String get gitUiChooseContentDeletionOrASubmoduleCommitExplicitlyNoBinary =>
      'Choisissez le contenu, la suppression ou un commit sous-module explicitement. Aucune donnée binaire n\'est décodée comme texte modifiable.';

  @override
  String get gitUiUseEntireLeftContent => 'Utiliser tout le contenu gauche...';

  @override
  String get gitUiUseEntireRightContent =>
      'Utiliser tout le contenu de droite…';

  @override
  String get gitUiDeleteThisPath => 'Supprimer ce chemin...';

  @override
  String get gitUiResolvedSubmoduleCommit =>
      'Confirmation du sous-module résolu';

  @override
  String get gitUiStageThisExactGitlinkInTheParentThisDoesNot =>
      'Étapez ce lien git exact dans le parent. Ceci ne vérifie pas ou ne commit pas le sous-module.';

  @override
  String get gitUiSetResolvedGitlink => 'Régler gitlink résolu...';

  @override
  String gitUiBaseStageArg0(String arg0) {
    return 'Base → stade $arg0';
  }

  @override
  String get gitUiTheResultWasEditedKeepTheManualResultOrSelect =>
      'Le résultat a été modifié. Gardez le résultat manuel ou sélectionnez une autre région inchangée.';

  @override
  String gitUiApplyArg0Resolution(String arg0) {
    return 'Appliquer la résolution « $arg0 » ?';
  }

  @override
  String get gitUiStageTheChosenGitlinkCommitInTheParentTheSubmodule =>
      'Mettre en scène le commit gitlink choisi dans le parent. La commande sous-module et ses fichiers ne sont pas remplacés.';

  @override
  String gitUiReplacesTheEntireWorkingPathArg0AndStagesTheDecision(
    String arg0,
  ) {
    return 'Remplace l\'ensemble du chemin de travail $arg0 et met en place la décision. Le contenu de travail actuel et tout projet de résultat non enregistré seront supprimés.';
  }

  @override
  String get gitUiApplyEntireFileDecision =>
      'Appliquer la décision du dossier entier';

  @override
  String get gitUiStageThisConflictResolution =>
      'Mettre en place cette résolution de conflit ?';

  @override
  String gitUiUseTheEntireEditedResultAsArg0GitRecordsThe(
    String arg0,
    String arg1,
  ) {
    return 'Utilisez l\'intégralité du résultat édité sous la forme de $arg0. Git enregistre le chemin résolu lorsqu\'il est mis en scène. Examinez tout le contenu prévu d\'abord.$arg1';
  }

  @override
  String get gitUiApplyAndStage => 'Appliquer et indexer';

  @override
  String get gitUiReviewResultTextFormatChanges =>
      'Examiner les changements de format de texte des résultats';

  @override
  String get gitUiSaveReviewedResult => 'Enregistrer le résultat examiné';

  @override
  String
  get gitUiNativeGitTableAccessibilityIsUnavailableRetryAfterReconnectingThe =>
      'L\'accessibilité à la table Git native n\'est pas disponible. Réessayez après avoir reconnecté l\'application.';

  @override
  String get gitUiSans => 'Sans';

  @override
  String get gitUiSelect => 'Sélectionner';

  @override
  String get gitUiContextMenu => 'Menu contextuel';

  @override
  String get gitUiCopyText => 'Copier le texte';

  @override
  String get gitUiLoadingRow => 'Chargement de la ligne';

  @override
  String get gitUiRetry => 'Réessayer';

  @override
  String get gitUiGitMessage => 'Message Git';

  @override
  String get gitUiCancelPrompt => 'Annuler l\'invite';

  @override
  String get gitUiUseMessageAndContinue => 'Utiliser le message et continuer';

  @override
  String get gitUiRespondPrivately => 'Répondre en privé';

  @override
  String gitUiViewPreferencesCouldNotBeSavedArg0(String arg0) {
    return 'Les préférences de la vue ne peuvent pas être sauvegardées : $arg0';
  }

  @override
  String gitUiCommitDraftStorageArg0(String arg0) {
    return 'Consigner le stockage provisoire: $arg0';
  }

  @override
  String gitUiViewPreferencesCouldNotBeReadArg0(String arg0) {
    return 'Les préférences de vue ne peuvent pas être lues: $arg0';
  }

  @override
  String gitUiCommitDraftWasRetainedInMemoryButCouldNotBe(String arg0) {
    return 'Le brouillon de commit a été conservé en mémoire mais n\'a pas pu être enregistré : $arg0';
  }

  @override
  String get gitUiTheReviewedRepositoryIsReadOnlyForThisOperationHistory =>
      'Le dépôt examiné est en lecture seule pour cette opération. L\'historique et l\'inspection du contenu restent disponibles.';

  @override
  String gitUiGitReturnedArg0TheApplicationCouldNotRefreshItsDocuments(
    String arg0,
    String arg1,
  ) {
    return 'Git a renvoyé $arg0. L\'application n\'a pas pu rafraîchir ses documents : $arg1';
  }

  @override
  String get gitUiSelectCommitInLog => 'Choisir un commit dans l’historique…';

  @override
  String get gitUiCurrentBranch => 'Branche actuelle';

  @override
  String get gitUiNoMatchingBranchesOrTagsSelectACommitInLog =>
      'Pas de branches ou de balises correspondantes. Sélectionnez un commit dans Log.';

  @override
  String get gitUiBranches => 'Branches';

  @override
  String get gitUiPushCommits => 'Pousser les commits';

  @override
  String gitUiPullIntoArg0(String arg0) {
    return 'Tirer dans $arg0';
  }

  @override
  String gitUiResolveArg0(String arg0) {
    return 'Résoudre $arg0';
  }

  @override
  String get gitUiCurrentOperation => 'Opération actuelle';

  @override
  String get gitUiRebaseCommits => 'Rebaser les commits';

  @override
  String get gitUiFetch2 => 'Récupérer…';

  @override
  String get gitUiPull => 'Tirer…';

  @override
  String get gitUiPush2 => 'Pousser…';

  @override
  String get gitUiBranches2 => 'Branches…';

  @override
  String get gitUiManageRemotes => 'Gérer les dépôts distants…';

  @override
  String gitUiMergeIntoArg0(String arg0) {
    return 'Fusionner dans $arg0...';
  }

  @override
  String get gitUiRebase2 => 'Rebaser…';

  @override
  String get gitUiConflictsAndCurrentOperation =>
      'Conflits et fonctionnement actuel...';

  @override
  String get gitUiStashes2 => 'Remisages…';

  @override
  String get gitUiWorktrees => 'Arbres de travail…';

  @override
  String get gitUiSubmodules => 'Sous-modules…';

  @override
  String get gitUiReflogAndRecovery => 'Reflog et récupération…';

  @override
  String get gitUiCloneRepository => 'Cloner un dépôt…';

  @override
  String get gitUiRevokeRepositoryTrust =>
      'Révoquer la confiance dans le dépôt';

  @override
  String get gitUiWaitingForRepositoryStatus =>
      'En attente de l\'état du dépôt';

  @override
  String get gitUiRepositoryStatusUnavailableRefresh =>
      'État du dépôt non disponible; mise à jour';

  @override
  String get gitUiManageRemotes2 => 'Gérer les dépôts distants';

  @override
  String gitUiMergeIntoArg02(String arg0) {
    return 'Fusionner dans $arg0';
  }

  @override
  String get gitUiWorktrees2 => 'Arbres de travail';

  @override
  String get gitUiSubmodules2 => 'Sous-modules';

  @override
  String get gitUiReflogAndRecovery2 => 'Reflog et récupération';

  @override
  String gitUiCloneRepositoryArg0(String arg0) {
    return 'Dépôt de clone · $arg0';
  }

  @override
  String get gitUiApply => 'Appliquer';

  @override
  String get gitUiResizeGitPanes => 'Redimensionner les vitres Git';

  @override
  String gitUiArg0Percent(String arg0) {
    return '$arg0 pour cent';
  }

  @override
  String gitUiExitStatusStatus(String status) {
    return 'État de sortie : $status';
  }

  @override
  String get gitUiRepositoryChangedRefreshAndReviewBeforeTryingAgain =>
      'Le dépôt a changé. Rafraîchir et revoir avant d\'essayer à nouveau.';

  @override
  String get gitUiAnotherOperationHoldsTheRepositoryOrIndexLockWaitThen =>
      'Une autre opération tient le dépôt ou le verrou d\'index. Attendez, puis rafraîchissez.';

  @override
  String get gitUiRepositoryTrustIsRequiredForThisOperation =>
      'Une fiducie de dépôt est requise pour cette opération.';

  @override
  String get gitUiTheGitServiceDisconnectedReconnectAndReconcileTheRepository =>
      'Le service Git déconnecté. Reconnectez et réconciliez le dépôt.';

  @override
  String
  get gitUiTheInstalledGitExecutableCannotSupportThisOperationReviewIts =>
      'L\'exécutable Git installé ne peut pas supporter cette opération. Examinez ses exigences d\'exécution ci-dessous.';

  @override
  String get gitUiThisRepositoryIsReadOnlyForTheRequestedOperationReview =>
      'Ce dépôt est en lecture seule pour l\'opération demandée. L\'examen et l\'historique restent disponibles.';

  @override
  String
  get gitUiTheOperationNeedsReconciliationReviewTheResultingRepositoryOrRemote =>
      'L\'opération a besoin de rapprochement. Examiner le dépôt ou l\'état distant résultant avant de le répéter.';

  @override
  String get gitUiGitAuthenticationFailedReviewTheCredentialHelperOrUnlockThe =>
      'L\'authentification Git a échoué. Passez en revue l\'aide de la signature ou déverrouillez le keyring configuré.';

  @override
  String get gitUiSshHostVerificationFailedReviewTheHostIdentityThroughYour =>
      'La vérification de l\'hôte SSH a échoué. Passez en revue l\'identité de l\'hôte à travers vos outils SSH configurés.';

  @override
  String get gitUiCommitSigningFailedOrWasCancelledReviewTheSigningKey =>
      'La signature de l\'engagement a échoué ou a été annulée. Passez en revue la clé de signature, l\'agent et l\'outil de signature configuré.';

  @override
  String get gitUiSetARepositoryAuthorNameAndEmailThenReturnTo =>
      'Définissez un nom d\'auteur du dépôt et un courriel, puis retournez à l\'ébauche du message conservé.';

  @override
  String get gitUiGitRejectedTheReviewedUpdateRefreshAndReviewTheActual =>
      'Git a rejeté la mise à jour révisée. Rafraîchir et examiner la destination réelle avant d\'essayer à nouveau.';

  @override
  String get gitUiWorkingOrStagedChangesPreventThisOperationReviewCommitOr =>
      'Les modifications en cours ou en cours d\'exécution empêchent cette opération.';

  @override
  String get gitUiARequiredGitObjectIsUnavailableReviewShallowOrPartial =>
      'Un objet Git requis n\'est pas disponible. Examiner les limites peu profondes ou partielles des dépôts et récupérer explicitement si nécessaire.';

  @override
  String gitUiGitOperationFailedArg0(String arg0) {
    return 'L\'opération Git a échoué : $arg0';
  }

  @override
  String get gitUiDiagnostics => 'Diagnostics';

  @override
  String get gitUiAuthorizeGitInspection => 'Autoriser l\'inspection Git...';

  @override
  String get gitUiCopyDiagnostics => 'Copier les diagnostics';

  @override
  String get gitUiActions => 'Actions';

  @override
  String gitUiBranchAtArg0(String arg0) {
    return 'Branche à $arg0';
  }

  @override
  String get gitUiCreatesALocalBranchWithoutCheckingItOut =>
      'Crée une branche locale sans la vérifier.';

  @override
  String gitUiTagArg0(String arg0) {
    return 'Étiquette $arg0';
  }

  @override
  String gitUiReadOnlySnapshotArg0(String arg0) {
    return 'Snapshot en lecture seule · $arg0';
  }

  @override
  String get gitUiCherryPickCommits => 'Appliquer les commits par cherry-pick';

  @override
  String get gitUiRevertCommits => 'Réinitialiser les commits';

  @override
  String get gitUiCompareToFullRevisionID =>
      'Comparer à l\'ID de révision complète';

  @override
  String gitUiTreeComparisonDirectionArg0TheRevisionEnteredHere(String arg0) {
    return 'Direction de comparaison des arbres : $arg0 → la révision est entrée ici.';
  }

  @override
  String get gitUiEnterAFullValidObjectID =>
      'Saisissez un identifiant d\'objet valide complet.';

  @override
  String gitUiArg0Arg1TreeComparison(String arg0, String arg1) {
    return '$arg0 → $arg1 · comparaison d\'arbres';
  }

  @override
  String gitUiResetArg0ToArg1(String arg0, String arg1) {
    return 'Réinitialiser $arg0 à $arg1';
  }

  @override
  String
  get gitUiMovesHEADCurrentBranchReflogDoesNotRecoverArbitraryUntracked =>
      'Déplace HEAD/la branche actuelle. Le reflog ne restaure pas n’importe quel contenu non suivi ou non enregistré.';

  @override
  String get gitUiMoveHEADKeepIndexAndWorkingFiles =>
      'Déplacer HEAD ; conserver l’index et les fichiers de travail.';

  @override
  String get gitUiMoveHEADAndReplaceIndexKeepWorkingFiles =>
      'Déplacer HEAD et remplacer l’index ; conserver les fichiers de travail.';

  @override
  String
  get gitUiReplaceHEADIndexAndTrackedWorkingFilesMayOverwriteObstructing =>
      'Remplacer HEAD, l’index et les fichiers suivis ; les fichiers non suivis qui gênent peuvent être écrasés.';

  @override
  String get gitUiReplaceHEADIndexAndEligibleFilesRefuseIfLocalChanges =>
      'Remplacer HEAD, l’index et les fichiers admissibles ; refuser si des modifications locales risquent d’être perdues.';

  @override
  String gitUiResetWithArg0(String arg0) {
    return 'Réinitialiser avec $arg0 ?';
  }

  @override
  String gitUiArg0Arg1ReviewTheSelectedModeSEffectsBeforeApplying(
    String arg0,
    String arg1,
  ) {
    return '$arg0 → $arg1 Examinez les effets du mode sélectionné avant de les appliquer.';
  }

  @override
  String gitUiResetArg0(String arg0) {
    return 'Réinitialiser $arg0';
  }

  @override
  String gitUiTargetArg0(String arg0) {
    return 'Objectif $arg0';
  }

  @override
  String get gitUiTagName => 'Nom de l’étiquette';

  @override
  String get gitUiAnnotatedTag => 'Étiquette annotée';

  @override
  String get gitUiCryptographicSigning => 'Signature cryptographique';

  @override
  String get gitUiConfiguredPolicy => 'Politique configurée';

  @override
  String get gitUiSignThisTag => 'Signez cette balise';

  @override
  String get gitUiDoNotSign => 'Ne signez pas';

  @override
  String get gitUiTagMessage => 'Étiquette du message';

  @override
  String get gitUiCreatesTheTagLocallyPublishSelectedTagsExplicitlyInPush =>
      'Crée localement la balise. Publie explicitement les balises sélectionnées dans la revue Push.';

  @override
  String gitUiCompleteTreesArg0Arg1(String arg0, String arg1) {
    return 'Arbres complets: $arg0 → $arg1';
  }

  @override
  String get gitUiNextChangedFilePage => 'Page suivante du fichier modifié';

  @override
  String get gitUiReadOnlyRepositorySnapshotOpeningAFileNeverChecksOut =>
      'Aperçu du dépôt en lecture seule. L\'ouverture d\'un fichier ne vérifie jamais cette révision.';

  @override
  String get gitUiOpenReadOnlyVersion => 'Ouvrir la version en lecture seule';

  @override
  String get gitUiRestoreThisPathWaitingForRepositoryStatus =>
      'Restaurer ce chemin... · En attente du statut du dépôt';

  @override
  String get gitUiRestoreThisPath => 'Restaurer ce chemin...';

  @override
  String gitUiHistoryArg0(String arg0) {
    return 'Historique · $arg0';
  }

  @override
  String gitUiRestoreArg0(String arg0) {
    return 'Restaurer $arg0?';
  }

  @override
  String gitUiReplaceThisWorkingPathWithRevisionArg0ExistingStagedContent(
    String arg0,
  ) {
    return 'Remplacer ce chemin de travail par la révision $arg0. Le contenu par étapes existant est conservé.';
  }

  @override
  String get gitUiRestoreWorkingFile => 'Restaurer le fichier de travail';

  @override
  String gitUiFileHistoryFollowsRenamesArg0(String arg0) {
    return 'L\'historique des fichiers suit les renoms · $arg0';
  }

  @override
  String get gitUiBlameCommittedContent => 'Annotations · contenu validé';

  @override
  String get gitUiBlame => 'Annotations…';

  @override
  String gitUiArg0WorkingTree(String arg0) {
    return '$arg0 → Arbre de travail';
  }

  @override
  String get gitUiOpenReadOnlyHistoricalFile =>
      'Ouvrir le fichier historique en lecture seule';

  @override
  String get gitUiCompareToCurrentFile => 'Comparer au fichier actuel';

  @override
  String get gitUiCompareToParent => 'Comparer avec les parents...';

  @override
  String gitUiCommittedArg0UnsavedEditorContentIsNotPartOfThese(String arg0) {
    return '$arg0 · contenu de l\'éditeur non enregistré ne fait pas partie de ces annotations';
  }

  @override
  String gitUiHistoryFromArg0(String arg0) {
    return 'Historique de $arg0';
  }

  @override
  String get gitUiBoundary => ' · limite';

  @override
  String gitUiArg0Arg1OriginalLineArg2Arg3(
    String arg0,
    String arg1,
    String arg2,
    String arg3,
  ) {
    return '$arg0  $arg1\nLigne d’origine $arg2$arg3';
  }

  @override
  String get gitUiPreviousLines => 'Lignes précédentes';

  @override
  String get gitUiNextLines => 'Lignes suivantes';

  @override
  String gitUiExplicitApplicationOrderDestinationArg0(String arg0) {
    return 'Commande d\'application explicite · destination $arg0';
  }

  @override
  String get gitUiAddFullCommitObjectID =>
      'Ajouter l\'ID de l\'objet de commit complet';

  @override
  String get gitUiAddReviewedCommit => 'Ajouter le commit révisé...';

  @override
  String get gitUiMoveEarlier => 'Déplacez-vous plus tôt';

  @override
  String get gitUiMoveLater => 'Déplacer plus tard';

  @override
  String get gitUiRemoveFromReviewedSequence => 'Supprimer de l\'ordre examiné';

  @override
  String get gitUiApplyChangesWithoutCreatingCommits =>
      'Appliquer les modifications sans créer de commits';

  @override
  String get gitUiUseThisExplicitMainlineParentForMergeCommits =>
      'Utilisez ce parent de ligne principale explicite pour les commits de fusion';

  @override
  String get gitUiEmptyOrAlreadyAppliedCommitsMayStopGitForAn =>
      'Les commits vides ou déjà appliqués peuvent arrêter Git pour une décision explicite de saut ou de continuation.';

  @override
  String get gitUiRevertInReviewedOrder => 'Rétrospecter dans l\'ordre examiné';

  @override
  String get gitUiCherryPickInReviewedOrder =>
      'Cherry-pick dans l\'ordre examiné';

  @override
  String get gitUiReturnToFiles => 'Retourner aux fichiers';

  @override
  String get gitUiGit => 'Git';

  @override
  String get gitUiCommit => 'Valider';

  @override
  String get gitUiBackToCommit => 'Retour à Commit';

  @override
  String get gitUiSelectAChangeToReview =>
      'Sélectionnez un changement à réviser';

  @override
  String get gitUiLoadingBranch => 'Chargement de la branche...';

  @override
  String get gitUiBranchUnavailable => 'Branche non disponible';

  @override
  String get gitUiUnbornHEAD => 'HEAD sans commit';

  @override
  String gitUiDetachedHEADRevision(String revision) {
    return 'HEAD détachée · $revision';
  }

  @override
  String get gitUiContinueAction => 'Continuer';

  @override
  String get gitUiPick => 'Garder';

  @override
  String get gitUiReword => 'Reformuler';

  @override
  String get gitUiEdit => 'Modifier';

  @override
  String get gitUiSquash => 'Regrouper';

  @override
  String get gitUiFixup => 'Fusionner sans message';

  @override
  String get gitUiDrop => 'Exclure';

  @override
  String get gitUiAbort => 'Abandonner';

  @override
  String get gitUiSkip => 'Passer';

  @override
  String get gitUiQuit => 'Quitter l\'opération';

  @override
  String get gitUiSoft => 'Souple';

  @override
  String get gitUiMixed => 'Mixte';

  @override
  String get gitUiHard => 'Dur';

  @override
  String get gitUiKeep => 'Préserver';

  @override
  String get gitUiCreate => 'Créer';

  @override
  String get gitUiApplyStash => 'Appliquer le remisage';

  @override
  String get gitUiPopStash => 'Appliquer puis retirer le remisage si réussi';

  @override
  String get gitUiDropStashAction => 'Supprimer le remisage';

  @override
  String get gitUiEditedResult => 'Résultat modifié';

  @override
  String get gitUiLeftContent => 'Contenu gauche';

  @override
  String get gitUiRightContent => 'Contenu approprié';

  @override
  String get gitUiDeletePath => 'Supprimer le chemin';

  @override
  String get gitUiSubmoduleCommit => 'Engagement de sous-module';

  @override
  String get gitUiPresentContent => 'Contenu disponible';

  @override
  String get gitUiAbsentContent => 'Sans objet';

  @override
  String get gitUiBinaryContent => 'Contenu binaire';

  @override
  String get gitUiTooLargeContent =>
      'Le contenu dépasse la limite d\'affichage';

  @override
  String get gitUiUnavailableContent => 'Contenu non disponible';

  @override
  String get gitUiGitlinkContent => 'Pointeur des sous-modules';

  @override
  String get gitUiSymlinkContent => 'Lien symbolique';

  @override
  String get gitUiNoOperation => 'Pas d\'opération';

  @override
  String get gitUiCherryPickOperation => 'Picorer';

  @override
  String get gitUiRevertOperation => 'Annuler par commit';

  @override
  String get gitUiApplyMailboxOperation => 'Appliquer les correctifs';

  @override
  String get gitUiSquashOperation => 'Fusion des courges';

  @override
  String get gitUiUnmergedOperation => 'Indice non fusionné';

  @override
  String get gitUiWaitingForPromptPhase => 'En attente de votre réponse';

  @override
  String get gitUiStoppedPhase => 'Arrêt de l \' examen';

  @override
  String get gitUiCompletedPhase => 'Terminé';

  @override
  String get gitUiFailedPhase => 'Échec';

  @override
  String get gitUiCancelledPhase => 'Annulé';

  @override
  String get gitUiUncertainPhase => 'Le résultat exige un rapprochement';

  @override
  String gitUiStageVersion(String stage) {
    return 'Étape de conflit $stage';
  }

  @override
  String get gitUiGitMergePreview => 'Aperçu de la fusion Git';

  @override
  String get gitUiNormalizedWorking => 'Arbre de travail · Git normalisé';

  @override
  String gitUiPercentValue(String value) {
    return '$value pour cent';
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
  String get gitUiUtf8Bom => 'UTF-8 avec marque d\'octet (BOM)';

  @override
  String get gitUiUtf8NoBom => 'UTF-8 sans marque d\'octet (BOM)';

  @override
  String get gitUiAddsBom =>
      'Cette modification ajoute une marque d\'octet UTF-8 (BOM) au début du fichier.';

  @override
  String get gitUiRemovesBom =>
      'Cette modification supprime la marque d\'octet UTF-8 (BOM) depuis le début du fichier.';

  @override
  String get gitUiNoLineTerminators => 'Pas de terminateurs de ligne';

  @override
  String gitUiLineEndings(String format) {
    return 'Fins de ligne $format';
  }

  @override
  String gitUiMixedLineEndings(String formats) {
    return 'Terminaisons de lignes mixtes ($formats)';
  }

  @override
  String gitUiNoFinalLf(String format) {
    return '$format · pas de LF final';
  }

  @override
  String gitUiLineEndingChange(String before, String after) {
    return 'Le format de fin de ligne passe de $before à $after. Le texte du presse-papiers peut utiliser différentes terminaisons de ligne à partir du fichier original.';
  }

  @override
  String get gitUiGitFailure => 'L\'opération Git a échoué.';

  @override
  String get gitUiAbortInline => 'Abandonner';

  @override
  String get gitUiSkipInline => 'Passer';

  @override
  String get gitUiQuitInline => 'arrêter';

  @override
  String get gitUiMergeInline => 'Fusionner';

  @override
  String get gitUiRebaseInline => 'Rebaser';

  @override
  String get gitUiCherryPickInline => 'Picorer';

  @override
  String get gitUiRevertInline => 'Annuler par commit';

  @override
  String get gitUiApplyMailboxInline => 'appliquerMailbox';

  @override
  String get gitUiSquashInline => 'Regrouper';

  @override
  String get gitUiUnmergedInline => 'non mergée';

  @override
  String get gitHostFetch => 'Récupérer';

  @override
  String get gitHostRefreshGitStatus => 'Rafraîchir l\'état Git';

  @override
  String get gitHostCommitStaged => 'S\'engager par étapes';

  @override
  String get gitHostGitBranches => 'Branches Git';

  @override
  String get gitHostReviewPush => 'Revoir la poussée';

  @override
  String get gitHostGit => 'Git';

  @override
  String get gitHostGitOperationsApplyToThisEntireRepositoryAndMay =>
      'Les opérations Git s\'appliquent à l\'ensemble de ce dépôt et peuvent exécuter ses crochets, filtres, justificatifs et outils de signature configurés.';

  @override
  String get gitHostContentUnavailable => 'Contenu non disponible';

  @override
  String get gitHostInitializeRepository => 'Initialiser le dépôt';

  @override
  String get gitHostCloneRepository => 'Cloner un dépôt';

  @override
  String get gitHostInitializeHere => 'Initialiser ici...';

  @override
  String get gitHostCloneRepository2 => 'Cloner un dépôt…';

  @override
  String get gitHostGitLog => 'Journal Git';

  @override
  String get gitUiAbsentPlaceholder => '(absent)';

  @override
  String get gitUiUnborn => 'à naître';

  @override
  String gitUiRebasedHistoryRevision(String revision) {
    return 'Historique rebasé · $revision';
  }

  @override
  String gitUiCurrentHistoryRevision(String revision) {
    return 'Historique actuel · $revision';
  }

  @override
  String gitUiReplayedCommitRevision(String revision) {
    return 'Commit réappliqué · $revision';
  }

  @override
  String gitUiIncomingContentRevision(String revision) {
    return 'Contenu entrant · $revision';
  }

  @override
  String get gitUiContentConflict => 'Conflit de contenu';

  @override
  String get gitUiSubmoduleConflict => 'Conflit de sous-modules';

  @override
  String get gitUiSymlinkConflict => 'Conflit entre liens symboliques';

  @override
  String get gitUiAddAddConflict => 'Ajouté des deux côtés';

  @override
  String get gitUiModifyDeleteConflict =>
      'Modifié/supprimé ou rebaptisé/supprimé';

  @override
  String gitUiConflictIdentity(String path, String kind) {
    return '$path · $kind';
  }

  @override
  String get gitUiDiscardUnsavedIndexDraft =>
      'Ignorer le brouillon d’index non enregistré ?';

  @override
  String get gitUiClosingTheIndexEditorDiscardsOnlyItsDraft =>
      'La fermeture de l’éditeur d’index ignore uniquement son brouillon. L’index et le fichier de travail restent inchangés.';

  @override
  String get gitUiDiscardIndexDraft => 'Ignorer le brouillon d’index';

  @override
  String get gitUiDiscardUnsavedConflictDraft =>
      'Abandonner le résultat de conflit non enregistré ?';

  @override
  String get gitUiClosingTheConflictEditorDiscardsOnlyItsDraft =>
      'Fermer l’éditeur de conflits abandonne uniquement le brouillon du résultat non enregistré. Le contenu de travail enregistré et l’index restent inchangés.';

  @override
  String get gitUiDiscardConflictDraft => 'Abandonner le brouillon de conflit';

  @override
  String get gitUiOpenCurrentFile => 'Ouvrir le fichier actuel';

  @override
  String get gitUiPreviousSearchMatch => 'Résultat précédent';

  @override
  String get gitUiNextSearchMatch => 'Résultat suivant';

  @override
  String gitUiSearchMatchPosition(String current, String count) {
    return 'Résultat $current sur $count';
  }

  @override
  String gitUiSearchResultsLimited(String count) {
    return 'Les $count premiers résultats sont affichés. Affinez la recherche pour en examiner davantage.';
  }

  @override
  String get gitUiRevealRevisionWithoutFilters =>
      'Afficher la révision sans filtres';

  @override
  String get gitUiRestoreHistoryFilters =>
      'Restaurer les filtres de l’historique';

  @override
  String get gitUiShowAllAffectedFiles =>
      'Afficher tous les fichiers concernés';

  @override
  String get gitUiGraphLanes => 'Couloirs du graphe';

  @override
  String gitUiRebaseArg0OntoArg1(String arg0, String arg1) {
    return 'Rebaser $arg0 sur $arg1';
  }

  @override
  String get gitUiChangedLine => 'Ligne modifiée';

  @override
  String get gitUiCopyHeadRegionIntoIndexDraft =>
      'Copier la région de HEAD dans le brouillon de l’index';

  @override
  String get gitUiCopyWorkingRegionIntoIndexDraft =>
      'Copier la région de travail dans le brouillon de l’index';

  @override
  String get gitUiUpdatingConflictRegions =>
      'Mise à jour des régions de conflit';

  @override
  String gitUiRemainingConflictMarkers(String count) {
    return 'Régions du résultat avec marqueurs de conflit : $count';
  }

  @override
  String get gitUiIgnoreLeftRegion => 'Ignorer la suggestion de gauche';

  @override
  String get gitUiIgnoreRightRegion => 'Ignorer la suggestion de droite';

  @override
  String get gitUiIndexAppliedNewerDraftPreserved =>
      'Le brouillon soumis a été écrit dans l’index. Le texte plus récent reste dans cet éditeur. Rechargez et examinez les versions actuelles avant de l’appliquer.';

  @override
  String get gitUiNewerConflictDraftRetained =>
      'Le résultat soumis a été enregistré. Votre brouillon de résultat plus récent n’est toujours pas enregistré.';

  @override
  String get gitUiNoFileHistoryForThisPathAndRevision =>
      'Aucun historique de fichier n’est disponible pour ce chemin et cette révision.';

  @override
  String get gitUiReviewSavedIndexAndKeepDraft =>
      'Examiner l’index enregistré et conserver le brouillon';

  @override
  String get gitUiIndexSourcesChangedSinceApply =>
      'L’index enregistré ou ses sources ont changé. Le brouillon le plus récent est conservé ; examinez ces changements séparément avant de l’appliquer.';

  @override
  String get gitUiReviewSavedMessage => 'Examiner le message enregistré';

  @override
  String get gitUiSavedMessage => 'Message enregistré';

  @override
  String get gitUiKeepThisMessage => 'Conserver ce message';

  @override
  String get gitUiUseSavedMessage => 'Utiliser le message enregistré';

  @override
  String get gitUiCommitDraftChangedInAnotherWindow =>
      'Ce message a été modifié dans une autre fenêtre. Examinez le message enregistré avant de le remplacer.';

  @override
  String get gitUiDiscardUnsavedCommitMessages =>
      'Abandonner les messages de commit non enregistrés ?';

  @override
  String get gitUiMessagesCouldNotBeSavedStayInThisWindow =>
      'Les messages qui n’ont pas pu être enregistrés sont toujours dans cette fenêtre. Les abandonner ne modifie pas les versions enregistrées.';

  @override
  String get gitUiDiscardCommitMessages => 'Abandonner les messages';

  @override
  String get gitUiRemoveFilter => 'Supprimer le filtre';

  @override
  String get gitUiNoCommitsYet => 'Aucun commit pour le moment';

  @override
  String get gitUiNativeMenuUnavailable =>
      'Le service de menus natifs est indisponible. Réessayez.';

  @override
  String get gitWorkspaceRootRequired =>
      'Ouvrez la racine de l’arbre de travail du dépôt pour utiliser Git dans cet espace de travail.';

  @override
  String gitLocalTrackingDescription(
    String upstream,
    String ahead,
    String behind,
  ) {
    return '$upstream · $ahead en avance, $behind en retard. Informations de suivi distant connues localement ; aucune vérification du serveur en direct.';
  }

  @override
  String get gitUiCommitter => 'Validateur';

  @override
  String get gitUiStageSelectedLines => 'Indexer les lignes sélectionnées';

  @override
  String get gitUiUnstageSelectedLines => 'Désindexer les lignes sélectionnées';

  @override
  String get gitUiEditIndexInThreeWayView =>
      'Modifier l’index en vue à trois volets…';

  @override
  String get gitUiViewCommitDetails => 'Afficher les détails du commit…';

  @override
  String get gitUiCopyCommitHash => 'Copier le hash du commit';

  @override
  String get gitUiCommitHash => 'Hash du commit';

  @override
  String get gitUiCommitReferences => 'Références';

  @override
  String get gitUiCopyCommitMessage => 'Copier le message du commit';

  @override
  String get gitUiSelectAnotherCommit => 'Sélectionner un commit';

  @override
  String get gitUiGitLog => 'Journal Git';

  @override
  String get gitUiOperationsRequireTrust =>
      'Les opérations Git nécessitent de faire confiance à cet espace de travail.';

  @override
  String get gitUiTrustWorkspace => 'Faire confiance à l’espace de travail';

  @override
  String get gitUiCloseOtherTabs => 'Fermer les autres onglets';

  @override
  String get gitUiCloseAllTabs => 'Fermer tous les onglets';

  @override
  String get gitUiFileUnchanged => 'Inchangé';

  @override
  String get gitUiFileAdded => 'Ajouté';

  @override
  String get gitUiFileModified => 'Modifié';

  @override
  String get gitUiFileDeleted => 'Supprimé';

  @override
  String get gitUiFileRenamed => 'Renommé';

  @override
  String get gitUiFileCopied => 'Copié';

  @override
  String get gitUiFileConflicted => 'En conflit';

  @override
  String get gitUiFileIgnored => 'Ignoré';

  @override
  String get gitUiFileTypeChanged => 'Type modifié';

  @override
  String gitUiFileStatusStaged(String status) {
    return '$status, dans l’index';
  }

  @override
  String gitUiFileStatusUnstaged(String status) {
    return '$status, hors index';
  }

  @override
  String gitUiFileStatusHistorical(String status) {
    return '$status dans ce commit';
  }

  @override
  String get gitUiSelectAnotherBranch => 'Sélectionner une branche';

  @override
  String get selectInstance => 'Sélectionner une instance';

  @override
  String get referenceScope => 'Portée';

  @override
  String get referenceNoActiveDocument => 'Aucun document actif';

  @override
  String get referenceNoResults => 'Aucune référence trouvée';

  @override
  String gitUiDirectoryChanges(
    String immediate,
    String descendant,
    String deleted,
  ) {
    return 'Modifications Git : $immediate directement dans ce dossier, $descendant dans les sous-dossiers ; $deleted suppressions. Consultez les chemins dans les modifications Git.';
  }

  @override
  String get gitUiHideSidebarPanel => 'Masquer le panneau latéral';

  @override
  String get gitUiShowSidebarPanel => 'Afficher le panneau latéral';

  @override
  String get audio => 'Enregistrement audio';

  @override
  String get audioRemotePermission => 'Autoriser l’audio distant ?';

  @override
  String get audioAllowForDocument => 'Autoriser dans ce document';

  @override
  String get audioRetry => 'Réessayer la lecture';

  @override
  String get audioPause => 'Mettre en pause';

  @override
  String get audioPlay => 'Lire';

  @override
  String get audioPlaybackFailure =>
      'Impossible de lire l’audio. Vérifiez le fichier, la connexion ou le codec, puis réessayez.';

  @override
  String get audioPosition => 'Position de lecture';

  @override
  String get audioUnmute => 'Rétablir le son';

  @override
  String get audioMute => 'Couper le son';

  @override
  String get audioVolume => 'Volume sonore';

  @override
  String get audioPlaybackRate => 'Vitesse de lecture';

  @override
  String get audioLoop => 'Répéter';

  @override
  String get insertAudio => 'Insérer un élément audio';

  @override
  String get audioFile => 'Choisir un fichier audio';

  @override
  String get audioUrl => 'URL audio HTTPS';

  @override
  String get audioStaleTarget =>
      'Le document d’origine a changé. L’audio n’a pas été inséré.';

  @override
  String get audioMarkup => 'Balisage HTML audio';

  @override
  String get speech => 'Synthèse vocale';

  @override
  String get readAloud => 'Lire à voix haute';

  @override
  String get speechProvider => 'Fournisseur de synthèse vocale';

  @override
  String get speechSystem => 'Voix du système';

  @override
  String get speechModel => 'Modèle vocal';

  @override
  String get speechVoice => 'Voix';

  @override
  String get speechLanguage => 'Langue de synthèse';

  @override
  String get speechSpeed => 'Vitesse de synthèse';

  @override
  String get speechPitch => 'Hauteur de la voix';

  @override
  String get speechRefresh => 'Rechercher les moteurs et les voix';

  @override
  String get speechCredentialStoreUnavailable =>
      'BusyMark n’a pas pu accéder au service sécurisé de gestion des identifiants.';

  @override
  String get speechCredentialKeyInvalid =>
      'Saisissez une clé API de synthèse vocale valide.';

  @override
  String get speechCredentialKeyRequired =>
      'Enregistrez une clé API valide du fournisseur dans les paramètres de synthèse vocale avant de demander une synthèse.';

  @override
  String get speechScope => 'Portée de la lecture';

  @override
  String get speechSelection => 'Sélection';

  @override
  String get speechBlock => 'Bloc actuel';

  @override
  String get speechSection => 'Section actuelle';

  @override
  String get speechDocument => 'Document entier';

  @override
  String get speechOmissions => 'Contenu omis';

  @override
  String get speechNoText => 'Cette partie ne contient aucun texte à lire.';

  @override
  String get speechCloudConsent =>
      'Le texte affiché est envoyé au fournisseur en ligne sélectionné. Des frais peuvent s’appliquer même si vous annulez la demande.';

  @override
  String get speechSample => 'Générer un exemple vocal';

  @override
  String get speechSampleText =>
      'Ceci est un exemple vocal de BusyMark. La voix et la vitesse de lecture proviennent des paramètres de synthèse vocale.';

  @override
  String get speechUnavailable =>
      'Le moteur vocal sélectionné est indisponible.';

  @override
  String get speechSynthesizing => 'Synthèse en cours';

  @override
  String get speechSaveAudio => 'Enregistrer l’audio';

  @override
  String get speechGenerated => 'Narration de synthèse';

  @override
  String get speechHeadings => 'Lire les titres';

  @override
  String get speechCodeBlocks => 'Lire les blocs de code';

  @override
  String get speechInlineCode => 'Lire le code en ligne';

  @override
  String get speechTables => 'Lire les tableaux';

  @override
  String get speechQuotes => 'Lire les citations';

  @override
  String get speechImages => 'Lire les descriptions d’images';

  @override
  String get speechFootnotes => 'Lire les notes de bas de page';

  @override
  String get speechLinks => 'Liens';

  @override
  String get speechLinksLabel => 'Lire les libellés';

  @override
  String get speechLinksUrl => 'Lire les libellés et les URL';

  @override
  String get speechLinksSkip => 'Ignorer les liens';

  @override
  String get speechBlockPause => 'Pause entre les paragraphes en millisecondes';

  @override
  String get speechSectionPause => 'Pause après un titre en millisecondes';

  @override
  String get speechFilename => 'Nom du fichier audio généré';

  @override
  String get speechWav => 'Audio WAV';

  @override
  String get speechCancelJob => 'Annuler la synthèse';

  @override
  String get speechStop => 'Arrêter la narration';

  @override
  String get speechUnknownLocality =>
      'La voix système sélectionnée peut utiliser un service en ligne. L’autoriser à lire le texte affiché ?';

  @override
  String get speechLocalOnly => 'Synthèse vocale locale';

  @override
  String get speechCloud => 'Synthèse vocale en ligne';

  @override
  String get speechStyle => 'Style de la voix';

  @override
  String get speechPiperModel => 'Modèle vocal Piper (.onnx)';

  @override
  String get speechPiperImport => 'Choisir un modèle Piper';

  @override
  String get speechAudioReady => 'L’audio est prêt à être lu ou enregistré.';

  @override
  String get speechReadComplete => 'Lecture terminée.';

  @override
  String get speechProgress => 'Progression de la synthèse';

  @override
  String get speechTaskDone => 'Tâche terminée.';

  @override
  String get speechTaskOpen => 'Tâche inachevée.';

  @override
  String get speechMathOmitted => 'Mathématiques';

  @override
  String get speechMediaOmitted => 'Médias existants';

  @override
  String get speechHiddenOmitted => 'Contenu masqué ou non pris en charge';

  @override
  String get speechSelectionUnmapped =>
      'Une partie de la sélection n’a pas pu être associée au texte source.';

  @override
  String resourceInstalledSize(String size) {
    return 'Installé · $size';
  }

  @override
  String get resourceUpdate => 'Mettre à jour';

  @override
  String get resourceRepair => 'Réinstaller';

  @override
  String get resourceIncompatible => 'Installation non valide ou incompatible';

  @override
  String get resourceLicenseAndSource => 'Licence et source';

  @override
  String get speechPiperInstall => 'Installer une voix Piper';

  @override
  String get speechPreviousSegment => 'Segment précédent';

  @override
  String get speechNextSegment => 'Segment suivant';

  @override
  String get diagnosticMarkdownAudioInvalidStructure =>
      'Vérifiez que la balise audio est fermée et que chaque élément source est un enfant direct de audio.';

  @override
  String get diagnosticMarkdownAudioInvalidAttribute =>
      'Vérifiez la valeur de l’attribut audio. Preload accepte none, metadata ou auto. Crossorigin accepte anonymous ou use-credentials.';

  @override
  String get diagnosticWritersideAudioUnsupported =>
      'Writerside ne prend pas en charge le balisage audio interactif. Placez l’enregistrement dans le dossier resources et ajoutez un lien de ressource.';

  @override
  String get audioChooseFile => 'Choisir un fichier audio';

  @override
  String get audioNoteAttachment => 'Le fichier audio sera joint à la note.';

  @override
  String get audioFilePermission => 'Autoriser l’accès à ce fichier audio';

  @override
  String get audioInvalidUrl =>
      'Saisissez une URL HTTPS valide sans identifiants.';

  @override
  String get audioInvalidMarkup => 'Saisissez un élément audio HTML complet.';

  @override
  String get audioCannotResolve =>
      'Ce fichier audio est absent ou se trouve hors du dossier autorisé.';

  @override
  String get audioExternalOpen => 'Ouvrir l’audio dans une autre application';

  @override
  String get audioShowFolder => 'Afficher dans le dossier';

  @override
  String get audioRemove => 'Supprimer l’élément audio';

  @override
  String get speechProviderPricing => 'Tarifs du fournisseur';

  @override
  String get speechBillingUncertain =>
      'La requête précédente a pu être facturée. Consultez l’utilisation chez le fournisseur avant de réessayer.';

  @override
  String get speechNoUsage =>
      'Le fournisseur n’a pas communiqué de décompte complet.';

  @override
  String get speechReportedUsage => 'Utilisation déclarée par le fournisseur';

  @override
  String speechInputCharacters(int count) {
    return '$count caractères en entrée';
  }

  @override
  String speechInputTokens(int count) {
    return '$count jetons en entrée';
  }

  @override
  String speechOutputTokens(int count) {
    return '$count jetons en sortie';
  }

  @override
  String get audioOptions => 'Options audio';

  @override
  String get apiKeyChecking => 'Vérification de la clé API…';

  @override
  String get apiKeyNotConfigured => 'Clé API non configurée';

  @override
  String get apiKeyConfigured => 'Clé API configurée';

  @override
  String get apiKeyUnavailable =>
      'Impossible d’accéder à la clé API enregistrée';

  @override
  String get apiKeyShared =>
      'L’IA et la synthèse vocale utilisent la même clé API.';

  @override
  String get apiKeySaveFailed =>
      'BusyMark n’a pas pu enregistrer la clé API de façon sécurisée.';

  @override
  String get apiKeyRemoveFailed =>
      'BusyMark n’a pas pu supprimer la clé API enregistrée.';

  @override
  String get aiOpenSettings => 'Ouvrir les paramètres de l’IA';

  @override
  String get aiSharedContentPreview =>
      'Contenu à modifier et à partager avec l’IA';

  @override
  String aiInstructionTooLong(int max) {
    return 'L’instruction doit contenir au plus $max caractères.';
  }

  @override
  String get speechNarrationPreview => 'Aperçu du texte à lire';

  @override
  String get speechProviderNotConfigured =>
      'Ce fournisseur de synthèse vocale n’est pas configuré.';

  @override
  String get openSpeechSettings => 'Ouvrir les paramètres de synthèse vocale';

  @override
  String speechModelDiscoveryIssue(String reason) {
    return 'Échec de la recherche de modèles : $reason';
  }

  @override
  String speechVoiceDiscoveryIssue(String reason) {
    return 'Échec de la recherche de voix : $reason';
  }

  @override
  String get speechDiscoveryNoModels =>
      'Aucun modèle de synthèse vocale compatible n’a été trouvé.';

  @override
  String get speechDiscoveryNoVoices => 'Aucune voix n’est disponible.';

  @override
  String get speechDiscoveryInvalidResponse =>
      'Le fournisseur a renvoyé une réponse de recherche non valide.';

  @override
  String get speechDiscoveryPagination =>
      'Le fournisseur a renvoyé des informations de pagination non valides.';

  @override
  String get speechDiscoveryTimeout => 'Le délai de recherche a expiré.';

  @override
  String get speechDiscoveryCredentialRejected =>
      'Le fournisseur a rejeté la clé API.';

  @override
  String get speechDiscoveryRateLimit =>
      'La limite de requêtes ou le quota du fournisseur est atteint.';

  @override
  String get speechDiscoveryUnavailable =>
      'Le fournisseur est actuellement indisponible.';

  @override
  String get speechDiscoveryResponseTooLarge =>
      'La réponse de recherche dépasse la taille autorisée.';

  @override
  String get speechProviderChecking =>
      'Vérification du fournisseur de synthèse vocale…';

  @override
  String get speechProviderUnverified =>
      'Le fournisseur n’a pas encore été vérifié.';

  @override
  String get speechDiscoveryComplete =>
      'Fonctionnalités de synthèse vocale détectées.';
}
