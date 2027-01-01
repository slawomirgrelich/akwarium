# akwarium

## Katalog „Moje nawozy”

Katalog jest dostępny z bezpłatnej karty „Moje nawozy” w Narzędziach oraz
z ikony katalogu w nagłówku Kalkulatorów i ekranu nawożenia.
Obsługuje dodawanie, edycję, usuwanie z potwierdzeniem, duplikowanie,
archiwizację, wyszukiwanie po nazwie i filtrowanie kategorii. Formularz jest
dostępny także dla pozycji archiwalnych.

- Plan darmowy: **2 aktywne pozycje**. Archiwalne nie zajmują limitu.
  Dodawanie, duplikowanie i przywracanie podlegają limitowi; edycja, usuwanie
  i archiwizacja istniejących pozycji działają również po wygaśnięciu PRO
  oraz u użytkowników, którzy mają więcej aktywnych pozycji z czasu starszego
  limitu (ekran pokazuje wtedy wyjaśnienie zamiast blokady).
  Limit nie uruchamia reklam ani automatycznego okna zakupu.
- Kalkulator roztworów pozostaje w PRO. „Utwórz z kalkulatora roztworów”
  przenosi bieżącą sól, objętość roztworu, masę, litraż akwarium, cel tygodniowy
  oraz stężenia do formularza. Zapis wymaga zatwierdzenia.
- `elementMgPerMl` oznacza mg pierwiastka/jonu w 1 ml roztworu,
  a `ppmPerMlAt100L` przyrost mg/l po podaniu 1 ml do **100 l**.
  To różne wielkości; wynik dla aktualnego akwarium nie jest błędnie
  oznaczany jako wynik dla 100 l.

### Schemat i zapis

Nowa kolekcja `users/{uid}/fertilizers/{id}` przechowuje `FertilizerItem`:
`id`, `name`, `category` (`macro`, `micro`, `carbon`, `conditioner`, `other`),
`unit` (domyślnie `ml`), `mode` (`readyMade`, `solution`), opcjonalne `solution`,
`note`, `isArchived`, `createdAt`, `updatedAt`. Daty są znacznikami czasu
Firestore, lokalnie tekstem ISO 8601. Odczyt toleruje brakujące i niepoprawne
pola: nieznana kategoria to `other`, brak daty to epoka, niepoprawne liczby
roztworu są pomijane, a nie zamieniane na pozorne dawki. Identyfikator dokumentu
ma pierwszeństwo przed polem `id`. Aktualizacje zachowują nieznane pola dokumentu
przez zapis z `merge`.

`FertilizerCatalogService` zapisuje dane i kolejkę zmian razem w
SharedPreferences pod `fertilizer_catalog.v1.user.{uid}`; gość ma osobny klucz
`fertilizer_catalog.v1.guest`. Nie ma automatycznego przenoszenia danych gościa
na konto. Zapis lokalny kończy operację formularza bez oczekiwania na sieć.
UI osobno sygnalizuje oczekującą synchronizację i błędy. Kolejka (także usunięcia)
przeżywa ponowne uruchomienie i jest odtwarzana przy otwarciu katalogu.
Synchronizacja działa podczas otwarcia katalogu, ponawia próby co 30 sekund
i oferuje ręczne ponowienie. Nie jest to usługa działająca po zamknięciu aplikacji.
Zmiany oczekujące lokalnie mają pierwszeństwo przed snapshotami; pusta pamięć
podręczna Firestore nie usuwa lokalnych wpisów. Potwierdzenie wcześniejszego
zapisu nie usuwa z kolejki późniejszej edycji tego samego nawozu.

Limit jest regułą aplikacji działającą również offline, nie transakcją globalną
między urządzeniami. Równoczesne dodawanie offline na kilku urządzeniach może
przekroczyć limit po synchronizacji; takie wpisy nie są usuwane ani blokowane
do edycji. Istniejące reguły Firestore ograniczają podkolekcję do właściciela
konta; nie egzekwują limitu PRO na serwerze.

