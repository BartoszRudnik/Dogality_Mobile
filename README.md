# Dogality

## Konfiguracja klienta

Wymagane są Flutter i Python 3. W katalogu głównym przy pierwszej konfiguracji utwórz prywatny plik, jeśli jeszcze go nie masz.

```sh
mkdir -p .dogality
cp -n tool/config/keys.example.json .dogality/keys.json
chmod 600 .dogality/keys.json
```

Uzupełnij tylko pola potrzebne dla wybranej platformy. Odpowiednie zmienne środowiskowe mają pierwszeństwo przed plikiem. W CI wystarczą same zmienne.

| Platforma | Klucz aplikacji Firebase | Publiczny klucz SDK RevenueCat |
| --- | --- | --- |
| iOS | FIREBASE_IOS_API_KEY | REVENUECAT_IOS_API_KEY (appl_) |
| Android | FIREBASE_ANDROID_API_KEY | REVENUECAT_ANDROID_API_KEY (goog_) |
| Panel web | FIREBASE_WEB_API_KEY | — |

Po każdej zmianie kluczy uruchom generator dla odpowiedniej platformy. Skrypt tworzy plik definicji Dart oraz natywny plik Firebase dla iOS lub Androida. Git ignoruje te pliki. Zachowaj argument --dart-define-from-file również przy flutter build.

```sh
python3 tool/configure.py ios
flutter run --dart-define-from-file=.dogality/ios.json

python3 tool/configure.py android
flutter run --dart-define-from-file=.dogality/android.json

python3 tool/configure.py web
(cd apps/adoption_admin_web && flutter build web --dart-define-from-file=../../.dogality/web.json)
```

W Xcode Cloud ustaw obie zmienne iOS jako Secret w workflow. Skrypt ci_post_clone.sh przygotowuje konfigurację automatycznie. Udostępniaj zmienne tylko zaufanym buildom. Dla debugowania iOS zarejestruj token wygenerowany przez SDK w Firebase App Check dla urządzenia. Nie zapisuj tokenu w repozytorium.

Klucze klienta są widoczne w skompilowanej aplikacji. Ogranicz klucze Firebase do potrzebnych API i aplikacji. GEMINI_API_KEY i RC_WEBHOOK_SECRET pozostają wyłącznie w Secret Manager dla Cloud Functions. Nie dodawaj ich do plików Fluttera. Po użyciu flutterfire configure sprawdź różnice w plikach Dart przed commitem, ponieważ CLI może ponownie wpisać tam klucze.
