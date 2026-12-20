# akwarium

## Katalog „Moje nawozy”

Katalog jest dostępny z bezpłatnej karty „Moje nawozy” w Narzędziach oraz
z ikony katalogu w nagłówku Kalkulatorów i ekranu nawożenia.
Obsługuje dodawanie, edycję, usuwanie z potwierdzeniem, duplikowanie,
archiwizację, wyszukiwanie po nazwie i filtrowanie kategorii. Formularz jest
dostępny także dla pozycji archiwalnych.

- Plan darmowy: **3 aktywne pozycje**. Archiwalne nie zajmują limitu.
  Dodawanie, duplikowanie i przywracanie podlegają limitowi; edycja, usuwanie
  i archiwizacja istniejących pozycji działają również po wygaśnięciu PRO.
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

## Przypomnienia i harmonogram podmian

Przypomnienia są lokalne (`flutter_local_notifications`; aplikacja nie używa
FCM ani SDK reklamowego) i są przeliczane przez `CareReminderSync` po starcie,
wznowieniu, zapisie dawki, zmianie harmonogramu i zapisie podmiany.

- **Nawożenie:** jedno powiadomienie na zbiornik i dzień (horyzont 3 dni),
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

Skaner wysyła zdjęcie do serwerowego endpointu, dzięki czemu klucz dostawcy AI
nie znajduje się w aplikacji mobilnej. Endpoint powinien przyjąć JSON:
`image_base64`, `mime_type` i `system_prompt`, a zwrócić wymagany JSON gatunku
(opcjonalnie opakowany w pole `result`). Dla nierozpoznanego gatunku zwraca `422`.

Domyślnie, gdy endpoint nie jest ustawiony albo jest niedostępny, aplikacja
korzysta z `MockAiScannerService`, aby można było testować cały widok wyniku.
Wynik jest oznaczony w UI jako demonstracyjny. Mock można wyłączyć w buildzie
produkcyjnym przez `AI_SCANNER_ALLOW_MOCK=false`.

Konfiguracja znajduje się w `AiScannerService` i korzysta z `String.fromEnvironment`.
Uruchomienie z własnym endpointem:

```text
flutter run --dart-define=AI_SCANNER_ENDPOINT=https://example.com/api/aquarium-scan --dart-define=AI_SCANNER_ALLOW_MOCK=false
```

Asystent glonów korzysta z analogicznych zmiennych:
`ALGAE_ASSISTANT_ENDPOINT` i `ALGAE_ASSISTANT_ALLOW_MOCK`. Endpoint otrzymuje
parametry `NO3`, `PO4`, `Fe`, `pH`, `KH`, światło, CO2, podłoże oraz opcjonalne
`image_base64`. Zwraca JSON z polami `glon`, `przyczyna` i tablicą
`plan_dzialania`. Przykładowe uruchomienie produkcyjne:

```text
flutter run --dart-define=ALGAE_ASSISTANT_ENDPOINT=https://example.com/api/algae-diagnosis --dart-define=ALGAE_ASSISTANT_ALLOW_MOCK=false
```

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