### Wnioski audytu i zgodność

- Istnieją dwa adaptery Firestore (`DatabaseService`, `FirestoreService`)
  operujące na akwariach oraz lokalny `AquariumProvider`. Nowy katalog jest
  niezależną kolekcją użytkownika, nie polem akwarium ani migracją jego danych.
- `JournalPreparation` i historyczne pola `fertilizerName`, `fertilizerDose`,
  `fertilizerUnit` pozostają bez zmian. Zmiana lub usunięcie pozycji katalogu
  nie zmienia historii nawożenia.
- Główny kalkulator korzysta z `calculateFertilizerDose` i `saltRecipes`;
  prosty `FertilizerScreen` liczy ogólną dawkę, nie recepturę soli.
  Import receptury korzysta wyłącznie z głównego kalkulatora i jego wzorów.
  Karta wejściowa Kalkulatorów w Narzędziach także jest bramkowana PRO:
  katalog ma własne bezpłatne wejście, również w trybie początkującym,
  respektujące widoczność modułu kalkulatorów.
- W dotychczasowych modelach występują bezpośrednie rzutowania pól. Nowy model
  stosuje defensywny odczyt, bez zmiany zachowania starszych modeli.
- Nie są potrzebne nowe indeksy, zależności ani zmiany reguł Firestore.
  Kolekcja odczytywana jest bez `orderBy`, żeby nie pomijać wpisów bez dat.

Testy katalogu: `flutter test test/fertilizer_catalog_test.dart
test/fertilizer_catalog_widget_test.dart`. Obejmują serializację i fallbacki,
zapis lokalny, kolejkę offline, izolację kont, błędy zapisu, limit PRO,
formularz i przekazanie obliczeń. Adapter sieciowy w testach jest zastępowany
kontrolowanym źródłem; testy nie zapisują danych do produkcyjnego Firestore.

## Harmonogramy nawożenia

Każdy zbiornik ma własny harmonogram (przycisk „Harmonogram nawożenia” w
szczegółach akwarium), a karta „Nawożenie dziś” w Narzędziach pokazuje dawki
do podania we wszystkich zbiornikach, pogrupowane po zbiorniku.

- Reguły (`TankFertilizerScheduleEntry`) są w nowej podkolekcji
  `users/{uid}/aquariums/{tankId}/fertilizer_schedule/{id}`. Przechowują
  migawkę nazwy i jednostki, więc zmiana lub archiwizacja pozycji katalogu nie
  psuje harmonogramu. Rytm: `daily`, `every_n_days` (`intervalDays`) albo
  `weekdays` (ISO 1–7). Wyłączenie pozycji (`active: false`) jej nie usuwa.
- `FertilizerScheduleEngine` liczy dni kalendarzowe w strefie urządzenia (lub
  przekazanej `tz.Location`), pomija dawki już podane danego dnia
  (`lastAppliedAt`), deduplikuje dokumenty i reguły tego samego nawozu oraz
  oznacza jako pominięte dawki z `skipOnWaterChangeDay` w dniu podmiany
  (wpis dziennika `waterChange` albo zaplanowane zadanie podmiany).
- „Zapisz podanie” zapisuje w jednym batchu zwykły wpis dziennika
  (`entryType: fertilizing`, `preparations`, przy jednej dawce także historyczne
  pola `fertilizer*`, tag `harmonogram`) oraz `lastAppliedAt` reguł. Id wpisu
  jest deterministyczne dla zbiornika, dnia i zestawu reguł, więc ponowienie
  nie dubluje wpisu. Offline zapis trafia do kolejki Firestore, a UI informuje
  o późniejszej synchronizacji.
- Harmonogram jest bezpłatny; „Kopiuj harmonogram z innego zbiornika” wymaga
  PRO i nie dubluje nawozów, które docelowy zbiornik już ma.
- Istniejące dokumenty akwariów i dziennika nie są zmieniane; reguły Firestore
  `users/{uid}/{document=**}` obejmują nową podkolekcję.

