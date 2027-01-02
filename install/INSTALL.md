# npk-trunks — Instalacja

## 1. Zasoby

Te zasoby muszą startować przed `npk-trunks`:

```cfg
ensure ox_lib
ensure npk-bridge
ensure npk-trunks
```

Wymagany jest OneSync i serwer w wersji co najmniej 5848. Skrypt nie używa bazy danych ani itemów. Interakcje z pojazdem i graczem idą przez target z npk-bridge (ox_target albo qb-target), pasek postępu i powiadomienia też przez npk-bridge.

## 2. Działanie

W menu targetu pojawiają się opcje:

| Opcja | Kiedy |
|---|---|
| Wejdź do bagażnika | pojazd jest otwarty, bagażnik uchylony, model ma ustawioną pozycję, w bagażniku nikogo nie ma |
| Wyjdź z bagażnika | gracz jest w bagażniku, bagażnik jest uchylony, pojazd jedzie wolniej niż 15 mph |
| Wrzuć do bagażnika | cel jest martwy (`isDead` i `Dead` w state bagu) albo skuty (`Cuffed` w state bagu i `SetEnableHandcuffs`), obok stoi pojazd z ustawioną pozycją |
| Wyciągnij z bagażnika | w bagażniku jest martwy albo skuty gracz, pojazd jest otwarty |

Nie da się wejść ani wrzucić gracza do pojazdu, w którym siedzi NPC. Gracz sam wypada z bagażnika, gdy pojazd zostanie zniszczony, zatonie albo oddali się o ponad 30 m.

## 3. Konfiguracja

Wszystko jest w `shared/config.lua`:

- `UseProgressBar` i sekcje `*ProgressBar` (`duration`, `canCancel`) dla wchodzenia, wychodzenia, wrzucania i wyciągania.
- `Camera` — kamera podczas leżenia w bagażniku (`Stationary`, `StationaryHeight`, `DistanceFromCar`, `FreeCameraSpeed`, `StartPitch`).
- `EnabledKeysWhileInTrunk` — kontrolki, które działają w bagażniku (reszta jest blokowana).
- `OffsetEditorKeys` — klawisze edytora pozycji.

Pozycje gracza w bagażniku dla poszczególnych modeli są w `modules/offsets/server.lua`. Bez wpisu dla modelu nie da się wejść do jego bagażnika.

## 4. Uprawnienia i komendy

`Config.AdminGroups` (domyślnie `group.owner` i `group.admin`) dostaje dostęp do komend:

| Komenda | Opis |
|---|---|
| `/trunk_leave` | awaryjne wyjście z bagażnika dla osoby, która wpisała komendę |
| `/trunk_create` | edytor pozycji w bagażniku dla najbliższego pojazdu, działa tylko przy `Config.DevMode = true` |

W edytorze ustawiasz pozycję i rotację klawiszami z `Config.OffsetEditorKeys` (domyślnie `ENTER` zapisuje, `ESC` anuluje). Zapis nadpisuje plik `modules/offsets/server.lua`, więc serwer musi mieć prawo zapisu do folderu zasobu. Na serwerze produkcyjnym zostaw `DevMode = false`.

## 5. Język

`Config.Language` w `shared/config.lua` (domyślnie język z npk-bridge), 20 języków: `ar`, `bg`, `cs`, `de`, `en`, `es`, `fr`, `hu`, `it`, `ja`, `ko`, `nl`, `pl`, `pt`, `ro`, `ru`, `sv`, `tr`, `uk`, `zh`. Pliki są w `locales/`. Gdy pliku wybranego języka nie ma, skrypt działa po angielsku.

Pełny opis: https://docs.npkstudios.pl/fivem/npk-trunks
