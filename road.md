# Roadmapa rozwoju — Ada Makefile Utils Framework (AMU)

> Dokument przedstawia zrealizowane etapy oraz potencjalne ścieżki badawczo-rozwojowe frameworka.
> Przyszłe punkty stanowią otwarte propozycje architektoniczne, a nie sztywne zobowiązania terminowe.

---

## 🏁 Kamienie milowe zrealizowane

- [X]  **m0 (v1.0.0) — Geneza modularnego Makefile (projekt Teneb):**
  Rozbicie monolitu na moduły 01..05.mk, standard stylu 3-spacjowego, uprząż AUnit,
  podstawowe dowodzenie SPARK L1-L3, pomiar pokrycia GNATcov i Git workflow.
- [X]  **m1 (v2.0.0) — Architektura dystrybucyjna i dwujęzyczność:**
  Wydzielenie niezależnego repozytorium, podział na AMU Builder i AMU Engine,
  pełna parzystość pl/ i en/, obsługa profili Program (CLI) vs Biblioteka (Library),
  kwartet pragm .adc, modularny system zrzutów kontekstu dla AI (14 wariantów).
- [X]  **m2 (v2.1.0) — Inteligentne aktualizacje i ekosystem:**
  Konfiguracja amu-config.toml, nieblokujący check aktualizacji w tle,
  obsługa plików CHANGELOG, ochrona przed niekompatybilnym skokiem MAJOR,
  szablon CI/CD GitHub Actions (.github/workflows/ci.yml) oraz CLI amu.
- [X]  **m3 (v2.2.0) — Autotesty, audyt modyfikacji i ujednolicenie:**
  Cel make amu-self-test w Engine z detekcją zmian lokalnych programisty,
  kompleksowy amu-self-test.sh Buildera (Program + Biblioteka), przewodnik amu-workhelp,
  kolorystyczne wyróżnienie Buildera (czerwony), Engine (zielony) i CLI (błękitny).

---

## 🧭 Potencjalne ścieżki badawczo-rozwojowe (Eksploracja)

### Ścieżka A: Integracja ze środowiskami IDE (`make ide-setup`)

- **Cel:** Generowanie gotowych konfiguracji uruchomieniowych XML dla JetBrains (IntelliJ IDEA)
  oraz launch.json dla VS Code.
- **Wartość:** Natychmiastowa gotowość debugowania przez LLDB na macOS ARM64 / GDB na Linuxie
  bez ręcznego konfigurowania ścieżek SDK i flag środowiskowych.

### Ścieżka B: Profil kompilacji `sanitized` (AddressSanitizer / UBSan)

- **Cel:** Czwarty profil budowania obok debug, release i validation w GPRbuild.
- **Wartość:** Automatyczne wykrywanie wycieków pamięci, podwójnych zwolnień (double free)
  i użycia po zwolnieniu (use-after-free) w kodzie wychodzącym poza SPARK (wskaźniki access, C bindings).

### Ścieżka C: Archetypy dziedzinowe projektów („Flavors”)

- **Cel:** Opcjonalny wybór szablonu startowego w setup-project:
  1. Fundament uniwersalny (obecny)
  2. Aplikacja CLI (wbudowany parser argumentów Ada.Command_Line / GNAT.Command_Line)
  3. Aplikacja TUI ANSI (sterownik sekwencji escape, pozycjonowanie kursora, bufor ekranu)
  4. Czysta domena SPARK (rygorystyczne algorytmy matematyczne, zero I/O)

### Ścieżka D: Generator dokumentacji technicznej (`make doc`)

- **Cel:** Automatyczna ekstrakcja komentarzy ze specyfikacji pakietów (.ads) do HTML/Markdown.
- **Wartość:** Generowanie statycznej strony dokumentacji API projektu w doc/html/ bez zewnętrznych narzędzi.

### Ścieżka E: Narzędzia pomiaru wydajności i mikrobenchmarki (`make bench`)

- **Cel:** Dedykowany podkatalog bench/ oparty o zegar wysokiej rozdzielczości Ada.Real_Time.
- **Wartość:** Precyzyjny pomiar nanosekund na operację dla algorytmów krytycznych czasowo
  oraz raportowanie zysków z optymalizacji -O2/-gnatn względem trybu debug.

### Ścieżka F: Weryfikacja publikacji w ekosystemie Alire (`make alr-check`)

- **Cel:** Audyt kompletności skrzynki przed udostępnieniem w Alire Community Index.
- **Wartość:** Walidacja tagów, licencji, zależności i wykonanie alr publish --dry-run.

---

## ⚖️ Zasady kwalifikacji nowych funkcji

Każda propozycja przed wdrożeniem musi spełnić filtr inżynierski:

1. **Zero narzutu na czas codziennego budowania** — narzędzia pomocnicze nie mogą spowalniać pętli make build / make test.
2. **100% przenośności** — identyczne działanie na macOS, Linuxie i Windowsie.
3. **Pełna parzystość PL / EN** — każda funkcja i komunikat musi posiadać symetryczne wsparcie w obu językach.
4. **Zasada fail-safe** — brak narzędzia opcjonalnego (np. fzf, zip, gnatcov) nie może blokować kompilacji ani testów.