Testy: `flutter test test/tank_fertilizer_schedule_test.dart
test/tank_fertilizer_schedule_widget_test.dart`.

## Widżet nawożenia na ekranie głównym (Android i iOS)

Widżet (`home_widget`) pokazuje aktywny zbiornik, status („Do podania dziś”,
„Wszystko podane”, …) oraz dzisiejsze albo najbliższe dawki. Na Androidzie
dotknięcie otwiera „Nawożenie dziś” z aktywnym zbiornikiem na górze, na iOS
harmonogram tego zbiornika. Dawki zapisuje się w aplikacji.

- `buildFertilizerWidgetSnapshot` przygotowuje w Dart zlokalizowane dane na 14
  dni, a `FertilizerWidgetProvider` (Kotlin) wybiera wpis dla dzisiejszej daty.
  Na Androidzie alarm o północy (`HomeWidgetScheduledUpdateReceiver`) przełącza dzień przy
  zamkniętej aplikacji; bez zgody na dokładne alarmy może się opóźnić.
- `FertilizerWidgetHost` publikuje dane przy starcie, zmianie harmonogramu,
  zapisie dawki, zmianie zbiornika lub języka oraz przy wyjściu z aplikacji.
  Po wylogowaniu i usunięciu konta widżet jest czyszczony.
- Zmiany z innego urządzenia widżet pokaże dopiero po otwarciu aplikacji.
- Link: `akwarium://widget?homeWidget=1&link=<NotificationDeepLink>`. Domyślne
  deep linki Fluttera na Androidzie są wyłączone
  (`flutter_deeplinking_enabled=false`).
- iOS: `FertilizerWidget` (WidgetKit, mały i średni) czyta `fertilizer_widget`
  z App Group przekazanej przez `saveWidgetData(appGroupId: ...)`. Oś czasu
  zmienia dzień o lokalnej północy. Po 14 dniach trzeba otworzyć aplikację.
  Link `scheduleUri` obsługuje `home_widget` (`FlutterDeepLinkingEnabled=false`).
- Podpis iOS: przypisz `group.com.slawek.grelich.akwarium` do identyfikatorów
  `com.slawek.grelich.akwarium` i `com.slawek.grelich.akwarium.FertilizerWidget`
  w Apple Developer. Odśwież oba profile w Codemagic lub wybierz ten sam zespół
  dla obu targetów w Xcode. Runner już osadza rozszerzenie.

Testy: `flutter test test/fertilizer_widget_test.dart`.

## Przypomnienia i harmonogram podmian

Przypomnienia są lokalne (`flutter_local_notifications`; bez FCM i SDK
reklamowego) i są przeliczane przez `CareReminderSync` po starcie,
wznowieniu, zapisie dawki, zmianie harmonogramu i zapisie podmiany.

- **Nawożenie:** jedno powiadomienie na zbiornik i dzień (horyzont 3 dni oraz
  pierwsza dawka reguł z późniejszą datą rozpoczęcia),
  np. „Akwarium 60: Preparat A (5 ml), Preparat B (2.5 ml)”. Id jest
  deterministyczne (zbiornik + dzień), a posiadane id są zapamiętane
  (`care_reminder_ids_v1`), więc ponowne planowanie nie tworzy duplikatów, a
  nieaktualne przypomnienia są anulowane. Dotknięcie otwiera harmonogram
  zbiornika (`akwarium:fertilizer-schedule/<id>`) albo „Nawożenie dziś”.
- **Harmonogram podmian** (ekran zbiornika → ikona przypomnień albo karta w
  symulatorze): interwał 1–30 dni, dzień startu, godzina, opcjonalny stały
  cykl oraz przełącznik „Bez harmonogramu podmian”. Wyłączony harmonogram nie
  wysyła przypomnień, nie planuje pominięć nawozów i pokazuje neutralny stan
  na pulpicie. Dokument: `aquariums/{tankId}/settings/care_schedule`, lokalna
  kopia `tank_care_schedule_v1:<id>`; nowszy `updatedAt` wygrywa.
