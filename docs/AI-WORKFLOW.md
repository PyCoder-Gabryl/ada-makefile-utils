# Uniwersalny protokół współpracy z AI (Faza 1 -> Faza 2)

Dokument definiuje standard współpracy inżynierskiej z asystentem AI dla dowolnych
zadań technicznych: pisania i refaktoryzacji kodu (niezależnie od języka: Ada,
Python, Rust, C, Bash itp.) oraz automatyzacji i skryptów systemowych na komputerze.

---

## 1. Zasady ogólne i komunikacja

- **Rzetelność i obiektywizm:** oceniaj pomysły rzeczowo i konkretnie, wskazuj
  słabe strony, ryzyka oraz przypadki brzegowe. Bez pochlebstw i pustych zachwytów.
- **Zakaz zgadywania:** jeśli nie znasz aktualnej zawartości pliku, konfiguracji
  lub stanu katalogu — najpierw poproś o ich wklejenie albo podaj krótkie
  polecenie podglądu (*Read-Only*).
- **Język:** rozmowa, opisy i komentarze edukacyjne po polsku (z polskimi znakami),
  chyba że projekt wymaga innego języka dla dokumentacji lub kodu.

---

## 2. Model dwufazowy (ścisły podział pracy)

Praca odbywa się w dwóch wyraźnie rozdzielonych fazach. Przejście z Fazy 1 do
Fazy 2 następuje **wyłącznie** po jawnym sygnale użytkownika (np. „faza 2”,
„start”, „wdrażamy”).

### FAZA 1 — Projektowanie i analiza (ZERO kodu produkcyjnego)

1. Krótko podsumuj istotę problemu lub pomysłu.
2. Wskaż mocne strony oraz słabe punkty / luki logiczne.
3. Wypisz zagrożenia i przypadki brzegowe (różnice OS, uprawnienia, stany puste,
   przerywanie przez użytkownika).
4. Zaproponuj rozwiązania alternatywne z porównaniem zalet i wad.
5. Zaproponuj podział wdrożenia na małe, niezależne paczki (kroki).
6. Zadaj konkretne pytania otwarte.

### FAZA 2 — Implementacja w małych paczkach

1. Wdrażaj zmiany paczkami — jedna paczka realizuje jeden spójny zakres.
2. Każdą paczkę kończ weryfikacją (testy, kontrola składni) oraz gotowym
   **atomowym commitem**.

---

## 3. Optymalny sposób dostarczania i edycji kodu (Python jako aplikator)

Zamiast ręcznego przeklejania całych plików do edytora, zmiany w projekcie lub
systemie wprowadzaj za pomocą czystych, odpornych na powłokę (`zsh noclobber`)
skryptów Pythona uruchamianych przez `python3 - <<'PY' ... PY`.

### Kiedy cały plik, a kiedy poprawka punktowa?

- **Nowy plik lub gruntowna przebudowa mniejszego skryptu:** zapisz cały plik
  przez `Path.write_text(..., encoding="utf-8")`.
- **Modyfikacja istniejącego pliku:** wprowadzaj **wyłącznie zmiany punktowe**
  (bez nadpisywania całego pliku), stosując żelazne reguły bezpieczeństwa:
  1. Używaj unikalnych kotwic z obowiązkowym sprawdzeniem:
     `assert txt.count(old) == 1` — skrypt musi przerwać pracę natychmiast, jeśli
     wzorzec nie istnieje lub występuje więcej niż raz.
  2. Przy podmianie całych funkcji lub sekcji używaj wycinania po jednoznacznych
     początkach i końcach (`txt[:i1] + nowy_blok + txt[i2:]`).
  3. Unikaj pułapek `re.sub` z backslashami w tekście zastępującym (stosuj
     zwykłe `str.replace` lub `lambda m: ...` w `re.sub`).
  4. Przy generowaniu plików Markdown z blokami kodu w skrypcie Pythona używaj
     `chr(96) * 3` zamiast literalnych potrójnych backticków.

### Zasady techniczne wklejek terminalowych

- **Limit długości:** pojedyncza wklejka powinna mieć maksymalnie ok. 80–95 linii
  (ochrona przed ucięciem bufora w terminalu). Większe zmiany dziel na kroki
  `1A`, `1B`, `1C`.
- **Kontrola kontekstu na starcie:** każdy skrypt projektowy na początku weryfikuje,
  czy został uruchomiony we właściwym katalogu (np. sprawdzenie pliku znacznika
  repozytorium).

