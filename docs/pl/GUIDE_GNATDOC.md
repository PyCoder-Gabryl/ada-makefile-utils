# Poradnik: dokumentacja API z `gnatdoc` i `make doc`

## 1. Jak uruchomić

```bash
make doc              # generuje HTML do doc/api/index.html
make example-doc      # dla podprojektu example/ w bibliotece
```
Jeśli brakuje `gnatdoc`, zainstaluj narzędzie globalnie (do `~/.alire/bin`, bez modyfikacji `alire.toml` projektu):
```bash
alr install gnatdoc_bin
```

## 2. Konfiguracja w `*.gpr` (`package Documentation`)

Szablony AMU (`project.gpr.tpl`, `library.gpr.tpl`) mają gotowy blok:
* `Excluded_Project_Files` — wyklucza lokalne podprojekty `.gpr` (względem katalogu projektu),
* `Output_Dir ("html")` — ustawia wyjście na `doc/api`,
* opcjonalne (zakomentowane): `Documentation_Pattern`, `Resources_Dir`, `Image_Dirs`.

## 3. Tagi w komentarzach `.ads`

| Tag | Zastosowanie | Przykład |
| :--- | :--- | :--- |
| `@description` | Dłuższy opis pakietu / typu / podprogramu | `--  @description Opis działania.` |
| `@summary` | Krótkie podsumowanie | `--  @summary Dodaje dwie liczby.` |
| `@param` | Opis parametru podprogramu | `--  @param A Pierwszy składnik.` |
| `@return` | Opis wartości zwracanej | `--  @return Suma A i B.` |
| `@exception` | Wyjątek zgłaszany przez podprogram | `--  @exception IO_Error Błąd zapisu.` |
| `@field` | Opis pola rekordu | `--  @field Host Nazwa serwera.` |
| `@value` | Opis wartości typu wyliczeniowego | `--  @value Info Komunikat informacyjny.` |
| `@formal` | Opis parametru formalnego (generic) | `--  @formal Element_Type Typ elementów.` |
| `@no_subprograms` | Pomija listę podprogramów w opisie | `--  @no_subprograms` |
| `@exclude` | Ukrywa encję w dokumentacji API | `--  @exclude Wewnętrzny helper.` |

## 4. Przykład `.ads`

```ada
package Sample is

   type Log_Level is (Info, Warn, Error);
   --  Poziomy istotności wpisów.
   --  @value Info Komunikat informacyjny.
   --  @value Warn Ostrzeżenie.
   --  @value Error Błąd odzyskiwalny.

   function Add_Safe (A, B : Natural) return Natural
     with Pre => A <= 100_000 and then B <= 100_000;
   --  Dodaje dwie ograniczone liczby naturalne.
   --  @param A Pierwszy składnik.
   --  @param B Drugi składnik.
   --  @return Suma A + B.

end Sample;
```

## 5. Przydatne linki
* Podręcznik GNATdoc: https://docs.adacore.com/live/wave/gnatdoc4/html/gnatdoc-doc/index.html
* Konfiguracja `.gpr`: https://docs.adacore.com/live/wave/gnatdoc4/html/gnatdoc-doc/configuration.html
* Repozytorium AdaCore: https://github.com/AdaCore/gnatdoc

## 6. Krótki prompt dla AI (uzupełnienie tagów w `.ads`)

```text
Uzupełnij komentarze w podanych plikach .ads pod gnatdoc:
- dodaj krótkie opisy oraz tagi @param, @return, @exception, @field, @value, @formal;
- komentarze umieszczaj ZAWSZE pod deklaracją (trailing comments, np. "--  Opis");
- polskie znaki stosuj tylko w komentarzach, a wewnątrz napisów (stringów) w kodzie używaj czystego ASCII;
- nie zmieniaj kodu ani kontraktów SPARK, zachowaj wcięcia 3 spacje i limit 120 znaków;
- nie ruszaj plików .adb.
```