- **Symulator podmiany:** po zapisie przelicza kolejny termin i pokazuje
  nawozy pominięte dziś (reguły z flagą „pomiń w dniu podmiany”). Zaplanowane
  dni podmian są też uwzględniane przy pominięciach w „Nawożenie dziś”.
- **Free vs PRO:** Free — przypomnienia dla aktywnego zbiornika; PRO —
  wszystkie zbiorniki i stały cykl. Edycja zapisanych ustawień nigdy nie jest
  blokowana.

Testy: `flutter test test/care_schedule_test.dart
test/care_schedule_widgets_test.dart`.

## Skaner AI

Ekran `PlantScannerScreen` (`lib/screens/plant_scanner_screen.dart`, dostępny
jako `AiScannerPage`) wysyła zdjęcie do Cloud Function `analyzeAquariumImage`
w trybie `mode: 'plant'` z celem `goal`: `identify` (identyfikacja gatunku),
`diagnose` (diagnostyka problemów) lub `both`. Klucz Gemini istnieje wyłącznie
po stronie serwera (nagłówek `x-goog-api-key`), a logi nie zawierają uid, treści
odpowiedzi modelu ani komunikatów błędów — tylko kod/klasę błędu.

Odpowiedź: `{goal, result, quota}`. `result` zawiera `subjectType`
(`plant|fish|invertebrate|unknown`), sekcje `identification`
(`commonName`, `latinName`, `confidence`, `alternatives`) oraz `diagnosis`
(`condition`, `summary`, `issues[{type: deficiency|algae|leaf_loss|pest|other}]`,
`actions`, `recommendedTags`). `result.recommendedTags` jest obecne zawsze
(maks. 2 tagi z zamkniętej listy, także `[]`, np. dla celu `identify`). Parser
(`lib/models/plant_scan.dart`) akceptuje też starsze kształty
(`namePl`/`nameLatin`, `problemName`/`category`), a brak wymaganej sekcji kończy
się czytelnym błędem `invalidResponse`. Starsze tryby `species`/`diagnosis`
nadal zwracają wynik modelu, uzupełniony o `recommendedTags`.

Plany:

- **Free** — 1 skan na 7 dni, egzekwowany w funkcji (dokument
  `ai_scan_quota/{uid}`: `lastScanAt`, `reservedUntil`; tylko do odczytu dla
  właściciela). Nieudane skany (sieć/model) nie zużywają limitu. Po wyczerpaniu
  funkcja zwraca `permission-denied` z `details.reason = 'free-quota'` i
  `renewsAt`; UI pokazuje datę odnowienia i korzyści PRO. Historia: 2 najnowsze
  wpisy w pełnej karcie, starsze jako kompaktowa lista (nadal do otwarcia).
- **PRO** — bez limitu, pełna historia, filtr po zbiorniku i porównanie w czasie.

Historia skanów: `users/{uid}/plant_scans` (`goal`, `result`, miniatura JPEG
~160 px w base64, `tankId`, `tankName`, `note`, `createdAt`, `updatedAt`).
Zapis działa offline (cache Firestore). Szybkie akcje wyniku: przypięcie do
zbiornika (z opcjonalnym monitorowaniem przypadku) i udostępnianie; dla roślin
kalkulator i harmonogram nawożenia, dla ryb i bezkręgowców parametry wody i
obsada. Bez `subjectType` (starszy backend lub zapis) typ wynika z objawów i
katalogu gatunków; nierozpoznany obiekt dostaje tylko parametry wody.

Zdjęcie jest skalowane do 1280×1280 (JPEG 80) przed wysłaniem.

Analizy AI w Dzienniku: wynik skanera (przełącznik domyślnie włączony, zapis
do aktywnego zbiornika; także z „Historii skanów”) i każda analiza Doradcy AI
parametrów wody zapisują się jako wpisy `journal` z `entryType: ai`
(`lib/services/ai_journal_service.dart`). Zapisane przypadki AI
(`ai_diagnostic_cases`) są pokazywane na osi czasu i w kalendarzu razem z nimi,
pod filtrem „AI”.

