# Poradnik: dokumentacja API z `gnatdoc`, komentarze `.ads` i sekcje

## 1. Jak uruchomić
```bash
make doc              # generuje HTML do doc/api/index.html (+ kolorowanie Ada)
make example-doc      # dla podprojektu example/ w bibliotece
```
Jeśli brakuje `gnatdoc`, zainstaluj go globalnie (do `~/.alire/bin`, bez zmian w `alire.toml`):
```bash
alr install gnatdoc_bin
```

## 2. Konfiguracja w `*.gpr` (`package Documentation`)
- **`project.gpr.tpl` / `library.gpr.tpl`:** aktywne `Excluded_Project_Files` (domyślnie
  `config/<projekt>_config.gpr`; tu dopisujesz też lokalne `.gpr` z `vendor/`), `Output_Dir ("html")`
  (`doc/api`) oraz `Resources_Dir ("html")` (`doc/gnatdoc_html` — motyw light/dark).
  Opcjonalne (zakomentowane): `Documentation_Pattern` i `Image_Dirs`.
- **`example-app/example.gpr.tpl`:** aktywne `Excluded_Project_Files` i `Output_Dir ("html")`.
- **`make doc`:** przed uruchomieniem uzupełnia brakujące `doc/gnatdoc_html` i automatycznie
  uruchamia post-procesor `ada-doc-highlight.py` (UTF-8, kolorowanie składni Ada z ochroną linków
  HTML, ramka opisu pakietu oraz ukrywanie ramek sekcyjnych).

## 3. Standard komentarzy `.ads` i podziału na sekcje
1. **Trailing comments (zawsze pod deklaracją):** `gnatdoc4` domyślnie wiąże komentarz znajdujący
   się **bezpośrednio pod** deklaracją (`package`, `type`, `procedure`, `function`, stałą,
   wyjątkiem) — bez pustej linii pomiędzy deklaracją a komentarzem (`--  Opis`).
2. **Opis pakietu:** umieszczaj bezpośrednio pod `package Nazwa is` (oddzielony pustą linią od
   zamykającej ramki nagłówka pliku AMU).
3. **Sekcje w `.ads` (`--  ====...` / `--  ----...`):** dzielą plik logicznie (np. `TYPY I STAŁE`,
   `OPERACJE`, `SEKCJA PRYWATNA`). **Zawsze zostawiaj pustą linię nad i pod ramką sekcji**, aby
   `gnatdoc` nie przykleił jej do deklaracji; w HTML ramki sekcji są automatycznie ukrywane.
4. **Komentarze wewnętrzne w `.ads`:** odsuń pustą linią od deklaracji albo oznacz `--  @exclude`.
5. **Kodowanie:** w komentarzach `.ads` stosuj polskie znaki (`-gnatW8`), w literałach UI czyste ASCII.

## 4. Tagi w komentarzach `.ads`
| Tag | Zastosowanie | Przykład |
| :--- | :--- | :--- |
| `@description` | Dłuższy opis pakietu / typu / podprogramu | `--  @description Pełny opis działania.` |
| `@summary` | Krótkie podsumowanie | `--  @summary Dodaje dwie liczby.` |
| `@param` | Opis parametru podprogramu | `--  @param A Pierwszy składnik.` |
| `@return` | Opis wartości zwracanej | `--  @return Suma A i B.` |
| `@exception` | Wyjątek zgłaszany przez podprogram | `--  @exception IO_Error Błąd zapisu.` |
| `@field` | Opis pola rekordu | `--  @field Host Nazwa serwera.` |
| `@value` | Opis wartości typu wyliczeniowego | `--  @value Info Komunikat informacyjny.` |
| `@formal` | Opis parametru formalnego (`generic`) | `--  @formal Element_Type Typ elementów.` |
| `@no_subprograms` | Pomija listę podprogramów w opisie | `--  @no_subprograms` |
| `@exclude` | Ukrywa encję w dokumentacji API | `--  @exclude Pomocnik wewnętrzny.` |

## 5. Wzorzec pliku `.ads`
```ada
--  (80-znakowy nagłówek pliku AMU zakończony pustą linią)

package Sample is
   --  Główny opis pakietu bezpośrednio pod linią package ... is.

   --  =========================================================================
   --  TYPY I STAŁE PUBLICZNE
   --  =========================================================================

   type Log_Level is (Info, Warn, Error);
   --  Poziomy istotności wpisów.
   --  @value Info Komunikat informacyjny.
   --  @value Warn Ostrzeżenie.
   --  @value Error Błąd odzyskiwalny.

   --  =========================================================================
   --  OPERACJE PUBLICZNE
   --  =========================================================================

   function Add_Safe (A, B : Natural) return Natural
     with Pre => A <= 100_000 and then B <= 100_000;
   --  Dodaje dwie ograniczone liczby naturalne.
   --  @param A Pierwszy składnik.
   --  @param B Drugi składnik.
   --  @return Suma A + B.
end Sample;
```

## 6. Przydatne linki
- Podręcznik GNATdoc: https://docs.adacore.com/live/wave/gnatdoc4/html/gnatdoc-doc/index.html
- Konfiguracja `.gpr`: https://docs.adacore.com/live/wave/gnatdoc4/html/gnatdoc-doc/configuration.html
- Repozytorium AdaCore: https://github.com/AdaCore/gnatdoc

## 7. Krótki prompt dla AI (uzupełnianie `.ads` pod `gnatdoc`)
```text
Uzupełnij komentarze w podanych plikach .ads pod gnatdoc4:
- komentarze umieszczaj ZAWSZE bezpośrednio pod deklaracją (trailing comments "--  Opis", bez pustej linii);
- opis pakietu umieść bezpośrednio pod "package ... is";
- ramki sekcji ("--  ====") zachowaj, oddzielając je pustą linią nad i pod ramką;
- dodaj zwięzłe opisy oraz tagi @param, @return, @exception, @field, @value, @formal;
- polskie znaki stosuj tylko w komentarzach; w stringach używaj czystego ASCII;
- nie zmieniaj kodu ani kontraktów SPARK, zachowaj wcięcia 3 spacje i limit 120 znaków;
- nie ruszaj plików .adb.
```
