// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get dogiHello => 'Cześć, jestem Dogi.';

  @override
  String get dogiWelcome =>
      'Opowiedz mi o swoim życiu. Pomogę Ci zrozumieć, które psy mogą do niego pasować.';

  @override
  String get dogiGettingToKnowYou => 'Poznaję Cię';

  @override
  String dogiProfileProgress(int answered, int total) {
    return 'Odpowiedzi na $answered z $total pytań';
  }

  @override
  String get dogiSearching => 'Szukam psów pasujących do Twojego stylu życia…';

  @override
  String get dogiSearchingDetail => 'Porównuję Twoje odpowiedzi z cechami ras.';

  @override
  String get dogiMatchFound =>
      'Znalazłem dopasowanie, któremu warto się przyjrzeć.';

  @override
  String get dogiMatchPositive => 'Macie kilka rzeczy wspólnych.';

  @override
  String get dogiMatchCautious =>
      'Warto przyjrzeć się pewnym różnicom w stylu życia.';

  @override
  String get dogiSeeWhy => 'Zobacz, dlaczego pasujecie';

  @override
  String get dogiExplanation =>
      'Sprawdźmy, co pasuje, a co może wymagać kompromisu. To tendencje rasy, nie gwarancja dotycząca konkretnego psa.';

  @override
  String get dogiCompare =>
      'Wybierz dwie rasy. Pomogę Ci zrozumieć różnice — żaden pies nie jest lepszy od drugiego.';

  @override
  String get dogiCompareChooseSecond =>
      'Jedna rasa wybrana. Wybierz drugą, żeby poznać różnice.';

  @override
  String get dogiCompareReady =>
      'Para jest gotowa. Kliknij Porównaj, żeby poznać różnice.';

  @override
  String get dogiPremium =>
      'Pierwszy sukces treningowy jest bezpłatny. Premium pomaga kontynuować z kolejnymi celami i siedmiodniowymi planami.';

  @override
  String get dogiRecovery =>
      'Spróbujmy ponownie. Twoje odpowiedzi nadal tu są.';

  @override
  String get dogiQuestionHint =>
      'Każda odpowiedź pomaga lepiej Cię poznać. Później możesz ją zmienić.';

  @override
  String get appName => 'Dogality';

  @override
  String get settings => 'Ustawienia';

  @override
  String get account => 'Konto';

  @override
  String get appearance => 'Wygląd';

  @override
  String get theme => 'Motyw';

  @override
  String get language => 'Język';

  @override
  String get systemDefault => 'Domyślny systemu';

  @override
  String get light => 'Jasny';

  @override
  String get dark => 'Ciemny';

  @override
  String get dataAndStorage => 'Dane i pamięć';

  @override
  String get support => 'Pomoc';

  @override
  String get about => 'Informacje';

  @override
  String get clearSearchHistory => 'Wyczyść historię wyszukiwania';

  @override
  String get clearSearchHistorySubtitle =>
      'Usuń wszystkie zapisane rasy i wyniki quizów';

  @override
  String get resetQuiz => 'Zresetuj quiz';

  @override
  String get resetQuizSubtitle => 'Usuń bieżący postęp quizu';

  @override
  String get quizResetSuccessful => 'Quiz został zresetowany';

  @override
  String get contactUs => 'Skontaktuj się z nami';

  @override
  String get contactUsSubtitle => 'Prześlij opinię lub zgłoś błąd';

  @override
  String get changelog => 'Lista zmian';

  @override
  String get changelogSubtitle => 'Zobacz nowości w Dogality';

  @override
  String get privacyPolicy => 'Polityka prywatności';

  @override
  String get termsOfService => 'Regulamin';

  @override
  String get version => 'Wersja';

  @override
  String get clearAllDataTitle => 'Usunąć wszystkie dane?';

  @override
  String get clearAllDataMessage =>
      'Spowoduje to trwałe usunięcie wszystkich zapisanych ras i wyników quizów. Tej operacji nie można cofnąć.';

  @override
  String get cancel => 'Anuluj';

  @override
  String get delete => 'Usuń';

  @override
  String get dataCleared => 'Dane zostały usunięte';

  @override
  String get noInternetConnection =>
      'Brak połączenia z internetem. Korzystasz z trybu offline.';

  @override
  String get hide => 'Ukryj';

  @override
  String get connectionRestored => 'Połączenie przywrócone';

  @override
  String get couldNotLaunchUrl => 'Nie można otworzyć tego linku.';

  @override
  String get selectLanguage => 'Język aplikacji';

  @override
  String get languageSelectionHint =>
      'Wybierz język używany w Dogality. Raport AI jest tłumaczony tylko wtedy, gdy otworzysz odblokowany raport w nowym języku.';

  @override
  String get english => 'Angielski';

  @override
  String get spanish => 'Hiszpański';

  @override
  String get french => 'Francuski';

  @override
  String get german => 'Niemiecki';

  @override
  String get polish => 'Polski';

  @override
  String get onboardingTitle => 'Znajdź psa, który pasuje do Twojego życia';

  @override
  String get onboardingDescription =>
      'Odpowiedz na 13 krótkich pytań o swój dom, styl życia i doświadczenie. Zobacz najlepsze dopasowania w około 2 minuty.';

  @override
  String get onboardingNoAccountNeeded => 'Nie potrzebujesz konta';

  @override
  String get onboardingStartQuiz => 'Znajdź moje dopasowanie – 2 min';

  @override
  String get onboardingExploreBreeds => 'Przeglądaj rasy';

  @override
  String quizQuestionProgress(int current, int total) {
    return 'Pytanie $current z $total';
  }

  @override
  String get quizTitle => 'Twoje dopasowanie psa';

  @override
  String get quizProgressHint =>
      'Wybierz odpowiedź — później możesz ją zmienić lub wrócić do quizu.';

  @override
  String get quizLeaveTitle => 'Opuścić quiz?';

  @override
  String get quizLeaveDescription =>
      'Twoje odpowiedzi są zapisane, więc możesz wrócić do tego pytania później.';

  @override
  String get quizKeepGoing => 'Kontynuuj';

  @override
  String get quizLeave => 'Opuść';

  @override
  String get quizPreviousQuestion => 'Poprzednie pytanie';

  @override
  String get quizBuildingRecommendation => 'Tworzymy Twoją rekomendację';

  @override
  String get quizMatchingHome => 'Dopasowujemy Twój dom i przestrzeń…';

  @override
  String get quizCheckingActivity =>
      'Sprawdzamy potrzeby dotyczące aktywności i czasu…';

  @override
  String get quizFactoringExperience =>
      'Uwzględniamy Twoje doświadczenie z psami…';

  @override
  String get quizHighlightingTradeoffs =>
      'Wskazujemy kompromisy, które warto rozważyć…';

  @override
  String get paywallUnlockComparison => 'Odblokuj eksperckie porównanie';

  @override
  String get paywallUnlockPlan => 'Odblokuj pełny plan decyzji';

  @override
  String get paywallComparisonOneCredit =>
      'Jeden kredyt odblokowuje tę parę. Bez subskrypcji.';

  @override
  String get paywallOneTimeCredits => 'Kredyty jednorazowe. Bez subskrypcji.';

  @override
  String get paywallComparisonBenefitVerdict =>
      'Jasny werdykt dla każdego stylu życia';

  @override
  String get paywallComparisonBenefitNeeds =>
      'Energia, trening i potrzeby domu obok siebie';

  @override
  String get paywallComparisonBenefitTradeoffs =>
      'Praktyczne kompromisy przed decyzją';

  @override
  String get paywallPlanBenefitFit =>
      'Spersonalizowane dopasowanie i ważne zastrzeżenia';

  @override
  String get paywallPlanBenefitGuidance =>
      'Wskazówki dotyczące treningu, zdrowia i kosztów';

  @override
  String get paywallPlanBenefitChecklist =>
      'Praktyczna lista na pierwsze 30 dni';

  @override
  String get paywallStarterPack => '🐾 Pakiet startowy';

  @override
  String get paywallStarterSubtitle =>
      '1 raport AI · najprostszy sposób na start';

  @override
  String get paywallDecisionPack => '🏆 Pakiet decyzyjny';

  @override
  String get paywallDecisionSubtitle => '5 raportów AI';

  @override
  String get paywallBestValue => 'NAJLEPSZA WARTOŚĆ';

  @override
  String paywallPerReport(Object price) {
    return '$price za raport';
  }

  @override
  String paywallBuyFor(Object price) {
    return 'Kup za $price';
  }

  @override
  String get paywallSelectPack => 'Wybierz pakiet';

  @override
  String get paywallCreditsNeverExpire =>
      'Kredyty nie wygasają. Bez opłat cyklicznych.';

  @override
  String get paywallPurchaseConfirming => 'Potwierdzamy Twój zakup';

  @override
  String get paywallPurchaseSaved =>
      'Zapisaliśmy oczekujący zakup. Możesz bezpiecznie wyjść i wrócić — sprawdzimy go ponownie, gdy wrócisz.';

  @override
  String get paywallCheckCredit => 'Sprawdź potwierdzenie kredytów';

  @override
  String get paywallOfferingsUnavailable =>
      'Nie udało się wczytać opcji zakupu.';

  @override
  String get paywallConnectionRetry => 'Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get tryAgain => 'Spróbuj ponownie';

  @override
  String get paywallReportPreview => 'BEZPŁATNY PODGLĄD RAPORTU';

  @override
  String get paywallComparisonPreview => 'BEZPŁATNY PODGLĄD PORÓWNANIA';

  @override
  String paywallOwnershipPlan(Object breedName) {
    return 'Plan opieki nad $breedName';
  }

  @override
  String paywallMatchWithBreed(int percentage, Object breedName) {
    return '$percentage% dopasowania · $breedName';
  }

  @override
  String get paywallWhyItWorks => 'Dlaczego to może pasować do Ciebie';

  @override
  String paywallConsider(Object warning) {
    return 'Weź pod uwagę: $warning';
  }

  @override
  String get paywallFullPlanPreview =>
      'Odblokuj pełny plan: powody dopasowania, najważniejszy kompromis, pytania przed adopcją i listę na pierwsze 30 dni oraz wskazówki do planowania zdrowia i wydatków.';

  @override
  String get paywallComparisonPreviewDescription =>
      'Masz już zestaw faktów. Odblokuj ekspercki werdykt, kompromisy związane ze stylem życia i lepsze dopasowanie do Twojego domu.';

  @override
  String get paywallPreparingComparison => 'Przygotowujemy Twoje porównanie';

  @override
  String get paywallPreparingReport => 'Przygotowujemy Twój raport';

  @override
  String get paywallPaymentConfirmed => 'Płatność potwierdzona';

  @override
  String get paywallCompletingPurchase => 'Finalizujemy Twój zakup';

  @override
  String get resultsTitle => 'Twoje SoulMutts';

  @override
  String get resultsNoMatches => 'Nie ma jeszcze dostępnych dopasowań.';

  @override
  String get resultsScoreExplanation =>
      'Wyniki porównują Twoje odpowiedzi z cechami ras. Nie są prawdopodobieństwem ani gwarancją.';

  @override
  String get resultsTiedScoreExplanation =>
      'Kilka ras ma ten sam wynik; kolejność uwzględnia dodatkowe cechy dopasowania.';

  @override
  String resultsMatch(int percentage) {
    return '$percentage% dopasowania';
  }

  @override
  String get resultsNextForTopMatch => 'CO DALEJ DLA TWOJEGO NR 1';

  @override
  String get resultsFamilyTitle => 'Podejmujesz decyzję z kimś jeszcze?';

  @override
  String get resultsFamilyDescription =>
      'Zaproś domowników, aby odpowiedzieli osobno. Znajdziemy wspólne dopasowanie i pokażemy, gdzie różnią się Wasze preferencje.';

  @override
  String get resultsStartFamilyQuiz => 'Rozpocznij quiz rodzinny';

  @override
  String get resultsCompareTitle =>
      'Wybierasz między dwoma najlepszymi wynikami?';

  @override
  String resultsCompareDescription(
    Object breedA,
    int percentageA,
    Object breedB,
    int percentageB,
  ) {
    return '$breedA ($percentageA%) kontra $breedB ($percentageB%) — zobacz kompromisy związane ze stylem życia obok siebie.';
  }

  @override
  String get resultsCompareTopMatches => 'Porównaj najlepsze dopasowania';

  @override
  String get resultsTopResult => 'NAJLEPSZY WYNIK Z TWOJEGO QUIZU';

  @override
  String resultsMatchWithBreed(Object breedName, int percentage) {
    return '$breedName · $percentage% dopasowania';
  }

  @override
  String get resultsOwnershipPlan => 'Twój plan opieki';

  @override
  String resultsPlanDescription(Object breedName) {
    return 'Stworzony dla Twojego najlepszego dopasowania, $breedName. Zobacz, dlaczego ta rasa może pasować, a potem odblokuj pytania przed adopcją, listę na pierwsze 30 dni i wskazówki do planowania zdrowia i wydatków.';
  }

  @override
  String resultsSeePlan(Object breedName) {
    return 'Zobacz plan dla $breedName';
  }

  @override
  String get familyAddendumTitle => 'Rodzinny dodatek do decyzji';

  @override
  String get familyAddendumChecking => 'Sprawdzamy Twój plan rodzinny…';

  @override
  String get familyAddendumCreating => 'Tworzymy Twój plan rodzinny…';

  @override
  String get familyAddendumCheckingCredit => 'Sprawdzamy dostępne kredyty…';

  @override
  String get familyAddendumPaymentConfirmed =>
      'Płatność potwierdzona. Przygotowujemy Twój plan…';

  @override
  String get familyAddendumLoadFailed =>
      'Nie udało się wczytać tego planu rodzinnego. Spróbuj ponownie.';

  @override
  String familyAddendumHeader(Object breedName, int participantCount) {
    return 'Wspólne uzupełnienie raportu o opiece nad $breedName, przygotowane dla $participantCount członków rodziny.';
  }

  @override
  String get familyAddendumUnlockTitle => 'Odblokuj rodzinny dodatek';

  @override
  String familyAddendumUnlockDescription(Object breedName) {
    return 'Zachowujesz indywidualny raport dla $breedName. Jeden kredyt dodaje wspólny werdykt, ważne zastrzeżenia i podział opieki dla tej sesji rodzinnej.';
  }

  @override
  String get familyAddendumPreparing => 'Przygotowujemy Twój plan…';

  @override
  String get familyAddendumUnlock => 'Odblokuj plan rodzinny';

  @override
  String get pdfTagline => 'Znajdź swojego idealnego psa';

  @override
  String get pdfFileSuffix => 'Raport';

  @override
  String pdfPage(int current, int total) {
    return 'Strona $current z $total';
  }

  @override
  String pdfShareSubject(Object title) {
    return '$title – raport Dogality';
  }

  @override
  String pdfShareText(Object title) {
    return 'Zobacz raport Dogality dotyczący $title!';
  }

  @override
  String trainingStepProgress(int current, int total) {
    return 'Krok $current z $total';
  }

  @override
  String get trainingFinishPreview => 'Zakończ podgląd';

  @override
  String get trainingCompleteSession => 'Ukończ sesję';

  @override
  String get trainingNextStep => 'Rozumiem, następny krok';

  @override
  String get trainingSessionComplete => 'Sesja ukończona!';

  @override
  String trainingGreatWorkWithDog(Object dogName) {
    return 'Świetna praca z $dogName';
  }

  @override
  String trainingDayStreak(int count) {
    return 'seria $count dni';
  }

  @override
  String get trainingLevelUp => 'Nowy poziom!';

  @override
  String trainingReachedLevel(Object level) {
    return 'Osiągasz poziom $level';
  }

  @override
  String get commonContinue => 'Kontynuuj';

  @override
  String get trainingScoreLeash => 'Ocena smyczy';

  @override
  String get trainingScoreRecall => 'Ocena przywołania';

  @override
  String get trainingScoreFocus => 'Ocena skupienia';

  @override
  String get trainingScoreCalm => 'Ocena spokoju';

  @override
  String get trainingScoreImpulse => 'Kontrola impulsów';

  @override
  String get trainingScoreBehavior => 'Ocena zachowania';

  @override
  String trainingScoreValue(Object label, int score) {
    return '$label: $score na 100';
  }

  @override
  String get familyQuizTitle => 'Quiz rodzinny';

  @override
  String get familyQuizReopeningJoining => 'Ponowne otwieranie dołączania…';

  @override
  String get familyQuizClosingJoining => 'Zamykanie dołączania…';

  @override
  String get familyQuizReopenJoining => 'Otwórz dołączanie ponownie';

  @override
  String get familyQuizCloseJoining => 'Zamknij dołączanie';

  @override
  String get familyQuizRemindFamily => 'Przypomnij rodzinie';

  @override
  String get familyQuizInviteCodeCopied => 'Kod zaproszenia skopiowany.';

  @override
  String get familyQuizCopyInviteCode => 'Kopiuj kod zaproszenia';

  @override
  String get familyQuizPendingParticipant => '1 uczestnik';

  @override
  String familyQuizPendingParticipants(int count) {
    return '$count uczestników';
  }

  @override
  String familyQuizGenerateWithoutTitle(Object pendingPeople) {
    return 'Wygenerować bez: $pendingPeople?';
  }

  @override
  String familyQuizGenerateWithoutDescription(Object pendingPeople) {
    return '$pendingPeople nie ukończyli quizu. Nie zostaną uwzględnieni w tym wyniku, a dołączanie zostanie zamknięte. Aby uwzględnić ich później, możesz utworzyć nową sesję.';
  }

  @override
  String get familyQuizKeepWaiting => 'Czekaj dalej';

  @override
  String get familyQuizGenerateWithoutThem => 'Wygeneruj bez nich';

  @override
  String familyQuizGenerateNowWithout(Object pendingPeople) {
    return 'Wygeneruj teraz bez: $pendingPeople';
  }

  @override
  String get familyQuizLeaveSaved => 'Wyjdź — zapiszemy Twoją sesję';

  @override
  String get familyQuizFinding => 'Szukamy Twojego\nrodzinnego SoulMutta…';

  @override
  String get familyQuizWaiting => 'Świetnie!\nCzekamy na pozostałych…';

  @override
  String get familyQuizEveryoneDone =>
      'Wszyscy ukończyli quiz. Łączymy Wasze odpowiedzi w jeden rodzinny wynik.';

  @override
  String familyQuizProgress(int completed, int total, int remaining) {
    return 'Ukończono: $completed z $total osób · pozostało: $remaining';
  }

  @override
  String get familyQuizHostWaitingClosed =>
      'Wynik zostanie obliczony automatycznie, gdy pozostałe osoby ukończą quiz. Dołączanie jest zamknięte, ale obecni uczestnicy nadal mogą odpowiadać.';

  @override
  String get familyQuizHostWaitingOpen =>
      'Wynik zostanie obliczony automatycznie, gdy pozostałe osoby ukończą quiz. Zamknięcie dołączania blokuje tylko nowe osoby.';

  @override
  String get familyQuizParticipantWaiting =>
      'Twoje odpowiedzi są zapisane. Rodzinny wynik pojawi się automatycznie, gdy wszyscy w tej sesji ukończą quiz.';

  @override
  String get familyQuizSessionExpired => 'Sesja zaraz wygaśnie.';

  @override
  String familyQuizSessionExpiresHours(int hours, int minutes) {
    return 'Sesja wygaśnie za $hours godz. $minutes min';
  }

  @override
  String familyQuizSessionExpiresMinutes(int minutes) {
    return 'Sesja wygaśnie za $minutes min';
  }

  @override
  String get familyQuizParticipants => 'Uczestnicy';

  @override
  String get familyQuizLeaveTitle => 'Opuścić quiz?';

  @override
  String get familyQuizLeaveDescription =>
      'Twój quiz rodzinny jest nadal w toku. Możesz wrócić później przez Wznów sesję, ale ten ekran zostanie teraz zamknięty.';

  @override
  String get familyQuizStay => 'Zostań';

  @override
  String get familyQuizLeave => 'Opuść';

  @override
  String get familyQuizPreviousQuestion => 'Poprzednie pytanie';

  @override
  String get familyQuizSavingAnswer => 'Zapisywanie odpowiedzi…';

  @override
  String get familyQuizSharedHomeDetails => 'WSPÓLNE INFORMACJE O DOMU';

  @override
  String get familyQuizSharedHomeDetailsDescription =>
      'Odpowiedz na te pytania tylko raz — dla wszystkich osób w domu.';

  @override
  String get familyQuizPersonalPreferences => 'TWOJE OSOBISTE PREFERENCJE';

  @override
  String get familyQuizPersonalPreferencesDescription =>
      'Te odpowiedzi dotyczą tylko Ciebie.';

  @override
  String get familyQuizFindTitle => 'Znajdź Waszego\nrodzinnego SoulMutta';

  @override
  String get familyQuizFindDescription =>
      'Każda osoba odpowiada na quiz na własnym urządzeniu.\nZnajdziemy rasę, która pasuje do całej Waszej rodziny.';

  @override
  String get familyQuizSignInRequired => 'Wymagane jest logowanie';

  @override
  String get familyQuizSignInRequiredDescription =>
      'Quiz rodzinny wymaga konta, aby zapisać sesję i umożliwić jej wznowienie później.';

  @override
  String get familyQuizSignInCreateAccount => 'Zaloguj się / Utwórz konto';

  @override
  String get familyQuizCreateSession => 'Utwórz sesję rodzinną';

  @override
  String get familyQuizCreateSessionDescription =>
      'Rozpocznij wspólną sesję, zaproś domowników, a potem odpowiedzcie na quiz na własnych urządzeniach.';

  @override
  String get familyQuizYourName => 'Twoje imię';

  @override
  String get familyQuizExampleAnna => 'np. Ania';

  @override
  String get familyQuizCreate => 'Utwórz sesję';

  @override
  String get familyQuizEnterName => 'Podaj swoje imię, aby kontynuować.';

  @override
  String get familyQuizJoinSession => 'Dołącz do sesji rodzinnej';

  @override
  String get familyQuizJoinSessionDescription =>
      'Wpisz kod sesji i swoje imię, aby dołączyć.';

  @override
  String get familyQuizJoinPrefilledDescription =>
      'Otrzymujesz zaproszenie do tej sesji. Podaj swoje imię, aby dołączyć.';

  @override
  String get familyQuizSessionCode => 'Kod sesji';

  @override
  String get familyQuizExampleSessionCode => 'np. AB12CD';

  @override
  String get familyQuizExampleChris => 'np. Krzysiek';

  @override
  String get familyQuizJoin => 'Dołącz do sesji';

  @override
  String get familyQuizEnterFullSessionCode => 'Wpisz pełny kod sesji.';

  @override
  String get familyQuizJoinWithCode => 'Dołącz za pomocą kodu';

  @override
  String get familyQuizCouldNotSave =>
      'Nie udało się zapisać sesji. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get pdfGenerating => 'Generowanie PDF…';

  @override
  String get pdfExportReport => 'Eksportuj raport';

  @override
  String get pdfDownload => 'Pobierz PDF';

  @override
  String get pdfDownloadSubtitle => 'Zapisz na urządzeniu';

  @override
  String get pdfShare => 'Udostępnij PDF';

  @override
  String get pdfShareSubtitle => 'E-mailem, w wiadomości itp.';

  @override
  String get pdfDownloadSuccess => 'Raport zapisany w Pobranych';

  @override
  String get pdfShareSuccess => 'Raport został udostępniony!';

  @override
  String get pdfExportFailed =>
      'Nie udało się wyeksportować PDF. Spróbuj ponownie.';

  @override
  String reportPreviewYourMatch(int percentage) {
    return 'TWOJE DOPASOWANIE: $percentage%';
  }

  @override
  String reportPreviewCouldFit(Object breedName) {
    return '$breedName może bardzo dobrze do Ciebie pasować';
  }

  @override
  String get reportPreviewSignals =>
      'Twój quiz wskazał poniższe sygnały. Potraktuj je jako punkt wyjścia przed podjęciem decyzji.';

  @override
  String get reportPreviewWhyWorks => 'Dlaczego to dopasowanie działa';

  @override
  String get reportPreviewWorthConsidering => 'Warto wziąć pod uwagę';

  @override
  String get reportSampleLabel => 'BEZPŁATNA PRÓBKA PLANU';

  @override
  String reportSampleCatalogRating(Object breedName, Object trait, int score) {
    return 'Katalog Dogality — $breedName · $trait: $score/5';
  }

  @override
  String get reportSampleTraitActivity => 'energia';

  @override
  String get reportSampleTraitGrooming => 'potrzeby pielęgnacyjne';

  @override
  String get reportSampleTraitNoise => 'skłonność do szczekania';

  @override
  String get reportSampleTraitGeneral => 'rozmiar';

  @override
  String get reportSampleQuestionTitle => 'Jedno pytanie przed adopcją';

  @override
  String get reportSampleQuestionActivity =>
      'Kiedy w zwykły dzień pracy znajdziesz czas na ruch, zajęcia węchowe i odpoczynek psa?';

  @override
  String get reportSampleQuestionGrooming =>
      'Czy zdołasz regularnie dbać o sierść i czy sprawdziłeś dostępność groomera w okolicy?';

  @override
  String get reportSampleQuestionNoise =>
      'Czy domownicy i sąsiedzi poradzą sobie, jeśli pies będzie bardziej szczekliwy, niż oczekujesz?';

  @override
  String get reportSampleQuestionGeneral =>
      'Które codzienne obowiązki weźmiesz na siebie i kto pomoże, gdy zmieni się Twój plan dnia?';

  @override
  String get reportSampleFirstWeekTitle => 'Konkretny krok na pierwszy tydzień';

  @override
  String get reportSampleFirstWeekActivity =>
      'Przed przyjęciem psa zaplanuj realne pory aktywności i spokojnego odpoczynku w zwykły dzień pracy.';

  @override
  String get reportSampleFirstWeekGrooming =>
      'Zapytaj lokalnego groomera o terminy i zacznij w domu łagodne ćwiczenia dotyku z nagrodami.';

  @override
  String get reportSampleFirstWeekNoise =>
      'Przygotuj ciche miejsce odpoczynku i nagradzaj spokojne zachowanie, zanim wprowadzisz trudniejsze sytuacje.';

  @override
  String get reportSampleFirstWeekGeneral =>
      'Umów pierwszą wizytę u weterynarza i przygotuj przewidywalną rutynę jedzenia, snu oraz spacerów.';

  @override
  String get reportSampleCaveat =>
      'To punkt wyjścia oparty na quizie i naszym katalogu ras, a nie gwarancja zachowania konkretnego psa.';

  @override
  String get reportPreviewUnlockFullPlan => 'Odblokuj pełny plan';

  @override
  String get reportPreviewHealth =>
      'Dokumentacja zdrowia i pytania do lekarza weterynarii';

  @override
  String get reportPreviewTraining => 'Praktyczne priorytety treningowe';

  @override
  String get reportPreviewCosts =>
      'Pytania do planowania wydatków i lista na pierwsze 30 dni';

  @override
  String get reportPreviewCreditExplanation =>
      'Twoje dopasowania są bezpłatne. Wybierz jednorazowy pakiet kredytów tylko wtedy, gdy chcesz odblokować ten plan — bez subskrypcji. Konto możesz utworzyć później, aby zachować plan na wszystkich urządzeniach.';

  @override
  String reportPreviewFullPlanTitle(Object breedName) {
    return 'Twój pełny plan dla rasy $breedName';
  }

  @override
  String reportPreviewFullPlanDescription(int percentage) {
    return 'Odblokuj pytania przed adopcją, listę na pierwsze 30 dni, priorytety treningowe i ostrożne wskazówki dotyczące zdrowia i wydatków dla dopasowania $percentage%.';
  }

  @override
  String get reportPreviewUnlockOptions => 'Zobacz opcje odblokowania';

  @override
  String matchExplanation(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'perfectEnergy': 'Idealne dopasowanie poziomu energii',
        'activityMismatch': 'Niedopasowanie poziomu aktywności',
        'needsDailyExercise': 'Potrzebuje dużo codziennego ruchu',
        'idealSize': 'Idealny rozmiar',
        'differentSize': 'Rozmiar inny niż preferowany',
        'largeApartment': 'Duża rasa do mieszkania',
        'needsRoom': 'Potrzebuje więcej przestrzeni niż przeciętnie',
        'firstTimeChallenge': 'Bardzo wymagający dla początkujących opiekunów',
        'beginnerChallenge': 'Może być trudniejszy dla początkujących',
        'beginnerFriendly': 'Przyjazny dla początkujących',
        'highlyTrainable': 'Bardzo łatwy do szkolenia',
        'harderToTrain': 'Trudniejszy do szkolenia',
        'trainingStyle': 'Pasuje do Twojego stylu szkolenia',
        'separationRisk': 'Ryzyko lęku separacyjnego',
        'independentNature': 'Niezależny charakter',
        'closeCompanionship': 'Lubi bliskie towarzystwo',
        'goodWithChildren': 'Dobry dla dzieci',
        'heatSensitive': 'Wrażliwy na ciepło',
        'warmWeather': 'Dobrze znosi ciepłą pogodę',
        'coldSensitive': 'Wrażliwy na zimno',
        'coldWeather': 'Dobrze znosi zimno',
        'vocal': 'Może być szczekliwy',
        'quietBreed': 'Cicha rasa',
        'highGrooming': 'Wysokie potrzeby pielęgnacyjne',
        'lowGrooming': 'Niskie potrzeby pielęgnacyjne',
        'goodGuardian': 'Dobry stróż',
        'lessProtective': 'Mniej opiekuńczy niż oczekiwano',
        'guardingInstincts': 'Silny instynkt stróżowania',
        'companionTemperament': 'Temperament nastawiony na towarzystwo',
        'higherFoodCosts': 'Wyższe koszty karmy',
        'higherGroomingCosts': 'Wyższe koszty pielęgnacji',
        'hypoallergenic': 'Hipoalergiczny',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get navQuiz => 'Test';

  @override
  String get navExplore => 'Odkrywaj';

  @override
  String get navAdopt => 'Adoptuj';

  @override
  String get navMyDogs => 'Psy';

  @override
  String get navProfile => 'Profil';

  @override
  String get adoptionComingSoon => 'Funkcja adopcji będzie dostępna wkrótce!';

  @override
  String get myDogsTitle => 'Moje psy';

  @override
  String get myDogsGuestTitle => 'Postępy Twojego psa w jednym miejscu.';

  @override
  String get myDogsGuestDescription =>
      'Zapisuj spersonalizowane treningi, codzienne rutyny i kamienie milowe każdego psa, którym się opiekujesz.';

  @override
  String get myDogsSignIn => 'Zaloguj się, aby dodać psa';

  @override
  String get myDogsFirstDogFree =>
      'Twój pierwszy pies i plan startowy są bezpłatne.';

  @override
  String get myDogsEmptyTitle => 'Rozpocznij rutynę, którą Twój pies polubi.';

  @override
  String get myDogsEmptyDescription =>
      'Dodaj psa, aby otrzymać spersonalizowany plan dzienny, śledzenie postępów i małe sukcesy warte świętowania.';

  @override
  String get myDogsAdd => 'Dodaj mojego psa';

  @override
  String get myDogsAddAnother => 'Dodaj kolejnego psa';

  @override
  String get addDogBreed => 'Rasa';

  @override
  String get addDogSelectBreed => 'Wybierz rasę';

  @override
  String addDogSelectedBreed(Object breedName) {
    return 'Wybrana rasa: $breedName';
  }

  @override
  String get addDogProfilePurpose => 'Ten profil dotyczy';

  @override
  String get addDogMyDog => 'Mój pies';

  @override
  String get addDogConsidering => 'Rozważam tę rasę';

  @override
  String get addDogName => 'Imię psa';

  @override
  String get addDogExampleName => 'np. Buddy';

  @override
  String get addDogEnterName => 'Podaj imię';

  @override
  String get addDogNext => 'Dalej';

  @override
  String get breedStatsTitle => 'Najważniejsze cechy';

  @override
  String get breedStatEnergy => 'Poziom energii';

  @override
  String get breedStatTrainability => 'Łatwość szkolenia';

  @override
  String get breedStatKids => 'Dobry dla dzieci';

  @override
  String get breedStatSize => 'Rozmiar';

  @override
  String get breedStatProtectiveness => 'Instynkt ochronny';

  @override
  String get breedPickerSearch => 'Szukaj ras…';

  @override
  String get breedPickerMixed => 'Mieszaniec / rasa nieznana';

  @override
  String get breedPickerMixedDescription =>
      'Nadal możesz rozpocząć ogólny plan treningowy';

  @override
  String breedPickerNoResults(Object query) {
    return 'Nie znaleziono ras dla: $query';
  }

  @override
  String get paywallCreditConfirmationPending =>
      'Zakup został ukończony. Potwierdzenie kredytów jest jeszcze w toku — możesz bezpiecznie wrócić później.';

  @override
  String get paywallCreditsAdded =>
      'Kredyty zostały dodane do Twojego konta! 🎉';

  @override
  String get paywallRecoveryNotSaved =>
      'Zakup został ukończony, ale nie udało się zapisać danych odzyskiwania. Pozostaw ten ekran otwarty, gdy potwierdzamy Twoje kredyty.';

  @override
  String get paywallCreditCheckUnavailable =>
      'Zakup został ukończony. Nie mogliśmy jeszcze sprawdzić kredytów — spróbuj ponownie za chwilę.';

  @override
  String get paywallPurchaseFailed =>
      'Nie udało się ukończyć zakupu. Spróbuj ponownie.';

  @override
  String get paywallCouldNotOpenLink => 'Nie udało się otworzyć tego linku.';

  @override
  String get paywallCheckingCreditsStep => 'Sprawdzanie Twoich kredytów';

  @override
  String get commonOk => 'Rozumiem';

  @override
  String historyQuizDate(Object date) {
    return 'Data quizu: $date';
  }

  @override
  String get addDogPhotoSemantics => 'Dodaj lub zmień zdjęcie psa';

  @override
  String get addDogAddPhoto => 'Dodaj zdjęcie';

  @override
  String get addDogOptional => '(opcjonalnie)';

  @override
  String get addDogFirstFocus => 'Pierwszy cel na 7 dni';

  @override
  String get addDogFocusRequired =>
      'Wybierz cel, nad którym chcesz pracować najpierw.';

  @override
  String get addDogFocusLeash => 'Spokojne chodzenie na smyczy';

  @override
  String get addDogFocusRecall => 'Pewne przywołanie';

  @override
  String get addDogFocusBarking => 'Mniej szczekania / spokojniejszy dom';

  @override
  String get addDogFocusAnxiety => 'Pewność siebie i spokój';

  @override
  String get addDogFocusObedience => 'Skupienie i kontrola impulsów';

  @override
  String get addDogFocusDescription =>
      'Ustawimy ten plan jako pierwszy i dostosujemy go do Twoich postępów.';

  @override
  String get addDogExperience => 'Doświadczenie';

  @override
  String get addDogExperienceNew => 'Początkujący';

  @override
  String get addDogExperienceSome => 'Pewne';

  @override
  String get addDogExperienceConfident => 'Duże';

  @override
  String get addDogTimePerDay => 'Czas / dzień';

  @override
  String get addDogEnvironment => 'Twoje otoczenie';

  @override
  String get addDogEnvironmentApartment => 'Mieszkanie / miasto';

  @override
  String get addDogEnvironmentHouse => 'Dom / ogród';

  @override
  String get addDogEnvironmentMixed => 'Trochę obu';

  @override
  String get addDogAgeNotAdded => 'Nie podano wieku';

  @override
  String get addDogHowOld => 'Ile lat ma Twój pies?';

  @override
  String get addDogAddAge => 'Dodaj wiek';

  @override
  String get addDogSkipForNow => 'Pomiń na razie';

  @override
  String get addDogAgeLater => 'Możesz dodać to później w edycji profilu.';

  @override
  String get addDogAgeHint => 'Opcjonalne — pomaga dopasować rutynę.';

  @override
  String get addDogAgeEstimate => 'Szacowany wiek';

  @override
  String get addDogAgeExact => 'Dokładna data';

  @override
  String get addDogSelectBirthDate => 'Wybierz datę urodzenia';

  @override
  String get addDogApproximateAge => 'Przybliżony wiek';

  @override
  String get addDogAgeRangeHint => 'Wybierz przedział wieku';

  @override
  String get addDogAgePuppy => 'Szczeniak · poniżej 1 roku';

  @override
  String get addDogAgeYoung => 'Młody dorosły · 1–3 lata';

  @override
  String get addDogAgeAdult => 'Dorosły · 4–7 lat';

  @override
  String get addDogAgeSenior => 'Senior · 8+ lat';

  @override
  String get addDogBack => 'Wstecz';

  @override
  String get addDogSave => 'Zapisz';

  @override
  String get myDogsAddAnotherProfileTitle => 'Dodaj kolejny profil';

  @override
  String get myDogsAdditionalProfileDescription =>
      'Twój bezpłatny profil psa jest już wykorzystany. Nadal możesz przeglądać rutyny dla rozważanych ras.';

  @override
  String get myDogsExploreBreed => 'Poznaj inną rasę';

  @override
  String get myDogsFreePlanningProfile =>
      'Bezpłatny profil planowania · bez śledzenia postępów';

  @override
  String get myDogsAddPremium => 'Dodaj kolejnego psa z Premium';

  @override
  String get myDogsEditProfile => 'Edytuj profil';

  @override
  String get myDogsRemove => 'Usuń';

  @override
  String myDogsRemoveTitle(Object dogName) {
    return 'Usunąć profil $dogName?';
  }

  @override
  String get myDogsRemoveDescription =>
      'Profil zostanie usunięty. Zapisane rasy pozostaną bez zmian.';

  @override
  String myDogsRemovedInSeconds(Object dogName) {
    return 'Profil $dogName zostanie usunięty za 5 sekund.';
  }

  @override
  String get myDogsUndo => 'COFNIJ';

  @override
  String get authError => 'Błąd uwierzytelniania';

  @override
  String get authWelcomeBack => 'Witaj ponownie!';

  @override
  String get authSaveDecisionPlan => 'Zapisz swój plan decyzji';

  @override
  String get authRecoverPurchases => 'Zaloguj się, aby odzyskać zakupy.';

  @override
  String get authKeepPlanAvailable =>
      'Zachowaj dostęp do planu, raportów i zakupów na każdym urządzeniu.';

  @override
  String get authEmailAddress => 'Adres e-mail';

  @override
  String get authEmailInvalid => 'Podaj prawidłowy adres e-mail';

  @override
  String get authPassword => 'Hasło';

  @override
  String get authPasswordInvalid => 'Hasło musi mieć co najmniej 6 znaków';

  @override
  String get authSignIn => 'Zaloguj się';

  @override
  String get authSignUp => 'Załóż konto';

  @override
  String get authOr => 'LUB';

  @override
  String get authAppleSignIn => 'Zaloguj się przez Apple';

  @override
  String get authAppleSignUp => 'Załóż konto przez Apple';

  @override
  String get authNoAccount => 'Nie masz konta? ';

  @override
  String get authHasAccount => 'Masz już konto? ';

  @override
  String get authRegistrationPrefix => 'Rejestrując się, akceptujesz ';

  @override
  String get authAnd => ' oraz ';

  @override
  String get authPrivacyPolicySentenceEnd => 'Politykę prywatności.';

  @override
  String get profileAccountSecured => 'Konto zabezpieczone';

  @override
  String get profileLogOut => 'Wyloguj się';

  @override
  String get profileLogOutTitle => 'Wylogować się?';

  @override
  String get profileLogOutDescription => 'Czy na pewno chcesz się wylogować?';

  @override
  String get profileConfirm => 'Potwierdź';

  @override
  String get profileDeleteAccount => 'Usuń konto';

  @override
  String get profileDeleteAccountTitle => 'Usunąć konto?';

  @override
  String get profileDeleteAccountPermanent =>
      'Ta czynność jest trwała i nie można jej cofnąć.';

  @override
  String get profileActiveSubscriptionWarning =>
      'Wykryto aktywną subskrypcję. Anuluj ją w ustawieniach subskrypcji Apple przed usunięciem konta, aby uniknąć przyszłych opłat.';

  @override
  String get profileSubscriptionWarning =>
      'Usunięcie konta Dogality nie anuluje subskrypcji Apple. Jeśli ją masz, anuluj ją w ustawieniach subskrypcji Apple, aby uniknąć przyszłych opłat.';

  @override
  String profileUnusedCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'niewykorzystanego kredytu',
      many: 'niewykorzystanych kredytów',
      few: 'niewykorzystane kredyty',
      one: 'niewykorzystany kredyt',
    );
    return 'Masz $count $_temp0, które zostaną bezpowrotnie utracone.';
  }

  @override
  String get profileManageSubscription => 'Zarządzaj subskrypcją';

  @override
  String get profilePurchases => 'ZAKUPY';

  @override
  String get profileDecisionBundleActive => 'Pakiet decyzji (aktywny)';

  @override
  String get profileUnlimitedComparisons => 'Nielimitowane porównania AI';

  @override
  String get profileAvailableCredits => 'Dostępne kredyty raportów';

  @override
  String get profileManageSubscriptionError =>
      'Nie udało się otworzyć ustawień subskrypcji Apple.';

  @override
  String get profileDeletingAccount => 'Usuwanie konta…';

  @override
  String get profileAccountDeleted => 'Twoje konto zostało usunięte.';

  @override
  String get profileDeleteAccountFailed =>
      'Nie udało się usunąć konta. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get familyQuizWaitingRoom => 'Poczekalnia';

  @override
  String get familyQuizInviteFamily => 'Zaproś rodzinę';

  @override
  String familyQuizParticipantsCount(int count) {
    return 'Uczestnicy ($count)';
  }

  @override
  String familyQuizRemoveParticipantTitle(Object name) {
    return 'Usunąć $name?';
  }

  @override
  String get familyQuizRemoveParticipantDescription =>
      'Zapisane odpowiedzi tej osoby zostaną usunięte z tej rodzinnej sesji.';

  @override
  String get familyQuizStartAlone => 'Zacząć samodzielnie?';

  @override
  String get familyQuizStartAloneDescription =>
      'Na razie jesteś jedynym uczestnikiem. Nadal możesz zaprosić innych później, chyba że zamkniesz możliwość dołączania.';

  @override
  String get familyQuizInviteFamilyFirst => 'Najpierw zaproś rodzinę';

  @override
  String get familyQuizStartAnyway => 'Zacznij mimo to';

  @override
  String get familyQuizSetSharedHomeDetails => 'Ustaw wspólne warunki domu';

  @override
  String get familyQuizAnswerPreferences => 'Odpowiedz na moje preferencje';

  @override
  String get familyQuizHostStartHint =>
      'Najpierw ustawisz wspólne warunki domu. Później każda osoba odpowie tylko na własne preferencje.';

  @override
  String get familyQuizParticipantStartHint =>
      'Możesz teraz odpowiedzieć na swoje preferencje. Host doda wspólne warunki oddzielnie, a Twoje odpowiedzi pozostaną prywatne.';

  @override
  String get familyQuizCodeCopied => 'Kod skopiowany do schowka';

  @override
  String get familyQuizCopyCode => 'Kopiuj kod';

  @override
  String get familyQuizResultsTitle => 'Rodzinne SoulMutts';

  @override
  String get familyQuizYourResultsTitle => 'Twoje rodzinne SoulMutts';

  @override
  String get familyQuizAnalyzing => 'Analizujemy odpowiedzi Twojej rodziny…';

  @override
  String get familyQuizStartNew => 'Rozpocznij nowy quiz rodzinny';

  @override
  String get familyPlanNoMatch =>
      'Nie ma jeszcze dostępnego rodzinnego dopasowania.';

  @override
  String get familyPlanBreedUnavailable => 'Ta rasa jest teraz niedostępna.';

  @override
  String get familyPlanTitle => 'Twój rodzinny plan decyzji';

  @override
  String familyPlanMatch(int percentage) {
    return 'RODZINNE DOPASOWANIE: $percentage%';
  }

  @override
  String familyPlanBreedCouldWork(Object breedName) {
    return '$breedName może pasować do Waszego domu';
  }

  @override
  String familyPlanBuiltFrom(int count) {
    return 'Plan powstał na podstawie $count rodzinnych odpowiedzi. Równoważy wspólne potrzeby i wskazuje kompromisy do omówienia razem.';
  }

  @override
  String get familyPlanWhyWorks =>
      'Dlaczego to może działać dla Waszej rodziny';

  @override
  String get familyPlanDiscuss => 'Omówcie przed podjęciem decyzji';

  @override
  String get familyPlanUnlockTitle => 'Odblokuj rodzinny plan';

  @override
  String get familyPlanBenefitDealBreakers =>
      'Wspólne warunki graniczne i praktyczne kompromisy';

  @override
  String get familyPlanBenefitRoutine =>
      'Wskazówki treningowe i dotyczące rutyny domowej';

  @override
  String get familyPlanBenefitChecklist =>
      'Koszty pierwszego roku i lista przygotowań';

  @override
  String get familyPlanFreeMatches =>
      'Rodzinne dopasowania są bezpłatne. Jeden kredyt raportu odblokowuje ten wspólny plan decyzji — bez subskrypcji.';

  @override
  String get familyPlanViewOptions => 'Zobacz opcje rodzinnego planu';

  @override
  String get familyQuizPastTitle => 'Poprzedni quiz rodzinny';

  @override
  String get familyQuizLoadingResults => 'Wczytywanie wyników rodzinnych…';

  @override
  String get familyQuizLoadResultsFailed =>
      'Nie udało się wczytać wyników tego quizu rodzinnego.';

  @override
  String get familyQuizTryAgainSoon => 'Spróbuj ponownie za chwilę.';

  @override
  String get familyQuizGoBack => 'Wróć';

  @override
  String trainingPlanMeta(int minutes, Object difficulty) {
    return '$minutes min · poziom: $difficulty';
  }

  @override
  String trainingDayOf(int day, int total, Object title) {
    return 'Dzień $day z $total · $title';
  }

  @override
  String get trainingPreviewRoutine => 'Zobacz dzisiejszą rutynę';

  @override
  String get trainingRepeatSession => 'Powtórz sesję';

  @override
  String get trainingStartToday => 'Rozpocznij dzisiejszy trening';

  @override
  String get trainingNoPlans =>
      'Nie ma jeszcze dostępnych planów treningowych dla tego psa.';

  @override
  String get trainingPremium => 'Dostęp Premium';

  @override
  String trainingRoutinePreview(int days) {
    return 'Podgląd rutyny na $days dni';
  }

  @override
  String trainingRoutineLength(int days) {
    return 'Rutyna na $days dni';
  }

  @override
  String trainingSessionsCompleted(int completed, int total) {
    return 'Ukończono sesje: $completed/$total';
  }

  @override
  String get trainingPlanFinished =>
      'Rutyna ukończona — możesz powtórzyć dowolną sesję';

  @override
  String trainingUnlockRoutineDays(int days) {
    return 'Odblokuj wszystkie $days dni tej rutyny i całą bibliotekę treningów';
  }

  @override
  String trainingNextGoal(Object title) {
    return 'Następny cel: $title';
  }

  @override
  String trainingExploreRoutineDays(int days) {
    return 'Poznaj $days-dniową rutynę tej rasy';
  }

  @override
  String trainingYourPlanDays(int days) {
    return 'Twój plan na $days dni';
  }

  @override
  String trainingDogPlanDays(Object dogName, int days, Object focus) {
    return 'Plan $dogName na $days dni: $focus';
  }

  @override
  String trainingFreePlanCompletedDays(Object dogName, int days) {
    return '$dogName ukończył(a) bezpłatną rutynę na $days dni! 🎉';
  }

  @override
  String trainingUnlockForDog(Object dogName) {
    return 'Następny krok dla $dogName';
  }

  @override
  String get familyQuizParticipantWaitingStatus => 'Oczekuje';

  @override
  String get familyQuizParticipantInProgress => 'W trakcie';

  @override
  String get familyQuizParticipantDone => 'Gotowe';

  @override
  String familyQuizParticipantYou(Object name) {
    return '$name (Ty)';
  }

  @override
  String get familyQuizRemoveParticipant => 'Usuń uczestnika';

  @override
  String familyQuizTradeOff(Object warning) {
    return 'Kompromis: $warning';
  }

  @override
  String get familyQuizAlternativeDescription =>
      'To mocna alternatywa, jeśli taki balans pasuje Waszej rodzinie.';

  @override
  String get familyQuizViewBreedDetails => 'Zobacz szczegóły rasy';

  @override
  String familyQuizUnavailableBreedDescription(
    Object breedName,
    int percentage,
  ) {
    return '$breedName ma $percentage% rodzinnego dopasowania. Szczegóły rasy są teraz niedostępne, ale wynik rodzinny został zapisany.';
  }

  @override
  String familyQuizResultsSummary(int participants, int matches) {
    return 'Członkowie rodziny: $participants · najlepsze dopasowania: $matches';
  }

  @override
  String get familyQuizOtherCompromises => 'Inne dobre kompromisy';

  @override
  String get familyQuizOtherCompromisesDescription =>
      'Każda opcja równoważy inną część preferencji Waszej rodziny.';

  @override
  String get familyQuizConflictsTitle => 'Różne preferencje rodziny';

  @override
  String familyConflictChoices(Object values) {
    return 'Wasza rodzina wybrała: $values.';
  }

  @override
  String get familyConflictChoicesUnavailable =>
      'Członkowie rodziny wybrali różne opcje.';

  @override
  String get familyConflictDiscuss =>
      'Który wariant będzie dobry dla wszystkich?';

  @override
  String get familyConflictDiscussBudget =>
      'Jaką miesięczną kwotę każdy może przeznaczyć na psa?';

  @override
  String get familyConflictDiscussAllergies =>
      'Czy dla kogoś sierść odpowiednia przy alergii jest konieczna?';

  @override
  String get familyConflictDiscussKids =>
      'Jak pies będzie spędzał czas z dziećmi?';

  @override
  String get familyConflictDiscussTime =>
      'Kto zajmie się psem w najbardziej zajęte dni?';

  @override
  String get familyReasonTrainingStyle =>
      'Dobrze pasuje do Waszego podejścia do treningu';

  @override
  String get familyWarningBarkingTolerance =>
      'Może szczekać częściej, niż Wam odpowiada';

  @override
  String get familyWarningGrooming => 'Pielęgnacja może być wymagająca';

  @override
  String get familyReasonDogRole =>
      'Dobrze pasuje do roli, jakiej oczekujecie od psa';

  @override
  String get familyWarningGroomingBudget =>
      'Koszt pielęgnacji może obciążyć Wasz budżet';

  @override
  String get familyQuizNoSharedMatch => 'Brak wspólnego dopasowania';

  @override
  String get familyQuizNoSharedMatchDescription =>
      'Odpowiedzi Waszego domu nie dały wiarygodnej wspólnej rekomendacji. Rozpocznijcie nową sesję, gdy będziecie gotowi wspólnie omówić największe kompromisy.';

  @override
  String get familyQuizWhyForEveryone => 'Dlaczego to działa dla wszystkich';

  @override
  String familyQuizStrongestNoReasons(Object breedName) {
    return '$breedName najskuteczniej równoważy wspólne potrzeby domu i osobiste preferencje.';
  }

  @override
  String familyQuizStrongestWithReasons(Object reasons, Object breedName) {
    return '$reasons. Razem sprawiają, że $breedName jest Waszym najmocniejszym wspólnym dopasowaniem.';
  }

  @override
  String get familyQuizSharedPlan => 'Wasz wspólny plan decyzji';

  @override
  String familyQuizSharedPlanDescription(
    Object breedName,
    int percentage,
    int participants,
  ) {
    return '$breedName to Wasze rodzinne dopasowanie na poziomie $percentage%. Zobaczcie kompromisy i plan pierwszego roku przygotowany dla $participants osób.';
  }

  @override
  String get familyQuizPreviewPlan => 'Zobacz rodzinny plan';

  @override
  String familyQuizConflictSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preferencji',
      many: '$count preferencjach',
      few: '$count preferencjach',
      one: '1 preferencji',
    );
    return 'Wasza rodzina różni się w $_temp0';
  }

  @override
  String familyQuizConflictSummaryDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'o tych różnicach',
      one: 'o tej różnicy',
    );
    return 'Pamiętaj $_temp0 podczas przeglądania listy dopasowań. Pełna lista znajduje się na dole strony.';
  }

  @override
  String get breedDetailsRemovedSaved => 'Usunięto z Twojego profilu';

  @override
  String get breedDetailsSaved => 'Zapisano w Twoim profilu';

  @override
  String get breedDetailsAddMyDog => 'Dodaj jako mojego psa';

  @override
  String get breedDetailsRemoveSaved => 'Usuń z zapisanych';

  @override
  String get breedDetailsSaveBreed => 'Zapisz rasę';

  @override
  String get breedDetailsClose => 'Zamknij';

  @override
  String get breedDetailsActions => 'Akcje';

  @override
  String get breedDetailsShareResult => 'Udostępnij wynik';

  @override
  String get breedReportFailed => 'Nie udało się wygenerować raportu';

  @override
  String get breedReportAiTitle => 'Raport AI';

  @override
  String get breedReportAiDescription =>
      'Przygotuj plan z pytaniami przed adopcją, priorytetami treningowymi, listą na pierwsze 30 dni i wskazówkami do planowania zdrowia oraz wydatków. Bez niezweryfikowanych cen i prognoz chorób.';

  @override
  String get breedReportGenerate => 'Wygeneruj raport';

  @override
  String get breedReportPremiumFeature => 'Funkcja Premium';

  @override
  String get breedReportReady => 'Raport gotowy';

  @override
  String breedReportReadyDescription(Object breedName) {
    return 'Twój plan dla $breedName jest gotowy. Zobacz listę na pierwsze 30 dni, priorytety treningowe i pytania pomocne w przygotowaniach.';
  }

  @override
  String get breedReportViewFull => 'Zobacz pełny raport';

  @override
  String get breedReportUnlocked => 'ODBLOKOWANO';

  @override
  String get breedReportChecking => 'Sprawdzanie…';

  @override
  String get affiliateOpenFailed => 'Nie udało się otworzyć linku do sklepu.';

  @override
  String get historyQuizDeleted => 'Wynik quizu został usunięty';

  @override
  String get historyUndo => 'Cofnij';

  @override
  String get exploreTitle => 'Dogopedia';

  @override
  String get exploreCompare => 'Porównaj';

  @override
  String exploreCancelComparison(int count) {
    return 'Anuluj ($count/2)';
  }

  @override
  String get exploreSearchHint => 'Szukaj ras…';

  @override
  String get exploreClearSearch => 'Wyczyść wyszukiwanie';

  @override
  String get exploreFilterBreeds => 'Filtruj rasy';

  @override
  String get exploreQuickPicks => 'Szybki wybór';

  @override
  String get exploreEnergyLevel => 'Poziom energii';

  @override
  String get exploreAny => 'Dowolny';

  @override
  String exploreEnergyUpTo(int value) {
    return 'Do $value/5';
  }

  @override
  String get exploreSortBy => 'Sortuj według';

  @override
  String get exploreClearFilters => 'Wyczyść filtry';

  @override
  String get exploreShowResults => 'Pokaż wyniki';

  @override
  String get exploreSize => 'Rozmiar';

  @override
  String get exploreSizeSmall => 'Mały';

  @override
  String get exploreSizeMedium => 'Średni';

  @override
  String get exploreSizeLarge => 'Duży';

  @override
  String get exploreQuickApartment => 'Dla mieszkania';

  @override
  String get exploreQuickKids => 'Dobry dla dzieci';

  @override
  String get exploreQuickQuiet => 'Spokojniejszy';

  @override
  String get exploreQuickLowGrooming => 'Niska pielęgnacja';

  @override
  String get exploreQuickEasyTraining => 'Łatwy w szkoleniu';

  @override
  String get exploreQuickWarmWeather => 'Ciepła pogoda';

  @override
  String get exploreQuickColdWeather => 'Zimna pogoda';

  @override
  String get exploreSortAlphabetical => 'Alfabetycznie';

  @override
  String get exploreSortBeginnerFriendly => 'Dla początkujących';

  @override
  String exploreFilterSize(Object size) {
    return 'Rozmiar: $size';
  }

  @override
  String exploreFilterEnergy(int value) {
    return 'Energia do $value/5';
  }

  @override
  String exploreFilterSort(Object sort) {
    return 'Sortowanie: $sort';
  }

  @override
  String exploreSearchCriterion(Object query) {
    return 'Szukaj: „$query”';
  }

  @override
  String get exploreSelectTwo => 'Wybierz dwie rasy do porównania.';

  @override
  String exploreSelectedCount(int count) {
    return 'Wybrano rasy: $count/2.';
  }

  @override
  String exploreShowing(Object summary) {
    return 'Pokazujemy: $summary';
  }

  @override
  String get exploreSavedBreed => 'Zapisana rasa';

  @override
  String get exploreTraitLowEnergy => 'Niska energia';

  @override
  String get exploreTraitModerateEnergy => 'Umiarkowana energia';

  @override
  String get exploreTraitHighEnergy => 'Wysoka energia';

  @override
  String get exploreTraitFamilyFriendly => 'Dla rodzin';

  @override
  String get exploreTraitIndependent => 'Niezależny';

  @override
  String get exploreReportUnlocked => 'Raport odblokowany';

  @override
  String get exploreQuizMatches => 'Twoje dopasowania z quizu';

  @override
  String get exploreFromLatestQuiz => 'Z Twojego ostatniego quizu';

  @override
  String get exploreRecentlyViewed => 'Ostatnio oglądane';

  @override
  String get exploreViewDetails => 'Zobacz szczegóły';

  @override
  String get exploreSavedBreeds => 'Zapisane rasy';

  @override
  String get exploreSaved => 'Zapisana';

  @override
  String get exploreNoResults => 'Żadna rasa nie pasuje do tych filtrów';

  @override
  String get exploreNoResultsDescription =>
      'Spróbuj innego wyszukiwania lub rozszerz filtry.';

  @override
  String get exploreClearSearchAndFilters => 'Wyczyść wyszukiwanie i filtry';

  @override
  String get exploreLoadFailed => 'Nie udało się wczytać ras';

  @override
  String get exploreLoadFailedDescription =>
      'Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get exploreCompareNow => 'Porównaj teraz';

  @override
  String get comparisonAiReportTitle => 'Twój raport decyzji AI';

  @override
  String comparisonAiReportDescription(Object breedA, Object breedB) {
    return 'Zobacz praktyczne kompromisy między $breedA i $breedB oraz styl życia najlepiej pasujący do każdej z ras.';
  }

  @override
  String get comparisonOneCredit =>
      'Jeden kredyt odblokowuje to porównanie. Bez subskrypcji.';

  @override
  String get comparisonUnlock => 'Odblokuj porównanie AI';

  @override
  String get comparisonUnlocked => 'Porównanie odblokowane';

  @override
  String get comparisonUnlockedDescription =>
      'Twój ekspercki werdykt obok siebie jest gotowy, gdy go potrzebujesz.';

  @override
  String get comparisonViewFull => 'Zobacz pełne porównanie';

  @override
  String get comparisonTitle => 'Porównanie';

  @override
  String get comparisonChangeBreeds => 'Zmień rasy';

  @override
  String get comparisonEnergy => 'Poziom energii';

  @override
  String get comparisonSize => 'Rozmiar';

  @override
  String get comparisonTrainability => 'Łatwość szkolenia';

  @override
  String get comparisonKids => 'Dobry dla dzieci';

  @override
  String get comparisonBarking => 'Szczekanie';

  @override
  String get comparisonGrooming => 'Pielęgnacja';

  @override
  String get comparisonWhatDiffersMost => 'Co różni się najbardziej';

  @override
  String get comparisonAlignedDescription =>
      'Kluczowe wyniki dotyczące stylu życia są bardzo zbliżone. Skorzystaj z werdyktu AI, aby poznać praktyczne różnice.';

  @override
  String get adoptionNoDogs => 'Nie znaleziono psów';

  @override
  String get adoptionNoDogsDescription =>
      'Nie znaleźliśmy psów pasujących do Twoich kryteriów.\nSpróbuj zmienić filtry.';

  @override
  String get adoptionClearFilters => 'Wyczyść filtry';

  @override
  String adoptionFilterBreed(Object value) {
    return 'Rasa: $value';
  }

  @override
  String adoptionFilterCity(Object value) {
    return 'Miasto: $value';
  }

  @override
  String adoptionFilterRegion(Object value) {
    return 'Obszar: $value';
  }

  @override
  String adoptionFilterSize(Object value) {
    return 'Rozmiar: $value';
  }

  @override
  String adoptionFilterMaxAge(int years) {
    return 'Maksymalny wiek: $years lat';
  }

  @override
  String get comparisonSimilar => 'Podobnie';

  @override
  String get comparisonMoreEnergetic => 'Więcej energii';

  @override
  String get comparisonCalmer => 'Spokojniejszy';

  @override
  String get comparisonLarger => 'Większy';

  @override
  String get comparisonMoreCompact => 'Bardziej kompaktowy';

  @override
  String get comparisonEasierToTrain => 'Łatwiejszy w szkoleniu';

  @override
  String get comparisonMoreIndependent => 'Bardziej niezależny';

  @override
  String get comparisonMoreChildFriendly => 'Bardziej przyjazny dzieciom';

  @override
  String get comparisonLessChildFocused => 'Mniej ukierunkowany na dzieci';

  @override
  String get comparisonMoreVocal => 'Bardziej wokalny';

  @override
  String get comparisonQuieter => 'Cichszy';

  @override
  String get comparisonMoreGrooming => 'Więcej pielęgnacji';

  @override
  String get comparisonLowerMaintenance => 'Mniej pielęgnacji';

  @override
  String get adoptionTitle => 'Adoptuj psa';

  @override
  String get adoptionFilterDogs => 'Filtruj psy';

  @override
  String get adoptionLocation => 'Lokalizacja';

  @override
  String get adoptionCity => 'Miasto';

  @override
  String get adoptionRegion => 'Obszar';

  @override
  String get adoptionSize => 'Rozmiar';

  @override
  String get adoptionMaxAgeYears => 'Maksymalny wiek (lata)';

  @override
  String get adoptionAny => 'Dowolny';

  @override
  String get adoptionClearAgeLimit => 'Usuń limit wieku';

  @override
  String get adoptionTemperament => 'Usposobienie';

  @override
  String get adoptionReset => 'Resetuj';

  @override
  String get adoptionApplyFilters => 'Zastosuj filtry';

  @override
  String get adoptionSizeSmall => 'Mały';

  @override
  String get adoptionSizeMedium => 'Średni';

  @override
  String get adoptionSizeLarge => 'Duży';

  @override
  String get adoptionSizeGiant => 'Olbrzymi';

  @override
  String get adoptionSexMale => 'Samiec';

  @override
  String get adoptionSexFemale => 'Samica';

  @override
  String get adoptionSexUnknown => 'Nieznana';

  @override
  String get adoptionStatusAvailable => 'Dostępny';

  @override
  String get adoptionStatusReserved => 'Zarezerwowany';

  @override
  String get adoptionStatusAdopted => 'Adoptowany';

  @override
  String get adoptionStatusHidden => 'Ukryty';

  @override
  String get adoptionTemperamentFriendly => 'Przyjazny';

  @override
  String get adoptionTemperamentCalm => 'Spokojny';

  @override
  String get adoptionTemperamentPlayful => 'Zabawowy';

  @override
  String get adoptionTemperamentIndependent => 'Niezależny';

  @override
  String get adoptionTemperamentProtective => 'Opiekuńczy';

  @override
  String get adoptionTemperamentEnergetic => 'Energiczny';

  @override
  String get adoptionShelter => 'Schronisko';

  @override
  String get adoptionAge => 'Wiek';

  @override
  String adoptionAgeValue(int years, int months) {
    return '$years lat, $months miesięcy';
  }

  @override
  String get adoptionGender => 'Płeć';

  @override
  String get adoptionBreed => 'Rasa';

  @override
  String get adoptionDescription => 'Opis';

  @override
  String get adoptionHealth => 'Zdrowie';

  @override
  String get adoptionContactShelter => 'Skontaktuj się ze schroniskiem';

  @override
  String get premiumUnlocked => 'My Dogs Premium odblokowane! 🎉';

  @override
  String get premiumPurchasePending =>
      'Zakup potwierdzony. Dostęp Premium jest synchronizowany. Jeśli nie pojawi się wkrótce, przywróć zakupy.';

  @override
  String get premiumTitle => 'Odblokuj My Dogs Premium';

  @override
  String premiumTitleWithDog(Object dogName) {
    return 'Odblokuj kolejny krok dla $dogName';
  }

  @override
  String get premiumDescription =>
      'Buduj rutynę psa z pełnym dostępem do planów, profili i postępów.';

  @override
  String premiumDescriptionWithDog(Object dogName, Object planTitle) {
    return 'Pomóż $dogName działać z „$planTitle” i wszystkimi kolejnymi planami.';
  }

  @override
  String get premiumBenefitProfiles => 'Nielimitowane profile psów';

  @override
  String get premiumBenefitPlans => 'Wszystkie plany treningowe odblokowane';

  @override
  String get premiumBenefitProgress => 'Pełne postępy i wskazówki';

  @override
  String get premiumOfferingsUnavailable =>
      'Nie udało się załadować opcji subskrypcji. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get premiumMonthly => '📅 Miesięcznie';

  @override
  String get premiumMonthlySubtitle => 'Elastyczny dostęp miesięczny';

  @override
  String get premiumYearly => '🏆 Rocznie';

  @override
  String get premiumYearlySubtitle =>
      'Najlepsza wartość dla długofalowego postępu';

  @override
  String get premiumSelectPlan => 'Wybierz plan';

  @override
  String get premiumRestorePurchases => 'Przywróć zakupy';

  @override
  String get premiumLoadingPlans => 'Ładowanie planów…';

  @override
  String get premiumRenewalDisclosure =>
      'Odnawia się automatycznie. Anuluj w dowolnym momencie w ustawieniach App Store.';

  @override
  String get premiumAnd => ' i ';

  @override
  String get premiumMonthlySubscription => 'subskrypcją miesięczną';

  @override
  String get premiumYearlySubscription => 'subskrypcją roczną';

  @override
  String premiumContinueWithSubscription(Object cadence, Object price) {
    return 'Kontynuuj z $cadence · $price';
  }

  @override
  String get historyBreedReports => 'Raporty ras';

  @override
  String get historyComparisonReports => 'Raporty porównawcze';

  @override
  String get historyReportsLoadFailed => 'Nie udało się załadować raportów';

  @override
  String get historyNoReports => 'Nie odblokowano jeszcze żadnych raportów';

  @override
  String get historyRefresh => 'Odśwież';

  @override
  String historySavedOn(Object date) {
    return 'Zapisano: $date';
  }

  @override
  String historyMatch(int percentage) {
    return '$percentage% dopasowania';
  }

  @override
  String get historyShareResult => 'Udostępnij wynik';

  @override
  String get historyViewAiReport => 'Zobacz raport AI';

  @override
  String historyUnlocked(Object date) {
    return 'Odblokowano: $date';
  }

  @override
  String get historyNoFavorites => 'Nie masz jeszcze ulubionych';

  @override
  String get historyNoFavoritesDescription =>
      'Rozwiąż quiz, aby znaleźć swojego soulmutta!';

  @override
  String get historyExploreBreeds => 'Przeglądaj rasy';

  @override
  String historyBreedRemoved(Object breedName) {
    return 'Usunięto: $breedName';
  }

  @override
  String familyQuizSessionCodeValue(Object code) {
    return 'Kod $code';
  }

  @override
  String familyQuizActiveSessionSummary(int count, Object role) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uczestników',
      one: '1 uczestnik',
    );
    return '$_temp0 · $role';
  }

  @override
  String familyQuizExpiresAt(Object date) {
    return 'Wygasa: $date';
  }

  @override
  String get familyQuizContinue => 'Kontynuuj quiz rodzinny';

  @override
  String familyQuizPastSessionSummary(int count, Object date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uczestników',
      one: '1 uczestnik',
    );
    return '$_temp0 · Ukończono: $date';
  }

  @override
  String get familyQuizViewResults => 'Zobacz wyniki';

  @override
  String get quizHistoryEmptyTitle => 'Nie masz jeszcze historii quizów';

  @override
  String get quizHistoryEmptyDescription =>
      'Rozwiąż kilka quizów, aby zobaczyć tutaj swoją historię!';

  @override
  String get quizHistoryStartQuiz => 'Rozpocznij quiz';

  @override
  String get quizHistoryResultsTitle => 'Wyniki quizu';

  @override
  String get addDogTakePhoto => 'Zrób zdjęcie';

  @override
  String get addDogChoosePhoto => 'Wybierz z biblioteki';

  @override
  String addDogMinutes(int minutes) {
    return '$minutes minut';
  }

  @override
  String trainingFreePlanCompleted(Object dogName) {
    return '$dogName ukończył(a) bezpłatny plan 7-dniowy! 🎉';
  }

  @override
  String trainingKeepMomentum(Object planTitle) {
    return 'Utrzymaj tempo z planem $planTitle.';
  }

  @override
  String get trainingUnlockNextPlan => 'Odblokuj kolejny plan';

  @override
  String get trainingRoutinesToPreview => 'Rutyny do podglądu';

  @override
  String get trainingMorePlans => 'Więcej planów';

  @override
  String get trainingMorePlansToExplore => 'Więcej planów do poznania';

  @override
  String get changelogTitle => 'Co nowego';

  @override
  String get changelogLoadFailed => 'Nie udało się załadować listy zmian.';

  @override
  String get trainingPlanningProfile => 'Profil planowania';

  @override
  String get trainingPlanningProfileDescription =>
      'Poznaj rutynę, której ta rasa może potrzebować, zanim zamieszka z Tobą.';

  @override
  String trainingBreedAge(Object breedName, int age) {
    return '$breedName · $age lat';
  }

  @override
  String get trainingStreak => 'Seria';

  @override
  String get trainingSessions => 'Sesje';

  @override
  String get trainingProgress => 'Postęp';

  @override
  String get trainingAgeUnknown => 'Wiek nieznany';

  @override
  String get breedDetailsDefaultDescription =>
      'Wspaniały towarzysz czekający na właściwego opiekuna.';

  @override
  String historyCompatibility(Object percentage) {
    return '$percentage% DOPASOWANIA';
  }

  @override
  String get historyQuizHistory => 'Historia quizów';

  @override
  String get historyBreeds => 'Rasy';

  @override
  String get historyReports => 'Raporty';

  @override
  String get familyQuizActiveSessions => 'Twoje aktywne sesje';

  @override
  String get familyQuizActiveSessionsLoadFailed =>
      'Nie udało się załadować aktywnych sesji.';

  @override
  String get familyQuizActiveSessionsEmpty =>
      'Twoje aktywne sesje rodzinne pojawią się tutaj po utworzeniu lub dołączeniu do nich na zalogowanym koncie.';

  @override
  String get familyQuizPastSessions => 'Poprzednie quizy rodzinne';

  @override
  String get familyQuizPastSessionsLoadFailed =>
      'Nie udało się załadować poprzednich quizów rodzinnych.';

  @override
  String get familyQuizPastSessionsEmpty =>
      'Ukończone quizy rodzinne pojawią się tutaj po zakończeniu pierwszej sesji.';

  @override
  String get familyQuizStatusLobby => 'Poczekalnia';

  @override
  String get familyQuizStatusAnalyzing => 'Analizowanie';

  @override
  String get familyQuizStatusExpired => 'Wygasła';

  @override
  String get forceUpdateTitle => 'Wymagana aktualizacja';

  @override
  String get forceUpdateDescription =>
      'Aby dalej korzystać z Dogality, zaktualizuj aplikację do najnowszej wersji. Aktualizacja zawiera ważne poprawki i ulepszenia.';

  @override
  String get forceUpdateNow => 'AKTUALIZUJ TERAZ';

  @override
  String get myDogsExploreRoutine =>
      'Poznaj rutynę treningową, której może potrzebować ta rasa';

  @override
  String get myDogsSetFirstFocus => 'Wybierz pierwszy cel treningowy';

  @override
  String myDogsTodayFocus(Object focus) {
    return 'Dzisiaj: $focus · kontynuuj';
  }

  @override
  String myDogsConsideringBreed(Object breedName) {
    return 'Rozważasz · $breedName';
  }

  @override
  String get myDogsTrainingPlan => 'Twój plan treningowy';

  @override
  String trainingExploreFocus(Object focus) {
    return 'Poznaj: $focus';
  }

  @override
  String trainingDogSevenDayPlan(Object dogName, Object focus) {
    return '7-dniowy plan $dogName: $focus';
  }

  @override
  String get trainingBadges => 'Odznaki';

  @override
  String get trainingBadgeFirstStep => 'Pierwszy krok';

  @override
  String get trainingBadgeFirstStepDescription => 'Ukończono pierwszą sesję';

  @override
  String get trainingBadgeOnFire => 'W formie';

  @override
  String get trainingBadgeOnFireDescription => 'Seria 3 dni';

  @override
  String get trainingBadgeGettingGood => 'Coraz lepiej';

  @override
  String get trainingBadgeGettingGoodDescription => 'Ukończono 10 sesji';

  @override
  String get trainingBadgePerfectWeek => 'Idealny tydzień';

  @override
  String get trainingBadgePerfectWeekDescription => 'Seria 7 dni';

  @override
  String get trainingBadgeFocusedPup => 'Skupiony pies';

  @override
  String get trainingBadgeFocusedPupDescription => 'Wynik 50 lub więcej';

  @override
  String get historyQuizResultUnavailable =>
      'Ten wynik quizu nie jest już dostępny.';

  @override
  String historyNextForTopMatch(Object breedName) {
    return 'CO DALEJ DLA TWOJEGO TOP 1 · $breedName';
  }

  @override
  String get historyPlanReady => 'Twój plan decyzji jest gotowy';

  @override
  String historyPlanForBreed(Object breedName) {
    return 'Twój plan decyzji dla rasy $breedName';
  }

  @override
  String get historyPlanRefresh => 'Odśwież swój plan decyzji';

  @override
  String historyPlanReadyDescription(Object breedName) {
    return 'Zapisany plan dla rasy $breedName czeka, gdy tylko go potrzebujesz.';
  }

  @override
  String historyPlanPreviewDescription(Object breedName) {
    return 'Sprawdź, dlaczego $breedName może pasować do Twojego quizu, a następnie odblokuj pytania przed adopcją, listę na pierwsze 30 dni i wskazówki do planowania zdrowia oraz wydatków.';
  }

  @override
  String get historyPlanOlderDescription =>
      'Ten starszy wynik nie zawiera odpowiedzi potrzebnych do stworzenia spersonalizowanego planu. Wypełnij nowy quiz, aby odświeżyć rekomendację.';

  @override
  String get historyCheckingPlan => 'Sprawdzamy Twój plan…';

  @override
  String get historyViewUnlockedPlan => 'Zobacz odblokowany plan';

  @override
  String historyPreviewBreedPlan(Object breedName) {
    return 'Zobacz plan dla rasy $breedName';
  }

  @override
  String get historyRetakeQuiz => 'Wypełnij quiz ponownie';

  @override
  String get historyCompareTopTwoTitle =>
      'Wybierasz między dwoma najlepszymi wynikami?';

  @override
  String historyCompareTopTwoDescription(
    Object firstBreed,
    int firstPercentage,
    Object secondBreed,
    int secondPercentage,
  ) {
    return '$firstBreed ($firstPercentage%) i $secondBreed ($secondPercentage%) są bardzo zbliżonymi wynikami. Porównaj ich kompromisy stylu życia obok siebie.';
  }

  @override
  String get historyCompareTopTwoAction => 'Porównaj najlepsze wyniki';

  @override
  String get historyFamilyQuizTitle => 'Podejmujesz decyzję z kimś jeszcze?';

  @override
  String get historyFamilyQuizDescription =>
      'Zaproś domowników do osobnych odpowiedzi i wspólnie znajdźcie jedną rasę, która pasuje wszystkim.';

  @override
  String get historyFamilyQuizAction => 'Rozpocznij quiz rodzinny';

  @override
  String get paywallTermsConnector => ' oraz ';

  @override
  String paywallDecisionSavings(Object amount, int percentage) {
    return 'Oszczędzasz $amount ($percentage%) względem 5 pakietów Starter';
  }

  @override
  String get affiliateLargeFoodTitle => 'Najlepsza karma dla dużych ras';

  @override
  String get affiliateSmallFoodTitle => 'Żywienie małych psów';

  @override
  String get affiliateLargeFoodDescription =>
      'Formuła polecana przez weterynarzy ze wsparciem stawów.';

  @override
  String get affiliateSmallFoodDescription =>
      'Formuła polecana przez weterynarzy dla aktywnego metabolizmu.';

  @override
  String get affiliateCheckPrice => 'Sprawdź cenę na Amazon';

  @override
  String get affiliateActiveToysTitle =>
      'Wytrzymałe zabawki dla aktywnych psów';

  @override
  String get affiliateCozyBedsTitle => 'Wygodne legowiska do odpoczynku';

  @override
  String get affiliateActiveToysDescription =>
      'Dobrze wykorzystaj dodatkową energię.';

  @override
  String get affiliateCozyBedsDescription => 'Wygodne miejsce na odpoczynek.';

  @override
  String get affiliateViewBestSellers => 'Zobacz bestsellery';

  @override
  String get breedDetailsPersonalityNeeds => 'Charakter i potrzeby';

  @override
  String get breedDetailsEssentialStarterPack => 'Niezbędny pakiet na start';

  @override
  String breedDetailsStarterPackDescription(Object breedName) {
    return 'Polecane produkty dopasowane do potrzeb rasy $breedName.';
  }

  @override
  String get addDogTitle => 'Dodaj swojego psa';

  @override
  String addDogEdit(Object dogName) {
    return 'Edytuj: $dogName';
  }

  @override
  String addDogStepProgress(int current) {
    return 'Krok $current z 2';
  }

  @override
  String get myDogsErrorTitle => 'Coś poszło nie tak';

  @override
  String get authGuestAccount => 'Konto gościa';

  @override
  String get authGuestAccountDescription =>
      'Połącz konto, aby zachować zakupy i ulubione rasy.';

  @override
  String get homeHero => 'Nie tylko adoptuj.\nZnajdź swojego\nSoulMutt.';

  @override
  String get homeDescription =>
      'Test osobowości oparty na AI, który dopasowuje psa do Twojego stylu życia, nawyków i domu.';

  @override
  String get homeFindMatch => 'Znajdź moje dopasowanie — 2 min';

  @override
  String get homeFamilyQuiz => 'Wypełniacie quiz razem? Wypróbuj quiz rodzinny';

  @override
  String get reportLoadingConnecting => 'Łączenie z AI…';

  @override
  String get reportLoadingHealth => 'Analizowanie informacji o zdrowiu rasy…';

  @override
  String get reportLoadingTraining => 'Przygotowywanie wskazówek treningowych…';

  @override
  String get reportLoadingCosts =>
      'Przygotowywanie pytań do planowania wydatków…';

  @override
  String get reportLoadingInsights => 'Tworzenie spersonalizowanych wskazówek…';

  @override
  String get reportLoadingFinalizing => 'Kończenie Twojego planu decyzji…';

  @override
  String trainingConsideringBreed(Object breedName) {
    return 'Rozważasz rasę $breedName';
  }

  @override
  String trainingAboutDog(Object dogName) {
    return 'O $dogName';
  }

  @override
  String get trainingExploreSevenDayRoutine =>
      'Poznaj 7-dniową rutynę tej rasy';

  @override
  String get trainingYourSevenDayPlan => 'Twój 7-dniowy plan';

  @override
  String get familyQuizSoloHostTitle =>
      'Na razie jesteś jedyną osobą uczestniczącą.';

  @override
  String familyQuizSoloHostDescription(Object sessionCode) {
    return 'Zaproś rodzinę przed startem, jeśli ma zostać uwzględniona we wspólnym wyniku. Kod sesji: $sessionCode';
  }

  @override
  String get addDogBirthDate => 'Data urodzenia psa';

  @override
  String get addDogSaveFailed =>
      'Nie udało się zapisać tego profilu. Spróbuj ponownie.';

  @override
  String addDogSelectedBirthDate(Object date) {
    return 'Wybrana data urodzenia: $date';
  }

  @override
  String get shareItsAMatch => 'TO DOPASOWANIE!';

  @override
  String get shareFoundSoulMutt => 'Znalazłem swojego\nSoulMutta.';

  @override
  String shareCompatibility(int percentage) {
    return '$percentage% dopasowania';
  }

  @override
  String get shareDogalityApp => 'Aplikacja Dogality';

  @override
  String get mailCouldNotOpen => 'Nie udało się otworzyć aplikacji pocztowej.';

  @override
  String trainingLevel(int level) {
    return 'Poziom $level';
  }

  @override
  String get trainingLevelPup => 'Szczeniak';

  @override
  String get trainingLevelLearner => 'Uczeń';

  @override
  String get trainingLevelGoodDog => 'Dobry pies';

  @override
  String get trainingLevelPro => 'Zaawansowany';

  @override
  String get trainingLevelExpert => 'Ekspert';

  @override
  String get trainingLevelChampion => 'Czempion';

  @override
  String get familyAddendumUnlockFailed =>
      'Nie udało się odblokować planu rodzinnego. Spróbuj ponownie.';

  @override
  String get authUserNotFound => 'Nie znaleziono konta dla tych danych.';

  @override
  String get authWrongPassword => 'Hasło jest nieprawidłowe.';

  @override
  String get authEmailInUse => 'Konto z tym adresem e-mail już istnieje.';

  @override
  String get authInvalidEmail => 'Wpisz prawidłowy adres e-mail.';

  @override
  String get authSignInCancelled => 'Logowanie zostało anulowane.';

  @override
  String get imageUnavailable => 'Obraz jest niedostępny';

  @override
  String get shareBreedImageFailed =>
      'Nie udało się przygotować plakatu rasy do udostępnienia. Spróbuj ponownie.';

  @override
  String get sharePosterBreedSpotlight => 'Poznaj tę rasę';

  @override
  String get sharePosterFindYourMatch => 'Znajdź swojego SoulMutta';

  @override
  String sharePosterBreedText(Object breedName, Object link) {
    return 'Poznaj rasę $breedName w Dogality. Jaki pies pasuje do Ciebie? $link 🐾 #Dogality';
  }

  @override
  String myDogsMixedBreedProfileDescription(Object dogName) {
    return 'Ogólny profil treningowy dla $dogName.';
  }

  @override
  String get familyQuizParticipantRemoved =>
      'Host usunął Cię z tej sesji rodzinnej.';

  @override
  String get familyQuizSessionNotFound =>
      'Nie znaleziono tej sesji rodzinnej. Sprawdź kod i spróbuj ponownie.';

  @override
  String get familyQuizJoiningClosed =>
      'Ta sesja rodzinna już się rozpoczęła i nie można do niej dołączyć.';

  @override
  String get familyQuizAlreadyJoined =>
      'Już bierzesz udział w tej sesji rodzinnej.';

  @override
  String get familyQuizAccessDenied =>
      'Nie masz dostępu do tej sesji rodzinnej.';

  @override
  String get errorGeneric => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get errorNetwork =>
      'Nie udało się połączyć. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get errorContentPreparing =>
      'Ta treść jest przygotowywana. Spróbuj ponownie za chwilę.';

  @override
  String get errorSignInRequired => 'Zaloguj się, aby kontynuować.';

  @override
  String get errorContentGeneration =>
      'Nie udało się przygotować tej treści. Spróbuj ponownie.';

  @override
  String shareFamilyQuizInvite(Object sessionCode, Object inviteLink) {
    return 'Dołącz do rodzinnego quizu Dogality, aby znaleźć psa najlepiej pasującego do całej rodziny. Użyj kodu $sessionCode lub otwórz: $inviteLink';
  }

  @override
  String shareBreedResultText(Object link) {
    return 'Znalazłem idealne dopasowanie psa w Dogality! Znajdź swoje: $link 🐶 #SoulMutt #Dogality';
  }

  @override
  String adoptionContactSubject(Object dogName) {
    return 'Zapytanie o $dogName — Dogality';
  }

  @override
  String get mailFeedbackSubject => 'Opinia — aplikacja Dogality';

  @override
  String get trainingSavingProgress => 'Zapisuję Twój postęp…';

  @override
  String get trainingSaveFailed =>
      'Nie udało się zapisać postępu. Spróbuj ponownie.';

  @override
  String get myDogsDeleteFailed =>
      'Nie udało się usunąć profilu. Spróbuj ponownie.';
}
