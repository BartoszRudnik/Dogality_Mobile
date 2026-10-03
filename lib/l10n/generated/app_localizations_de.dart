// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get dogiHello => 'Hallo, ich bin Dogi.';

  @override
  String get dogiWelcome =>
      'Erzähl mir von deinem Alltag. Ich helfe dir zu verstehen, welche Hunde zu dir passen könnten.';

  @override
  String get dogiGettingToKnowYou => 'Ich lerne dich kennen';

  @override
  String dogiProfileProgress(int answered, int total) {
    return '$answered von $total Fragen beantwortet';
  }

  @override
  String get dogiSearching => 'Ich suche Hunde, die zu deinem Alltag passen…';

  @override
  String get dogiSearchingDetail =>
      'Ich vergleiche deine Antworten mit den Rasseeigenschaften.';

  @override
  String get dogiMatchFound =>
      'Ich habe eine spannende Übereinstimmung gefunden.';

  @override
  String get dogiMatchPositive => 'Ihr habt einiges gemeinsam.';

  @override
  String get dogiMatchCautious =>
      'Einige Unterschiede im Alltag sind einen Blick wert.';

  @override
  String get dogiSeeWhy => 'Warum ihr zusammenpasst';

  @override
  String get dogiExplanation =>
      'Schauen wir uns an, was passt und wo Kompromisse nötig sein könnten. Das sind Rassetendenzen, keine Garantie für jeden einzelnen Hund.';

  @override
  String get dogiCompare =>
      'Wähle zwei Rassen. Ich helfe dir, ihre Unterschiede zu verstehen — kein Hund ist besser als der andere.';

  @override
  String get dogiCompareChooseSecond =>
      'Eine Rasse ausgewählt. Wähle eine zweite, um ihre Unterschiede zu entdecken.';

  @override
  String get dogiCompareReady =>
      'Dein Paar ist bereit. Tippe auf Vergleichen, um ihre Unterschiede zu entdecken.';

  @override
  String get dogiPremium =>
      'Dein erster Trainingserfolg ist kostenlos. Premium hilft dir, mit weiteren Zielen und siebentägigen Routinen weiterzumachen.';

  @override
  String get dogiRecovery =>
      'Versuchen wir es noch einmal. Deine Antworten sind noch da.';

  @override
  String get dogiQuestionHint =>
      'Jede Antwort hilft mir, dich besser zu verstehen. Du kannst sie später ändern.';

  @override
  String get appName => 'Dogality';

  @override
  String get settings => 'Einstellungen';

  @override
  String get account => 'Konto';

  @override
  String get appearance => 'Darstellung';

  @override
  String get theme => 'Design';

  @override
  String get language => 'Sprache';

  @override
  String get systemDefault => 'Systemstandard';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get dataAndStorage => 'Daten & Speicher';

  @override
  String get support => 'Hilfe';

  @override
  String get about => 'Über';

  @override
  String get clearSearchHistory => 'Suchverlauf löschen';

  @override
  String get clearSearchHistorySubtitle =>
      'Entfernt alle gespeicherten Rassen und Quizergebnisse';

  @override
  String get resetQuiz => 'Quiz zurücksetzen';

  @override
  String get resetQuizSubtitle => 'Löscht den aktuellen Quizfortschritt';

  @override
  String get quizResetSuccessful => 'Quiz wurde zurückgesetzt';

  @override
  String get contactUs => 'Kontakt';

  @override
  String get contactUsSubtitle => 'Feedback senden oder Fehler melden';

  @override
  String get changelog => 'Änderungen';

  @override
  String get changelogSubtitle => 'Neuigkeiten in Dogality ansehen';

  @override
  String get privacyPolicy => 'Datenschutzrichtlinie';

  @override
  String get termsOfService => 'Nutzungsbedingungen';

  @override
  String get version => 'Version';

  @override
  String get clearAllDataTitle => 'Alle Daten löschen?';

  @override
  String get clearAllDataMessage =>
      'Dadurch werden alle gespeicherten Rassen und Quizergebnisse dauerhaft gelöscht. Dies kann nicht rückgängig gemacht werden.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get dataCleared => 'Daten gelöscht';

  @override
  String get noInternetConnection =>
      'Keine Internetverbindung. Du verwendest den Offline-Modus.';

  @override
  String get hide => 'Ausblenden';

  @override
  String get connectionRestored => 'Verbindung wiederhergestellt';

  @override
  String get couldNotLaunchUrl => 'Dieser Link konnte nicht geöffnet werden.';

  @override
  String get selectLanguage => 'App-Sprache';

  @override
  String get languageSelectionHint =>
      'Wähle die Sprache für Dogality. KI-Berichte werden nur übersetzt, wenn du einen bereits freigeschalteten Bericht in einer neuen Sprache öffnest.';

  @override
  String get english => 'Englisch';

  @override
  String get spanish => 'Spanisch';

  @override
  String get french => 'Französisch';

  @override
  String get german => 'Deutsch';

  @override
  String get polish => 'Polnisch';

  @override
  String get onboardingTitle => 'Finde den Hund, der zu deinem Leben passt';

  @override
  String get onboardingDescription =>
      'Beantworte 13 kurze Fragen zu deinem Zuhause, Lebensstil und deiner Erfahrung. In etwa 2 Minuten siehst du deine besten Treffer.';

  @override
  String get onboardingNoAccountNeeded => 'Kein Konto erforderlich';

  @override
  String get onboardingStartQuiz => 'Meinen Treffer finden – 2 Min.';

  @override
  String get onboardingExploreBreeds => 'Rassen entdecken';

  @override
  String quizQuestionProgress(int current, int total) {
    return 'Frage $current von $total';
  }

  @override
  String get quizTitle => 'Dein Hundematch';

  @override
  String get quizProgressHint =>
      'Jetzt kurz antworten – du kannst jederzeit ändern oder fortsetzen.';

  @override
  String get quizLeaveTitle => 'Quiz verlassen?';

  @override
  String get quizLeaveDescription =>
      'Deine Antworten sind gespeichert. Du kannst später bei dieser Frage weitermachen.';

  @override
  String get quizKeepGoing => 'Weiter';

  @override
  String get quizLeave => 'Verlassen';

  @override
  String get quizPreviousQuestion => 'Vorherige Frage';

  @override
  String get quizBuildingRecommendation => 'Deine Empfehlung wird erstellt';

  @override
  String get quizMatchingHome =>
      'Dein Zuhause und deinen Wohnraum werden abgeglichen…';

  @override
  String get quizCheckingActivity => 'Aktivität und Zeitbedarf werden geprüft…';

  @override
  String get quizFactoringExperience =>
      'Deine Hundeerfahrung wird berücksichtigt…';

  @override
  String get quizHighlightingTradeoffs =>
      'Wichtige Abwägungen werden hervorgehoben…';

  @override
  String get paywallUnlockComparison => 'Schalte deinen Expertenvergleich frei';

  @override
  String get paywallUnlockPlan =>
      'Schalte deinen vollständigen Entscheidungsplan frei';

  @override
  String get paywallComparisonOneCredit =>
      'Ein Credit schaltet dieses Paar frei. Kein Abo.';

  @override
  String get paywallOneTimeCredits => 'Einmalige Credits. Kein Abo.';

  @override
  String get paywallComparisonBenefitVerdict =>
      'Klares Urteil für jeden Lebensstil';

  @override
  String get paywallComparisonBenefitNeeds =>
      'Energie, Training und Wohnbedarf im direkten Vergleich';

  @override
  String get paywallComparisonBenefitTradeoffs =>
      'Praktische Abwägungen vor deiner Entscheidung';

  @override
  String get paywallPlanBenefitFit =>
      'Persönliche Passung und mögliche Ausschlusskriterien';

  @override
  String get paywallPlanBenefitGuidance =>
      'Training, Gesundheit und Kosten im Überblick';

  @override
  String get paywallPlanBenefitChecklist =>
      'Praktische Checkliste für die ersten 30 Tage';

  @override
  String get paywallStarterPack => '🐾 Starterpaket';

  @override
  String get paywallStarterSubtitle => '1 KI-Bericht · der einfachste Einstieg';

  @override
  String get paywallDecisionPack => '🏆 Entscheidungspaket';

  @override
  String get paywallDecisionSubtitle => '5 KI-Berichte';

  @override
  String get paywallBestValue => 'BESTER WERT';

  @override
  String paywallPerReport(Object price) {
    return '$price pro Bericht';
  }

  @override
  String paywallBuyFor(Object price) {
    return 'Für $price kaufen';
  }

  @override
  String get paywallSelectPack => 'Paket auswählen';

  @override
  String get paywallCreditsNeverExpire =>
      'Credits verfallen nicht. Keine wiederkehrenden Kosten.';

  @override
  String get paywallPurchaseConfirming => 'Dein Kauf wird bestätigt';

  @override
  String get paywallPurchaseSaved =>
      'Dein ausstehender Kauf wurde gespeichert. Du kannst die App sicher verlassen und zurückkehren – wir prüfen ihn dann erneut.';

  @override
  String get paywallCheckCredit => 'Credit-Bestätigung prüfen';

  @override
  String get paywallOfferingsUnavailable =>
      'Kaufoptionen konnten nicht geladen werden.';

  @override
  String get paywallConnectionRetry =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get paywallReportPreview => 'DEINE KOSTENLOSE BERICHTSVORSCHAU';

  @override
  String get paywallComparisonPreview => 'DEINE KOSTENLOSE VERGLEICHSVORSCHAU';

  @override
  String paywallOwnershipPlan(Object breedName) {
    return 'Haltungsplan für $breedName';
  }

  @override
  String paywallMatchWithBreed(int percentage, Object breedName) {
    return '$percentage% Match · $breedName';
  }

  @override
  String get paywallWhyItWorks => 'Warum das zu dir passen könnte';

  @override
  String paywallConsider(Object warning) {
    return 'Beachte: $warning';
  }

  @override
  String get paywallFullPlanPreview =>
      'Schalte den vollständigen Plan frei: Gründe für den Match, wichtigste Abwägung, Fragen vor der Adoption und eine Checkliste für die ersten 30 Tage sowie Hinweise zur Gesundheits- und Kostenplanung.';

  @override
  String get paywallComparisonPreviewDescription =>
      'Du hast bereits die Faktenübersicht. Schalte das Expertenurteil, die Abwägungen im Alltag und die bessere Wahl für dein Zuhause frei.';

  @override
  String get paywallPreparingComparison => 'Dein Vergleich wird vorbereitet';

  @override
  String get paywallPreparingReport => 'Dein Bericht wird vorbereitet';

  @override
  String get paywallPaymentConfirmed => 'Zahlung bestätigt';

  @override
  String get paywallCompletingPurchase => 'Dein Kauf wird abgeschlossen';

  @override
  String get resultsTitle => 'Deine SoulMutts';

  @override
  String get resultsNoMatches => 'Noch keine Treffer verfügbar.';

  @override
  String get resultsScoreExplanation =>
      'Die Werte vergleichen deine Antworten mit Rasseeigenschaften. Sie sind weder Wahrscheinlichkeiten noch Garantien.';

  @override
  String get resultsTiedScoreExplanation =>
      'Mehrere Rassen haben diesen Wert; ihre Reihenfolge berücksichtigt weitere passende Merkmale.';

  @override
  String resultsMatch(int percentage) {
    return '$percentage% Übereinstimmung';
  }

  @override
  String get resultsNextForTopMatch => 'ALS NÄCHSTES FÜR DEINEN TOP-MATCH';

  @override
  String get resultsFamilyTitle => 'Entscheidest du mit jemand anderem?';

  @override
  String get resultsFamilyDescription =>
      'Lade deinen Haushalt ein, getrennt zu antworten. Wir finden einen gemeinsamen Match und zeigen, wo eure Vorlieben auseinandergehen.';

  @override
  String get resultsStartFamilyQuiz => 'Familienquiz starten';

  @override
  String get resultsCompareTitle =>
      'Entscheidest du zwischen deinen zwei besten Treffern?';

  @override
  String resultsCompareDescription(
    Object breedA,
    int percentageA,
    Object breedB,
    int percentageB,
  ) {
    return '$breedA ($percentageA%) vs. $breedB ($percentageB%) – vergleiche die Abwägungen im Alltag direkt.';
  }

  @override
  String get resultsCompareTopMatches => 'Deine Top-Matches vergleichen';

  @override
  String get resultsTopResult => 'TOP-ERGEBNIS AUS DEINEM QUIZ';

  @override
  String resultsMatchWithBreed(Object breedName, int percentage) {
    return '$breedName · $percentage% Match';
  }

  @override
  String get resultsOwnershipPlan => 'Dein Haltungsplan';

  @override
  String resultsPlanDescription(Object breedName) {
    return 'Für deinen Top-Match $breedName erstellt. Sieh, warum diese Rasse passen könnte, und schalte Fragen vor der Adoption, eine Checkliste für die ersten 30 Tage und Hinweise zur Gesundheits- und Kostenplanung frei.';
  }

  @override
  String resultsSeePlan(Object breedName) {
    return 'Plan für $breedName ansehen';
  }

  @override
  String get familyAddendumTitle => 'Familien-Entscheidungsergänzung';

  @override
  String get familyAddendumChecking => 'Dein Familienplan wird geprüft…';

  @override
  String get familyAddendumCreating => 'Dein Familienplan wird erstellt…';

  @override
  String get familyAddendumCheckingCredit =>
      'Deine verfügbaren Credits werden geprüft…';

  @override
  String get familyAddendumPaymentConfirmed =>
      'Zahlung bestätigt. Dein Plan wird vorbereitet…';

  @override
  String get familyAddendumLoadFailed =>
      'Dieser Familienplan konnte nicht geladen werden. Bitte versuche es erneut.';

  @override
  String familyAddendumHeader(Object breedName, int participantCount) {
    return 'Eine gemeinsame Ergänzung zu deinem Haltungsbericht für $breedName, erstellt für $participantCount Familienmitglieder.';
  }

  @override
  String get familyAddendumUnlockTitle =>
      'Schalte deine Familienergänzung frei';

  @override
  String familyAddendumUnlockDescription(Object breedName) {
    return 'Behalte deinen individuellen Bericht für $breedName. Ein Credit ergänzt für diese Familiensitzung das gemeinsame Urteil, Ausschlusskriterien und die Aufgabenverteilung.';
  }

  @override
  String get familyAddendumPreparing => 'Dein Plan wird vorbereitet…';

  @override
  String get familyAddendumUnlock => 'Familienplan freischalten';

  @override
  String get pdfTagline => 'Finde deinen perfekten Begleiter';

  @override
  String get pdfFileSuffix => 'Bericht';

  @override
  String pdfPage(int current, int total) {
    return 'Seite $current von $total';
  }

  @override
  String pdfShareSubject(Object title) {
    return '$title – Dogality-Bericht';
  }

  @override
  String pdfShareText(Object title) {
    return 'Sieh dir diesen Dogality-Bericht über $title an!';
  }

  @override
  String trainingStepProgress(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get trainingFinishPreview => 'Vorschau beenden';

  @override
  String get trainingCompleteSession => 'Training abschließen';

  @override
  String get trainingNextStep => 'Verstanden, nächster Schritt';

  @override
  String get trainingSessionComplete => 'Training abgeschlossen!';

  @override
  String trainingGreatWorkWithDog(Object dogName) {
    return 'Tolle Arbeit mit $dogName';
  }

  @override
  String trainingDayStreak(int count) {
    return '$count-Tage-Serie';
  }

  @override
  String get trainingLevelUp => 'Levelaufstieg!';

  @override
  String trainingReachedLevel(Object level) {
    return 'Du hast $level erreicht';
  }

  @override
  String get commonContinue => 'Weiter';

  @override
  String get trainingScoreLeash => 'Leinen-Score';

  @override
  String get trainingScoreRecall => 'Rückruf-Score';

  @override
  String get trainingScoreFocus => 'Fokus-Score';

  @override
  String get trainingScoreCalm => 'Ruhe-Score';

  @override
  String get trainingScoreImpulse => 'Impulskontrolle';

  @override
  String get trainingScoreBehavior => 'Verhaltens-Score';

  @override
  String trainingScoreValue(Object label, int score) {
    return '$label: $score von 100 Punkten';
  }

  @override
  String get familyQuizTitle => 'Familien-Quiz';

  @override
  String get familyQuizReopeningJoining => 'Beitritt wird wieder geöffnet…';

  @override
  String get familyQuizClosingJoining => 'Beitritt wird geschlossen…';

  @override
  String get familyQuizReopenJoining => 'Beitritt wieder öffnen';

  @override
  String get familyQuizCloseJoining => 'Beitritt schließen';

  @override
  String get familyQuizRemindFamily => 'Familie erinnern';

  @override
  String get familyQuizInviteCodeCopied => 'Einladungscode kopiert.';

  @override
  String get familyQuizCopyInviteCode => 'Einladungscode kopieren';

  @override
  String get familyQuizPendingParticipant => '1 Teilnehmer';

  @override
  String familyQuizPendingParticipants(int count) {
    return '$count Teilnehmer';
  }

  @override
  String familyQuizGenerateWithoutTitle(Object pendingPeople) {
    return 'Ohne $pendingPeople erstellen?';
  }

  @override
  String familyQuizGenerateWithoutDescription(Object pendingPeople) {
    return '$pendingPeople haben noch nicht abgeschlossen. Sie werden nicht in dieses Ergebnis einbezogen und der Beitritt wird geschlossen. Du kannst später eine neue Sitzung starten.';
  }

  @override
  String get familyQuizKeepWaiting => 'Weiter warten';

  @override
  String get familyQuizGenerateWithoutThem => 'Ohne sie erstellen';

  @override
  String familyQuizGenerateNowWithout(Object pendingPeople) {
    return 'Jetzt ohne $pendingPeople erstellen';
  }

  @override
  String get familyQuizLeaveSaved =>
      'Verlassen — deine Sitzung wird gespeichert';

  @override
  String get familyQuizFinding => 'Dein Familien-\nSoulMutt wird gefunden…';

  @override
  String get familyQuizWaiting => 'Gut gemacht!\nWarten auf die anderen…';

  @override
  String get familyQuizEveryoneDone =>
      'Alle sind fertig. Wir verbinden eure Antworten zu einem Familienergebnis.';

  @override
  String familyQuizProgress(int completed, int total, int remaining) {
    return '$completed von $total Personen sind fertig · $remaining ausstehend';
  }

  @override
  String get familyQuizHostWaitingClosed =>
      'Das Ergebnis wird automatisch berechnet, sobald die übrigen Personen fertig sind. Der Beitritt ist geschlossen, aber aktuelle Teilnehmer können noch antworten.';

  @override
  String get familyQuizHostWaitingOpen =>
      'Das Ergebnis wird automatisch berechnet, sobald die übrigen Personen fertig sind. Das Schließen des Beitritts verhindert nur neue Teilnehmer.';

  @override
  String get familyQuizParticipantWaiting =>
      'Deine Antworten sind gespeichert. Das Familienergebnis erscheint automatisch, sobald alle in dieser Sitzung fertig sind.';

  @override
  String get familyQuizSessionExpired => 'Die Sitzung läuft gleich ab.';

  @override
  String familyQuizSessionExpiresHours(int hours, int minutes) {
    return 'Sitzung läuft in $hours Std. $minutes Min. ab';
  }

  @override
  String familyQuizSessionExpiresMinutes(int minutes) {
    return 'Sitzung läuft in $minutes Min. ab';
  }

  @override
  String get familyQuizParticipants => 'Teilnehmer';

  @override
  String get familyQuizLeaveTitle => 'Quiz verlassen?';

  @override
  String get familyQuizLeaveDescription =>
      'Dein Familien-Quiz läuft noch. Du kannst später über Sitzung fortsetzen zurückkehren, aber dieser Bildschirm wird jetzt geschlossen.';

  @override
  String get familyQuizStay => 'Bleiben';

  @override
  String get familyQuizLeave => 'Verlassen';

  @override
  String get familyQuizPreviousQuestion => 'Vorherige Frage';

  @override
  String get familyQuizSavingAnswer => 'Deine Antwort wird gespeichert…';

  @override
  String get familyQuizSharedHomeDetails => 'GEMEINSAME HAUSHALTSDATEN';

  @override
  String get familyQuizSharedHomeDetailsDescription =>
      'Beantworte diese Fragen einmal für alle Menschen in deinem Haushalt.';

  @override
  String get familyQuizPersonalPreferences => 'DEINE PERSÖNLICHEN PRÄFERENZEN';

  @override
  String get familyQuizPersonalPreferencesDescription =>
      'Diese Antworten gelten nur für dich.';

  @override
  String get familyQuizFindTitle => 'Finde deinen Familien-\nSoulMutt';

  @override
  String get familyQuizFindDescription =>
      'Jede Person beantwortet das Quiz auf ihrem eigenen Gerät.\nWir finden die Rasse, die zu deiner ganzen Familie passt.';

  @override
  String get familyQuizSignInRequired => 'Anmeldung erforderlich';

  @override
  String get familyQuizSignInRequiredDescription =>
      'Das Familien-Quiz benötigt ein Konto, damit deine Sitzung gespeichert wird und du sie später fortsetzen kannst.';

  @override
  String get familyQuizSignInCreateAccount => 'Anmelden / Konto erstellen';

  @override
  String get familyQuizCreateSession => 'Familien-Sitzung erstellen';

  @override
  String get familyQuizCreateSessionDescription =>
      'Starte die gemeinsame Sitzung, lade deinen Haushalt ein und beantwortet das Quiz auf euren eigenen Geräten.';

  @override
  String get familyQuizYourName => 'Dein Name';

  @override
  String get familyQuizExampleAnna => 'z. B. Anna';

  @override
  String get familyQuizCreate => 'Sitzung erstellen';

  @override
  String get familyQuizEnterName => 'Gib deinen Namen ein, um fortzufahren.';

  @override
  String get familyQuizJoinSession => 'Familien-Sitzung beitreten';

  @override
  String get familyQuizJoinSessionDescription =>
      'Gib den Sitzungscode und deinen Namen ein, um beizutreten.';

  @override
  String get familyQuizJoinPrefilledDescription =>
      'Du wurdest zu dieser Sitzung eingeladen. Gib deinen Namen ein, um beizutreten.';

  @override
  String get familyQuizSessionCode => 'Sitzungscode';

  @override
  String get familyQuizExampleSessionCode => 'z. B. AB12CD';

  @override
  String get familyQuizExampleChris => 'z. B. Chris';

  @override
  String get familyQuizJoin => 'Sitzung beitreten';

  @override
  String get familyQuizEnterFullSessionCode =>
      'Gib den vollständigen Sitzungscode ein.';

  @override
  String get familyQuizJoinWithCode => 'Mit Code beitreten';

  @override
  String get familyQuizCouldNotSave =>
      'Deine Sitzung konnte nicht gespeichert werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get pdfGenerating => 'PDF wird erstellt…';

  @override
  String get pdfExportReport => 'Bericht exportieren';

  @override
  String get pdfDownload => 'PDF herunterladen';

  @override
  String get pdfDownloadSubtitle => 'Auf deinem Gerät speichern';

  @override
  String get pdfShare => 'PDF teilen';

  @override
  String get pdfShareSubtitle => 'Per E-Mail, Nachricht usw.';

  @override
  String get pdfDownloadSuccess => 'Bericht wurde in Downloads gespeichert';

  @override
  String get pdfShareSuccess => 'Bericht geteilt!';

  @override
  String get pdfExportFailed =>
      'PDF konnte nicht exportiert werden. Bitte versuche es erneut.';

  @override
  String reportPreviewYourMatch(int percentage) {
    return 'DEIN $percentage%-MATCH';
  }

  @override
  String reportPreviewCouldFit(Object breedName) {
    return '$breedName könnte sehr gut zu dir passen';
  }

  @override
  String get reportPreviewSignals =>
      'Dein Quiz hat die folgenden Signale hervorgehoben. Nutze sie als Ausgangspunkt, bevor du dich festlegst.';

  @override
  String get reportPreviewWhyWorks => 'Warum dieser Match funktioniert';

  @override
  String get reportPreviewWorthConsidering => 'Wichtig zu bedenken';

  @override
  String get reportSampleLabel => 'KOSTENLOSE ENTSCHEIDUNGSHILFE';

  @override
  String reportSampleCatalogRating(Object breedName, Object trait, int score) {
    return 'Dogality-Katalog — $breedName · $trait: $score/5';
  }

  @override
  String get reportSampleTraitActivity => 'Energie';

  @override
  String get reportSampleTraitGrooming => 'Pflegebedarf';

  @override
  String get reportSampleTraitNoise => 'Bellfreude';

  @override
  String get reportSampleTraitGeneral => 'Größe';

  @override
  String get reportSampleQuestionTitle => 'Eine Frage vor der Adoption';

  @override
  String get reportSampleQuestionActivity =>
      'Wann hast du an einem normalen Arbeitstag Zeit für Bewegung, Beschäftigung und Ruhe?';

  @override
  String get reportSampleQuestionGrooming =>
      'Kannst du die regelmäßige Fellpflege leisten und hast du die Verfügbarkeit von Hundesalons geprüft?';

  @override
  String get reportSampleQuestionNoise =>
      'Kommen dein Zuhause und deine Nachbarn damit zurecht, falls der Hund mehr bellt als erwartet?';

  @override
  String get reportSampleQuestionGeneral =>
      'Welche täglichen Aufgaben übernimmst du und wer kann helfen, wenn sich dein Alltag ändert?';

  @override
  String get reportSampleFirstWeekTitle =>
      'Ein konkreter Schritt für die erste Woche';

  @override
  String get reportSampleFirstWeekActivity =>
      'Plane vor dem Einzug realistische Zeiten für Aktivität und ruhige Erholung an einem normalen Arbeitstag.';

  @override
  String get reportSampleFirstWeekGrooming =>
      'Erkundige dich bei einem Hundesalon und beginne zu Hause behutsam mit belohnungsbasiertem Berührungstraining.';

  @override
  String get reportSampleFirstWeekNoise =>
      'Richte einen ruhigen Ruheplatz ein und belohne entspannte Momente vor aufregenderen Situationen.';

  @override
  String get reportSampleFirstWeekGeneral =>
      'Vereinbare einen ersten Tierarzttermin und bereite feste Abläufe für Futter, Schlaf und Lösen vor.';

  @override
  String get reportSampleCaveat =>
      'Dies ist ein Ausgangspunkt aus deinem Quiz und unserem Rassenkatalog, keine Garantie für einen einzelnen Hund.';

  @override
  String get reportPreviewUnlockFullPlan =>
      'Schalte deinen vollständigen Plan frei';

  @override
  String get reportPreviewHealth =>
      'Gesundheitsunterlagen und Fragen für die Tierarztpraxis';

  @override
  String get reportPreviewTraining => 'Praktische Trainingsschwerpunkte';

  @override
  String get reportPreviewCosts =>
      'Fragen zur Kostenplanung und Checkliste für die ersten 30 Tage';

  @override
  String get reportPreviewCreditExplanation =>
      'Deine Matches sind kostenlos. Wähle ein einmaliges Kreditpaket nur, wenn du diesen Plan freischaltest — ohne Abo. Du kannst später ein Konto erstellen, um ihn auf allen Geräten zu behalten.';

  @override
  String reportPreviewFullPlanTitle(Object breedName) {
    return 'Dein vollständiger Plan für $breedName';
  }

  @override
  String reportPreviewFullPlanDescription(int percentage) {
    return 'Schalte Fragen vor der Adoption, eine Checkliste für die ersten 30 Tage, Trainingsschwerpunkte und vorsichtige Gesundheits- und Kostenhinweise für deinen $percentage%-Match frei.';
  }

  @override
  String get reportPreviewUnlockOptions => 'Freischaltoptionen ansehen';

  @override
  String matchExplanation(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'perfectEnergy': 'Perfekter Energie-Match',
        'activityMismatch': 'Aktivitätsniveau passt nicht',
        'needsDailyExercise': 'Braucht viel tägliche Bewegung',
        'idealSize': 'Ideale Größe',
        'differentSize': 'Andere Größe als gewünscht',
        'largeApartment': 'Große Rasse für eine Wohnung',
        'needsRoom': 'Braucht mehr Platz als der Durchschnitt',
        'firstTimeChallenge': 'Sehr anspruchsvoll für Erstbesitzer',
        'beginnerChallenge': 'Kann für Anfänger schwieriger sein',
        'beginnerFriendly': 'Anfängerfreundlich',
        'highlyTrainable': 'Sehr gut trainierbar',
        'harderToTrain': 'Schwieriger zu trainieren',
        'trainingStyle': 'Passt zu deinem Trainingsstil',
        'separationRisk': 'Risiko für Trennungsangst',
        'independentNature': 'Unabhängige Natur',
        'closeCompanionship': 'Mag enge Gesellschaft',
        'goodWithChildren': 'Gut mit Kindern',
        'heatSensitive': 'Hitzeempfindlich',
        'warmWeather': 'Kommt gut mit warmem Wetter zurecht',
        'coldSensitive': 'Kälteempfindlich',
        'coldWeather': 'Kommt gut mit kaltem Wetter zurecht',
        'vocal': 'Kann sehr laut sein',
        'quietBreed': 'Ruhige Rasse',
        'highGrooming': 'Hoher Pflegebedarf',
        'lowGrooming': 'Geringer Pflegebedarf',
        'goodGuardian': 'Guter Wachhund',
        'lessProtective': 'Weniger beschützend als erwartet',
        'guardingInstincts': 'Starker Wachinstinkt',
        'companionTemperament': 'Begleiterorientiertes Temperament',
        'higherFoodCosts': 'Höhere Futterkosten',
        'higherGroomingCosts': 'Höhere Pflegekosten',
        'hypoallergenic': 'Hypoallergen',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get navQuiz => 'Quiz';

  @override
  String get navExplore => 'Rassen';

  @override
  String get navAdopt => 'Adoption';

  @override
  String get navMyDogs => 'Hunde';

  @override
  String get navProfile => 'Profil';

  @override
  String get adoptionComingSoon => 'Die Adoptionsfunktion kommt bald!';

  @override
  String get myDogsTitle => 'Meine Hunde';

  @override
  String get myDogsGuestTitle => 'Der Fortschritt deines Hundes an einem Ort.';

  @override
  String get myDogsGuestDescription =>
      'Speichere personalisiertes Training, tägliche Routinen und Meilensteine für jeden Hund, um den du dich kümmerst.';

  @override
  String get myDogsSignIn => 'Anmelden und Hund hinzufügen';

  @override
  String get myDogsFirstDogFree =>
      'Dein erster Hund und Starterplan sind kostenlos.';

  @override
  String get myDogsEmptyTitle =>
      'Starte eine Routine, die deinem Hund Freude macht.';

  @override
  String get myDogsEmptyDescription =>
      'Füge deinen Hund hinzu für einen personalisierten Tagesplan, Fortschrittsverfolgung und kleine Erfolge zum Feiern.';

  @override
  String get myDogsAdd => 'Meinen Hund hinzufügen';

  @override
  String get myDogsAddAnother => 'Weiteren Hund hinzufügen';

  @override
  String get addDogBreed => 'Rasse';

  @override
  String get addDogSelectBreed => 'Rasse auswählen';

  @override
  String addDogSelectedBreed(Object breedName) {
    return 'Ausgewählte Rasse: $breedName';
  }

  @override
  String get addDogProfilePurpose => 'Dieses Profil ist für';

  @override
  String get addDogMyDog => 'Mein Hund';

  @override
  String get addDogConsidering => 'Ich ziehe diese Rasse in Betracht';

  @override
  String get addDogName => 'Name des Hundes';

  @override
  String get addDogExampleName => 'z. B. Buddy';

  @override
  String get addDogEnterName => 'Gib einen Namen ein';

  @override
  String get addDogNext => 'Weiter';

  @override
  String get breedStatsTitle => 'Wichtige Eigenschaften';

  @override
  String get breedStatEnergy => 'Energielevel';

  @override
  String get breedStatTrainability => 'Trainierbarkeit';

  @override
  String get breedStatKids => 'Gut mit Kindern';

  @override
  String get breedStatSize => 'Größe';

  @override
  String get breedStatProtectiveness => 'Beschützerinstinkt';

  @override
  String get breedPickerSearch => 'Rassen suchen…';

  @override
  String get breedPickerMixed => 'Mischling / unbekannte Rasse';

  @override
  String get breedPickerMixedDescription =>
      'Du kannst trotzdem einen allgemeinen Trainingsplan starten';

  @override
  String breedPickerNoResults(Object query) {
    return 'Keine Rassen für $query gefunden';
  }

  @override
  String get paywallCreditConfirmationPending =>
      'Der Kauf ist abgeschlossen. Die Kreditbestätigung steht noch aus — du kannst später sicher zurückkommen.';

  @override
  String get paywallCreditsAdded =>
      'Deinem Konto wurden Credits hinzugefügt! 🎉';

  @override
  String get paywallRecoveryNotSaved =>
      'Der Kauf ist abgeschlossen, aber die Wiederherstellung konnte nicht gespeichert werden. Lass diesen Bildschirm geöffnet, während wir deine Credits bestätigen.';

  @override
  String get paywallCreditCheckUnavailable =>
      'Der Kauf ist abgeschlossen. Deine Credits konnten noch nicht geprüft werden — versuche es gleich noch einmal.';

  @override
  String get paywallPurchaseFailed =>
      'Der Kauf konnte nicht abgeschlossen werden. Bitte versuche es erneut.';

  @override
  String get paywallCouldNotOpenLink =>
      'Dieser Link konnte nicht geöffnet werden.';

  @override
  String get paywallCheckingCreditsStep => 'Deine Credits werden geprüft';

  @override
  String get commonOk => 'Alles klar';

  @override
  String historyQuizDate(Object date) {
    return 'Quiz vom $date';
  }

  @override
  String get addDogPhotoSemantics => 'Hundefoto hinzufügen oder ändern';

  @override
  String get addDogAddPhoto => 'Foto hinzufügen';

  @override
  String get addDogOptional => '(freiwillig)';

  @override
  String get addDogFirstFocus => 'Dein erstes 7-Tage-Ziel';

  @override
  String get addDogFocusRequired =>
      'Wähle das Ziel, an dem du zuerst arbeiten möchtest.';

  @override
  String get addDogFocusLeash => 'Entspannt an der Leine gehen';

  @override
  String get addDogFocusRecall => 'Zuverlässiger Rückruf';

  @override
  String get addDogFocusBarking => 'Weniger Bellen / ruhigeres Zuhause';

  @override
  String get addDogFocusAnxiety => 'Selbstvertrauen und Ruhe';

  @override
  String get addDogFocusObedience => 'Fokus und Impulskontrolle';

  @override
  String get addDogFocusDescription =>
      'Wir setzen diesen Plan zuerst und passen ihn mit deinem Fortschritt an.';

  @override
  String get addDogExperience => 'Erfahrung';

  @override
  String get addDogExperienceNew => 'Neu';

  @override
  String get addDogExperienceSome => 'Etwas Erfahrung';

  @override
  String get addDogExperienceConfident => 'Sicher';

  @override
  String get addDogTimePerDay => 'Zeit / Tag';

  @override
  String get addDogEnvironment => 'Dein Umfeld';

  @override
  String get addDogEnvironmentApartment => 'Wohnung / Stadt';

  @override
  String get addDogEnvironmentHouse => 'Haus / Garten';

  @override
  String get addDogEnvironmentMixed => 'Etwas von beidem';

  @override
  String get addDogAgeNotAdded => 'Alter nicht angegeben';

  @override
  String get addDogHowOld => 'Wie alt ist dein Hund?';

  @override
  String get addDogAddAge => 'Alter hinzufügen';

  @override
  String get addDogSkipForNow => 'Vorerst überspringen';

  @override
  String get addDogAgeLater =>
      'Du kannst es später unter Profil bearbeiten ergänzen.';

  @override
  String get addDogAgeHint => 'Optional — das hilft, die Routine anzupassen.';

  @override
  String get addDogAgeEstimate => 'Alter schätzen';

  @override
  String get addDogAgeExact => 'Genaues Datum';

  @override
  String get addDogSelectBirthDate => 'Geburtsdatum auswählen';

  @override
  String get addDogApproximateAge => 'Ungefähres Alter';

  @override
  String get addDogAgeRangeHint => 'Altersbereich auswählen';

  @override
  String get addDogAgePuppy => 'Welpe · unter 1 Jahr';

  @override
  String get addDogAgeYoung => 'Junger Erwachsener · 1–3 Jahre';

  @override
  String get addDogAgeAdult => 'Erwachsen · 4–7 Jahre';

  @override
  String get addDogAgeSenior => 'Senior · ab 8 Jahren';

  @override
  String get addDogBack => 'Zurück';

  @override
  String get addDogSave => 'Speichern';

  @override
  String get myDogsAddAnotherProfileTitle => 'Weiteres Profil hinzufügen';

  @override
  String get myDogsAdditionalProfileDescription =>
      'Dein kostenloses Hundeprofil ist bereits belegt. Du kannst weiterhin Routinen für Rassen entdecken, die du in Betracht ziehst.';

  @override
  String get myDogsExploreBreed => 'Weitere Rasse entdecken';

  @override
  String get myDogsFreePlanningProfile =>
      'Kostenloses Planungsprofil · ohne Fortschrittsverfolgung';

  @override
  String get myDogsAddPremium => 'Weiteren Hund mit Premium hinzufügen';

  @override
  String get myDogsEditProfile => 'Profil bearbeiten';

  @override
  String get myDogsRemove => 'Entfernen';

  @override
  String myDogsRemoveTitle(Object dogName) {
    return '$dogName entfernen?';
  }

  @override
  String get myDogsRemoveDescription =>
      'Das Profil wird entfernt. Gespeicherte Rassen bleiben erhalten.';

  @override
  String myDogsRemovedInSeconds(Object dogName) {
    return '$dogName wird in 5 Sekunden entfernt.';
  }

  @override
  String get myDogsUndo => 'RÜCKGÄNGIG';

  @override
  String get authError => 'Authentifizierungsfehler';

  @override
  String get authWelcomeBack => 'Willkommen zurück!';

  @override
  String get authSaveDecisionPlan => 'Speichere deinen Entscheidungsplan';

  @override
  String get authRecoverPurchases =>
      'Melde dich an, um deine Käufe wiederherzustellen.';

  @override
  String get authKeepPlanAvailable =>
      'Halte deinen Plan, Berichte und Käufe auf allen Geräten verfügbar.';

  @override
  String get authEmailAddress => 'E-Mail-Adresse';

  @override
  String get authEmailInvalid => 'Gib eine gültige E-Mail-Adresse ein';

  @override
  String get authPassword => 'Passwort';

  @override
  String get authPasswordInvalid =>
      'Das Passwort muss mindestens 6 Zeichen lang sein';

  @override
  String get authSignIn => 'Anmelden';

  @override
  String get authSignUp => 'Konto erstellen';

  @override
  String get authOr => 'ODER';

  @override
  String get authAppleSignIn => 'Mit Apple anmelden';

  @override
  String get authAppleSignUp => 'Konto mit Apple erstellen';

  @override
  String get authNoAccount => 'Noch kein Konto? ';

  @override
  String get authHasAccount => 'Bereits ein Konto? ';

  @override
  String get authRegistrationPrefix =>
      'Mit der Registrierung akzeptierst du die ';

  @override
  String get authAnd => ' und die ';

  @override
  String get authPrivacyPolicySentenceEnd => 'Datenschutzerklärung.';

  @override
  String get profileAccountSecured => 'Konto geschützt';

  @override
  String get profileLogOut => 'Abmelden';

  @override
  String get profileLogOutTitle => 'Abmelden?';

  @override
  String get profileLogOutDescription => 'Möchtest du dich wirklich abmelden?';

  @override
  String get profileConfirm => 'Bestätigen';

  @override
  String get profileDeleteAccount => 'Konto löschen';

  @override
  String get profileDeleteAccountTitle => 'Konto löschen?';

  @override
  String get profileDeleteAccountPermanent =>
      'Diese Aktion ist dauerhaft und kann nicht rückgängig gemacht werden.';

  @override
  String get profileActiveSubscriptionWarning =>
      'Ein aktives Abonnement wurde gefunden. Kündige es vor dem Löschen deines Kontos in den Apple-Abonnementeinstellungen, um zukünftige Kosten zu vermeiden.';

  @override
  String get profileSubscriptionWarning =>
      'Das Löschen deines Dogality-Kontos beendet Apple-Abonnements nicht. Falls du eines hast, kündige es in den Apple-Abonnementeinstellungen, um zukünftige Kosten zu vermeiden.';

  @override
  String profileUnusedCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gutschriften',
      one: 'Gutschrift',
    );
    return 'Du hast $count ungenutzte $_temp0, die dauerhaft verloren gehen.';
  }

  @override
  String get profileManageSubscription => 'Abonnement verwalten';

  @override
  String get profilePurchases => 'KÄUFE';

  @override
  String get profileDecisionBundleActive => 'Entscheidungspaket (aktiv)';

  @override
  String get profileUnlimitedComparisons => 'Unbegrenzte KI-Vergleiche';

  @override
  String get profileAvailableCredits => 'Verfügbare Berichtsguthaben';

  @override
  String get profileManageSubscriptionError =>
      'Apple-Abonnementeinstellungen konnten nicht geöffnet werden.';

  @override
  String get profileDeletingAccount => 'Dein Konto wird gelöscht…';

  @override
  String get profileAccountDeleted => 'Dein Konto wurde gelöscht.';

  @override
  String get profileDeleteAccountFailed =>
      'Dein Konto konnte nicht gelöscht werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get familyQuizWaitingRoom => 'Warteraum';

  @override
  String get familyQuizInviteFamily => 'Familie einladen';

  @override
  String familyQuizParticipantsCount(int count) {
    return 'Teilnehmende ($count)';
  }

  @override
  String familyQuizRemoveParticipantTitle(Object name) {
    return '$name entfernen?';
  }

  @override
  String get familyQuizRemoveParticipantDescription =>
      'Die gespeicherten Antworten dieser Person werden aus dieser Familienrunde entfernt.';

  @override
  String get familyQuizStartAlone => 'Allein starten?';

  @override
  String get familyQuizStartAloneDescription =>
      'Du bist im Moment die einzige teilnehmende Person. Du kannst später weiterhin andere einladen, solange du das Beitreten nicht schließt.';

  @override
  String get familyQuizInviteFamilyFirst => 'Zuerst Familie einladen';

  @override
  String get familyQuizStartAnyway => 'Trotzdem starten';

  @override
  String get familyQuizSetSharedHomeDetails =>
      'Gemeinsame Wohnsituation festlegen';

  @override
  String get familyQuizAnswerPreferences => 'Meine Präferenzen beantworten';

  @override
  String get familyQuizHostStartHint =>
      'Du legst zuerst die gemeinsamen Wohnbedingungen fest. Danach beantwortet jede Person nur die eigenen Präferenzen.';

  @override
  String get familyQuizParticipantStartHint =>
      'Du kannst jetzt deine Präferenzen beantworten. Der Host ergänzt die gemeinsamen Wohnbedingungen separat und deine Antworten bleiben persönlich.';

  @override
  String get familyQuizCodeCopied => 'Code wurde in die Zwischenablage kopiert';

  @override
  String get familyQuizCopyCode => 'Code kopieren';

  @override
  String get familyQuizResultsTitle => 'Familien-SoulMutts';

  @override
  String get familyQuizYourResultsTitle => 'Deine Familien-SoulMutts';

  @override
  String get familyQuizAnalyzing => 'Eure Familienantworten werden analysiert…';

  @override
  String get familyQuizStartNew => 'Neues Familienquiz starten';

  @override
  String get familyPlanNoMatch => 'Es ist noch kein Familien-Match verfügbar.';

  @override
  String get familyPlanBreedUnavailable =>
      'Diese Rasse ist derzeit nicht verfügbar.';

  @override
  String get familyPlanTitle => 'Dein Familien-Entscheidungsplan';

  @override
  String familyPlanMatch(int percentage) {
    return 'FAMILIEN-MATCH: $percentage %';
  }

  @override
  String familyPlanBreedCouldWork(Object breedName) {
    return '$breedName könnte zu eurem Haushalt passen';
  }

  @override
  String familyPlanBuiltFrom(int count) {
    return 'Erstellt aus $count Familienantworten. Der Plan gleicht eure gemeinsamen Bedürfnisse aus und zeigt die Kompromisse, die ihr zusammen klären solltet.';
  }

  @override
  String get familyPlanWhyWorks => 'Warum das für eure Familie passen kann';

  @override
  String get familyPlanDiscuss => 'Vor der Entscheidung besprechen';

  @override
  String get familyPlanUnlockTitle => 'Familienplan freischalten';

  @override
  String get familyPlanBenefitDealBreakers =>
      'Gemeinsame Ausschlusskriterien und praktische Kompromisse';

  @override
  String get familyPlanBenefitRoutine =>
      'Trainings- und Alltagsleitfaden für euren Haushalt';

  @override
  String get familyPlanBenefitChecklist =>
      'Kosten im ersten Jahr und Checkliste für die Haltung';

  @override
  String get familyPlanFreeMatches =>
      'Eure Familien-Matches sind kostenlos. Ein Berichtsguthaben schaltet diesen gemeinsamen Entscheidungsplan frei — ohne Abo.';

  @override
  String get familyPlanViewOptions => 'Optionen für den Familienplan ansehen';

  @override
  String get familyQuizPastTitle => 'Früheres Familienquiz';

  @override
  String get familyQuizLoadingResults => 'Familienergebnisse werden geladen…';

  @override
  String get familyQuizLoadResultsFailed =>
      'Diese Familienquiz-Ergebnisse konnten nicht geladen werden.';

  @override
  String get familyQuizTryAgainSoon => 'Bitte versuche es gleich noch einmal.';

  @override
  String get familyQuizGoBack => 'Zurück';

  @override
  String trainingPlanMeta(int minutes, Object difficulty) {
    return '$minutes Min. · $difficulty';
  }

  @override
  String trainingDayOf(int day, int total, Object title) {
    return 'Tag $day von $total · $title';
  }

  @override
  String get trainingPreviewRoutine => 'Heutige Routine ansehen';

  @override
  String get trainingRepeatSession => 'Sitzung wiederholen';

  @override
  String get trainingStartToday => 'Heutiges Training starten';

  @override
  String get trainingNoPlans =>
      'Für diesen Hund sind noch keine Trainingspläne verfügbar.';

  @override
  String get trainingPremium => 'Premiumzugang';

  @override
  String trainingRoutinePreview(int days) {
    return 'Vorschau der $days-Tage-Routine';
  }

  @override
  String trainingRoutineLength(int days) {
    return '$days-Tage-Routine';
  }

  @override
  String trainingSessionsCompleted(int completed, int total) {
    return '$completed/$total Sitzungen abgeschlossen';
  }

  @override
  String get trainingPlanFinished =>
      'Routine geschafft – du kannst jede Einheit wiederholen';

  @override
  String trainingUnlockRoutineDays(int days) {
    return 'Schalte alle $days Tage dieser Routine und die ganze Trainingsbibliothek frei';
  }

  @override
  String trainingNextGoal(Object title) {
    return 'Nächstes Ziel: $title';
  }

  @override
  String trainingExploreRoutineDays(int days) {
    return 'Entdecke die $days-Tage-Routine dieser Rasse';
  }

  @override
  String trainingYourPlanDays(int days) {
    return 'Dein $days-Tage-Plan';
  }

  @override
  String trainingDogPlanDays(Object dogName, int days, Object focus) {
    return '${dogName}s $days-Tage-Plan: $focus';
  }

  @override
  String trainingFreePlanCompletedDays(Object dogName, int days) {
    return '$dogName hat eine kostenlose $days-Tage-Routine geschafft! 🎉';
  }

  @override
  String trainingUnlockForDog(Object dogName) {
    return 'Als Nächstes für $dogName';
  }

  @override
  String get familyQuizParticipantWaitingStatus => 'Wartet';

  @override
  String get familyQuizParticipantInProgress => 'In Bearbeitung';

  @override
  String get familyQuizParticipantDone => 'Fertig';

  @override
  String familyQuizParticipantYou(Object name) {
    return '$name (du)';
  }

  @override
  String get familyQuizRemoveParticipant => 'Teilnehmende Person entfernen';

  @override
  String familyQuizTradeOff(Object warning) {
    return 'Abwägung: $warning';
  }

  @override
  String get familyQuizAlternativeDescription =>
      'Eine starke Alternative, wenn diese Balance für eure Familie passt.';

  @override
  String get familyQuizViewBreedDetails => 'Rassedetails ansehen';

  @override
  String familyQuizUnavailableBreedDescription(
    Object breedName,
    int percentage,
  ) {
    return '$breedName ist ein Familien-Match von $percentage %. Rassedetails sind derzeit nicht verfügbar, aber euer Familienergebnis ist gespeichert.';
  }

  @override
  String familyQuizResultsSummary(int participants, int matches) {
    return '$participants Familienmitglieder · $matches stärkste Matches';
  }

  @override
  String get familyQuizOtherCompromises => 'Weitere gute Kompromisse';

  @override
  String get familyQuizOtherCompromisesDescription =>
      'Jede Option gleicht einen anderen Teil der Präferenzen eurer Familie aus.';

  @override
  String get familyQuizConflictsTitle => 'Unterschiedliche Familienpräferenzen';

  @override
  String familyConflictChoices(Object values) {
    return 'Eure Familie hat gewählt: $values.';
  }

  @override
  String get familyConflictChoicesUnavailable =>
      'Eure Familie hat unterschiedliche Optionen gewählt.';

  @override
  String get familyConflictDiscuss => 'Welche Option können alle mittragen?';

  @override
  String get familyConflictDiscussBudget =>
      'Welchen monatlichen Betrag können alle übernehmen?';

  @override
  String get familyConflictDiscussAllergies =>
      'Ist ein allergikerfreundliches Fell für jemanden unverzichtbar?';

  @override
  String get familyConflictDiscussKids =>
      'Wie wird der Hund Zeit mit den Kindern verbringen?';

  @override
  String get familyConflictDiscussTime =>
      'Wer kümmert sich an besonders vollen Tagen um den Hund?';

  @override
  String get familyReasonTrainingStyle => 'Passt gut zu eurem Trainingsstil';

  @override
  String get familyWarningBarkingTolerance =>
      'Könnte lauter sein, als euch lieb ist';

  @override
  String get familyWarningGrooming => 'Der Pflegeaufwand könnte hoch sein';

  @override
  String get familyReasonDogRole =>
      'Passt gut zur gewünschten Rolle des Hundes';

  @override
  String get familyWarningGroomingBudget =>
      'Die Fellpflege könnte euer Budget belasten';

  @override
  String get familyQuizNoSharedMatch => 'Noch kein gemeinsames Match';

  @override
  String get familyQuizNoSharedMatchDescription =>
      'Die Antworten eures Haushalts haben keine verlässliche gemeinsame Empfehlung ergeben. Startet eine neue Sitzung, wenn ihr die wichtigsten Abwägungen gemeinsam besprechen möchtet.';

  @override
  String get familyQuizWhyForEveryone => 'Warum das für alle passt';

  @override
  String familyQuizStrongestNoReasons(Object breedName) {
    return '$breedName bietet die stärkste Balance aus euren gemeinsamen Wohnbedürfnissen und persönlichen Präferenzen.';
  }

  @override
  String familyQuizStrongestWithReasons(Object reasons, Object breedName) {
    return '$reasons. Zusammen machen sie $breedName zu eurem stärksten gemeinsamen Match.';
  }

  @override
  String get familyQuizSharedPlan => 'Euer gemeinsamer Entscheidungsplan';

  @override
  String familyQuizSharedPlanDescription(
    Object breedName,
    int percentage,
    int participants,
  ) {
    return '$breedName ist euer Familien-Match von $percentage %. Sieh dir die Abwägungen und den Plan fürs erste Jahr für $participants Personen an.';
  }

  @override
  String get familyQuizPreviewPlan => 'Familienplan ansehen';

  @override
  String familyQuizConflictSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Präferenzen',
      one: '1 Präferenz',
    );
    return 'Eure Familie unterscheidet sich bei $_temp0';
  }

  @override
  String familyQuizConflictSummaryDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'diese Unterschiede',
      one: 'diesen Unterschied',
    );
    return 'Behalte $_temp0 im Blick, während du die Matchliste ansiehst. Die vollständige Liste steht am Ende der Seite.';
  }

  @override
  String get breedDetailsRemovedSaved => 'Aus deinem Profil entfernt';

  @override
  String get breedDetailsSaved => 'In deinem Profil gespeichert';

  @override
  String get breedDetailsAddMyDog => 'Als meinen Hund hinzufügen';

  @override
  String get breedDetailsRemoveSaved => 'Aus Gespeicherten entfernen';

  @override
  String get breedDetailsSaveBreed => 'Rasse speichern';

  @override
  String get breedDetailsClose => 'Schließen';

  @override
  String get breedDetailsActions => 'Aktionen';

  @override
  String get breedDetailsShareResult => 'Ergebnis teilen';

  @override
  String get breedReportFailed => 'Bericht konnte nicht erstellt werden';

  @override
  String get breedReportAiTitle => 'KI-Bericht';

  @override
  String get breedReportAiDescription =>
      'Erstelle einen Entscheidungsplan mit Fragen vor der Adoption, Trainingsschwerpunkten, einer Checkliste für die ersten 30 Tage und Hinweisen zur Gesundheits- und Kostenplanung. Ohne unbestätigte Preis- oder Krankheitsprognosen.';

  @override
  String get breedReportGenerate => 'Bericht erstellen';

  @override
  String get breedReportPremiumFeature => 'Premium-Funktion';

  @override
  String get breedReportReady => 'Bericht bereit';

  @override
  String breedReportReadyDescription(Object breedName) {
    return 'Dein Plan für $breedName ist bereit. Sieh dir die Checkliste für die ersten 30 Tage, Trainingsschwerpunkte und Fragen zur Vorbereitung an.';
  }

  @override
  String get breedReportViewFull => 'Vollständigen Bericht ansehen';

  @override
  String get breedReportUnlocked => 'FREIGESCHALTET';

  @override
  String get breedReportChecking => 'Wird geprüft…';

  @override
  String get affiliateOpenFailed =>
      'Der Shop-Link konnte nicht geöffnet werden.';

  @override
  String get historyQuizDeleted => 'Quiz-Ergebnis gelöscht';

  @override
  String get historyUndo => 'Rückgängig';

  @override
  String get exploreTitle => 'Dogopedia';

  @override
  String get exploreCompare => 'Vergleichen';

  @override
  String exploreCancelComparison(int count) {
    return 'Abbrechen ($count/2)';
  }

  @override
  String get exploreSearchHint => 'Rassen suchen…';

  @override
  String get exploreClearSearch => 'Suche löschen';

  @override
  String get exploreFilterBreeds => 'Rassen filtern';

  @override
  String get exploreQuickPicks => 'Schnellauswahl';

  @override
  String get exploreEnergyLevel => 'Energielevel';

  @override
  String get exploreAny => 'Beliebig';

  @override
  String exploreEnergyUpTo(int value) {
    return 'Bis zu $value/5';
  }

  @override
  String get exploreSortBy => 'Sortieren nach';

  @override
  String get exploreClearFilters => 'Filter löschen';

  @override
  String get exploreShowResults => 'Ergebnisse anzeigen';

  @override
  String get exploreSize => 'Größe';

  @override
  String get exploreSizeSmall => 'Klein';

  @override
  String get exploreSizeMedium => 'Mittel';

  @override
  String get exploreSizeLarge => 'Groß';

  @override
  String get exploreQuickApartment => 'Wohnungsfreundlich';

  @override
  String get exploreQuickKids => 'Gut mit Kindern';

  @override
  String get exploreQuickQuiet => 'Ruhig';

  @override
  String get exploreQuickLowGrooming => 'Wenig Pflege';

  @override
  String get exploreQuickEasyTraining => 'Leicht zu trainieren';

  @override
  String get exploreQuickWarmWeather => 'Warmes Wetter';

  @override
  String get exploreQuickColdWeather => 'Kaltes Wetter';

  @override
  String get exploreSortAlphabetical => 'Alphabetisch';

  @override
  String get exploreSortBeginnerFriendly => 'Anfängerfreundlich';

  @override
  String exploreFilterSize(Object size) {
    return 'Größe $size';
  }

  @override
  String exploreFilterEnergy(int value) {
    return 'Energie bis $value/5';
  }

  @override
  String exploreFilterSort(Object sort) {
    return 'Sortierung: $sort';
  }

  @override
  String exploreSearchCriterion(Object query) {
    return 'Suche: “$query”';
  }

  @override
  String get exploreSelectTwo => 'Wähle zwei Rassen zum Vergleichen aus.';

  @override
  String exploreSelectedCount(int count) {
    return '$count von 2 Rassen ausgewählt.';
  }

  @override
  String exploreShowing(Object summary) {
    return 'Anzeige: $summary';
  }

  @override
  String get exploreSavedBreed => 'Gespeicherte Rasse';

  @override
  String get exploreTraitLowEnergy => 'Wenig Energie';

  @override
  String get exploreTraitModerateEnergy => 'Mäßige Energie';

  @override
  String get exploreTraitHighEnergy => 'Hohe Energie';

  @override
  String get exploreTraitFamilyFriendly => 'Familienfreundlich';

  @override
  String get exploreTraitIndependent => 'Unabhängig';

  @override
  String get exploreReportUnlocked => 'Bericht freigeschaltet';

  @override
  String get exploreQuizMatches => 'Deine Quiz-Matches';

  @override
  String get exploreFromLatestQuiz => 'Aus deinem letzten Quiz';

  @override
  String get exploreRecentlyViewed => 'Kürzlich angesehen';

  @override
  String get exploreViewDetails => 'Details ansehen';

  @override
  String get exploreSavedBreeds => 'Gespeicherte Rassen';

  @override
  String get exploreSaved => 'Gespeichert';

  @override
  String get exploreNoResults => 'Keine Rassen passen zu diesen Filtern';

  @override
  String get exploreNoResultsDescription =>
      'Probiere eine andere Suche oder erweitere deine Filter.';

  @override
  String get exploreClearSearchAndFilters => 'Suche und Filter löschen';

  @override
  String get exploreLoadFailed => 'Rassen konnten nicht geladen werden';

  @override
  String get exploreLoadFailedDescription =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get exploreCompareNow => 'Jetzt vergleichen';

  @override
  String get comparisonAiReportTitle => 'Dein KI-Entscheidungsbericht';

  @override
  String comparisonAiReportDescription(Object breedA, Object breedB) {
    return 'Sieh dir die praktischen Abwägungen zwischen $breedA und $breedB an und erfahre, welcher Lebensstil am besten zu jeder Rasse passt.';
  }

  @override
  String get comparisonOneCredit =>
      'Ein Guthaben schaltet diesen Vergleich frei. Ohne Abo.';

  @override
  String get comparisonUnlock => 'KI-Vergleich freischalten';

  @override
  String get comparisonUnlocked => 'Vergleich freigeschaltet';

  @override
  String get comparisonUnlockedDescription =>
      'Dein Expertenurteil im direkten Vergleich ist jederzeit bereit.';

  @override
  String get comparisonViewFull => 'Vollständigen Vergleich ansehen';

  @override
  String get comparisonTitle => 'Vergleich';

  @override
  String get comparisonChangeBreeds => 'Rassen ändern';

  @override
  String get comparisonEnergy => 'Energielevel';

  @override
  String get comparisonSize => 'Größe';

  @override
  String get comparisonTrainability => 'Trainierbarkeit';

  @override
  String get comparisonKids => 'Gut mit Kindern';

  @override
  String get comparisonBarking => 'Bellen';

  @override
  String get comparisonGrooming => 'Pflege';

  @override
  String get comparisonWhatDiffersMost => 'Die größten Unterschiede';

  @override
  String get comparisonAlignedDescription =>
      'Ihre wichtigsten Lebensstilwerte liegen nah beieinander. Nutze das KI-Urteil, um die praktischen Unterschiede zu erkunden.';

  @override
  String get adoptionNoDogs => 'Keine Hunde gefunden';

  @override
  String get adoptionNoDogsDescription =>
      'Wir haben keine Hunde gefunden, die deinen Kriterien entsprechen.\nVersuche, die Filter zu ändern.';

  @override
  String get adoptionClearFilters => 'Filter löschen';

  @override
  String adoptionFilterBreed(Object value) {
    return 'Rasse: $value';
  }

  @override
  String adoptionFilterCity(Object value) {
    return 'Stadt: $value';
  }

  @override
  String adoptionFilterRegion(Object value) {
    return 'Gebiet: $value';
  }

  @override
  String adoptionFilterSize(Object value) {
    return 'Größe: $value';
  }

  @override
  String adoptionFilterMaxAge(int years) {
    return 'Maximales Alter: $years Jahre';
  }

  @override
  String get comparisonSimilar => 'Ähnlich';

  @override
  String get comparisonMoreEnergetic => 'Energiegeladener';

  @override
  String get comparisonCalmer => 'Ruhiger';

  @override
  String get comparisonLarger => 'Größer';

  @override
  String get comparisonMoreCompact => 'Kompakter';

  @override
  String get comparisonEasierToTrain => 'Leichter zu trainieren';

  @override
  String get comparisonMoreIndependent => 'Unabhängiger';

  @override
  String get comparisonMoreChildFriendly => 'Kinderfreundlicher';

  @override
  String get comparisonLessChildFocused => 'Weniger auf Kinder ausgerichtet';

  @override
  String get comparisonMoreVocal => 'Stimmfreudiger';

  @override
  String get comparisonQuieter => 'Ruhiger';

  @override
  String get comparisonMoreGrooming => 'Mehr Pflege';

  @override
  String get comparisonLowerMaintenance => 'Weniger Pflege';

  @override
  String get adoptionTitle => 'Einen Hund adoptieren';

  @override
  String get adoptionFilterDogs => 'Hunde filtern';

  @override
  String get adoptionLocation => 'Ort';

  @override
  String get adoptionCity => 'Stadt';

  @override
  String get adoptionRegion => 'Gebiet';

  @override
  String get adoptionSize => 'Größe';

  @override
  String get adoptionMaxAgeYears => 'Höchstalter (Jahre)';

  @override
  String get adoptionAny => 'Beliebig';

  @override
  String get adoptionClearAgeLimit => 'Altersgrenze löschen';

  @override
  String get adoptionTemperament => 'Wesen';

  @override
  String get adoptionReset => 'Zurücksetzen';

  @override
  String get adoptionApplyFilters => 'Filter anwenden';

  @override
  String get adoptionSizeSmall => 'Klein';

  @override
  String get adoptionSizeMedium => 'Mittel';

  @override
  String get adoptionSizeLarge => 'Groß';

  @override
  String get adoptionSizeGiant => 'Sehr groß';

  @override
  String get adoptionSexMale => 'Rüde';

  @override
  String get adoptionSexFemale => 'Hündin';

  @override
  String get adoptionSexUnknown => 'Unbekannt';

  @override
  String get adoptionStatusAvailable => 'Verfügbar';

  @override
  String get adoptionStatusReserved => 'Reserviert';

  @override
  String get adoptionStatusAdopted => 'Adoptiert';

  @override
  String get adoptionStatusHidden => 'Ausgeblendet';

  @override
  String get adoptionTemperamentFriendly => 'Freundlich';

  @override
  String get adoptionTemperamentCalm => 'Ruhig';

  @override
  String get adoptionTemperamentPlayful => 'Verspielt';

  @override
  String get adoptionTemperamentIndependent => 'Unabhängig';

  @override
  String get adoptionTemperamentProtective => 'Beschützend';

  @override
  String get adoptionTemperamentEnergetic => 'Energiegeladen';

  @override
  String get adoptionShelter => 'Tierheim';

  @override
  String get adoptionAge => 'Alter';

  @override
  String adoptionAgeValue(int years, int months) {
    return '$years Jahre, $months Monate';
  }

  @override
  String get adoptionGender => 'Geschlecht';

  @override
  String get adoptionBreed => 'Rasse';

  @override
  String get adoptionDescription => 'Beschreibung';

  @override
  String get adoptionHealth => 'Gesundheit';

  @override
  String get adoptionContactShelter => 'Tierheim kontaktieren';

  @override
  String get premiumUnlocked => 'My Dogs Premium ist freigeschaltet! 🎉';

  @override
  String get premiumPurchasePending =>
      'Kauf bestätigt. Der Premium-Zugang wird synchronisiert. Falls er nicht bald erscheint, stelle deine Käufe wieder her.';

  @override
  String get premiumTitle => 'My Dogs Premium freischalten';

  @override
  String premiumTitleWithDog(Object dogName) {
    return 'Den nächsten Schritt für $dogName freischalten';
  }

  @override
  String get premiumDescription =>
      'Baue die Routine deines Hundes mit vollem Zugriff auf Pläne, Profile und Fortschritt auf.';

  @override
  String premiumDescriptionWithDog(Object dogName, Object planTitle) {
    return 'Halte $dogName mit „$planTitle“ und allen folgenden Plänen in Bewegung.';
  }

  @override
  String get premiumBenefitProfiles => 'Unbegrenzte Hundeprofile';

  @override
  String get premiumBenefitPlans => 'Alle Trainingspläne freigeschaltet';

  @override
  String get premiumBenefitProgress =>
      'Vollständiger Fortschritt und Einblicke';

  @override
  String get premiumOfferingsUnavailable =>
      'Wir konnten keine Abo-Optionen laden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get premiumMonthly => '📅 Monatlich';

  @override
  String get premiumMonthlySubtitle => 'Flexibler monatlicher Zugang';

  @override
  String get premiumYearly => '🏆 Jährlich';

  @override
  String get premiumYearlySubtitle =>
      'Der beste Wert für langfristige Fortschritte';

  @override
  String get premiumSelectPlan => 'Plan auswählen';

  @override
  String get premiumRestorePurchases => 'Käufe wiederherstellen';

  @override
  String get premiumLoadingPlans => 'Pläne werden geladen…';

  @override
  String get premiumRenewalDisclosure =>
      'Automatische Verlängerung. Jederzeit in den App-Store-Einstellungen kündbar.';

  @override
  String get premiumAnd => ' und ';

  @override
  String get premiumMonthlySubscription => 'monatliches Abo';

  @override
  String get premiumYearlySubscription => 'jährliches Abo';

  @override
  String premiumContinueWithSubscription(Object cadence, Object price) {
    return 'Weiter mit $cadence · $price';
  }

  @override
  String get historyBreedReports => 'Rasseberichte';

  @override
  String get historyComparisonReports => 'Vergleichsberichte';

  @override
  String get historyReportsLoadFailed =>
      'Berichte konnten nicht geladen werden';

  @override
  String get historyNoReports => 'Noch keine Berichte freigeschaltet';

  @override
  String get historyRefresh => 'Aktualisieren';

  @override
  String historySavedOn(Object date) {
    return 'Gespeichert am $date';
  }

  @override
  String historyMatch(int percentage) {
    return '$percentage % Übereinstimmung';
  }

  @override
  String get historyShareResult => 'Ergebnis teilen';

  @override
  String get historyViewAiReport => 'KI-Bericht ansehen';

  @override
  String historyUnlocked(Object date) {
    return 'Freigeschaltet: $date';
  }

  @override
  String get historyNoFavorites => 'Noch keine Favoriten';

  @override
  String get historyNoFavoritesDescription =>
      'Mach das Quiz und finde deinen Soulmutt!';

  @override
  String get historyExploreBreeds => 'Rassen entdecken';

  @override
  String historyBreedRemoved(Object breedName) {
    return '$breedName entfernt';
  }

  @override
  String familyQuizSessionCodeValue(Object code) {
    return 'Sitzungscode: $code';
  }

  @override
  String familyQuizActiveSessionSummary(int count, Object role) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer',
      one: '1 Teilnehmer',
    );
    return '$_temp0 · $role';
  }

  @override
  String familyQuizExpiresAt(Object date) {
    return 'Läuft ab: $date';
  }

  @override
  String get familyQuizContinue => 'Familienquiz fortsetzen';

  @override
  String familyQuizPastSessionSummary(int count, Object date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer',
      one: '1 Teilnehmer',
    );
    return '$_temp0 · Beendet: $date';
  }

  @override
  String get familyQuizViewResults => 'Ergebnisse ansehen';

  @override
  String get quizHistoryEmptyTitle => 'Du hast noch keinen Quizverlauf';

  @override
  String get quizHistoryEmptyDescription =>
      'Mach ein paar Quizze, um deinen Verlauf hier zu sehen!';

  @override
  String get quizHistoryStartQuiz => 'Quiz starten';

  @override
  String get quizHistoryResultsTitle => 'Quiz-Ergebnisse';

  @override
  String get addDogTakePhoto => 'Foto aufnehmen';

  @override
  String get addDogChoosePhoto => 'Aus der Mediathek wählen';

  @override
  String addDogMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String trainingFreePlanCompleted(Object dogName) {
    return '$dogName hat den kostenlosen 7-Tage-Plan abgeschlossen! 🎉';
  }

  @override
  String trainingKeepMomentum(Object planTitle) {
    return 'Bleib mit $planTitle dran.';
  }

  @override
  String get trainingUnlockNextPlan => 'Nächsten Plan freischalten';

  @override
  String get trainingRoutinesToPreview => 'Routinen zur Vorschau';

  @override
  String get trainingMorePlans => 'Weitere Pläne';

  @override
  String get trainingMorePlansToExplore => 'Weitere Pläne zum Entdecken';

  @override
  String get changelogTitle => 'Neuigkeiten';

  @override
  String get changelogLoadFailed =>
      'Änderungsprotokoll konnte nicht geladen werden.';

  @override
  String get trainingPlanningProfile => 'Planungsprofil';

  @override
  String get trainingPlanningProfileDescription =>
      'Entdecke die Routine, die diese Rasse vor ihrem Einzug bei dir brauchen könnte.';

  @override
  String trainingBreedAge(Object breedName, int age) {
    return '$breedName · $age Jahre alt';
  }

  @override
  String get trainingStreak => 'Serie';

  @override
  String get trainingSessions => 'Einheiten';

  @override
  String get trainingProgress => 'Fortschritt';

  @override
  String get trainingAgeUnknown => 'Alter unbekannt';

  @override
  String get breedDetailsDefaultDescription =>
      'Ein wunderbarer Begleiter, der auf die richtige Person wartet.';

  @override
  String historyCompatibility(Object percentage) {
    return '$percentage % KOMPATIBILITÄT';
  }

  @override
  String get historyQuizHistory => 'Quizverlauf';

  @override
  String get historyBreeds => 'Rassen';

  @override
  String get historyReports => 'Berichte';

  @override
  String get familyQuizActiveSessions => 'Deine aktiven Sitzungen';

  @override
  String get familyQuizActiveSessionsLoadFailed =>
      'Aktive Sitzungen konnten nicht geladen werden.';

  @override
  String get familyQuizActiveSessionsEmpty =>
      'Deine aktiven Familiensitzungen erscheinen hier, sobald du angemeldet eine erstellst oder einer beitrittst.';

  @override
  String get familyQuizPastSessions => 'Frühere Familien-Quizze';

  @override
  String get familyQuizPastSessionsLoadFailed =>
      'Frühere Familien-Quizze konnten nicht geladen werden.';

  @override
  String get familyQuizPastSessionsEmpty =>
      'Deine abgeschlossenen Familien-Quizze erscheinen hier nach deiner ersten abgeschlossenen Sitzung.';

  @override
  String get familyQuizStatusLobby => 'Warteraum';

  @override
  String get familyQuizStatusAnalyzing => 'Wird analysiert';

  @override
  String get familyQuizStatusExpired => 'Abgelaufen';

  @override
  String get forceUpdateTitle => 'Update erforderlich';

  @override
  String get forceUpdateDescription =>
      'Bitte aktualisiere Dogality auf die neueste Version, um die App weiter zu nutzen. Dieses Update enthält wichtige Fehlerbehebungen und Verbesserungen.';

  @override
  String get forceUpdateNow => 'JETZT AKTUALISIEREN';

  @override
  String get myDogsExploreRoutine =>
      'Entdecke die Trainingsroutine, die diese Rasse brauchen könnte';

  @override
  String get myDogsSetFirstFocus => 'Wähle dein erstes Trainingsziel';

  @override
  String myDogsTodayFocus(Object focus) {
    return 'Heute: $focus · weiter';
  }

  @override
  String myDogsConsideringBreed(Object breedName) {
    return 'In Betracht · $breedName';
  }

  @override
  String get myDogsTrainingPlan => 'Dein Trainingsplan';

  @override
  String trainingExploreFocus(Object focus) {
    return 'Entdecke: $focus';
  }

  @override
  String trainingDogSevenDayPlan(Object dogName, Object focus) {
    return '7-Tage-Plan für $dogName: $focus';
  }

  @override
  String get trainingBadges => 'Abzeichen';

  @override
  String get trainingBadgeFirstStep => 'Erster Schritt';

  @override
  String get trainingBadgeFirstStepDescription => 'Erste Einheit abgeschlossen';

  @override
  String get trainingBadgeOnFire => 'Im Flow';

  @override
  String get trainingBadgeOnFireDescription => '3-Tage-Serie';

  @override
  String get trainingBadgeGettingGood => 'Gut dabei';

  @override
  String get trainingBadgeGettingGoodDescription => '10 Einheiten geschafft';

  @override
  String get trainingBadgePerfectWeek => 'Perfekte Woche';

  @override
  String get trainingBadgePerfectWeekDescription => '7-Tage-Serie';

  @override
  String get trainingBadgeFocusedPup => 'Fokussierter Hund';

  @override
  String get trainingBadgeFocusedPupDescription => 'Wert von 50 oder mehr';

  @override
  String get historyQuizResultUnavailable =>
      'Dieses Quizergebnis ist nicht mehr verfügbar.';

  @override
  String historyNextForTopMatch(Object breedName) {
    return 'ALS NÄCHSTES FÜR DEINEN TOP-MATCH · $breedName';
  }

  @override
  String get historyPlanReady => 'Dein Entscheidungsplan ist bereit';

  @override
  String historyPlanForBreed(Object breedName) {
    return 'Dein Entscheidungsplan für $breedName';
  }

  @override
  String get historyPlanRefresh => 'Aktualisiere deinen Entscheidungsplan';

  @override
  String historyPlanReadyDescription(Object breedName) {
    return 'Dein gespeicherter Plan für $breedName ist bereit, wann immer du ihn brauchst.';
  }

  @override
  String historyPlanPreviewDescription(Object breedName) {
    return 'Sieh, warum $breedName zu deinem Quiz passen könnte, und schalte Fragen vor der Adoption, eine Checkliste für die ersten 30 Tage und Hinweise zur Gesundheits- und Kostenplanung frei.';
  }

  @override
  String get historyPlanOlderDescription =>
      'Dieses ältere Ergebnis enthält nicht die Antworten, die für einen individuellen Plan nötig sind. Wiederhole das Quiz, um deine Empfehlung zu aktualisieren.';

  @override
  String get historyCheckingPlan => 'Dein Plan wird geprüft…';

  @override
  String get historyViewUnlockedPlan => 'Deinen freigeschalteten Plan ansehen';

  @override
  String historyPreviewBreedPlan(Object breedName) {
    return 'Plan für $breedName ansehen';
  }

  @override
  String get historyRetakeQuiz => 'Quiz wiederholen';

  @override
  String get historyCompareTopTwoTitle =>
      'Entscheidest du zwischen deinen Top zwei?';

  @override
  String historyCompareTopTwoDescription(
    Object firstBreed,
    int firstPercentage,
    Object secondBreed,
    int secondPercentage,
  ) {
    return '$firstBreed ($firstPercentage %) und $secondBreed ($secondPercentage %) liegen dicht beieinander. Vergleiche die Unterschiede im Alltag direkt.';
  }

  @override
  String get historyCompareTopTwoAction => 'Deine Top-Matches vergleichen';

  @override
  String get historyFamilyQuizTitle =>
      'Entscheidest du gemeinsam mit jemandem?';

  @override
  String get historyFamilyQuizDescription =>
      'Lade deinen Haushalt ein, getrennt zu antworten und gemeinsam einen passenden Match zu finden.';

  @override
  String get historyFamilyQuizAction => 'Familien-Quiz starten';

  @override
  String get paywallTermsConnector => ' und ';

  @override
  String paywallDecisionSavings(Object amount, int percentage) {
    return 'Spare $amount ($percentage %) gegenüber 5 Starter Packs';
  }

  @override
  String get affiliateLargeFoodTitle => 'Bestes Futter für große Rassen';

  @override
  String get affiliateSmallFoodTitle => 'Ernährung für kleine Hunde';

  @override
  String get affiliateLargeFoodDescription =>
      'Von Tierärzten empfohlene Rezeptur mit Unterstützung für die Gelenke.';

  @override
  String get affiliateSmallFoodDescription =>
      'Von Tierärzten empfohlene Rezeptur für einen aktiven Stoffwechsel.';

  @override
  String get affiliateCheckPrice => 'Preis bei Amazon prüfen';

  @override
  String get affiliateActiveToysTitle => 'Robustes Spielzeug für aktive Hunde';

  @override
  String get affiliateCozyBedsTitle => 'Gemütliche Betten zum Ausruhen';

  @override
  String get affiliateActiveToysDescription =>
      'Nutze diese zusätzliche Energie sinnvoll.';

  @override
  String get affiliateCozyBedsDescription => 'Ein bequemer Platz zum Ausruhen.';

  @override
  String get affiliateViewBestSellers => 'Bestseller ansehen';

  @override
  String get breedDetailsPersonalityNeeds => 'Charakter und Bedürfnisse';

  @override
  String get breedDetailsEssentialStarterPack => 'Wichtiges Starterpaket';

  @override
  String breedDetailsStarterPackDescription(Object breedName) {
    return 'Empfohlene Produkte für die besonderen Bedürfnisse von $breedName.';
  }

  @override
  String get addDogTitle => 'Füge deinen Hund hinzu';

  @override
  String addDogEdit(Object dogName) {
    return '$dogName bearbeiten';
  }

  @override
  String addDogStepProgress(int current) {
    return 'Schritt $current von 2';
  }

  @override
  String get myDogsErrorTitle => 'Etwas ist schiefgelaufen';

  @override
  String get authGuestAccount => 'Gastkonto';

  @override
  String get authGuestAccountDescription =>
      'Verknüpfe dein Konto, um Käufe und gespeicherte Rassen zu behalten.';

  @override
  String get homeHero => 'Adoptiere nicht einfach.\nFinde deinen\nSoulMutt.';

  @override
  String get homeDescription =>
      'Der KI-gestützte Persönlichkeitstest, der einen Hund zu deinem Lebensstil, deinen Gewohnheiten und deinem Zuhause findet.';

  @override
  String get homeFindMatch => 'Meinen Match finden — 2 Min.';

  @override
  String get homeFamilyQuiz =>
      'Macht ihr das Quiz zusammen? Probiert das Familien-Quiz';

  @override
  String get reportLoadingConnecting => 'Verbindung zur KI wird hergestellt…';

  @override
  String get reportLoadingHealth =>
      'Gesundheitsinformationen zur Rasse werden geprüft…';

  @override
  String get reportLoadingTraining =>
      'Trainingsempfehlungen werden vorbereitet…';

  @override
  String get reportLoadingCosts =>
      'Fragen zur Kostenplanung werden vorbereitet…';

  @override
  String get reportLoadingInsights => 'Individuelle Hinweise werden erstellt…';

  @override
  String get reportLoadingFinalizing =>
      'Dein Entscheidungsplan wird fertiggestellt…';

  @override
  String trainingConsideringBreed(Object breedName) {
    return 'Du erwägst $breedName';
  }

  @override
  String trainingAboutDog(Object dogName) {
    return 'Über $dogName';
  }

  @override
  String get trainingExploreSevenDayRoutine =>
      'Entdecke die 7-Tage-Routine dieser Rasse';

  @override
  String get trainingYourSevenDayPlan => 'Dein 7-Tage-Plan';

  @override
  String get familyQuizSoloHostTitle =>
      'Du bist bisher die einzige teilnehmende Person.';

  @override
  String familyQuizSoloHostDescription(Object sessionCode) {
    return 'Lade deine Familie vor dem Start ein, wenn sie im gemeinsamen Ergebnis berücksichtigt werden soll. Sitzungscode: $sessionCode';
  }

  @override
  String get addDogBirthDate => 'Geburtsdatum des Hundes';

  @override
  String get addDogSaveFailed =>
      'Dieses Profil konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String addDogSelectedBirthDate(Object date) {
    return 'Ausgewähltes Geburtsdatum: $date';
  }

  @override
  String get shareItsAMatch => 'ES IST EIN MATCH!';

  @override
  String get shareFoundSoulMutt => 'Ich habe meinen\nSoulMutt gefunden.';

  @override
  String shareCompatibility(int percentage) {
    return '$percentage % Übereinstimmung';
  }

  @override
  String get shareDogalityApp => 'Dogality App';

  @override
  String get mailCouldNotOpen =>
      'Deine E-Mail-App konnte nicht geöffnet werden.';

  @override
  String trainingLevel(int level) {
    return 'Stufe $level';
  }

  @override
  String get trainingLevelPup => 'Welpe';

  @override
  String get trainingLevelLearner => 'Lernender';

  @override
  String get trainingLevelGoodDog => 'Guter Hund';

  @override
  String get trainingLevelPro => 'Profi';

  @override
  String get trainingLevelExpert => 'Experte';

  @override
  String get trainingLevelChampion => 'Meister';

  @override
  String get familyAddendumUnlockFailed =>
      'Der Familienplan konnte nicht freigeschaltet werden. Bitte versuche es erneut.';

  @override
  String get authUserNotFound => 'Für diese Angaben wurde kein Konto gefunden.';

  @override
  String get authWrongPassword => 'Dein Passwort ist nicht korrekt.';

  @override
  String get authEmailInUse =>
      'Ein Konto verwendet bereits diese E-Mail-Adresse.';

  @override
  String get authInvalidEmail => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get authSignInCancelled => 'Die Anmeldung wurde abgebrochen.';

  @override
  String get imageUnavailable => 'Bild nicht verfügbar';

  @override
  String get shareBreedImageFailed =>
      'Das Rasseposter konnte nicht zum Teilen vorbereitet werden. Bitte versuche es erneut.';

  @override
  String get sharePosterBreedSpotlight => 'Rasse im Fokus';

  @override
  String get sharePosterFindYourMatch => 'Finde deinen SoulMutt';

  @override
  String sharePosterBreedText(Object breedName, Object link) {
    return 'Entdecke den $breedName auf Dogality. Welcher Hund passt zu dir? $link 🐾 #Dogality';
  }

  @override
  String myDogsMixedBreedProfileDescription(Object dogName) {
    return 'Ein allgemeines Trainingsprofil für $dogName.';
  }

  @override
  String get familyQuizParticipantRemoved =>
      'Die Host-Person hat dich aus dieser Familiensitzung entfernt.';

  @override
  String get familyQuizSessionNotFound =>
      'Diese Familiensitzung wurde nicht gefunden. Prüfe den Code und versuche es erneut.';

  @override
  String get familyQuizJoiningClosed =>
      'Diese Familiensitzung hat bereits begonnen und kann nicht mehr betreten werden.';

  @override
  String get familyQuizAlreadyJoined =>
      'Du nimmst bereits an dieser Familiensitzung teil.';

  @override
  String get familyQuizAccessDenied =>
      'Du hast keinen Zugriff auf diese Familiensitzung.';

  @override
  String get errorGeneric =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get errorNetwork =>
      'Es konnte keine Verbindung hergestellt werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get errorContentPreparing =>
      'Dieser Inhalt wird vorbereitet. Bitte versuche es in Kürze erneut.';

  @override
  String get errorSignInRequired => 'Melde dich an, um fortzufahren.';

  @override
  String get errorContentGeneration =>
      'Dieser Inhalt konnte nicht erstellt werden. Bitte versuche es erneut.';

  @override
  String shareFamilyQuizInvite(Object sessionCode, Object inviteLink) {
    return 'Komm zum Familien-Quiz von Dogality und finde den besten Hund für eure Familie. Nutze den Code $sessionCode oder öffne: $inviteLink';
  }

  @override
  String shareBreedResultText(Object link) {
    return 'Ich habe meinen perfekten Hund bei Dogality gefunden! Finde deinen: $link 🐶 #SoulMutt #Dogality';
  }

  @override
  String adoptionContactSubject(Object dogName) {
    return 'Anfrage zu $dogName — Dogality';
  }

  @override
  String get mailFeedbackSubject => 'Feedback — Dogality App';

  @override
  String get trainingSavingProgress => 'Fortschritt wird gespeichert…';

  @override
  String get trainingSaveFailed =>
      'Dein Fortschritt konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get myDogsDeleteFailed =>
      'Dieses Profil konnte nicht gelöscht werden. Bitte versuche es erneut.';
}