Nieobsłużone wyjątki w buildach release trafiają do Firebase Crashlytics
(`lib/services/crash_reporting.dart`).

Tryb demonstracyjny (tylko debug): `--dart-define=AI_SCANNER_MOCK=true`.
Po zmianach wdroż: `firebase deploy --only functions,firestore:rules`.

Asystent glonów korzysta z analogicznych zmiennych:
`ALGAE_ASSISTANT_ENDPOINT` i `ALGAE_ASSISTANT_ALLOW_MOCK`. Endpoint otrzymuje
parametry `NO3`, `PO4`, `Fe`, `pH`, `KH`, światło, CO2, podłoże oraz opcjonalne
`image_base64`. Zwraca JSON z polami `glon`, `przyczyna` i tablicą
`plan_dzialania`. Przykładowe uruchomienie produkcyjne:

```text
flutter run --dart-define=ALGAE_ASSISTANT_ENDPOINT=https://example.com/api/algae-diagnosis --dart-define=ALGAE_ASSISTANT_ALLOW_MOCK=false
```

## Powiadomienia sklepów o subskrypcjach

Kod: `functions/src/store_notifications.ts`, testy: `npm --prefix functions test`.

- `onPlayRtdn` (Pub/Sub) — Google Play RTDN. Stan zakupu jest zawsze pobierany
  z Google Play Developer API; aktualizuje `users/{uid}` i `play_purchases`.
  Błędy przejściowe (w tym 401/403) są ponawiane.
- `appStoreNotifications` (HTTPS) — App Store Server Notifications v2.
  Przyjmuje tylko JWS podpisany przez Apple; spóźnione powiadomienia są
  pomijane.
- Idempotentność: `store_notification_events/{play_<messageId>|apple_<uuid>}`.
- Wygaśnięcie jednego zakupu nie odbiera PRO z innego źródła (Lifetime, admin,
  polecenia, trial, drugi sklep). Zwrot kończy dostęp od razu.

### Konfiguracja

Zmienne: `PLAY_RTDN_TOPIC` (opcjonalna, w `functions/.env`, domyślnie
`play-rtdn`). Nowych sekretów nie ma; wdrożenie nadal wymaga istniejących
`GEMINI_API_KEY`, `APP_STORE_KEY_ID`, `APP_STORE_ISSUER_ID`,
`APP_STORE_PRIVATE_KEY`.

1. `firebase deploy --only functions` (przy pierwszym wdrożeniu CLI prosi
   o potwierdzenie ponawiania `onPlayRtdn` i włącza Pub/Sub oraz Eventarc).
2. Google Cloud Console → Pub/Sub → temat `play-rtdn` → Permissions: dodaj
   `google-play-developer-notifications@system.gserviceaccount.com` z rolą
   *Pub/Sub Publisher*.
3. Play Console → Monetize → Monetization setup → Real-time developer
   notifications: temat `projects/moje-akwarium-40a75/topics/play-rtdn`,
   zakres obejmujący subskrypcje, anulowane zakupy (voided) i produkty
   jednorazowe; potem „Send test notification”.
4. Konto usługi funkcji (domyślnie
   `760131458678-compute@developer.gserviceaccount.com`) musi mieć w Play
   Console → Users and permissions uprawnienia do danych finansowych oraz
   zarządzania zamówieniami i subskrypcjami.
5. App Store Connect → App Information → App Store Server Notifications:
   *Version 2*, adres produkcyjny i sandbox
   `https://us-central1-moje-akwarium-40a75.cloudfunctions.net/appStoreNotifications`.
6. Opcjonalnie włącz w Firestore politykę TTL dla pola `expireAt` w kolekcji
   `store_notification_events` (usuwanie po 90 dniach).

## PRO i udostępnianie

