# Audyt Dogi i plan wydania — 2026-10-02

## Zweryfikowany stan

- Audytowany branch: `feat/dogi-match-companion`, HEAD `e81c5aa`.
- Baza lokalna i zdalna `main`: `84f0fc70dc9bf5b99aa8f9da35eddfa602f6d64b`.
- Trzy commity Dogi, 50 zmienionych plików. Brak zmian Functions, reguł
  Firestore, identyfikatorów produktów, uprawnień i wersji aplikacji.
- Pełne 180 testów Fluttera przechodzi; `flutter analyze` bez uwag.
- GitHub API: #44 i #45 scalone; #41 pozostaje otwartym draftem,
  `mergeable=CONFLICTING`, `mergeStateStatus=DIRTY`.
- App Store Connect API: 1.12 jest `READY_FOR_SALE`; 1.13 pozostaje
  `PREPARE_FOR_SUBMISSION`. Xcode Cloud #104 zakończył się `SUCCEEDED`,
  build 104 jest `VALID` dla 1.0.13 i wskazuje SHA aktualnego main.
  Build 104 nie zawiera Dogi.
- Informacje o wcześniejszych wdrożeniach backendu i potwierdzeniach użytkownika
  pochodzą z `release-1-13.md`, `paid-report-v2-rollout.md` i
  `training-seven-day-rollout.md`. W tym audycie nie wdrażano ani nie odpytywano
  ponownie konfiguracji produkcyjnego Firebase. Nie sprawdzano statystyk użycia
  starszych klientów.

## Ustalenia wymagające poprawy

### P1 — nowy blok nad quizem pogarsza dostępność odpowiedzi

`lib/features/quiz/presentation/screens/quiz_screen.dart:134` dodaje Dogi i
dłuższy tekst do kolumny ponad kartą. Karta dostaje mniej miejsca. Lista opcji
w `question_card.dart:75` nadal ma `NeverScrollableScrollPhysics`.

Odtworzono porównanie starego i nowego QuizScreen w identycznych warunkach:
polski język, fonty Poppins z cache aplikacji na symulatorze, szerokość 375 px,
wysokość 650 i 660 px, skala tekstu 1.3. Na main środki wszystkich trzech opcji
przechodzą hit-test; na branchu tylko dwóch. Nadmiar treści listy przy 660 px
wzrósł z 29.2 do 48.1 px. Nie pojawia się wyjątek Fluttera: opcja jest przycięta
przez viewport, więc samo `takeException() == null` nie wykrywa problemu.

To pogorszenie wcześniejszej wady: również main ucina opcje na jeszcze mniejszych
ekranach i większej czcionce. Przy 375×568 i skali 1.3 oba warianty budują tylko
dwie z trzech opcji. Testy komponentu Dogi nie zastępują testu całego quizu.

Poprawka: umożliwić przewijanie pełnej treści pytania/opcji oraz skrócić lub
przeorganizować blok postępu. Test ma przewinąć do ostatniej opcji, wybrać ją
i potwierdzić zapis odpowiedzi; samo niewystąpienie overflow nie wystarczy.
Sprawdzić wszystkie pytania, pięć języków oraz poprzednie pytanie/wznowienie.

### P2 — wyświetlenie i kliknięcie oferty Premium mają różne źródła

`dogi.dart:96` emituje `premium_mascot_prompt_seen` z `source=dog_details`.
`dog_details_screen.dart:354` emituje kliknięcie z
`source=free_plan_completed`. Lejek filtrowany/grupowany według wspólnego
źródła nie połączy tych zdarzeń poprawnie. Dodatkowo ekspozycja dotyczy obrazka
nad kartą, a nie samej karty oferty i jej CTA.

Poprawka: wspólne stabilne `source=free_plan_completed`, osobne `screen`,
ekspozycja powiązana z widocznością oferty. Test: ekspozycja i kliknięcie tej
samej oferty mają zgodne parametry; oferta pod ekranem nie nalicza ekspozycji.
Nie ma tu błędu naliczania płatności — problem dotyczy pomiaru konwersji.

### P2 — lista ras przeskakuje po pierwszym wyborze do porównania

`explore_screen_list.dart:100` pokazuje nowy blok wyłącznie przy pustej selekcji.
Zaznaczenie pierwszej rasy usuwa cały sliver z początku listy. Przy początku
listy jej zawartość przesuwa się w górę o wysokość tego bloku, utrudniając
wybranie drugiej rasy. Ustalenie wynika z warunku budowania sliverów; ten
scenariusz nie został sprawdzony na fizycznym urządzeniu.

Poprawka: zachować stabilny obszar instrukcji przez cały tryb porównania i po
pierwszym wyborze zmienić tekst na instrukcję wyboru drugiej rasy. Testować
stabilność pozycji kart i przewinięcia po zaznaczeniu/odznaczeniu.

