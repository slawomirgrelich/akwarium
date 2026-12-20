# Modele danych

Modele są niezależne od UI i mają format `toMap`/`fromMap`, dzięki czemu można je bezpośrednio podłączyć do adaptera Firebase Firestore albo Supabase.

- `AquariumModel` opisuje zbiornik.
- `WaterTestModel` przechowuje pomiary wody.
- `MaintenanceModel` przechowuje historię podmian i pielęgnacji.
- `FertilizerItem` opisuje pozycję katalogu użytkownika, a `FertilizerSolution`
  opcjonalny zapis obliczeń roztworu. `toMap` zapisuje daty ISO dla lokalnego
  JSON, `toFirestore` używa `Timestamp`. Kolekcja `users/{uid}/fertilizers`
  nie zmienia dokumentów akwariów ani historycznych wpisów nawożenia.
- `TankFertilizerScheduleEntry` to reguła dawkowania nawozu w zbiorniku
  (`users/{uid}/aquariums/{tankId}/fertilizer_schedule/{id}`). `fromMap` nigdy
  nie rzuca: obsługuje aliasy (`aquariumId`, `fertilizerName`, `everyNDays`,
  `createdAt`), liczby zapisane jako tekst oraz naprawia nieznany `cadence`.
- `TankCareSchedule` to harmonogram podmian i przypomnień zbiornika
  (`users/{uid}/aquariums/{tankId}/settings/care_schedule`). Brak dokumentu
  oznacza dotychczasowe zachowanie (pulpit: 7 dni, bez przypomnień o
  podmianie). `fromMap` przyjmuje tekst/liczby/bool, alias
  `waterChangeIntervalDays` i przycina interwał do 1–30 dni.