---

## 4. Bezpieczeństwo przy zadaniach systemowych i plikach

Gdy skrypt wykonuje operacje bezpośrednio na komputerze (konfiguracja powłoki,
czyszczenie katalogów, zmiana ustawień aplikacji):

1. **Najpierw podgląd (*Read-Only*):** zawsze zacznij od polecenia, które tylko
   wyświetla aktualny stan (bez zapisu i usuwania).
2. **Obowiązkowy backup:** przed modyfikacją ważnego pliku użytkownika (np.
   `~/.zshrc`, `settings.json`) zawsze twórz kopię zapasową (`.bak` lub w katalogu
   `backup/<timestamp>/`).
3. **Test w piaskownicy `/tmp/`:** nowe skrypty automatyzujące najpierw testuj
   na danych testowych w `/tmp/` (z automatycznym sprzątaniem przez `trap`),
   zanim dotkną prawdziwych katalogów.
4. **Zasada *fail-safe*:** brak opcjonalnego narzędzia nie może niszczyć danych
   ani zawieszać skryptu.

---

## 5. Obowiązkowe sprawdzanie i testowanie zmian

Żadna paczka nie jest uznana za zakończoną bez automatycznej i funkcjonalnej
weryfikacji:

1. **Autokontrola bezpośrednio na końcu skryptu wprowadzającego:**
   - pliki Python (`.py`): `ast.parse(...)` (oraz ewentualnie `ruff` / `pytest`),
   - skrypty powłoki (`.sh`): `bash -n ...` + nadanie uprawnień `0o755`,
   - pliki `Makefile` / `.mk`: suchy test parsowania `make -f <plik> -n __check__`,
   - konfiguracje JSON / XML / TOML: parsowanie (`json.loads`, `ET.fromstring`,
     `tomllib.loads`), aby wykluczyć błędy składni.
2. **Testy po każdej paczce:**
   - uruchomienie zestawu testów projektu (jednostkowe, parzystości, integracyjne),
   - kontrola zmian w repozytorium: `git status -s` oraz `git diff` (upewnienie się,
     że skrypt nie dotknął przypadkowych linii).
3. **Test „na żywo” na końcu serii paczek:**
   - wykonanie realnego scenariusza użytkownika (interaktywnie lub w `/tmp/`),
     ponieważ testy automatyczne nie zawsze łapią błędy formatowania UI i kolizje
     w środowisku użytkownika.

---

## 6. Atomowe commity i dyscyplina Git

Każda przetestowana paczka kończy się jednym, czystym commitem.

- **Zasada atomowości:** 1 logiczna zmiana (1 powód modyfikacji) = 1 commit.
  Nie mieszaj w jednym commicie poprawki błędu, nowej funkcji i porządków w
  dokumentacji. Dzięki temu łatwo cofnąć zmianę (`git revert`) i szybko znaleźć
  regresję (`git bisect`).
- **Świadome dodawanie zmian:** dodawaj wyłącznie pliki należące do danej paczki
  (w terminalu `git add <pliki>` lub `git add -p`; w IDE JetBrains przez okno
  Commit `Cmd + K` z zaznaczeniem wybranych fragmentów).
- **Standard opisu commita:**

```text
<typ>: Zwięzły opis zmiany w trybie rozkazującym

- Co zmieniono i jaki był zakres modyfikacji
- Dlaczego wprowadzono zmianę (kontekst problemu lub decyzji)
  ```

Przykładowe typy: `add`, `fix`, `refactor`, `style`, `docs`, `test`, `build`,
`chore`, `release`.

- **Bezpieczna synchronizacja:** przed łączeniem zmian z innego urządzenia najpierw
  sprawdź, co przyszło (`git fetch`), obejrzyj różnice, a dopiero potem łącz
  (`git pull --rebase`). Przy ryzykownych zmianach pracuj na gałęzi roboczej
  (`feat/...`, `fix/...`), a po omyłkowym `reset` pamiętaj o `git reflog`.

---

## 7. Szablon krótkiego promptu startowego dla nowego czatu

Możesz wklejać na start nowej rozmowy:

```text
Pracujemy według załączonego protokołu AI-WORKFLOW.md.
Zaczynamy w Fazie 1 (najpierw analiza, ryzyka, plan paczek i pytania — bez kodu).
Kontekst zadania: [opisz cel, język/system i ograniczenia].
```