## Pozostałe uwagi

- Siedem źródłowych PNG dodaje około 9.7 MiB assetów. Ograniczenie `cacheWidth`
  pomaga w dekodowaniu, ale nie zmniejsza paczki. Można przygotować mniejsze
  warianty eksportowe z zachowaniem przezroczystości i porównać jakość wizualną.
- `DogiCubit` jest obecnie używany tylko w teście; produkcja przekazuje nastrój
  bezpośrednio z istniejącego stanu. To działa, ale dokumentacja nie powinna
  sugerować, że centralny Cubit steruje całym produkcyjnym flow.
- Reakcje na pytania są wybierane według numeru pytania, nie treści odpowiedzi.
  To uproszczone MVP; bardziej kontekstowe reakcje z briefu pozostają rozwojem.
- Animacje nie uzależniają przejścia od swojego zakończenia. Reduce Motion,
  wyłączanie ukrytych zakładek i błędy/pending Analytics mają pokrycie w testach.
- Nie znaleziono zmian naruszających zakupione raporty, kredyty, Premium ani
  identyfikatory sesji treningowych w tym branchu.
- Nowy pełny przebieg nie był testowany na fizycznym iPhonie/Androidzie w tym
  audycie. Poprzedni build symulatora i obraz Home nie zastępują takiego testu.

## Plan minimalnej liczby wydań

### 1. Jedna wersja App Store 1.13: #44 + #45 + poprawiony Dogi

To rekomendowany pakiet, jeśli priorytetem jest mała liczba wydań. Dogi nie
wymaga nowego backendu ani migracji, więc nie ma zależności wymuszającej 1.14.
Wersja 1.13 nie została jeszcze wysłana do review.

1. Naprawić ustalenia P1/P2 na branchu Dogi i dodać testy zachowania.
2. Obejrzeć quiz, wynik, wyjaśnienie, porównanie i ofertę po darmowym treningu
   na urządzeniu, także z większą czcionką i Reduce Motion.
3. Utworzyć PR Dogi do aktualnego main, wykonać review i scalić.
4. Zachować kodową wersję 1.0.13 i App Store 1.13. Nowy build Xcode Cloud musi
   mieć nowy numer, wyższy niż 104. Do zgłoszenia wybrać ten nowy build.
5. Dodać zgodny wpis Dogi do wszystkich pięciu changelogów i do What's New
   1.13 w App Store Connect. Obecne wpisy #44/#45 pozostawić. Materiały mają
   opisywać rzeczywistego przewodnika i krótkie animacje; nie obiecywać czatu AI.
6. Na dokładnie tym buildzie TestFlight sprawdzić: stary kupiony raport, nowy
   raport za jeden kredyt, błąd/retry, rozpoczęty wcześniej plan → dzień 4 →
   dzień 7, brak podwójnego XP, darmowy sukces, zakup/restore Premium i jego
   wygaśnięcie, zapis/edycję psa oraz zmiany języka. Poprzednie potwierdzenia
   publicznej 1.12 dotyczą zgodności starego klienta, nie zastępują tego testu.
7. Wysłać jedną wersję 1.13 i zastosować etapowe udostępnianie automatycznych
   aktualizacji. Obserwować błędy quizu, zakupów, kredytów, zapisów i treningów
   według wersji/builda; zatrzymać rollout przy odtwarzalnej regresji.

Alternatywa przy pilnej publikacji: wydać #44/#45 z builda 104 po jego akceptacji
w TestFlight, a Dogi w następnej wersji. To wybór tempa, nie wymóg techniczny.
Nie ma potrzeby tworzenia osobnych wydań dla samych #44 i #45 — już są scalone.

### 2. Osobny etap Firebase: #41

Nie łączyć aktywacji ścisłych reguł z publikacją 1.13/Dogi. Reguły obejmują od
razu wszystkie zainstalowane klienty; etapowa aktualizacja App Store tego nie
ogranicza. Samo zakończenie siedmiu dni rolloutu nie oznacza, że stare aplikacje
zniknęły z urządzeń.

1. Rozwiązać konflikty #41 względem aktualnego main. Zachować katalog 25 planów
   i 155 sesji oraz poprawki raportów. Nie wdrażać starych źródeł tego brancha.
2. Sprawdzić używane wersje i stare operacje: bezpośredni zapis profilu psa,
   aktualizacja postępu, ukończenie treningu bez `planId`. Zidentyfikować
   najstarszy rzeczywiście kompatybilny build na każdej obsługiwanej platformie.
3. Przygotować przejście starszych użytkowników. Próg typu 95% aktualizacji
   nadal pozostawia użytkowników narażonych na błędy. Potrzebna jest aktualizacja
   kompatybilnego klienta lub świadomie obsłużona ścieżka wymuszenia aktualizacji
   przed zablokowaniem ich operacji. Offline, otwarta stara aplikacja i brak
   świeżego Remote Config także wymagają uwzględnienia.