- **Paszport Zbiornika (PRO)**: raport PDF ma zawsze dwie strony A4. Pierwsza to
  nagłówek z logo, kafelki ostatnich parametrów ze statusem (te same normy co w
  aplikacji), obsada z zsumowanymi gatunkami i zapisany sprzęt; druga to
  podsumowanie czynności, ostatnie wpisy dziennika i statystyki parametrów.
  Plan konserwacji trafia na tę stronę, na której jest miejsce.

- **Jedno źródło limitów:** `lib/services/plan_limits.dart` (`PlanLimits`).
  Z niego korzystają bramki (`ProAccessService`, `PlantScanQuota`, przypomnienia),
  paywall, ekran „Korzyści PRO” oraz tabela porównania (`PlanComparisonTable`).
  Free: 1 zbiornik, 2 aktywne nawozy w katalogu, 2 aktywne przypomnienia
  w dzienniku, 5 zdjęć na zbiornik, skaner AI 1 skan na 7 dni i 2 pełne karty
  w historii. Starsze wpisy zawsze można podejrzeć, edytować i archiwizować.
- **Paywall** (`ProPaywallDialog`): porównanie Free vs PRO, stan „PRO aktywne”,
  przycisk „Przywróć zakupy” (z limitem czasu, gdy sklep nie odpowiada) i ogólne
  komunikaty błędów — bez surowych treści wyjątków ani tokenów zakupu w UI
  i logach. Sklep jest wstrzykiwany przez `ProStoreGateway` (testy, fallback).
- **Ekran „Korzyści PRO”** (`ProBenefitsScreen`) jest dostępny z profilu
  (kafelek ustawień i chip statusu planu).
- **Karty do udostępniania** (`ShareSummaryCard`): czysty układ bez ramek
  i cieni, podgląd przed udostępnieniem, PNG z automatycznym fallbackiem do
  wersji tekstowej. Dostępne dla wyniku skanu AI i kalkulatora nawozów;
  karta eksportu wykresu parametrów nie ma już zewnętrznej ramki.
- Brak SDK reklamowego. Po zmianie plików ARB uruchom `flutter gen-l10n`.

## Panel administratora

- **Logika bez UI:** `lib/models/admin_insights.dart` (segmenty aktywności,
  podsumowanie, stan odpowiedzi w zgłoszeniu).
- **Zgłoszenia:** baner stanu odpowiedzi („Nie wysłano”, „Niezapisane zmiany”,
  „Wysłano: data”). Przycisk „Zapisz zgłoszenie” jest aktywny tylko przy
  zmianach, w przeciwnym razie pokazuje „Zapisano”. Po zapisie ekran pozostaje
  otwarty. Przy odczycie odpowiedzi przez użytkownika pojawia się znacznik
  „Odczytano” (na żywo). Widoczne są też wersja aplikacji, system i urządzenie
  z `deviceInfo` oraz skrót użycia konta (plan, zbiorniki, segment).
- **Lista zgłoszeń:** filtry odpowiadają statusom 1:1, a karta pokazuje datę
  utworzenia i oznaczenie odpowiedzi („Bez odpowiedzi”, „Odpowiedziano”,
  „Odpowiedź odczytana”).
- **Usuwanie zgłoszeń:** ikona kosza na liście i w szczegółach, z
  potwierdzeniem. Reguły pozwalają na `delete` tylko administratorowi.
  Usuwany jest dokument, załącznik w Storage (`tickets/{userId}/`) zostaje.
- **Nowe pola w `tickets`:** `repliedAt` (zapisuje admin tylko przy nowej lub
  zmienionej treści odpowiedzi) i `responseReadAt` (zapisuje właściciel po
  otwarciu odpowiedzi). Dla starszych zgłoszeń bez `repliedAt` data wysyłki jest
  przybliżana z `updatedAt` i oznaczona jako szacunkowa.
- **Nowe pola w `users`** (zapisuje `UserActivityService`): `activeDaysCount`,
  `lastActiveDay` (`yyyy-MM-dd`), `appVersion`, `platform`, `tanksCount`
  (liczony przy logowaniu i wznowieniu aplikacji).
