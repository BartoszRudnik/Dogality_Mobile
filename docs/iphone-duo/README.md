# Dogality — iPhone Duo

Przygotowanie wersji 1.14, 26 października 2026. Build dystrybucyjny wykona istniejący workflow Xcode Cloud po połączeniu zmian z `main`. Zgłoszenie do oceny i publikację wykonuje właściciel aplikacji.

## Zawartość i wersjonowanie

- `build/duo-release/screenshots/{pl,en,de,es,fr}`: 30 rzeczywistych ujęć na symulatorze Duo. Na język: dwa z ekranu zewnętrznego i cztery z wewnętrznego, w tym dwa poziome. Dane demonstracyjne są lokalne; nie pokazują zakupów ani wymyślonych wyników dopasowania.
- `release-notes/*.txt`: „Co nowego” w pięciu językach aplikacji. `app-store-release-notes/*.txt`: tłumaczenia pozostałych 15 języków sklepu. Regionalne warianty angielskiego, hiszpańskiego i francuskiego korzystają z odpowiedniego wspólnego tekstu.
- `app-review-notes.txt`: scenariusze dla recenzenta; istniejące dane kontaktowe i dane konta recenzenta pozostają w App Store Connect.
- `app-store-connect-verification.json`: odczyt zapisanych ustawień szkicu i workflow, bez danych uwierzytelniających.
- `verification.json`: wyniki testów i jawne granice weryfikacji.
- `build/duo-release/screenshots-verification.json`: wymiary, tryb RGB i sumy kontrolne. `visual-qa` zawiera arkusze przeglądowe; nie są zrzutami do sklepu.

W kodzie i changelogu kontynuowana jest numeracja `1.0.14`. Skrypt Xcode Cloud jawnie ustawia wersję sklepową `1.14` i numer kompilacji z `CI_BUILD_NUMBER`, zgodnie z istniejącą publiczną numeracją 1.13 → 1.14. Minimalny iOS 15.6 i rodzina urządzeń iPhone pozostają zachowane. Changelog aplikacji zawiera wpis w PL, EN, DE, ES i FR.

## App Store Connect i Xcode Cloud

Używany jest istniejący szkic **1.14**, aplikacja `com.rudnik.dogality` (6767219611). Wszystkie 25 istniejących lokalizacji obejmują przetłumaczone „Co nowego” oraz po sześć zrzutów w grupie `IPHONE_DUO_PROFILE`. PL/EN/DE/ES/FR i ich warianty regionalne używają właściwego języka interfejsu; pozostałe języki mają angielskie zrzuty. Biblioteka przechowuje 30 unikalnych obrazów, przypisanych łącznie 150 razy. Pozostałe materiały sklepu pozostają zachowane. Wynik zdalnej kontroli znajduje się w osobnym pliku weryfikacyjnym.

Workflow **Upload to Testflight** jest włączony, reaguje na `main` i archiwizuje schemat Runner do dystrybucji App Store. Używa „Latest Release”, obecnie Xcode 27.1 (27A9275). Kontrola w `ios/ci_scripts/ci_post_clone.sh` zatrzyma build przy SDK starszym niż iOS 27.1. Nie uruchamiano kompilacji Cloud przed połączeniem zmian. W szkicu nie wybrano starej kompilacji.

Po połączeniu zmian z `main`:

1. Sprawdź zakończenie workflow i przetworzenie kompilacji 1.14 w TestFlight. Potwierdź numer kompilacji, SDK, minimum 15.6, rodzinę iPhone i trzy orientacje w podpisanym archiwum Cloud. Lokalny podpis deweloperski nie zastępuje tej kontroli. Dla pobranego archiwum można użyć `python3 tool/duo/verify_release.py --archive <plik.xcarchive> --expected-version 1.14 --require-distribution`; porównaj też commit archiwum z commitem połączonym do `main`.
2. Przejdź testy akceptacyjne na TestFlight, szczególnie zakup/odtworzenie, istniejący płatny raport i zapis treningu. Sprawdź oba ekrany fizycznego Duo, jeżeli urządzenie jest dostępne.
3. Wybierz nową kompilację w szkicu 1.14. Sprawdź podgląd zrzutów Duo i notatkę App Review, zachowując dane logowania recenzenta.
4. Samodzielnie wyślij wersję do oceny i opublikuj zgodnie z wybranym trybem wydania.
5. Po udostępnieniu wersji sprawdź stronę aplikacji. Apple wiąże oznaczenie optymalizacji Duo z przesłaniem zrzutów tego urządzenia. Zapis zrzutów w szkicu nie potwierdza jeszcze widoczności odznaki na publicznej stronie.