4. Remote Config porównuje wersję pakietu przez `pub_semver`: operować rzeczywistą
   wersją, np. 1.0.13, nie marketingowym 1.13. Nie podnosić minimum automatycznie
   w ramach tego planu; obecna produkcyjna wartość nie była ponownie odczytana.
5. Po przejściu tej bramki wdrożyć wyłącznie przejrzaną ścisłą Function, wykonać
   testy kompatybilnych klientów. Następnie osobno wdrożyć reguły My Dogs.
6. Po każdym kroku sprawdzić pierwszego/drugiego psa, Considering, zdjęcia,
   darmowy/Premium trening, retry i brak ponownego XP. Obserwować błędy
   uprawnień, a przy regresji przywrócić poprzednią konfigurację tego kroku.
   Nie usuwać postępu, uprawnień ani katalogu nowych sesji w ramach rollbacku.

#41 nie wymaga z definicji kolejnej wersji App Store: kompatybilny klient jest
już częścią wcześniejszych zmian. Osobne muszą być decyzja i wdrożenie backendu.
Dodatkowy build jest potrzebny tylko wtedy, gdy audyt przejścia pokaże brak
obsługi wymaganej aktualizacji lub odzyskiwania po odmowie dostępu.

### 3. Późniejsze zmiany

Rive z pełnym riggiem, Ask Dogi z backendem AI, nowe płatne benefity/produkty,
zmiany scoringu czy migracje danych nie są częścią tego pakietu. Zaplanować je
oddzielnie według rzeczywistych zależności i kosztów, po pomiarze obecnego MVP.

Dokumentacja Apple: [etapowe wydanie aktualizacji](https://developer.apple.com/help/app-store-connect/update-your-app/release-a-version-update-in-phases).
Dotyczy automatycznych aktualizacji przez siedem dni; użytkownik może wcześniej
pobrać aktualizację ręcznie. Nie zapewnia to wersjonowania Firebase.

## Wynik pierwotnego audytu

Wstrzymać scalenie/publikację Dogi do poprawy wskazanych problemów. Zachować
możliwość wspólnego wydania 1.13. W tym audycie przygotowano wyłącznie diagnozę,
testy tymczasowe i plan; nie zmieniono kodu produkcyjnego, nie scalano PR-ów,
nie wdrażano Firebase i nie zmieniano metadanych ani publikacji App Store.

## Realizacja poprawek — 2026-10-02

Wszystkie trzy ustalenia kodowe zostały naprawione na branchu Dogi:

- P1: pełne pytanie i odpowiedzi można przewijać; skrócono tekst postępu,
  zabezpieczono nagłówek z większą czcionką i przywracanie poprzedniej karty.
  Test przechodzi wszystkie 13 pytań w pięciu językach na 320×568 przy skali
  tekstu 1.6, przewija do ostatniej opcji, wybiera ją i sprawdza komplet danych
  przekazanych do wyliczenia wyniku. Osobny test sprawdza wznowiony quiz.
- P2/analityka: oba zdarzenia oferty używają wspólnego źródła i ID planu.
  Ekspozycja wymaga widoczności co najmniej połowy rzeczywistego CTA, nie
  obrazka Dogi. Testy sprawdzają brak ekspozycji poza ekranem/w ukrytej zakładce,
  deduplikację oraz zgodność parametrów wyświetlenia i kliknięcia.
- P2/porównanie: instrukcje dla zera, jednej i dwóch ras zajmują stały obszar.
  Testy w pięciu językach przy 320 px i skali 1.6 sprawdzają pozycję pierwszej
  karty, wysokość instrukcji i offset przewijania przy zmianie wyboru.

Końcowa weryfikacja: 193 testy Fluttera przechodzą; analiza bez uwag;
kompilacja iOS simulator debug przechodzi; `git diff --check` bez problemów.
Nie zmieniono backendu, reguł, uprawnień zakupowych, ID sesji ani wersji pakietu.
W pięciu changelogach dodano te same dwa punkty o Dogi i poprawkach UX na końcu
sekcji v1.0.13, zachowując wcześniejsze sześć punktów #44/#45.

Potwierdzony ponownie przez API stan przed PR: 1.13 jest
`PREPARE_FOR_SUBMISSION`, publiczna 1.12 jest `READY_FOR_SALE`; build 104 nadal
nie zawiera Dogi. #41 nadal pozostaje konfliktnym draftem i nie jest częścią
tego scalenia. Scalenie kodu służy przygotowaniu nowego buildu TestFlight;
nie oznacza zgody na wysłanie wersji do App Store Review bez bramki urządzenia.