- **Segmenty aktywności:**
  - Nowy: konto młodsze niż 7 dni.
  - Jednorazowy: 1 dzień aktywności.
  - Regularny: co najmniej 6 dni aktywności i aktywność w ostatnich 14 dniach.
  - Sporadyczny: pozostali.
  - Brak danych: brak dat i licznika.
- **Starsze konta bez licznika:** liczba dni jest szacowana z `createdAt`
  i `lastActiveAt` (maks. 2), a licznik rośnie od następnego uruchomienia
  aplikacji.
- **Zakładka „Użytkownicy”:** pasek podsumowania, który działa też jako filtr
  segmentu, sortowanie „Aktywność”, a przy każdym użytkowniku segment, liczba
  aktywnych dni, wersja, platforma i liczba zbiorników.
- **Wdrożenie reguł:** po zmianach uruchom
  `firebase deploy --only firestore:rules`.
- **Testy reguł:** `npm --prefix firestore-tests install`, potem
  `npm --prefix firestore-tests run test:emulator` (`firebase-tools` 16 wymaga
  JDK 25+). Podkolekcje `users/{uid}` dopasowuj jako
  `/users/{userId}/{subcollection}/{document=**}` – sam `{document=**}` objąłby
  też dokument użytkownika.

A new Flutter project.

## Telemetria paywalla

Lekkie liczniki otwarć i kliknięć paywalla PRO, bez zewnętrznego SDK analitycznego.

- Każde otwarcie `ProPaywallDialog.show(context, source: ...)` / `ProBenefitsScreen(source: ...)` podaje `PaywallSource`: `ai_scanner`, `fertilizer_catalog` (katalog i kalkulator nawozów), `fertilizer_schedule`, `water_change_schedule`, `profile_banner`, `other` (pozostałe wejścia).
- Otwarcie = widok, „Wybierz plan / Kup” = kliknięcie. Ekran korzyści liczy widok raz, a dialog otwarty z niego nie dubluje widoku.
- `PaywallTelemetry` zapisuje „fire-and-forget”: nigdy nie rzuca wyjątku i nie blokuje UI ani zakupu. Lokalny debounce wynosi 30 s dla widoków i 3 s dla kliknięć (per źródło). Błędy sieci/reguł są pomijane, a log zawiera tylko typ błędu.
- Agregat dzienny `telemetry_paywall_daily/{YYYY-MM-DD}` (dzień UTC) jest zapisywany przez `set(merge)` z `FieldValue.increment`. Pola: `date`, `updatedAt`, `totalViews`, `totalClicks`, `bySource.<source>.{views,clicks}`.
- Opcjonalne podsumowanie na `users/{uid}.paywallStats`: `lastSource`, `lastSeenAt`, `viewsCount`, `clicksCount`. Starsze dokumenty bez tego pola działają bez zmian.
- Reguły: agregaty czyta tylko admin. Zalogowani klienci mogą jedynie zwiększać liczniki o 0–1 na zapis, ze znanymi kluczami źródeł; usuwanie jest zablokowane.
- Panel admina → Przegląd: karta z otwarciami, kliknięciami i CTR per źródło (7/30 dni), z bezpiecznym stanem pustym i błędu.

## Prośba o opinię

- Automatycznie wyświetlana jest wyłącznie natywna karta oceny sklepu (`in_app_review`) — bez własnego pytania „czy podoba Ci się aplikacja?”, bez sugerowania liczby gwiazdek i bez filtrowania negatywnych ocen.
- Wyzwalacze po realnym sukcesie: zapis testu wody, wpisu w dzienniku, podmiany w symulatorze, raport PDF, udany (nie-demo) skan AI.
- Reguły (`ReviewPromptPolicy`): min. 5 udanych akcji od ostatniej prośby, 3 dni od pierwszego uruchomienia, twardy cooldown 90 dni, maks. 3 prośby łącznie; karta pojawia się po 2 s i tylko gdy warunki nadal są spełnione.
- Nigdy w trakcie: błędu krytycznego w sesji, po wyświetleniu paywalla / limitu Free w sesji, przy otwartym formularzu (`ReviewPromptFormGuard`), podczas pisania lub gdy aplikacja jest w tle.
- Profil: „Oceń aplikację” (strona sklepu, fallback do URL Google Play) oraz przełącznik „Prośby o opinię” (wyłączenie = „Nie pytaj ponownie”).
- Stan: `SharedPreferences` (dotychczasowe klucze zachowane) + opcjonalnie `users/{uid}.reviewPrompt` (`attempts`, `optedOut`, `lastRequestAt`, `ratedAt`); scalanie wybiera bardziej restrykcyjną wartość.