Nie wysyłano zgłoszenia do oceny ani nie zmieniano backendu, produktów czy uprawnień.

## Materiały lokalne i archiwum historyczne

Wygenerowane obrazy i ZIP znajdują się w ignorowanym przez Git katalogu `build`; zachowaj pakiet `build/duo-release/Dogality-iPhone-Duo-App-Store.zip` niezależnie od czyszczenia projektu.

Lokalne archiwum `build/ios/archive/Runner.xcarchive` powstało przed podniesieniem wersji: 1.0.13 (2026.10.26), SDK 27.1, poprawny podpis Apple Development, trzy orientacje, wyłącznie iPhone. Jego metadane są w `build/duo-release/archive-verification.json`. Lokalny eksport App Store nie powiódł się z powodu niedopasowanego profilu podpisywania. To historyczny wynik; docelowy build i podpis zapewnia Xcode Cloud. Nie regenerowano ani nie unieważniano certyfikatów.

Opcjonalny `tool/duo/build_release.sh <numer kompilacji> 1.14` służy wyłącznie do lokalnego archiwum i eksportu. Nie przesyła aplikacji ani zgłoszenia. Nie jest wymaganym krokiem procesu Cloud.

## Odtworzenie zrzutów

Uruchom `flutter run --debug --no-pub -t tool/duo_capture.dart -d <UUID Duo>`. Osobny punkt wejścia odrzuca tryb release i nie jest importowany przez produkcyjne `lib/main.dart`. Używa właściwych widgetów i tłumaczeń, bez Firebase i RevenueCat. Serwer sterowania jest dostępny wyłącznie pod `127.0.0.1:8127`.

W Device Hub ustaw pozycję i orientację urządzenia, następnie przechwyć odpowiednią grupę:

```sh
python3 tool/duo/capture_screenshots.py outer --device <UUID Duo>
python3 tool/duo/capture_screenshots.py inner --orientation portrait --device <UUID Duo>
python3 tool/duo/capture_screenshots.py inner --orientation landscape --device <UUID Duo>
```

Każdy krok sprawdza rzeczywiste wymiary okna i błędy Fluttera. `verify_screenshots.py` wymaga Pillow. Usuwa tylko nieużywany, całkowicie nieprzezroczysty kanał alfa; nie skaluje zrzutów. Wszystkie pięć końcowych arkuszy zostało obejrzanych.

## Granice weryfikacji

243 testy Fluttera przeszły; analiza, formatowanie i składnia skryptów są poprawne. Sprawdzono pięć języków, oba motywy, tekst 100%/200%, granice nawigacji i małą wysokość. Testy zmiany rozmiaru kontrolują zachowanie odpowiedzi, formularza, wyszukiwania, przewinięcia, porównania i raportu oraz pojedyncze wykonanie zapisu treningu.

Na symulatorze z danymi demonstracyjnymi sprawdzono składanie, rozkładanie, obrót i interakcje po częściowym otwarciu. Tryb dowolnej zmiany rozmiaru Device Hub odrzucił inicjalizację (CoreDeviceError 24001, warunek orientacji); małe okna sprawdzono testami widgetów. Fizyczne Duo, produkcyjne zakupy oraz podpisany build dystrybucyjny 1.14 pozostają do sprawdzenia po Cloud.

## Wymagania Apple

Zweryfikowane 26 października 2026:

- [Przygotowanie aplikacji na iPhone Duo](https://developer.apple.com/iphone-duo/prepare/)
- [Specyfikacja zrzutów App Store](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)
- [Zgłaszanie aplikacji na Duo i odznaka](https://developer.apple.com/news/?id=kkphp5qo)
- [App Asset Library i przypisanie materiałów](https://developer.apple.com/documentation/appstoreconnectapi/placing-assets-on-your-app-store-surfaces)

Zrzuty zewnętrzne: 1398 × 2034 lub 2034 × 1398. Wewnętrzne: 2007 × 2853 lub 2853 × 2007. PNG bez przezroczystości.
