// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get dogiHello => 'Bonjour, moi c\'est Dogi.';

  @override
  String get dogiWelcome =>
      'Parle-moi de ta vie. Je t\'aiderai à comprendre quels chiens pourraient te correspondre.';

  @override
  String get dogiGettingToKnowYou => 'Je fais ta connaissance';

  @override
  String dogiProfileProgress(int answered, int total) {
    return '$answered questions sur $total répondues';
  }

  @override
  String get dogiSearching =>
      'À la recherche de chiens adaptés à ton mode de vie…';

  @override
  String get dogiSearchingDetail =>
      'Je compare tes réponses aux caractéristiques des races.';

  @override
  String get dogiMatchFound => 'J\'ai trouvé une compatibilité à explorer.';

  @override
  String get dogiMatchPositive => 'Vous avez plusieurs points en commun.';

  @override
  String get dogiMatchCautious =>
      'Certaines différences de mode de vie méritent réflexion.';

  @override
  String get dogiSeeWhy => 'Voir pourquoi vous correspondez';

  @override
  String get dogiExplanation =>
      'Voyons les points communs et les compromis possibles. Ce sont des tendances de race, pas une garantie pour chaque chien.';

  @override
  String get dogiCompare =>
      'Choisis deux races. Je t\'aiderai à comprendre leurs différences : aucun chien n\'est meilleur qu\'un autre.';

  @override
  String get dogiCompareChooseSecond =>
      'Une race sélectionnée. Choisis-en une autre pour découvrir leurs différences.';

  @override
  String get dogiCompareReady =>
      'Ton duo est prêt. Appuie sur Comparer pour découvrir leurs différences.';

  @override
  String get dogiPremium =>
      'Ta première réussite d\'entraînement est gratuite. Premium te permet de continuer avec d\'autres objectifs et des routines de sept jours.';

  @override
  String get dogiRecovery => 'Réessayons. Tes réponses sont toujours là.';

  @override
  String get dogiQuestionHint =>
      'Chaque réponse m\'aide à mieux te connaître. Tu pourras la modifier plus tard.';

  @override
  String get appName => 'Dogality';

  @override
  String get settings => 'Réglages';

  @override
  String get account => 'Compte';

  @override
  String get appearance => 'Apparence';

  @override
  String get theme => 'Thème';

  @override
  String get language => 'Langue';

  @override
  String get systemDefault => 'Par défaut du système';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get dataAndStorage => 'Données et stockage';

  @override
  String get support => 'Assistance';

  @override
  String get about => 'À propos';

  @override
  String get clearSearchHistory => 'Effacer l’historique de recherche';

  @override
  String get clearSearchHistorySubtitle =>
      'Supprime toutes les races enregistrées et les résultats du quiz';

  @override
  String get resetQuiz => 'Réinitialiser le quiz';

  @override
  String get resetQuizSubtitle => 'Efface la progression actuelle du quiz';

  @override
  String get quizResetSuccessful => 'Quiz réinitialisé';

  @override
  String get contactUs => 'Nous contacter';

  @override
  String get contactUsSubtitle =>
      'Envoyer un commentaire ou signaler un problème';

  @override
  String get changelog => 'Nouveautés';

  @override
  String get changelogSubtitle => 'Voir les nouveautés de Dogality';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get termsOfService => 'Conditions d’utilisation';

  @override
  String get version => 'Version';

  @override
  String get clearAllDataTitle => 'Effacer toutes les données ?';

  @override
  String get clearAllDataMessage =>
      'Cette action supprimera définitivement vos races enregistrées et résultats de quiz. Elle est irréversible.';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get dataCleared => 'Données effacées';

  @override
  String get noInternetConnection =>
      'Pas de connexion Internet. Vous utilisez le mode hors ligne.';

  @override
  String get hide => 'Masquer';

  @override
  String get connectionRestored => 'Connexion rétablie';

  @override
  String get couldNotLaunchUrl => 'Impossible d’ouvrir ce lien.';

  @override
  String get selectLanguage => 'Langue de l’application';

  @override
  String get languageSelectionHint =>
      'Choisissez la langue de Dogality. Les rapports IA ne sont traduits que lorsque vous ouvrez un rapport déjà déverrouillé dans une autre langue.';

  @override
  String get english => 'Anglais';

  @override
  String get spanish => 'Espagnol';

  @override
  String get french => 'Français';

  @override
  String get german => 'Allemand';

  @override
  String get polish => 'Polonais';

  @override
  String get onboardingTitle => 'Trouvez le chien qui convient à votre vie';

  @override
  String get onboardingDescription =>
      'Répondez à 13 questions rapides sur votre foyer, votre mode de vie et votre expérience. Découvrez vos meilleures correspondances en environ 2 minutes.';

  @override
  String get onboardingNoAccountNeeded => 'Aucun compte nécessaire';

  @override
  String get onboardingStartQuiz => 'Trouver mon compagnon – 2 min';

  @override
  String get onboardingExploreBreeds => 'Explorer les races';

  @override
  String quizQuestionProgress(int current, int total) {
    return 'Question $current sur $total';
  }

  @override
  String get quizTitle => 'Votre chien idéal';

  @override
  String get quizProgressHint =>
      'Répondez rapidement maintenant : vous pourrez modifier ou reprendre plus tard.';

  @override
  String get quizLeaveTitle => 'Quitter le quiz ?';

  @override
  String get quizLeaveDescription =>
      'Vos réponses sont enregistrées ; vous pourrez reprendre à cette question plus tard.';

  @override
  String get quizKeepGoing => 'Continuer';

  @override
  String get quizLeave => 'Quitter';

  @override
  String get quizPreviousQuestion => 'Question précédente';

  @override
  String get quizBuildingRecommendation =>
      'Nous préparons votre recommandation';

  @override
  String get quizMatchingHome => 'Analyse de votre foyer et de votre espace…';

  @override
  String get quizCheckingActivity =>
      'Analyse de l’activité et du temps disponible…';

  @override
  String get quizFactoringExperience =>
      'Prise en compte de votre expérience avec les chiens…';

  @override
  String get quizHighlightingTradeoffs =>
      'Mise en évidence des compromis à considérer…';

  @override
  String get paywallUnlockComparison => 'Débloquez votre comparaison experte';

  @override
  String get paywallUnlockPlan => 'Débloquez votre plan de décision complet';

  @override
  String get paywallComparisonOneCredit =>
      'Un crédit débloque cette paire. Sans abonnement.';

  @override
  String get paywallOneTimeCredits => 'Crédits à l’unité. Sans abonnement.';

  @override
  String get paywallComparisonBenefitVerdict =>
      'Un verdict clair pour chaque mode de vie';

  @override
  String get paywallComparisonBenefitNeeds =>
      'Énergie, éducation et besoins du foyer côte à côte';

  @override
  String get paywallComparisonBenefitTradeoffs =>
      'Des compromis concrets avant de décider';

  @override
  String get paywallPlanBenefitFit =>
      'Compatibilité personnalisée et points de vigilance';

  @override
  String get paywallPlanBenefitGuidance =>
      'Conseils d’éducation, de santé et de budget';

  @override
  String get paywallPlanBenefitChecklist =>
      'Checklist pratique des 30 premiers jours';

  @override
  String get paywallStarterPack => '🐾 Pack découverte';

  @override
  String get paywallStarterSubtitle =>
      '1 rapport IA · le moyen le plus simple de commencer';

  @override
  String get paywallDecisionPack => '🏆 Pack décision';

  @override
  String get paywallDecisionSubtitle => '5 rapports IA';

  @override
  String get paywallBestValue => 'MEILLEUR RAPPORT QUALITÉ-PRIX';

  @override
  String paywallPerReport(Object price) {
    return '$price par rapport';
  }

  @override
  String paywallBuyFor(Object price) {
    return 'Acheter pour $price';
  }

  @override
  String get paywallSelectPack => 'Choisir un pack';

  @override
  String get paywallCreditsNeverExpire =>
      'Les crédits n’expirent jamais. Aucun prélèvement récurrent.';

  @override
  String get paywallPurchaseConfirming =>
      'Votre achat est en cours de confirmation';

  @override
  String get paywallPurchaseSaved =>
      'Votre achat en attente est enregistré. Vous pouvez partir et revenir en toute sécurité ; nous vérifierons à nouveau à votre retour.';

  @override
  String get paywallCheckCredit => 'Vérifier les crédits';

  @override
  String get paywallOfferingsUnavailable =>
      'Nous n’avons pas pu charger les options d’achat.';

  @override
  String get paywallConnectionRetry => 'Vérifiez votre connexion et réessayez.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get paywallReportPreview => 'APERÇU GRATUIT DU RAPPORT';

  @override
  String get paywallComparisonPreview => 'APERÇU GRATUIT DE LA COMPARAISON';

  @override
  String paywallOwnershipPlan(Object breedName) {
    return 'Plan de vie avec $breedName';
  }

  @override
  String paywallMatchWithBreed(int percentage, Object breedName) {
    return '$percentage % de compatibilité · $breedName';
  }

  @override
  String get paywallWhyItWorks => 'Pourquoi cela pourrait vous convenir';

  @override
  String paywallConsider(Object warning) {
    return 'À prendre en compte : $warning';
  }

  @override
  String get paywallFullPlanPreview =>
      'Débloquez le plan complet : raisons du match, principal compromis, questions avant l’adoption et checklist des 30 premiers jours, avec des repères pour prévoir santé et dépenses.';

  @override
  String get paywallComparisonPreviewDescription =>
      'Vous avez déjà les informations factuelles. Débloquez le verdict expert, les compromis de mode de vie et le meilleur choix pour votre foyer.';

  @override
  String get paywallPreparingComparison => 'Préparation de votre comparaison';

  @override
  String get paywallPreparingReport => 'Préparation de votre rapport';

  @override
  String get paywallPaymentConfirmed => 'Paiement confirmé';

  @override
  String get paywallCompletingPurchase => 'Finalisation de votre achat';

  @override
  String get resultsTitle => 'Vos SoulMutts';

  @override
  String get resultsNoMatches =>
      'Aucune correspondance n’est disponible pour le moment.';

  @override
  String get resultsScoreExplanation =>
      'Les scores comparent vos réponses aux caractéristiques des races. Ce ne sont ni des probabilités ni des garanties.';

  @override
  String get resultsTiedScoreExplanation =>
      'Plusieurs races ont ce score ; leur ordre tient compte d\'autres critères d\'adéquation.';

  @override
  String resultsMatch(int percentage) {
    return '$percentage % de compatibilité';
  }

  @override
  String get resultsNextForTopMatch => 'LA SUITE POUR VOTRE MEILLEUR MATCH';

  @override
  String get resultsFamilyTitle => 'Vous décidez avec quelqu’un d’autre ?';

  @override
  String get resultsFamilyDescription =>
      'Invitez les membres de votre foyer à répondre séparément. Nous trouverons un match commun et montrerons où vos préférences diffèrent.';

  @override
  String get resultsStartFamilyQuiz => 'Lancer un quiz familial';

  @override
  String get resultsCompareTitle =>
      'Vous hésitez entre vos deux meilleurs choix ?';

  @override
  String resultsCompareDescription(
    Object breedA,
    int percentageA,
    Object breedB,
    int percentageB,
  ) {
    return '$breedA ($percentageA %) contre $breedB ($percentageB %) : comparez les compromis de mode de vie côte à côte.';
  }

  @override
  String get resultsCompareTopMatches => 'Comparer vos meilleurs matchs';

  @override
  String get resultsTopResult => 'MEILLEUR RÉSULTAT DE VOTRE QUIZ';

  @override
  String resultsMatchWithBreed(Object breedName, int percentage) {
    return '$breedName · $percentage % de compatibilité';
  }

  @override
  String get resultsOwnershipPlan => 'Votre plan de vie';

  @override
  String resultsPlanDescription(Object breedName) {
    return 'Conçu pour votre meilleur match, $breedName. Découvrez pourquoi cette race pourrait convenir, puis débloquez des questions avant l’adoption, une checklist des 30 premiers jours et des repères pour prévoir santé et dépenses.';
  }

  @override
  String resultsSeePlan(Object breedName) {
    return 'Voir le plan de $breedName';
  }

  @override
  String get familyAddendumTitle => 'Complément de décision familiale';

  @override
  String get familyAddendumChecking => 'Vérification de votre plan familial…';

  @override
  String get familyAddendumCreating => 'Création de votre plan familial…';

  @override
  String get familyAddendumCheckingCredit =>
      'Vérification de vos crédits disponibles…';

  @override
  String get familyAddendumPaymentConfirmed =>
      'Paiement confirmé. Préparation de votre plan…';

  @override
  String get familyAddendumLoadFailed =>
      'Impossible de charger ce plan familial. Veuillez réessayer.';

  @override
  String familyAddendumHeader(Object breedName, int participantCount) {
    return 'Un complément partagé à votre rapport de vie avec $breedName, conçu pour $participantCount membres de la famille.';
  }

  @override
  String get familyAddendumUnlockTitle => 'Débloquez votre complément familial';

  @override
  String familyAddendumUnlockDescription(Object breedName) {
    return 'Conservez votre rapport individuel sur $breedName. Un crédit ajoute le verdict commun, les points de vigilance et la répartition des soins pour cette session familiale.';
  }

  @override
  String get familyAddendumPreparing => 'Préparation de votre plan…';

  @override
  String get familyAddendumUnlock => 'Débloquer le plan familial';

  @override
  String get pdfTagline => 'Trouvez votre compagnon idéal';

  @override
  String get pdfFileSuffix => 'Rapport';

  @override
  String pdfPage(int current, int total) {
    return 'Page $current sur $total';
  }

  @override
  String pdfShareSubject(Object title) {
    return '$title – rapport Dogality';
  }

  @override
  String pdfShareText(Object title) {
    return 'Découvrez ce rapport Dogality sur $title !';
  }

  @override
  String trainingStepProgress(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get trainingFinishPreview => 'Terminer l’aperçu';

  @override
  String get trainingCompleteSession => 'Terminer la session';

  @override
  String get trainingNextStep => 'Compris, étape suivante';

  @override
  String get trainingSessionComplete => 'Séance terminée !';

  @override
  String trainingGreatWorkWithDog(Object dogName) {
    return 'Bravo avec $dogName';
  }

  @override
  String trainingDayStreak(int count) {
    return 'série de $count jours';
  }

  @override
  String get trainingLevelUp => 'Niveau supérieur !';

  @override
  String trainingReachedLevel(Object level) {
    return 'Vous avez atteint $level';
  }

  @override
  String get commonContinue => 'Continuer';

  @override
  String get trainingScoreLeash => 'Score de laisse';

  @override
  String get trainingScoreRecall => 'Score de rappel';

  @override
  String get trainingScoreFocus => 'Score d’attention';

  @override
  String get trainingScoreCalm => 'Score de calme';

  @override
  String get trainingScoreImpulse => 'Contrôle des impulsions';

  @override
  String get trainingScoreBehavior => 'Score de comportement';

  @override
  String trainingScoreValue(Object label, int score) {
    return '$label : $score sur 100';
  }

  @override
  String get familyQuizTitle => 'Quiz en famille';

  @override
  String get familyQuizReopeningJoining => 'Réouverture des inscriptions…';

  @override
  String get familyQuizClosingJoining => 'Fermeture des inscriptions…';

  @override
  String get familyQuizReopenJoining => 'Rouvrir les inscriptions';

  @override
  String get familyQuizCloseJoining => 'Fermer les inscriptions';

  @override
  String get familyQuizRemindFamily => 'Rappeler à la famille';

  @override
  String get familyQuizInviteCodeCopied => 'Code d’invitation copié.';

  @override
  String get familyQuizCopyInviteCode => 'Copier le code d’invitation';

  @override
  String get familyQuizPendingParticipant => 'Une personne';

  @override
  String familyQuizPendingParticipants(int count) {
    return '$count personnes participantes';
  }

  @override
  String familyQuizGenerateWithoutTitle(Object pendingPeople) {
    return 'Générer sans $pendingPeople ?';
  }

  @override
  String familyQuizGenerateWithoutDescription(Object pendingPeople) {
    return '$pendingPeople n’ont pas terminé. Ces personnes ne seront pas incluses dans ce résultat et les inscriptions seront fermées. Vous pourrez créer une nouvelle session plus tard.';
  }

  @override
  String get familyQuizKeepWaiting => 'Continuer à attendre';

  @override
  String get familyQuizGenerateWithoutThem => 'Générer sans eux';

  @override
  String familyQuizGenerateNowWithout(Object pendingPeople) {
    return 'Générer maintenant sans $pendingPeople';
  }

  @override
  String get familyQuizLeaveSaved => 'Quitter — votre session sera enregistrée';

  @override
  String get familyQuizFinding => 'Recherche de votre\nSoulMutt familial…';

  @override
  String get familyQuizWaiting => 'Bravo !\nEn attente des autres…';

  @override
  String get familyQuizEveryoneDone =>
      'Tout le monde a terminé. Nous réunissons vos réponses dans un résultat familial.';

  @override
  String familyQuizProgress(int completed, int total, int remaining) {
    return '$completed personnes sur $total ont terminé · il en reste $remaining';
  }

  @override
  String get familyQuizHostWaitingClosed =>
      'Le résultat sera calculé automatiquement lorsque les autres auront terminé. Les inscriptions sont fermées, mais les participants actuels peuvent encore répondre.';

  @override
  String get familyQuizHostWaitingOpen =>
      'Le résultat sera calculé automatiquement lorsque les autres auront terminé. Fermer les inscriptions empêche uniquement de nouvelles personnes de rejoindre la session.';

  @override
  String get familyQuizParticipantWaiting =>
      'Vos réponses sont enregistrées. Le résultat familial apparaîtra automatiquement lorsque tout le monde aura terminé.';

  @override
  String get familyQuizSessionExpired =>
      'La session est sur le point d’expirer.';

  @override
  String familyQuizSessionExpiresHours(int hours, int minutes) {
    return 'La session expire dans $hours h $minutes min';
  }

  @override
  String familyQuizSessionExpiresMinutes(int minutes) {
    return 'La session expire dans $minutes min';
  }

  @override
  String get familyQuizParticipants => 'Membres participants';

  @override
  String get familyQuizLeaveTitle => 'Quitter le quiz ?';

  @override
  String get familyQuizLeaveDescription =>
      'Votre quiz en famille est toujours en cours. Vous pourrez revenir plus tard avec Reprendre la session, mais cet écran va se fermer maintenant.';

  @override
  String get familyQuizStay => 'Rester';

  @override
  String get familyQuizLeave => 'Quitter';

  @override
  String get familyQuizPreviousQuestion => 'Question précédente';

  @override
  String get familyQuizSavingAnswer => 'Enregistrement de votre réponse…';

  @override
  String get familyQuizSharedHomeDetails => 'INFORMATIONS PARTAGÉES DU FOYER';

  @override
  String get familyQuizSharedHomeDetailsDescription =>
      'Répondez à ces questions une seule fois pour toutes les personnes du foyer.';

  @override
  String get familyQuizPersonalPreferences => 'VOS PRÉFÉRENCES PERSONNELLES';

  @override
  String get familyQuizPersonalPreferencesDescription =>
      'Ces réponses vous concernent uniquement.';

  @override
  String get familyQuizFindTitle => 'Trouvez votre\nSoulMutt familial';

  @override
  String get familyQuizFindDescription =>
      'Chaque personne répond au quiz sur son propre appareil.\nNous trouvons la race qui convient à toute votre famille.';

  @override
  String get familyQuizSignInRequired => 'Connexion requise';

  @override
  String get familyQuizSignInRequiredDescription =>
      'Le quiz en famille nécessite un compte pour enregistrer votre session et la reprendre plus tard.';

  @override
  String get familyQuizSignInCreateAccount => 'Se connecter / Créer un compte';

  @override
  String get familyQuizCreateSession => 'Créer une session familiale';

  @override
  String get familyQuizCreateSessionDescription =>
      'Lancez la session commune, invitez votre foyer, puis répondez depuis vos propres appareils.';

  @override
  String get familyQuizYourName => 'Votre prénom';

  @override
  String get familyQuizExampleAnna => 'ex. : Anna';

  @override
  String get familyQuizCreate => 'Créer la session';

  @override
  String get familyQuizEnterName => 'Saisissez votre prénom pour continuer.';

  @override
  String get familyQuizJoinSession => 'Rejoindre une session familiale';

  @override
  String get familyQuizJoinSessionDescription =>
      'Saisissez le code de session et votre prénom pour participer.';

  @override
  String get familyQuizJoinPrefilledDescription =>
      'Vous êtes invité à cette session. Ajoutez votre prénom pour y participer.';

  @override
  String get familyQuizSessionCode => 'Code de session';

  @override
  String get familyQuizExampleSessionCode => 'ex. : AB12CD';

  @override
  String get familyQuizExampleChris => 'ex. : Chris';

  @override
  String get familyQuizJoin => 'Rejoindre la session';

  @override
  String get familyQuizEnterFullSessionCode =>
      'Saisissez le code de session complet.';

  @override
  String get familyQuizJoinWithCode => 'Rejoindre avec un code';

  @override
  String get familyQuizCouldNotSave =>
      'Impossible d’enregistrer votre session. Vérifiez votre connexion et réessayez.';

  @override
  String get pdfGenerating => 'Génération du PDF…';

  @override
  String get pdfExportReport => 'Exporter le rapport';

  @override
  String get pdfDownload => 'Télécharger le PDF';

  @override
  String get pdfDownloadSubtitle => 'Enregistrer sur votre appareil';

  @override
  String get pdfShare => 'Partager le PDF';

  @override
  String get pdfShareSubtitle => 'Par e-mail, messages, etc.';

  @override
  String get pdfDownloadSuccess => 'Rapport enregistré dans Téléchargements';

  @override
  String get pdfShareSuccess => 'Rapport partagé !';

  @override
  String get pdfExportFailed => 'Impossible d’exporter le PDF. Réessayez.';

  @override
  String reportPreviewYourMatch(int percentage) {
    return 'VOTRE COMPATIBILITÉ : $percentage %';
  }

  @override
  String reportPreviewCouldFit(Object breedName) {
    return '$breedName pourrait très bien vous convenir';
  }

  @override
  String get reportPreviewSignals =>
      'Votre quiz a mis en évidence les éléments suivants. Utilisez-les comme point de départ avant de vous engager.';

  @override
  String get reportPreviewWhyWorks => 'Pourquoi cette compatibilité fonctionne';

  @override
  String get reportPreviewWorthConsidering => 'À prendre en compte';

  @override
  String get reportSampleLabel => 'EXTRAIT GRATUIT';

  @override
  String reportSampleCatalogRating(Object breedName, Object trait, int score) {
    return 'Catalogue Dogality — $breedName · $trait : $score/5';
  }

  @override
  String get reportSampleTraitActivity => 'énergie';

  @override
  String get reportSampleTraitGrooming => 'besoin de toilettage';

  @override
  String get reportSampleTraitNoise => 'tendance à aboyer';

  @override
  String get reportSampleTraitGeneral => 'taille';

  @override
  String get reportSampleQuestionTitle => 'Une question avant l\'adoption';

  @override
  String get reportSampleQuestionActivity =>
      'Lors d\'une journée de travail ordinaire, quand prévoirez-vous activité, stimulation et repos ?';

  @override
  String get reportSampleQuestionGrooming =>
      'Pourrez-vous entretenir régulièrement son pelage et avez-vous vérifié les possibilités de toilettage près de chez vous ?';

  @override
  String get reportSampleQuestionNoise =>
      'Votre foyer et vos voisins accepteront-ils un chien plus vocal que prévu ?';

  @override
  String get reportSampleQuestionGeneral =>
      'Quelles tâches quotidiennes assumerez-vous et qui pourra vous aider si votre routine change ?';

  @override
  String get reportSampleFirstWeekTitle =>
      'Une action utile dès la première semaine';

  @override
  String get reportSampleFirstWeekActivity =>
      'Avant son arrivée, prévoyez des moments réalistes d\'activité et de repos pour une journée de travail normale.';

  @override
  String get reportSampleFirstWeekGrooming =>
      'Renseignez-vous auprès d\'un toiletteur local et commencez doucement à l\'habituer aux manipulations avec des récompenses.';

  @override
  String get reportSampleFirstWeekNoise =>
      'Préparez un coin calme et récompensez les moments de détente avant des situations plus animées.';

  @override
  String get reportSampleFirstWeekGeneral =>
      'Prenez un premier rendez-vous vétérinaire et préparez une routine prévisible pour repas, sommeil et sorties.';

  @override
  String get reportSampleCaveat =>
      'C\'est un point de départ fondé sur votre quiz et notre catalogue, pas une garantie pour un chien en particulier.';

  @override
  String get reportPreviewUnlockFullPlan => 'Débloquez votre plan complet';

  @override
  String get reportPreviewHealth =>
      'Dossier de santé et questions pour un vétérinaire';

  @override
  String get reportPreviewTraining => 'Priorités pratiques d’éducation';

  @override
  String get reportPreviewCosts =>
      'Questions pour prévoir les dépenses et checklist des 30 premiers jours';

  @override
  String get reportPreviewCreditExplanation =>
      'Vos compatibilités sont gratuites. Choisissez un pack de crédits unique seulement si vous débloquez ce plan : sans abonnement. Vous pourrez créer un compte plus tard pour le conserver sur tous vos appareils.';

  @override
  String reportPreviewFullPlanTitle(Object breedName) {
    return 'Votre plan complet pour $breedName';
  }

  @override
  String reportPreviewFullPlanDescription(int percentage) {
    return 'Débloquez des questions avant l’adoption, une checklist des 30 premiers jours, des priorités d’éducation et des conseils prudents sur la santé et les dépenses pour votre match à $percentage %.';
  }

  @override
  String get reportPreviewUnlockOptions => 'Voir les options de déblocage';

  @override
  String matchExplanation(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'perfectEnergy': 'Compatibilité parfaite d énergie',
        'activityMismatch': 'Niveau d activité différent',
        'needsDailyExercise': 'A besoin de beaucoup d exercice chaque jour',
        'idealSize': 'Taille idéale',
        'differentSize': 'Taille différente de celle souhaitée',
        'largeApartment': 'Grande race pour un appartement',
        'needsRoom': 'A besoin de plus d espace que la moyenne',
        'firstTimeChallenge': 'Très exigeant pour un premier chien',
        'beginnerChallenge': 'Peut être plus difficile pour un débutant',
        'beginnerFriendly': 'Adapté aux débutants',
        'highlyTrainable': 'Très facile à éduquer',
        'harderToTrain': 'Plus difficile à éduquer',
        'trainingStyle': 'Correspond à votre style d éducation',
        'separationRisk': 'Risque d anxiété de séparation',
        'independentNature': 'Nature indépendante',
        'closeCompanionship': 'Apprécie une compagnie proche',
        'goodWithChildren': 'Bon avec les enfants',
        'heatSensitive': 'Sensible à la chaleur',
        'warmWeather': 'Supporte bien le temps chaud',
        'coldSensitive': 'Sensible au froid',
        'coldWeather': 'Supporte bien le froid',
        'vocal': 'Peut être vocal',
        'quietBreed': 'Race calme',
        'highGrooming': 'Besoins de toilettage élevés',
        'lowGrooming': 'Peu de toilettage',
        'goodGuardian': 'Bon gardien',
        'lessProtective': 'Moins protecteur que prévu',
        'guardingInstincts': 'Fort instinct de garde',
        'companionTemperament': 'Tempérament tourné vers la compagnie',
        'higherFoodCosts': 'Coûts de nourriture plus élevés',
        'higherGroomingCosts': 'Coûts de toilettage plus élevés',
        'hypoallergenic': 'Hypoallergénique',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get navQuiz => 'Quiz';

  @override
  String get navExplore => 'Explorer';

  @override
  String get navAdopt => 'Adopter';

  @override
  String get navMyDogs => 'Chiens';

  @override
  String get navProfile => 'Profil';

  @override
  String get adoptionComingSoon =>
      'La fonctionnalité d adoption arrive bientôt !';

  @override
  String get myDogsTitle => 'Mes chiens';

  @override
  String get myDogsGuestTitle => 'Les progrès de votre chien, au même endroit.';

  @override
  String get myDogsGuestDescription =>
      'Enregistrez des entraînements personnalisés, des routines quotidiennes et les étapes importantes de chaque chien dont vous vous occupez.';

  @override
  String get myDogsSignIn => 'Connectez-vous pour ajouter votre chien';

  @override
  String get myDogsFirstDogFree =>
      'Votre premier chien et votre plan de démarrage sont gratuits.';

  @override
  String get myDogsEmptyTitle =>
      'Créez une routine que votre chien appréciera.';

  @override
  String get myDogsEmptyDescription =>
      'Ajoutez votre chien pour obtenir un plan quotidien personnalisé, le suivi des progrès et de petites victoires à célébrer.';

  @override
  String get myDogsAdd => 'Ajouter mon chien';

  @override
  String get myDogsAddAnother => 'Ajouter un autre chien';

  @override
  String get addDogBreed => 'Race';

  @override
  String get addDogSelectBreed => 'Choisir une race';

  @override
  String addDogSelectedBreed(Object breedName) {
    return 'Race sélectionnée : $breedName';
  }

  @override
  String get addDogProfilePurpose => 'Ce profil concerne';

  @override
  String get addDogMyDog => 'Mon chien';

  @override
  String get addDogConsidering => 'J’envisage cette race';

  @override
  String get addDogName => 'Nom du chien';

  @override
  String get addDogExampleName => 'ex. : Buddy';

  @override
  String get addDogEnterName => 'Saisissez un nom';

  @override
  String get addDogNext => 'Suivant';

  @override
  String get breedStatsTitle => 'Caractéristiques clés';

  @override
  String get breedStatEnergy => 'Niveau d énergie';

  @override
  String get breedStatTrainability => 'Facilité d éducation';

  @override
  String get breedStatKids => 'Bon avec les enfants';

  @override
  String get breedStatSize => 'Taille';

  @override
  String get breedStatProtectiveness => 'Instinct protecteur';

  @override
  String get breedPickerSearch => 'Rechercher des races…';

  @override
  String get breedPickerMixed => 'Croisé / race inconnue';

  @override
  String get breedPickerMixedDescription =>
      'Vous pouvez tout de même commencer un plan d éducation général';

  @override
  String breedPickerNoResults(Object query) {
    return 'Aucune race trouvée pour $query';
  }

  @override
  String get paywallCreditConfirmationPending =>
      'L achat est terminé. La confirmation des crédits est encore en attente ; vous pouvez revenir plus tard en toute sécurité.';

  @override
  String get paywallCreditsAdded =>
      'Des crédits ont été ajoutés à votre compte ! 🎉';

  @override
  String get paywallRecoveryNotSaved =>
      'L achat est terminé, mais la récupération n a pas pu être enregistrée. Gardez cet écran ouvert pendant la confirmation de vos crédits.';

  @override
  String get paywallCreditCheckUnavailable =>
      'L achat est terminé. Nous ne pouvons pas encore vérifier vos crédits ; vous pourrez réessayer dans un instant.';

  @override
  String get paywallPurchaseFailed =>
      'L achat n a pas pu être finalisé. Réessayez.';

  @override
  String get paywallCouldNotOpenLink => 'Impossible d ouvrir ce lien.';

  @override
  String get paywallCheckingCreditsStep => 'Vérification de vos crédits';

  @override
  String get commonOk => 'D accord';

  @override
  String historyQuizDate(Object date) {
    return 'Quiz du $date';
  }

  @override
  String get addDogPhotoSemantics => 'Ajouter ou modifier la photo du chien';

  @override
  String get addDogAddPhoto => 'Ajouter une photo';

  @override
  String get addDogOptional => '(facultatif)';

  @override
  String get addDogFirstFocus => 'Votre premier objectif de 7 jours';

  @override
  String get addDogFocusRequired =>
      'Choisissez le premier objectif sur lequel travailler.';

  @override
  String get addDogFocusLeash => 'Marcher calmement en laisse';

  @override
  String get addDogFocusRecall => 'Rappel fiable';

  @override
  String get addDogFocusBarking => 'Moins d aboiements / foyer plus calme';

  @override
  String get addDogFocusAnxiety => 'Confiance et calme';

  @override
  String get addDogFocusObedience => 'Attention et contrôle des impulsions';

  @override
  String get addDogFocusDescription =>
      'Nous placerons ce plan en premier et le modifierons selon vos progrès.';

  @override
  String get addDogExperience => 'Expérience';

  @override
  String get addDogExperienceNew => 'Débutant';

  @override
  String get addDogExperienceSome => 'Quelques bases';

  @override
  String get addDogExperienceConfident => 'À l aise';

  @override
  String get addDogTimePerDay => 'Temps / jour';

  @override
  String get addDogEnvironment => 'Votre environnement';

  @override
  String get addDogEnvironmentApartment => 'Appartement / ville';

  @override
  String get addDogEnvironmentHouse => 'Maison / jardin';

  @override
  String get addDogEnvironmentMixed => 'Un peu des deux';

  @override
  String get addDogAgeNotAdded => 'Âge non renseigné';

  @override
  String get addDogHowOld => 'Quel âge a votre chien ?';

  @override
  String get addDogAddAge => 'Ajouter l âge';

  @override
  String get addDogSkipForNow => 'Passer pour le moment';

  @override
  String get addDogAgeLater =>
      'Vous pourrez l ajouter plus tard dans Modifier le profil.';

  @override
  String get addDogAgeHint => 'Facultatif : cela aide à adapter la routine.';

  @override
  String get addDogAgeEstimate => 'Estimer l âge';

  @override
  String get addDogAgeExact => 'Date exacte';

  @override
  String get addDogSelectBirthDate => 'Choisir la date de naissance';

  @override
  String get addDogApproximateAge => 'Âge approximatif';

  @override
  String get addDogAgeRangeHint => 'Choisir une tranche d âge';

  @override
  String get addDogAgePuppy => 'Chiot · moins de 1 an';

  @override
  String get addDogAgeYoung => 'Jeune adulte · 1–3 ans';

  @override
  String get addDogAgeAdult => 'Adulte · 4–7 ans';

  @override
  String get addDogAgeSenior => 'Senior · 8 ans et plus';

  @override
  String get addDogBack => 'Retour';

  @override
  String get addDogSave => 'Enregistrer';

  @override
  String get myDogsAddAnotherProfileTitle => 'Ajouter un autre profil';

  @override
  String get myDogsAdditionalProfileDescription =>
      'Votre profil de chien gratuit est déjà utilisé. Vous pouvez toujours explorer les routines des races que vous envisagez.';

  @override
  String get myDogsExploreBreed => 'Explorer une autre race';

  @override
  String get myDogsFreePlanningProfile =>
      'Profil de préparation gratuit · sans suivi des progrès';

  @override
  String get myDogsAddPremium => 'Ajouter un autre chien avec Premium';

  @override
  String get myDogsEditProfile => 'Modifier le profil';

  @override
  String get myDogsRemove => 'Supprimer';

  @override
  String myDogsRemoveTitle(Object dogName) {
    return 'Supprimer $dogName ?';
  }

  @override
  String get myDogsRemoveDescription =>
      'Le profil sera supprimé. Les races enregistrées ne seront pas affectées.';

  @override
  String myDogsRemovedInSeconds(Object dogName) {
    return '$dogName sera supprimé dans 5 secondes.';
  }

  @override
  String get myDogsUndo => 'ANNULER';

  @override
  String get authError => 'Erreur d authentification';

  @override
  String get authWelcomeBack => 'Bon retour !';

  @override
  String get authSaveDecisionPlan => 'Enregistrez votre plan de décision';

  @override
  String get authRecoverPurchases =>
      'Connectez-vous pour retrouver vos achats.';

  @override
  String get authKeepPlanAvailable =>
      'Gardez votre plan, vos rapports et vos achats disponibles sur tous vos appareils.';

  @override
  String get authEmailAddress => 'Adresse e-mail';

  @override
  String get authEmailInvalid => 'Saisissez une adresse e-mail valide';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authPasswordInvalid =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authSignUp => 'Créer un compte';

  @override
  String get authOr => 'OU';

  @override
  String get authAppleSignIn => 'Se connecter avec Apple';

  @override
  String get authAppleSignUp => 'Créer un compte avec Apple';

  @override
  String get authNoAccount => 'Vous n avez pas de compte ? ';

  @override
  String get authHasAccount => 'Vous avez déjà un compte ? ';

  @override
  String get authRegistrationPrefix => 'En vous inscrivant, vous acceptez les ';

  @override
  String get authAnd => ' et la ';

  @override
  String get authPrivacyPolicySentenceEnd => 'Politique de confidentialité.';

  @override
  String get profileAccountSecured => 'Compte sécurisé';

  @override
  String get profileLogOut => 'Se déconnecter';

  @override
  String get profileLogOutTitle => 'Se déconnecter ?';

  @override
  String get profileLogOutDescription =>
      'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get profileConfirm => 'Confirmer';

  @override
  String get profileDeleteAccount => 'Supprimer le compte';

  @override
  String get profileDeleteAccountTitle => 'Supprimer le compte ?';

  @override
  String get profileDeleteAccountPermanent =>
      'Cette action est définitive et ne peut pas être annulée.';

  @override
  String get profileActiveSubscriptionWarning =>
      'Un abonnement actif a été détecté. Annulez-le dans les réglages des abonnements Apple avant de supprimer votre compte afin d éviter tout prélèvement futur.';

  @override
  String get profileSubscriptionWarning =>
      'La suppression de votre compte Dogality n annule pas les abonnements Apple. Si vous en avez un, annulez-le dans les réglages des abonnements Apple afin d éviter tout prélèvement futur.';

  @override
  String profileUnusedCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'crédits inutilisés',
      one: 'crédit inutilisé',
    );
    return 'Vous avez $count $_temp0 qui seront définitivement perdus.';
  }

  @override
  String get profileManageSubscription => 'Gérer l abonnement';

  @override
  String get profilePurchases => 'ACHATS';

  @override
  String get profileDecisionBundleActive => 'Pack décision (actif)';

  @override
  String get profileUnlimitedComparisons => 'Comparaisons IA illimitées';

  @override
  String get profileAvailableCredits => 'Crédits de rapport disponibles';

  @override
  String get profileManageSubscriptionError =>
      'Impossible d ouvrir les réglages des abonnements Apple.';

  @override
  String get profileDeletingAccount => 'Suppression de votre compte…';

  @override
  String get profileAccountDeleted => 'Votre compte a été supprimé.';

  @override
  String get profileDeleteAccountFailed =>
      'Nous n avons pas pu supprimer votre compte. Vérifiez votre connexion et réessayez.';

  @override
  String get familyQuizWaitingRoom => 'Salle d attente';

  @override
  String get familyQuizInviteFamily => 'Inviter la famille';

  @override
  String familyQuizParticipantsCount(int count) {
    return 'Membres ($count)';
  }

  @override
  String familyQuizRemoveParticipantTitle(Object name) {
    return 'Supprimer $name ?';
  }

  @override
  String get familyQuizRemoveParticipantDescription =>
      'Ses réponses enregistrées seront supprimées de cette session familiale.';

  @override
  String get familyQuizStartAlone => 'Commencer seul ?';

  @override
  String get familyQuizStartAloneDescription =>
      'Vous êtes le seul participant pour le moment. Vous pourrez toujours inviter d autres personnes plus tard, sauf si vous fermez les inscriptions.';

  @override
  String get familyQuizInviteFamilyFirst => 'Inviter la famille d abord';

  @override
  String get familyQuizStartAnyway => 'Commencer quand même';

  @override
  String get familyQuizSetSharedHomeDetails => 'Définir les détails du foyer';

  @override
  String get familyQuizAnswerPreferences => 'Répondre à mes préférences';

  @override
  String get familyQuizHostStartHint =>
      'Vous indiquerez d abord les détails communs du foyer. Chaque personne répondra ensuite uniquement à ses propres préférences.';

  @override
  String get familyQuizParticipantStartHint =>
      'Vous pouvez répondre à vos préférences maintenant. L hôte ajoute les détails communs séparément et vos réponses restent personnelles.';

  @override
  String get familyQuizCodeCopied => 'Code copié dans le presse-papiers';

  @override
  String get familyQuizCopyCode => 'Copier le code';

  @override
  String get familyQuizResultsTitle => 'SoulMutts en famille';

  @override
  String get familyQuizYourResultsTitle => 'Vos SoulMutts en famille';

  @override
  String get familyQuizAnalyzing => 'Analyse des réponses de votre famille…';

  @override
  String get familyQuizStartNew => 'Commencer un nouveau quiz familial';

  @override
  String get familyPlanNoMatch =>
      'Aucune correspondance familiale n est encore disponible.';

  @override
  String get familyPlanBreedUnavailable =>
      'Cette race n est pas disponible pour le moment.';

  @override
  String get familyPlanTitle => 'Votre plan de décision familial';

  @override
  String familyPlanMatch(int percentage) {
    return 'CORRESPONDANCE FAMILIALE : $percentage %';
  }

  @override
  String familyPlanBreedCouldWork(Object breedName) {
    return '$breedName pourrait convenir à votre foyer';
  }

  @override
  String familyPlanBuiltFrom(int count) {
    return 'Créé à partir de $count réponses familiales. Il équilibre vos besoins communs et met en évidence les compromis à résoudre ensemble.';
  }

  @override
  String get familyPlanWhyWorks =>
      'Pourquoi cela peut convenir à votre famille';

  @override
  String get familyPlanDiscuss => 'À discuter avant de décider';

  @override
  String get familyPlanUnlockTitle => 'Débloquer votre plan familial';

  @override
  String get familyPlanBenefitDealBreakers =>
      'Points décisifs communs et compromis concrets';

  @override
  String get familyPlanBenefitRoutine =>
      'Conseils d éducation et de routine pour votre foyer';

  @override
  String get familyPlanBenefitChecklist =>
      'Coûts de la première année et liste de préparation';

  @override
  String get familyPlanFreeMatches =>
      'Les correspondances familiales sont gratuites. Un crédit de rapport débloque ce plan de décision partagé, sans abonnement.';

  @override
  String get familyPlanViewOptions => 'Voir les options du plan familial';

  @override
  String get familyQuizPastTitle => 'Quiz familial précédent';

  @override
  String get familyQuizLoadingResults => 'Chargement des résultats familiaux…';

  @override
  String get familyQuizLoadResultsFailed =>
      'Impossible de charger ces résultats de quiz familial.';

  @override
  String get familyQuizTryAgainSoon => 'Veuillez réessayer dans un instant.';

  @override
  String get familyQuizGoBack => 'Retour';

  @override
  String trainingPlanMeta(int minutes, Object difficulty) {
    return '$minutes min · niveau : $difficulty';
  }

  @override
  String trainingDayOf(int day, int total, Object title) {
    return 'Jour $day sur $total · $title';
  }

  @override
  String get trainingPreviewRoutine => 'Voir la routine du jour';

  @override
  String get trainingRepeatSession => 'Répéter la séance';

  @override
  String get trainingStartToday => 'Commencer l entraînement du jour';

  @override
  String get trainingNoPlans =>
      'Aucun plan d éducation n est encore disponible pour ce chien.';

  @override
  String get trainingPremium => 'Accès Premium';

  @override
  String trainingRoutinePreview(int days) {
    return 'Aperçu de la routine de $days jours';
  }

  @override
  String trainingRoutineLength(int days) {
    return 'Routine de $days jours';
  }

  @override
  String trainingSessionsCompleted(int completed, int total) {
    return '$completed/$total séances terminées';
  }

  @override
  String get trainingPlanFinished =>
      'Routine terminée : vous pouvez refaire une séance à tout moment';

  @override
  String trainingUnlockRoutineDays(int days) {
    return 'Débloquez les $days jours de cette routine et toute la bibliothèque d\'entraînement';
  }

  @override
  String trainingNextGoal(Object title) {
    return 'Prochain objectif : $title';
  }

  @override
  String trainingExploreRoutineDays(int days) {
    return 'Découvrez la routine de $days jours de cette race';
  }

  @override
  String trainingYourPlanDays(int days) {
    return 'Votre plan de $days jours';
  }

  @override
  String trainingDogPlanDays(Object dogName, int days, Object focus) {
    return 'Plan de $days jours de $dogName : $focus';
  }

  @override
  String trainingFreePlanCompletedDays(Object dogName, int days) {
    return '$dogName a terminé une routine gratuite de $days jours ! 🎉';
  }

  @override
  String trainingUnlockForDog(Object dogName) {
    return 'La suite pour $dogName';
  }

  @override
  String get familyQuizParticipantWaitingStatus => 'En attente';

  @override
  String get familyQuizParticipantInProgress => 'En cours';

  @override
  String get familyQuizParticipantDone => 'Terminé';

  @override
  String familyQuizParticipantYou(Object name) {
    return '$name (vous)';
  }

  @override
  String get familyQuizRemoveParticipant => 'Supprimer le participant';

  @override
  String familyQuizTradeOff(Object warning) {
    return 'Compromis : $warning';
  }

  @override
  String get familyQuizAlternativeDescription =>
      'Une alternative solide si cet équilibre convient à votre famille.';

  @override
  String get familyQuizViewBreedDetails => 'Voir les détails de la race';

  @override
  String familyQuizUnavailableBreedDescription(
    Object breedName,
    int percentage,
  ) {
    return '$breedName est une correspondance familiale à $percentage %. Ses détails ne sont pas disponibles pour le moment, mais votre résultat familial est enregistré.';
  }

  @override
  String familyQuizResultsSummary(int participants, int matches) {
    return '$participants membres de la famille · $matches meilleures correspondances';
  }

  @override
  String get familyQuizOtherCompromises => 'Autres bons compromis';

  @override
  String get familyQuizOtherCompromisesDescription =>
      'Chaque option équilibre une part différente des préférences de votre famille.';

  @override
  String get familyQuizConflictsTitle => 'Préférences familiales qui diffèrent';

  @override
  String familyConflictChoices(Object values) {
    return 'Votre famille a choisi : $values.';
  }

  @override
  String get familyConflictChoicesUnavailable =>
      'Votre famille a choisi des options différentes.';

  @override
  String get familyConflictDiscuss =>
      'Quelle option convient à tout le monde ?';

  @override
  String get familyConflictDiscussBudget =>
      'Quel montant mensuel chacun peut-il assumer ?';

  @override
  String get familyConflictDiscussAllergies =>
      'Un pelage adapté aux allergies est-il indispensable ?';

  @override
  String get familyConflictDiscussKids =>
      'Comment le chien passera-t-il du temps avec les enfants ?';

  @override
  String get familyConflictDiscussTime =>
      'Qui s\'occupera du chien lors des journées les plus chargées ?';

  @override
  String get familyReasonTrainingStyle =>
      'Correspond bien à votre approche de l\'éducation';

  @override
  String get familyWarningBarkingTolerance =>
      'Les aboiements peuvent dépasser votre tolérance';

  @override
  String get familyWarningGrooming => 'Le toilettage pourrait être exigeant';

  @override
  String get familyReasonDogRole =>
      'Correspond bien au rôle souhaité pour le chien';

  @override
  String get familyWarningGroomingBudget =>
      'Le toilettage peut peser sur votre budget';

  @override
  String get familyQuizNoSharedMatch => 'Pas encore de correspondance commune';

  @override
  String get familyQuizNoSharedMatchDescription =>
      'Les réponses de votre foyer n ont pas produit de recommandation commune fiable. Lancez une nouvelle session lorsque vous pourrez examiner ensemble les principaux compromis.';

  @override
  String get familyQuizWhyForEveryone =>
      'Pourquoi cela convient à tout le monde';

  @override
  String familyQuizStrongestNoReasons(Object breedName) {
    return '$breedName offre le meilleur équilibre entre vos besoins communs à la maison et vos préférences personnelles.';
  }

  @override
  String familyQuizStrongestWithReasons(Object reasons, Object breedName) {
    return '$reasons. Ensemble, ces éléments font de $breedName votre meilleur choix commun.';
  }

  @override
  String get familyQuizSharedPlan => 'Votre plan de décision commun';

  @override
  String familyQuizSharedPlanDescription(
    Object breedName,
    int percentage,
    int participants,
  ) {
    return '$breedName est votre correspondance familiale à $percentage %. Découvrez les compromis et le plan de la première année conçu pour $participants personnes.';
  }

  @override
  String get familyQuizPreviewPlan => 'Aperçu du plan familial';

  @override
  String familyQuizConflictSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count préférences',
      one: '1 préférence',
    );
    return 'Votre famille diffère sur $_temp0';
  }

  @override
  String familyQuizConflictSummaryDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ces différences',
      one: 'cette différence',
    );
    return 'Gardez $_temp0 à l esprit en examinant la liste des correspondances. La liste complète se trouve en bas de page.';
  }

  @override
  String get breedDetailsRemovedSaved => 'Retirée de votre profil';

  @override
  String get breedDetailsSaved => 'Enregistrée dans votre profil';

  @override
  String get breedDetailsAddMyDog => 'Ajouter comme mon chien';

  @override
  String get breedDetailsRemoveSaved => 'Retirer des favoris';

  @override
  String get breedDetailsSaveBreed => 'Enregistrer la race';

  @override
  String get breedDetailsClose => 'Fermer';

  @override
  String get breedDetailsActions => 'Vos actions';

  @override
  String get breedDetailsShareResult => 'Partager le résultat';

  @override
  String get breedReportFailed => 'Impossible de générer le rapport';

  @override
  String get breedReportAiTitle => 'Rapport IA';

  @override
  String get breedReportAiDescription =>
      'Créez un plan avec des questions avant l’adoption, des priorités d’éducation, une checklist des 30 premiers jours et des repères pour prévoir santé et dépenses. Sans estimation de prix ou de maladie non vérifiée.';

  @override
  String get breedReportGenerate => 'Générer le rapport';

  @override
  String get breedReportPremiumFeature => 'Fonction Premium';

  @override
  String get breedReportReady => 'Rapport prêt';

  @override
  String breedReportReadyDescription(Object breedName) {
    return 'Votre plan pour $breedName est prêt. Consultez la checklist des 30 premiers jours, les priorités d’éducation et les questions de préparation.';
  }

  @override
  String get breedReportViewFull => 'Voir le rapport complet';

  @override
  String get breedReportUnlocked => 'DÉBLOQUÉ';

  @override
  String get breedReportChecking => 'Vérification…';

  @override
  String get affiliateOpenFailed =>
      'Impossible d ouvrir le lien de la boutique.';

  @override
  String get historyQuizDeleted => 'Résultat du quiz supprimé';

  @override
  String get historyUndo => 'Annuler';

  @override
  String get exploreTitle => 'Dogopedia';

  @override
  String get exploreCompare => 'Comparer';

  @override
  String exploreCancelComparison(int count) {
    return 'Annuler ($count/2)';
  }

  @override
  String get exploreSearchHint => 'Rechercher des races…';

  @override
  String get exploreClearSearch => 'Effacer la recherche';

  @override
  String get exploreFilterBreeds => 'Filtrer les races';

  @override
  String get exploreQuickPicks => 'Sélection rapide';

  @override
  String get exploreEnergyLevel => 'Niveau d énergie';

  @override
  String get exploreAny => 'Tous';

  @override
  String exploreEnergyUpTo(int value) {
    return 'Jusqu à $value/5';
  }

  @override
  String get exploreSortBy => 'Trier par';

  @override
  String get exploreClearFilters => 'Effacer les filtres';

  @override
  String get exploreShowResults => 'Afficher les résultats';

  @override
  String get exploreSize => 'Taille';

  @override
  String get exploreSizeSmall => 'Petit';

  @override
  String get exploreSizeMedium => 'Moyen';

  @override
  String get exploreSizeLarge => 'Grand';

  @override
  String get exploreQuickApartment => 'Adapté à l appartement';

  @override
  String get exploreQuickKids => 'Bon avec les enfants';

  @override
  String get exploreQuickQuiet => 'Plus calme';

  @override
  String get exploreQuickLowGrooming => 'Peu d entretien';

  @override
  String get exploreQuickEasyTraining => 'Facile à éduquer';

  @override
  String get exploreQuickWarmWeather => 'Temps chaud';

  @override
  String get exploreQuickColdWeather => 'Temps froid';

  @override
  String get exploreSortAlphabetical => 'De A à Z';

  @override
  String get exploreSortBeginnerFriendly => 'Adapté aux débutants';

  @override
  String exploreFilterSize(Object size) {
    return 'Taille $size';
  }

  @override
  String exploreFilterEnergy(int value) {
    return 'Énergie jusqu à $value/5';
  }

  @override
  String exploreFilterSort(Object sort) {
    return 'Tri : $sort';
  }

  @override
  String exploreSearchCriterion(Object query) {
    return 'Recherche : “$query”';
  }

  @override
  String get exploreSelectTwo => 'Sélectionnez deux races à comparer.';

  @override
  String exploreSelectedCount(int count) {
    return '$count race sur 2 sélectionnée(s).';
  }

  @override
  String exploreShowing(Object summary) {
    return 'Affichage : $summary';
  }

  @override
  String get exploreSavedBreed => 'Race enregistrée';

  @override
  String get exploreTraitLowEnergy => 'Peu énergique';

  @override
  String get exploreTraitModerateEnergy => 'Énergie modérée';

  @override
  String get exploreTraitHighEnergy => 'Très énergique';

  @override
  String get exploreTraitFamilyFriendly => 'Adapté aux familles';

  @override
  String get exploreTraitIndependent => 'Indépendant';

  @override
  String get exploreReportUnlocked => 'Rapport débloqué';

  @override
  String get exploreQuizMatches => 'Vos correspondances du quiz';

  @override
  String get exploreFromLatestQuiz => 'Depuis votre dernier quiz';

  @override
  String get exploreRecentlyViewed => 'Consulté récemment';

  @override
  String get exploreViewDetails => 'Voir les détails';

  @override
  String get exploreSavedBreeds => 'Races enregistrées';

  @override
  String get exploreSaved => 'Enregistrée';

  @override
  String get exploreNoResults => 'Aucune race ne correspond à ces filtres';

  @override
  String get exploreNoResultsDescription =>
      'Essayez une autre recherche ou élargissez vos filtres.';

  @override
  String get exploreClearSearchAndFilters =>
      'Effacer la recherche et les filtres';

  @override
  String get exploreLoadFailed => 'Impossible de charger les races';

  @override
  String get exploreLoadFailedDescription =>
      'Vérifiez votre connexion et réessayez.';

  @override
  String get exploreCompareNow => 'Comparer maintenant';

  @override
  String get comparisonAiReportTitle => 'Votre rapport de décision IA';

  @override
  String comparisonAiReportDescription(Object breedA, Object breedB) {
    return 'Découvrez les compromis concrets entre $breedA et $breedB, ainsi que le style de vie qui convient le mieux à chaque race.';
  }

  @override
  String get comparisonOneCredit =>
      'Un crédit débloque cette comparaison. Sans abonnement.';

  @override
  String get comparisonUnlock => 'Débloquer la comparaison IA';

  @override
  String get comparisonUnlocked => 'Comparaison débloquée';

  @override
  String get comparisonUnlockedDescription =>
      'Votre verdict expert côte à côte est prêt quand vous en avez besoin.';

  @override
  String get comparisonViewFull => 'Voir la comparaison complète';

  @override
  String get comparisonTitle => 'Comparaison';

  @override
  String get comparisonChangeBreeds => 'Changer de races';

  @override
  String get comparisonEnergy => 'Niveau d énergie';

  @override
  String get comparisonSize => 'Taille';

  @override
  String get comparisonTrainability => 'Facilité d éducation';

  @override
  String get comparisonKids => 'Bon avec les enfants';

  @override
  String get comparisonBarking => 'Aboiements';

  @override
  String get comparisonGrooming => 'Entretien';

  @override
  String get comparisonWhatDiffersMost => 'Les plus grandes différences';

  @override
  String get comparisonAlignedDescription =>
      'Leurs scores clés de mode de vie sont très proches. Utilisez le verdict IA pour explorer les différences concrètes.';

  @override
  String get adoptionNoDogs => 'Aucun chien trouvé';

  @override
  String get adoptionNoDogsDescription =>
      'Nous n avons trouvé aucun chien correspondant à vos critères.\nEssayez de modifier les filtres.';

  @override
  String get adoptionClearFilters => 'Effacer les filtres';

  @override
  String adoptionFilterBreed(Object value) {
    return 'Race : $value';
  }

  @override
  String adoptionFilterCity(Object value) {
    return 'Ville : $value';
  }

  @override
  String adoptionFilterRegion(Object value) {
    return 'Région : $value';
  }

  @override
  String adoptionFilterSize(Object value) {
    return 'Taille : $value';
  }

  @override
  String adoptionFilterMaxAge(int years) {
    return 'Âge maximum : $years ans';
  }

  @override
  String get comparisonSimilar => 'Similaire';

  @override
  String get comparisonMoreEnergetic => 'Plus énergique';

  @override
  String get comparisonCalmer => 'Plus calme';

  @override
  String get comparisonLarger => 'Plus grand';

  @override
  String get comparisonMoreCompact => 'Plus compact';

  @override
  String get comparisonEasierToTrain => 'Plus facile à éduquer';

  @override
  String get comparisonMoreIndependent => 'Plus indépendant';

  @override
  String get comparisonMoreChildFriendly => 'Plus adapté aux enfants';

  @override
  String get comparisonLessChildFocused => 'Moins axé sur les enfants';

  @override
  String get comparisonMoreVocal => 'Plus vocal';

  @override
  String get comparisonQuieter => 'Plus calme';

  @override
  String get comparisonMoreGrooming => 'Plus d entretien';

  @override
  String get comparisonLowerMaintenance => 'Moins d entretien';

  @override
  String get adoptionTitle => 'Adopter un chien';

  @override
  String get adoptionFilterDogs => 'Filtrer les chiens';

  @override
  String get adoptionLocation => 'Lieu';

  @override
  String get adoptionCity => 'Ville';

  @override
  String get adoptionRegion => 'Région';

  @override
  String get adoptionSize => 'Taille';

  @override
  String get adoptionMaxAgeYears => 'Âge maximum (ans)';

  @override
  String get adoptionAny => 'Tous';

  @override
  String get adoptionClearAgeLimit => 'Effacer la limite d âge';

  @override
  String get adoptionTemperament => 'Tempérament';

  @override
  String get adoptionReset => 'Réinitialiser';

  @override
  String get adoptionApplyFilters => 'Appliquer les filtres';

  @override
  String get adoptionSizeSmall => 'Petit';

  @override
  String get adoptionSizeMedium => 'Moyen';

  @override
  String get adoptionSizeLarge => 'Grand';

  @override
  String get adoptionSizeGiant => 'Géant';

  @override
  String get adoptionSexMale => 'Mâle';

  @override
  String get adoptionSexFemale => 'Femelle';

  @override
  String get adoptionSexUnknown => 'Inconnu';

  @override
  String get adoptionStatusAvailable => 'Disponible';

  @override
  String get adoptionStatusReserved => 'Réservé';

  @override
  String get adoptionStatusAdopted => 'Adopté';

  @override
  String get adoptionStatusHidden => 'Masqué';

  @override
  String get adoptionTemperamentFriendly => 'Sociable';

  @override
  String get adoptionTemperamentCalm => 'Calme';

  @override
  String get adoptionTemperamentPlayful => 'Joueur';

  @override
  String get adoptionTemperamentIndependent => 'Indépendant';

  @override
  String get adoptionTemperamentProtective => 'Protecteur';

  @override
  String get adoptionTemperamentEnergetic => 'Énergique';

  @override
  String get adoptionShelter => 'Refuge';

  @override
  String get adoptionAge => 'Âge';

  @override
  String adoptionAgeValue(int years, int months) {
    return '$years ans, $months mois';
  }

  @override
  String get adoptionGender => 'Sexe';

  @override
  String get adoptionBreed => 'Race';

  @override
  String get adoptionDescription => 'À propos de ce chien';

  @override
  String get adoptionHealth => 'Santé';

  @override
  String get adoptionContactShelter => 'Contacter le refuge';

  @override
  String get premiumUnlocked => 'My Dogs Premium est débloqué ! 🎉';

  @override
  String get premiumPurchasePending =>
      'Achat confirmé. L\'accès Premium est en cours de synchronisation. S\'il n\'apparaît pas bientôt, restaurez vos achats.';

  @override
  String get premiumTitle => 'Débloquer My Dogs Premium';

  @override
  String premiumTitleWithDog(Object dogName) {
    return 'Débloquer la prochaine étape de $dogName';
  }

  @override
  String get premiumDescription =>
      'Construisez la routine de votre chien avec un accès complet aux plans, profils et progrès.';

  @override
  String premiumDescriptionWithDog(Object dogName, Object planTitle) {
    return 'Gardez $dogName en mouvement avec “$planTitle” et tous les plans suivants.';
  }

  @override
  String get premiumBenefitProfiles => 'Profils de chien illimités';

  @override
  String get premiumBenefitPlans => 'Tous les plans d entraînement débloqués';

  @override
  String get premiumBenefitProgress => 'Progrès et analyses complets';

  @override
  String get premiumOfferingsUnavailable =>
      'Nous n avons pas pu charger les options d abonnement. Vérifiez votre connexion et réessayez.';

  @override
  String get premiumMonthly => '📅 Mensuel';

  @override
  String get premiumMonthlySubtitle => 'Accès mensuel flexible';

  @override
  String get premiumYearly => '🏆 Annuel';

  @override
  String get premiumYearlySubtitle =>
      'Le meilleur choix pour progresser sur la durée';

  @override
  String get premiumSelectPlan => 'Choisir un plan';

  @override
  String get premiumRestorePurchases => 'Restaurer les achats';

  @override
  String get premiumLoadingPlans => 'Chargement des plans…';

  @override
  String get premiumRenewalDisclosure =>
      'Renouvellement automatique. Annulez à tout moment dans les réglages App Store.';

  @override
  String get premiumAnd => ' et ';

  @override
  String get premiumMonthlySubscription => 'abonnement mensuel';

  @override
  String get premiumYearlySubscription => 'abonnement annuel';

  @override
  String premiumContinueWithSubscription(Object cadence, Object price) {
    return 'Continuer avec $cadence · $price';
  }

  @override
  String get historyBreedReports => 'Rapports de race';

  @override
  String get historyComparisonReports => 'Rapports de comparaison';

  @override
  String get historyReportsLoadFailed => 'Impossible de charger les rapports';

  @override
  String get historyNoReports => 'Aucun rapport débloqué pour le moment';

  @override
  String get historyRefresh => 'Actualiser';

  @override
  String historySavedOn(Object date) {
    return 'Enregistré le $date';
  }

  @override
  String historyMatch(int percentage) {
    return '$percentage % de compatibilité';
  }

  @override
  String get historyShareResult => 'Partager le résultat';

  @override
  String get historyViewAiReport => 'Voir le rapport IA';

  @override
  String historyUnlocked(Object date) {
    return 'Débloqué : $date';
  }

  @override
  String get historyNoFavorites => 'Aucun favori pour le moment';

  @override
  String get historyNoFavoritesDescription =>
      'Faites le quiz pour trouver votre soulmutt !';

  @override
  String get historyExploreBreeds => 'Explorer les races';

  @override
  String historyBreedRemoved(Object breedName) {
    return '$breedName supprimé';
  }

  @override
  String familyQuizSessionCodeValue(Object code) {
    return 'Code de session : $code';
  }

  @override
  String familyQuizActiveSessionSummary(int count, Object role) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: 'Une personne',
    );
    return '$_temp0 · rôle : $role';
  }

  @override
  String familyQuizExpiresAt(Object date) {
    return 'Expire le $date';
  }

  @override
  String get familyQuizContinue => 'Continuer votre quiz familial';

  @override
  String familyQuizPastSessionSummary(int count, Object date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0 · Terminé le $date';
  }

  @override
  String get familyQuizViewResults => 'Voir les résultats';

  @override
  String get quizHistoryEmptyTitle =>
      'Vous n avez pas encore d historique de quiz';

  @override
  String get quizHistoryEmptyDescription =>
      'Faites quelques quiz pour voir votre historique ici !';

  @override
  String get quizHistoryStartQuiz => 'Commencer le quiz';

  @override
  String get quizHistoryResultsTitle => 'Résultats du quiz';

  @override
  String get addDogTakePhoto => 'Prendre une photo';

  @override
  String get addDogChoosePhoto => 'Choisir dans la bibliothèque';

  @override
  String addDogMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String trainingFreePlanCompleted(Object dogName) {
    return '$dogName a terminé le plan gratuit de 7 jours ! 🎉';
  }

  @override
  String trainingKeepMomentum(Object planTitle) {
    return 'Gardez le rythme avec $planTitle.';
  }

  @override
  String get trainingUnlockNextPlan => 'Débloquer le prochain plan';

  @override
  String get trainingRoutinesToPreview => 'Routines à prévisualiser';

  @override
  String get trainingMorePlans => 'Plus de plans';

  @override
  String get trainingMorePlansToExplore => 'Plus de plans à explorer';

  @override
  String get changelogTitle => 'Nouveautés';

  @override
  String get changelogLoadFailed =>
      'Impossible de charger le journal des modifications.';

  @override
  String get trainingPlanningProfile => 'Profil de préparation';

  @override
  String get trainingPlanningProfileDescription =>
      'Découvrez la routine dont cette race pourrait avoir besoin avant de l accueillir chez vous.';

  @override
  String trainingBreedAge(Object breedName, int age) {
    return '$breedName · $age ans';
  }

  @override
  String get trainingStreak => 'Série';

  @override
  String get trainingSessions => 'Séances';

  @override
  String get trainingProgress => 'Progrès';

  @override
  String get trainingAgeUnknown => 'Âge inconnu';

  @override
  String get breedDetailsDefaultDescription =>
      'Un merveilleux compagnon qui attend la bonne personne.';

  @override
  String historyCompatibility(Object percentage) {
    return '$percentage % DE COMPATIBILITÉ';
  }

  @override
  String get historyQuizHistory => 'Historique des quiz';

  @override
  String get historyBreeds => 'Races';

  @override
  String get historyReports => 'Rapports';

  @override
  String get familyQuizActiveSessions => 'Vos sessions actives';

  @override
  String get familyQuizActiveSessionsLoadFailed =>
      'Impossible de charger les sessions actives.';

  @override
  String get familyQuizActiveSessionsEmpty =>
      'Vos sessions familiales actives apparaîtront ici après leur création ou après avoir rejoint une session connecté.';

  @override
  String get familyQuizPastSessions => 'Quiz familiaux précédents';

  @override
  String get familyQuizPastSessionsLoadFailed =>
      'Impossible de charger les anciens quiz familiaux.';

  @override
  String get familyQuizPastSessionsEmpty =>
      'Vos quiz familiaux terminés apparaîtront ici après votre première session.';

  @override
  String get familyQuizStatusLobby => 'Salle d attente';

  @override
  String get familyQuizStatusAnalyzing => 'Analyse en cours';

  @override
  String get familyQuizStatusExpired => 'Expirée';

  @override
  String get forceUpdateTitle => 'Mise à jour requise';

  @override
  String get forceUpdateDescription =>
      'Pour continuer à utiliser Dogality, veuillez installer la dernière version. Cette mise à jour contient des corrections et améliorations importantes.';

  @override
  String get forceUpdateNow => 'METTRE À JOUR';

  @override
  String get myDogsExploreRoutine =>
      'Découvrez la routine d entraînement dont cette race peut avoir besoin';

  @override
  String get myDogsSetFirstFocus =>
      'Choisissez votre premier objectif d\'entraînement';

  @override
  String myDogsTodayFocus(Object focus) {
    return 'Aujourd hui : $focus · continuer';
  }

  @override
  String myDogsConsideringBreed(Object breedName) {
    return 'En réflexion · $breedName';
  }

  @override
  String get myDogsTrainingPlan => 'Votre plan d entraînement';

  @override
  String trainingExploreFocus(Object focus) {
    return 'Découvrez : $focus';
  }

  @override
  String trainingDogSevenDayPlan(Object dogName, Object focus) {
    return 'Plan de 7 jours de $dogName : $focus';
  }

  @override
  String get trainingBadges => 'Récompenses';

  @override
  String get trainingBadgeFirstStep => 'Premier pas';

  @override
  String get trainingBadgeFirstStepDescription => 'Première séance terminée';

  @override
  String get trainingBadgeOnFire => 'En pleine forme';

  @override
  String get trainingBadgeOnFireDescription => 'Série de 3 jours';

  @override
  String get trainingBadgeGettingGood => 'De mieux en mieux';

  @override
  String get trainingBadgeGettingGoodDescription => '10 séances terminées';

  @override
  String get trainingBadgePerfectWeek => 'Semaine parfaite';

  @override
  String get trainingBadgePerfectWeekDescription => 'Série de 7 jours';

  @override
  String get trainingBadgeFocusedPup => 'Chiot concentré';

  @override
  String get trainingBadgeFocusedPupDescription => 'Score de 50 ou plus';

  @override
  String get historyQuizResultUnavailable =>
      'Ce résultat de quiz n est plus disponible.';

  @override
  String historyNextForTopMatch(Object breedName) {
    return 'LA SUITE POUR VOTRE MEILLEUR RÉSULTAT · $breedName';
  }

  @override
  String get historyPlanReady => 'Votre plan de décision est prêt';

  @override
  String historyPlanForBreed(Object breedName) {
    return 'Votre plan de décision pour $breedName';
  }

  @override
  String get historyPlanRefresh => 'Actualisez votre plan de décision';

  @override
  String historyPlanReadyDescription(Object breedName) {
    return 'Votre plan enregistré pour $breedName est prêt quand vous en avez besoin.';
  }

  @override
  String historyPlanPreviewDescription(Object breedName) {
    return 'Découvrez pourquoi $breedName pourrait correspondre à votre quiz, puis débloquez des questions avant l’adoption, une checklist des 30 premiers jours et des repères pour prévoir santé et dépenses.';
  }

  @override
  String get historyPlanOlderDescription =>
      'Cet ancien résultat ne contient pas les réponses nécessaires à un plan personnalisé. Faites un nouveau quiz pour actualiser votre recommandation.';

  @override
  String get historyCheckingPlan => 'Vérification de votre plan…';

  @override
  String get historyViewUnlockedPlan => 'Voir votre plan débloqué';

  @override
  String historyPreviewBreedPlan(Object breedName) {
    return 'Prévisualiser le plan de $breedName';
  }

  @override
  String get historyRetakeQuiz => 'Refaire le quiz';

  @override
  String get historyCompareTopTwoTitle =>
      'Vous hésitez entre vos deux meilleurs résultats ?';

  @override
  String historyCompareTopTwoDescription(
    Object firstBreed,
    int firstPercentage,
    Object secondBreed,
    int secondPercentage,
  ) {
    return '$firstBreed ($firstPercentage %) et $secondBreed ($secondPercentage %) sont très proches. Comparez leurs compromis de mode de vie côte à côte.';
  }

  @override
  String get historyCompareTopTwoAction => 'Comparer vos meilleurs résultats';

  @override
  String get historyFamilyQuizTitle => 'Vous décidez avec quelqu un d autre ?';

  @override
  String get historyFamilyQuizDescription =>
      'Invitez les membres de votre foyer à répondre séparément et trouvez ensemble une race qui convient à tous.';

  @override
  String get historyFamilyQuizAction => 'Lancer un quiz familial';

  @override
  String get paywallTermsConnector => ' et ';

  @override
  String paywallDecisionSavings(Object amount, int percentage) {
    return 'Économisez $amount ($percentage %) par rapport à 5 Starter Packs';
  }

  @override
  String get affiliateLargeFoodTitle =>
      'La meilleure nourriture pour grandes races';

  @override
  String get affiliateSmallFoodTitle => 'Nutrition pour petits chiens';

  @override
  String get affiliateLargeFoodDescription =>
      'Formule recommandée par les vétérinaires avec soutien des articulations.';

  @override
  String get affiliateSmallFoodDescription =>
      'Formule recommandée par les vétérinaires pour un métabolisme actif.';

  @override
  String get affiliateCheckPrice => 'Voir le prix sur Amazon';

  @override
  String get affiliateActiveToysTitle => 'Jouets résistants pour chiens actifs';

  @override
  String get affiliateCozyBedsTitle => 'Paniers confortables pour se reposer';

  @override
  String get affiliateActiveToysDescription =>
      'Utilisez bien ce surplus d énergie.';

  @override
  String get affiliateCozyBedsDescription =>
      'Un endroit confortable pour se reposer.';

  @override
  String get affiliateViewBestSellers => 'Voir les meilleures ventes';

  @override
  String get breedDetailsPersonalityNeeds => 'Personnalité et besoins';

  @override
  String get breedDetailsEssentialStarterPack => 'Kit de départ essentiel';

  @override
  String breedDetailsStarterPackDescription(Object breedName) {
    return 'Articles recommandés pour les besoins spécifiques de $breedName.';
  }

  @override
  String get addDogTitle => 'Ajoutez votre chien';

  @override
  String addDogEdit(Object dogName) {
    return 'Modifier $dogName';
  }

  @override
  String addDogStepProgress(int current) {
    return 'Étape $current sur 2';
  }

  @override
  String get myDogsErrorTitle => 'Un problème est survenu';

  @override
  String get authGuestAccount => 'Compte invité';

  @override
  String get authGuestAccountDescription =>
      'Associez votre compte pour sauvegarder vos achats et vos races favorites.';

  @override
  String get homeHero =>
      'Ne vous contentez pas d adopter.\nTrouvez votre\nSoulMutt.';

  @override
  String get homeDescription =>
      'Le test de personnalité par IA qui trouve le chien adapté à votre style de vie, vos habitudes et votre foyer.';

  @override
  String get homeFindMatch => 'Trouver mon match — 2 min';

  @override
  String get homeFamilyQuiz =>
      'Vous faites le quiz ensemble ? Essayez le quiz familial';

  @override
  String get reportLoadingConnecting =>
      'Connexion à l intelligence artificielle…';

  @override
  String get reportLoadingHealth =>
      'Analyse des informations de santé de la race…';

  @override
  String get reportLoadingTraining => 'Préparation des conseils de dressage…';

  @override
  String get reportLoadingCosts =>
      'Préparation des questions pour prévoir les dépenses…';

  @override
  String get reportLoadingInsights => 'Création de conseils personnalisés…';

  @override
  String get reportLoadingFinalizing =>
      'Finalisation de votre plan de décision…';

  @override
  String trainingConsideringBreed(Object breedName) {
    return 'Vous envisagez $breedName';
  }

  @override
  String trainingAboutDog(Object dogName) {
    return 'À propos de $dogName';
  }

  @override
  String get trainingExploreSevenDayRoutine =>
      'Découvrez la routine de 7 jours de cette race';

  @override
  String get trainingYourSevenDayPlan => 'Votre plan de 7 jours';

  @override
  String get familyQuizSoloHostTitle =>
      'Vous êtes la seule personne participante pour le moment.';

  @override
  String familyQuizSoloHostDescription(Object sessionCode) {
    return 'Invitez votre famille avant de commencer si vous souhaitez l inclure au résultat commun. Code de session : $sessionCode';
  }

  @override
  String get addDogBirthDate => 'Date de naissance du chien';

  @override
  String get addDogSaveFailed =>
      'Impossible d enregistrer ce profil. Veuillez réessayer.';

  @override
  String addDogSelectedBirthDate(Object date) {
    return 'Date de naissance sélectionnée : $date';
  }

  @override
  String get shareItsAMatch => 'C’EST UN MATCH !';

  @override
  String get shareFoundSoulMutt => 'J’ai trouvé mon\nSoulMutt.';

  @override
  String shareCompatibility(int percentage) {
    return '$percentage % de compatibilité';
  }

  @override
  String get shareDogalityApp => 'Application Dogality';

  @override
  String get mailCouldNotOpen =>
      'Impossible d ouvrir votre application de messagerie.';

  @override
  String trainingLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String get trainingLevelPup => 'Chiot';

  @override
  String get trainingLevelLearner => 'Apprenti';

  @override
  String get trainingLevelGoodDog => 'Bon chien';

  @override
  String get trainingLevelPro => 'Professionnel';

  @override
  String get trainingLevelExpert => 'Spécialiste';

  @override
  String get trainingLevelChampion => 'Gagnant';

  @override
  String get familyAddendumUnlockFailed =>
      'Impossible de débloquer le plan familial. Veuillez réessayer.';

  @override
  String get authUserNotFound =>
      'Aucun compte ne correspond à ces informations.';

  @override
  String get authWrongPassword => 'Votre mot de passe est incorrect.';

  @override
  String get authEmailInUse => 'Un compte utilise déjà cette adresse e-mail.';

  @override
  String get authInvalidEmail => 'Saisissez une adresse e-mail valide.';

  @override
  String get authSignInCancelled => 'La connexion a été annulée.';

  @override
  String get imageUnavailable => 'Image indisponible';

  @override
  String get shareBreedImageFailed =>
      'Impossible de préparer l’affiche de la race pour le partage. Réessayez.';

  @override
  String get sharePosterBreedSpotlight => 'Race à découvrir';

  @override
  String get sharePosterFindYourMatch => 'Trouvez votre SoulMutt';

  @override
  String sharePosterBreedText(Object breedName, Object link) {
    return 'Découvrez le $breedName sur Dogality. Quel chien vous correspond ? $link 🐾 #Dogality';
  }

  @override
  String myDogsMixedBreedProfileDescription(Object dogName) {
    return 'Un profil de dressage général pour $dogName.';
  }

  @override
  String get familyQuizParticipantRemoved =>
      'La personne hôte vous a retiré de cette session familiale.';

  @override
  String get familyQuizSessionNotFound =>
      'Cette session familiale est introuvable. Vérifiez le code et réessayez.';

  @override
  String get familyQuizJoiningClosed =>
      'Cette session familiale a déjà commencé et ne peut plus être rejointe.';

  @override
  String get familyQuizAlreadyJoined =>
      'Vous participez déjà à cette session familiale.';

  @override
  String get familyQuizAccessDenied =>
      'Vous n avez pas accès à cette session familiale.';

  @override
  String get errorGeneric => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get errorNetwork =>
      'Impossible de se connecter. Vérifiez votre connexion et réessayez.';

  @override
  String get errorContentPreparing =>
      'Ce contenu est en cours de préparation. Veuillez réessayer dans un instant.';

  @override
  String get errorSignInRequired => 'Connectez-vous pour continuer.';

  @override
  String get errorContentGeneration =>
      'Impossible de préparer ce contenu. Veuillez réessayer.';

  @override
  String shareFamilyQuizInvite(Object sessionCode, Object inviteLink) {
    return 'Rejoignez notre quiz familial Dogality pour trouver le meilleur chien pour toute la famille. Utilisez le code $sessionCode ou ouvrez : $inviteLink';
  }

  @override
  String shareBreedResultText(Object link) {
    return 'J ai trouvé mon chien idéal sur Dogality ! Découvrez le vôtre : $link 🐶 #SoulMutt #Dogality';
  }

  @override
  String adoptionContactSubject(Object dogName) {
    return 'Demande concernant $dogName — Dogality';
  }

  @override
  String get mailFeedbackSubject => 'Retour — application Dogality';

  @override
  String get trainingSavingProgress => 'Enregistrement du progrès…';

  @override
  String get trainingSaveFailed =>
      'Impossible d’enregistrer votre progression. Réessayez.';

  @override
  String get myDogsDeleteFailed =>
      'Impossible de supprimer ce profil. Réessayez.';
}