## Przypomnienie po dłuższej przerwie (reaktywacja)

- Wyłącznie lokalne powiadomienie (`flutter_local_notifications`) — bez FCM i bez SDK analitycznych/reklamowych; treść dotyczy opieki nad zbiornikiem (parametry, podmiana), nigdy zakupu PRO. Tap otwiera symulator podmiany danego zbiornika.
- Planowane, gdy użytkownik opuszcza aplikację (`AppLifecycleState.paused` w `CareReminderHost`); każde otwarcie/wznowienie anuluje zaległe przypomnienia i zeruje licznik zignorowanych prób.
- `ReactivationPolicy`: pierwsze po 18 dniach (godz. 18:00) od ostatniej aktywności (otwarcie lub wpis w dzienniku), min. 30 dni między przypomnieniami (także między sesjami), maks. 2 kolejne bez otwarcia aplikacji.
- Bezpieczniki: osobny, bezpłatny przełącznik w Ustawieniach powiadomień (wyłączenie anuluje zaplanowane), wymagany co najmniej jeden aktywny zbiornik, brak planowania w sesji z paywallem lub błędem krytycznym (sygnały `ReviewPromptService`).
- Stan w `SharedPreferences`: `notifications_reactivation_enabled` (domyślnie włączone), `reactivation_last_open_at`, `reactivation_last_sent_at`, `reactivation_ignored_streak`, `reactivation_pending_v1`; istniejące klucze przypomnień nie są zmieniane.

## Push (FCM) i zgoda marketingowa

- Temat `all_users` — każda instalacja; wyłącznie komunikaty niepromocyjne.
- Temat `promos` — nowości, oferty i promocje (App Store Review Guideline 4.5.4). Wszystkie kampanie marketingowe trzeba wysyłać tylko na ten temat.
- Zgoda jest domyślnie wyłączona; włącza ją i wycofuje przełącznik „Nowości i promocje” w Ustawieniach powiadomień (`SharedPreferences`: `notifications_promos_enabled`). Wylogowanie i usunięcie konta ją cofają.
- Stan tematu `promos` jest wyrównywany ze zgodą przy każdym otrzymaniu tokenu FCM.

## Szybkie akcje na pulpicie

- Siatka zawsze ma 6 kafelków (2 kolumny na telefonie, 3 na szerokim ekranie) — bez osieroconego kafelka. Gdy moduł testów wody lub skanera AI jest ukryty, brakujące miejsca uzupełniają istniejące skróty (np. przypomnienia, tryb urlopowy, mój zbiornik).
- 6. kafelek jest konfigurowalny (ikona „Dostosuj” w nagłówku sekcji lub długie przytrzymanie kafelka). Free: bezpieczny skrót domyślny „Nawożenie dziś”; PRO: wybór spośród kalkulatorów, katalogu nawozów, dziennika zdjęć, przypomnień, trybu urlopowego i ekranu zbiornika. Symulator podmiany nie jest opcją, bo ma już stały kafelek „Podmiana”.
- Wybór zapisywany jest lokalnie w `SharedPreferences` (`dashboard_quick_slot_v1`, stabilne klucze). Brak/nieznana wartość → domyślny skrót; zapisany wybór PRO jest zachowywany po spadku do Free, ale ignorowany do czasu ponownej aktywacji PRO.
- Logika: `lib/widgets/dashboard_quick_actions.dart`, testy: `test/dashboard_quick_actions_test.dart`.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
